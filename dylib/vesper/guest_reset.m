// guest_reset.m — local guest wipe for Free Fire 1.135.1 (menu + GUEST_RESET build).
//
// Free Fire keeps the guest UID/password in the iOS Keychain, which survives
// app deletion under the same signing identity, so a banned guest keeps
// coming back. UnityFramework's BeeTalk SDK exposes the game's own wipe:
// +[BeeTalk resetGuest] closes a live guest session and tail-calls
// +[BTSessionGuest removeGuestAccount], which deletes the Keychain entries
// and NSUserDefaults keys under the *currently selected* environment name
// (BTSessionGuest's uidIdentifer/passwordIdentifier getters branch on
// [BTUtility appParameters][@"env"] == @"production": production uses
// kGuestAccountUid.., sandbox uses the ...Sandbox variants).
//
// That env switch is global state set later by the Garena SDK. A reset that
// runs before it is set would only touch the sandbox names and leave the
// production guest behind. So a wipe pass does three things:
//   1. calls the game chain (+[BeeTalk resetGuest], +[BTSessionGuest
//      removeGuestAccount]) so any active guest/temp session is closed;
//   2. wipes every production and sandbox account name directly through
//      +[BTKeychainService sharedInstance] and both NSUserDefaults suites;
//   3. sweeps the Keychain directly through Security.framework (default
//      access group and AppGroup) for every generic-password item whose
//      account is a guest name or contains "guest" (covers a service-name
//      drift the SDK wrapper would miss), removes guest-named defaults keys,
//      then verifies by reading everything back.
//
// Two entry points:
//   bs_guest_reset_start()  — GUEST_RESET build only, runs once when the
//                             one-shot marker is unset;
//   bs_guest_reset_manual() — the in-menu "Reset Guest" control, always
//                             available, ignores the marker.
//
// The SDK classes only exist once UnityFramework is loaded, so a watcher
// thread polls for them and hops to the main queue.

#import "guest_reset.h"
#import <UIKit/UIKit.h>
#import <Security/Security.h>
#import <objc/message.h>
#import <objc/runtime.h>
#import <pthread.h>
#import <unistd.h>

static NSString *const kBSGuestResetMarker = @"bs.guestReset.done.v2";
static NSString *const kBSGuestKeychainService = @"";

static UIWindow *g_alert_window = nil;
static int g_watching = 0;   // raw pthread watcher alive
static BOOL g_running = NO;  // wipe pass in flight (main queue only)
static char g_reason[32] = "auto"; // label for the alert ("auto" / "menu")

// Account names selected by BTSessionGuest's env-aware getters (see
// -[BTSessionGuest uidIdentifer] / uidGroupIdentifer / passwordIdentifier /
// passwordGroupIdentifier). Both sets must go, regardless of currentEnvType.
static NSArray<NSString *> *bs_guest_prod_names(void) {
    return @[ @"kGuestAccountUid",
              @"kGuestAccountPassword",
              @"kGuestAccountGroupUid",
              @"kGuestAccountGroupPassword" ];
}

static NSArray<NSString *> *bs_guest_sandbox_names(void) {
    return @[ @"kGuestAccountUidSandbox",
              @"kGuestAccountPasswordSandbox",
              @"kGuestAccountGroupUidSandbox",
              @"kGuestAccountGroupPasswordSandbox" ];
}

static NSArray<NSString *> *bs_guest_all_names(void) {
    NSMutableArray<NSString *> *all = [NSMutableArray array];
    [all addObjectsFromArray:bs_guest_prod_names()];
    [all addObjectsFromArray:bs_guest_sandbox_names()];
    return all;
}

static BOOL bs_guest_name_matches(id account) {
    if (![account isKindOfClass:[NSString class]]) return NO;
    if ([bs_guest_all_names() containsObject:account]) return YES;
    return [account rangeOfString:@"guest" options:NSCaseInsensitiveSearch].location != NSNotFound;
}

static Class bs_guest_class(const char *name) {
    return objc_lookUpClass(name);
}

static BOOL bs_responds(id target, const char *sel_name) {
    if (!target) return NO;
    SEL sel = sel_registerName(sel_name);
    return sel && class_respondsToSelector(object_getClass(target), sel);
}

static BOOL bs_guest_bool(id target, const char *sel_name) {
    if (!bs_responds(target, sel_name)) return NO;
    SEL sel = sel_registerName(sel_name);
    return ((BOOL (*)(id, SEL))objc_msgSend)(target, sel);
}

