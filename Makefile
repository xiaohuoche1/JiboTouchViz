export PACKAGE_VERSION := 4.3.4

ifeq ($(THEOS_DEVICE_SIMULATOR),1)
ARCHS := arm64 x86_64
TARGET := simulator:clang:latest:15.0
FWK_DIR := Frameworks/_Simulator
# Ad-hoc signatures are enough for the simulator and need no developer identity.
export TARGET_CODESIGN_FLAGS := --sign -
else
ARCHS := arm64 arm64e
TARGET := iphone:clang:latest:15.0
INSTALL_TARGET_PROCESSES := SpringBoard
FWK_DIR := Frameworks
endif

include $(THEOS)/makefiles/common.mk

SUBPROJECTS += JiboTouchVizPrefs
SUBPROJECTS += JiboTouchVizCC

include $(THEOS_MAKE_PATH)/aggregate.mk

TWEAK_NAME := JiboTouchViz

JiboTouchViz_USE_MODULES := 0

JiboTouchViz_FILES += $(wildcard JiboTouchVizPrefs/*.mm)
JiboTouchViz_FILES += $(wildcard TVZQuickPath/*.swift)
JiboTouchViz_FILES += $(wildcard LNTouchVisualizer/Private/*.m)
JiboTouchViz_FILES += JiboTouchViz.xm
JiboTouchViz_FILES += JTVConflictGuard.m
JiboTouchViz_FILES += JTVShapePaths.m

ifeq ($(THEOS_DEVICE_SIMULATOR),1)
JiboTouchViz_FILES += libroot/dyn.c
endif

ifeq ($(THEOS_PACKAGE_SCHEME),roothide)
JiboTouchViz_FILES += libroot/dyn.c
JiboTouchViz_LIBRARIES += roothide
endif

JiboTouchViz_CFLAGS += -fobjc-arc
JiboTouchViz_CFLAGS += -I.
JiboTouchViz_CFLAGS += -ILNTouchVisualizer
JiboTouchViz_CFLAGS += -ILNTouchVisualizer/Private
JiboTouchViz_CFLAGS += -DPACKAGE_VERSION=\"$(PACKAGE_VERSION)\"

JiboTouchViz_CCFLAGS += -Wno-unused-variable
JiboTouchViz_CCFLAGS += -Wno-unused-function

JiboTouchViz_LDFLAGS += -F$(FWK_DIR)

# RevealServer is looked up next to the tweak (devkit/sim-install.sh) or in the shared Simject directory.
ifeq ($(THEOS_DEVICE_SIMULATOR),1)
JiboTouchViz_LDFLAGS += -rpath @loader_path -rpath /opt/simject
endif

JiboTouchViz_SWIFT_BRIDGING_HEADER += JiboTouchViz-Bridging-Header.h
JiboTouchViz_PRIVATE_FRAMEWORKS += FrontBoardServices

ifeq ($(THEOS_DEVICE_SIMULATOR),1)
JiboTouchViz_EXTRA_FRAMEWORKS += RevealServer
endif

include $(THEOS_MAKE_PATH)/tweak.mk

export DEBUG
before-all::
	devkit/standardize-entitlements.sh

ifeq ($(THEOS_DEVICE_SIMULATOR),1)
.PHONY: sim-install
sim-install: all
	devkit/sim-install.sh "$(THEOS_OBJ_DIR)"
endif
