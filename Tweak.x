// TikTokDirectionSwitch - Tweak.x (زر تبديل في الإعدادات + قراءة التفضيلات عبر CFPreferences)
#import <UIKit/UIKit.h>

static NSString *const kDirectionMode = @"TikTokDirectionMode"; // 0=تلقائي، 1=RTL، 2=LTR
#define PREF_ID @"com.ray.tiktokdirectionswitch"

static NSInteger dswCurrentMode(void) {
    // 1) القيمة المحلية داخل التطبيق (من الزر)
    NSInteger mode = (NSInteger)[[NSUserDefaults standardUserDefaults] integerForKey:kDirectionMode];

    // 2) قيمة التفضيلات المكتوبة من تطبيق Settings
    CFPreferencesAppSynchronize((__bridge CFStringRef)PREF_ID);
    CFIndex pref = CFPreferencesGetAppIntegerValue(
        (__bridge CFStringRef)kDirectionMode, (__bridge CFStringRef)PREF_ID, NULL);

    // إن كان الوضع المحلي "تلقائي" اعتمد قيمة التفضيلات
    if (mode == 0 && pref > 0) mode = (NSInteger)pref;
    return mode;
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

// ---------- زر التبديل في شاشة الإعدادات ----------

%hook UIViewController

- (void)viewWillAppear:(BOOL)animated {
    %orig;

    // فلترة شاشة الإعدادات: عبر عنوانها في شريط التنقل أو اسم صنفها
    NSString *title = self.navigationItem.title ?: @"";
    NSString *cls = NSStringFromClass([self class]);
    BOOL isSettings =
        [title localizedCaseInsensitiveContainsString:@"Settings"] ||
        [title localizedCaseInsensitiveContainsString:@"设置"] ||
        [cls localizedCaseInsensitiveContainsString:@"Setting"];

    if (!isSettings || self.navigationController == nil) return;

    UINavigationController *nav = self.navigationController;

    // منع التكرار
    for (UIBarButtonItem *item in nav.topViewController.navigationItem.rightBarButtonItems) {
        if ([item.title hasPrefix:@"⇄"]) return;
    }

    NSString *label = @"⇄";
    NSInteger mode = dswCurrentMode();
    if (mode == 1)      label = @"⇄ RTL";
    else if (mode == 2) label = @"⇄ LTR";

    UIBarButtonItem *btn = [[UIBarButtonItem alloc] initWithTitle:label
        style:UIBarButtonItemStylePlain
        target:self
        action:@selector(dswCycleDirection)];

    NSMutableArray *items = [NSMutableArray arrayWithArray:
        nav.topViewController.navigationItem.rightBarButtonItems ?: @[]];
    [items addObject:btn];
    nav.topViewController.navigationItem.rightBarButtonItems = items;
}

%new
- (void)dswCycleDirection {
    NSInteger next = (dswCurrentMode() + 1) % 3; // تلقائي → RTL → LTR → تلقائي
    [[NSUserDefaults standardUserDefaults] setInteger:next forKey:kDirectionMode];
    [[NSUserDefaults standardUserDefaults] synchronize];

    UIAlertController *alert = [UIAlertController
        alertControllerWithTitle:@"Direction Switch"
        message:[NSString stringWithFormat:@"%@ — أعد تشغيل TikTok لتطبيق الوضع الجديد.",
            next == 0 ? @"Auto" : next == 1 ? @"RTL" : @"LTR"]
        preferredStyle:UIAlertControllerStyleAlert];

    [alert addAction:[UIAlertAction actionWithTitle:@"إعادة التشغيل"
        style:UIAlertActionStyleDefault handler:^(UIAlertAction *a){ exit(0); }]];
    [alert addAction:[UIAlertAction actionWithTitle:@"لاحقًا"
        style:UIAlertActionStyleCancel handler:nil]];

    [self presentViewController:alert animated:YES completion:nil];
}

%end
