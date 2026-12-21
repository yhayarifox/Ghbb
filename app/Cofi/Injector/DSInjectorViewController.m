//
//  DSInjectorViewController.m
//  BlackSword Injector — main screen
//

#import "DSInjectorViewController.h"
#import "DSInjector.h"

#import <UniformTypeIdentifiers/UniformTypeIdentifiers.h>

#import "../LogTextView.h"

typedef NS_ENUM(NSInteger, DSInjectorSection) {
    DSInjectorSectionEnvironment = 0,
    DSInjectorSectionTarget,
    DSInjectorSectionDylib,
    DSInjectorSectionAction,
    DSInjectorSectionCount,
};

@interface DSInjectorViewController () <UIDocumentPickerDelegate>
@property (nonatomic, strong) NSArray<DSInjectProcess *> *apps;
@property (nonatomic, strong) NSArray<NSString *> *dylibs;
@property (nonatomic, strong, nullable) DSInjectProcess *selectedApp;
@property (nonatomic, copy, nullable) NSString *selectedDylib;
@property (nonatomic, copy) NSString *statusText;
@property (nonatomic, assign) BOOL busy;
@end

@implementation DSInjectorViewController

- (instancetype)initWithCoder:(NSCoder *)coder {
    self = [super initWithCoder:coder];
    if (self) {
        _statusText = @"Idle — run the exploit, pick a target and a dylib.";
    }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Injector";
    self.tableView.rowHeight = UITableViewAutomaticDimension;
    self.tableView.estimatedRowHeight = 56.0;
    self.navigationItem.rightBarButtonItem =
        [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemRefresh
                                                      target:self
                                                      action:@selector(refreshTapped)];

    DSInjector.sharedInjector.logSink = ^(NSString *line) {
        dispatch_async(dispatch_get_main_queue(), ^{
            NSLog(@"[INJECT] %@", line);
        });
    };
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    if (!self.apps) [self reloadLists];
}

#pragma mark - Actions

- (void)refreshTapped {
    [self reloadLists];
}

- (void)reloadLists {
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
        NSArray<DSInjectProcess *> *apps = [DSInjector.sharedInjector installedApplications];
        NSArray<NSString *> *dylibs = [DSInjector.sharedInjector dylibLibrary];
        dispatch_async(dispatch_get_main_queue(), ^{
            self.apps = apps;
            self.dylibs = dylibs;
            if (!self.selectedApp && apps.count) {
                self.selectedApp = [apps firstObject];
            }
            if (!self.selectedDylib && dylibs.count) {
                self.selectedDylib = [dylibs firstObject];
            }
            [self.tableView reloadData];
        });
    });
}

- (void)prepareTapped {
    if (self.busy) return;
    self.busy = YES;
    self.statusText = @"Running kernel exploit…";
    [self.tableView reloadData];

    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
        BOOL ok = [DSInjector.sharedInjector prepareEnvironment];
        dispatch_async(dispatch_get_main_queue(), ^{
            self.busy = NO;
            self.statusText = ok ? @"Kernel r/w ready." : @"Kernel exploit failed — check the Log tab.";
            [self.tableView reloadData];
        });
    });
}

- (void)injectTapped {
    if (self.busy) return;
    DSInjectProcess *target = self.selectedApp;
    NSString *dylib = self.selectedDylib;
    if (!target) {
        self.statusText = @"Pick a target first.";
        [self.tableView reloadData];
        return;
    }
    if (!dylib) {
        self.statusText = @"Pick a dylib first.";
        [self.tableView reloadData];
        return;
    }

    self.busy = YES;
    self.statusText = [NSString stringWithFormat:@"Injecting %@ into %@…",
                       dylib.lastPathComponent, target.displayName];
    [self.tableView reloadData];

    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
        DSInjectResult result = [DSInjector.sharedInjector injectDylibAtPath:dylib into:target];
        dispatch_async(dispatch_get_main_queue(), ^{
            self.busy = NO;
            self.statusText = [self descriptionForResult:result];
            [self.tableView reloadData];
        });
    });
}

- (NSString *)descriptionForResult:(DSInjectResult)result {
    switch (result) {
        case DSInjectResultOK: return @"Injected — dlopen returned a live handle.";
        case DSInjectResultEnvironmentNotReady: return @"Kernel r/w not ready — tap Prepare first.";
        case DSInjectResultTargetNotRunning: return @"Target is not running.";
        case DSInjectResultTargetNotResolved: return @"Target process could not be resolved in the kernel.";
        case DSInjectResultDylibMissing: return @"Dylib file is missing.";
        case DSInjectResultStageFailed: return @"Could not stage the dylib inside the target container.";
        case DSInjectResultChannelFailed: return @"Remote-call channel failed — see the Log tab.";
        case DSInjectResultDlopenFailed: return @"dlopen failed inside the target — see dlerror in the Log tab.";
        case DSInjectResultEntryFailed: return @"Dylib loaded but its entry point failed.";
    }
    return @"Unknown result.";
}

- (void)importTapped {
    UTType *type = [UTType typeWithFilenameExtension:@"dylib"] ?: UTTypeData;
    UIDocumentPickerViewController *picker =
        [[UIDocumentPickerViewController alloc] initForOpeningContentTypes:@[type] asCopy:YES];
    picker.delegate = self;
    picker.allowsMultipleSelection = NO;
    [self presentViewController:picker animated:YES completion:nil];
}

