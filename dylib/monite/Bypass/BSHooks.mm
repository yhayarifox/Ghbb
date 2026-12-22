#import <Foundation/Foundation.h>
#import <objc/runtime.h>

#include "BSHooks.h"
#include "BSPaths.h"
#include "BSRebind.h"

#include <dirent.h>
#include <errno.h>
#include <fcntl.h>
#include <stdarg.h>
#include <stdio.h>
#include <string.h>
#include <sys/stat.h>
#include <sys/xattr.h>
#include <unistd.h>

#ifndef ENOATTR
#define ENOATTR 93
#endif

static char g_scratch[4096];

static bool resolve(const char *path, char *out, size_t outlen) {
    if (!path) return false;
    return bs_redirect_path(path, out, outlen);
}

/* The snapshot extractor must reach the real filesystem. */
#define BS_PASSTHROUGH() (bs_internal_depth > 0)

/* ---- libc ---- */

static int (*orig_open)(const char *, int, ...);
static int hook_open(const char *path, int flags, ...) {
    mode_t mode = 0;
    if (flags & O_CREAT) {
        va_list args;
        va_start(args, flags);
        mode = (mode_t)va_arg(args, int);
        va_end(args);
    }
    if (BS_PASSTHROUGH()) return orig_open(path, flags, mode);
    if (bs_is_hidden(path)) { errno = ENOENT; return -1; }
    if (resolve(path, g_scratch, sizeof(g_scratch))) return orig_open(g_scratch, flags, mode);
    return orig_open(path, flags, mode);
}

static int (*orig_openat)(int, const char *, int, ...);
static int hook_openat(int dirfd, const char *path, int flags, ...) {
    mode_t mode = 0;
    if (flags & O_CREAT) {
        va_list args;
        va_start(args, flags);
        mode = (mode_t)va_arg(args, int);
        va_end(args);
    }
    if (BS_PASSTHROUGH()) return orig_openat(dirfd, path, flags, mode);
    if (bs_is_hidden(path)) { errno = ENOENT; return -1; }
    if (path && path[0] == '/' && resolve(path, g_scratch, sizeof(g_scratch))) {
        return orig_openat(dirfd, g_scratch, flags, mode);
    }
    return orig_openat(dirfd, path, flags, mode);
}

static FILE *(*orig_fopen)(const char *, const char *);
static FILE *hook_fopen(const char *path, const char *mode) {
    if (BS_PASSTHROUGH()) return orig_fopen(path, mode);
    if (bs_is_hidden(path)) { errno = ENOENT; return NULL; }
    if (resolve(path, g_scratch, sizeof(g_scratch))) {
        FILE *file = orig_fopen(g_scratch, mode);
        if (file) return file;
    }
    return orig_fopen(path, mode);
}

static int (*orig_stat)(const char *, struct stat *);
static int hook_stat(const char *path, struct stat *info) {
    if (BS_PASSTHROUGH()) return orig_stat(path, info);
    if (bs_is_hidden(path)) { errno = ENOENT; return -1; }
    if (resolve(path, g_scratch, sizeof(g_scratch))) {
        if (orig_stat(g_scratch, info) == 0) return 0;
    }
    return orig_stat(path, info);
}

static int (*orig_lstat)(const char *, struct stat *);
static int hook_lstat(const char *path, struct stat *info) {
    if (BS_PASSTHROUGH()) return orig_lstat(path, info);
    if (bs_is_hidden(path)) { errno = ENOENT; return -1; }
    if (resolve(path, g_scratch, sizeof(g_scratch))) {
        if (orig_lstat(g_scratch, info) == 0) return 0;
    }
    return orig_lstat(path, info);
}

static int (*orig_access)(const char *, int);
static int hook_access(const char *path, int mode) {
    if (BS_PASSTHROUGH()) return orig_access(path, mode);
    if (bs_is_hidden(path)) { errno = ENOENT; return -1; }
    if (resolve(path, g_scratch, sizeof(g_scratch))) {
        if (orig_access(g_scratch, mode) == 0) return 0;
    }
    return orig_access(path, mode);
}

