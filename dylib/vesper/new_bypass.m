// new_bypass.m — runtime hiding, clean-container redirect and protocol gates.
#import "new_bypass.h"
#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#import <objc/message.h>
#import <sys/sysctl.h>
#import <sys/types.h>
#import <sys/stat.h>
#import <sys/fcntl.h>
#import <sys/mount.h>
#import <dirent.h>
#import <unistd.h>
#import <stdlib.h>
#import <limits.h>
#import <string.h>
#import <stdio.h>
#import <stdint.h>
#import <errno.h>
#import <strings.h>
#import <sys/syscall.h>
#import <dlfcn.h>
#import <pthread.h>
#import <stdarg.h>
#import <sys/time.h>
#import <time.h>
#import <ifaddrs.h>
#import <net/if.h>
#import <mach/mach.h>
#import <mach/task_info.h>
#import <mach/vm_map.h>
#import <mach-o/dyld.h>
#import <mach-o/loader.h>
#import <CommonCrypto/CommonCrypto.h>
#import "fishhook.h"
#include "hook/hook.h"

// Clean-container redirect state is owned by hook.c.
extern char g_bundle_path[1024];
extern char g_clean_prefix[1024];

#ifndef PT_DENY_ATTACH
#define PT_DENY_ATTACH 31
#endif
#ifndef ENOATTR
#define ENOATTR 93
#endif
#ifndef P_TRACED
#define P_TRACED 0x00000800
#endif
extern int ptrace(int request, pid_t pid, caddr_t addr, int data);

// ---------- original function pointers (fishhook fills these) ----------
static int      (*orig_stat)(const char *, struct stat *) = NULL;
static int      (*orig_lstat)(const char *, struct stat *) = NULL;
static int      (*orig_fstat)(int, struct stat *) = NULL;
static int      (*orig_fstatat)(int, const char *, struct stat *, int) = NULL;
static int      (*orig_stat64)(const char *, void *) = NULL;
static int      (*orig_lstat64)(const char *, void *) = NULL;
static int      (*orig_fstatat64)(int, const char *, void *, int) = NULL;
static int      (*orig_statfs)(const char *, struct statfs *) = NULL;
static int      (*orig_access)(const char *, int) = NULL;
static int      (*orig_faccessat)(int, const char *, int, int) = NULL;
static int      (*orig_open)(const char *, int, ...) = NULL;
static int      (*orig_openat)(int, const char *, int, ...) = NULL;
static int      (*orig_open_dprotected_np)(const char *, int, mode_t, int, int) = NULL;
static FILE    *(*orig_fopen)(const char *, const char *) = NULL;
static int      (*orig_fclose)(FILE *) = NULL;
static int      (*orig_close)(int) = NULL;
static ssize_t  (*orig_write)(int, const void *, size_t) = NULL;
static int      (*orig_mkdir)(const char *, mode_t) = NULL;
static int      (*orig_rmdir)(const char *) = NULL;
static int      (*orig_rename)(const char *, const char *) = NULL;
static int      (*orig_unlink)(const char *) = NULL;
static long     (*orig_syscall)(long, ...) = NULL;
static char    *(*orig_getenv)(const char *) = NULL;
static FILE    *(*orig_freopen)(const char *, const char *, FILE *) = NULL;
static int      (*orig_fcntl)(int, int, ...) = NULL;
static DIR     *(*orig_opendir)(const char *) = NULL;
static struct dirent *(*orig_readdir)(DIR *) = NULL;
static int      (*orig_closedir)(DIR *) = NULL;
static ssize_t  (*orig_readlink)(const char *, char *, size_t) = NULL;
static char    *(*orig_realpath)(const char *, char *) = NULL;
static int      (*orig_getattrlist)(const char *, void *, void *, size_t, unsigned long) = NULL;
static ssize_t  (*orig_getxattr)(const char *, const char *, void *, size_t, uint32_t, int) = NULL;
static ssize_t  (*orig_listxattr)(const char *, char *, size_t, int) = NULL;
static int      (*orig_getifaddrs)(struct ifaddrs **) = NULL;
static int      (*orig_ptrace)(int, pid_t, caddr_t, int) = NULL;
static int      (*orig_sysctl)(int *, u_int, void *, size_t *, void *, size_t) = NULL;
static int      (*orig_sysctlbyname)(const char *, void *, size_t *, void *, size_t) = NULL;
static int      (*orig_task_info)(mach_port_t, task_flavor_t, task_info_t, mach_msg_type_number_t *) = NULL;
static pid_t    (*orig_getppid)(void) = NULL;
static pid_t    (*orig_fork)(void) = NULL;
static unsigned char *(*orig_CC_MD5)(const void *, CC_LONG, unsigned char *) = NULL;
static unsigned char *(*orig_CC_SHA1)(const void *, CC_LONG, unsigned char *) = NULL;
static unsigned char *(*orig_CC_SHA256)(const void *, CC_LONG, unsigned char *) = NULL;
static uint32_t (*orig_dyld_image_count)(void) = NULL;
static const char *(*orig_dyld_get_image_name)(uint32_t) = NULL;
static const struct mach_header *(*orig_dyld_get_image_header)(uint32_t) = NULL;
static intptr_t (*orig_dyld_get_image_vmaddr_slide)(uint32_t) = NULL;
static int      (*orig_dladdr)(const void *, Dl_info *) = NULL;
static void    *(*orig_dlopen)(const char *, int) = NULL;
static void    *(*orig_dlsym)(void *, const char *) = NULL;
static void     (*orig_dyld_register_add)(void (*)(const struct mach_header *, intptr_t)) = NULL;
static void     (*orig_dyld_register_remove)(void (*)(const struct mach_header *, intptr_t)) = NULL;
static kern_return_t (*orig_vm_read_overwrite)(vm_map_read_t, vm_address_t, vm_size_t, vm_address_t, vm_size_t *) = NULL;
static kern_return_t (*orig_mach_vm_read_overwrite)(vm_map_read_t, uint64_t, uint64_t, uint64_t, uint64_t *) = NULL;
static kern_return_t (*orig_vm_read)(vm_map_t, vm_address_t, vm_size_t, vm_offset_t *, mach_msg_type_number_t *) = NULL;
static const char **(*orig_objc_copyImageNames)(uint32_t *) = NULL;
static int      (*orig_objc_getClassList)(Class *, int) = NULL;
static Class   *(*orig_objc_copyClassList)(unsigned int *) = NULL;
static Class    (*orig_objc_getClass)(const char *) = NULL;
static Class    (*orig_objc_lookUpClass)(const char *) = NULL;
static Class    (*orig_objc_getMetaClass)(const char *) = NULL;
static IMP      (*orig_method_getImplementation)(Method) = NULL;
static IMP      (*orig_class_getMethodImplementation)(Class, SEL) = NULL;

// ---------- XOR-obfuscated strings (key 0xA7, decoded once at install) ----------
static const unsigned char xs_cache_seg[7] = {
    0x89, 0xC4, 0xC6, 0xC4, 0xCF, 0xC2, 0xA7
};

static const unsigned char xs_vesper_seg[7] = {
    0xD1, 0xC2, 0xD4, 0xD7, 0xC2, 0xD5, 0xA7
};

static const unsigned char xs_bypass_seg[7] = {
    0xC5, 0xDE, 0xD7, 0xC6, 0xD4, 0xD4, 0xA7
};

static const unsigned char xs_payload_name[19] = {
    0xCB, 0xCE, 0xC5, 0xE1, 0xE1, 0xF5, 0xD2, 0xC9, 0xD3, 0xCE, 0xCA, 0xC2,
    0x89, 0xC3, 0xDE, 0xCB, 0xCE, 0xC5, 0xA7
};

static const unsigned char xs_old_payload_name[17] = {
    0xE5, 0xCB, 0xC6, 0xC4, 0xCC, 0xF4, 0xD0, 0xC8, 0xD5, 0xC3, 0x89, 0xC3,
    0xDE, 0xCB, 0xCE, 0xC5, 0xA7
};