static void bs_guest_void(id target, const char *sel_name) {
    if (!bs_responds(target, sel_name)) return;
    SEL sel = sel_registerName(sel_name);
    ((void (*)(id, SEL))objc_msgSend)(target, sel);
}

static id bs_guest_obj(id target, const char *sel_name) {
    if (!bs_responds(target, sel_name)) return nil;
    SEL sel = sel_registerName(sel_name);
    return ((id (*)(id, SEL))objc_msgSend)(target, sel);
}

static BOOL bs_guest_login_exists(Class bee, Class guest) {
    if (guest && bs_guest_bool((id)guest, "guestLoginExisted")) return YES;
    if (bee && bs_guest_bool((id)bee, "hasGuestAccount")) return YES;
    return NO;
}

static NSString *bs_guest_group(Class guest) {
    NSString *group = nil;
    if (guest) {
        id g = bs_guest_obj((id)guest, "accessGroup");
        if ([g isKindOfClass:[NSString class]] && [(NSString *)g length] > 0) group = g;
    }
    if (group.length == 0) {
        id plist_group = [[NSBundle mainBundle].infoDictionary objectForKey:@"AppGroup"];
        if ([plist_group isKindOfClass:[NSString class]]) group = plist_group;
    }
    return group.length > 0 ? group : nil;
}

#pragma mark - SDK keychain wrapper

static id bs_kc_get(id kc, NSString *account, NSString *group) {
    if (!kc || !account) return nil;
    if (group.length > 0 && bs_responds(kc, "passwordForService:account:accessGroup:")) {
        SEL sel = sel_registerName("passwordForService:account:accessGroup:");
        return ((id (*)(id, SEL, id, id, id))objc_msgSend)(
            kc, sel, kBSGuestKeychainService, account, group);
    }
    if (bs_responds(kc, "passwordForService:account:")) {
        SEL sel = sel_registerName("passwordForService:account:");
        return ((id (*)(id, SEL, id, id))objc_msgSend)(
            kc, sel, kBSGuestKeychainService, account);
    }
    return nil;
}

static void bs_kc_delete(id kc, NSString *account, NSString *group) {
    if (!kc || !account) return;
    if (group.length > 0 && bs_responds(kc, "deletePasswordForService:account:accessGroup:")) {
        SEL sel = sel_registerName("deletePasswordForService:account:accessGroup:");
        ((void (*)(id, SEL, id, id, id))objc_msgSend)(
            kc, sel, kBSGuestKeychainService, account, group);
    }
    if (bs_responds(kc, "deletePasswordForService:account:")) {
        SEL sel = sel_registerName("deletePasswordForService:account:");
        ((void (*)(id, SEL, id, id))objc_msgSend)(
            kc, sel, kBSGuestKeychainService, account);
    }
}

#pragma mark - raw Security.framework keychain

// Lists every generic-password item visible to the process (default access
// group) or to `group`, as attribute dictionaries.
static NSArray<NSDictionary *> *bs_kc_raw_items(NSString *group) {
    NSMutableDictionary *q = [NSMutableDictionary dictionary];
    q[(__bridge id)kSecClass] = (__bridge id)kSecClassGenericPassword;
    q[(__bridge id)kSecReturnAttributes] = @YES;
    q[(__bridge id)kSecMatchLimit] = (__bridge id)kSecMatchLimitAll;
    if (group.length > 0) q[(__bridge id)kSecAttrAccessGroup] = group;
    CFTypeRef res = NULL;
    OSStatus st = SecItemCopyMatching((__bridge CFDictionaryRef)q, &res);
    if (st != errSecSuccess || !res) return @[];
    id obj = (__bridge_transfer id)res;
    if ([obj isKindOfClass:[NSArray class]]) return obj;
    if ([obj isKindOfClass:[NSDictionary class]]) return @[ obj ];
    return @[];
}

// Counts raw Keychain items that match one account-name set.
static int bs_kc_raw_count(NSString *group, NSArray<NSString *> *names) {
    int count = 0;
    for (NSDictionary *attrs in bs_kc_raw_items(group)) {
        id account = attrs[(__bridge id)kSecAttrAccount];
        if ([account isKindOfClass:[NSString class]] && [names containsObject:account]) count++;
    }
    return count;
}

