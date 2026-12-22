// BlackSword patcher: writes the IFix payload into Free Fire's data container.
//
// No kernel exploit is involved. The container is reached through the
// entitlements in entitlements.plist (platform-application + an absolute-path
// read-write exception), which is what the 3105 family does too.
#import <UIKit/UIKit.h>
#import <Foundation/Foundation.h>
#import <dlfcn.h>

static NSString *const kFFBundleIDs[] = { @"com.dts.freefireth", @"com.dts.freefiremax" };
static NSString *const kPatchName = @"Assembly-CSharp-patch.bytes";
static NSString *const kConfigName = @"localconfig.json";
static NSString *const kConfigBody = @"{\"testCodePatch\":true,\"resetGuest\":true}";

static NSMutableString *gLog;
static void logline(NSString *fmt, ...) {
    va_list ap;
    va_start(ap, fmt);
    NSString *s = [[NSString alloc] initWithFormat:fmt arguments:ap];
    va_end(ap);
    NSLog(@"[bs] %@", s);
    dispatch_async(dispatch_get_main_queue(), ^{
        [gLog appendFormat:@"%@\n", s];
    });
}

// LSApplicationProxy is private; reach it through the class object so the app
// links without private headers.
static NSURL *containerViaLaunchServices(NSString *bundleID) {
    Class workspace = NSClassFromString(@"LSApplicationWorkspace");
    Class proxy = NSClassFromString(@"LSApplicationProxy");
    if (!workspace || !proxy) return nil;
    id ws = [(id)workspace performSelector:@selector(defaultWorkspace)];
    if (!ws) return nil;
    id p = [(id)ws performSelector:@selector(applicationProxyForIdentifier:) withObject:bundleID];
    if (!p) return nil;
    SEL sel = NSSelectorFromString(@"dataContainerURL");
    if (![p respondsToSelector:sel]) return nil;
    return [p performSelector:sel];
}

// Fallback: walk the data containers and read the MCM metadata plist, which
// carries the owning bundle id.
static NSString *containerViaFilesystem(NSString *bundleID) {
    NSString *root = @"/private/var/mobile/Containers/Data/Application";
    NSFileManager *fm = NSFileManager.defaultManager;
    NSArray<NSString *> *entries = [fm contentsOfDirectoryAtPath:root error:nil];
    for (NSString *entry in entries) {
        NSString *dir = [root stringByAppendingPathComponent:entry];
        NSString *meta = [dir stringByAppendingPathComponent:@".com.apple.mobile_container_manager.metadata.plist"];
        NSDictionary *plist = [NSDictionary dictionaryWithContentsOfFile:meta];
        NSString *ident = plist[@"MCMMetadataIdentifier"];
        if ([ident isEqualToString:bundleID]) return dir;
    }
    return nil;
}

static NSString *resolveContainer(NSString *bundleID, NSString **how) {
    NSURL *url = containerViaLaunchServices(bundleID);
    if (url.path.length) {
        *how = @"LaunchServices";
        return url.path;
    }
    NSString *path = containerViaFilesystem(bundleID);
    if (path) *how = @"filesystem";
    return path;
}

static BOOL writeAtomically(NSData *data, NSString *path) {
    return [data writeToFile:path options:NSDataWritingAtomic error:nil];
}

@interface BSAppDelegate : UIResponder <UIApplicationDelegate>
@property (nonatomic, strong) UIWindow *window;
@end

@implementation BSAppDelegate

