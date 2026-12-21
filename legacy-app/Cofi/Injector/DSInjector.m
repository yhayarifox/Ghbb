//
//  DSInjector.m
//  BlackSword Injector — runtime dylib injection engine
//

#import "DSInjector.h"

#import <dlfcn.h>
#import <mach-o/dyld.h>
#import <stdlib.h>
#import <sys/stat.h>
#import <sys/sysctl.h>
#import <sys/types.h>

#import "../TaskRop/RemoteCall.h"
#import "../kexploit/kexploit_opa334.h"
#import "../kexploit/krw.h"
#import "../kexploit/kutils.h"
#import "../kexploit/offsets.h"
#import "../kexploit/xpaci.h"
#import "../kpf/patchfinder.h"
#import "../utils/sandbox.h"
#import "../LogTextView.h"

// The iOS SDK does not ship <libproc.h>, but libproc's proc_pidpath() is
// present on device. Declare the single symbol we need.
#ifndef PROC_PIDPATHINFO_MAXSIZE
#define PROC_PIDPATHINFO_MAXSIZE (4 * 1024)
#endif
extern int proc_pidpath(int pid, void *buffer, uint32_t buffersize);

#define DSLOG(fmt, ...)                                                        \
    do {                                                                       \
        NSString *__line = [NSString stringWithFormat:fmt, ##__VA_ARGS__];      \
        log_user("[INJECT] %s\n", __line.UTF8String);                          \
        if (self.logSink) self.logSink(__line);                                \
    } while (0)

static NSString *const kDSLibraryDirectory = @"/var/mobile/Documents/BlackSwordInjector/Dylibs";
static NSString *const kDSStageDirectoryName = @"DSInject";
static NSString *const kDSBundleRoot = @"/var/containers/Bundle/Application";
static NSString *const kDSDataRoot = @"/var/mobile/Containers/Data/Application";

// xnu bsd/sys/codesign.h
static const uint32_t kCSGetTaskAllow = 0x00000004;
static const uint32_t kCSHard = 0x00000100;
static const uint32_t kCSRestrict = 0x00000800;
static const uint32_t kCSEnforcement = 0x00001000;
static const uint32_t kCSRequireLV = 0x00002000;
static const uint32_t kCSRuntime = 0x00010000;
static const uint32_t kCSDebugged = 0x10000000;

// proc_ro.p_csflags: pr_proc(8) + pr_task(8) + p_uniqueid(8) + p_idversion(4)
static const uint32_t kProcROCsflagsOffset = 0x1C;

@implementation DSInjectProcess
- (BOOL)isRunning {
    return self.pid > 0;
}
@end

@interface DSInjector () {
    NSMutableDictionary<NSString *, NSString *> *_containerCache;
    BOOL _environmentReady;
}
@end

@implementation DSInjector

+ (instancetype)sharedInjector {
    static DSInjector *shared;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ shared = [[DSInjector alloc] init]; });
    return shared;
}

#pragma mark - Environment

- (BOOL)environmentReady {
    return _environmentReady && kexploit_krw_ready();
}

- (BOOL)prepareEnvironment {
    if ([self environmentReady]) {
        DSLOG(@"environment: kernel r/w already available");
        return YES;
    }

    log_session_begin();
    DSLOG(@"environment: running kernel exploit");

    int ret = kexploit_opa334();
    if (ret != 0 || !kexploit_krw_ready()) {
        DSLOG(@"environment: kernel exploit failed (%d)", ret);
        return NO;
    }
    DSLOG(@"environment: kernel r/w established, slide=0x%llx", g_kernel_slide);

    if (gBlackSwordIOSBelow17 && check_sandbox_var_rw() != 0) {
        DSLOG(@"environment: escaping sandbox before XPF (pre-17 path)");
        int sret = patch_sandbox_ext();
        if (sret != 0) sret = borrow_sandbox_ext("SpringBoard");
        DSLOG(@"environment: sandbox escape %s (%d)", sret == 0 ? "ok" : "failed", sret);
    }

    ret = init_xpf();
    if (ret != 0) DSLOG(@"environment: XPF patchfinder failed (%d)", ret);

    if (check_sandbox_var_rw() != 0) {
        int sret = patch_sandbox_ext();
        if (sret != 0) sret = borrow_sandbox_ext("SpringBoard");
        if (sret != 0) {
            DSLOG(@"environment: sandbox still closed — container writes will fail");
        }
    }

    _environmentReady = kexploit_krw_ready();
    DSLOG(@"environment: %s", _environmentReady ? "ready" : "not ready");
    return _environmentReady;
}

