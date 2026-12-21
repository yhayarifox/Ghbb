//
//  DSKeepAlive.m
//  BlackSword
//

#import "DSKeepAlive.h"
#import "LogTextView.h"
#import <AVFoundation/AVFoundation.h>
#import <AudioToolbox/AudioToolbox.h>
#import <MediaPlayer/MediaPlayer.h>
#import <CoreFoundation/CoreFoundation.h>
#import <UIKit/UIKit.h>

static AVAudioPlayer *gKeepAlivePlayer;
static BOOL gKeepAliveRunning = NO;
static BOOL gKeepAliveObserversInstalled = NO;

static NSObject *ds_keepalive_lock(void)
{
    static NSObject *lock = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        lock = [NSObject new];
    });
    return lock;
}

static void ds_append_u16(NSMutableData *data, uint16_t value)
{
    uint16_t le = CFSwapInt16HostToLittle(value);
    [data appendBytes:&le length:sizeof(le)];
}

static void ds_append_u32(NSMutableData *data, uint32_t value)
{
    uint32_t le = CFSwapInt32HostToLittle(value);
    [data appendBytes:&le length:sizeof(le)];
}

static NSURL *ds_keepalive_wav_url(void)
{
    NSArray<NSURL *> *caches = [[NSFileManager defaultManager] URLsForDirectory:NSCachesDirectory
                                                                      inDomains:NSUserDomainMask];
    NSURL *dir = caches.firstObject ?: [NSURL fileURLWithPath:NSTemporaryDirectory() isDirectory:YES];
    return [dir URLByAppendingPathComponent:@"ds_keepalive_silence.wav"];
}

static BOOL ds_keepalive_ensure_wav(NSURL *url)
{
    if ([[NSFileManager defaultManager] fileExistsAtPath:url.path]) return YES;

    const uint32_t sampleRate = 44100;
    const uint16_t channels = 1;
    const uint16_t bitsPerSample = 16;
    const uint16_t blockAlign = channels * (bitsPerSample / 8);
    const uint32_t durationSeconds = 1;
    const uint32_t dataSize = sampleRate * durationSeconds * blockAlign;
    const uint32_t byteRate = sampleRate * blockAlign;

    NSMutableData *wav = [NSMutableData dataWithCapacity:44 + dataSize];
    [wav appendBytes:"RIFF" length:4];
    ds_append_u32(wav, 36 + dataSize);
    [wav appendBytes:"WAVE" length:4];
    [wav appendBytes:"fmt " length:4];
    ds_append_u32(wav, 16);
    ds_append_u16(wav, 1);
    ds_append_u16(wav, channels);
    ds_append_u32(wav, sampleRate);
    ds_append_u32(wav, byteRate);
    ds_append_u16(wav, blockAlign);
    ds_append_u16(wav, bitsPerSample);
    [wav appendBytes:"data" length:4];
    ds_append_u32(wav, dataSize);
    [wav appendData:[NSMutableData dataWithLength:dataSize]];

    NSError *error = nil;
    if (![wav writeToURL:url options:NSDataWritingAtomic error:&error]) {
        log_user("[WARN] Keep Alive could not create its silent audio file: %s\n",
                 error.localizedDescription.UTF8String);
        return NO;
    }
    return YES;
}

// --- Volume-button binding: either volume key toggles the ghost freeze ------
// The keep-alive session already runs (Playback + MixWithOthers, silent loop),
// so outputVolume KVO fires while the app sits in the background behind the
// game. The volume itself is pushed back to where it was, so the keys stop
// changing the loudness and become a two-state switch.
static char ds_volume_bind_context;
static BOOL gVolumeBindInstalled = NO;
static float gVolumeBefore = 0.0f;
static BOOL gVolumeRestoring = NO;
static id gVolumeObserver = nil;
static MPVolumeView *gVolumeView = nil;

@interface DSVolumeObserver : NSObject
@end

// MPVolumeView alone does not always move the slider back on 16.x (the view
// is offscreen), so the system volume is restored through AVSystemController
// and the slider is only the fallback.
static void ds_set_system_volume(float value)
{
    Class avsc = NSClassFromString(@"AVSystemController");
    id shared = avsc ? [avsc performSelector:@selector(sharedAVSystemController)] : nil;
    if (shared) {
        NSString *category = @"Audio/Video";
        NSNumber *target = @(value);
        SEL sel = @selector(setVolumeTo:forCategory:);
        NSMethodSignature *sig = [shared methodSignatureForSelector:sel];
        if (sig) {
            NSInvocation *inv = [NSInvocation invocationWithMethodSignature:sig];
            inv.target = shared;
            inv.selector = sel;
            [inv setArgument:&target atIndex:2];
            [inv setArgument:&category atIndex:3];
            [inv invoke];
        }
    }
    for (UIView *sub in gVolumeView.subviews) {
        if (![sub isKindOfClass:NSClassFromString(@"MPVolumeSlider")]) continue;
        [(UISlider *)sub setValue:value animated:NO];
        [(UISlider *)sub sendActionsForControlEvents:UIControlEventTouchUpInside];
    }
}

