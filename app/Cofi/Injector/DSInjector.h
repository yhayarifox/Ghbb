//
//  DSInjector.h
//  BlackSword Injector — runtime dylib injection engine
//
//  The engine uses the DarkSword kernel r/w primitive (Cofi/kexploit) plus the
//  TaskRop remote-call channel (Cofi/TaskRop) to run dlopen() inside a target
//  process. No task_for_pid, no vm_read/vm_write: everything goes through the
//  kernel vm_map.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, DSInjectResult) {
    DSInjectResultOK = 0,
    DSInjectResultEnvironmentNotReady,
    DSInjectResultTargetNotRunning,
    DSInjectResultTargetNotResolved,
    DSInjectResultDylibMissing,
    DSInjectResultStageFailed,
    DSInjectResultChannelFailed,
    DSInjectResultDlopenFailed,
    DSInjectResultEntryFailed,
};

/// One injectable target: an installed application bundle, optionally running.
@interface DSInjectProcess : NSObject
@property (nonatomic, copy) NSString *bundleID;
@property (nonatomic, copy) NSString *displayName;
@property (nonatomic, copy) NSString *executableName;
@property (nonatomic, copy) NSString *bundlePath;
@property (nonatomic, copy, nullable) NSString *dataContainer;
@property (nonatomic, assign) pid_t pid;   // 0 when not running
@property (nonatomic, assign) BOOL system;
- (BOOL)isRunning;
@end

@interface DSInjector : NSObject

+ (instancetype)sharedInjector;

/// Optional sink for engine log lines (called on the calling thread).
@property (nonatomic, copy, nullable) void (^logSink)(NSString *line);

#pragma mark - Environment

/// Runs the kernel exploit, escapes the sandbox and resolves kernel symbols.
- (BOOL)prepareEnvironment;
- (BOOL)environmentReady;

#pragma mark - Discovery

/// Installed app bundles (filesystem scan; no LaunchServices dependency).
- (NSArray<DSInjectProcess *> *)installedApplications;
/// Running processes with a resolvable executable path.
- (NSArray<DSInjectProcess *> *)runningProcesses;

#pragma mark - Dylib library

/// Absolute paths of the dylibs available for injection.
- (NSArray<NSString *> *)dylibLibrary;
/// Copies an imported document into the library directory.
- (nullable NSString *)importDylibFromURL:(NSURL *)url error:(NSError **)error;

#pragma mark - Injection

- (DSInjectResult)injectDylibAtPath:(NSString *)dylibPath
                             into:(DSInjectProcess *)target;

#pragma mark - Teardown

- (void)shutdown;

@end

NS_ASSUME_NONNULL_END
