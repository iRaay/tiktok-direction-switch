// Tweak.x - الإصدار البسيط والثابت لـ UIWindow فقط
#import <UIKit/UIKit.h>

// مفتاح التخزين
static NSString *const kDirectionMode = @"TikTokDirectionMode";

// قراءة الوضع الحالي
static NSInteger currentMode(void) {
    return (NSInteger)[[NSUserDefaults standardUserDefaults] integerForKey:kDirectionMode];
}

// تغيير الوضع
static void setMode(NSInteger mode) {
    [[NSUserDefaults standardUserDefaults] setInteger:mode forKey:kDirectionMode];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

// توجيه الية الـ layout لجميع النوافذ
%hook UIWindow

- (void)layoutSubviews {
    %orig;

    NSInteger mode = currentMode();
    if (mode == 1)      self.semanticContentAttribute = UISemanticContentAttributeForceRightToLeft;
    else if (mode == 2) self.semanticContentAttribute = UISemanticContentAttributeForceLeftToRight;
    else                self.semanticContentAttribute = UISemanticContentAttributeUnspecified;
}

%end
