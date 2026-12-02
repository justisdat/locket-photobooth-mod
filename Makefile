TARTARGET := iphone:clang:latest:15.0
ARCHS := arm64

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = LocketPhotobooth

LocketPhotobooth_FILES = Tweak.xm
LocketPhotobooth_CFLAGS = -fobjc-arc
LocketPhotobooth_FRAMEWORKS = UIKit Foundation CoreGraphics CoreImage Photos

include $(THEOS_MAKE_PATH)/tweak.mk
