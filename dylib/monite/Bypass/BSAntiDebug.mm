#import <Foundation/Foundation.h>
#import <objc/runtime.h>

#include "BSAntiDebug.h"
#include "BSPaths.h"
#include "BSRebind.h"

#include <dlfcn.h>
#include <ifaddrs.h>
#include <mach-o/dyld.h>
#include <mach-o/loader.h>
#include <stdint.h>
#include <net/if.h>
#include <string.h>
#include <sys/mount.h>
#include <sys/stat.h>
#include <sys/sysctl.h>
#include <unistd.h>

#ifndef PT_DENY_ATTACH
#define PT_DENY_ATTACH 31
#endif

extern int ptrace(int request, pid_t pid, caddr_t addr, int data);

static int (*orig_ptrace)(int, pid_t, caddr_t, int);
static int hook_ptrace(int request, pid_t pid, caddr_t addr, int data) {
    if (request == PT_DENY_ATTACH) return 0;
    return orig_ptrace ? orig_ptrace(request, pid, addr, data) : -1;
}

static int (*orig_sysctl)(int *, u_int, void *, size_t *, void *, size_t);
static int hook_sysctl(int *name, u_int namelen, void *oldp, size_t *oldlenp, void *newp, size_t newlen) {
    int result = orig_sysctl ? orig_sysctl(name, namelen, oldp, oldlenp, newp, newlen) : -1;
    if (result == 0 && name && namelen == 4 &&
        name[0] == CTL_KERN && name[1] == KERN_PROC && name[2] == KERN_PROC_PID) {
        struct kinfo_proc *info = (struct kinfo_proc *)oldp;
        if (info && oldlenp && *oldlenp >= sizeof(struct kinfo_proc)) {
            info->kp_proc.p_flag &= ~P_TRACED;
        }
    }
    return result;
}

static char *(*orig_getenv)(const char *);
static char *hook_getenv(const char *name) {
    if (!name) return NULL;
    if (strncmp(name, "DYLD_", 5) == 0) return NULL;
    if (strcmp(name, "__MallocStackTrace") == 0) return NULL;
    return orig_getenv ? orig_getenv(name) : NULL;
}

static int (*orig_statfs)(const char *, struct statfs *);
static int hook_statfs(const char *path, struct statfs *buffer) {
    int result = orig_statfs ? orig_statfs(path, buffer) : -1;
    if (result == 0 && buffer) buffer->f_flags |= MNT_ROOTFS;
    return result;
}

static pid_t (*orig_fork)(void);
static pid_t hook_fork(void) { return -1; }

static int (*orig_getifaddrs)(struct ifaddrs **);
static int hook_getifaddrs(struct ifaddrs **list) {
    int result = orig_getifaddrs ? orig_getifaddrs(list) : -1;
    if (result == 0 && list) {
        for (struct ifaddrs *entry = *list; entry; entry = entry->ifa_next) {
            if (entry->ifa_name && strncmp(entry->ifa_name, "utun", 4) == 0) {
                strncpy(entry->ifa_name, "lo0", IFNAMSIZ - 1);
                entry->ifa_name[IFNAMSIZ - 1] = 0;
            }
        }
    }
    return result;
}

/* Image hiding works by index compaction rather than name spoofing: a detector
 * that walks _dyld_image_count() and then asks for header/name/slide i sees a
 * consistent list of game images only. */
static uint32_t (*orig_image_count)(void);
static const char *(*orig_image_name)(uint32_t);
static const struct mach_header *(*orig_image_header)(uint32_t);
static intptr_t (*orig_image_slide)(uint32_t);

#define BS_MAX_IMAGES 1024
static bool g_hidden_image[BS_MAX_IMAGES];
static uint32_t g_hidden_total = 0;
static uint32_t g_scan_count = 0;

static void refresh_image_mask(void) {
    if (!orig_image_count || !orig_image_name) return;
    uint32_t total = orig_image_count();
    if (total > BS_MAX_IMAGES) total = BS_MAX_IMAGES;
    if (total == g_scan_count) return;
    g_hidden_total = 0;
    for (uint32_t index = 0; index < total; index++) {
        const char *name = orig_image_name(index);
        g_hidden_image[index] = (name && bs_is_own_artifact(name));
        if (g_hidden_image[index]) g_hidden_total++;
    }
    g_scan_count = total;
}