// Counts raw Keychain items for any guest-looking account in either name set.
static int bs_kc_raw_guest_count(NSString *group) {
    int count = 0;
    for (NSDictionary *attrs in bs_kc_raw_items(group)) {
        if (bs_guest_name_matches(attrs[(__bridge id)kSecAttrAccount])) count++;
    }
    return count;
}

// Deletes every guest-looking item from the default group and from `group`.
static int bs_kc_raw_sweep(NSString *group) {
    int deleted = 0;
    NSMutableArray<NSString *> *groups = [NSMutableArray arrayWithObject:@""];
    if (group.length > 0) [groups addObject:group];

    for (NSString *g in groups) {
        for (NSDictionary *attrs in bs_kc_raw_items(g.length > 0 ? g : nil)) {
            id account = attrs[(__bridge id)kSecAttrAccount];
            if (!bs_guest_name_matches(account)) continue;
            id svce = attrs[(__bridge id)kSecAttrService];

            // Delete by exact attributes. First try without an access group
            // (the process default group); then with the group for items that
            // live in the AppGroup keychain.
            NSMutableDictionary *dq = [NSMutableDictionary dictionary];
            dq[(__bridge id)kSecClass] = (__bridge id)kSecClassGenericPassword;
            dq[(__bridge id)kSecAttrAccount] = account;
            if ([svce isKindOfClass:[NSString class]]) dq[(__bridge id)kSecAttrService] = svce;
            OSStatus st = SecItemDelete((__bridge CFDictionaryRef)dq);
            if (st == errSecSuccess) {
                deleted++;
            } else if (group.length > 0) {
                dq[(__bridge id)kSecAttrAccessGroup] = group;
                st = SecItemDelete((__bridge CFDictionaryRef)dq);
                if (st == errSecSuccess) deleted++;
            }
        }
    }
    return deleted;
}

static int bs_kc_raw_delete_by_name(NSString *account, NSString *group) {
    int deleted = 0;
    NSArray<NSString *> *groups = group.length > 0 ? @[ @"", group ] : @[ @"" ];
    for (NSString *g in groups) {
        NSMutableDictionary *dq = [NSMutableDictionary dictionary];
        dq[(__bridge id)kSecClass] = (__bridge id)kSecClassGenericPassword;
        dq[(__bridge id)kSecAttrAccount] = account;
        dq[(__bridge id)kSecAttrService] = kBSGuestKeychainService;
        if (g.length > 0) dq[(__bridge id)kSecAttrAccessGroup] = g;
        if (SecItemDelete((__bridge CFDictionaryRef)dq) == errSecSuccess) deleted++;
    }
    return deleted;
}

#pragma mark - defaults / combined counts

static int bs_defaults_guest_count(NSUserDefaults *d) {
    if (!d) return 0;
    int count = 0;
    NSDictionary *all = [d dictionaryRepresentation];
    for (id key in all) {
        if ([key isKindOfClass:[NSString class]] &&
            [(NSString *)key rangeOfString:@"guest" options:NSCaseInsensitiveSearch].location != NSNotFound) {
            count++;
        }
    }
    for (NSString *name in bs_guest_all_names()) {
        if ([d objectForKey:name] != nil) {
            // Already counted when the key contains "guest" (every known name does not).
            if ([name rangeOfString:@"guest" options:NSCaseInsensitiveSearch].location == NSNotFound) count++;
        }
    }
    return count;
}

// Count of every guest trace visible through the SDK wrapper + raw keychain +
// defaults for one account-name set.
static int bs_guest_entries(id kc, NSUserDefaults *std, NSUserDefaults *suite,
                            NSString *group, NSArray<NSString *> *names) {
    int count = 0;
    for (NSString *name in names) {
        if (bs_kc_get(kc, name, nil) != nil) count++;
        if (group.length > 0 && bs_kc_get(kc, name, group) != nil) count++;
        if (std && [std objectForKey:name] != nil) count++;
        if (suite && [suite objectForKey:name] != nil) count++;
    }
    count += bs_kc_raw_count(nil, names);
    if (group.length > 0) count += bs_kc_raw_count(group, names);
    return count;
}

static void bs_guest_wipe_defaults_keys(NSUserDefaults *d) {
    if (!d) return;
    NSDictionary *all = [d dictionaryRepresentation];
    for (id key in all) {
        if ([key isKindOfClass:[NSString class]] &&
            [(NSString *)key rangeOfString:@"guest" options:NSCaseInsensitiveSearch].location != NSNotFound) {
            [d removeObjectForKey:key];
        }
    }
    [d synchronize];
}

