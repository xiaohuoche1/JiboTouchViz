ifeq ($(THEOS_DEVICE_SIMULATOR),1)
ARCHS := x86_64 arm64
TARGET := simulator:clang:latest:15.0
else
ARCHS := arm64 arm64e
TARGET := iphone:clang:16.5:15.0
INSTALL_TARGET_PROCESSES := SpringBoard
endif

include $(THEOS)/makefiles/common.mk

BUNDLE_NAME := JiboTouchVizCC

JiboTouchVizCC_BUNDLE_EXTENSION += bundle

JiboTouchVizCC_FILES += JiboTouchVizCC.mm
JiboTouchVizCC_FILES += $(wildcard ../JiboTouchVizPrefs/*.mm)

ifeq ($(THEOS_DEVICE_SIMULATOR),1)
JiboTouchVizCC_FILES += ../libroot/dyn.c
endif
ifeq ($(THEOS_PACKAGE_SCHEME),roothide)
JiboTouchVizCC_FILES += ../libroot/dyn.c
endif

JiboTouchVizCC_CFLAGS += -fobjc-arc
JiboTouchVizCC_CFLAGS += -I../JiboTouchVizPrefs
JiboTouchVizCC_CFLAGS += -DPACKAGE_VERSION=\"$(PACKAGE_VERSION)\"

ifeq ($(THEOS_DEVICE_SIMULATOR),1)
JiboTouchVizCC_LDFLAGS += -FFrameworks/_Simulator
endif

JiboTouchVizCC_FRAMEWORKS += UIKit
JiboTouchVizCC_PRIVATE_FRAMEWORKS += ControlCenterUIKit
JiboTouchVizCC_INSTALL_PATH += /Library/ControlCenter/Bundles

include $(THEOS_MAKE_PATH)/bundle.mk
