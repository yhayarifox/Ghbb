#import <Foundation/Foundation.h>

#include "BSPaths.h"

#include <string.h>
#include <sys/stat.h>

__thread int bs_internal_depth = 0;

char bs_bundle_path[1024] = {0};
char bs_clean_root[1024] = {0};
volatile bool bs_snapshot_ready = false;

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
    "BlackSword.dylib", "BlackSword.app", NULL,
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

void bs_paths_init(void) {
    NSString *bundle = [[NSBundle mainBundle] bundlePath];
    if (bundle) strncpy(bs_bundle_path, bundle.UTF8String, sizeof(bs_bundle_path) - 1);
}