#pragma mark - Process discovery

static NSArray<NSDictionary *> *DSReadRunningProcesses(void) {
    int mib[4] = {CTL_KERN, KERN_PROC, KERN_PROC_ALL, 0};
    size_t size = 0;
    if (sysctl(mib, 4, NULL, &size, NULL, 0) != 0 || size == 0) return @[];

    struct kinfo_proc *procs = malloc(size);
    if (!procs) return @[];
    if (sysctl(mib, 4, procs, &size, NULL, 0) != 0) {
        free(procs);
        return @[];
    }

    int count = (int)(size / sizeof(struct kinfo_proc));
    NSMutableArray<NSDictionary *> *out = [NSMutableArray arrayWithCapacity:(NSUInteger)count];
    for (int i = 0; i < count; i++) {
        pid_t pid = procs[i].kp_proc.p_pid;
        if (pid <= 0) continue;
        char path[PROC_PIDPATHINFO_MAXSIZE] = {0};
        if (proc_pidpath(pid, path, sizeof(path)) <= 0) continue;
        NSString *name = [NSString stringWithUTF8String:procs[i].kp_proc.p_comm] ?: @"?";
        [out addObject:@{ @"pid": @(pid),
                          @"name": name,
                          @"path": [NSString stringWithUTF8String:path] ?: @"" }];
    }
    free(procs);
    return out;
}

- (NSDictionary<NSString *, NSString *> *)dataContainers {
    if (_containerCache) return _containerCache;

    NSMutableDictionary *map = [NSMutableDictionary dictionary];
    NSFileManager *fm = [NSFileManager defaultManager];
    NSArray<NSString *> *entries = [fm contentsOfDirectoryAtPath:kDSDataRoot error:NULL];
    for (NSString *entry in entries) {
        NSString *meta = [kDSDataRoot stringByAppendingPathComponent:
                          [entry stringByAppendingPathComponent:@".com.apple.mobile_container_manager.metadata.plist"]];
        NSDictionary *plist = [NSDictionary dictionaryWithContentsOfFile:meta];
        NSString *identifier = plist[@"MCMMetadataIdentifier"];
        if (identifier.length) {
            map[identifier] = [kDSDataRoot stringByAppendingPathComponent:entry];
        }
    }
    _containerCache = map;
    return map;
}

- (NSArray<DSInjectProcess *> *)installedApplications {
    NSMutableArray<DSInjectProcess *> *apps = [NSMutableArray array];
    NSFileManager *fm = [NSFileManager defaultManager];
    NSDictionary *containers = [self dataContainers];
    NSDictionary<NSNumber *, NSDictionary *> *runningByPid = nil;

    NSMutableDictionary<NSNumber *, NSDictionary *> *byPid = [NSMutableDictionary dictionary];
    for (NSDictionary *proc in DSReadRunningProcesses()) byPid[proc[@"pid"]] = proc;
    runningByPid = byPid;

    for (NSString *uuid in [fm contentsOfDirectoryAtPath:kDSBundleRoot error:NULL]) {
        NSString *uuidDir = [kDSBundleRoot stringByAppendingPathComponent:uuid];
        for (NSString *item in [fm contentsOfDirectoryAtPath:uuidDir error:NULL]) {
            if (![item.pathExtension isEqualToString:@"app"]) continue;
            NSString *bundlePath = [uuidDir stringByAppendingPathComponent:item];
            NSDictionary *info = [NSDictionary dictionaryWithContentsOfFile:
                                  [bundlePath stringByAppendingPathComponent:@"Info.plist"]];
            NSString *bundleID = info[@"CFBundleIdentifier"];
            if (!bundleID.length) continue;

            DSInjectProcess *app = [[DSInjectProcess alloc] init];
            app.bundleID = bundleID;
            app.executableName = info[@"CFBundleExecutable"] ?: item.stringByDeletingPathExtension;
            app.displayName = info[@"CFBundleDisplayName"] ?: info[@"CFBundleName"] ?: app.executableName;
            app.bundlePath = bundlePath;
            app.dataContainer = containers[bundleID];
            app.system = [bundleID hasPrefix:@"com.apple."];

            for (NSDictionary *proc in runningByPid.allValues) {
                NSString *path = proc[@"path"];
                if ([path hasPrefix:bundlePath]) {
                    app.pid = [proc[@"pid"] intValue];
                    break;
                }
            }
            [apps addObject:app];
        }
    }

    [apps sortUsingComparator:^NSComparisonResult(DSInjectProcess *a, DSInjectProcess *b) {
        if (a.isRunning != b.isRunning) return a.isRunning ? NSOrderedAscending : NSOrderedDescending;
        return [a.displayName localizedCaseInsensitiveCompare:b.displayName];
    }];
    return apps;
}