static bool visible_index(uint32_t visible, uint32_t *raw) {
    refresh_image_mask();
    uint32_t seen = 0;
    for (uint32_t index = 0; index < g_scan_count; index++) {
        if (g_hidden_image[index]) continue;
        if (seen == visible) { *raw = index; return true; }
        seen++;
    }
    return false;
}

static uint32_t hook_image_count(void) {
    refresh_image_mask();
    return g_scan_count - g_hidden_total;
}

static const char *hook_image_name(uint32_t index) {
    uint32_t raw = 0;
    if (!visible_index(index, &raw)) return NULL;
    return orig_image_name ? orig_image_name(raw) : NULL;
}

static const struct mach_header *hook_image_header(uint32_t index) {
    uint32_t raw = 0;
    if (!visible_index(index, &raw)) return NULL;
    return orig_image_header ? orig_image_header(raw) : NULL;
}

static intptr_t hook_image_slide(uint32_t index) {
    uint32_t raw = 0;
    if (!visible_index(index, &raw)) return 0;
    return orig_image_slide ? orig_image_slide(raw) : 0;
}

/* Classes of the payload live inside the payload's own segments. */
static uintptr_t g_own_low = 0;
static uintptr_t g_own_high = 0;

static void compute_own_range(void) {
    Dl_info info;
    if (!dladdr((void *)&compute_own_range, &info) || !info.dli_fbase) return;
    const struct mach_header_64 *header = (const struct mach_header_64 *)info.dli_fbase;
    const struct load_command *cursor = (const struct load_command *)(header + 1);
    intptr_t slide = 0;
    for (uint32_t index = 0; index < header->ncmds; index++) {
        if (cursor->cmd == LC_SEGMENT_64) {
            const struct segment_command_64 *segment = (const struct segment_command_64 *)cursor;
            if (strcmp(segment->segname, "__TEXT") == 0) {
                slide = (intptr_t)header - (intptr_t)segment->vmaddr;
                break;
            }
        }
        if (cursor->cmdsize == 0) return;
        cursor = (const struct load_command *)((const uint8_t *)cursor + cursor->cmdsize);
    }
    if (slide == 0) return;
    uintptr_t low = UINTPTR_MAX, high = 0;
    cursor = (const struct load_command *)(header + 1);
    for (uint32_t index = 0; index < header->ncmds; index++) {
        if (cursor->cmd == LC_SEGMENT_64) {
            const struct segment_command_64 *segment = (const struct segment_command_64 *)cursor;
            if (segment->vmsize) {
                uintptr_t start = (uintptr_t)slide + (uintptr_t)segment->vmaddr;
                uintptr_t stop = start + segment->vmsize;
                if (start < low) low = start;
                if (stop > high) high = stop;
            }
        }
        if (cursor->cmdsize == 0) return;
        cursor = (const struct load_command *)((const uint8_t *)cursor + cursor->cmdsize);
    }
    g_own_low = low;
    g_own_high = high;
}

static bool bs_class_is_ours(Class candidate) {
    if (!g_own_low) compute_own_range();
    if (!g_own_low) return false;
    uintptr_t address = (uintptr_t)candidate;
    return address >= g_own_low && address < g_own_high;
}

static int (*orig_class_list)(Class *, int);
static int hook_class_list(Class *buffer, int count) {
    int total = orig_class_list ? orig_class_list(buffer, count) : 0;
    if (total <= 0 || !buffer) return total;
    int kept = 0;
    for (int index = 0; index < total; index++) {
        Class candidate = buffer[index];
        if (!candidate) continue;
        const char *name = class_getName(candidate);
        if (name && (strncmp(name, "Monite", 6) == 0 || strncmp(name, "BS", 2) == 0)) continue;
        if (bs_class_is_ours(candidate)) continue;
        buffer[kept++] = candidate;
    }
    return kept;
}

