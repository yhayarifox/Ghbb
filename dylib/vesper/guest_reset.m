// guest_reset.m — one-shot local guest wipe for the GUEST_RESET build.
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
// production guest behind. So this build does two things:
//   1. calls the game chain (+[BeeTalk resetGuest], +[BTSessionGuest
//      removeGuestAccount]) so any active guest/temp session is closed;
//   2. wipes every production and sandbox account name directly through
//      +[BTKeychainService sharedInstance] and both NSUserDefaults suites,
//      then verifies by reading every entry back.
//
// The SDK classes only exist once UnityFramework is loaded, so a watcher
// thread polls for them and hops to the main queue. A marker in
// NSUserDefaults makes the build inert after the first successful wipe.

#import "guest_reset.h"
#import <UIKit/UIKit.h>
#import <objc/message.h>
#import <objc/runtime.h>
#import <pthread.h>
#import <unistd.h>

static NSString *const kBSGuestResetMarker = @"bs.guestReset.done.v1";
static NSString *const kBSGuestKeychainService = @"";

static UIWindow *g_alert_window = nil;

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

#pragma mark - direct keychain / defaults wipe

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

// Counts every surviving trace of an account-name set: standard keychain item,
// app-group keychain item, standard defaults key, app-group defaults key.
static int bs_guest_entries(id kc, NSUserDefaults *std, NSUserDefaults *suite,
                            NSString *group, NSArray<NSString *> *names) {
    int count = 0;
    for (NSString *name in names) {
        if (bs_kc_get(kc, name, nil) != nil) count++;
        if (group.length > 0 && bs_kc_get(kc, name, group) != nil) count++;
        if (std && [std objectForKey:name] != nil) count++;
        if (suite && [suite objectForKey:name] != nil) count++;
    }
    return count;
}

static void bs_guest_wipe(id kc, NSUserDefaults *std, NSUserDefaults *suite,
                          NSString *group, NSArray<NSString *> *names) {
    for (NSString *name in names) {
        bs_kc_delete(kc, name, nil);
        if (group.length > 0) bs_kc_delete(kc, name, group);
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
    id kc = bs_guest_obj((id)kc_cls, "sharedInstance");
    NSString *group = bs_guest_obj((id)guest, "accessGroup");
    if (![group isKindOfClass:[NSString class]] || group.length == 0) {
        id plist_group = [[NSBundle mainBundle].infoDictionary objectForKey:@"AppGroup"];
        group = [plist_group isKindOfClass:[NSString class]] ? plist_group : nil;
    }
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
    } @catch (NSException *e) {
        (void)e;
    }

    int prod_after = bs_guest_entries(kc, std, suite, group, prod);
    int sand_after = bs_guest_entries(kc, std, suite, group, sand);
    BOOL game_after = bs_guest_login_exists(bee, guest);
    BOOL clean = (prod_after == 0 && sand_after == 0 && !game_after);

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

    NSString *title = clean ? @"Guest Reset Complete" : @"Guest Reset FAILED";
    NSString *message = [NSString stringWithFormat:
        @"Stored guest records before: %@\n"
         "Remaining after wipe: production=%d sandbox=%d gameCheck=%@\n\n"
         "%@",
        before_text, prod_after, sand_after, game_after ? @"YES" : @"NO",
        clean
            ? @"Close Free Fire completely. Install the normal fixed-1.135.1-bug035 build and log in as Guest for a new ID."
            : @"Some records could not be cleared. Restart Free Fire with this reset build once more."];
    bs_guest_alert_try(title, message, 60);
}

static void bs_guest_run_on_main(void) {
    Class bee = bs_guest_class("BeeTalk");
    Class guest = bs_guest_class("BTSessionGuest");
    Class kc_cls = bs_guest_class("BTKeychainService");
    if (!bee || !guest) return;

    id kc = kc_cls ? bs_guest_obj((id)kc_cls, "sharedInstance") : nil;
    NSString *group = bs_guest_obj((id)guest, "accessGroup");
    if (![group isKindOfClass:[NSString class]] || group.length == 0) {
        id plist_group = [[NSBundle mainBundle].infoDictionary objectForKey:@"AppGroup"];
        group = [plist_group isKindOfClass:[NSString class]] ? plist_group : nil;
    }
    NSUserDefaults *std = [NSUserDefaults standardUserDefaults];
    NSUserDefaults *suite = (group.length > 0)
        ? [[NSUserDefaults alloc] initWithSuiteName:group] : nil;

    int prod_before = bs_guest_entries(kc, std, suite, group, bs_guest_prod_names());
    int sand_before = bs_guest_entries(kc, std, suite, group, bs_guest_sandbox_names());
    NSString *before_text = [NSString stringWithFormat:
        @"production=%d sandbox=%d", prod_before, sand_before];

    bs_guest_wipe_pass(bee, guest, kc_cls, before_text, 0);
}

#pragma mark - watcher

static void *bs_guest_watch(void *arg) {
    (void)arg;
    for (int i = 0; i < 1200; i++) {
        Class bee = bs_guest_class("BeeTalk");
        Class guest = bs_guest_class("BTSessionGuest");
        Class kc = bs_guest_class("BTKeychainService");
        if (bee && guest && kc) {
            dispatch_async(dispatch_get_main_queue(), ^{
                bs_guest_run_on_main();
            });
            return NULL;
        }
        usleep(50 * 1000);
    }
    return NULL;
}

void bs_guest_reset_start(void) {
    if ([[NSUserDefaults standardUserDefaults] boolForKey:kBSGuestResetMarker]) return;
    pthread_t th;
    if (pthread_create(&th, NULL, bs_guest_watch, NULL) == 0) {
        pthread_detach(th);
    }
}
