// TikTokDirectionSwitch - Tweak.x (نسخة بسيطة تعتمد على UIWindow فقط)
// تفعيل RTL/LTR لجميع النوافذ في التطبيق، بدون إدخال قائمة الإعدادات المعقدة

#import <UIKit/UIKit.h>

// مفتاح التخزين في NSUserDefaults
static NSString *const kDirectionMode = @"TikTokDirectionMode";

static NSInteger currentMode(void) {
    return (NSInteger)[[NSUserDefaults standardUserDefaults] integerForKey:kDirectionMode];
}

static void setMode(NSInteger mode) {
    [[NSUserDefaults standardUserDefaults] setInteger:mode forKey:kDirectionMode];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

static UIUserInterfaceLayoutDirection forcedDirection(void) {
    NSInteger mode = currentMode();
    if (mode == 1) return UIUserInterfaceLayoutDirectionRightToLeft;
    if (mode == 2) return UIUserInterfaceLayoutDirectionLeftToRight;
    return UIUserInterfaceLayoutDirectionUnspecified;
}

// تطبيق على جميع نوافذ التطبيق
%hook UIWindow

- (void)layoutSubviews {
    %orig;

    NSInteger mode = currentMode();
    if (mode == 1)      self.semanticContentAttribute = UISemanticContentAttributeForceRightToLeft;
    else if (mode == 2) self.semanticContentAttribute = UISemanticContentAttributeForceLeftToRight;
    else                self.semanticContentAttribute = UISemanticContentAttributeUnspecified;
}

%end