static NSDictionary *(*orig_process_info_env)(id, SEL);
static NSDictionary *hook_process_info_env(id self, SEL _cmd) {
    NSDictionary *env = orig_process_info_env ? orig_process_info_env(self, _cmd) : nil;
    if (!env.count) return env ?: @{};
    NSMutableDictionary *copy = [NSMutableDictionary dictionaryWithCapacity:env.count];
    for (NSString *key in env) {
        if ([key hasPrefix:@"DYLD_"] || [key hasPrefix:@"_SafeMode"] ||
            [key hasPrefix:@"_MSSafeMode"] || [key isEqualToString:@"JAVA_TOOL_OPTIONS"]) {
            continue;
        }
        copy[key] = env[key];
    }
    return copy;
}

static id (*orig_objc_getClass)(const char *);
static id hook_objc_getClass(const char *name) {
    if (name && (strncmp(name, "Monite", 6) == 0)) return NULL;
    return orig_objc_getClass ? orig_objc_getClass(name) : NULL;
}

typedef int32_t OSStatus;
typedef const void *SecCodeRef;
typedef const void *SecStaticCodeRef;
typedef const void *SecRequirementRef;
typedef uint32_t SecCSFlags;

static OSStatus (*orig_sec_check)(SecCodeRef, SecCSFlags, SecRequirementRef);
static OSStatus hook_sec_check(SecCodeRef code, SecCSFlags flags, SecRequirementRef requirement) {
    (void)code; (void)flags; (void)requirement;
    return 0;
}

static OSStatus (*orig_sec_static_check)(SecStaticCodeRef, SecCSFlags, SecRequirementRef);
static OSStatus hook_sec_static_check(SecStaticCodeRef code, SecCSFlags flags, SecRequirementRef requirement) {
    (void)code; (void)flags; (void)requirement;
    return 0;
}

static void noop_method(id self, SEL _cmd) { (void)self; (void)_cmd; }

static void silence_datadome(void) {
    const char *names[] = {"DataDomeSDK", "DataDome", "DDSDK", NULL};
    for (int index = 0; names[index]; index++) {
        Class cls = objc_getClass(names[index]);
        if (!cls) continue;
        unsigned int count = 0;
        Method *methods = class_copyMethodList(object_getClass(cls), &count);
        for (unsigned int method = 0; method < count; method++) {
            const char *name = sel_getName(method_getName(methods[method]));
            if (strstr(name, "ddm_") || strstr(name, "captcha") || strstr(name, "validate")) {
                method_setImplementation(methods[method], (IMP)noop_method);
            }
        }
        free(methods);
    }
}

int bs_install_antidebug(void) {
    BSBinding bindings[] = {
        {"ptrace", (void *)hook_ptrace, (void **)&orig_ptrace},
        {"sysctl", (void *)hook_sysctl, (void **)&orig_sysctl},
        {"getenv", (void *)hook_getenv, (void **)&orig_getenv},
        {"statfs", (void *)hook_statfs, (void **)&orig_statfs},
        {"fork", (void *)hook_fork, (void **)&orig_fork},
        {"getifaddrs", (void *)hook_getifaddrs, (void **)&orig_getifaddrs},
        {"_dyld_image_count", (void *)hook_image_count, (void **)&orig_image_count},
        {"_dyld_get_image_name", (void *)hook_image_name, (void **)&orig_image_name},
        {"_dyld_get_image_header", (void *)hook_image_header, (void **)&orig_image_header},
        {"_dyld_get_image_vmaddr_slide", (void *)hook_image_slide, (void **)&orig_image_slide},
        {"objc_getClassList", (void *)hook_class_list, (void **)&orig_class_list},
        {"objc_getClass", (void *)hook_objc_getClass, (void **)&orig_objc_getClass},
        {"SecCodeCheckValidity", (void *)hook_sec_check, (void **)&orig_sec_check},
        {"SecStaticCodeCheckValidity", (void *)hook_sec_static_check, (void **)&orig_sec_static_check},
    };
    Method env_method = class_getInstanceMethod([NSProcessInfo class], @selector(environment));
    if (env_method) {
        orig_process_info_env = (NSDictionary *(*)(id, SEL))method_setImplementation(
            env_method, (IMP)hook_process_info_env);
    }
    int patched = bs_rebind_symbols(bindings, (int)(sizeof(bindings) / sizeof(bindings[0])));
    silence_datadome();
    return patched;
}
