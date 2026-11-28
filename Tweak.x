// TikTokDirectionSwitch - نسخة بدون إدخال قائمة Settings
#import <UIKit/UIKit.h>

// المفتاح: com.ray.tiktokdirectionswitch
static NSString *const kDirectionMode = @"TikTokDirectionMode";

static NSInteger dswCurrentMode(void) {
    return (NSInteger)[[NSUserDefaults standardUserDefaults]
        integerForKey:kDirectionMode];
}

static void dswSetMode(NSInteger mode) {
    [[NSUserDefaults standardUserDefaults] setInteger:mode forKey:kDirectionMode];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

static UIUserInterfaceLayoutDirection forcedDirection(void) {
    NSInteger mode = dswCurrentMode();
    if (mode == 1) return UIUserInterfaceLayoutDirectionRightToLeft;
    if (mode == 2) return UIUserInterfaceLayoutDirectionLeftToRight;
    return UIUserInterfaceLayoutDirectionUnspecified;
}

// لتطبيق الاتجاه فوراً (بدلاً من زر)
%hook UIWindow

- (void)layoutSubviews {
    %orig;
    NSInteger mode = dswCurrentMode();
    if (mode == 1)      self.semanticContentAttribute = UISemanticContentAttributeForceRightToLeft;
    else if (mode == 2) self.semanticContentAttribute = UISemanticContentAttributeForceLeftToRight;
    else                self.semanticContentAttribute = UISemanticContentAttributeUnspecified;
}

%end
