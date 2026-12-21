//
//  LogViewController.m
//  BlackSword
//

#import "LogViewController.h"
#import "LogTextView.h"
#import <sys/utsname.h>

@interface LogViewController ()
@property (nonatomic, strong) UILabel *bannerLabel;
@property (nonatomic, strong) LogTextView *logView;
@end

@implementation LogViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Log";
    self.view.backgroundColor = UIColor.whiteColor;

    UIBarButtonItem *copyBtn = [[UIBarButtonItem alloc]
        initWithImage:[UIImage systemImageNamed:@"doc.on.doc"]
                style:UIBarButtonItemStylePlain
               target:self
               action:@selector(copyAllLog)];
    copyBtn.tintColor = [UIColor colorWithRed:0.0 green:0.71 blue:0.68 alpha:1.0];

    UIBarButtonItem *shareBtn = [[UIBarButtonItem alloc]
        initWithImage:[UIImage systemImageNamed:@"square.and.arrow.up"]
                style:UIBarButtonItemStylePlain
               target:self
               action:@selector(shareLogFile)];
    shareBtn.tintColor = [UIColor colorWithRed:0.0 green:0.71 blue:0.68 alpha:1.0];

    // After a panic the process is gone, so the run that died can only be
    // shared from its file — it is never in this process's memory.
    UIBarButtonItem *fileBtn = [[UIBarButtonItem alloc]
        initWithImage:[UIImage systemImageNamed:@"doc.text"]
                style:UIBarButtonItemStylePlain
               target:self
               action:@selector(sharePreviousSessionFile)];
    fileBtn.tintColor = [UIColor colorWithRed:0.0 green:0.71 blue:0.68 alpha:1.0];

    self.navigationItem.rightBarButtonItems = @[shareBtn, fileBtn, copyBtn];

    _bannerLabel = [[UILabel alloc] init];
    _bannerLabel.translatesAutoresizingMaskIntoConstraints = NO;
    _bannerLabel.numberOfLines = 0;
    _bannerLabel.font = [UIFont monospacedSystemFontOfSize:11.5 weight:UIFontWeightRegular];
    _bannerLabel.textColor = [UIColor colorWithWhite:0.25 alpha:1.0];
    _bannerLabel.backgroundColor = [UIColor colorWithWhite:0.96 alpha:1.0];
    _bannerLabel.textAlignment = NSTextAlignmentLeft;
    _bannerLabel.attributedText = [self buildBannerText];
    _bannerLabel.layer.cornerRadius = 10;
    _bannerLabel.clipsToBounds = YES;
    [self.view addSubview:_bannerLabel];

    UIView *separator = [[UIView alloc] init];
    separator.translatesAutoresizingMaskIntoConstraints = NO;
    separator.backgroundColor = [UIColor colorWithWhite:0.0 alpha:0.10];
    [self.view addSubview:separator];

    _logView = [[LogTextView alloc] initWithFrame:CGRectZero];
    _logView.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:_logView];

    [NSLayoutConstraint activateConstraints:@[
        [_bannerLabel.topAnchor      constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor constant:12],
        [_bannerLabel.leadingAnchor  constraintEqualToAnchor:self.view.leadingAnchor constant:12],
        [_bannerLabel.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-12],

        [separator.topAnchor      constraintEqualToAnchor:_bannerLabel.bottomAnchor constant:12],
        [separator.leadingAnchor  constraintEqualToAnchor:self.view.leadingAnchor],
        [separator.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [separator.heightAnchor   constraintEqualToConstant:0.5],

        [_logView.topAnchor      constraintEqualToAnchor:separator.bottomAnchor],
        [_logView.bottomAnchor   constraintEqualToAnchor:self.view.bottomAnchor],
        [_logView.leadingAnchor  constraintEqualToAnchor:self.view.leadingAnchor],
        [_logView.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
    ]];
}

- (void)copyAllLog {
    NSString *snapshot = log_inapp_buffer_snapshot();
    if (snapshot.length == 0) snapshot = @"(empty)";
    [UIPasteboard generalPasteboard].string = snapshot;

    UILabel *toast = [[UILabel alloc] init];
    toast.text = @"Log copied";
    toast.font = [UIFont boldSystemFontOfSize:13];
    toast.textColor = [UIColor whiteColor];
    toast.backgroundColor = [UIColor colorWithRed:0.0 green:0.71 blue:0.68 alpha:0.9];
    toast.textAlignment = NSTextAlignmentCenter;
    toast.layer.cornerRadius = 8;
    toast.clipsToBounds = YES;
    [toast sizeToFit];
    CGFloat w = toast.bounds.size.width + 32;
    toast.frame = CGRectMake((self.view.bounds.size.width - w) / 2, self.view.safeAreaInsets.top + 60, w, 32);
    [self.view addSubview:toast];
    [UIView animateWithDuration:0.3 delay:1.0 options:0 animations:^{
        toast.alpha = 0;
    } completion:^(BOOL finished) {
        [toast removeFromSuperview];
    }];
}

- (void)shareLogFile {
    NSString *text = log_inapp_buffer_snapshot();
    if (text.length == 0) text = @"(empty)";

    NSDateFormatter *df = [[NSDateFormatter alloc] init];
    df.dateFormat = @"yyyyMMdd-HHmmss";
    df.locale = [NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];
    NSString *name = [NSString stringWithFormat:@"BlackSword-log-%@.txt",
                      [df stringFromDate:[NSDate date]]];
    NSString *path = [NSTemporaryDirectory() stringByAppendingPathComponent:name];

    NSMutableArray *items = [NSMutableArray array];
    if ([text writeToFile:path atomically:YES encoding:NSUTF8StringEncoding error:nil]) {
        [items addObject:[NSURL fileURLWithPath:path]];
    } else {
        [items addObject:text];
    }

    UIActivityViewController *avc = [[UIActivityViewController alloc] initWithActivityItems:items
                                                                      applicationActivities:nil];
    avc.popoverPresentationController.barButtonItem = self.navigationItem.rightBarButtonItems.firstObject;
    [self presentViewController:avc animated:YES completion:nil];
}

- (void)sharePreviousSessionFile {
    NSString *path = log_most_recent_session_path();
    if (path.length == 0) {
        UIAlertController *alert = [UIAlertController
            alertControllerWithTitle:@"No session file"
                             message:@"Nothing has been written to Documents yet."
                      preferredStyle:UIAlertControllerStyleAlert];
        [alert addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
        [self presentViewController:alert animated:YES completion:nil];
        return;
    }
    UIActivityViewController *avc = [[UIActivityViewController alloc]
        initWithActivityItems:@[[NSURL fileURLWithPath:path]]
        applicationActivities:nil];
    avc.popoverPresentationController.barButtonItem = self.navigationItem.rightBarButtonItems.firstObject;
    [self presentViewController:avc animated:YES completion:nil];
}

- (NSAttributedString *)buildBannerText {
    NSBundle *b = [NSBundle mainBundle];
    NSDictionary *info = b.infoDictionary;
    NSString *shortVer = info[@"CFBundleShortVersionString"] ?: @"?";
    NSString *build = info[@"CFBundleVersion"] ?: @"?";

    struct utsname u = {0};
    const char *machine = "device";
    if (uname(&u) == 0 && u.machine[0])
        machine = u.machine;
    NSString *ios = UIDevice.currentDevice.systemVersion ?: @"?";

    NSMutableParagraphStyle *center = [[NSMutableParagraphStyle alloc] init];
    center.alignment = NSTextAlignmentCenter;
    center.lineSpacing = 4.0;

    UIColor *teal = [UIColor colorWithRed:0.0 green:0.71 blue:0.68 alpha:1.0];
    UIFont *detailFont = [UIFont monospacedSystemFontOfSize:11.5 weight:UIFontWeightRegular];

    NSMutableAttributedString *attr = [[NSMutableAttributedString alloc] init];

    NSString *line2 = [NSString stringWithFormat:@"External for Free Fire | Version: %@ (%@)\n%s • iOS %@",
                       shortVer, build, machine, ios];
    [attr appendAttributedString:[[NSAttributedString alloc] initWithString:line2 attributes:@{
        NSFontAttributeName: detailFont,
        NSForegroundColorAttributeName: [UIColor colorWithWhite:0.35 alpha:1.0],
        NSParagraphStyleAttributeName: center,
    }]];

    const char *path = log_current_path();
    NSString *pathLine = (path && *path)
        ? [NSString stringWithFormat:@"\nfile: %s", path]
        : @"\nfile: not open yet";
    [attr appendAttributedString:[[NSAttributedString alloc] initWithString:pathLine attributes:@{
        NSFontAttributeName: [UIFont monospacedSystemFontOfSize:10.0 weight:UIFontWeightRegular],
        NSForegroundColorAttributeName: teal,
        NSParagraphStyleAttributeName: center,
    }]];

    return attr;
}

@end