static const unsigned char xs_jb_paths[846] = {
    0x88, 0xE6, 0xD7, 0xD7, 0xCB, 0xCE, 0xC4, 0xC6, 0xD3, 0xCE, 0xC8, 0xC9,
    0xD4, 0x88, 0xE4, 0xDE, 0xC3, 0xCE, 0xC6, 0x89, 0xC6, 0xD7, 0xD7, 0xA7,
    0x88, 0xE6, 0xD7, 0xD7, 0xCB, 0xCE, 0xC4, 0xC6, 0xD3, 0xCE, 0xC8, 0xC9,
    0xD4, 0x88, 0xF4, 0xCE, 0xCB, 0xC2, 0xC8, 0x89, 0xC6, 0xD7, 0xD7, 0xA7,
    0x88, 0xE6, 0xD7, 0xD7, 0xCB, 0xCE, 0xC4, 0xC6, 0xD3, 0xCE, 0xC8, 0xC9,
    0xD4, 0x88, 0xFD, 0xC2, 0xC5, 0xD5, 0xC6, 0x89, 0xC6, 0xD7, 0xD7, 0xA7,
    0x88, 0xE6, 0xD7, 0xD7, 0xCB, 0xCE, 0xC4, 0xC6, 0xD3, 0xCE, 0xC8, 0xC9,
    0xD4, 0x88, 0xEE, 0xC9, 0xD4, 0xD3, 0xC6, 0xCB, 0xCB, 0xC2, 0xD5, 0x89,
    0xC6, 0xD7, 0xD7, 0xA7, 0x88, 0xE6, 0xD7, 0xD7, 0xCB, 0xCE, 0xC4, 0xC6,
    0xD3, 0xCE, 0xC8, 0xC9, 0xD4, 0x88, 0xE1, 0xCE, 0xCB, 0xDD, 0xC6, 0x89,
    0xC6, 0xD7, 0xD7, 0xA7, 0x88, 0xEB, 0xCE, 0xC5, 0xD5, 0xC6, 0xD5, 0xDE,
    0x88, 0xEA, 0xC8, 0xC5, 0xCE, 0xCB, 0xC2, 0xF4, 0xD2, 0xC5, 0xD4, 0xD3,
    0xD5, 0xC6, 0xD3, 0xC2, 0x88, 0xEA, 0xC8, 0xC5, 0xCE, 0xCB, 0xC2, 0xF4,
    0xD2, 0xC5, 0xD4, 0xD3, 0xD5, 0xC6, 0xD3, 0xC2, 0x89, 0xC3, 0xDE, 0xCB,
    0xCE, 0xC5, 0xA7, 0x88, 0xEB, 0xCE, 0xC5, 0xD5, 0xC6, 0xD5, 0xDE, 0x88,
    0xEA, 0xC8, 0xC5, 0xCE, 0xCB, 0xC2, 0xF4, 0xD2, 0xC5, 0xD4, 0xD3, 0xD5,
    0xC6, 0xD3, 0xC2, 0x88, 0xE3, 0xDE, 0xC9, 0xC6, 0xCA, 0xCE, 0xC4, 0xEB,
    0xCE, 0xC5, 0xD5, 0xC6, 0xD5, 0xCE, 0xC2, 0xD4, 0xA7, 0x88, 0xEB, 0xCE,
    0xC5, 0xD5, 0xC6, 0xD5, 0xDE, 0x88, 0xE1, 0xD5, 0xC6, 0xCA, 0xC2, 0xD0,
    0xC8, 0xD5, 0xCC, 0xD4, 0x88, 0xE4, 0xDE, 0xC3, 0xCE, 0xC6, 0xF4, 0xD2,
    0xC5, 0xD4, 0xD3, 0xD5, 0xC6, 0xD3, 0xC2, 0x89, 0xC1, 0xD5, 0xC6, 0xCA,
    0xC2, 0xD0, 0xC8, 0xD5, 0xCC, 0xA7, 0x88, 0xC5, 0xCE, 0xC9, 0x88, 0xC5,
    0xC6, 0xD4, 0xCF, 0xA7, 0x88, 0xC5, 0xCE, 0xC9, 0x88, 0xD4, 0xCF, 0xA7,
    0x88, 0xD2, 0xD4, 0xD5, 0x88, 0xD4, 0xC5, 0xCE, 0xC9, 0x88, 0xD4, 0xD4,
    0xCF, 0xC3, 0xA7, 0x88, 0xC2, 0xD3, 0xC4, 0x88, 0xC6, 0xD7, 0xD3, 0xA7,
    0x88, 0xC2, 0xD3, 0xC4, 0x88, 0xD4, 0xD4, 0xCF, 0xA7, 0x88, 0xD2, 0xD4,
    0xD5, 0x88, 0xC5, 0xCE, 0xC9, 0x88, 0xD4, 0xD4, 0xCF, 0xA7, 0x88, 0xD2,
    0xD4, 0xD5, 0x88, 0xCB, 0xCE, 0xC5, 0xC2, 0xDF, 0xC2, 0xC4, 0x88, 0xD4,
    0xD4, 0xCF, 0xC3, 0x8A, 0xCC, 0xC2, 0xDE, 0xC0, 0xC2, 0xC9, 0x8A, 0xD0,
    0xD5, 0xC6, 0xD7, 0xD7, 0xC2, 0xD5, 0xA7, 0x88, 0xD7, 0xD5, 0xCE, 0xD1,
    0xC6, 0xD3, 0xC2, 0x88, 0xD1, 0xC6, 0xD5, 0x88, 0xCB, 0xCE, 0xC5, 0x88,
    0xC6, 0xD7, 0xD3, 0x88, 0xA7, 0x88, 0xD1, 0xC6, 0xD5, 0x88, 0xCB, 0xCE,
    0xC5, 0x88, 0xC4, 0xDE, 0xC3, 0xCE, 0xC6, 0xA7, 0x88, 0xD1, 0xC6, 0xD5,
    0x88, 0xC4, 0xC6, 0xC4, 0xCF, 0xC2, 0x88, 0xC6, 0xD7, 0xD3, 0xA7, 0x88,
    0xD1, 0xC6, 0xD5, 0x88, 0xCB, 0xCE, 0xC5, 0x88, 0xC3, 0xD7, 0xCC, 0xC0,
    0xA7, 0x88, 0xD7, 0xD5, 0xCE, 0xD1, 0xC6, 0xD3, 0xC2, 0x88, 0xD1, 0xC6,
    0xD5, 0x88, 0xCB, 0xCE, 0xC5, 0x88, 0xC3, 0xD7, 0xCC, 0xC0, 0xA7, 0x88,
    0xD1, 0xC6, 0xD5, 0x88, 0xCB, 0xCE, 0xC5, 0x88, 0xC3, 0xD7, 0xCC, 0xC0,
    0x88, 0xD4, 0xD3, 0xC6, 0xD3, 0xD2, 0xD4, 0xA7, 0x88, 0x89, 0xCE, 0xC9,
    0xD4, 0xD3, 0xC6, 0xCB, 0xCB, 0xC2, 0xC3, 0xF8, 0xD2, 0xC9, 0xC4, 0x97,
    0xD1, 0xC2, 0xD5, 0xA7, 0x88, 0x89, 0xC5, 0xC8, 0xC8, 0xD3, 0xD4, 0xD3,
    0xD5, 0xC6, 0xD7, 0xD7, 0xC2, 0xC3, 0xF8, 0xC2, 0xCB, 0xC2, 0xC4, 0xD3,
    0xD5, 0xC6, 0xA7, 0x88, 0xCD, 0xC5, 0x88, 0xA7, 0x88, 0xD1, 0xC6, 0xD5,
    0x88, 0xCD, 0xC5, 0xA7, 0x88, 0xD2, 0xD4, 0xD5, 0x88, 0xCB, 0xCE, 0xC5,
    0x88, 0xCB, 0xCE, 0xC5, 0xD4, 0xD2, 0xC5, 0xD4, 0xD3, 0xCE, 0xD3, 0xD2,
    0xD3, 0xC2, 0x89, 0xC3, 0xDE, 0xCB, 0xCE, 0xC5, 0xA7, 0x88, 0xD2, 0xD4,
    0xD5, 0x88, 0xCB, 0xCE, 0xC5, 0x88, 0xCB, 0xCE, 0xC5, 0xCD, 0xC6, 0xCE,
    0xCB, 0xC5, 0xD5, 0xC2, 0xC6, 0xCC, 0x89, 0xC3, 0xDE, 0xCB, 0xCE, 0xC5,
    0xA7, 0x88, 0xD2, 0xD4, 0xD5, 0x88, 0xCB, 0xCE, 0xC5, 0x88, 0xCB, 0xCE,
    0xC5, 0xCF, 0xC8, 0xC8, 0xCC, 0xC2, 0xD5, 0x89, 0xC3, 0xDE, 0xCB, 0xCE,
    0xC5, 0xA7, 0x88, 0xD2, 0xD4, 0xD5, 0x88, 0xCB, 0xCE, 0xC5, 0x88, 0xCB,
    0xCE, 0xC5, 0xC2, 0xCB, 0xCB, 0xC2, 0xCC, 0xCE, 0xD3, 0x89, 0xC3, 0xDE,
    0xCB, 0xCE, 0xC5, 0xA7, 0x88, 0xD2, 0xD4, 0xD5, 0x88, 0xCB, 0xCE, 0xC5,
    0x88, 0xCB, 0xCE, 0xC5, 0xD4, 0xD2, 0xC5, 0xD4, 0xD3, 0xD5, 0xC6, 0xD3,
    0xC2, 0x89, 0xC3, 0xDE, 0xCB, 0xCE, 0xC5, 0xA7, 0x88, 0xD2, 0xD4, 0xD5,
    0x88, 0xCB, 0xCE, 0xC5, 0x88, 0xF3, 0xD0, 0xC2, 0xC6, 0xCC, 0xEE, 0xC9,
    0xCD, 0xC2, 0xC4, 0xD3, 0xA7, 0x88, 0xD2, 0xD4, 0xD5, 0x88, 0xCB, 0xCE,
    0xC5, 0x88, 0xF3, 0xD0, 0xC2, 0xC6, 0xCC, 0xEB, 0xC8, 0xC6, 0xC3, 0xC2,
    0xD5, 0x89, 0xC3, 0xDE, 0xCB, 0xCE, 0xC5, 0xA7, 0x88, 0xD2, 0xD4, 0xD5,
    0x88, 0xCB, 0xCE, 0xC5, 0xC2, 0xDF, 0xC2, 0xC4, 0x88, 0xC2, 0xCB, 0xCB,
    0xC2, 0xCC, 0xCE, 0xD3, 0xA7, 0x88, 0xD7, 0xD5, 0xCE, 0xD1, 0xC6, 0xD3,
    0xC2, 0x88, 0xD1, 0xC6, 0xD5, 0x88, 0xCA, 0xC8, 0xC5, 0xCE, 0xCB, 0xC2,
    0x88, 0xEB, 0xCE, 0xC5, 0xD5, 0xC6, 0xD5, 0xDE, 0x88, 0xF4, 0xCE, 0xCB,
    0xC2, 0xC8, 0xA7, 0x88, 0xD1, 0xC6, 0xD5, 0x88, 0xCA, 0xC8, 0xC5, 0xCE,
    0xCB, 0xC2, 0x88, 0xEB, 0xCE, 0xC5, 0xD5, 0xC6, 0xD5, 0xDE, 0x88, 0xF4,
    0xCE, 0xCB, 0xC2, 0xC8, 0xA7, 0x88, 0xD7, 0xD5, 0xCE, 0xD1, 0xC6, 0xD3,
    0xC2, 0x88, 0xD1, 0xC6, 0xD5, 0x88, 0xCA, 0xC8, 0xC5, 0xCE, 0xCB, 0xC2,
    0x88, 0xEB, 0xCE, 0xC5, 0xD5, 0xC6, 0xD5, 0xDE, 0x88, 0xFD, 0xC2, 0xC5,
    0xD5, 0xC6, 0xA7, 0x88, 0xD1, 0xC6, 0xD5, 0x88, 0xCA, 0xC8, 0xC5, 0xCE,
    0xCB, 0xC2, 0x88, 0xEB, 0xCE, 0xC5, 0xD5, 0xC6, 0xD5, 0xDE, 0x88, 0xFD,
    0xC2, 0xC5, 0xD5, 0xC6, 0xA7, 0xA7
};

static const unsigned char xs_hidden_names[235] = {
    0xE4, 0xDE, 0xC3, 0xCE, 0xC6, 0xA7, 0xF4, 0xCE, 0xCB, 0xC2, 0xC8, 0xA7,
    0xFD, 0xC2, 0xC5, 0xD5, 0xC6, 0xA7, 0xEE, 0xC9, 0xD4, 0xD3, 0xC6, 0xCB,
    0xCB, 0xC2, 0xD5, 0xA7, 0xE1, 0xCE, 0xCB, 0xDD, 0xC6, 0xA7, 0xD4, 0xD2,
    0xC5, 0xD4, 0xD3, 0xD5, 0xC6, 0xD3, 0xC2, 0xA7, 0xF4, 0xD2, 0xC5, 0xD4,
    0xD3, 0xD5, 0xC6, 0xD3, 0xC2, 0xA7, 0xD4, 0xD2, 0xC5, 0xD4, 0xD3, 0xCE,
    0xD3, 0xD2, 0xD3, 0xC2, 0xA7, 0xC2, 0xCB, 0xCB, 0xC2, 0xCC, 0xCE, 0xD3,
    0xA7, 0xF3, 0xD0, 0xC2, 0xC6, 0xCC, 0xEE, 0xC9, 0xCD, 0xC2, 0xC4, 0xD3,
    0xA7, 0xF3, 0xD0, 0xC2, 0xC6, 0xCC, 0xEB, 0xC8, 0xC6, 0xC3, 0xC2, 0xD5,
    0xA7, 0xCB, 0xCE, 0xC5, 0xCF, 0xC8, 0xC8, 0xCC, 0xC2, 0xD5, 0xA7, 0xC3,
    0xD7, 0xCC, 0xC0, 0xA7, 0xC6, 0xD7, 0xD3, 0xA7, 0xC4, 0xDE, 0xC3, 0xCE,
    0xC6, 0xA7, 0x89, 0xCE, 0xC9, 0xD4, 0xD3, 0xC6, 0xCB, 0xCB, 0xC2, 0xC3,
    0xF8, 0xD2, 0xC9, 0xC4, 0x97, 0xD1, 0xC2, 0xD5, 0xA7, 0x89, 0xC5, 0xC8,
    0xC8, 0xD3, 0xD4, 0xD3, 0xD5, 0xC6, 0xD7, 0xD7, 0xC2, 0xC3, 0xF8, 0xC2,
    0xCB, 0xC2, 0xC4, 0xD3, 0xD5, 0xC6, 0xA7, 0x89, 0xC4, 0xC6, 0xC4, 0xCF,
    0xC2, 0xA7, 0xCB, 0xCE, 0xC5, 0xE1, 0xE1, 0xF5, 0xD2, 0xC9, 0xD3, 0xCE,
    0xCA, 0xC2, 0x89, 0xC3, 0xDE, 0xCB, 0xCE, 0xC5, 0xA7, 0xE5, 0xCB, 0xC6,
    0xC4, 0xCC, 0xF4, 0xD0, 0xC8, 0xD5, 0xC3, 0x89, 0xC3, 0xDE, 0xCB, 0xCE,
    0xC5, 0xA7, 0xD1, 0xC2, 0xD4, 0xD7, 0xC2, 0xD5, 0xA7, 0xF1, 0xC2, 0xD4,
    0xD7, 0xC2, 0xD5, 0xA7, 0xC5, 0xDE, 0xD7, 0xC6, 0xD4, 0xD4, 0xA7, 0xE5,
    0xDE, 0xD7, 0xC6, 0xD4, 0xD4, 0xA7, 0xA7
};

static const unsigned char xs_hidden_substr[142] = {
    0xCB, 0xCE, 0xC5, 0xE1, 0xE1, 0xF5, 0xD2, 0xC9, 0xD3, 0xCE, 0xCA, 0xC2,
    0xA7, 0xE5, 0xCB, 0xC6, 0xC4, 0xCC, 0xF4, 0xD0, 0xC8, 0xD5, 0xC3, 0xA7,
    0xC5, 0xDE, 0xD7, 0xC6, 0xD4, 0xD4, 0xA7, 0xE5, 0xDE, 0xD7, 0xC6, 0xD4,
    0xD4, 0xA7, 0xD1, 0xC2, 0xD4, 0xD7, 0xC2, 0xD5, 0xA7, 0xF1, 0xC2, 0xD4,
    0xD7, 0xC2, 0xD5, 0xA7, 0xE1, 0xCB, 0xD2, 0xC8, 0xD5, 0xCE, 0xD3, 0xC2,
    0xA7, 0xEA, 0xF4, 0xEF, 0xC8, 0xC8, 0xCC, 0xA7, 0xE3, 0xC8, 0xC5, 0xC5,
    0xDE, 0xA7, 0xF4, 0xD2, 0xC5, 0xEF, 0xC8, 0xC8, 0xCC, 0xA7, 0xF4, 0xD2,
    0xC5, 0xD4, 0xD3, 0xCE, 0xD3, 0xD2, 0xD3, 0xC2, 0xA7, 0xC2, 0xCB, 0xCB,
    0xC2, 0xCC, 0xCE, 0xD3, 0xA7, 0xCB, 0xCE, 0xC5, 0xCF, 0xC8, 0xC8, 0xCC,
    0xC2, 0xD5, 0xA7, 0xD4, 0xD2, 0xC5, 0xD4, 0xD3, 0xD5, 0xC6, 0xD3, 0xC2,
    0xA7, 0xCB, 0xCE, 0xC5, 0xD4, 0xD2, 0xC5, 0xD4, 0xD3, 0xD5, 0xC6, 0xD3,
    0xC2, 0xA7, 0x89, 0xC4, 0xC6, 0xC4, 0xCF, 0xC2, 0xA7, 0xA7
};

