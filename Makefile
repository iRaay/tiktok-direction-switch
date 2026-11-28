ARCHS = arm64 arm64e
TARGET = iphone:clang:latest:14.0

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = TikTokDirectionSwitch
TikTokDirectionSwitch_FILES = Tweak.x
TikTokDirectionSwitch_CFLAGS = -fobjc-arc
TikTokDirectionSwitch_FRAMEWORKS = UIKit Foundation
TikTokDirectionSwitch_LDFLAGS = -Wl,-undefined,dynamic_lookup
include $(THEOS_MAKE_PATH)/tweak.mk

after-install::
	install.exec "killall -9 TikTok || true"
