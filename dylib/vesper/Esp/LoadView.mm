#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>
#import <objc/runtime.h>
#import "new_bypass.h"
#ifdef GUEST_RESET
#import "guest_reset.h"
#endif
#include "Includes.h"
#import "menuIcon.h"

static BOOL g_menuVisible = NO;

static void bs_set_menu(BOOL open);
static void bs_toggle_menu(void) { bs_set_menu(!g_menuVisible); }

@interface MenuLoad()
@property (nonatomic, strong) ImGuiDrawView *vna;

- (ImGuiDrawView*) GetImGuiView;
@end

static MenuLoad *extraInfo;

UIButton* InvisibleMenuButton;
UIButton* VisibleMenuButton;
MenuInteraction* menuTouchView;
UITextField* hideRecordTextfield;
UIView* hideRecordView;

#pragma mark - overlay window

// Free Fire is scene based; windows[0] / keyWindow are not reliable there.
@interface BSOverlayWindow : UIWindow @end
@implementation BSOverlayWindow
- (BOOL)_isSystemWindow { return YES; }
- (BOOL)_isWindowServerHostingManaged { return NO; }
- (BOOL)_shouldCreateContextAsSecure { return YES; }
- (BOOL)_isSecure { return YES; }
// UIView hitTest falls back to the window itself when no subview is hit, so
// vetoing the root view alone still left the top window swallowing every
// touch over the game while the menu was closed (BUG-034). Return nil from the
// window for anything that is not one of our interactive subviews; UIKit then
// sends the touch to the game window underneath. The icon (hidden button) and
// the open menu (Metal view) still hit their own views here.
- (UIView *)hitTest:(CGPoint)point withEvent:(UIEvent *)event {
    UIView *hit = [super hitTest:point withEvent:event];
    if (hit == self || hit == self.rootViewController.view) return nil;
    return hit;
}
@end

@interface BSPassthroughView : UIView @end
@implementation BSPassthroughView
- (UIView *)hitTest:(CGPoint)point withEvent:(UIEvent *)event {
    UIView *hit = [super hitTest:point withEvent:event];
    return hit == self ? nil : hit;
}
@end

static BSOverlayWindow *g_overlay = nil;

static UIWindowScene *bs_active_scene(void) {
    for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
        if (![scene isKindOfClass:[UIWindowScene class]]) continue;
        UIWindowScene *ws = (UIWindowScene *)scene;
        if (ws.activationState == UISceneActivationStateForegroundActive) return ws;
    }
    for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
        if ([scene isKindOfClass:[UIWindowScene class]]) return (UIWindowScene *)scene;
    }
    return nil;
}

static UIView *bs_overlay_host(void) {
    if (g_overlay) return g_overlay.rootViewController.view;

    UIWindowScene *scene = bs_active_scene();
    if (!scene) return nil;

    g_overlay = [[BSOverlayWindow alloc] initWithWindowScene:scene];
    g_overlay.frame = scene.coordinateSpace.bounds;
    g_overlay.windowLevel = 10000010;
    g_overlay.backgroundColor = [UIColor clearColor];
    g_overlay.opaque = NO;

    UIViewController *root = [[UIViewController alloc] init];
    root.view = [[BSPassthroughView alloc] initWithFrame:g_overlay.bounds];
    root.view.backgroundColor = [UIColor clearColor];
    root.view.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    g_overlay.rootViewController = root;
    g_overlay.hidden = NO;

    return root.view;
}

#pragma mark - three finger tap on the game window

static void (*orig_sendEvent)(id, SEL, UIEvent *) = NULL;
static CFTimeInterval g_three_start = 0;
static NSInteger g_three_touches = 0;

static void bs_send_event(id self, SEL _cmd, UIEvent *event) {
    if (event.type == UIEventTypeTouches) {
        NSInteger active = 0, ended = 0;
        for (UITouch *touch in [event allTouches]) {
            if (touch.phase == UITouchPhaseEnded || touch.phase == UITouchPhaseCancelled) {
                ended++;
            } else {
                active++;
            }
        }
        if (active >= 3) {
            // Touches can arrive one per event; start the clock on the first
            // moment three fingers are down together, not only on a batched
            // began event (the old check missed that and was flaky).
            if (g_three_touches < 3) g_three_start = CACurrentMediaTime();
            g_three_touches = active;
        } else if (g_three_touches >= 3) {
            CFTimeInterval held = CACurrentMediaTime() - g_three_start;
            g_three_start = 0;
            g_three_touches = 0;
            if (ended > 0 && held >= 0.0 && held < 0.6) {
                dispatch_async(dispatch_get_main_queue(), ^{ bs_toggle_menu(); });
            }
        }
    }
    if (orig_sendEvent) orig_sendEvent(self, _cmd, event);
}

static void bs_install_three_finger_tap(void) {
    static int done = 0;
    if (done) return;
    done = 1;
    Method m = class_getInstanceMethod([UIWindow class], @selector(sendEvent:));
    if (!m) return;
    orig_sendEvent = (void (*)(id, SEL, UIEvent *))method_getImplementation(m);
    method_setImplementation(m, (IMP)bs_send_event);
}

#pragma mark - menu host

@interface MenuInteraction()
@end

@implementation MenuInteraction