- (void)documentPicker:(UIDocumentPickerViewController *)controller
didPickDocumentsAtURLs:(NSArray<NSURL *> *)urls {
    NSURL *url = urls.firstObject;
    if (!url) return;
    NSError *error = nil;
    NSString *imported = [DSInjector.sharedInjector importDylibFromURL:url error:&error];
    self.statusText = imported ? [NSString stringWithFormat:@"Imported %@", imported.lastPathComponent]
                               : [NSString stringWithFormat:@"Import failed: %@", error.localizedDescription];
    self.selectedDylib = imported;
    [self reloadLists];
}

#pragma mark - Table

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return DSInjectorSectionCount;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    switch (section) {
        case DSInjectorSectionEnvironment: return 2;
        case DSInjectorSectionTarget: return (NSInteger)self.apps.count;
        case DSInjectorSectionDylib: return (NSInteger)self.dylibs.count + 1;
        case DSInjectorSectionAction: return 2;
        default: return 0;
    }
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    switch (section) {
        case DSInjectorSectionEnvironment: return @"Environment";
        case DSInjectorSectionTarget: return @"Target application";
        case DSInjectorSectionDylib: return @"Dylib";
        case DSInjectorSectionAction: return @"Action";
        default: return nil;
    }
}

- (UITableViewCell *)cellWithStyle:(UITableViewCellStyle)style {
    return [[UITableViewCell alloc] initWithStyle:style reuseIdentifier:nil];
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    switch (indexPath.section) {
        case DSInjectorSectionEnvironment: {
            UITableViewCell *cell = [self cellWithStyle:UITableViewCellStyleSubtitle];
            if (indexPath.row == 0) {
                BOOL ready = [DSInjector.sharedInjector environmentReady];
                cell.textLabel.text = @"Kernel r/w";
                cell.detailTextLabel.text = ready ? @"ready" : @"not started";
                cell.textLabel.textColor = ready ? UIColor.systemGreenColor : UIColor.labelColor;
            } else {
                cell.textLabel.text = self.busy ? @"Working…" : @"Prepare exploit";
                cell.detailTextLabel.text = @"kernel r/w + sandbox escape + XPF symbols";
                cell.textLabel.textColor = self.busy ? UIColor.secondaryLabelColor : self.view.tintColor;
            }
            return cell;
        }

        case DSInjectorSectionTarget: {
            DSInjectProcess *app = self.apps[(NSUInteger)indexPath.row];
            UITableViewCell *cell = [self cellWithStyle:UITableViewCellStyleSubtitle];
            cell.textLabel.text = app.displayName;
            cell.detailTextLabel.text = app.isRunning
                ? [NSString stringWithFormat:@"%@ · pid %d", app.bundleID, app.pid]
                : [NSString stringWithFormat:@"%@ · not running", app.bundleID];
            cell.detailTextLabel.textColor = app.isRunning ? UIColor.systemGreenColor : UIColor.secondaryLabelColor;
            cell.accessoryType = (app == self.selectedApp) ? UITableViewCellAccessoryCheckmark : UITableViewCellAccessoryNone;
            return cell;
        }

        case DSInjectorSectionDylib: {
            if (indexPath.row == (NSInteger)self.dylibs.count) {
                UITableViewCell *cell = [self cellWithStyle:UITableViewCellStyleDefault];
                cell.textLabel.text = @"Import .dylib…";
                cell.textLabel.textColor = self.view.tintColor;
                return cell;
            }
            NSString *path = self.dylibs[(NSUInteger)indexPath.row];
            UITableViewCell *cell = [self cellWithStyle:UITableViewCellStyleSubtitle];

            cell.textLabel.text = path.lastPathComponent;
            cell.detailTextLabel.text = path;
            cell.detailTextLabel.textColor = UIColor.secondaryLabelColor;
            cell.accessoryType = [path isEqualToString:self.selectedDylib]
                ? UITableViewCellAccessoryCheckmark : UITableViewCellAccessoryNone;
            return cell;
        }

        default: {
            UITableViewCell *cell = [self cellWithStyle:UITableViewCellStyleSubtitle];
            if (indexPath.row == 0) {
                cell.textLabel.text = self.busy ? @"Injecting…" : @"Inject";
                cell.textLabel.textColor = self.busy ? UIColor.secondaryLabelColor : self.view.tintColor;
                cell.detailTextLabel.text = @"dlopen() inside the target process via kernel r/w";
            } else {
                cell.textLabel.text = self.statusText;
                cell.textLabel.numberOfLines = 0;
                cell.textLabel.font = [UIFont systemFontOfSize:13.0];
                cell.textLabel.textColor = UIColor.secondaryLabelColor;
            }
            return cell;
        }
    }
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];

    switch (indexPath.section) {
        case DSInjectorSectionEnvironment:
            if (indexPath.row == 1) [self prepareTapped];
            break;

        case DSInjectorSectionTarget:
            self.selectedApp = self.apps[(NSUInteger)indexPath.row];
            [tableView reloadSections:[NSIndexSet indexSetWithIndex:DSInjectorSectionTarget]
                     withRowAnimation:UITableViewRowAnimationNone];
            break;

        case DSInjectorSectionDylib:
            if (indexPath.row == (NSInteger)self.dylibs.count) {
                [self importTapped];
            } else {
                self.selectedDylib = self.dylibs[(NSUInteger)indexPath.row];
                [tableView reloadSections:[NSIndexSet indexSetWithIndex:DSInjectorSectionDylib]
                         withRowAnimation:UITableViewRowAnimationNone];
            }
            break;

        case DSInjectorSectionAction:
            if (indexPath.row == 0) [self injectTapped];
            break;

        default:
            break;
    }
}

@end