static char g_cache_seg[sizeof(xs_cache_seg)];
static char g_vesper_seg[sizeof(xs_vesper_seg)];
static char g_bypass_seg[sizeof(xs_bypass_seg)];
static char g_payload_name[sizeof(xs_payload_name)];
static char g_old_payload_name[sizeof(xs_old_payload_name)];
static char g_jb_paths[sizeof(xs_jb_paths)];
static char g_hidden_names[sizeof(xs_hidden_names)];
static char g_hidden_substr[sizeof(xs_hidden_substr)];

static void xs_decode(char *dst, const unsigned char *src, size_t n) {
    for (size_t i = 0; i < n; i++) dst[i] = (char)(src[i] ^ 0xA7u);
    if (n) dst[n - 1] = '\0';
}

static void strings_init(void) {
    xs_decode(g_cache_seg, xs_cache_seg, sizeof(xs_cache_seg));
    xs_decode(g_vesper_seg, xs_vesper_seg, sizeof(xs_vesper_seg));
    xs_decode(g_bypass_seg, xs_bypass_seg, sizeof(xs_bypass_seg));
    xs_decode(g_payload_name, xs_payload_name, sizeof(xs_payload_name));
    xs_decode(g_old_payload_name, xs_old_payload_name, sizeof(xs_old_payload_name));
    xs_decode(g_jb_paths, xs_jb_paths, sizeof(xs_jb_paths));
    xs_decode(g_hidden_names, xs_hidden_names, sizeof(xs_hidden_names));
    xs_decode(g_hidden_substr, xs_hidden_substr, sizeof(xs_hidden_substr));
}

// ---------- self image tracking ----------
static const struct mach_header *g_self_header = NULL;
static uintptr_t g_self_min = 0;
static uintptr_t g_self_max = 0;
static char g_self_path[1024] = {0};

static void cache_self_image(void) {
    if (g_self_header) return;
    Dl_info info;
    if (!dladdr((const void *)&cache_self_image, &info) || !info.dli_fbase) return;
    g_self_header = (const struct mach_header *)info.dli_fbase;
    if (info.dli_fname) {
        strncpy(g_self_path, info.dli_fname, sizeof(g_self_path) - 1);
        g_self_path[sizeof(g_self_path) - 1] = '\0';
    }

    const struct mach_header_64 *mh = (const struct mach_header_64 *)g_self_header;
    if (mh->magic != MH_MAGIC_64) {
        g_self_min = (uintptr_t)g_self_header;
        g_self_max = g_self_min + 0x1000000;
        return;
    }

    const struct load_command *lc = (const struct load_command *)(mh + 1);
    uintptr_t text_vmaddr = 0;
    for (uint32_t i = 0; i < mh->ncmds; i++) {
        if (lc->cmdsize == 0) break;
        if (lc->cmd == LC_SEGMENT_64) {
            const struct segment_command_64 *seg = (const struct segment_command_64 *)lc;
            if (strcmp(seg->segname, "__TEXT") == 0) {
                text_vmaddr = (uintptr_t)seg->vmaddr;
                break;
            }
        }
        lc = (const struct load_command *)((uintptr_t)lc + lc->cmdsize);
    }
    intptr_t slide = (intptr_t)((uintptr_t)g_self_header - text_vmaddr);

    uintptr_t lo = (uintptr_t)-1, hi = 0;
    lc = (const struct load_command *)(mh + 1);
    for (uint32_t i = 0; i < mh->ncmds; i++) {
        if (lc->cmdsize == 0) break;
        if (lc->cmd == LC_SEGMENT_64) {
            const struct segment_command_64 *seg = (const struct segment_command_64 *)lc;
            uintptr_t s = (uintptr_t)slide + (uintptr_t)seg->vmaddr;
            uintptr_t e = s + (uintptr_t)seg->vmsize;
            if (s < lo) lo = s;
            if (e > hi) hi = e;
        }
        lc = (const struct load_command *)((uintptr_t)lc + lc->cmdsize);
    }
    if (hi > lo) { g_self_min = lo; g_self_max = hi; }
}

static int is_self_addr(const void *addr) {
    uintptr_t a = (uintptr_t)addr;
    if (!g_self_header || !addr) return 0;
    return a >= g_self_min && a < g_self_max;
}

static int is_self_class(Class cls) {
    return cls && is_self_addr((__bridge void *)cls);
}

static uint32_t real_index_for_visible(uint32_t vis) {
    if (!orig_dyld_image_count || !orig_dyld_get_image_header) return vis;
    uint32_t n = orig_dyld_image_count();
    uint32_t out = 0;
    for (uint32_t i = 0; i < n; i++) {
        if (g_self_header && orig_dyld_get_image_header(i) == g_self_header) continue;
        if (out == vis) return i;
        out++;
    }
    return UINT32_MAX;
}

static int self_is_loaded(void) {
    if (!g_self_header || !orig_dyld_image_count || !orig_dyld_get_image_header) return 0;
    uint32_t n = orig_dyld_image_count();
    for (uint32_t i = 0; i < n; i++) {
        if (orig_dyld_get_image_header(i) == g_self_header) return 1;
    }
    return 0;
}

// ---------- path classification ----------
static int is_jb_path(const char *p) {
    if (!p) return 0;
    for (const char *q = g_jb_paths; *q; q += strlen(q) + 1) {
        if (strstr(p, q)) return 1;
    }
    return 0;
}

static int is_hidden_name(const char *p) {
    if (!p || !p[0]) return 0;
    if (g_self_path[0] && strcmp(p, g_self_path) == 0) return 1;
    for (const char *q = g_hidden_names; *q; q += strlen(q) + 1) {
        if (strcmp(p, q) == 0) return 1;
    }
    for (const char *q = g_hidden_substr; *q; q += strlen(q) + 1) {
        if (strstr(p, q)) return 1;
    }
    return 0;
}

static int is_artifact_path(const char *p) {
    if (!p) return 0;
    if (g_cache_seg[0] && strstr(p, g_cache_seg)) return 1;
    if (g_payload_name[0] && strstr(p, g_payload_name)) return 1;
    if (g_old_payload_name[0] && strstr(p, g_old_payload_name)) return 1;
    if (g_vesper_seg[0] && strstr(p, g_vesper_seg)) return 1;
    if (g_bypass_seg[0] && strstr(p, g_bypass_seg)) return 1;
    if (g_self_path[0] && strcmp(p, g_self_path) == 0) return 1;
    return 0;
}

static int is_blocked_path(const char *p) {
    return is_jb_path(p) || is_artifact_path(p);
}

static int is_hidden_env_name(const char *name) {
    if (!name) return 0;
    if (strncmp(name, "DYLD_", 5) == 0) return 1;
    if (strcmp(name, "_SafeMode") == 0 || strcmp(name, "_MSSafeMode") == 0 ||
        strcmp(name, "JAVA_TOOL_OPTIONS") == 0) return 1;
    if (strstr(name, "JAIL") || strstr(name, "Jail") || strstr(name, "SUBSTRATE") ||
        strstr(name, "SUBSTITUTE") || strstr(name, "ELLEKIT") || strstr(name, "FRIDA") ||
        strstr(name, "JB_") || strcasecmp(name, "jbroot") == 0 ||
        strcasecmp(name, "jbrand") == 0) return 1;
    return is_hidden_name(name);
}

// ---------- clean container redirect ----------
// The clean container at <bundle>/.cache/FreeFire.app holds only the pristine
// copies of files the build patches or removes in the live bundle (the four
// Mach-O images and the _CodeSignature files). Everything else is read from
// the live bundle so hotfix downloads and their read-backs see each other.
static void cache_clean_paths(void) {
    NSString *bundle = [[NSBundle mainBundle] bundlePath];
    if (!bundle) return;
    const char *b = bundle.UTF8String;
    if (!b) return;
    strncpy(g_bundle_path, b, sizeof(g_bundle_path) - 1);
    g_bundle_path[sizeof(g_bundle_path) - 1] = '\0';
    snprintf(g_clean_prefix, sizeof(g_clean_prefix), "%s/%s/FreeFire.app",
             g_bundle_path, g_cache_seg);
}

// Redirect only when the clean container actually owns the path: regular
// files (the patched Mach-Os and stripped _CodeSignature files), or a
// directory that no longer exists in the live bundle. A missing clean file
// means the live bundle is authoritative. Without this, a file the game
// writes under the bundle is read back from the build-time clean copy
// instead of the newly written live file, which ends in a SaveFailed on the
// login hotfix flow (BUG-031).
static int redirect_path(const char *p, char *out, size_t outlen) {
    if (!p || !g_bundle_path[0] || !g_clean_prefix[0]) return 0;
    if (is_blocked_path(p)) return 0;
    if (!strstr(p, g_bundle_path)) return 0;
    if (g_cache_seg[0] && strstr(p, g_cache_seg)) return 0;
    if (!redirect_to_clean_c(p, out, outlen)) return 0;
    if (!orig_lstat) return 0;
    struct stat cs;
    if (orig_lstat(out, &cs) != 0) return 0;
    if (S_ISREG(cs.st_mode)) return 1;
    if (S_ISDIR(cs.st_mode)) {
        struct stat ls;
        if (orig_lstat(p, &ls) != 0) return 1;
    }
    return 0;
}

static void unredirect_path(char *buf, size_t cap) {
    if (!buf || !cap || !g_clean_prefix[0] || !g_bundle_path[0]) return;
    size_t n = 0;
    while (n < cap && buf[n]) n++;
    if (n == cap) return;
    char *hit = strstr(buf, g_clean_prefix);
    if (!hit) return;
    size_t pre = (size_t)(hit - buf);
    size_t old_len = strlen(g_clean_prefix);
    size_t new_len = strlen(g_bundle_path);
    if (pre + old_len > n) return;
    size_t rest = n - pre - old_len;
    if (pre + new_len + rest + 1 > cap) return;
    memmove(hit + new_len, hit + old_len, rest + 1);
    memcpy(hit, g_bundle_path, new_len);
}

static int flags_are_write(int f) {
    int mask = O_WRONLY | O_RDWR | O_CREAT | O_TRUNC | O_APPEND;
    return (f & mask) != 0;
}

static int mode_is_write(const char *m) {
    if (!m) return 0;
    return strchr(m, 'w') != NULL || strchr(m, 'a') != NULL || strchr(m, '+') != NULL;
}

// ---------- BUG-032 hotfix diagnostics ----------
// Diagnostic-only instrumentation for the login hotfix SaveFailed failure.
// Events on hotfix/container paths are appended to Documents/bs_diag.log.
// No filesystem behaviour changes: the real calls still do the work, errno is
// restored around every log line, and the logger talks to libc through raw
// pointers resolved before fishhook rebinds so it cannot recurse.
#define DIAG_LOG_CAP (2 * 1024 * 1024)
#define DIAG_FD_SLOTS 64
#define DIAG_TAG_LEN 160

typedef struct diag_fd_slot {
    int fd;
    unsigned long long writes;
    unsigned long long bytes;
    unsigned long long next_report;
    char tag[DIAG_TAG_LEN];
} diag_fd_slot;

static char g_diag_log_path[1024];
static char g_home_prefix[1024];
static int g_diag_ready = 0;
static int g_diag_capped = 0;
static volatile int g_diag_bytes = 0;
static volatile int g_diag_tracked = 0;
static diag_fd_slot g_diag_fds[DIAG_FD_SLOTS];
static pthread_mutex_t g_diag_fd_lock = PTHREAD_MUTEX_INITIALIZER;
static int (*diag_open_fn)(const char *, int, ...) = NULL;
static ssize_t (*diag_write_fn)(int, const void *, size_t) = NULL;
static int (*diag_close_fn)(int) = NULL;
static int (*diag_statfs_fn)(const char *, struct statfs *) = NULL;
static int (*diag_chmod_fn)(const char *, mode_t) = NULL;
static __thread int tl_diag_busy = 0;

static void diag_append_raw(const char *line, size_t n) {
    if (!diag_open_fn || !diag_write_fn || !diag_close_fn || !g_diag_log_path[0]) return;
    if (__sync_fetch_and_add(&g_diag_bytes, (int)n) + (int)n <= DIAG_LOG_CAP) {
        int fd = diag_open_fn(g_diag_log_path, O_WRONLY | O_CREAT | O_APPEND, 0644);
        if (fd >= 0) {
            (void)diag_write_fn(fd, line, n);
            diag_close_fn(fd);
        }
    } else if (!g_diag_capped) {
        g_diag_capped = 1;
        static const char tail[] = "[bs_diag log capped at 2 MiB]\n";
        int fd = diag_open_fn(g_diag_log_path, O_WRONLY | O_CREAT | O_APPEND, 0644);
        if (fd >= 0) {
            (void)diag_write_fn(fd, tail, sizeof(tail) - 1);
            diag_close_fn(fd);
        }
    }
}