- (void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    [[extraInfo GetImGuiView] updateIOWithTouchEvent:event];
}
- (void)touchesMoved:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    [[extraInfo GetImGuiView] updateIOWithTouchEvent:event];
}
- (void)touchesCancelled:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    [[extraInfo GetImGuiView] updateIOWithTouchEvent:event];
}
- (void)touchesEnded:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    [[extraInfo GetImGuiView] updateIOWithTouchEvent:event];
}

@end

@implementation MenuLoad

- (ImGuiDrawView*) GetImGuiView
{
    return _vna;
}

static void didFinishLaunching(CFNotificationCenterRef center, void *observer, CFStringRef name, const void *object, CFDictionaryRef info)
{
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(3 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        @try {
            extraInfo = [MenuLoad new];
            [extraInfo initTapGes];
        } @catch (NSException *e) {
            (void)e;
        }
    });
}

__attribute__((constructor)) static void initialize()
{
    bsr_runtime_init();
    bs_install_three_finger_tap();
#ifdef GUEST_RESET
    bs_guest_reset_start();
#endif
    CFNotificationCenterAddObserver(CFNotificationCenterGetLocalCenter(), NULL, &didFinishLaunching, (CFStringRef)UIApplicationDidFinishLaunchingNotification, NULL, CFNotificationSuspensionBehaviorDrop);
}

- (void)initTapGes
{
    UIView *host = bs_overlay_host();
    if (!host) {
        // Scene not connected yet: retry until UIKit hands us one.
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(500 * NSEC_PER_MSEC)), dispatch_get_main_queue(), ^{
            @try { [self initTapGes]; } @catch (NSException *e) { (void)e; }
        });
        return;
    }

    if (!_vna) {
        _vna = [[ImGuiDrawView alloc] init];
    }
    _vna.view.frame = host.bounds;
    _vna.view.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    _vna.view.userInteractionEnabled = g_menuVisible;
    if (_vna.view.superview != host) [host addSubview:_vna.view];
    [ImGuiDrawView showChange:g_menuVisible];

    NSData *data = [[NSData alloc] initWithBase64EncodedString:menuIcon options:0];
    UIImage *menuIconImage = [UIImage imageWithData:data];

    InvisibleMenuButton = [UIButton buttonWithType:UIButtonTypeCustom];
    InvisibleMenuButton.frame = CGRectMake(10, 10, 50, 50);
    InvisibleMenuButton.backgroundColor = [UIColor clearColor];
    [InvisibleMenuButton addTarget:self action:@selector(buttonDragged:withEvent:) forControlEvents:UIControlEventTouchDragInside];
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(showMenu:)];
    [InvisibleMenuButton addGestureRecognizer:tap];
    if (InvisibleMenuButton.superview != host) [host addSubview:InvisibleMenuButton];

    VisibleMenuButton = [UIButton buttonWithType:UIButtonTypeCustom];
    VisibleMenuButton.frame = InvisibleMenuButton.frame;
    VisibleMenuButton.backgroundColor = [UIColor clearColor];
    VisibleMenuButton.layer.cornerRadius = VisibleMenuButton.frame.size.width * 0.5f;
    VisibleMenuButton.layer.borderWidth = 1.0;
    VisibleMenuButton.layer.borderColor = [[UIColor colorWithWhite:1.0 alpha:0.35] CGColor];
    [VisibleMenuButton setBackgroundImage:menuIconImage forState:UIControlStateNormal];
    // Decoration only: it sits on top of InvisibleMenuButton, which owns the
    // tap and drag recognisers. Without this the icon swallowed every touch
    // and the circle did nothing (BUG-030).
    VisibleMenuButton.userInteractionEnabled = NO;
    if (VisibleMenuButton.superview != host) [host addSubview:VisibleMenuButton];
}

-(void)showMenu:(UITapGestureRecognizer *)tapGestureRecognizer {
    if (tapGestureRecognizer.state == UIGestureRecognizerStateEnded) {
        bs_toggle_menu();
    }
}

- (void)buttonDragged:(UIButton *)button withEvent:(UIEvent *)event
{
    UITouch *touch = [[event touchesForView:button] anyObject];
    if (!touch) return;

    CGPoint previousLocation = [touch previousLocationInView:button];
    CGPoint location = [touch locationInView:button];

    CGFloat delta_x = location.x - previousLocation.x;
    CGFloat delta_y = location.y - previousLocation.y;

    button.center = CGPointMake(button.center.x + delta_x, button.center.y + delta_y);

    VisibleMenuButton.center = button.center;
    VisibleMenuButton.frame = button.frame;
}

- (void)bs_handleTripleTap:(UITapGestureRecognizer *)g {
    if (g.state == UIGestureRecognizerStateEnded) {
        bs_toggle_menu();
    }
}
@end

// Keeps the host state in step when ImGui closes itself via the title-bar X.
// Does not touch MenDeal, so it cannot fight +showChange:.
void bs_menu_sync(BOOL open) {
    if (g_menuVisible == open) return;
    g_menuVisible = open;
    [[extraInfo GetImGuiView].view setUserInteractionEnabled:open];
}

static void bs_set_menu(BOOL open) {
    g_menuVisible = open;
    [ImGuiDrawView showChange:open];
    [[extraInfo GetImGuiView].view setUserInteractionEnabled:open];
}