static ssize_t (*orig_readlink)(const char *, char *, size_t);
static ssize_t hook_readlink(const char *path, char *buffer, size_t size) {
    if (BS_PASSTHROUGH()) return orig_readlink(path, buffer, size);
    if (bs_is_hidden(path)) { errno = ENOENT; return -1; }
    return orig_readlink(path, buffer, size);
}

static ssize_t (*orig_getxattr)(const char *, const char *, void *, size_t, uint32_t, int);
static ssize_t hook_getxattr(const char *path, const char *name, void *value, size_t size,
                             uint32_t position, int options) {
    if (BS_PASSTHROUGH()) return orig_getxattr(path, name, value, size, position, options);
    if (bs_is_hidden(path)) { errno = ENOATTR; return -1; }
    return orig_getxattr(path, name, value, size, position, options);
}

static DIR *(*orig_opendir)(const char *);
static DIR *hook_opendir(const char *path) {
    if (BS_PASSTHROUGH()) return orig_opendir(path);
    if (bs_is_hidden(path)) { errno = ENOENT; return NULL; }
    if (resolve(path, g_scratch, sizeof(g_scratch))) {
        DIR *dir = orig_opendir(g_scratch);
        if (dir) return dir;
    }
    return orig_opendir(path);
}

/* ---- Foundation ---- */

static BOOL (*orig_fileExistsPath)(id, SEL, NSString *);
static BOOL hook_fileExistsPath(id self, SEL _cmd, NSString *path) {
    if (BS_PASSTHROUGH()) return ((BOOL (*)(id, SEL, NSString *))orig_fileExistsPath)(self, _cmd, path);
    const char *raw = path.UTF8String;
    if (bs_is_hidden(raw)) return NO;
    if (resolve(raw, g_scratch, sizeof(g_scratch))) {
        if (((BOOL (*)(id, SEL, NSString *))orig_fileExistsPath)(
                self, _cmd, [NSString stringWithUTF8String:g_scratch])) {
            return YES;
        }
    }
    return ((BOOL (*)(id, SEL, NSString *))orig_fileExistsPath)(self, _cmd, path);
}

static BOOL (*orig_fileExistsPathDir)(id, SEL, NSString *, BOOL *);
static BOOL hook_fileExistsPathDir(id self, SEL _cmd, NSString *path, BOOL *isDir) {
    if (BS_PASSTHROUGH()) {
        return ((BOOL (*)(id, SEL, NSString *, BOOL *))orig_fileExistsPathDir)(self, _cmd, path, isDir);
    }
    const char *raw = path.UTF8String;
    if (bs_is_hidden(raw)) return NO;
    if (resolve(raw, g_scratch, sizeof(g_scratch))) {
        return ((BOOL (*)(id, SEL, NSString *, BOOL *))orig_fileExistsPathDir)(
            self, _cmd, [NSString stringWithUTF8String:g_scratch], isDir);
    }
    return ((BOOL (*)(id, SEL, NSString *, BOOL *))orig_fileExistsPathDir)(self, _cmd, path, isDir);
}

static NSDictionary *(*orig_attributes)(id, SEL, NSString *, NSError **);
static NSDictionary *hook_attributes(id self, SEL _cmd, NSString *path, NSError **error) {
    if (BS_PASSTHROUGH()) {
        return ((NSDictionary *(*)(id, SEL, NSString *, NSError **))orig_attributes)(self, _cmd, path, error);
    }
    const char *raw = path.UTF8String;
    if (bs_is_hidden(raw)) {
        if (error) *error = [NSError errorWithDomain:NSCocoaErrorDomain code:NSFileNoSuchFileError userInfo:nil];
        return nil;
    }
    if (resolve(raw, g_scratch, sizeof(g_scratch))) {
        NSDictionary *result = ((NSDictionary *(*)(id, SEL, NSString *, NSError **))orig_attributes)(
            self, _cmd, [NSString stringWithUTF8String:g_scratch], error);
        if (result) return result;
    }
    return ((NSDictionary *(*)(id, SEL, NSString *, NSError **))orig_attributes)(self, _cmd, path, error);
}