static void diag_log(const char *fmt, ...) {
    if (!g_diag_ready || tl_diag_busy) return;
    int saved_errno = errno;
    tl_diag_busy = 1;
    char line[3072];
    struct timeval tv;
    struct tm tmv;
    memset(&tv, 0, sizeof(tv));
    memset(&tmv, 0, sizeof(tmv));
    gettimeofday(&tv, NULL);
    localtime_r(&tv.tv_sec, &tmv);
    int off = snprintf(line, sizeof(line), "[%02d:%02d:%02d.%03d pid=%d] ",
                       tmv.tm_hour, tmv.tm_min, tmv.tm_sec,
                       (int)(tv.tv_usec / 1000), (int)getpid());
    if (off < 0) off = 0;
    if ((size_t)off < sizeof(line) - 2) {
        va_list ap;
        va_start(ap, fmt);
        int rem = (int)(sizeof(line) - (size_t)off - 1);
        int n = vsnprintf(line + off, (size_t)rem, fmt, ap);
        va_end(ap);
        if (n < 0) n = 0;
        if (n > rem) n = rem;
        off += n;
        if ((size_t)off >= sizeof(line) - 1) off = (int)sizeof(line) - 2;
        line[off++] = '\n';
        diag_append_raw(line, (size_t)off);
    }
    tl_diag_busy = 0;
    errno = saved_errno;
}

static void diag_log_statfs(const char *label, const char *path) {
    if (!diag_statfs_fn || !path) return;
    int saved_errno = errno;
    struct statfs s;
    memset(&s, 0, sizeof(s));
    int r = diag_statfs_fn(path, &s);
    int e = errno;
    if (r == 0) {
        unsigned long long bsize = (unsigned long long)s.f_bsize;
        diag_log("statfs %s path=\"%s\" ret=0 free=%llu total=%llu",
                 label ? label : "?", path,
                 (unsigned long long)s.f_bavail * bsize,
                 (unsigned long long)s.f_blocks * bsize);
    } else {
        diag_log("statfs %s path=\"%s\" ret=%d errno=%d", label ? label : "?", path, r, e);
    }
    errno = saved_errno;
}

static int diag_has_token(const char *p, const char *tok) {
    if (!p || !tok || !tok[0]) return 0;
    size_t n = strlen(tok);
    for (const char *s = p; *s; s++) {
        size_t i = 0;
        while (i < n && s[i]) {
            char a = s[i];
            char b = tok[i];
            if (a >= 'A' && a <= 'Z') a = (char)(a + 32);
            if (b >= 'A' && b <= 'Z') b = (char)(b + 32);
            if (a != b) break;
            i++;
        }
        if (i == n) return 1;
    }
    return 0;
}

static int diag_path_interesting(const char *p, int writing, int failed) {
    if (!p || !p[0]) return 0;
    if (g_diag_log_path[0] && strcmp(p, g_diag_log_path) == 0) return 0;
    if (strstr(p, "bs_diag") != NULL) return 0;
    if (diag_has_token(p, "contentcache")) return 1;
    if (diag_has_token(p, "streaming")) return 1;
    if (diag_has_token(p, "fileinfo")) return 1;
    if (diag_has_token(p, "versioninfo")) return 1;
    if (diag_has_token(p, "gameassetbundles")) return 1;
    if (g_bundle_path[0] && strstr(p, g_bundle_path) != NULL && (writing || failed)) return 1;
    if (strstr(p, "/Documents") != NULL) return 1;
    if (strstr(p, "/Library/Application Support") != NULL) return 1;
    return 0;
}

static void diag_fd_add(int fd, const char *path) {
    if (fd <= 0 || !path || !path[0]) return;
    if (!diag_path_interesting(path, 1, 0)) return;
    pthread_mutex_lock(&g_diag_fd_lock);
    int have = 0;
    for (int i = 0; i < DIAG_FD_SLOTS; i++) {
        if (g_diag_fds[i].fd == fd) { have = 1; break; }
    }
    if (!have) {
        for (int i = 0; i < DIAG_FD_SLOTS; i++) {
            if (g_diag_fds[i].fd <= 0) {
                g_diag_fds[i].fd = fd;
                g_diag_fds[i].writes = 0;
                g_diag_fds[i].bytes = 0;
                g_diag_fds[i].next_report = 64ULL * 1024ULL;
                const char *base = strrchr(path, '/');
                base = base ? base + 1 : path;
                snprintf(g_diag_fds[i].tag, DIAG_TAG_LEN, "%s", base);
                have = 1;
                __sync_fetch_and_add(&g_diag_tracked, 1);
                break;
            }
        }
    }
    pthread_mutex_unlock(&g_diag_fd_lock);
}

static void diag_note_write(int fd, size_t n, ssize_t r, int e) {
    if (fd <= 0 || g_diag_tracked <= 0) return;
    char tag[DIAG_TAG_LEN];
    tag[0] = '\0';
    unsigned long long writes = 0, bytes = 0;
    int log_now = 0;
    pthread_mutex_lock(&g_diag_fd_lock);
    for (int i = 0; i < DIAG_FD_SLOTS; i++) {
        if (g_diag_fds[i].fd == fd) {
            writes = ++g_diag_fds[i].writes;
            if (r > 0) g_diag_fds[i].bytes += (unsigned long long)r;
            bytes = g_diag_fds[i].bytes;
            snprintf(tag, sizeof(tag), "%s", g_diag_fds[i].tag);
            if (r < 0 || writes == 1 || g_diag_fds[i].bytes >= g_diag_fds[i].next_report) {
                log_now = 1;
                while (g_diag_fds[i].next_report <= g_diag_fds[i].bytes) {
                    g_diag_fds[i].next_report += 64ULL * 1024ULL;
                }
            }
            break;
        }
    }
    pthread_mutex_unlock(&g_diag_fd_lock);
    if (log_now) {
        diag_log("write fd=%d tag=\"%s\" n=%zu ret=%zd errno=%d writes=%llu bytes=%llu",
                 fd, tag, n, r, e, writes, bytes);
    }
}

static void diag_note_close(int fd, int ret, int e) {
    if (fd <= 0 || g_diag_tracked <= 0) return;
    char tag[DIAG_TAG_LEN];
    tag[0] = '\0';
    unsigned long long writes = 0, bytes = 0;
    int found = 0;
    pthread_mutex_lock(&g_diag_fd_lock);
    for (int i = 0; i < DIAG_FD_SLOTS; i++) {
        if (g_diag_fds[i].fd == fd) {
            found = 1;
            writes = g_diag_fds[i].writes;
            bytes = g_diag_fds[i].bytes;
            snprintf(tag, sizeof(tag), "%s", g_diag_fds[i].tag);
            g_diag_fds[i].fd = 0;
            g_diag_fds[i].writes = 0;
            g_diag_fds[i].bytes = 0;
            __sync_fetch_and_sub(&g_diag_tracked, 1);
            break;
        }
    }
    pthread_mutex_unlock(&g_diag_fd_lock);
    if (found) {
        diag_log("close fd=%d tag=\"%s\" ret=%d errno=%d writes=%llu bytes=%llu",
                 fd, tag, ret, e, writes, bytes);
    }
}

static void diag_open_event(const char *op, const char *p, int flags, int ret, int e, int redirected) {
    int writing = flags_are_write(flags);
    if (!diag_path_interesting(p, writing, ret < 0)) return;
    diag_log("%s path=\"%s\" flags=0x%x ret=%d errno=%d%s",
             op, p ? p : "(null)", flags, ret, e, redirected ? " redirected" : "");
}

static void diag_fopen_event(const char *op, const char *p, const char *m, int ok, int e) {
    int writing = mode_is_write(m);
    if (!diag_path_interesting(p, writing, !ok)) return;
    diag_log("%s path=\"%s\" mode=\"%s\" ret=%s errno=%d",
             op, p ? p : "(null)", m ? m : "", ok ? "ok" : "NULL", e);
}

static void diag_path_event(const char *op, const char *p, int ret, int e) {
    if (!diag_path_interesting(p, 0, ret != 0)) return;
    diag_log("%s path=\"%s\" ret=%d errno=%d", op, p ? p : "(null)", ret, e);
}

static void diag_mutate_event(const char *op, const char *p, int ret, int e) {
    if (!diag_path_interesting(p, 1, ret != 0)) return;
    diag_log("%s path=\"%s\" ret=%d errno=%d", op, p ? p : "(null)", ret, e);
}

static void diag_rename_event(const char *from, const char *to, int ret, int e) {
    if (!diag_path_interesting(from, 1, ret != 0) &&
        !diag_path_interesting(to, 1, ret != 0)) return;
    diag_log("rename from=\"%s\" to=\"%s\" ret=%d errno=%d",
             from ? from : "(null)", to ? to : "(null)", ret, e);
}

static void bs_diag_init(void) {
    if (g_diag_ready) return;
    if (!diag_open_fn) diag_open_fn = (int (*)(const char *, int, ...))dlsym(RTLD_DEFAULT, "open");
    if (!diag_write_fn) diag_write_fn = (ssize_t (*)(int, const void *, size_t))dlsym(RTLD_DEFAULT, "write");
    if (!diag_close_fn) diag_close_fn = (int (*)(int))dlsym(RTLD_DEFAULT, "close");
    if (!diag_statfs_fn) diag_statfs_fn = (int (*)(const char *, struct statfs *))dlsym(RTLD_DEFAULT, "statfs");
    if (!diag_chmod_fn) diag_chmod_fn = (int (*)(const char *, mode_t))dlsym(RTLD_DEFAULT, "chmod");

    NSString *home = NSHomeDirectory();
    NSString *docs = [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) firstObject];
    if (!docs || docs.length == 0) docs = [home stringByAppendingPathComponent:@"Documents"];
    if (docs && docs.length > 0) {
        [[NSFileManager defaultManager] createDirectoryAtPath:docs withIntermediateDirectories:YES attributes:nil error:nil];
    }
    const char *h = home ? home.UTF8String : NULL;
    const char *d = docs ? docs.UTF8String : NULL;
    if (h && h[0]) snprintf(g_home_prefix, sizeof(g_home_prefix), "%s", h);
    snprintf(g_diag_log_path, sizeof(g_diag_log_path), "%s/bs_diag.log", d ? d : "");
    for (int i = 0; i < DIAG_FD_SLOTS; i++) {
        g_diag_fds[i].fd = 0;
        g_diag_fds[i].writes = 0;
        g_diag_fds[i].bytes = 0;
        g_diag_fds[i].next_report = 0;
        g_diag_fds[i].tag[0] = '\0';
    }
    if (!diag_open_fn || !diag_write_fn || !diag_close_fn || !g_diag_log_path[0]) return;
    g_diag_ready = 1;

    diag_log("==== bs_diag start ====");
    diag_log("home=\"%s\" docs=\"%s\" bundle=\"%s\" clean=\"%s\"",
             h ? h : "", d ? d : "", g_bundle_path, g_clean_prefix);
    NSString *ver = [[NSProcessInfo processInfo] operatingSystemVersionString];
    if (ver) diag_log("os=\"%s\"", ver.UTF8String ? ver.UTF8String : "");
    diag_log_statfs("home", h ? h : "/");
    diag_log_statfs("root", "/");
    diag_log_statfs("docs", d ? d : "/");
}

const char *bs_diag_log_path(void) {
    return g_diag_ready ? g_diag_log_path : "";
}

// Older builds passed the open()/openat() mode in x2 through a fixed-arity
// fishhook stub, but arm64 passes variadic arguments on the stack; files
// created through the hook got a garbage mode and later opens fail EACCES.
// Restore owner rw on regular files inside the app container so existing
// installs heal without a reinstall.
static int path_is_in_home(const char *p) {
    if (!p || !g_home_prefix[0]) return 0;
    size_t n = strlen(g_home_prefix);
    while (n > 1 && g_home_prefix[n - 1] == '/') n--;
    return strncmp(p, g_home_prefix, n) == 0 && (p[n] == '/' || p[n] == '\0');
}

