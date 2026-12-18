ARCHS = arm64
TARGET = iphone:clang:latest:15.0
INSTALL_TARGET_PROCESSES = DLS

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = TRINHIOS
TRINHIOS_FILES = Sources/Tweak.xm
TRINHIOS_CFLAGS = -fobjc-arc
TRINHIOS_FRAMEWORKS = UIKit QuartzCore

include $(THEOS_MAKE_PATH)/tweak.mk
