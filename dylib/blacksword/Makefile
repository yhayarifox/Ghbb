THEOS ?= /opt/theos
TARGET := iphone:clang:latest:15.0
ARCHS = arm64

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = BlackSword

BlackSword_FILES = ImGuiDrawView.mm fishhook.c \
    $(wildcard LoadView/*.mm LoadView/*.m) \
    $(wildcard IMGUI/*.cpp IMGUI/*.mm) \
    $(wildcard Helper/*.mm Helper/*.cpp) \
    $(wildcard Hosts/*.m) \
    $(wildcard oxorany/*.cpp) \
    $(wildcard Bypass/*.mm Bypass/*.c)

BlackSword_CCFLAGS = -x objective-c++ -std=gnu++17 -fobjc-arc -fno-rtti -DNDEBUG \
    -Wno-deprecated-declarations -Wno-unused-variable -Wno-unused-value \
    -Wno-unused-function -Wno-unused-parameter -Wno-unused-label \
    -Wno-unknown-warning-option -Wno-nullability-completeness \
    -I$(THEOS_PROJECT_DIR) -I$(THEOS_PROJECT_DIR)/Bypass -I$(THEOS_PROJECT_DIR)/fmt
BlackSword_OBJCCFLAGS = $(BlackSword_CCFLAGS)

BlackSword_FRAMEWORKS = UIKit Foundation Security QuartzCore CoreGraphics CoreText \
    AVFoundation Accelerate GLKit SystemConfiguration GameController Metal MetalKit OpenGLES

BlackSword_LDFLAGS = Other/libdobby_fixed.a Other/libzexis.a JRMemory.framework/JRMemory \
    -lc++ -lz -Wl,-undefined,dynamic_lookup -Wl,-install_name,@rpath/BlackSword.dylib

BlackSword_CFLAGS = -fobjc-arc -I$(THEOS_PROJECT_DIR) -Wno-everything

ADDITIONAL_CFLAGS = -fvisibility=hidden
ADDITIONAL_LDFLAGS = -Wl,-dead_strip

include $(THEOS_MAKE_PATH)/tweak.mk

after-package::
	mkdir -p packages
	find .theos/obj -name "BlackSword.dylib" -exec cp {} packages/BlackSword.dylib \; -quit
	if command -v ldid >/dev/null 2>&1 && [ -f packages/BlackSword.dylib ]; then ldid -S packages/BlackSword.dylib; fi