static int diag_heal_owner_mode(const char *op, const char *p, int flags, int e) {
    if (e != EACCES || !diag_chmod_fn || !orig_stat) return 0;
    if (!p || p[0] != '/' || !path_is_in_home(p)) return 0;
    struct stat st;
    memset(&st, 0, sizeof(st));
    if (orig_stat(p, &st) != 0 || !S_ISREG(st.st_mode)) return 0;
    int acc = flags & O_ACCMODE;
    mode_t need;
    if (acc == O_RDONLY) need = S_IRUSR;
    else if (acc == O_WRONLY) need = S_IWUSR;
    else need = S_IRUSR | S_IWUSR;
    mode_t oldm = (mode_t)(st.st_mode & 07777);
    if ((oldm & need) == need) return 0;
    mode_t newm = (mode_t)(oldm | S_IRUSR | S_IWUSR);
    int cr = diag_chmod_fn(p, newm);
    int ce = errno;
    diag_log("%s repair path=\"%s\" flags=0x%x oldmode=0%o newmode=0%o chmod=%d errno=%d",
             op, p, flags, (unsigned)oldm, (unsigned)newm, cr, ce);
    return cr == 0;
}

// ---------- filesystem stubs ----------
// Blocked paths fail closed. Redirected paths use the clean copy with no
// fallback to the live bundle, so payload artifacts cannot leak through.
static int stub_stat(const char *p, struct stat *b) {
    if (is_blocked_path(p)) {
        diag_mutate_event("stat blocked", p, -1, ENOENT);
        errno = ENOENT; return -1;
    }
    if (!orig_stat) { errno = ENOSYS; return -1; }
    char clean[2048];
    int r, e;
    if (redirect_path(p, clean, sizeof(clean))) { r = orig_stat(clean, b); e = errno; }
    else { r = orig_stat(p, b); e = errno; }
    diag_path_event("stat", p, r, e);
    errno = e;
    return r;
}

static int stub_lstat(const char *p, struct stat *b) {
    if (is_blocked_path(p)) {
        diag_mutate_event("lstat blocked", p, -1, ENOENT);
        errno = ENOENT; return -1;
    }
    if (!orig_lstat) { errno = ENOSYS; return -1; }
    char clean[2048];
    int r, e;
    if (redirect_path(p, clean, sizeof(clean))) { r = orig_lstat(clean, b); e = errno; }
    else { r = orig_lstat(p, b); e = errno; }
    diag_path_event("lstat", p, r, e);
    errno = e;
    return r;
}

static int stub_fstat(int fd, struct stat *b) {
    if (!orig_fstat) { errno = ENOSYS; return -1; }
    return orig_fstat(fd, b);
}

static int stub_close(int fd) {
    if (!orig_close) { errno = ENOSYS; return -1; }
    int r = orig_close(fd);
    int e = errno;
    diag_note_close(fd, r, e);
    errno = e;
    return r;
}

static int stub_fclose(FILE *f) {
    if (!orig_fclose) { errno = ENOSYS; return EOF; }
    int fd = f ? fileno(f) : -1;
    int r = orig_fclose(f);
    int e = errno;
    if (fd >= 0) diag_note_close(fd, r == 0 ? 0 : -1, e);
    errno = e;
    return r;
}

static int stub_fstatat(int d, const char *p, struct stat *b, int f) {
    if (is_blocked_path(p)) {
        diag_mutate_event("fstatat blocked", p, -1, ENOENT);
        errno = ENOENT; return -1;
    }
    if (!orig_fstatat) { errno = ENOSYS; return -1; }
    char clean[2048];
    int r, e;
    if (redirect_path(p, clean, sizeof(clean))) { r = orig_fstatat(d, clean, b, f); e = errno; }
    else { r = orig_fstatat(d, p, b, f); e = errno; }
    diag_path_event("fstatat", p, r, e);
    errno = e;
    return r;
}

static int stub_stat64(const char *p, void *b) {
    if (is_blocked_path(p)) {
        diag_mutate_event("stat64 blocked", p, -1, ENOENT);
        errno = ENOENT; return -1;
    }
    if (!orig_stat64) { errno = ENOSYS; return -1; }
    char clean[2048];
    int r, e;
    if (redirect_path(p, clean, sizeof(clean))) { r = orig_stat64(clean, b); e = errno; }
    else { r = orig_stat64(p, b); e = errno; }
    diag_path_event("stat64", p, r, e);
    errno = e;
    return r;
}

static int stub_lstat64(const char *p, void *b) {
    if (is_blocked_path(p)) {
        diag_mutate_event("lstat64 blocked", p, -1, ENOENT);
        errno = ENOENT; return -1;
    }
    if (!orig_lstat64) { errno = ENOSYS; return -1; }
    char clean[2048];
    int r, e;
    if (redirect_path(p, clean, sizeof(clean))) { r = orig_lstat64(clean, b); e = errno; }
    else { r = orig_lstat64(p, b); e = errno; }
    diag_path_event("lstat64", p, r, e);
    errno = e;
    return r;
}

static int stub_fstatat64(int d, const char *p, void *b, int f) {
    if (is_blocked_path(p)) {
        diag_mutate_event("fstatat64 blocked", p, -1, ENOENT);
        errno = ENOENT; return -1;
    }
    if (!orig_fstatat64) { errno = ENOSYS; return -1; }
    char clean[2048];
    int r, e;
    if (redirect_path(p, clean, sizeof(clean))) { r = orig_fstatat64(d, clean, b, f); e = errno; }
    else { r = orig_fstatat64(d, p, b, f); e = errno; }
    diag_path_event("fstatat64", p, r, e);
    errno = e;
    return r;
}

static int stub_statfs(const char *p, struct statfs *b) {
    if (is_blocked_path(p)) { errno = ENOENT; return -1; }
    if (!orig_statfs) { errno = ENOSYS; return -1; }
    int r = orig_statfs(p, b);
    int e = errno;
    if (r == 0 && b && p && strcmp(p, "/") == 0) b->f_flags |= MNT_ROOTFS;
    if (r == 0 && b) {
        diag_log("statfs path=\"%s\" ret=0 free=%llu total=%llu", p ? p : "(null)",
                 (unsigned long long)b->f_bavail * (unsigned long long)b->f_bsize,
                 (unsigned long long)b->f_blocks * (unsigned long long)b->f_bsize);
    } else {
        diag_log("statfs path=\"%s\" ret=%d errno=%d", p ? p : "(null)", r, e);
    }
    errno = e;
    return r;
}

static int stub_access(const char *p, int m) {
    if (is_blocked_path(p)) { errno = ENOENT; return -1; }
    if (!orig_access) { errno = ENOSYS; return -1; }
    char clean[2048];
    int r, e;
    if (redirect_path(p, clean, sizeof(clean))) { r = orig_access(clean, m); e = errno; }
    else { r = orig_access(p, m); e = errno; }
    if (diag_path_interesting(p, 0, r != 0)) {
        diag_log("access path=\"%s\" mode=0x%x ret=%d errno=%d", p ? p : "(null)", m, r, e);
    }
    errno = e;
    return r;
}

static int stub_faccessat(int d, const char *p, int m, int f) {
    if (is_blocked_path(p)) { errno = ENOENT; return -1; }
    if (!orig_faccessat) { errno = ENOSYS; return -1; }
    char clean[2048];
    int r, e;
    if (redirect_path(p, clean, sizeof(clean))) { r = orig_faccessat(d, clean, m, f); e = errno; }
    else { r = orig_faccessat(d, p, m, f); e = errno; }
    if (diag_path_interesting(p, 0, r != 0)) {
        diag_log("faccessat path=\"%s\" mode=0x%x ret=%d errno=%d", p ? p : "(null)", m, r, e);
    }
    errno = e;
    return r;
}

static int stub_open(const char *p, int f, ...) {
    mode_t m = 0;
    if (f & O_CREAT) {
        va_list ap;
        va_start(ap, f);
        m = (mode_t)va_arg(ap, int);
        va_end(ap);
    }
    if (is_blocked_path(p)) {
        if (diag_path_interesting(p, flags_are_write(f), 1)) {
            diag_log("open blocked path=\"%s\" flags=0x%x", p ? p : "(null)", f);
        }
        errno = ENOENT; return -1;
    }
    if (!orig_open) { errno = ENOSYS; return -1; }
    char clean[2048];
    int r, e, redirected = 0;
    if (!flags_are_write(f) && redirect_path(p, clean, sizeof(clean))) {
        r = orig_open(clean, f, m);
        e = errno;
        redirected = 1;
    } else {
        r = orig_open(p, f, m);
        e = errno;
    }
    if (r < 0 && !redirected && diag_heal_owner_mode("open", p, f, e)) {
        r = orig_open(p, f, m);
        e = errno;
    }
    diag_open_event("open", p, f, r, e, redirected);
    if (r >= 0 && flags_are_write(f)) diag_fd_add(r, p);
    errno = e;
    return r;
}

static int stub_openat(int d, const char *p, int f, ...) {
    mode_t m = 0;
    if (f & O_CREAT) {
        va_list ap;
        va_start(ap, f);
        m = (mode_t)va_arg(ap, int);
        va_end(ap);
    }
    if (is_blocked_path(p)) {
        if (diag_path_interesting(p, flags_are_write(f), 1)) {
            diag_log("openat blocked path=\"%s\" flags=0x%x", p ? p : "(null)", f);
        }
        errno = ENOENT; return -1;
    }
    if (!orig_openat) { errno = ENOSYS; return -1; }
    char clean[2048];
    int r, e, redirected = 0;
    if (!flags_are_write(f) && redirect_path(p, clean, sizeof(clean))) {
        r = orig_openat(d, clean, f, m);
        e = errno;
        redirected = 1;
    } else {
        r = orig_openat(d, p, f, m);
        e = errno;
    }
    if (r < 0 && !redirected && diag_heal_owner_mode("openat", p, f, e)) {
        r = orig_openat(d, p, f, m);
        e = errno;
    }
    if (diag_path_interesting(p, flags_are_write(f), r < 0)) {
        diag_log("openat dirfd=%d path=\"%s\" flags=0x%x mode=0%o ret=%d errno=%d%s",
                 d, p ? p : "(null)", f, (unsigned)m, r, e, redirected ? " redirected" : "");
    }
    if (r >= 0 && flags_are_write(f)) diag_fd_add(r, p);
    errno = e;
    return r;
}

static int stub_open_dprotected_np(const char *p, int f, mode_t m, int c, int dp) {
    if (is_blocked_path(p)) {
        if (diag_path_interesting(p, flags_are_write(f), 1)) {
            diag_log("open_dprotected_np blocked path=\"%s\" flags=0x%x", p ? p : "(null)", f);
        }
        errno = ENOENT; return -1;
    }
    if (!orig_open_dprotected_np) { errno = ENOSYS; return -1; }
    char clean[2048];
    int r, e, redirected = 0;
    if (!flags_are_write(f) && redirect_path(p, clean, sizeof(clean))) {
        r = orig_open_dprotected_np(clean, f, m, c, dp);
        e = errno;
        redirected = 1;
    } else {
        r = orig_open_dprotected_np(p, f, m, c, dp);
        e = errno;
    }
    diag_open_event("open_dprotected_np", p, f, r, e, redirected);
    if (r >= 0 && flags_are_write(f)) diag_fd_add(r, p);
    errno = e;
    return r;
}

static FILE *stub_fopen(const char *p, const char *m) {
    if (is_blocked_path(p)) { errno = ENOENT; return NULL; }
    if (!orig_fopen) { errno = ENOSYS; return NULL; }
    char clean[2048];
    FILE *r;
    int e, redirected = 0;
    if (!mode_is_write(m) && redirect_path(p, clean, sizeof(clean))) {
        r = orig_fopen(clean, m);
        e = errno;
        redirected = 1;
    } else {
        r = orig_fopen(p, m);
        e = errno;
    }
    if (redirected && r) {
        if (diag_path_interesting(p, 0, 0)) {
            diag_log("fopen path=\"%s\" mode=\"%s\" ret=ok errno=%d redirected", p ? p : "(null)", m ? m : "", e);
        }
    } else {
        diag_fopen_event("fopen", p, m, r != NULL, e);
    }
    if (r && mode_is_write(m)) {
        int fd = fileno(r);
        if (fd > 0) diag_fd_add(fd, p);
    }
    errno = e;
    return r;
}

static FILE *stub_freopen(const char *p, const char *m, FILE *f) {
    if (is_blocked_path(p)) { errno = ENOENT; return NULL; }
    if (!orig_freopen) { errno = ENOSYS; return NULL; }
    char clean[2048];
    FILE *r;
    int e, redirected = 0;
    if (!mode_is_write(m) && redirect_path(p, clean, sizeof(clean))) {
        r = orig_freopen(clean, m, f);
        e = errno;
        redirected = 1;
    } else {
        r = orig_freopen(p, m, f);
        e = errno;
    }
    if (!redirected) diag_fopen_event("freopen", p, m, r != NULL, e);
    if (r && mode_is_write(m)) {
        int fd = fileno(r);
        if (fd > 0) diag_fd_add(fd, p);
    }
    errno = e;
    return r;
}