- (NSArray<DSInjectProcess *> *)runningProcesses {
    NSMutableArray<DSInjectProcess *> *out = [NSMutableArray array];
    for (NSDictionary *proc in DSReadRunningProcesses()) {
        DSInjectProcess *p = [[DSInjectProcess alloc] init];
        p.pid = [proc[@"pid"] intValue];
        p.executableName = proc[@"name"];
        p.displayName = proc[@"name"];
        p.bundlePath = proc[@"path"];
        p.bundleID = @"";
        [out addObject:p];
    }
    [out sortUsingComparator:^NSComparisonResult(DSInjectProcess *a, DSInjectProcess *b) {
        return [a.displayName localizedCaseInsensitiveCompare:b.displayName];
    }];
    return out;
}

#pragma mark - Dylib library

- (NSArray<NSString *> *)dylibLibrary {
    NSFileManager *fm = [NSFileManager defaultManager];
    [fm createDirectoryAtPath:kDSLibraryDirectory withIntermediateDirectories:YES attributes:nil error:NULL];

    // Seed the library with the dylibs shipped in the app bundle.
    NSString *bundled = [[NSBundle mainBundle] pathForResource:@"InjectorDylibs" ofType:nil];
    if (bundled) {
        for (NSString *item in [fm contentsOfDirectoryAtPath:bundled error:NULL]) {
            if (![item.pathExtension isEqualToString:@"dylib"]) continue;
            NSString *dst = [kDSLibraryDirectory stringByAppendingPathComponent:item];
            if (![fm fileExistsAtPath:dst]) {
                [fm copyItemAtPath:[bundled stringByAppendingPathComponent:item] toPath:dst error:NULL];
            }
        }
    }

    NSMutableArray<NSString *> *paths = [NSMutableArray array];
    for (NSString *item in [fm contentsOfDirectoryAtPath:kDSLibraryDirectory error:NULL]) {
        if ([item.pathExtension isEqualToString:@"dylib"]) {
            [paths addObject:[kDSLibraryDirectory stringByAppendingPathComponent:item]];
        }
    }
    return [paths sortedArrayUsingSelector:@selector(localizedCaseInsensitiveCompare:)];
}

- (NSString *)importDylibFromURL:(NSURL *)url error:(NSError **)error {
    NSFileManager *fm = [NSFileManager defaultManager];
    [fm createDirectoryAtPath:kDSLibraryDirectory withIntermediateDirectories:YES attributes:nil error:NULL];

    BOOL scoped = [url startAccessingSecurityScopedResource];
    NSString *dst = [kDSLibraryDirectory stringByAppendingPathComponent:url.lastPathComponent];
    [fm removeItemAtPath:dst error:NULL];
    BOOL ok = [fm copyItemAtPath:url.path toPath:dst error:error];
    if (scoped) [url stopAccessingSecurityScopedResource];
    if (!ok) return nil;

    chmod(dst.fileSystemRepresentation, 0755);
    DSLOG(@"library: imported %@", dst.lastPathComponent);
    return dst;
}

#pragma mark - Staging

