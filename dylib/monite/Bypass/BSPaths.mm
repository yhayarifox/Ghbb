#import <Foundation/Foundation.h>

#include "BSPaths.h"
#include "BSZip.h"

#include <string.h>
#include <sys/stat.h>

__thread int bs_internal_depth = 0;

char bs_bundle_path[1024] = {0};
char bs_clean_root[1024] = {0};
volatile bool bs_snapshot_ready = false;

static const char *kSnapshotName = "blacksword.zip";
static const char *kMarkerName = ".bs_snapshot";

static const char *kHiddenFragments[] = {
    "/var/jb", "/Library/MobileSubstrate", "/usr/lib/libsubstrate", "/usr/lib/libsubstitute",
    "/usr/lib/libellekit", "/usr/lib/libhooker", "/usr/lib/TweakInject", "/usr/lib/frida",
    "/usr/lib/libfrida", "/usr/lib/libcycript", "/usr/bin/cycript", "/usr/sbin/sshd",
    "/usr/libexec/cydia", "/Applications/Cydia.app", "/Applications/Sileo.app",
    "/Applications/Zebra.app", "/private/etc/apt", "/private/var/lib/dpkg",
    "/private/var/lib/apt", "/bin/bash", "/bin/sh", "/usr/bin/ssh", "/etc/ssh",
    "/private/var/jb", "/usr/libexec/sftp-server", "/usr/lib/libjailbreak",
    "CydiaSubstrate", "libblackjack", "/.installed_unc0ver", "/.bootstrapped",
    "/etc/fstab", "/etc/apt", "/etc/dpkg", "/var/cache/apt", "/var/lib/cydia",
    "/usr/libexec/cydia", "/usr/share/jailbreak", "/usr/libexec/dpkg",
    "frida", "TrollStore", "corellium", "libcynject", "/usr/sbin/frida",
    "/var/mobile/Library/Preferences/com.saurik", "org.coolstar.sileo",
    "/var/log/syslog", "/etc/ssh/sshd_config",
    NULL,
};

static const char *kOwnFragments[] = {
    "blacksword.zip", "Monite.dylib", "BlackSword", "bs_snapshot", NULL,
};

static bool contains_any(const char *path, const char **fragments) {
    if (!path) return false;
    for (int i = 0; fragments[i]; i++) {
        if (strstr(path, fragments[i])) return true;
    }
    return false;
}

bool bs_is_hidden(const char *path) {
    return contains_any(path, kHiddenFragments) || contains_any(path, kOwnFragments);
}
bool bs_is_own_artifact(const char *path) { return contains_any(path, kOwnFragments); }

bool bs_redirect_path(const char *path, char *out, size_t outlen) {
    if (!bs_snapshot_ready || !path || !bs_bundle_path[0] || !bs_clean_root[0]) return false;
    const char *hit = strstr(path, bs_bundle_path);
    if (!hit) return false;
    if (strstr(path, bs_clean_root)) return false;
    if (bs_is_own_artifact(path)) return false;

    size_t prefix = (size_t)(hit - path);
    size_t rest = strlen(hit + strlen(bs_bundle_path));
    if (prefix + strlen(bs_clean_root) + rest + 1 >= outlen) return false;
    memcpy(out, path, prefix);
    strcpy(out + prefix, bs_clean_root);
    strcat(out, hit + strlen(bs_bundle_path));
    return true;
}

static NSString *snapshot_zip_path(void) {
    return [[[NSBundle mainBundle] bundlePath]
            stringByAppendingPathComponent:[NSString stringWithUTF8String:kSnapshotName]];
}

static void prepare_snapshot_sync(void) {
    NSString *zipPath = snapshot_zip_path();
    NSFileManager *manager = [NSFileManager defaultManager];
    if (![manager fileExistsAtPath:zipPath]) {
        NSLog(@"[blacksword] snapshot missing: %@", zipPath);
        return;
    }

    NSDictionary *attributes = [manager attributesOfItemAtPath:zipPath error:nil];
    unsigned long long zipSize = [attributes fileSize];
    NSString *support = [NSSearchPathForDirectoriesInDomains(NSApplicationSupportDirectory,
                                                             NSUserDomainMask, YES) firstObject];
    if (!support) return;
    NSString *root = [support stringByAppendingPathComponent:@"BlackSword/clean"];
    NSString *marker = [root stringByAppendingPathComponent:[NSString stringWithUTF8String:kMarkerName]];
    NSString *stamp = [NSString stringWithFormat:@"%llu", zipSize];

    if ([manager fileExistsAtPath:marker] &&
        [[NSString stringWithContentsOfFile:marker encoding:NSUTF8StringEncoding error:nil]
            isEqualToString:stamp]) {
        strncpy(bs_clean_root, root.UTF8String, sizeof(bs_clean_root) - 1);
        bs_snapshot_ready = true;
        NSLog(@"[blacksword] snapshot ready at %@", root);
        return;
    }

    [manager removeItemAtPath:root error:nil];
    [manager createDirectoryAtPath:root withIntermediateDirectories:YES attributes:nil error:nil];

    NSDate *start = [NSDate date];
    bool ok = bs_unzip(zipPath.UTF8String, root.UTF8String);
    NSTimeInterval elapsed = -[start timeIntervalSinceNow];
    NSLog(@"[blacksword] snapshot extract ok=%d entries=%zu in %.1fs",
          ok, bs_unzip_entry_count(), elapsed);

    if (!ok && bs_unzip_entry_count() == 0) {
        [manager removeItemAtPath:root error:nil];
        return;
    }
    [stamp writeToFile:marker atomically:YES encoding:NSUTF8StringEncoding error:nil];
    strncpy(bs_clean_root, root.UTF8String, sizeof(bs_clean_root) - 1);
    bs_snapshot_ready = true;
}

void bs_snapshot_prepare(void) {
    NSString *bundle = [[NSBundle mainBundle] bundlePath];
    if (bundle) strncpy(bs_bundle_path, bundle.UTF8String, sizeof(bs_bundle_path) - 1);
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        dispatch_async(dispatch_get_global_queue(QOS_CLASS_UTILITY, 0), ^{
            /* Let the game's first frames land before a 1 GB unpack. */
            [NSThread sleepForTimeInterval:2.0];
            bs_internal_depth++;
            prepare_snapshot_sync();
            bs_internal_depth--;
        });
    });
}