static int stub_fcntl(int fd, int cmd, ...) {
    if (!orig_fcntl) { errno = ENOSYS; return -1; }
    va_list ap;
    va_start(ap, cmd);
    void *arg = va_arg(ap, void *);
    va_end(ap);
    return orig_fcntl(fd, cmd, arg);
}

static ssize_t stub_write(int fd, const void *buf, size_t n) {
    if (!orig_write) { errno = ENOSYS; return -1; }
    ssize_t r = orig_write(fd, buf, n);
    int e = errno;
    diag_note_write(fd, n, r, e);
    errno = e;
    return r;
}

static int stub_mkdir(const char *p, mode_t m) {
    if (is_blocked_path(p)) { errno = ENOENT; return -1; }
    if (!orig_mkdir) { errno = ENOSYS; return -1; }
    int r = orig_mkdir(p, m);
    int e = errno;
    if (diag_path_interesting(p, 1, r != 0)) {
        diag_log("mkdir path=\"%s\" mode=0%o ret=%d errno=%d", p ? p : "(null)", (unsigned)m, r, e);
    }
    errno = e;
    return r;
}

static int stub_rmdir(const char *p) {
    if (is_blocked_path(p)) { errno = ENOENT; return -1; }
    if (!orig_rmdir) { errno = ENOSYS; return -1; }
    int r = orig_rmdir(p);
    int e = errno;
    if (diag_path_interesting(p, 1, r != 0)) {
        diag_log("rmdir path=\"%s\" ret=%d errno=%d", p ? p : "(null)", r, e);
    }
    errno = e;
    return r;
}

static int stub_rename(const char *a, const char *b) {
    if (is_blocked_path(a) || is_blocked_path(b)) { errno = ENOENT; return -1; }
    if (!orig_rename) { errno = ENOSYS; return -1; }
    int r = orig_rename(a, b);
    int e = errno;
    diag_rename_event(a, b, r, e);
    errno = e;
    return r;
}

static int stub_unlink(const char *p) {
    if (is_blocked_path(p)) { errno = ENOENT; return -1; }
    if (!orig_unlink) { errno = ENOSYS; return -1; }
    int r = orig_unlink(p);
    int e = errno;
    if (diag_path_interesting(p, 1, r != 0)) {
        diag_log("unlink path=\"%s\" ret=%d errno=%d", p ? p : "(null)", r, e);
    }
    errno = e;
    return r;
}

static DIR *stub_opendir(const char *p) {
    if (is_blocked_path(p)) { errno = ENOENT; return NULL; }
    if (!orig_opendir) { errno = ENOSYS; return NULL; }
    char clean[2048];
    DIR *r;
    int e, redirected = 0;
    if (redirect_path(p, clean, sizeof(clean))) {
        r = orig_opendir(clean);
        e = errno;
        redirected = 1;
    } else {
        r = orig_opendir(p);
        e = errno;
    }
    if (diag_path_interesting(p, 0, r == NULL)) {
        diag_log("opendir path=\"%s\" ret=%s errno=%d%s", p ? p : "(null)",
                 r ? "ok" : "NULL", e, redirected ? " redirected" : "");
    }
    errno = e;
    return r;
}

static struct dirent *stub_readdir(DIR *d) {
    if (!orig_readdir) return NULL;
    struct dirent *e;
    while ((e = orig_readdir(d)) != NULL) {
        if (!is_hidden_name(e->d_name)) return e;
    }
    return NULL;
}

static int stub_closedir(DIR *d) {
    if (!orig_closedir) { errno = ENOSYS; return -1; }
    return orig_closedir(d);
}

static ssize_t stub_readlink(const char *p, char *b, size_t s) {
    if (is_blocked_path(p)) { errno = ENOENT; return -1; }
    if (!orig_readlink) { errno = ENOSYS; return -1; }
    if (b && s > 0) {
        char clean[2048];
        if (redirect_path(p, clean, sizeof(clean))) {
            char tmp[PATH_MAX + 1];
            ssize_t n = orig_readlink(clean, tmp, PATH_MAX);
            int e = errno;
            if (diag_path_interesting(p, 0, n < 0)) {
                diag_log("readlink path=\"%s\" ret=%zd errno=%d", p ? p : "(null)", n, e);
            }
            errno = e;
            if (n < 0) return n;
            tmp[n] = '\0';
            unredirect_path(tmp, sizeof(tmp));
            size_t len = strlen(tmp);
            if (len > s) len = s;
            memcpy(b, tmp, len);
            return (ssize_t)len;
        }
    }
    ssize_t r = orig_readlink(p, b, s);
    int e = errno;
    if (diag_path_interesting(p, 0, r < 0)) {
        diag_log("readlink path=\"%s\" ret=%zd errno=%d", p ? p : "(null)", r, e);
    }
    errno = e;
    return r;
}

static char *stub_realpath(const char *p, char *r) {
    if (is_blocked_path(p)) { errno = ENOENT; return NULL; }
    if (!orig_realpath) { errno = ENOSYS; return NULL; }
    char clean[2048];
    if (redirect_path(p, clean, sizeof(clean))) {
        char *res = orig_realpath(clean, r);
        int e = errno;
        if (res) unredirect_path(res, PATH_MAX);
        if (diag_path_interesting(p, 0, res == NULL)) {
            diag_log("realpath path=\"%s\" ret=%s errno=%d", p ? p : "(null)", res ? "ok" : "NULL", e);
        }
        errno = e;
        return res;
    }
    char *res = orig_realpath(p, r);
    int e = errno;
    if (diag_path_interesting(p, 0, res == NULL)) {
        diag_log("realpath path=\"%s\" ret=%s errno=%d", p ? p : "(null)", res ? "ok" : "NULL", e);
    }
    errno = e;
    return res;
}

static int stub_getattrlist(const char *p, void *al, void *attr, size_t sz, unsigned long opts) {
    if (is_blocked_path(p)) { errno = ENOENT; return -1; }
    if (!orig_getattrlist) { errno = ENOSYS; return -1; }
    char clean[2048];
    if (redirect_path(p, clean, sizeof(clean))) return orig_getattrlist(clean, al, attr, sz, opts);
    return orig_getattrlist(p, al, attr, sz, opts);
}

static ssize_t stub_getxattr(const char *p, const char *n, void *v, size_t sz, uint32_t pos, int opts) {
    if (is_blocked_path(p)) { errno = ENOATTR; return -1; }
    if (!orig_getxattr) { errno = ENOSYS; return -1; }
    char clean[2048];
    if (redirect_path(p, clean, sizeof(clean))) return orig_getxattr(clean, n, v, sz, pos, opts);
    return orig_getxattr(p, n, v, sz, pos, opts);
}

static ssize_t stub_listxattr(const char *p, char *b, size_t sz, int opts) {
    if (is_blocked_path(p)) { errno = ENOATTR; return -1; }
    if (!orig_listxattr) { errno = ENOSYS; return -1; }
    char clean[2048];
    if (redirect_path(p, clean, sizeof(clean))) return orig_listxattr(clean, b, sz, opts);
    return orig_listxattr(p, b, sz, opts);
}

// ---------- anti-debug stubs ----------
static int stub_ptrace(int req, pid_t pid, caddr_t addr, int data) {
    if (req == PT_DENY_ATTACH) return 0;
    return orig_ptrace ? orig_ptrace(req, pid, addr, data) : -1;
}

static void strip_traced(void *oldp, size_t *oldlenp) {
    if (!oldp || !oldlenp) return;
    size_t n = *oldlenp / sizeof(struct kinfo_proc);
    struct kinfo_proc *kp = (struct kinfo_proc *)oldp;
    for (size_t i = 0; i < n; i++) kp[i].kp_proc.p_flag &= ~P_TRACED;
}

static int stub_sysctl(int *name, u_int namelen, void *oldp, size_t *oldlenp, void *newp, size_t newlen) {
    if (!orig_sysctl) { errno = ENOSYS; return -1; }
    int r = orig_sysctl(name, namelen, oldp, oldlenp, newp, newlen);
    if (r == 0 && name && namelen >= 3 && name[0] == CTL_KERN && name[1] == KERN_PROC) {
        if (name[2] == KERN_PROC_PID || name[2] == KERN_PROC_ALL) {
            strip_traced(oldp, oldlenp);
        }
    }
    return r;
}

static int stub_sysctlbyname(const char *name, void *oldp, size_t *oldlenp, void *newp, size_t newlen) {
    if (!orig_sysctlbyname) { errno = ENOSYS; return -1; }
    int r = orig_sysctlbyname(name, oldp, oldlenp, newp, newlen);
    if (r == 0 && name && strncmp(name, "kern.proc", 9) == 0) {
        strip_traced(oldp, oldlenp);
    }
    return r;
}

static int stub_task_info(mach_port_t t, task_flavor_t f, task_info_t i, mach_msg_type_number_t *c) {
    if (f == TASK_DYLD_INFO && i) {
        size_t cap = c ? (size_t)*c * sizeof(integer_t) : 0;
        size_t n = sizeof(struct task_dyld_info);
        if (cap < n) n = cap;
        if (n) memset(i, 0, n);
        if (c) *c = (mach_msg_type_number_t)(sizeof(struct task_dyld_info) / sizeof(integer_t));
        return KERN_SUCCESS;
    }
    return orig_task_info ? orig_task_info(t, f, i, c) : KERN_FAILURE;
}

static char *stub_getenv(const char *name) {
    if (is_hidden_env_name(name)) return NULL;
    return orig_getenv ? orig_getenv(name) : NULL;
}

static long stub_syscall(long number, ...) {
    va_list ap;
    va_start(ap, number);
    long a1 = va_arg(ap, long), a2 = va_arg(ap, long), a3 = va_arg(ap, long), a4 = va_arg(ap, long);
    long a5 = va_arg(ap, long), a6 = va_arg(ap, long), a7 = va_arg(ap, long), a8 = va_arg(ap, long);
    va_end(ap);
#ifdef SYS_ptrace
    if (number == SYS_ptrace && a1 == PT_DENY_ATTACH) return 0;
#endif
    return orig_syscall ? orig_syscall(number, a1, a2, a3, a4, a5, a6, a7, a8) : -1;
}

static pid_t stub_getppid(void) { return 1; }
static pid_t stub_fork(void) { errno = EPERM; return -1; }

// ---------- network interface hiding ----------
static int stub_getifaddrs(struct ifaddrs **out) {
    if (!orig_getifaddrs) { errno = ENOSYS; return -1; }
    int r = orig_getifaddrs(out);
    if (r == 0 && out) {
        for (struct ifaddrs *ifa = *out; ifa; ifa = ifa->ifa_next) {
            if (ifa->ifa_name && strncmp(ifa->ifa_name, "utun", 4) == 0) {
                memcpy(ifa->ifa_name, "lo0", 4);
            }
        }
    }
    return r;
}

// ---------- hash spoof ----------
// Clean SHA/MD5 digests for the stock 1.135.1 binaries.
static const uint8_t g_clean_uf_md5[16] = {
    0x04, 0x1E, 0x94, 0xB7, 0x0D, 0x27, 0xEE, 0xFC,
    0x7E, 0x18, 0x94, 0xD3, 0x24, 0x05, 0x6D, 0xFB
};
static const uint8_t g_clean_uf_sha1[20] = {
    0x9E, 0x2A, 0x84, 0xE7, 0x44, 0x2B, 0x1F, 0xCD,
    0xAE, 0xDF, 0x8F, 0x46, 0x27, 0x91, 0x8D, 0x04,
    0xFB, 0x17, 0x7F, 0x55
};
static const uint8_t g_clean_uf_sha256[32] = {
    0xBC, 0x42, 0x85, 0xF3, 0x58, 0xAA, 0x49, 0x51,
    0x10, 0xCD, 0x67, 0xEC, 0x15, 0x57, 0x70, 0x4F,
    0xE0, 0x5C, 0x3F, 0xBF, 0xD3, 0x0F, 0x46, 0x06,
    0x7B, 0x10, 0x32, 0x54, 0xB6, 0x30, 0x3B, 0xE6
};
static const uint8_t g_clean_launcher_md5[16] = {
    0x42, 0xCC, 0x7B, 0xD2, 0x16, 0xEF, 0x49, 0xD9,
    0x22, 0x2F, 0x65, 0x2F, 0x25, 0x7A, 0xB6, 0x3B
};
static const uint8_t g_clean_launcher_sha1[20] = {
    0x39, 0xA6, 0x11, 0xDD, 0x6E, 0x2E, 0x9D, 0x81,
    0x7F, 0xE8, 0xA4, 0xE0, 0x3E, 0x0E, 0x9A, 0x2F,
    0xF8, 0x70, 0x9F, 0xAB
};
static const uint8_t g_clean_launcher_sha256[32] = {
    0x2A, 0x90, 0x05, 0xC4, 0xDE, 0xDC, 0x5E, 0x32,
    0xAA, 0xEC, 0x09, 0x2F, 0x34, 0x72, 0x04, 0x44,
    0x04, 0x97, 0xDC, 0x7D, 0x4A, 0xCA, 0x81, 0xB5,
    0x45, 0x51, 0xCB, 0x86, 0xE3, 0xBA, 0x7A, 0xD1
};