- (NSString *)stageDylibAtPath:(NSString *)dylibPath forTarget:(DSInjectProcess *)target pid:(pid_t)pid {
    NSString *container = target.dataContainer;
    if (!container.length) {
        // Fall back to the target's own cwd-derived container via its bundle path.
        container = [self containerForRunningPid:pid];
    }
    if (!container.length) {
        DSLOG(@"stage: no data container for %@", target.bundleID);
        return nil;
    }

    NSString *dir = [[container stringByAppendingPathComponent:@"Documents"]
                     stringByAppendingPathComponent:kDSStageDirectoryName];
    NSFileManager *fm = [NSFileManager defaultManager];
    NSError *err = nil;
    if (![fm createDirectoryAtPath:dir withIntermediateDirectories:YES attributes:nil error:&err]) {
        DSLOG(@"stage: mkdir %@ failed: %@", dir, err.localizedDescription);
        return nil;
    }

    NSString *dst = [dir stringByAppendingPathComponent:dylibPath.lastPathComponent];
    [fm removeItemAtPath:dst error:NULL];
    if (![fm copyItemAtPath:dylibPath toPath:dst error:&err]) {
        DSLOG(@"stage: copy failed: %@", err.localizedDescription);
        return nil;
    }
    chmod(dst.fileSystemRepresentation, 0755);
    DSLOG(@"stage: %@ -> %@", dylibPath.lastPathComponent, dst);
    return dst;
}

- (NSString *)containerForRunningPid:(pid_t)pid {
    char path[PROC_PIDPATHINFO_MAXSIZE] = {0};
    if (proc_pidpath(pid, path, sizeof(path)) <= 0) return nil;
    NSString *bundlePath = [NSString stringWithUTF8String:path];
    NSRange r = [bundlePath rangeOfString:@"/"];
    if (r.location == NSNotFound) return nil;

    // .../Bundle/Application/<UUID>/<Name>.app/<Name>
    NSArray<NSString *> *parts = [bundlePath componentsSeparatedByString:@"/"];
    NSUInteger appIndex = [parts indexOfObjectPassingTest:^BOOL(NSString *obj, NSUInteger idx, BOOL *stop) {
        return [obj.pathExtension isEqualToString:@"app"];
    }];
    if (appIndex == NSNotFound || appIndex == 0) return nil;

    NSString *bundleID = nil;
    NSString *infoPath = [[parts subarrayWithRange:NSMakeRange(0, appIndex + 1)] componentsJoinedByString:@"/"];
    NSDictionary *info = [NSDictionary dictionaryWithContentsOfFile:
                          [infoPath stringByAppendingPathComponent:@"Info.plist"]];
    bundleID = info[@"CFBundleIdentifier"];
    if (!bundleID.length) return nil;
    return [self dataContainers][bundleID];
}

#pragma mark - Target policy

- (void)relaxTargetCodeSigning:(uint64_t)proc {
    if (off_proc_p_proc_ro == 0) {
        DSLOG(@"policy: proc_ro band unavailable on this iOS version — skipping csflags relax");
        return;
    }
    uint64_t procRO = kread_ptr(proc + off_proc_p_proc_ro);
    if (!is_kaddr_valid(procRO)) {
        DSLOG(@"policy: proc_ro=%#llx rejected", procRO);
        return;
    }

    uint32_t flags = kread32(procRO + kProcROCsflagsOffset);
    DSLOG(@"policy: p_csflags=0x%08x (LV=%d runtime=%d hard=%d restrict=%d enforcement=%d)",
          flags,
          (flags & kCSRequireLV) != 0,
          (flags & kCSRuntime) != 0,
          (flags & kCSHard) != 0,
          (flags & kCSRestrict) != 0,
          (flags & kCSEnforcement) != 0);

    uint32_t relaxed = flags & ~(kCSRequireLV | kCSRuntime | kCSHard | kCSRestrict | kCSEnforcement);
    relaxed |= kCSDebugged | kCSGetTaskAllow;
    if (relaxed == flags) {
        DSLOG(@"policy: csflags already relaxed");
        return;
    }
    kwrite32(procRO + kProcROCsflagsOffset, relaxed);
    uint32_t readback = kread32(procRO + kProcROCsflagsOffset);
    DSLOG(@"policy: p_csflags -> 0x%08x (readback 0x%08x)", relaxed, readback);
}

#pragma mark - Injection

- (pid_t)resolvePidForTarget:(DSInjectProcess *)target {
    if (target.pid > 0) return target.pid;

    for (NSDictionary *proc in DSReadRunningProcesses()) {
        NSString *path = proc[@"path"];
        if (target.bundlePath.length && [path hasPrefix:target.bundlePath]) {
            return [proc[@"pid"] intValue];
        }
        if (target.executableName.length &&
            [proc[@"name"] isEqualToString:target.executableName]) {
            return [proc[@"pid"] intValue];
        }
    }
    return 0;
}