static void ds_ghost_toggle_from_volume(void)
{
    NSUserDefaults *d = [NSUserDefaults standardUserDefaults];
    BOOL cur = [d boolForKey:@"renew.ghostPos"];
    [d setBool:!cur forKey:@"renew.ghostPos"];
    [d synchronize];
    AudioServicesPlaySystemSound(kSystemSoundID_Vibrate);
    log_user("[BIND] volume -> ghost %s\n", cur ? "OFF" : "ON");
}

@implementation DSVolumeObserver
- (void)observeValueForKeyPath:(NSString *)keyPath
                      ofObject:(id)object
                        change:(NSDictionary<NSKeyValueChangeKey, id> *)change
                       context:(void *)context
{
    if (context != &ds_volume_bind_context) {
        [super observeValueForKeyPath:keyPath ofObject:object change:change context:context];
        return;
    }
    float v = [AVAudioSession sharedInstance].outputVolume;
    if (gVolumeRestoring) return;
    if (fabsf(v - gVolumeBefore) < 0.005f) return;

    ds_ghost_toggle_from_volume();

    float target = gVolumeBefore;
    gVolumeRestoring = YES;
    ds_set_system_volume(target);
    dispatch_async(dispatch_get_main_queue(), ^{
        ds_set_system_volume(target);
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.25 * NSEC_PER_SEC)),
                       dispatch_get_main_queue(), ^{
            ds_set_system_volume(target);
            gVolumeBefore = target;
            gVolumeRestoring = NO;
        });
    });
}
@end

void ds_volume_bind_install(void)
{
    if (gVolumeBindInstalled) return;
    AVAudioSession *session = [AVAudioSession sharedInstance];
    gVolumeBefore = session.outputVolume;
    gVolumeObserver = [DSVolumeObserver new];
    [session addObserver:gVolumeObserver
              forKeyPath:@"outputVolume"
                 options:NSKeyValueObservingOptionNew
                 context:&ds_volume_bind_context];
    gVolumeBindInstalled = YES;

    dispatch_async(dispatch_get_main_queue(), ^{
        UIWindow *win = UIApplication.sharedApplication.keyWindow ?:
                        UIApplication.sharedApplication.windows.firstObject;
        if (!win || gVolumeView) return;
        gVolumeView = [[MPVolumeView alloc] initWithFrame:CGRectMake(-30, -30, 20, 20)];
        gVolumeView.alpha = 0.01f;
        gVolumeView.userInteractionEnabled = NO;
        [win addSubview:gVolumeView];
    });
    log_user("[BIND] volume keys -> ghost toggle armed (vol=%.2f)\n", gVolumeBefore);
}

// Arm the AVAudioSession + player. Assumes the global lock is held.
static BOOL ds_keepalive_arm_locked(void)
{
    NSError *error = nil;
    AVAudioSession *session = [AVAudioSession sharedInstance];
    if (![session setCategory:AVAudioSessionCategoryPlayback
                  withOptions:AVAudioSessionCategoryOptionMixWithOthers
                        error:&error]) {
        log_user("[WARN] Keep Alive audio session failed: %s\n", error.localizedDescription.UTF8String);
        return NO;
    }
    if (![session setActive:YES error:&error]) {
        log_user("[WARN] Keep Alive could not activate audio: %s\n", error.localizedDescription.UTF8String);
        return NO;
    }

    if (!gKeepAlivePlayer) {
        NSURL *url = ds_keepalive_wav_url();
        if (!ds_keepalive_ensure_wav(url)) return NO;

        AVAudioPlayer *player = [[AVAudioPlayer alloc] initWithContentsOfURL:url error:&error];
        if (!player) {
            log_user("[WARN] Keep Alive audio player failed: %s\n", error.localizedDescription.UTF8String);
            return NO;
        }
        player.numberOfLoops = -1;
        player.volume = 0.0f;
        [player prepareToPlay];
        gKeepAlivePlayer = player;
    }

    if (!gKeepAlivePlayer.isPlaying && ![gKeepAlivePlayer play]) {
        log_user("[WARN] Keep Alive audio player refused to start.\n");
        return NO;
    }
    return YES;
}