static void bs_guest_wipe(id kc, NSUserDefaults *std, NSUserDefaults *suite,
                          NSString *group, NSArray<NSString *> *names) {
    for (NSString *name in names) {
        bs_kc_delete(kc, name, nil);
        if (group.length > 0) bs_kc_delete(kc, name, group);
        bs_kc_raw_delete_by_name(name, group);
        if (std) [std removeObjectForKey:name];
        if (suite) [suite removeObjectForKey:name];
    }
    [std synchronize];
    [suite synchronize];
}

#pragma mark - alert

static UIWindowScene *bs_guest_scene(void) {
    for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
        if ([scene isKindOfClass:[UIWindowScene class]]) return (UIWindowScene *)scene;
    }
    return nil;
}

static void bs_guest_alert_try(NSString *title, NSString *message, int tries) {
    UIWindowScene *scene = bs_guest_scene();
    if (!scene || !scene.windows.count) {
        if (tries > 0) {
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(500 * NSEC_PER_MSEC)),
                           dispatch_get_main_queue(), ^{
                bs_guest_alert_try(title, message, tries - 1);
            });
        }
        return;
    }

    UIWindow *window = [[UIWindow alloc] initWithWindowScene:scene];
    window.frame = scene.coordinateSpace.bounds;
    // Sits above the payload overlay window (10000010).
    window.windowLevel = 10000020;
    window.backgroundColor = [UIColor clearColor];
    window.rootViewController = [[UIViewController alloc] init];
    window.hidden = NO;
    g_alert_window = window;

    UIAlertController *alert =
        [UIAlertController alertControllerWithTitle:title
                                            message:message
                                     preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"OK"
                                              style:UIAlertActionStyleDefault
                                            handler:^(UIAlertAction *action) {
        (void)action;
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(300 * NSEC_PER_MSEC)),
                       dispatch_get_main_queue(), ^{
            g_alert_window.hidden = YES;
            g_alert_window = nil;
        });
    }]];
    [window.rootViewController presentViewController:alert animated:YES completion:nil];
}

#pragma mark - wipe pass

// Runs on the main queue. attempt 0 wipes; if anything is still readable
// (e.g. an async session close on the game side re-saved something), it
// retries the direct wipe up to two more times before reporting.
static void bs_guest_wipe_pass(Class bee, Class guest, Class kc_cls,
                               NSString *before_text, int attempt) {
    id kc = kc_cls ? bs_guest_obj((id)kc_cls, "sharedInstance") : nil;
    NSString *group = bs_guest_group(guest);
    NSUserDefaults *std = [NSUserDefaults standardUserDefaults];
    NSUserDefaults *suite = (group.length > 0)
        ? [[NSUserDefaults alloc] initWithSuiteName:group] : nil;

    NSArray<NSString *> *prod = bs_guest_prod_names();
    NSArray<NSString *> *sand = bs_guest_sandbox_names();

    @try {
        if (attempt == 0) {
            // Game's own chain: close an active guest/temp session, then its
            // own env-dependent account removal.
            bs_guest_void((id)bee, "resetGuest");
            bs_guest_void((id)guest, "removeGuestAccount");
        }
        bs_guest_wipe(kc, std, suite, group, prod);
        bs_guest_wipe(kc, std, suite, group, sand);
        bs_kc_raw_sweep(group);
        bs_guest_wipe_defaults_keys(std);
        bs_guest_wipe_defaults_keys(suite);
    } @catch (NSException *e) {
        (void)e;
    }

    int prod_after = bs_guest_entries(kc, std, suite, group, prod);
    int sand_after = bs_guest_entries(kc, std, suite, group, sand);
    int raw_after = bs_kc_raw_guest_count(nil);
    if (group.length > 0) raw_after += bs_kc_raw_guest_count(group);
    int def_after = bs_defaults_guest_count(std) + bs_defaults_guest_count(suite);
    BOOL game_after = bs_guest_login_exists(bee, guest);
    BOOL clean = (prod_after == 0 && sand_after == 0 && raw_after == 0 && def_after == 0);

    if (!clean && attempt < 2) {
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(800 * NSEC_PER_MSEC)),
                       dispatch_get_main_queue(), ^{
            bs_guest_wipe_pass(bee, guest, kc_cls, before_text, attempt + 1);
        });
        return;
    }

    if (clean) {
        NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
        [defaults setBool:YES forKey:kBSGuestResetMarker];
        [defaults synchronize];
    }
    g_running = NO;

    NSString *title = clean ? @"Guest Reset Complete" : @"Guest Reset FAILED";
    NSString *message = [NSString stringWithFormat:
        @"Source: %s\n"
         "Stored guest records before: %@\n"
         "Remaining after wipe: production=%d sandbox=%d keychain=%d defaults=%d gameCheck=%@\n\n"
         "%@",
        g_reason, before_text, prod_after, sand_after, raw_after, def_after,
        game_after ? @"YES" : @"NO",
        clean
            ? @"Close Free Fire completely, reopen it and log in as Guest for a new ID."
            : @"Some records could not be cleared. Restart Free Fire and tap Reset Guest again (or relaunch this build)."];
    bs_guest_alert_try(title, message, 60);
}

