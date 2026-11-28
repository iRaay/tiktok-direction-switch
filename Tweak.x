#import <UIKit/UIKit.h>

static NSString *const kDirectionMode = @"TikTokDirectionMode";

static UIUserInterfaceLayoutDirection Direction(void) {
    NSInteger mode = [[NSUserDefaults standardUserDefaults] integerForKey:kDirectionMode];
    if (mode == 1) return UIUserInterfaceLayoutDirectionRightToLeft;
    if (mode == 2) return UIUserInterfaceLayoutDirectionLeftToRight;
    return UIUserInterfaceLayoutDirectionLeftToRight;
}

%hook UIView
- (UIUserInterfaceLayoutDirection)effectiveUserInterfaceLayoutDirection {
    NSInteger mode = [[NSUserDefaults standardUserDefaults] integerForKey:kDirectionMode];
    if (mode == 1) return UIUserInterfaceLayoutDirectionRightToLeft;
    if (mode == 2) return UIUserInterfaceLayoutDirectionLeftToRight;
    return %orig;
}
%end

%hook UIWindow
- (void)layoutSubviews {
    %orig;
    NSInteger mode = [[NSUserDefaults standardUserDefaults] integerForKey:kDirectionMode];
    if (mode == 1) self.semanticContentAttribute = UISemanticContentAttributeForceRightToLeft;
    else if (mode == 2) self.semanticContentAttribute = UISemanticContentAttributeForceLeftToRight;
    else self.semanticContentAttribute = UISemanticContentAttributeUnspecified;
}
%end