- (BOOL)application:(UIApplication *)app didFinishLaunchingWithOptions:(NSDictionary *)opts {
    gLog = [NSMutableString string];
    self.window = [[UIWindow alloc] initWithFrame:UIScreen.mainScreen.bounds];

    UIViewController *vc = [UIViewController new];
    vc.view.backgroundColor = [UIColor colorWithWhite:0.06 alpha:1];

    UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(20, 80, 340, 32)];
    title.text = @"BlackSword";
    title.textColor = UIColor.whiteColor;
    title.font = [UIFont boldSystemFontOfSize:28];

    UILabel *sub = [[UILabel alloc] initWithFrame:CGRectMake(20, 114, 340, 20)];
    sub.text = @"InjectFix patch loader";
    sub.textColor = [UIColor colorWithWhite:0.6 alpha:1];
    sub.font = [UIFont systemFontOfSize:13];

    UIButton *install = [UIButton buttonWithType:UIButtonTypeSystem];
    install.frame = CGRectMake(20, 160, 340, 52);
    [install setTitle:@"Install patch" forState:UIControlStateNormal];
    install.titleLabel.font = [UIFont boldSystemFontOfSize:18];
    install.backgroundColor = [UIColor colorWithRed:0.15 green:0.75 blue:0.45 alpha:1];
    [install setTitleColor:UIColor.blackColor forState:UIControlStateNormal];
    install.layer.cornerRadius = 12;

    UIButton *remove = [UIButton buttonWithType:UIButtonTypeSystem];
    remove.frame = CGRectMake(20, 224, 340, 44);
    [remove setTitle:@"Remove patch" forState:UIControlStateNormal];
    remove.backgroundColor = [UIColor colorWithWhite:0.16 alpha:1];
    [remove setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    remove.layer.cornerRadius = 12;

    UILabel *status = [[UILabel alloc] initWithFrame:CGRectMake(20, 284, 340, 90)];
    status.numberOfLines = 0;
    status.textColor = [UIColor colorWithWhite:0.85 alpha:1];
    status.font = [UIFont monospacedSystemFontOfSize:11 weight:UIFontWeightRegular];

    [vc.view addSubview:title];
    [vc.view addSubview:sub];
    [vc.view addSubview:install];
    [vc.view addSubview:remove];
    [vc.view addSubview:status];

    __weak UILabel *weakStatus = status;
    [install addAction:[UIAction actionWithHandler:^(UIAction *a) {
        weakStatus.text = @"working…";
        dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
            NSString *report = [self installPatch];
            dispatch_async(dispatch_get_main_queue(), ^{ weakStatus.text = report; });
        });
    }] forControlEvents:UIControlEventTouchUpInside];

    [remove addAction:[UIAction actionWithHandler:^(UIAction *a) {
        weakStatus.text = @"working…";
        dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
            NSString *report = [self removePatch];
            dispatch_async(dispatch_get_main_queue(), ^{ weakStatus.text = report; });
        });
    }] forControlEvents:UIControlEventTouchUpInside];

    self.window.rootViewController = vc;
    [self.window makeKeyAndVisible];
    return YES;
}

- (NSString *)installPatch {
    NSData *patch = [NSData dataWithContentsOfFile:[NSBundle.mainBundle pathForResource:@"Assembly-CSharp-patch" ofType:@"bytes"]];
    if (patch.length == 0) return @"payload missing from the app bundle";

    for (int i = 0; i < 2; i++) {
        NSString *how = nil;
        NSString *container = resolveContainer(kFFBundleIDs[i], &how);
        if (!container) continue;
        NSString *docs = [container stringByAppendingPathComponent:@"Documents"];
        NSString *patchPath = [docs stringByAppendingPathComponent:kPatchName];
        NSString *configPath = [docs stringByAppendingPathComponent:kConfigName];

        BOOL okPatch = writeAtomically(patch, patchPath);
        BOOL okConfig = writeAtomically([kConfigBody dataUsingEncoding:NSUTF8StringEncoding], configPath);
        NSData *readBack = [NSData dataWithContentsOfFile:patchPath];
        BOOL verified = readBack.length == patch.length;

        logline(@"%@ via %@: patch=%d config=%d verify=%d", kFFBundleIDs[i], how, okPatch, okConfig, verified);
        if (okPatch && okConfig && verified) {
            return [NSString stringWithFormat:@"installed for %@\n%@\n%d bytes\n\nLaunch Free Fire.",
                    kFFBundleIDs[i], docs, (int)patch.length];
        }
        return [NSString stringWithFormat:@"write failed for %@\n%@", kFFBundleIDs[i], docs];
    }
    return @"Free Fire container not found.\nInstall the game first, then retry.";
}

- (NSString *)removePatch {
    for (int i = 0; i < 2; i++) {
        NSString *how = nil;
        NSString *container = resolveContainer(kFFBundleIDs[i], &how);
        if (!container) continue;
        NSString *docs = [container stringByAppendingPathComponent:@"Documents"];
        NSFileManager *fm = NSFileManager.defaultManager;
        [fm removeItemAtPath:[docs stringByAppendingPathComponent:kPatchName] error:nil];
        [fm removeItemAtPath:[docs stringByAppendingPathComponent:kConfigName] error:nil];
        logline(@"removed for %@", kFFBundleIDs[i]);
        return [NSString stringWithFormat:@"removed for %@", kFFBundleIDs[i]];
    }
    return @"Free Fire container not found.";
}

@end

int main(int argc, char *argv[]) {
    @autoreleasepool {
        return UIApplicationMain(argc, argv, nil, NSStringFromClass(BSAppDelegate.class));
    }
}
