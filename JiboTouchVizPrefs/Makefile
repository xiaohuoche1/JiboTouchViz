ifeq ($(THEOS_DEVICE_SIMULATOR),1)
ARCHS := x86_64 arm64
TARGET := simulator:clang:latest:15.0
else
ARCHS := arm64 arm64e
TARGET := iphone:clang:latest:15.0
INSTALL_TARGET_PROCESSES := Preferences
endif

include $(THEOS)/makefiles/common.mk

BUNDLE_NAME := JiboTouchVizPrefs

JiboTouchVizPrefs_FILES += $(wildcard *.mm)
JiboTouchVizPrefs_FILES += $(wildcard *.swift)

ifeq ($(THEOS_DEVICE_SIMULATOR),1)
JiboTouchVizPrefs_FILES += ../libroot/dyn.c
endif
ifeq ($(THEOS_PACKAGE_SCHEME),roothide)
JiboTouchVizPrefs_FILES += ../libroot/dyn.c
endif

JiboTouchVizPrefs_CFLAGS += -fobjc-arc
JiboTouchVizPrefs_CFLAGS += -I..
JiboTouchVizPrefs_CFLAGS += -DPACKAGE_VERSION=\"$(PACKAGE_VERSION)\"

# swift-create-xcframework --no-debug-symbols --static-library --platform ios --xc-setting ARCHS="arm64 arm64e" --clean SwiftUIIntrospect

ifeq ($(THEOS_DEVICE_SIMULATOR),1)
JiboTouchVizPrefs_LDFLAGS += -FFrameworks/_Simulator
JiboTouchVizPrefs_LDFLAGS += -FFrameworks/_Simulator/MCEmojiPicker.xcframework/ios-arm64_x86_64-simulator -framework MCEmojiPicker
JiboTouchVizPrefs_LDFLAGS += -FFrameworks/_Simulator/SwiftUIIntrospect.xcframework/ios-arm64_x86_64-simulator -framework SwiftUIIntrospect
JiboTouchVizPrefs_SWIFTFLAGS += -FFrameworks/_Simulator/MCEmojiPicker.xcframework/ios-arm64_x86_64-simulator -framework MCEmojiPicker
JiboTouchVizPrefs_SWIFTFLAGS += -FFrameworks/_Simulator/SwiftUIIntrospect.xcframework/ios-arm64_x86_64-simulator -framework SwiftUIIntrospect
else
JiboTouchVizPrefs_LDFLAGS += -FFrameworks
JiboTouchVizPrefs_LDFLAGS += -FFrameworks/MCEmojiPicker.xcframework/ios-arm64_arm64e -framework MCEmojiPicker
JiboTouchVizPrefs_LDFLAGS += -FFrameworks/SwiftUIIntrospect.xcframework/ios-arm64_arm64e -framework SwiftUIIntrospect
JiboTouchVizPrefs_SWIFTFLAGS += -FFrameworks/MCEmojiPicker.xcframework/ios-arm64_arm64e -framework MCEmojiPicker
JiboTouchVizPrefs_SWIFTFLAGS += -FFrameworks/SwiftUIIntrospect.xcframework/ios-arm64_arm64e -framework SwiftUIIntrospect
endif

JiboTouchVizPrefs_FRAMEWORKS += UIKit
JiboTouchVizPrefs_PRIVATE_FRAMEWORKS += Preferences

JiboTouchVizPrefs_SWIFT_BRIDGING_HEADER += JiboTouchVizPrefs-Bridging-Header.h
JiboTouchVizPrefs_INSTALL_PATH += /Library/PreferenceBundles

include $(THEOS_MAKE_PATH)/bundle.mk