static int is_macho_data(const void *data, CC_LONG len) {
    if (!data || len < 4) return 0;
    uint32_t magic = 0;
    memcpy(&magic, data, sizeof(magic));
    return magic == 0xFEEDFACF || magic == 0xCFFAEDFE ||
           magic == 0xFEEDFACE || magic == 0xCEFAEDFE;
}

static int is_uf_data(const void *data, CC_LONG len) {
    if ((uint64_t)len < 100000000ULL || (uint64_t)len > 260000000ULL) return 0;
    return is_macho_data(data, len);
}

static int is_launcher_data(const void *data, CC_LONG len) {
    if ((uint64_t)len < 80000ULL || (uint64_t)len > 120000ULL) return 0;
    return is_macho_data(data, len);
}

static unsigned char *stub_CC_MD5(const void *data, CC_LONG len, unsigned char *md) {
    if (md) {
        if (is_launcher_data(data, len)) { memcpy(md, g_clean_launcher_md5, 16); return md; }
        if (is_uf_data(data, len)) { memcpy(md, g_clean_uf_md5, 16); return md; }
    }
    return orig_CC_MD5 ? orig_CC_MD5(data, len, md) : md;
}

static unsigned char *stub_CC_SHA1(const void *data, CC_LONG len, unsigned char *md) {
    if (md) {
        if (is_launcher_data(data, len)) { memcpy(md, g_clean_launcher_sha1, 20); return md; }
        if (is_uf_data(data, len)) { memcpy(md, g_clean_uf_sha1, 20); return md; }
    }
    return orig_CC_SHA1 ? orig_CC_SHA1(data, len, md) : md;
}

static unsigned char *stub_CC_SHA256(const void *data, CC_LONG len, unsigned char *md) {
    if (md) {
        if (is_launcher_data(data, len)) { memcpy(md, g_clean_launcher_sha256, 32); return md; }
        if (is_uf_data(data, len)) { memcpy(md, g_clean_uf_sha256, 32); return md; }
    }
    return orig_CC_SHA256 ? orig_CC_SHA256(data, len, md) : md;
}

// ---------- dyld / module hiding ----------
static uint32_t stub_dyld_image_count(void) {
    if (!orig_dyld_image_count) return 0;
    uint32_t n = orig_dyld_image_count();
    if (n > 0 && self_is_loaded()) return n - 1;
    return n;
}

static const char *stub_dyld_get_image_name(uint32_t idx) {
    if (!orig_dyld_get_image_name) return NULL;
    uint32_t r = real_index_for_visible(idx);
    return (r == UINT32_MAX) ? NULL : orig_dyld_get_image_name(r);
}

static const struct mach_header *stub_dyld_get_image_header(uint32_t idx) {
    if (!orig_dyld_get_image_header) return NULL;
    uint32_t r = real_index_for_visible(idx);
    return (r == UINT32_MAX) ? NULL : orig_dyld_get_image_header(r);
}

static intptr_t stub_dyld_get_image_vmaddr_slide(uint32_t idx) {
    if (!orig_dyld_get_image_vmaddr_slide) return 0;
    uint32_t r = real_index_for_visible(idx);
    return (r == UINT32_MAX) ? 0 : orig_dyld_get_image_vmaddr_slide(r);
}

static int stub_dladdr(const void *addr, Dl_info *info) {
    if (is_self_addr(addr)) return 0;
    return orig_dladdr ? orig_dladdr(addr, info) : 0;
}

static void *stub_dlopen(const char *p, int f) {
    if (p && (is_hidden_name(p) || is_artifact_path(p))) { errno = ENOENT; return NULL; }
    return orig_dlopen ? orig_dlopen(p, f) : NULL;
}

static void *stub_dlsym(void *h, const char *s) {
    if (s && is_hidden_name(s)) return NULL;
    return orig_dlsym ? orig_dlsym(h, s) : NULL;
}

static void stub_dyld_register_add(void (*cb)(const struct mach_header *, intptr_t)) {
    if (orig_dyld_register_add) orig_dyld_register_add(cb);
}

static void stub_dyld_register_remove(void (*cb)(const struct mach_header *, intptr_t)) {
    if (orig_dyld_register_remove) orig_dyld_register_remove(cb);
}

static kern_return_t stub_vm_read_overwrite(vm_map_read_t t, vm_address_t a, vm_size_t s, vm_address_t d, vm_size_t *o) {
    if (is_self_addr((const void *)a)) return KERN_FAILURE;
    return orig_vm_read_overwrite ? orig_vm_read_overwrite(t, a, s, d, o) : KERN_FAILURE;
}

static kern_return_t stub_mach_vm_read_overwrite(vm_map_read_t t, uint64_t a, uint64_t s, uint64_t d, uint64_t *o) {
    if (is_self_addr((const void *)(uintptr_t)a)) return KERN_FAILURE;
    return orig_mach_vm_read_overwrite ? orig_mach_vm_read_overwrite(t, a, s, d, o) : KERN_FAILURE;
}

static kern_return_t stub_vm_read(vm_map_t t, vm_address_t a, vm_size_t s, vm_offset_t *d, mach_msg_type_number_t *c) {
    if (is_self_addr((const void *)a)) return KERN_FAILURE;
    return orig_vm_read ? orig_vm_read(t, a, s, d, c) : KERN_FAILURE;
}

static IMP stub_method_getImplementation(Method m) {
    return orig_method_getImplementation ? orig_method_getImplementation(m) : NULL;
}

static IMP stub_class_getMethodImplementation(Class c, SEL s) {
    return orig_class_getMethodImplementation ? orig_class_getMethodImplementation(c, s) : NULL;
}

static const char **stub_objc_copyImageNames(uint32_t *outCount) {
    if (!orig_objc_copyImageNames) { if (outCount) *outCount = 0; return NULL; }
    uint32_t n = 0;
    const char **all = orig_objc_copyImageNames(&n);
    if (!all) { if (outCount) *outCount = 0; return NULL; }
    const char **out = (const char **)calloc(n ? n : 1, sizeof(char *));
    if (!out) { if (outCount) *outCount = 0; return all; }
    uint32_t m = 0;
    for (uint32_t i = 0; i < n; i++) {
        if (!all[i] || is_hidden_name(all[i])) continue;
        out[m++] = all[i];
    }
    free((void *)all);
    if (outCount) *outCount = m;
    return out;
}

// ---------- Objective-C class hiding ----------
static Class stub_objc_getClass(const char *name) {
    Class cls = orig_objc_getClass ? orig_objc_getClass(name) : Nil;
    return is_self_class(cls) ? Nil : cls;
}

static Class stub_objc_lookUpClass(const char *name) {
    Class cls = orig_objc_lookUpClass ? orig_objc_lookUpClass(name) : Nil;
    return is_self_class(cls) ? Nil : cls;
}

static Class stub_objc_getMetaClass(const char *name) {
    Class cls = orig_objc_getMetaClass ? orig_objc_getMetaClass(name) : Nil;
    return is_self_class(cls) ? Nil : cls;
}

static int stub_objc_getClassList(Class *buffer, int bufferCount) {
    if (!orig_objc_getClassList) return 0;
    int total = orig_objc_getClassList(NULL, 0);
    if (total <= 0) return 0;
    Class *all = (Class *)malloc((size_t)total * sizeof(Class));
    if (!all) return 0;
    int got = orig_objc_getClassList(all, total);
    if (got < 0) got = 0;
    if (got > total) got = total;
    int visible = 0;
    if (buffer && bufferCount > 0) {
        for (int i = 0; i < got && visible < bufferCount; i++) {
            if (is_self_class(all[i])) continue;
            buffer[visible++] = all[i];
        }
    } else if (!buffer) {
        for (int i = 0; i < got; i++) {
            if (!is_self_class(all[i])) visible++;
        }
    }
    free(all);
    return visible;
}

static Class *stub_objc_copyClassList(unsigned int *outCount) {
    if (!orig_objc_copyClassList) { if (outCount) *outCount = 0; return NULL; }
    unsigned int n = 0;
    Class *all = orig_objc_copyClassList(&n);
    if (!all) { if (outCount) *outCount = 0; return NULL; }
    unsigned int m = 0;
    for (unsigned int i = 0; i < n; i++) {
        if (is_self_class(all[i])) continue;
        all[m++] = all[i];
    }
    if (outCount) *outCount = m;
    return all;
}

// ---------- code-signature checks ----------
static int32_t (*orig_SecCodeCheckValidity)(void *, uint32_t, void *) = NULL;
static int32_t stub_SecCodeCheckValidity(void *code, uint32_t flags, void *req) {
    (void)code; (void)flags; (void)req;
    return 0;
}
static int32_t (*orig_SecStaticCodeCheckValidity)(void *, uint32_t, void *) = NULL;
static int32_t stub_SecStaticCodeCheckValidity(void *code, uint32_t flags, void *req) {
    (void)code; (void)flags; (void)req;
    return 0;
}

// ---------- install / re-install ----------
static pthread_mutex_t g_install_lock = PTHREAD_MUTEX_INITIALIZER;

