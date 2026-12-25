THEOS ?= /opt/theos
TARGET := iphone:clang:latest:15.0
ARCHS = arm64

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = BlackSword

BlackSword_FILES = new_bypass.m fishhook.c ImGuiDrawView.mm \
    Esp/ImGuiLoad.m Esp/JHUIViewControllerDecoupler.m Esp/FTNotificationIndicator.m \
    Esp/JHDragView.m Esp/JHPP.m Esp/LoadView.mm \
    IMGUI/imgui.cpp IMGUI/imgui_draw.cpp IMGUI/imgui_tables.cpp \
    IMGUI/imgui_widgets.cpp IMGUI/imgui_impl_metal.mm \
    hook/hook.c Helper/online_cfg.mm

BlackSword_CFLAGS = -fobjc-arc -I$(THEOS_PROJECT_DIR) \
    -Wno-deprecated-declarations -Wno-unused-variable -Wno-unused-value \
    -Wno-unused-function -Wno-unused-parameter -Wno-nullability-completeness
BlackSword_CCFLAGS = -std=c++17 -fno-rtti -DNDEBUG -I$(THEOS_PROJECT_DIR)
BlackSword_OBJCCFLAGS = -fobjc-arc -std=c++17 -fno-rtti -DNDEBUG -I$(THEOS_PROJECT_DIR)

BlackSword_FRAMEWORKS = UIKit Foundation Security QuartzCore CoreGraphics CoreText \
    AVFoundation Accelerate GLKit SystemConfiguration GameController Metal MetalKit OpenGLES

BlackSword_LDFLAGS = JRMemory.framework/JRMemory -lc++ -lz \
    -Wl,-undefined,dynamic_lookup -Wl,-install_name,@rpath/libFFRuntime.dylib

ADDITIONAL_CFLAGS = -fvisibility=hidden -Wno-error

ifeq ($(GUEST_RESET),1)
BlackSword_FILES += guest_reset.m
BlackSword_CFLAGS += -DGUEST_RESET=1
BlackSword_OBJCCFLAGS += -DGUEST_RESET=1
endif

include $(THEOS_MAKE_PATH)/tweak.mk

after-package::
	mkdir -p packages
	find .theos/obj -name "BlackSword.dylib" -exec cp {} packages/BlackSword.dylib \; -quit
	if command -v ldid >/dev/null 2>&1 && [ -f packages/BlackSword.dylib ]; then ldid -S packages/BlackSword.dylib; fi
