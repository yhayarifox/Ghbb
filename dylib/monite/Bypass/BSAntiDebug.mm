#import <Foundation/Foundation.h>
#import <objc/runtime.h>

#include "BSAntiDebug.h"
#include "BSPaths.h"
#include "BSRebind.h"

#include <dlfcn.h>
#include <ifaddrs.h>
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

static const char *(*orig_image_name)(uint32_t);
static const char *hook_image_name(uint32_t index) {
    const char *name = orig_image_name ? orig_image_name(index) : NULL;
    if (name && bs_is_own_artifact(name)) return "/usr/lib/libobjc.A.dylib";
    return name;
}

static const struct mach_header *(*orig_image_header)(uint32_t);
static const struct mach_header *hook_image_header(uint32_t index) {
    const char *name = orig_image_name ? orig_image_name(index) : NULL;
    if (name && bs_is_own_artifact(name)) {
        return orig_image_header ? orig_image_header(0) : NULL;
    }
    return orig_image_header ? orig_image_header(index) : NULL;
}

static int (*orig_class_list)(Class *, int);
static int hook_class_list(Class *buffer, int count) {
    int total = orig_class_list ? orig_class_list(buffer, count) : 0;
    if (total <= 0 || !buffer) return total;
    int kept = 0;
    for (int index = 0; index < total; index++) {
        Class candidate = buffer[index];
        if (!candidate) continue;
        const char *image = orig_image_name ? orig_image_name(0) : NULL;
        (void)image;
        const char *name = class_getName(candidate);
        if (name && (strncmp(name, "Monite", 6) == 0 || strncmp(name, "BS", 2) == 0)) continue;
        buffer[kept++] = candidate;
    }
    return kept;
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
        {"_dyld_get_image_name", (void *)hook_image_name, (void **)&orig_image_name},
        {"_dyld_get_image_header", (void *)hook_image_header, (void **)&orig_image_header},
        {"objc_getClassList", (void *)hook_class_list, (void **)&orig_class_list},
        {"objc_getClass", (void *)hook_objc_getClass, (void **)&orig_objc_getClass},
        {"SecCodeCheckValidity", (void *)hook_sec_check, (void **)&orig_sec_check},
        {"SecStaticCodeCheckValidity", (void *)hook_sec_static_check, (void **)&orig_sec_static_check},
    };
    int patched = bs_rebind_symbols(bindings, (int)(sizeof(bindings) / sizeof(bindings[0])));
    silence_datadome();
    return patched;
}