static void bs_guest_run_on_main(void) {
    if (g_running) return;
    Class bee = bs_guest_class("BeeTalk");
    Class guest = bs_guest_class("BTSessionGuest");
    Class kc_cls = bs_guest_class("BTKeychainService");
    if (!bee || !guest) return;
    g_running = YES;

    id kc = kc_cls ? bs_guest_obj((id)kc_cls, "sharedInstance") : nil;
    NSString *group = bs_guest_group(guest);
    NSUserDefaults *std = [NSUserDefaults standardUserDefaults];
    NSUserDefaults *suite = (group.length > 0)
        ? [[NSUserDefaults alloc] initWithSuiteName:group] : nil;

    int prod_before = bs_guest_entries(kc, std, suite, group, bs_guest_prod_names());
    int sand_before = bs_guest_entries(kc, std, suite, group, bs_guest_sandbox_names());
    int raw_before = bs_kc_raw_guest_count(nil);
    if (group.length > 0) raw_before += bs_kc_raw_guest_count(group);
    int def_before = bs_defaults_guest_count(std) + bs_defaults_guest_count(suite);
    NSString *before_text = [NSString stringWithFormat:
        @"production=%d sandbox=%d keychain=%d defaults=%d",
        prod_before, sand_before, raw_before, def_before];

    bs_guest_wipe_pass(bee, guest, kc_cls, before_text, 0);
}

#pragma mark - watcher

static BOOL bs_guest_classes_ready(void) {
    return bs_guest_class("BeeTalk") && bs_guest_class("BTSessionGuest");
}

static void *bs_guest_watch(void *arg) {
    (void)arg;
    for (int i = 0; i < 1200; i++) {
        if (bs_guest_classes_ready()) {
            dispatch_async(dispatch_get_main_queue(), ^{
                bs_guest_run_on_main();
                __sync_lock_release(&g_watching);
            });
            return NULL;
        }
        usleep(50 * 1000);
    }
    dispatch_async(dispatch_get_main_queue(), ^{
        bs_guest_alert_try(@"Guest Reset FAILED",
                           @"The game SDK classes never loaded. Open the menu and tap Reset Guest after the game has finished loading.",
                           20);
        g_running = NO;
        __sync_lock_release(&g_watching);
    });
    return NULL;
}

static void bs_guest_spawn_watcher(const char *reason) {
    strncpy(g_reason, reason, sizeof(g_reason) - 1);
    g_reason[sizeof(g_reason) - 1] = '\0';
    if (__sync_lock_test_and_set(&g_watching, 1)) return;
    pthread_t th;
    if (pthread_create(&th, NULL, bs_guest_watch, NULL) == 0) {
        pthread_detach(th);
    } else {
        __sync_lock_release(&g_watching);
    }
}

// Menu entry point: always runs, ignores the one-shot marker. If the SDK
// classes are already up it wipes on the next main-queue turn; otherwise it
// starts the watcher and wipes as soon as they appear.
void bs_guest_reset_manual(void) {
    dispatch_async(dispatch_get_main_queue(), ^{
        if (g_running) return;
        if (bs_guest_classes_ready()) {
            strncpy(g_reason, "menu", sizeof(g_reason) - 1);
            g_reason[sizeof(g_reason) - 1] = '\0';
            bs_guest_run_on_main();
        } else {
            bs_guest_spawn_watcher("menu");
        }
    });
}

// GUEST_RESET build entry point: one-shot, marker-gated.
void bs_guest_reset_start(void) {
    if ([[NSUserDefaults standardUserDefaults] boolForKey:kBSGuestResetMarker]) return;
    bs_guest_spawn_watcher("auto");
}