static void ds_keepalive_revive(NSString *reason)
{
    @synchronized (ds_keepalive_lock()) {
        if (!gKeepAliveRunning) return;
        if (gKeepAlivePlayer && gKeepAlivePlayer.isPlaying) return;
        if (ds_keepalive_arm_locked()) {
            log_user("[APP] Keep Alive revived (%s).\n", reason.UTF8String);
        } else {
            log_user("[WARN] Keep Alive revive failed (%s); StatBar updates may pause until app foreground.\n",
                     reason.UTF8String);
        }
    }
}

static void ds_keepalive_rebuild(NSString *reason)
{
    @synchronized (ds_keepalive_lock()) {
        if (!gKeepAliveRunning) return;
        // mediaservicesd restarted — every audio object we hold is invalid.
        [gKeepAlivePlayer stop];
        gKeepAlivePlayer = nil;
        if (ds_keepalive_arm_locked()) {
            log_user("[APP] Keep Alive rebuilt after %s.\n", reason.UTF8String);
        } else {
            log_user("[WARN] Keep Alive rebuild failed after %s.\n", reason.UTF8String);
        }
    }
}

static void ds_keepalive_install_observers_once(void)
{
    if (gKeepAliveObserversInstalled) return;
    gKeepAliveObserversInstalled = YES;

    NSNotificationCenter *nc = [NSNotificationCenter defaultCenter];

    [nc addObserverForName:AVAudioSessionInterruptionNotification
                    object:nil
                     queue:nil
                usingBlock:^(NSNotification *note) {
        NSNumber *typeNum = note.userInfo[AVAudioSessionInterruptionTypeKey];
        if (typeNum.unsignedIntegerValue == AVAudioSessionInterruptionTypeEnded) {
            // iOS posts this when the interrupting audio finishes (call hung up,
            // Siri dismissed, alarm dismissed). Reactivate even if the OS didn't
            // set AVAudioSessionInterruptionOptionShouldResume — silent keepalive
            // doesn't get that hint reliably on iOS 18.
            ds_keepalive_revive(@"interruption ended");
        }
    }];

    [nc addObserverForName:AVAudioSessionMediaServicesWereResetNotification
                    object:nil
                     queue:nil
                usingBlock:^(NSNotification *note) {
        (void)note;
        ds_keepalive_rebuild(@"mediaservices reset");
    }];

    [nc addObserverForName:AVAudioSessionRouteChangeNotification
                    object:nil
                     queue:nil
                usingBlock:^(NSNotification *note) {
        NSNumber *reasonNum = note.userInfo[AVAudioSessionRouteChangeReasonKey];
        AVAudioSessionRouteChangeReason reason =
            (AVAudioSessionRouteChangeReason)reasonNum.unsignedIntegerValue;
        if (reason == AVAudioSessionRouteChangeReasonOldDeviceUnavailable ||
            reason == AVAudioSessionRouteChangeReasonNewDeviceAvailable ||
            reason == AVAudioSessionRouteChangeReasonOverride) {
            // iOS's default is to pause on OldDeviceUnavailable (headphones
            // unplugged, AirPods out of ear). We don't want that for the
            // silent assertion.
            ds_keepalive_revive(@"route change");
        }
    }];

    [nc addObserverForName:UIApplicationDidBecomeActiveNotification
                    object:nil
                     queue:[NSOperationQueue mainQueue]
                usingBlock:^(NSNotification *note) {
        (void)note;
        ds_keepalive_revive(@"app became active");
    }];
}

void ds_keepalive_apply_enabled(BOOL enabled)
{
    @synchronized (ds_keepalive_lock()) {
        if (!enabled) {
            if (gKeepAlivePlayer || gKeepAliveRunning) {
                [gKeepAlivePlayer stop];
                gKeepAlivePlayer = nil;
                gKeepAliveRunning = NO;
                [[AVAudioSession sharedInstance] setActive:NO
                                                withOptions:AVAudioSessionSetActiveOptionNotifyOthersOnDeactivation
                                                      error:nil];
                log_user("[APP] Keep Alive disabled; app-side tweak feeds can pause when minimized.\n");
            }
            return;
        }

        if (gKeepAliveRunning && gKeepAlivePlayer.isPlaying) return;

        if (!ds_keepalive_arm_locked()) return;

        gKeepAliveRunning = YES;
        ds_keepalive_install_observers_once();
        ds_volume_bind_install();
        log_user("[APP] Keep Alive armed (silent audio looping; app stays alive in background).\n");
    }
}

BOOL ds_keepalive_is_running(void)
{
    @synchronized (ds_keepalive_lock()) {
        return gKeepAliveRunning && gKeepAlivePlayer.isPlaying;
    }
}
