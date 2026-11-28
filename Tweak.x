// TikTokDirectionSwitch - Tweak.x (الإصدار النهائي الذي يعمل)
#import <UIKit/UIKit.h>

static NSString *const kDirectionMode = @"TikTokDirectionMode";
static UIUserInterfaceLayoutDirection forcedDirection(void) {
    NSInteger mode = (NSInteger)[[NSUserDefaults standardUserDefaults] integerForKey:kDirectionMode];
    if (mode == 1) return UIUserInterfaceLayoutDirectionRightToLeft;
    if (mode == 2) return UIUserInterfaceLayoutDirectionLeftToRight;
    return (UIUserInterfaceLayoutDirection)-1; // غير محدد
}

%hook UIWindow

- (void)layoutSubviews {
    %orig;

    NSInteger mode = forcedDirection();
    if ((NSInteger)mode != -1) {
        if (mode == UIUserInterfaceLayoutDirectionRightToLeft)
            self.semanticContentAttribute = UISemanticContentAttributeForceRightToLeft;
        else
            self.semanticContentAttribute = UISemanticContentAttributeForceLeftToRight;
    } else {
        self.semanticContentAttribute = UISemanticContentAttributeUnspecified;
    }
}

%end