- (DSInjectResult)injectDylibAtPath:(NSString *)dylibPath into:(DSInjectProcess *)target {
    if (![self environmentReady]) {
        DSLOG(@"inject: environment not ready");
        return DSInjectResultEnvironmentNotReady;
    }
    if (![[NSFileManager defaultManager] fileExistsAtPath:dylibPath]) {
        DSLOG(@"inject: dylib missing at %@", dylibPath);
        return DSInjectResultDylibMissing;
    }

    pid_t pid = [self resolvePidForTarget:target];
    if (pid <= 0) {
        DSLOG(@"inject: %@ is not running", target.displayName);
        return DSInjectResultTargetNotRunning;
    }

    uint64_t proc = proc_find(pid);
    if (!proc) {
        DSLOG(@"inject: proc_find(%d) returned 0", pid);
        return DSInjectResultTargetNotResolved;
    }
    const char *pname = proc_get_p_name(proc);
    DSLOG(@"inject: target pid=%d proc=%#llx comm=%s", pid, proc, pname ?: "?");

    NSString *staged = [self stageDylibAtPath:dylibPath forTarget:target pid:pid];
    if (!staged) return DSInjectResultStageFailed;

    [self relaxTargetCodeSigning:proc];

    DSLOG(@"inject: opening remote-call channel in %s", pname ?: "?");
    g_RC_targetProcOverride = proc;
    int rc = init_remote_call_with_first_exception_timeout(pname ?: target.executableName.UTF8String,
                                                          false, 15000);
    if (rc != 0) {
        RemoteCallInitFailure failure = remote_call_last_init_failure();
        DSLOG(@"inject: channel failed — %s", remote_call_init_failure_description(failure));
        abandon_remote_call();
        return DSInjectResultChannelFailed;
    }
    DSLOG(@"inject: channel open (pid=%d)", remote_call_current_pid());

    uint64_t scratch = remote_call_trojan_mem();
    if (!scratch) {
        DSLOG(@"inject: remote scratch page unavailable");
        destroy_remote_call();
        return DSInjectResultChannelFailed;
    }
    if (!remote_writeStr(scratch, staged.UTF8String)) {
        DSLOG(@"inject: failed to write dylib path into target");
        destroy_remote_call();
        return DSInjectResultStageFailed;
    }

    DSLOG(@"inject: dlopen(%@)", staged);
    uint64_t handle = do_remote_call_stable(10000, "dlopen", scratch,
                                           (uint64_t)(RTLD_NOW | RTLD_GLOBAL),
                                           0, 0, 0, 0, 0, 0);
    DSLOG(@"inject: dlopen -> %#llx", handle);

    if (!handle) {
        uint64_t errPtr = do_remote_call_stable(3000, "dlerror", 0, 0, 0, 0, 0, 0, 0, 0);
        char err[512] = {0};
        if (errPtr && remote_read(errPtr, err, sizeof(err) - 1)) {
            DSLOG(@"inject: dlerror: %s", err);
        } else {
            DSLOG(@"inject: dlerror unreadable (%#llx)", errPtr);
        }
        destroy_remote_call();
        return DSInjectResultDlopenFailed;
    }

    // Optional entry point: lets a payload start itself without constructors.
    uint64_t symbolName = scratch + 0x100;
    if (remote_writeStr(symbolName, "ds_injector_entry")) {
        uint64_t entry = do_remote_call_stable(3000, "dlsym", handle, symbolName,
                                               0, 0, 0, 0, 0, 0);
        DSLOG(@"inject: dlsym(ds_injector_entry) -> %#llx", entry);
        if (entry) {
            uint64_t ret = do_remote_call_stable_addr(8000, entry, "ds_injector_entry",
                                                      handle, 0, 0, 0, 0, 0, 0, 0);
            DSLOG(@"inject: entry returned %#llx", ret);
        }
    }

    destroy_remote_call();
    DSLOG(@"inject: done");
    return DSInjectResultOK;
}

#pragma mark - Teardown

- (void)shutdown {
    if (remote_call_has_local_state()) destroy_remote_call();
    _environmentReady = NO;
}

@end