static NSArray *(*orig_contentsOfDirectory)(id, SEL, NSString *, NSError **);
static NSArray *hook_contentsOfDirectory(id self, SEL _cmd, NSString *path, NSError **error) {
    if (BS_PASSTHROUGH()) {
        return ((NSArray *(*)(id, SEL, NSString *, NSError **))orig_contentsOfDirectory)(self, _cmd, path, error);
    }
    if (resolve(path.UTF8String, g_scratch, sizeof(g_scratch))) {
        return ((NSArray *(*)(id, SEL, NSString *, NSError **))orig_contentsOfDirectory)(
            self, _cmd, [NSString stringWithUTF8String:g_scratch], error);
    }
    return ((NSArray *(*)(id, SEL, NSString *, NSError **))orig_contentsOfDirectory)(self, _cmd, path, error);
}

static NSData *(*orig_dataWithContents)(id, SEL, NSString *);
static NSData *hook_dataWithContents(id self, SEL _cmd, NSString *path) {
    if (BS_PASSTHROUGH()) return ((NSData *(*)(id, SEL, NSString *))orig_dataWithContents)(self, _cmd, path);
    const char *raw = path.UTF8String;
    if (bs_is_hidden(raw)) return nil;
    if (resolve(raw, g_scratch, sizeof(g_scratch))) {
        NSData *data = ((NSData *(*)(id, SEL, NSString *))orig_dataWithContents)(
            self, _cmd, [NSString stringWithUTF8String:g_scratch]);
        if (data) return data;
    }
    return ((NSData *(*)(id, SEL, NSString *))orig_dataWithContents)(self, _cmd, path);
}

static NSData *(*orig_dataWithContentsOpts)(id, SEL, NSString *, NSDataReadingOptions, NSError **);
static NSData *hook_dataWithContentsOpts(id self, SEL _cmd, NSString *path,
                                         NSDataReadingOptions options, NSError **error) {
    if (BS_PASSTHROUGH()) {
        return ((NSData *(*)(id, SEL, NSString *, NSDataReadingOptions, NSError **))orig_dataWithContentsOpts)(
            self, _cmd, path, options, error);
    }
    const char *raw = path.UTF8String;
    if (bs_is_hidden(raw)) {
        if (error) *error = [NSError errorWithDomain:NSCocoaErrorDomain code:NSFileReadNoSuchFileError userInfo:nil];
        return nil;
    }
    if (resolve(raw, g_scratch, sizeof(g_scratch))) {
        NSData *data = ((NSData *(*)(id, SEL, NSString *, NSDataReadingOptions, NSError **))orig_dataWithContentsOpts)(
            self, _cmd, [NSString stringWithUTF8String:g_scratch], options, error);
        if (data) return data;
    }
    return ((NSData *(*)(id, SEL, NSString *, NSDataReadingOptions, NSError **))orig_dataWithContentsOpts)(
        self, _cmd, path, options, error);
}

static NSString *(*orig_stringWithContents)(id, SEL, NSString *, NSStringEncoding, NSError **);
static NSString *hook_stringWithContents(id self, SEL _cmd, NSString *path,
                                         NSStringEncoding encoding, NSError **error) {
    if (BS_PASSTHROUGH()) {
        return ((NSString *(*)(id, SEL, NSString *, NSStringEncoding, NSError **))orig_stringWithContents)(
            self, _cmd, path, encoding, error);
    }
    const char *raw = path.UTF8String;
    if (bs_is_hidden(raw)) return nil;
    if (resolve(raw, g_scratch, sizeof(g_scratch))) {
        NSString *text = ((NSString *(*)(id, SEL, NSString *, NSStringEncoding, NSError **))orig_stringWithContents)(
            self, _cmd, [NSString stringWithUTF8String:g_scratch], encoding, error);
        if (text) return text;
    }
    return ((NSString *(*)(id, SEL, NSString *, NSStringEncoding, NSError **))orig_stringWithContents)(
        self, _cmd, path, encoding, error);
}

