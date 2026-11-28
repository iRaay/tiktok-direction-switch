// TikTokDirectionSwitch - Tweak.x (بالأسلوب المعتمد من BHTikTokPlusPlus)
#import <UIKit/UIKit.h>

static NSString *const kDirectionMode = @"TikTokDirectionMode"; // 0=تلقائي، 1=RTL، 2=LTR
#define PREF_ID @"com.ray.tiktokdirectionswitch"
static NSString *const kItemIdentifier = @"dsw_direction_settings";

static NSInteger dswCurrentMode(void) {
    NSInteger mode = (NSInteger)[[NSUserDefaults standardUserDefaults] integerForKey:kDirectionMode];
    CFPreferencesAppSynchronize((__bridge CFStringRef)PREF_ID);
    CFIndex pref = CFPreferencesGetAppIntegerValue(
        (__bridge CFStringRef)kDirectionMode, (__bridge CFStringRef)PREF_ID, NULL);
    if (mode == 0 && pref > 0) mode = (NSInteger)pref;
    return mode;
}

static void dswSetMode(NSInteger mode) {
    [[NSUserDefaults standardUserDefaults] setInteger:mode forKey:kDirectionMode];
    [[NSUserDefaults standardUserDefaults] synchronize];
    CFPreferencesSetAppValue((__bridge CFStringRef)kDirectionMode,
        (__bridge CFNumberRef)[NSNumber numberWithInteger:mode],
        (__bridge CFStringRef)PREF_ID);
    CFPreferencesAppSynchronize((__bridge CFStringRef)PREF_ID);
}

static NSString *dswModeLabel(NSInteger mode) {
    switch (mode) {
        case 1:  return @"RTL";
        case 2:  return @"LTR";
        default: return @"Auto";
    }
}

// إيجاد الـ ViewController الأعلى لعرض التنبيه
static UIViewController *dswTopMostController(void) {
    UIViewController *root = nil;
    for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
        if ([scene isKindOfClass:[UIWindowScene class]]) {
            UIWindowScene *ws = (UIWindowScene *)scene;
            for (UIWindow *window in ws.windows) {
                if (window.isKeyWindow) { root = window.rootViewController; break; }
            }
        }
    }
    UIViewController *top = root;
    while (top.presentedViewController) top = top.presentedViewController;
    return top;
}

// ---------- فرض الاتجاه ----------

%hook UIView

- (UIUserInterfaceLayoutDirection)effectiveUserInterfaceLayoutDirection {
    NSInteger mode = dswCurrentMode();
    if (mode == 1) return UIUserInterfaceLayoutDirectionRightToLeft;
    if (mode == 2) return UIUserInterfaceLayoutDirectionLeftToRight;
    return %orig;
}

%end

%hook UIWindow

- (void)layoutSubviews {
    %orig;
    NSInteger mode = dswCurrentMode();
    if (mode == 1)      self.semanticContentAttribute = UISemanticContentAttributeForceRightToLeft;
    else if (mode == 2) self.semanticContentAttribute = UISemanticContentAttributeForceLeftToRight;
    else                self.semanticContentAttribute = UISemanticContentAttributeUnspecified;
}

%end

// ---------- إضافة خيار "Direction Switch" داخل قائمة إعدادات TikTok ----------
// (الآلية المستمدة من BHTikTokPlusPlus)

%hook AWESettingsNormalSectionViewModel

- (void)viewDidLoad {
    %orig;

    if (![self.sectionIdentifier isEqualToString:@"account"]) return;

    TTKSettingsBaseCellPlugin *dswCell = [[%c(TTKSettingsBaseCellPlugin) alloc] initWithPluginContext:self.context];

    AWESettingItemModel *dswItem = [[%c(AWESettingItemModel) alloc] initWithIdentifier:kItemIdentifier];
    [dswItem setTitle:@"Direction Switch"];
    [dswItem setDetail:dswModeLabel(dswCurrentMode())];
    [dswItem setIconImage:[UIImage systemImageNamed:@"arrow.left.arrow.right"]];
    [dswItem setType:99];
    [dswCell setItemModel:dswItem];

    [self insertModel:dswCell atIndex:0 animated:true];
}

%end

%hook TTKSettingsBaseCellPlugin

- (void)didSelectItemAtIndex:(NSInteger)index {
    if ([self.itemModel.identifier isEqualToString:kItemIdentifier]) {

        UIAlertController *alert = [UIAlertController
            alertControllerWithTitle:@"Direction Switch"
            message:@"اختر اتجاه الواجهة ثم أعد تشغيل TikTok."
            preferredStyle:UIAlertControllerStyleActionSheet];

        NSArray *titles = @[@"Auto", @"RTL", @"LTR"];
        for (NSInteger m = 0; m < 3; m++) {
            NSInteger mode = m;
            [alert addAction:[UIAlertAction actionWithTitle:titles[m]
                style:(dswCurrentMode() == mode) ? UIAlertActionStyleDefault : UIAlertActionStyleDefault
                handler:^(UIAlertAction *a){
                    dswSetMode(mode);
                    [dswTopMostController() presentViewController:
                        [UIAlertController alertControllerWithTitle:@"Direction Switch"
                            message:[NSString stringWithFormat:@"%@ — أعد تشغيل TikTok الآن.", titles[mode]]
                            preferredStyle:UIAlertControllerStyleAlert]
                        animated:YES completion:nil];
                }]];
        }
        [alert addAction:[UIAlertAction actionWithTitle:@"إلغاء"
            style:UIAlertActionStyleCancel handler:nil]];

        [dswTopMostController() presentViewController:alert animated:YES completion:nil];

    } else {
        return %orig;
    }
}

%end