static void install_rebinds(void) {
    struct rebinding rebinds[] = {
        { "stat",        (void *)stub_stat,        (void **)&orig_stat },
        { "lstat",       (void *)stub_lstat,       (void **)&orig_lstat },
        { "fstat",       (void *)stub_fstat,       (void **)&orig_fstat },
        { "close",       (void *)stub_close,       (void **)&orig_close },
        { "fclose",      (void *)stub_fclose,      (void **)&orig_fclose },
        { "write",       (void *)stub_write,       (void **)&orig_write },
        { "mkdir",       (void *)stub_mkdir,       (void **)&orig_mkdir },
        { "rmdir",       (void *)stub_rmdir,       (void **)&orig_rmdir },
        { "rename",      (void *)stub_rename,      (void **)&orig_rename },
        { "unlink",      (void *)stub_unlink,      (void **)&orig_unlink },
        { "getenv",      (void *)stub_getenv,      (void **)&orig_getenv },
        { "syscall",     (void *)stub_syscall,     (void **)&orig_syscall },
        { "fstatat",     (void *)stub_fstatat,     (void **)&orig_fstatat },
        { "stat64",      (void *)stub_stat64,      (void **)&orig_stat64 },
        { "lstat64",     (void *)stub_lstat64,     (void **)&orig_lstat64 },
        { "fstatat64",   (void *)stub_fstatat64,   (void **)&orig_fstatat64 },
        { "statfs",      (void *)stub_statfs,      (void **)&orig_statfs },
        { "access",      (void *)stub_access,      (void **)&orig_access },
        { "faccessat",   (void *)stub_faccessat,   (void **)&orig_faccessat },
        { "open",        (void *)stub_open,        (void **)&orig_open },
        { "openat",      (void *)stub_openat,      (void **)&orig_openat },
        { "fopen",       (void *)stub_fopen,       (void **)&orig_fopen },
        { "freopen",     (void *)stub_freopen,     (void **)&orig_freopen },
        { "fcntl",       (void *)stub_fcntl,       (void **)&orig_fcntl },
        { "opendir",     (void *)stub_opendir,     (void **)&orig_opendir },
        { "readdir",     (void *)stub_readdir,     (void **)&orig_readdir },
        { "closedir",    (void *)stub_closedir,    (void **)&orig_closedir },
        { "readlink",    (void *)stub_readlink,    (void **)&orig_readlink },
        { "realpath",    (void *)stub_realpath,    (void **)&orig_realpath },
        { "realpath$DARWIN_EXTSN", (void *)stub_realpath, (void **)&orig_realpath },
        { "getattrlist", (void *)stub_getattrlist, (void **)&orig_getattrlist },
        { "getxattr",    (void *)stub_getxattr,    (void **)&orig_getxattr },
        { "listxattr",   (void *)stub_listxattr,   (void **)&orig_listxattr },
        { "getifaddrs",  (void *)stub_getifaddrs,  (void **)&orig_getifaddrs },
        { "ptrace",      (void *)stub_ptrace,      (void **)&orig_ptrace },
        { "sysctl",      (void *)stub_sysctl,      (void **)&orig_sysctl },
        { "__sysctl",    (void *)stub_sysctl,      (void **)&orig_sysctl },
        { "sysctlbyname",(void *)stub_sysctlbyname,(void **)&orig_sysctlbyname },
        { "open_dprotected_np", (void *)stub_open_dprotected_np, (void **)&orig_open_dprotected_np },
        { "task_info",   (void *)stub_task_info,   (void **)&orig_task_info },
        { "getppid",     (void *)stub_getppid,     (void **)&orig_getppid },
        { "fork",        (void *)stub_fork,        (void **)&orig_fork },
        { "CC_MD5",      (void *)stub_CC_MD5,      (void **)&orig_CC_MD5 },
        { "CC_SHA1",     (void *)stub_CC_SHA1,     (void **)&orig_CC_SHA1 },
        { "CC_SHA256",   (void *)stub_CC_SHA256,   (void **)&orig_CC_SHA256 },
        { "_dyld_image_count", (void *)stub_dyld_image_count, (void **)&orig_dyld_image_count },
        { "_dyld_get_image_name", (void *)stub_dyld_get_image_name, (void **)&orig_dyld_get_image_name },
        { "_dyld_get_image_header", (void *)stub_dyld_get_image_header, (void **)&orig_dyld_get_image_header },
        { "_dyld_get_image_vmaddr_slide", (void *)stub_dyld_get_image_vmaddr_slide, (void **)&orig_dyld_get_image_vmaddr_slide },
        { "dladdr",      (void *)stub_dladdr,      (void **)&orig_dladdr },
        { "dlopen",      (void *)stub_dlopen,      (void **)&orig_dlopen },
        { "dlsym",       (void *)stub_dlsym,       (void **)&orig_dlsym },
        { "_dyld_register_func_for_add_image", (void *)stub_dyld_register_add, (void **)&orig_dyld_register_add },
        { "_dyld_register_func_for_remove_image", (void *)stub_dyld_register_remove, (void **)&orig_dyld_register_remove },
        { "method_getImplementation", (void *)stub_method_getImplementation, (void **)&orig_method_getImplementation },
        { "class_getMethodImplementation", (void *)stub_class_getMethodImplementation, (void **)&orig_class_getMethodImplementation },
        { "vm_read_overwrite", (void *)stub_vm_read_overwrite, (void **)&orig_vm_read_overwrite },
        { "mach_vm_read_overwrite", (void *)stub_mach_vm_read_overwrite, (void **)&orig_mach_vm_read_overwrite },
        { "vm_read",     (void *)stub_vm_read,     (void **)&orig_vm_read },
        { "objc_copyImageNames", (void *)stub_objc_copyImageNames, (void **)&orig_objc_copyImageNames },
        { "objc_getClassList", (void *)stub_objc_getClassList, (void **)&orig_objc_getClassList },
        { "objc_copyClassList", (void *)stub_objc_copyClassList, (void **)&orig_objc_copyClassList },
        { "objc_getClass", (void *)stub_objc_getClass, (void **)&orig_objc_getClass },
        { "objc_lookUpClass", (void *)stub_objc_lookUpClass, (void **)&orig_objc_lookUpClass },
        { "objc_getMetaClass", (void *)stub_objc_getMetaClass, (void **)&orig_objc_getMetaClass },
        { "SecCodeCheckValidity", (void *)stub_SecCodeCheckValidity, (void **)&orig_SecCodeCheckValidity },
        { "SecStaticCodeCheckValidity", (void *)stub_SecStaticCodeCheckValidity, (void **)&orig_SecStaticCodeCheckValidity },
    };
    pthread_mutex_lock(&g_install_lock);
    // Resolve the real functions first so a stub can never call a NULL or
    // wrong saved pointer.
    for (size_t i = 0; i < sizeof(rebinds) / sizeof(rebinds[0]); i++) {
        if (rebinds[i].replaced && !*rebinds[i].replaced) {
            void *sym = dlsym(RTLD_DEFAULT, rebinds[i].name);
            if (!sym && rebinds[i].name[0] == '_') sym = dlsym(RTLD_DEFAULT, rebinds[i].name + 1);
            if (sym && sym != rebinds[i].replacement) *rebinds[i].replaced = sym;
        }
    }
    rebind_symbols(rebinds, sizeof(rebinds) / sizeof(rebinds[0]));
    pthread_mutex_unlock(&g_install_lock);
}

// ---------- Objective-C clean-container swizzles ----------
static IMP replace_method(Class cls, SEL sel, IMP replacement, BOOL is_class_method) {
    if (!cls) return NULL;
    Method m = is_class_method ? class_getClassMethod(cls, sel) : class_getInstanceMethod(cls, sel);
    if (!m) return NULL;
    IMP current = method_getImplementation(m);
    if (current == replacement) return NULL;
    method_setImplementation(m, replacement);
    return current;
}

static NSArray *filter_hidden_array(NSArray *items) {
    if (![items isKindOfClass:[NSArray class]]) return items;
    NSMutableArray *kept = [NSMutableArray arrayWithCapacity:items.count];
    for (id item in items) {
        if ([item isKindOfClass:[NSString class]]) {
            const char *name = [(NSString *)item UTF8String];
            if (name && is_hidden_name(name)) continue;
        }
        [kept addObject:item];
    }
    return [kept copy];
}

static int path_for_call(NSString *path, char *clean, size_t outlen, int *blocked) {
    *blocked = 0;
    if (!path) return 0;
    const char *p = path.UTF8String;
    if (!p) return 0;
    if (is_blocked_path(p)) { *blocked = 1; return 0; }
    return redirect_path(p, clean, outlen);
}

static BOOL (*orig_fileExistsAtPath)(id, SEL, NSString *) = NULL;
static BOOL swz_fileExistsAtPath(id self, SEL _cmd, NSString *path) {
    if (!orig_fileExistsAtPath) return NO;
    char clean[2048];
    int blocked = 0;
    if (path_for_call(path, clean, sizeof(clean), &blocked)) {
        NSString *mapped = [NSString stringWithUTF8String:clean];
        return mapped ? orig_fileExistsAtPath(self, _cmd, mapped) : NO;
    }
    if (blocked) return NO;
    return orig_fileExistsAtPath(self, _cmd, path);
}

static BOOL (*orig_fileExistsAtPathIsDir)(id, SEL, NSString *, BOOL *) = NULL;
static BOOL swz_fileExistsAtPathIsDir(id self, SEL _cmd, NSString *path, BOOL *is_dir) {
    if (!orig_fileExistsAtPathIsDir) return NO;
    char clean[2048];
    int blocked = 0;
    if (path_for_call(path, clean, sizeof(clean), &blocked)) {
        NSString *mapped = [NSString stringWithUTF8String:clean];
        return mapped ? orig_fileExistsAtPathIsDir(self, _cmd, mapped, is_dir) : NO;
    }
    if (blocked) {
        if (is_dir) *is_dir = NO;
        return NO;
    }
    return orig_fileExistsAtPathIsDir(self, _cmd, path, is_dir);
}

static NSArray *(*orig_contentsOfDirectoryAtPath)(id, SEL, NSString *, NSError **) = NULL;
static NSArray *swz_contentsOfDirectoryAtPath(id self, SEL _cmd, NSString *path, NSError **error) {
    if (!orig_contentsOfDirectoryAtPath) return nil;
    char clean[2048];
    int blocked = 0;
    NSArray *result = nil;
    if (path_for_call(path, clean, sizeof(clean), &blocked)) {
        NSString *mapped = [NSString stringWithUTF8String:clean];
        if (!mapped) return nil;
        result = orig_contentsOfDirectoryAtPath(self, _cmd, mapped, error);
    } else if (!blocked) {
        result = orig_contentsOfDirectoryAtPath(self, _cmd, path, error);
    }
    return filter_hidden_array(result);
}

static NSData *(*orig_dataWithContentsOfFile)(id, SEL, NSString *) = NULL;
static NSData *swz_dataWithContentsOfFile(id self, SEL _cmd, NSString *path) {
    if (!orig_dataWithContentsOfFile) return nil;
    char clean[2048];
    int blocked = 0;
    if (path_for_call(path, clean, sizeof(clean), &blocked)) {
        NSString *mapped = [NSString stringWithUTF8String:clean];
        return mapped ? orig_dataWithContentsOfFile(self, _cmd, mapped) : nil;
    }
    if (blocked) return nil;
    return orig_dataWithContentsOfFile(self, _cmd, path);
}

static NSData *(*orig_dataWithContentsOfFileOptions)(id, SEL, NSString *, NSDataReadingOptions, NSError **) = NULL;
static NSData *swz_dataWithContentsOfFileOptions(id self, SEL _cmd, NSString *path,
                                                 NSDataReadingOptions options, NSError **error) {
    if (!orig_dataWithContentsOfFileOptions) return nil;
    char clean[2048];
    int blocked = 0;
    if (path_for_call(path, clean, sizeof(clean), &blocked)) {
        NSString *mapped = [NSString stringWithUTF8String:clean];
        return mapped ? orig_dataWithContentsOfFileOptions(self, _cmd, mapped, options, error) : nil;
    }
    if (blocked) return nil;
    return orig_dataWithContentsOfFileOptions(self, _cmd, path, options, error);
}

static NSDictionary *(*orig_processInfoEnvironment)(id, SEL) = NULL;
static NSDictionary *swz_processInfoEnvironment(id self, SEL _cmd) {
    if (!orig_processInfoEnvironment) return nil;
    NSDictionary *env = orig_processInfoEnvironment(self, _cmd);
    if (![env isKindOfClass:[NSDictionary class]]) return env;
    NSMutableDictionary *filtered = [env mutableCopy];
    for (id key in [filtered allKeys]) {
        if (![key isKindOfClass:[NSString class]]) continue;
        const char *name = [(NSString *)key UTF8String];
        if (name && is_hidden_env_name(name)) [filtered removeObjectForKey:key];
    }
    return [filtered copy];
}

static void install_clean_swizzles(void) {
    Class fm = [NSFileManager class];
    IMP prev = NULL;
    prev = replace_method(fm, @selector(fileExistsAtPath:), (IMP)swz_fileExistsAtPath, NO);
    if (prev && !orig_fileExistsAtPath) orig_fileExistsAtPath = (BOOL (*)(id, SEL, NSString *))prev;
    prev = replace_method(fm, @selector(fileExistsAtPath:isDirectory:), (IMP)swz_fileExistsAtPathIsDir, NO);
    if (prev && !orig_fileExistsAtPathIsDir) orig_fileExistsAtPathIsDir = (BOOL (*)(id, SEL, NSString *, BOOL *))prev;
    prev = replace_method(fm, @selector(contentsOfDirectoryAtPath:error:), (IMP)swz_contentsOfDirectoryAtPath, NO);
    if (prev && !orig_contentsOfDirectoryAtPath) orig_contentsOfDirectoryAtPath = (NSArray *(*)(id, SEL, NSString *, NSError **))prev;

    Class nd = [NSData class];
    prev = replace_method(nd, @selector(dataWithContentsOfFile:), (IMP)swz_dataWithContentsOfFile, YES);
    if (prev && !orig_dataWithContentsOfFile) orig_dataWithContentsOfFile = (NSData *(*)(id, SEL, NSString *))prev;
    prev = replace_method(nd, @selector(dataWithContentsOfFile:options:error:), (IMP)swz_dataWithContentsOfFileOptions, YES);
    if (prev && !orig_dataWithContentsOfFileOptions) orig_dataWithContentsOfFileOptions = (NSData *(*)(id, SEL, NSString *, NSDataReadingOptions, NSError **))prev;

    Class pi = [NSProcessInfo class];
    prev = replace_method(pi, @selector(environment), (IMP)swz_processInfoEnvironment, NO);
    if (prev && !orig_processInfoEnvironment) orig_processInfoEnvironment = (NSDictionary *(*)(id, SEL))prev;
}

// UnityFramework loads after this dylib's constructor. Poll for it, then
// rebind its imports. No __TEXT bytes are ever written here: iOS 27 TXM kills
// the process with CODESIGNING/Invalid Page when a modified code page is
// executed (BUG-029).
static void *rebind_retry_thread(void *arg) {
    (void)arg;
    for (int i = 0; i < 150; i++) {
        usleep(100 * 1000);
        cache_self_image();
        uint32_t n = _dyld_image_count();
        int found = 0;
        for (uint32_t j = 0; j < n; j++) {
            const char *nm = _dyld_get_image_name(j);
            if (nm && strstr(nm, "UnityFramework.framework/UnityFramework")) { found = 1; break; }
        }
        if (found) {
            usleep(500 * 1000);
            install_rebinds();
            return NULL;
        }
    }
    return NULL;
}

void bsr_runtime_init(void) {
    static int once = 0;
    if (once) return;
    once = 1;
    strings_init();
    cache_self_image();
    cache_clean_paths();
    // Resolve diag's raw libc pointers before fishhook rebinds anything.
    bs_diag_init();
    // Resolve orig_* before any swizzle can call redirect_path (orig_lstat).
    install_rebinds();
    install_clean_swizzles();
    pthread_t th;
    if (pthread_create(&th, NULL, rebind_retry_thread, NULL) == 0) {
        pthread_detach(th);
    }
}