static NSString *(*orig_bundlePathForResource)(id, SEL, NSString *, NSString *);
static NSString *hook_bundlePathForResource(id self, SEL _cmd, NSString *name, NSString *ext) {
    if (BS_PASSTHROUGH()) {
        return ((NSString *(*)(id, SEL, NSString *, NSString *))orig_bundlePathForResource)(self, _cmd, name, ext);
    }
    NSString *path = ((NSString *(*)(id, SEL, NSString *, NSString *))orig_bundlePathForResource)(
        self, _cmd, name, ext);
    if (path && bs_is_hidden(path.UTF8String)) return nil;
    return path;
}

static IMP replace_imp(Class cls, SEL selector, IMP replacement) {
    Method method = class_getInstanceMethod(cls, selector);
    if (!method) return NULL;
    return method_setImplementation(method, replacement);
}

static IMP replace_class_imp(Class cls, SEL selector, IMP replacement) {
    Method method = class_getClassMethod(cls, selector);
    if (!method) return NULL;
    return method_setImplementation(method, replacement);
}

int bs_install_file_hooks(void) {
    BSBinding bindings[] = {
        {"open", (void *)hook_open, (void **)&orig_open},
        {"openat", (void *)hook_openat, (void **)&orig_openat},
        {"fopen", (void *)hook_fopen, (void **)&orig_fopen},
        {"stat", (void *)hook_stat, (void **)&orig_stat},
        {"lstat", (void *)hook_lstat, (void **)&orig_lstat},
        {"access", (void *)hook_access, (void **)&orig_access},
        {"readlink", (void *)hook_readlink, (void **)&orig_readlink},
        {"getxattr", (void *)hook_getxattr, (void **)&orig_getxattr},
        {"opendir", (void *)hook_opendir, (void **)&orig_opendir},
    };
    int patched = bs_rebind_symbols(bindings, (int)(sizeof(bindings) / sizeof(bindings[0])));

    Class manager = [NSFileManager class];
    orig_fileExistsPath = (BOOL (*)(id, SEL, NSString *))
        replace_imp(manager, @selector(fileExistsAtPath:), (IMP)hook_fileExistsPath);
    orig_fileExistsPathDir = (BOOL (*)(id, SEL, NSString *, BOOL *))
        replace_imp(manager, @selector(fileExistsAtPath:isDirectory:), (IMP)hook_fileExistsPathDir);
    orig_attributes = (NSDictionary *(*)(id, SEL, NSString *, NSError **))
        replace_imp(manager, @selector(attributesOfItemAtPath:error:), (IMP)hook_attributes);
    orig_contentsOfDirectory = (NSArray *(*)(id, SEL, NSString *, NSError **))
        replace_imp(manager, @selector(contentsOfDirectoryAtPath:error:), (IMP)hook_contentsOfDirectory);
    orig_dataWithContents = (NSData *(*)(id, SEL, NSString *))
        replace_class_imp([NSData class], @selector(dataWithContentsOfFile:), (IMP)hook_dataWithContents);
    orig_dataWithContentsOpts = (NSData *(*)(id, SEL, NSString *, NSDataReadingOptions, NSError **))
        replace_class_imp([NSData class], @selector(dataWithContentsOfFile:options:error:),
                          (IMP)hook_dataWithContentsOpts);
    orig_stringWithContents = (NSString *(*)(id, SEL, NSString *, NSStringEncoding, NSError **))
        replace_class_imp([NSString class], @selector(stringWithContentsOfFile:encoding:error:),
                          (IMP)hook_stringWithContents);
    orig_bundlePathForResource = (NSString *(*)(id, SEL, NSString *, NSString *))
        replace_imp([NSBundle class], @selector(pathForResource:ofType:),
                    (IMP)hook_bundlePathForResource);
    return patched;
}
