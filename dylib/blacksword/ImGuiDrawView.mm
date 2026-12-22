#import <Metal/Metal.h>
#import <MetalKit/MetalKit.h>
#import <Foundation/Foundation.h>
#include <iostream>
#include <UIKit/UIKit.h>
#include <vector>
#import "pthread.h"
#include <array>
#import <os/log.h>
#include <cmath>
#include <deque>
#include <fstream>
#include <algorithm>
#include <string>






#include "Other/hook.h"
#include <sstream>
#include <cstring>
#include <cstdlib>
#include <cstdio>
#include <cstdint>
#include <cinttypes>
#include <cerrno>
#include <cctype>
//Imgui library
#import "LoadView/ImGuiDrawView.h"
#import "IMGUI/imgui.h"
#import "IMGUI/imgui_internal.h"
#import "IMGUI/imgui_impl_metal.h"
#import "IMGUI/zzz.h"
#include "oxorany/oxorany_include.h"
#import "Helper/Mem.h"
#include "font.h"
#import "Helper/Vector3.h"
#import "Helper/Vector2.h"
#import "Helper/Quaternion.h"
#import "Helper/Monostring.h"
#include "Helper/font.h"
#include "Helper/data.h"
#import "JRMemory.framework/Headers/MemScan.h"

ImFont* verdana_smol;
ImFont* pixel_big = {};
ImFont* pixel_smol = {};
#include "Helper/Obfuscate.h"
#import "Helper/Hooks.h"
#include "Helper/NSURLSniffer.h"
#include <OpenGLES/ES2/gl.h>
#include <OpenGLES/ES2/glext.h>
#include <unistd.h>
#include <string.h>


#include "Helper/Icon.h"
#include "Helper/iconcpp.h"

#include "Other/dobby_defines.h"
#import "Other/H5hook.h"
#include "Other/Paste.h"



#define kWidth  [UIScreen mainScreen].bounds.size.width
#define kHeight [UIScreen mainScreen].bounds.size.height
#define kScale [UIScreen mainScreen].scale

// ===== SAVE KEYS =====

// Ghost
#define kGhostPosX @"ghost_pos_x"
#define kGhostPosY @"ghost_pos_y"
#define kGhostEnabled @"ghost_enabled"

// ===== AUTOFIRE BUTTON =====
#define kAutoFirePosX @"autofire_pos_x"
#define kAutoFirePosY @"autofire_pos_y"
#define kAutoFireEnabled @"autofire_enabled"

// ===== SILENTAIM BUTTON =====
#define kSilentAimPosX @"silentaim_pos_x"
#define kSilentAimPosY @"silentaim_pos_y"
#define kSilentAimEnabled @"silentaim_enabled"

// ===== AUTOCROSSPATROL BUTTON =====
#define kAutoCrossPatrolPosX @"autocrosspatrol_pos_x"
#define kAutoCrossPatrolPosY @"autocrosspatrol_pos_y"
#define kAutoCrossPatrolEnabled @"autocrosspatrol_enabled"


// TeleKill
#define kTeleKillPosX @"telekill_pos_x"
#define kTeleKillPosY @"telekill_pos_y"
#define kTeleKillEnabled @"telekill_enabled"
 
// Ninja
#define kNinjaPosX @"ninja_pos_x"
#define kNinjaPosY @"ninja_pos_y"
#define kNinjaEnabled @"ninja_enabled"

#define kUpflyPosX @"upfly_pos_x"
#define kUpflyPosY @"upfly_pos_y"
#define kUpflyEnabled @"upfly_enabled"

#define kAiPosX @"ai_pos_x"
#define kAiPosY @"ai_pos_y"
#define kAiEnabled @"ai_enabled"

// ===== ENABLERADARTLY BUTTON =====
#define kEnableRadarTLYPosX @"enableradartly_pos_x"
#define kEnableRadarTLYPosY @"enableradartly_pos_y"
#define kEnableRadarTLYEnabled @"enableradartly_enabled"

#define kUnderKillPosX @"underkill_pos_x"
#define kUnderKillPosY @"underkill_pos_y"
#define kUnderKillEnabled @"underkill_enabled"

#define kArmPosX @"arm_pos_x"
#define kArmPosY @"arm_pos_y"
#define kArmEnabled @"arm_enabled"

#define kFlyAultraPosX @"flyaultra_pos_x"
#define kFlyAultraPosY @"flyaultra_pos_y"
#define kFlyAultraEnabled @"flyaultra_enabled"

#define kTeleKillPosX @"telekill_pos_x"
#define kTeleKillPosY @"telekill_pos_y"
#define kTeleKillEnabled @"telekill_enabled"

// ===== ENABLEPLUIE BUTTON =====
#define kEnablePluiePosX @"enablepluie_pos_x"
#define kEnablePluiePosY @"enablepluie_pos_y"
#define kEnablePluieEnabled @"enablepluie_enabled"


// ===== ENABLECROSSPATROL BUTTON =====
#define kEnableCrossPatrolPosX @"enablecrosspatrol_pos_x"
#define kEnableCrossPatrolPosY @"enablecrosspatrol_pos_y"
#define kEnableCrossPatrolEnabled @"enablecrosspatrol_enabled"



#define kFlyPosX @"fly_pos_x"
#define kFlyPosY @"fly_pos_y"
#define kFlyEnabled @"fly_enabled"

// ===== AIMKILL BUTTON =====
#define kAimKillPosX @"aimkill_pos_x"
#define kAimKillPosY @"aimkill_pos_y"
#define kAimKillEnabled @"aimkill_enabled"

// ===== TELEPORTMARK BUTTON =====
#define kTeleportMarkPosX @"teleportmark_pos_x"
#define kTeleportMarkPosY @"teleportmark_pos_y"
#define kTeleportMarkEnabled @"teleportmark_enabled"


// ===== SPEEDHOOK BUTTON =====
#define kSpeedHookPosX @"speedhook_pos_x"
#define kSpeedHookPosY @"speedhook_pos_y"
#define kSpeedHookEnabled @"speedhook_enabled"

// ===== AUTOUNDERGROUND BUTTON =====
#define kAutoUndergroundPosX @"autounderground_pos_x"
#define kAutoUndergroundPosY @"autounderground_pos_y"
#define kAutoUndergroundEnabled @"autounderground_enabled"

// ===== AUTOTLY BUTTON =====
#define kAutoTLYPosX @"autotly_pos_x"
#define kAutoTLYPosY @"autotly_pos_y"
#define kAutoTLYEnabled @"autotly_enabled"

// ===== FLYAIR BUTTON =====
#define kFlyAirPosX @"flyair_pos_x"
#define kFlyAirPosY @"flyair_pos_y"
#define kFlyAirEnabled @"flyair_enabled"

// ===== AIMKILLTESTV2 BUTTON =====
#define kAimkillTestV2PosX @"aimkilltestv2_pos_x"
#define kAimkillTestV2PosY @"aimkilltestv2_pos_y"
#define kAimkillTestV2Enabled @"aimkilltestv2_enabled"

// ===== SPEEDTIME BUTTON =====
#define kSpeedTimePosX @"speedtime_pos_x"
#define kSpeedTimePosY @"speedtime_pos_y"
#define kSpeedTimeEnabled @"speedtime_enabled"

// ===== FLYXNX BUTTON =====
#define kFlyxnxPosX @"flyxnx_pos_x"
#define kFlyxnxPosY @"flyxnx_pos_y"
#define kFlyxnxEnabled @"flyxnx_enabled"


// ===== AUTOTELEKILL BUTTON =====
#define kAutoTelekillPosX @"autotelekill_pos_x"
#define kAutoTelekillPosY @"autotelekill_pos_y"
#define kAutoTelekillEnabled @"autotelekill_enabled"

/* ===== MAP BUTTON ===== */
#define kMapPosX @"map_pos_x"
#define kMapPosY @"map_pos_y"
#define kMapEnabled @"map_enabled"

// ===== ENABLETLY BUTTON =====
#define kEnableTLYPosX @"enabletly_pos_x"
#define kEnableTLYPosY @"enabletly_pos_y"
#define kEnableTLYEnabled @"enabletly_enabled"

// ===== FLYULTRA BUTTON =====
#define kFlyUltraPosX @"flyultra_pos_x"
#define kFlyUltraPosY @"flyultra_pos_y"
#define kFlyUltraEnabled @"flyultra_enabled"

// ===== TELEPORTWHEEL BUTTON =====
#define kTeleportWheelPosX @"teleportwheel_pos_x"
#define kTeleportWheelPosY @"teleportwheel_pos_y"
#define kTeleportWheelEnabled @"teleportwheel_enabled"




// ===== AUTOMAP BUTTON =====
#define kAutoMapPosX @"automap_pos_x"
#define kAutoMapPosY @"automap_pos_y"
#define kAutoMapEnabled @"automap_enabled"


// ===== FLYANI BUTTON =====
#define kFlyaniPosX @"flyani_pos_x"
#define kFlyaniPosY @"flyani_pos_y"
#define kFlyaniEnabled @"flyani_enabled"


// ===== MAKRO BUTTON =====
#define kMakroPosX @"makro_pos_x"
#define kMakroPosY @"makro_pos_y"
#define kMakroEnabled @"makro_enabled"



// ===== SKYLAUNCH BUTTON =====
#define kSkyLaunchPosX @"skylaunch_pos_x"
#define kSkyLaunchPosY @"skylaunch_pos_y"
#define kSkyLaunchEnabled @"skylaunch_enabled"

#define SAVE_CHECKBOX(label, var, key) \
if (ImGui::Checkbox(label, &var)) { \
    [[NSUserDefaults standardUserDefaults] setBool:var forKey:key]; \
}

#define SAVE_SLIDER_FLOAT(label, var, min, max, format, key) \
if (ImGui::SliderFloat(label, &var, min, max, format)) { \
    [[NSUserDefaults standardUserDefaults] setFloat:var forKey:key]; \
}

#define SAVE_COMBO(label, var, items, count, key) \
if (ImGui::Combo(label, &var, items, count)) { \
    [[NSUserDefaults standardUserDefaults] setInteger:var forKey:key]; \
}
/*

#define Hook(x, y, z) \
{ \
    NSString* result_##y = StaticInlineHookPatch(("Frameworks/UnityFramework.framework/UnityFramework"), x, nullptr); \
    if (result_##y) { \
        void* result = StaticInlineHookFunction(("Frameworks/UnityFramework.framework/UnityFramework"), x, (void *) y); \
        *(void **) (&z) = (void*) result; \
    } \
}
*/



#define Hook(x, y, z) \
do { \
    void* _hook_result = StaticInlineHookFunction( \
        "Frameworks/UnityFramework.framework/UnityFramework", \
        (uint64_t)(x), \
        (void*)(y) \
    ); \
    *(void**)(&z) = _hook_result; \
} while(0)







// ===== Auto Revive Hooks (OB54) =====
bool (*orig_Player_RequestRescureTarget)(void *, void *);
bool hook_Player_RequestRescureTarget(void *self, void *targetID) {
    bool r = orig_Player_RequestRescureTarget ? orig_Player_RequestRescureTarget(self, targetID) : false;
    if (isAutoReviveEnabled) return true;
    return r;
}
bool (*orig_PN_RequestRescureTarget)(void *, void *);
bool hook_PN_RequestRescureTarget(void *self, void *targetID) {
    bool r = orig_PN_RequestRescureTarget ? orig_PN_RequestRescureTarget(self, targetID) : false;
    if (isAutoReviveEnabled) return true;
    return r;
}
bool (*orig_PN_InKnockRevivedSafeTime)(void *);
bool hook_PN_InKnockRevivedSafeTime(void *self) {
    if (isAutoReviveEnabled) return false;
    return orig_PN_InKnockRevivedSafeTime ? orig_PN_InKnockRevivedSafeTime(self) : true;
}
float (*orig_RescureStatus_Progress)(void *);
float hook_RescureStatus_Progress(void *self) {
    if (isAutoReviveEnabled) return 1.0f;
    return orig_RescureStatus_Progress ? orig_RescureStatus_Progress(self) : 0.0f;
}
bool (*orig_IsValidToRescureTarget)(void *, void *, float);
bool hook_IsValidToRescureTarget(void *helper, void *target, float range) {
    if (isAutoReviveEnabled) return true;
    return orig_IsValidToRescureTarget ? orig_IsValidToRescureTarget(helper, target, range) : false;
}





extern bool force;
extern bool ignoreKnocked;
extern UITextField* hideRecordTextfield;
extern UIView* hideRecordView;

// إعلان خارجي
extern UIView *menuTouchView;

// إضافة متغيرات ARM Button
BOOL hasARMBeenDrawn = NO;
UIButton *armButton;
UISwitch *armSwitch;


// إضافة متغيرات AutoTLY Button
BOOL hasAutoTLYBeenDrawn = NO;
UIButton *autoTLYButton;
UISwitch *autoTLYSwitch;


// إضافة متغيرات FLY AULTRA Button
BOOL hasFlyAultraBeenDrawn = NO;
UIButton *flyAultraButton;
UISwitch *flyAultraSwitch;

// إضافة متغيرات Ghost Button
BOOL hasGhostBeenDrawn = NO;
UIButton *ghostButton;
UISwitch *ghostSwitch;

// إضافة متغيرات EnableTLY Button
BOOL hasEnableTLYBeenDrawn = NO;
UIButton *enableTLYButton;
UISwitch *enableTLYSwitch;

// إضافة متغيرات EnableRadarTLY Button
BOOL hasEnableRadarTLYBeenDrawn = NO;
UIButton *enableRadarTLYButton;
UISwitch *enableRadarTLYSwitch;

UILabel *ghostTitleLabel = nil;
NSTimer *ghostTitleTimer = nil;
int ghostTitleSeconds = 0;

// إضافة متغيرات TeleKill Button
BOOL hasTeleKillBeenDrawn = NO;
UIButton *teleKillButton;
UISwitch *teleKillSwitch;

// إضافة متغيرات UnderKill Button
BOOL hasUnderKillBeenDrawn = NO;
UIButton *underKillButton;
UISwitch *underKillSwitch;

// إضافة متغيرات FlyAir Button
BOOL hasFlyAirBeenDrawn = NO;
UIButton *flyAirButton;
UISwitch *flyAirSwitch;

// إضافة متغيرات TeleportMark Button
BOOL hasTeleportMarkBeenDrawn = NO;
UIButton *teleportMarkButton;
UISwitch *teleportMarkSwitch;

// إضافة متغيرات TeleportWheel Button
BOOL hasTeleportWheelBeenDrawn = NO;
UIButton *teleportWheelButton;
UISwitch *teleportWheelSwitch;

// إضافة متغيرات Flyxnx Button
BOOL hasFlyxnxBeenDrawn = NO;
UIButton *flyxnxButton;
UISwitch *flyxnxSwitch;

// إضافة متغيرات AimkillTestV2 Button
BOOL hasAimkillTestV2BeenDrawn = NO;
UIButton *aimkillTestV2Button;
UISwitch *aimkillTestV2Switch;


// إضافة متغيرات SpeedTime Button
BOOL hasSpeedTimeBeenDrawn = NO;
UIButton *speedTimeButton;
UISwitch *speedTimeSwitch;

// إضافة متغيرات AutoCrossPatrol Button
BOOL hasAutoCrossPatrolBeenDrawn = NO;
UIButton *autoCrossPatrolButton;
UISwitch *autoCrossPatrolSwitch;

// إضافة متغيرات EnableCrossPatrol Button
BOOL hasEnableCrossPatrolBeenDrawn = NO;
UIButton *enableCrossPatrolButton;
UISwitch *enableCrossPatrolSwitch;

// إضافة متغيرات AutoFire Button
BOOL hasAutoFireBeenDrawn = NO;
UIButton *autoFireButton;
UISwitch *autoFireSwitch;

// إضافة متغيرات SilentAim Button
BOOL hasSilentAimBeenDrawn = NO;
UIButton *silentAimButton;
UISwitch *silentAimSwitch;

// إضافة متغيرات EnablePluie Button
BOOL hasEnablePluieBeenDrawn = NO;
UIButton *enablePluieButton;
UISwitch *enablePluieSwitch;


// إضافة متغيرات AimKill Button
BOOL hasAimKillBeenDrawn = NO;
UIButton *aimKillButton;
UISwitch *aimKillSwitch;


// إضافة متغيرات SpeedHook Button
BOOL hasSpeedHookBeenDrawn = NO;
UIButton *speedHookButton;
UISwitch *speedHookSwitch;

// إضافة متغيرات AI Button
BOOL hasAIBeenDrawn = NO;
UIButton *aiButton;
UISwitch *aiSwitch;

// إضافة متغيرات FLY Button
BOOL hasflyBeenDrawn = NO;
UIButton *flyButton;
UISwitch *flySwitch;

// Ninja
BOOL hasNinjaBeenDrawn = NO;
UIButton *ninjaButton;
UISwitch *ninjaSwitch;
UILabel *ninjaTitleLabel = nil;
//Up
// إضافة متغيرات UPFLY Button
BOOL hasUpflyBeenDrawn = NO;
UIButton *upflyButton;
UISwitch *upflySwitch;
UILabel *upflyTitleLabel = nil;



// إضافة متغيرات AutoUnderground Button
BOOL hasAutoUndergroundBeenDrawn = NO;
UIButton *autoUndergroundButton;
UISwitch *autoUndergroundSwitch;


// إضافة متغيرات Map Button
BOOL hasMapBeenDrawn = NO;
UIButton *mapButton;
UISwitch *mapSwitch;


// إضافة متغيرات Flyani Button
BOOL hasFlyaniBeenDrawn = NO;
UIButton *flyaniButton;
UISwitch *flyaniSwitch;

// إضافة متغيرات SkyLaunch Button
BOOL hasSkyLaunchBeenDrawn = NO;
UIButton *skyLaunchButton;
UISwitch *skyLaunchSwitch;


// إضافة متغيرات AutoTelekill Button
BOOL hasAutoTelekillBeenDrawn = NO;
UIButton *autoTelekillButton;
UISwitch *autoTelekillSwitch;



// إضافة متغيرات FlyUltra Button
BOOL hasFlyUltraBeenDrawn = NO;
UIButton *flyUltraButton;
UISwitch *flyUltraSwitch;



// إضافة متغيرات AutoMap Button
BOOL hasAutoMapBeenDrawn = NO;
UIButton *autoMapButton;
UISwitch *autoMapSwitch;



// إضافة متغيرات Makro Button
BOOL hasMakroBeenDrawn = NO;
UIButton *makroButton;
UISwitch *makroSwitch;




// ===== SIDEBAR TAB INDEX =====
// 0 = Aim, 1 = ESP, 2 = Move, 3 = Misc, 4 = Config
static int currentSideTab = 0;

// ============================================================
//  HELPER — draw a sidebar icon-button
//  Returns true if clicked
// ============================================================
static bool SidebarTabButton(const char* label, int index, int current, ImVec2 size)
{
    bool isActive = (index == current);

    // Colors matching the premium cyberpunk design
    ImVec4 bgNormal  = ImVec4(0.03f, 0.04f, 0.07f, 1.0f); // --deep navy
    ImVec4 bgActive  = ImVec4(0.10f, 0.14f, 0.20f, 1.0f); // --active panel
    ImVec4 borderCol = isActive
        ? ImVec4(0.15f, 0.75f, 1.00f, 1.0f)   // electric blue active
        : ImVec4(0.10f, 0.13f, 0.18f, 0.40f); // subtle inactive border

    ImGui::PushStyleColor(ImGuiCol_Button,        isActive ? bgActive : bgNormal);
    ImGui::PushStyleColor(ImGuiCol_ButtonHovered, ImVec4(0.12f, 0.16f, 0.22f, 1.0f));
    ImGui::PushStyleColor(ImGuiCol_ButtonActive,  bgActive);
    ImGui::PushStyleVar(ImGuiStyleVar_FrameRounding, 8.0f);
    ImGui::PushStyleVar(ImGuiStyleVar_FrameBorderSize, isActive ? 1.5f : 0.0f);
    ImGui::PushStyleColor(ImGuiCol_Border, borderCol);

    // Add neon glow effect for active tab
    if (isActive) {
        ImDrawList* dl = ImGui::GetWindowDrawList();
        ImU32 glowCol = ImGui::ColorConvertFloat4ToU32(ImVec4(0.15f, 0.75f, 1.00f, 0.50f));
        dl->AddRectFilled(ImGui::GetItemRectMin() - ImVec2(4, 4), ImGui::GetItemRectMax() + ImVec2(4, 4), glowCol, 12.0f);
    }

    bool clicked = ImGui::Button(label, size);

    ImGui::PopStyleColor(4);
    ImGui::PopStyleVar(2);
    return clicked;
}

// ============================================================
//  HELPER — styled Toggle (checkbox that looks like a pill)
// ============================================================
static bool ToggleSwitch(const char* id, bool* v)
{
    ImVec2 p     = ImGui::GetCursorScreenPos();
    float  w     = 38.0f, h = 20.0f, r = h * 0.5f;
    ImDrawList* dl = ImGui::GetWindowDrawList();

    ImGui::InvisibleButton(id, ImVec2(w, h));
    if (ImGui::IsItemClicked()) *v = !*v;

    // track with subtle inner gradient
    ImVec4 trackOn  = ImVec4(0.12f, 0.25f, 0.50f, 0.90f);
    ImVec4 trackOff = ImVec4(0.08f, 0.10f, 0.15f, 0.90f);
    ImU32  trackCol = ImGui::ColorConvertFloat4ToU32(*v ? trackOn : trackOff);
    dl->AddRectFilled(p, ImVec2(p.x+w, p.y+h), trackCol, r);

    // inner glow effect when ON
    if (*v) {
        ImU32 glowCol = ImGui::ColorConvertFloat4ToU32(ImVec4(0.18f, 0.55f, 0.98f, 0.40f));
        dl->AddRectFilled(p + ImVec2(1.0f, 1.0f), ImVec2(p.x+w-1.0f, p.y+h-1.0f), glowCol, r - 1.0f);
    }

    // border
    ImU32 borderCol = *v
        ? ImGui::ColorConvertFloat4ToU32(ImVec4(0.18f,0.75f,1.00f,1.0f))
        : ImGui::ColorConvertFloat4ToU32(ImVec4(0.12f,0.17f,0.25f,1.0f));
    dl->AddRect(p, ImVec2(p.x+w, p.y+h), borderCol, r, 0, 1.0f);

    // thumb with subtle shadow
    float  thumbX = *v ? p.x + w - r : p.x + r;
    ImU32  thumbCol = *v
        ? IM_COL32(255,255,255,200)
        : ImGui::ColorConvertFloat4ToU32(ImVec4(0.60f,0.68f,0.78f,1.0f));
    dl->AddCircleFilled(ImVec2(thumbX, p.y + r), r - 3.0f, thumbCol);

    // thumb glow when ON
    if (*v) {
        ImU32 thumbGlow = ImGui::ColorConvertFloat4ToU32(ImVec4(0.18f,0.75f,1.00f,0.50f));
        dl->AddCircleFilled(ImVec2(thumbX, p.y + r), r - 1.0f, thumbGlow);
    }

    return *v;
}

// ============================================================
//  HELPER — row with label + right-side widget
//  Call before your widget to print the label
// ============================================================
static void BeginRow(const char* label, float rowH = 36.0f)
{
    // separator line on top
    ImDrawList* dl = ImGui::GetWindowDrawList();
    ImVec2 pos = ImGui::GetCursorScreenPos();
    float  w   = ImGui::GetContentRegionAvail().x;
    dl->AddLine(ImVec2(pos.x, pos.y), ImVec2(pos.x+w, pos.y),
                IM_COL32(26, 32, 53, 255), 1.0f);

    ImGui::SetCursorPosY(ImGui::GetCursorPosY() + 1.0f);
    ImGui::AlignTextToFramePadding();
    ImGui::PushStyleColor(ImGuiCol_Text, ImVec4(0.78f, 0.83f, 0.91f, 1.0f));
    ImGui::Text("%s", label);
    ImGui::PopStyleColor();
    ImGui::SameLine(ImGui::GetContentRegionAvail().x - 160.0f + ImGui::GetCursorPosX() - 
                    ImGui::GetWindowPos().x + ImGui::GetScrollX());
}













@interface ImGuiDrawView () <MTKViewDelegate>
@property (nonatomic, strong) id <MTLDevice> device;
@property (nonatomic, strong) id <MTLCommandQueue> commandQueue;

// إضافة دوال ARM Button
- (void)createARMButton;
- (void)removeARMButton;
- (void)armSwitchChanged:(UISwitch *)sender;
- (void)handleARMLongPress:(UILongPressGestureRecognizer *)gesture;

// إضافة دوال FLY AULTRA Button
- (void)createFlyAultraButton;
- (void)removeFlyAultraButton;
- (void)flyAultraSwitchChanged:(UISwitch *)sender;
- (void)handleFlyAultraLongPress:(UILongPressGestureRecognizer *)gesture;

// إضافة دوال Ghost Button
- (void)createGhostButton;
- (void)removeGhostButton;
- (void)ghostSwitchChanged:(UISwitch *)sender;
- (void)startGhostTitleTimerDisplay;
- (void)stopGhostTitleTimerDisplay;
- (void)updateGhostTitleTimerDisplay;

- (void)createSpeedTimeButton;
- (void)removeSpeedTimeButton;
- (void)speedTimeSwitchChanged:(UISwitch *)sender;
- (void)handleSpeedTimeLongPress:(UILongPressGestureRecognizer *)gesture;


- (void)createAutoTLYButton;
- (void)removeAutoTLYButton;
- (void)autoTLYSwitchChanged:(UISwitch *)sender;
- (void)handleAutoTLYLongPress:(UILongPressGestureRecognizer *)gesture;

- (void)createEnableTLYButton;
- (void)removeEnableTLYButton;
- (void)enableTLYSwitchChanged:(UISwitch *)sender;
- (void)handleEnableTLYLongPress:(UILongPressGestureRecognizer *)gesture;

// إضافة دوال TeleKill Button
- (void)createTeleKillButton;
- (void)removeTeleKillButton;
- (void)teleKillSwitchChanged:(UISwitch *)sender;

- (void)createSpeedHookButton;
- (void)removeSpeedHookButton;
- (void)speedHookSwitchChanged:(UISwitch *)sender;
- (void)handleSpeedHookLongPress:(UILongPressGestureRecognizer *)gesture;

// في الـ@interface إضافة الدوال
- (void)createUnderKillButton;
- (void)removeUnderKillButton;
- (void)underKillSwitchChanged:(UISwitch *)sender;

- (void)createSilentAimButton;
- (void)removeSilentAimButton;
- (void)silentAimSwitchChanged:(UISwitch *)sender;
- (void)handleSilentAimLongPress:(UILongPressGestureRecognizer *)gesture;

- (void)createAutoFireButton;
- (void)removeAutoFireButton;
- (void)autoFireSwitchChanged:(UISwitch *)sender;
- (void)handleAutoFireLongPress:(UILongPressGestureRecognizer *)gesture;


- (void)createAutoUndergroundButton;
- (void)removeAutoUndergroundButton;
- (void)autoUndergroundSwitchChanged:(UISwitch *)sender;
- (void)handleAutoUndergroundLongPress:(UILongPressGestureRecognizer *)gesture;


- (void)createFlyxnxButton;
- (void)removeFlyxnxButton;
- (void)flyxnxSwitchChanged:(UISwitch *)sender;
- (void)handleFlyxnxLongPress:(UILongPressGestureRecognizer *)gesture;

- (void)createAutoCrossPatrolButton;
- (void)removeAutoCrossPatrolButton;
- (void)autoCrossPatrolSwitchChanged:(UISwitch *)sender;
- (void)handleAutoCrossPatrolLongPress:(UILongPressGestureRecognizer *)gesture;


- (void)createEnablePluieButton;
- (void)removeEnablePluieButton;
- (void)enablePluieSwitchChanged:(UISwitch *)sender;
- (void)handleEnablePluieLongPress:(UILongPressGestureRecognizer *)gesture;


- (void)createMakroButton;
- (void)removeMakroButton;
- (void)makroSwitchChanged:(UISwitch *)sender;
- (void)handleMakroLongPress:(UILongPressGestureRecognizer *)gesture;

- (void)createTeleportMarkButton;
- (void)removeTeleportMarkButton;
- (void)teleportMarkSwitchChanged:(UISwitch *)sender;
- (void)handleTeleportMarkLongPress:(UILongPressGestureRecognizer *)gesture;

- (void)createTeleportWheelButton;
- (void)removeTeleportWheelButton;
- (void)teleportWheelSwitchChanged:(UISwitch *)sender;
- (void)handleTeleportWheelLongPress:(UILongPressGestureRecognizer *)gesture;


- (void)createAimKillButton;
- (void)removeAimKillButton;
- (void)aimKillSwitchChanged:(UISwitch *)sender;
- (void)handleAimKillLongPress:(UILongPressGestureRecognizer *)gesture;

- (void)createEnableRadarTLYButton;
- (void)removeEnableRadarTLYButton;
- (void)enableRadarTLYSwitchChanged:(UISwitch *)sender;
- (void)handleEnableRadarTLYLongPress:(UILongPressGestureRecognizer *)gesture;

- (void)createAimkillTestV2Button;
- (void)removeAimkillTestV2Button;
- (void)aimkillTestV2SwitchChanged:(UISwitch *)sender;
- (void)handleAimkillTestV2LongPress:(UILongPressGestureRecognizer *)gesture;


- (void)createEnableCrossPatrolButton;
- (void)removeEnableCrossPatrolButton;
- (void)enableCrossPatrolSwitchChanged:(UISwitch *)sender;
- (void)handleEnableCrossPatrolLongPress:(UILongPressGestureRecognizer *)gesture;




- (void)createFlyaniButton;
- (void)removeFlyaniButton;
- (void)flyaniSwitchChanged:(UISwitch *)sender;
- (void)handleFlyaniLongPress:(UILongPressGestureRecognizer *)gesture;


- (void)createFlyAirButton;
- (void)removeFlyAirButton;
- (void)flyAirSwitchChanged:(UISwitch *)sender;
- (void)handleFlyAirLongPress:(UILongPressGestureRecognizer *)gesture;


- (void)createAIButton;
- (void)removeAIButton;
- (void)aiSwitchChanged:(UISwitch *)sender;

- (void)createflyButton;
- (void)removeflyButton;
- (void)flySwitchChanged:(UISwitch *)sender;

// Ninja
- (void)createNinjaButton;
- (void)removeNinjaButton;
- (void)ninjaSwitchChanged:(UISwitch *)sender;


- (void)createAutoMapButton;
- (void)removeAutoMapButton;
- (void)autoMapSwitchChanged:(UISwitch *)sender;
- (void)handleAutoMapLongPress:(UILongPressGestureRecognizer *)gesture;


//Up
// إضافة دوال UPFLY Button
- (void)createUpflyButton;
- (void)removeUpflyButton;
- (void)upflySwitchChanged:(UISwitch *)sender;

// أضف هذه الأسطر في ملف ImGuiDrawView.h داخل @interface



// في الـ@interface أضف:
- (void)createMapButton;
- (void)removeMapButton;
- (void)mapSwitchChanged:(UISwitch *)sender;
- (void)handleMapLongPress:(UILongPressGestureRecognizer *)gesture;


- (void)createSkyLaunchButton;
- (void)removeSkyLaunchButton;
- (void)skyLaunchSwitchChanged:(UISwitch *)sender;
- (void)handleSkyLaunchLongPress:(UILongPressGestureRecognizer *)gesture;





- (void)createFlyUltraButton;
- (void)removeFlyUltraButton;
- (void)flyUltraSwitchChanged:(UISwitch *)sender;
- (void)handleFlyUltraLongPress:(UILongPressGestureRecognizer *)gesture;




- (void)createAutoTelekillButton;
- (void)removeAutoTelekillButton;
- (void)autoTelekillSwitchChanged:(UISwitch *)sender;
- (void)handleAutoTelekillLongPress:(UILongPressGestureRecognizer *)gesture;


// دوال مشتركة
- (void)buttonDragged:(UIButton *)button withEvent:(UIEvent *)event;
- (void)handleGhostLongPress:(UILongPressGestureRecognizer *)gesture;
- (void)handleTeleKillLongPress:(UILongPressGestureRecognizer *)gesture;
- (void)handleUnderKillLongPress:(UILongPressGestureRecognizer *)gesture;
- (void)handleAILongPress:(UILongPressGestureRecognizer *)gesture;
- (void)handleflyLongPress:(UILongPressGestureRecognizer *)gesture;

// Ninja 
- (void)handleNinjaLongPress:(UILongPressGestureRecognizer *)gesture;
//Up
- (void)handleUpflyLongPress:(UILongPressGestureRecognizer *)gesture;

// دالة ARM الأساسية
- (void)executeARMFunction;

// دالة FLY AULTRA الأساسية
- (void)executeFlyAultraFunction;
@end

@implementation ImGuiDrawView 

// ImGui::Separator();

bool sp1 = false;

bool rsttk = true;
bool Guest(void* _this){
    if (rsttk){
      return true;
    } else { return true; 
    }
}


//static float ajisped = 1.2f; 
//ajisped


static float spedfloat = 1.50f; 

static bool wasEnabled = false;


bool Spedfi = true;

float (*old_spedfi)(void *instance);

float spedfi(void *instance) {
     if (Spedfi) {
         return spedfloat;
     }
return 1.3f;

}



bool fastr = false;

float (*old_fastR)(void *instance);

float fastR(void *instance) {
     if (fastr) {
         return 0.1;
     }
return 1.7f;

}


//bool swapweapon = false;


//bool (*orig_get_InSwapWeaponCD)(void* _this) = nullptr;
/*

bool hook_get_InSwapWeaponCD(void* _this) {
    if (swapweapon) {
    return false;
        } else {
        return orig_get_InSwapWeaponCD(_this);
    }
}
*/

//bool resetguest = true;



//bool (*resetguestoriginal)(void* _this) = nullptr;

//bool resetguesthook(void* _this) {
    //if (resetguest) {
    //return true;
    //} else {
        //return false;
    //}
//}


/*
float FireDelay = 0.005f;
bool AutoFire = false;

void (*_AutoFire)(void *_this, int32_t pFireStatus, int32_t pFireMode);


void old_AutoFire(void *_this, int32_t pFireStatus, int32_t pFireMode) 
{
    static clock_t lastTime = 0;
    static bool fireState = false;

    if (_this != NULL) 
    {
        if (AutoFire) 
        {
            clock_t now = clock();

            if ((float)(now - lastTime) / CLOCKS_PER_SEC >= FireDelay)
            {
                fireState = !fireState;  
                lastTime = now;
            }

            if (fireState)
                pFireStatus = FireStatus::FIRING;
            else
                pFireStatus = FireStatus::NONE;

            pFireMode = FireMode::AUTO;
        }
    }

    return _AutoFire(_this, pFireStatus, pFireMode);
}
*/
bool antiban(void *instance) {
    if(instance != nullptr) {
        return false; 
    }
    return false;
}


bool INGBFOO = true;

 bool INGB(void *instance) {
    if(INGBFOO) {
        return false;
    }
    return false;
}      

bool INSKILL = true;

 bool INSK(void *instance) {
    if(INSKILL) {
        return false;
    }
    return false;
}    
bool ISTRANS = true;

 bool ISTR(void *instance) {
    if(ISTRANS) {
        return false;
    }
    return false;
}

bool Norecoil = true;
int norecoil(void *instance) {
      if (Norecoil) {
      return 99;
    }else{
     return 1;
}
}

float napdannhanh(void *instance) {
     if (!Vars.FastReload) {
         return orig_fastreload(instance);
     }else{
        return 90.0f;
    }
}


static std::vector<void*> speedAddresses;
static bool speedAddressesFound = false;


bool func_ghost = false;
// إضافة دالة FUNC_GHOST
int FUNC_GHOST(void *instance) {
    if (func_ghost) {
        return 97;
    } else {
        return 81341;
    }
    return -12;
}

// fps 120 

bool forceHighFPS = false;
 bool force120fpshook(void* _this) {
     if (forceHighFPS) {
    return true;
    } else {
        return false;
    }
}



/*

bool jump(void *instance) {
    if(juflyYy) {
        return true;
    } else {
        return false;
    }
}

*/
bool InJet(void *instance) {
    // ديما true باش توهم اللعبة باللي لابس ومطير السباط
    return true; 
}


bool IsJet(void *instance) {
    // ديما true باش توهم اللعبة باللي لابس ومطير السباط
    return true; 
}

int32_t MoveMode(void *instance) {
    // ديما 12 باش تفرض على السيرفر والـ Client الحالة ديال JetFlyRush
    return 12; 
}


bool amo(void *instance) {
    if(instance != nullptr) {
        return true;
    } else {
        return true;
    }
}


float SPOD = 1.0f;
float spod(void *instance) {
     if (SPOD) {
         return 0.0;
     }else{
        return 0.0;
    }
} 


void InstallAntiAimKillHooks() {
    static bool installed = false;
    if (installed) return;
    installed = true;

    Hook(0x71CA8E0, hook_DispatchMsg, orig_DispatchMsg);
    Hook(0x5F11350, hook_MatchGame_CanTakeDamage, orig_MatchGame_CanTakeDamage);

    printf("[ANTI-AIMKILL] Installed\n");
}

// ============================================================
//  MENU
// ============================================================



// متغير ARM
// bool armEnabled = false;

// متغير FLY AULTRA
bool flyAultraEnabled = false;

/*

- (void)deactivateSpeedX100 {
    JRMemoryEngine *engine = new JRMemoryEngine(mach_task_self());
    
    uint64_t originalValue = 4397530849764387586;
    
    if (speedAddressesFound && !speedAddresses.empty()) {
        for(int i = 0; i < speedAddresses.size(); i++) {
            engine->JRWriteMemory((unsigned long long)(speedAddresses[i]), &originalValue, JR_Search_Type_ULong);
        }
        NSLog(@"[SPEED X100] Deactivated - Restored %lu addresses", speedAddresses.size());
    } else {
        NSLog(@"[SPEED X100] No saved addresses - performing scan fallback");
        
        AddrRange range = {0x100000000, 0x160000000};
        uint64_t searchValue = 4397530849735000000;
        
        engine->JRScanMemory(range, &searchValue, JR_Search_Type_ULong);
        vector<void*> results = engine->getAllResults();
        
        for(int i = 0; i < results.size(); i++) {
            engine->JRWriteMemory((unsigned long long)(results[i]), &originalValue, JR_Search_Type_ULong);
        }
        NSLog(@"[SPEED X100] Deactivated (fallback) - Restored %lu addresses", results.size());
    }
    
    delete engine;
}

*/

- (void)deactivateSpeedX100 {
    JRMemoryEngine *engine = new JRMemoryEngine(mach_task_self());
    
    uint64_t originalValue = 4397530849764387586;
    
    if (speedAddressesFound && !speedAddresses.empty()) {
        for(int i = 0; i < speedAddresses.size(); i++) {
            engine->JRWriteMemory((unsigned long long)(speedAddresses[i]), &originalValue, JR_Search_Type_ULong);
        }
        NSLog(@"[SPEED X100] Deactivated - Restored %lu addresses", speedAddresses.size());
    } else {
        NSLog(@"[SPEED X100] No saved addresses - performing scan fallback");
        
        AddrRange range = {0x100000000, 0x160000000};
        uint64_t searchValue = 4397530849720000000;
        
        engine->JRScanMemory(range, &searchValue, JR_Search_Type_ULong);
        vector<void*> results = engine->getAllResults();
        
        for(int i = 0; i < results.size(); i++) {
            engine->JRWriteMemory((unsigned long long)(results[i]), &originalValue, JR_Search_Type_ULong);
        }
        NSLog(@"[SPEED X100] Deactivated (fallback) - Restored %lu addresses", results.size());
    }
    
    delete engine;
}



// دالة ARM الأساسية
- (void)executeARMFunction {
    @try {
        NSLog(@"🔄 Starting ARM Function (Enabled: %@)", armEnabled ? @"YES" : @"NO");
        
        JRMemoryEngine engine(mach_task_self());
        AddrRange range = { 0x100000000, 0x130000000 };
        
        if (armEnabled) {
            // Active - Search for first value and replace with second
            NSLog(@"🔍 Searching for value: 72340173878198272");
            
            uint64_t searchNumber = 72340173878198272ULL; // القيمة الأصلية
            engine.JRScanMemory(range, &searchNumber, JR_Search_Type_ULong);
            std::vector<void*> results = engine.getAllResults();
            
            NSLog(@"📊 Found %lu addresses", results.size());
            
            uint64_t newValue = 72340172821233664ULL; // القيمة الجديدة
            
            for (void* addr : results) {
                uint64_t address = reinterpret_cast<uint64_t>(addr);
                engine.JRWriteMemory(address, &newValue, JR_Search_Type_ULong);
                NSLog(@"✏️ Modified address: 0x%llX", address);
            }
            
            NSLog(@"✅ ARM Function Enabled - Changed %lu values", results.size());
            
        } else {
            // Inactive - Search for second value and restore to first
            NSLog(@"🔍 Searching for value: 72340172821233664");
            
            uint64_t searchNumber = 72340172821233664ULL; // القيمة التي تم تغييرها
            engine.JRScanMemory(range, &searchNumber, JR_Search_Type_ULong);
            std::vector<void*> results = engine.getAllResults();
            
            NSLog(@"📊 Found %lu addresses to restore", results.size());
            
            uint64_t originalValue = 72340173878198272ULL; // العودة للقيمة الأصلية
            
            for (void* addr : results) {
                uint64_t address = reinterpret_cast<uint64_t>(addr);
                engine.JRWriteMemory(address, &originalValue, JR_Search_Type_ULong);
                NSLog(@"↩️ Restored address: 0x%llX", address);
            }
            
            NSLog(@"❌ ARM Function Disabled - Restored %lu values", results.size());
        }
        
    } @catch (NSException *exception) {
        NSLog(@"⚠️ ARM Function Error: %@", exception);
    }
}

// دالة FLY AULTRA الأساسية
- (void)executeFlyAultraFunction {
    @try {
        NSLog(@"🔄 Starting FLY AULTRA Function (Enabled: %@)", flyAultraEnabled ? @"YES" : @"NO");
        
        JRMemoryEngine engine(mach_task_self());
        AddrRange range = { 0x100000000, 0x160000000 }; // نطاق Speed X100
        
        if (flyAultraEnabled) {
            // Enable FLY AULTRA - Search for original value and replace with new value
            NSLog(@"🔍 Searching for value: 4397530849764387586 (FLY AULTRA ENABLE)");
            
            uint64_t searchNumber = 4397530849764387586ULL; // قيمة Speed الأصلية
            engine.JRScanMemory(range, &searchNumber, JR_Search_Type_ULong);
            std::vector<void*> results = engine.getAllResults();
            
            NSLog(@"📊 Found %lu addresses for FLY AULTRA", results.size());
            
            uint64_t newValue = 4397530849735000000ULL; // قيمة Speed الجديدة
            
            for (void* addr : results) {
                uint64_t address = reinterpret_cast<uint64_t>(addr);
                engine.JRWriteMemory(address, &newValue, JR_Search_Type_ULong);
                NSLog(@"✏️ FLY AULTRA Modified address: 0x%llX", address);
            }
            
            NSLog(@"✅ FLY AULTRA Enabled - Changed %lu values", results.size());
            
            // تغيير لون الزر مؤقتاً للإشارة للنجاح
            if (results.size() > 0 && flyAultraButton) {
                dispatch_async(dispatch_get_main_queue(), ^{
                    [UIView animateWithDuration:0.3 animations:^{
                        flyAultraButton.backgroundColor = [UIColor colorWithRed:0.0f green:0.8f blue:0.0f alpha:0.85f];
                    } completion:^(BOOL finished) {
                        [UIView animateWithDuration:0.3 delay:1.0 options:0 animations:^{
                            flyAultraButton.backgroundColor = [UIColor colorWithRed:0.5f green:0.0f blue:0.5f alpha:0.85f];
                        } completion:nil];
                    }];
                });
            }
            
        } else {
            // Disable FLY AULTRA - Restore to original value
            NSLog(@"🔍 Searching for value: 4397530849735000000 (FLY AULTRA DISABLE)");
            
            uint64_t searchNumber = 4397530849735000000ULL; // القيمة التي تم تغييرها
            engine.JRScanMemory(range, &searchNumber, JR_Search_Type_ULong);
            std::vector<void*> results = engine.getAllResults();
            
            NSLog(@"📊 Found %lu addresses to restore for FLY AULTRA", results.size());
            
            uint64_t originalValue = 4397530849764387586ULL; // العودة للقيمة الأصلية
            
            for (void* addr : results) {
                uint64_t address = reinterpret_cast<uint64_t>(addr);
                engine.JRWriteMemory(address, &originalValue, JR_Search_Type_ULong);
                NSLog(@"↩️ FLY AULTRA Restored address: 0x%llX", address);
            }
            
            NSLog(@"❌ FLY AULTRA Disabled - Restored %lu values", results.size());
            
            // تغيير لون الزر مؤقتاً للإشارة للإيقاف
            if (flyAultraButton) {
                dispatch_async(dispatch_get_main_queue(), ^{
                    [UIView animateWithDuration:0.3 animations:^{
                        flyAultraButton.backgroundColor = [UIColor colorWithRed:0.8f green:0.0f blue:0.0f alpha:0.85f];
                    } completion:^(BOOL finished) {
                        [UIView animateWithDuration:0.3 delay:1.0 options:0 animations:^{
                            flyAultraButton.backgroundColor = [UIColor colorWithRed:0.5f green:0.0f blue:0.5f alpha:0.85f];
                        } completion:nil];
                    }];
                });
            }
        }
        
    } @catch (NSException *exception) {
        NSLog(@"⚠️ FLY AULTRA Function Error: %@", exception);
        
        // تنبيه خطأ
        if (flyAultraButton) {
            dispatch_async(dispatch_get_main_queue(), ^{
                [UIView animateWithDuration:0.3 animations:^{
                    flyAultraButton.backgroundColor = [UIColor colorWithRed:0.8f green:0.8f blue:0.0f alpha:0.85f];
                } completion:^(BOOL finished) {
                    [UIView animateWithDuration:0.3 delay:1.0 options:0 animations:^{
                        flyAultraButton.backgroundColor = [UIColor colorWithRed:0.5f green:0.0f blue:0.5f alpha:0.85f];
                    } completion:nil];
                }];
            });
        }
    }
}
// Định nghĩa hàm timer trong file .m
- (void)timer:(NSTimeInterval)interval block:(void (^)(void))block {
    // Sử dụng NSTimer để gọi block sau khoảng thời gian
    [NSTimer scheduledTimerWithTimeInterval:interval target:self selector:@selector(executeBlock:) userInfo:[block copy] repeats:NO];
}

- (void)executeBlock:(NSTimer *)timer {
    void (^block)(void) = timer.userInfo;
    if (block) {
        block();  // Thực thi block
    }
}

ImFont *_espFont;
ImFont* verdanab;
ImFont* icons;
ImFont* interb;
ImFont* Urbanist;
static bool MenDeal = false;
//static bool StreamerMode = true;
int style_idx = 0; // تم تعريف المتغير المفقود هنا

ImVec4 whiteColor = ImVec4(1.0f, 1.0f, 1.0f, 1.0f);

- (instancetype)initWithNibName:(nullable NSString *)nibNameOrNil bundle:(nullable NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];

    _device       = MTLCreateSystemDefaultDevice();
    _commandQueue = [_device newCommandQueue];
    if (!self.device) abort();

    IMGUI_CHECKVERSION();
    ImGui::CreateContext();
    ImGuiIO& io = ImGui::GetIO(); (void)io;

    // ============ STYLE — matching HTML design ============
    ImGui::StyleColorsDark();
    ImGuiStyle& style = ImGui::GetStyle();

    // ROUNDING
    style.WindowRounding   = 8.0f;
    style.FrameRounding    = 6.0f;
    style.ChildRounding    = 6.0f;
    style.PopupRounding    = 8.0f;
    style.GrabRounding     = 6.0f;
    style.TabRounding      = 6.0f;
    style.ScrollbarRounding = 6.0f;

    // SPACING
    style.WindowPadding      = ImVec2(0, 0);   // we manage padding manually
    style.FramePadding       = ImVec2(8, 5);
    style.ItemSpacing        = ImVec2(8, 4);
    style.ItemInnerSpacing   = ImVec2(6, 4);
    style.IndentSpacing      = 20.0f;
    style.ScrollbarSize      = 25.0f;
    style.GrabMinSize        = 10.0f;

    // BORDER
    style.WindowBorderSize = 1.0f;
    style.ChildBorderSize  = 1.0f;
    style.PopupBorderSize  = 1.0f;
    style.FrameBorderSize  = 0.5f;
    style.TabBorderSize    = 0.0f;

    // ============ COLORS — premium cyberpunk gaming ============
    // Primary: Electric Blue, Cyan, Deep Navy, Black
    // Secondary: Purple, Soft White, Very Dark Blue
    // bg0 #0a0c10  bg1 #10141c  bg2 #161b26  bg3 #1e2538
    // accent #1e90ff   cyan #00ffff   purple #9d00ff   txt #e0e8f8   txt2 #a0a8c0

    style.Colors[ImGuiCol_Text]           = ImVec4(0.81f, 0.91f, 0.98f, 1.00f); // --txt - soft white/cyan
    style.Colors[ImGuiCol_TextDisabled]   = ImVec4(0.65f, 0.70f, 0.80f, 1.00f); // --txt2

    // Window backgrounds
    style.Colors[ImGuiCol_WindowBg]       = ImVec4(0.03f, 0.04f, 0.07f, 1.00f); // --bg1 - deep navy/black
    style.Colors[ImGuiCol_ChildBg]        = ImVec4(0.03f, 0.04f, 0.07f, 1.00f);
    style.Colors[ImGuiCol_PopupBg]        = ImVec4(0.07f, 0.08f, 0.12f, 0.95f);

    // Border  --border #1e2a40
    style.Colors[ImGuiCol_Border]         = ImVec4(0.20f, 0.25f, 0.35f, 1.00f); // deep navy border
    style.Colors[ImGuiCol_BorderShadow]   = ImVec4(0.00f, 0.00f, 0.00f, 0.00f);

    // Frame
    style.Colors[ImGuiCol_FrameBg]        = ImVec4(0.07f, 0.09f, 0.13f, 1.00f);
    style.Colors[ImGuiCol_FrameBgHovered] = ImVec4(0.11f, 0.15f, 0.22f, 1.00f);
    style.Colors[ImGuiCol_FrameBgActive]  = ImVec4(0.16f, 0.20f, 0.28f, 1.00f);

    // Title bar
    style.Colors[ImGuiCol_TitleBg]        = ImVec4(0.04f, 0.06f, 0.09f, 1.00f); // bg2
    style.Colors[ImGuiCol_TitleBgActive]  = ImVec4(0.08f, 0.11f, 0.16f, 1.00f); // bg3
    style.Colors[ImGuiCol_TitleBgCollapsed]=ImVec4(0.02f, 0.03f, 0.05f, 1.00f);

    // Scrollbar
    style.Colors[ImGuiCol_ScrollbarBg]         = ImVec4(0.03f, 0.04f, 0.07f, 1.00f);
    style.Colors[ImGuiCol_ScrollbarGrab]        = ImVec4(0.12f, 0.17f, 0.25f, 1.00f);
    style.Colors[ImGuiCol_ScrollbarGrabHovered] = ImVec4(0.18f, 0.43f, 0.96f, 0.70f);
    style.Colors[ImGuiCol_ScrollbarGrabActive]  = ImVec4(0.18f, 0.43f, 0.96f, 1.00f);

    // Accent electric blue -- #1e90ff
    style.Colors[ImGuiCol_CheckMark]       = ImVec4(0.15f, 0.75f, 1.00f, 1.00f);
    style.Colors[ImGuiCol_SliderGrab]      = ImVec4(0.15f, 0.75f, 1.00f, 1.00f);
    style.Colors[ImGuiCol_SliderGrabActive]= ImVec4(0.35f, 0.90f, 1.00f, 1.00f);

    // Buttons
    style.Colors[ImGuiCol_Button]          = ImVec4(0.07f, 0.09f, 0.13f, 1.00f);
    style.Colors[ImGuiCol_ButtonHovered]   = ImVec4(0.10f, 0.13f, 0.19f, 1.00f);
    style.Colors[ImGuiCol_ButtonActive]    = ImVec4(0.15f, 0.65f, 0.95f, 0.40f);

    // Header (combo/selectable)
    style.Colors[ImGuiCol_Header]          = ImVec4(0.08f, 0.12f, 0.18f, 1.00f);
    style.Colors[ImGuiCol_HeaderHovered]   = ImVec4(0.15f, 0.45f, 0.90f, 0.35f);
    style.Colors[ImGuiCol_HeaderActive]    = ImVec4(0.15f, 0.45f, 0.90f, 0.50f);

    // Separator
    style.Colors[ImGuiCol_Separator]       = ImVec4(0.15f, 0.20f, 0.30f, 1.00f);
    style.Colors[ImGuiCol_SeparatorHovered]= ImVec4(0.15f, 0.45f, 0.90f, 0.60f);
    style.Colors[ImGuiCol_SeparatorActive] = ImVec4(0.15f, 0.45f, 0.90f, 1.00f);

    // Resize
    style.Colors[ImGuiCol_ResizeGrip]        = ImVec4(0.15f, 0.45f, 0.90f, 0.20f);
    style.Colors[ImGuiCol_ResizeGripHovered] = ImVec4(0.15f, 0.45f, 0.90f, 0.60f);
    style.Colors[ImGuiCol_ResizeGripActive]  = ImVec4(0.15f, 0.45f, 0.90f, 1.00f);

    // Tabs
    style.Colors[ImGuiCol_Tab]              = ImVec4(0.03f, 0.04f, 0.07f, 1.00f);
    style.Colors[ImGuiCol_TabHovered]       = ImVec4(0.08f, 0.11f, 0.16f, 1.00f);
    style.Colors[ImGuiCol_TabActive]        = ImVec4(0.12f, 0.15f, 0.22f, 1.00f);
    style.Colors[ImGuiCol_TabUnfocused]     = ImVec4(0.03f, 0.04f, 0.07f, 1.00f);
    style.Colors[ImGuiCol_TabUnfocusedActive]=ImVec4(0.07f, 0.09f, 0.13f, 1.00f);

    style.Colors[ImGuiCol_PlotLines]        = ImVec4(0.50f, 0.56f, 0.69f, 1.00f);
    style.Colors[ImGuiCol_PlotLinesHovered] = ImVec4(0.15f, 0.45f, 0.90f, 1.00f);
    style.Colors[ImGuiCol_TextSelectedBg]   = ImVec4(0.15f, 0.45f, 0.90f, 0.35f);
    style.Colors[ImGuiCol_ModalWindowDimBg] = ImVec4(0.00f, 0.00f, 0.00f, 0.60f);

    // ============ FONTS ============
    ImFont* font = io.Fonts->AddFontFromMemoryTTF(sansbold, sizeof(sansbold), 14.0f, NULL, io.Fonts->GetGlyphRangesCyrillic());
    verdana_smol = io.Fonts->AddFontFromMemoryTTF(verdana, sizeof verdana, 40, NULL, io.Fonts->GetGlyphRangesCyrillic());
    pixel_big    = io.Fonts->AddFontFromMemoryTTF((void*)smallestpixel, sizeof smallestpixel, 160, NULL, io.Fonts->GetGlyphRangesCyrillic());
    pixel_smol   = io.Fonts->AddFontFromMemoryTTF((void*)smallestpixel, sizeof smallestpixel, 20,  NULL, io.Fonts->GetGlyphRangesCyrillic());

    ImGui_ImplMetal_Init(_device);
    return self;
}


+ (void)showChange:(BOOL)open
{
    MenDeal = open;
    
    if (menuTouchView) {
        menuTouchView.userInteractionEnabled = open;
    }
}

+ (BOOL)isMenuShowing {
    return MenDeal;
}

- (MTKView *)mtkView
{
    return (MTKView *)self.view;
}

- (void)loadView
{




    CGFloat w = [UIApplication sharedApplication].windows[0].rootViewController.view.frame.size.width;
    CGFloat h = [UIApplication sharedApplication].windows[0].rootViewController.view.frame.size.height;
    self.view = [[MTKView alloc] initWithFrame:CGRectMake(0, 0, w, h)];

void* address[] = {
        (void*)getRealOffset(0x54D3060),    // Guest (get_ResetGuest) DONE
       
     (void*)getRealOffset(0x60FF7EC),    // napdannhanh DONE 
        (void*)getRealOffset(0x616D288),    // norecoil DONE


        
        (void*)getRealOffset(0x6A11458),    // GNPLIGLPHLG (unknown)

    };


    void* function[] = {
        (void*)Guest,
      //  (void*)antiban,
        (void*)napdannhanh,
        (void*)norecoil,
      //  (void*)force120fpshook,
       // (void*)jump,
      //  (void*)FUNC_GHOST

        (void*)spedfi,
       // (void*)fastR
       // (void*)INGB,
       // (void*)INSK,
        //(void*)ISTR

    };
    
    // تطبيق جميع الـ5 hooks مرة واحدة
    Zexis(address, function, 4);
}

// دالة مساعدة لإعادة تطبيق جميع الـhooks

/*

- (void)reapplyAllHooks {
    void* address[] = {
        (void*)getRealOffset(0x44C752C),    // Guest DONE
        (void*)getRealOffset(0x3B679CC),    // spod DONE
     (void*)getRealOffset(0x61BCB0C),    // napdannhanh DONE 
        (void*)getRealOffset(0x4EFCE34),    // norecoil DONE

(void*)getRealOffset(0x4AA11E8),  // fps120 DONE

(void*)getRealOffset(0x85DA220), // 0x10601B064
        (void*)getRealOffset(0x100000000)


    };
    
    void* function[] = {
        (void*)Guest,
        (void*)antiban,
        (void*)MoveMode,
        (void*)norecoil,
        (void*)InJet,
        (void*)jump,
        (void*)FUNC_GHOST

    };
    
    // 1. أولاً أزل جميع الـhooks القديمة
    for (int i = 0; i < 7; i++) {
        ZexisUnhook(address[i]);
    }
    
    // 2. ثم أعد تطبيقها حسب الحالة
    int count = 6; // الـ4 الأساسية دائماً
    
    if (func_ghost) {
        count = 7; // + Ghost إذا كان مفعلاً
    }

    
    Zexis(address, function, count);


}
*/




- (void)viewDidLoad {
    [super viewDidLoad];


  NSUserDefaults *d = [NSUserDefaults standardUserDefaults];

Vars.SpinCamera = [d boolForKey:@"spin360"];
Vars.SpinSpeed = [d floatForKey:@"spinspeed"];

//Vars.SkyTriggerDist = [d floatForKey:@"sky102"];


Vars.TelekillBehindDistance = [d floatForKey:@"floatbeh"];


Vars.TelekillBehind = [d boolForKey:@"boolbeh"];




Vars.lines = [d boolForKey:@"Vars.lines"];

Vars.Box = [d boolForKey:@"Vars.Box"];

/*
    if ([d objectForKey:@"telekill_height"]) 
    Vars.HeightTELKILLV = [d floatForKey:@"telekill_height"];

*/

//Vars.Box

//bool TelekillBehind = false;

//float TelekillBehindDistance = 2.0f;

Vars.CrosshairRange = [d floatForKey:@"range"];

Vars.TelekillMaxDistance = [d floatForKey:@"maxdis"];





Vars.HammerDropSpeed = [d floatForKey:@"GliderSpeedY"];

Vars.HammerFlySpeed = [d floatForKey:@"GliderSpeedX"];

// Hammer Custom Saved Vars
Vars.HammerUseSideOffset   = [d boolForKey:@"hammer_side_enable"];
Vars.HammerSideDistance    = [d floatForKey:@"hammer_side_dist"];

Vars.HammerUseBehindOffset = [d boolForKey:@"hammer_behind_enable"];
Vars.HammerBehindDistance  = [d floatForKey:@"hammer_behind_dist"];

//Vars.HammerAutoDisable     = [d boolForKey:@"hammer_autodis_enable"];
//Vars.HammerDelayLimit      = [d floatForKey:@"hammer_delay_limit"];


// CrosshairRange = 10.0f;
    //float TelekillMaxDistance


//SkyTriggerDist

Vars.ShowAIButton = [d boolForKey:@"show_ai"];


Vars.HammerUseMaxDistance = [d boolForKey:@"HammerUseMaxDistance"];

//HammerHoverHeight

if ([d objectForKey:@"hammer_hei"]) 
    Vars.HammerHoverHeight = [d floatForKey:@"hammer_hei"];

if ([d objectForKey:@"dump_timer"]) 
    Vars.DUMPTIMER = [d floatForKey:@"dump_timer"];




if ([d objectForKey:@"Vars.PatrolDelay"]) 
    Vars.PatrolDelay = [d floatForKey:@"Vars.PatrolDelay"];


//Vars.PatrolDelay
//Vars.DUMPTIMER

//Vars.ShowSpeedHook

//Vars.ShowSpeedHook = [d boolForKey:@"show_fastfir"];

Vars.ShowAutoMap = [d boolForKey:@"show_AutoMap"];


Vars.ShowflyButton = [d boolForKey:@"show_fly"];
//Vars.TelekillWithSky = [d boolForKey:@"tele_sky"];
//Vars.ShowFlyani
Vars.ShowFlyani = [d boolForKey:@"show_AirFly"];

Vars.AITelekille = [d boolForKey:@"AITelekille"];



// Load Cross Patrol Settings
Vars.ShowEnableCrossPatrol = [d boolForKey:@"enable_crosspatrol"];

if ([d objectForKey:@"patrol_radius"]) 
    Vars.PatrolRadius = [d floatForKey:@"patrol_radius"];

if ([d objectForKey:@"patrol_height"]) 
    Vars.PatrolHeight = [d floatForKey:@"patrol_height"];

if ([d objectForKey:@"patrol_waittime"]) 
    Vars.PatrolWaitTime = [d floatForKey:@"patrol_waittime"];

//show_Flyxnx

if ([d objectForKey:@"tly_max_hp"]) 
    Vars.TLYMaxHP = [d floatForKey:@"tly_max_hp"];

if ([d objectForKey:@"tly_target_height"]) 
    Vars.TLYTargetHeight = [d floatForKey:@"tly_target_height"];

Vars.ShowFlyAir = [d boolForKey:@"AIRFLY"];


Vars.ShowAutoUnderground = [d boolForKey:@"show_autounder"];

Vars.VitesUnderground = [d floatForKey:@"vitground"];

//RunInvisibleEnabled = [d boolForKey:@"run_invisible"];

//antiInvisibleEnabled = [d boolForKey:@"anti_invisible"];

//Vars.SpeedWhit = [d floatForKey:@"Ppp"];

//spedfloat = [d floatForKey:@"spedfloat"];

Vars.SpeedMultiplier = [d floatForKey:@"Vars.SpeedMultiplier"];

// Load Pluie Attack Settings
Vars.ShowEnablePluie = [d boolForKey:@"enable_pluie"];

if ([d objectForKey:@"pluie_height"]) 
    Vars.PluieHeight = [d floatForKey:@"pluie_height"];

//if ([d objectForKey:@"pluie_waiting"]) 
  //  Vars.PluieWaiting = [d floatForKey:@"pluie_waiting"];

if ([d objectForKey:@"pluie_height_drop"]) 
    Vars.PluieHeightDrop = [d floatForKey:@"pluie_height_drop"];

//if ([d objectForKey:@"pluie_waiting_drop"]) 
    //Vars.PluieWaitingDrop = [d floatForKey:@"pluie_waiting_drop"];

//Vars.LightningAttack = [d boolForKey:@"lightning_attack_enable"];
Vars.LightningUseMaxDistance = [d boolForKey:@"lightning_use_max_dist"];
Vars.LightningUseRadar = [d boolForKey:@"lightning_use_radar"];
//Vars.LightningAutoDisableOffsets = [d boolForKey:@"lightning_autodis_offsets"];

Vars.LightningUseSideOffset = [d boolForKey:@"lightning_use_side"];
if ([d objectForKey:@"lightning_side_dist"]) 
    Vars.LightningSideDistance = [d floatForKey:@"lightning_side_dist"];

Vars.LightningUseBehindOffset = [d boolForKey:@"lightning_use_behind"];
if ([d objectForKey:@"lightning_behind_dist"]) 
    Vars.LightningBehindDistance = [d floatForKey:@"lightning_behind_dist"];

if ([d objectForKey:@"lightning_height"]) 
    Vars.LightningHoverHeight = [d floatForKey:@"lightning_height"];

if ([d objectForKey:@"lightning_wait_timer"]) 
    //Vars.LightningWaitTimer = [d floatForKey:@"lightning_wait_timer"];

if ([d objectForKey:@"lightning_drop_speed"]) 
    //Vars.LightningDropSpeed = [d floatForKey:@"lightning_drop_speed"];

if ([d objectForKey:@"lightning_radar_radius"]) 
    Vars.LightningRadarRadius = [d floatForKey:@"lightning_radar_radius"];

if ([d objectForKey:@"lightning_radar_speed"]) 
    Vars.LightningRadarSpeed = [d floatForKey:@"lightning_radar_speed"];

if ([d objectForKey:@"underground_max_distance"]) 
    Vars.UndergroundUseDistance = [d boolForKey:@"underground_max_distance"];


Vars.ShowFlyxnx = [d boolForKey:@"show_Flyxnx"];



//show_makro

Vars.ShowMakro = [d boolForKey:@"show_makro"];

Vars.TeleportMarkDelay = [d floatForKey:@"MARK_delay"];

Vars.ShowUpflyButton = [d boolForKey:@"show_upfly"];

Vars.ShowTeleKillButton = [d boolForKey:@"show_telekill"];
Vars.TelekillDelay = [d floatForKey:@"tele_delay"];






Vars.TelekillDistanceOffset = [d floatForKey:@"tele_offset"];
Vars.TeleHeight = [d floatForKey:@"tele_height"];

Vars.flyNinja = [d floatForKey:@"NINJAFL"];

Vars.ShowUnderKillButton = [d boolForKey:@"show_underkill"];
//juflyYy = [d boolForKey:@"juflyYy"];
Vars.ShowARMButton = [d boolForKey:@"show_arm"];
//Vars.ShowFlyAultraButton = [d boolForKey:@"show_flya"];
Vars.ShowNinjaButton = [d boolForKey:@"show_ninja"];
//Vars.StreamerMode = [d boolForKey:@"stream_mode"];

Vars.ShowMap = [d boolForKey:@"show_Map"];

Vars.FlyGliderDelay = [d floatForKey:@"xx1"];

Vars.FlyAirSpeedY = [d floatForKey:@"xx2"];


//show_skylaunch

Vars.MultiTarget = [d boolForKey:@"auto_c"];

Vars.ShowSpeedTime = [d boolForKey:@"show_speedtime"];

//Vars.MultiTarget

Vars.ShowSkyLaunch = [d boolForKey:@"show_skylaunch"];


//Vars.SkyStartDelay = [d floatForKey:@"Sky_r"];


Vars.VitesFly = [d floatForKey:@"auto_flyvit"];


//Vars.RondOnTime = [d floatForKey:@"tele_onrond"];

// 🚀 TLY (TELEKILL SKY FLY) KEYS
Vars.ShowEnableTLY = [d boolForKey:@"enable_tly"];
Vars.TelMove = [d boolForKey:@"tel_move"];

if ([d objectForKey:@"height_tly_origin"]) 
    Vars.HeightTLYOrigin = [d floatForKey:@"height_tly_origin"];

if ([d objectForKey:@"height_tly"]) 
    Vars.HeightTLY = [d floatForKey:@"height_tly"];





//Vars.RondOnTime




Vars.ShowAutoCrossPatrol = [d boolForKey:@"auto_crosspatrol"];

if ([d objectForKey:@"auto_patrolvit"]) 
    Vars.VitesPatrol = [d floatForKey:@"auto_patrolvit"];

//ultra

//Vars.FlyUltraSpeed = [d floatForKey:@"ultra_speed"];

if ([d objectForKey:@"ULTRASPEED"]) 
    Vars.FlyUltraSpeed = [d floatForKey:@"ULTRASPEED"];

//Vars.FlyUltraDelay = [d floatForKey:@"ultra_timer"];


Vars.SkyRiseHeight = [d floatForKey:@"ultra_vit"];


//Vars.FlyUltraSpeed
Vars.ShowFlyUltra = [d boolForKey:@"ultra_bool"];


Vars.SkyLaunchEnabledByTele =[d
boolForKey:@"SkyLaunchEnabledByTele"];

Vars.ForceFly = [d boolForKey:@"forcefly_bool"];

AntiVars.AntiAimKill = [d boolForKey:@"AntiVars.AntiAimKill"];

if ([d objectForKey:@"forcefly_speedx"])
    Vars.GliderSpeedX = [d floatForKey:@"forcefly_speedx"];

if ([d objectForKey:@"forcefly_speedy"])
    Vars.GliderSpeedY = [d floatForKey:@"forcefly_speedy"];

Vars.CarHit = [d boolForKey:@"carhit_bool"];

if ([d objectForKey:@"carhit_speedx"])
    Vars.CarHitSpeedX = [d floatForKey:@"carhit_speedx"];

if ([d objectForKey:@"carhit_speedy"])
    Vars.CarHitSpeedY = [d floatForKey:@"carhit_speedy"];

if ([d objectForKey:@"carhit_time"])
    Vars.CarHitTime = [d floatForKey:@"carhit_time"];

//AimkillSendEnabled = [d boolForKey:@"aimkill_send"];
//SafeAimkillEnabled = [d boolForKey:@"safe_aimkill"];
//HitFlyOnKillEnabled = [d boolForKey:@"hitfly_onkill"];
//AimkillBodyEnabled = [d boolForKey:@"aimkill_body"];
//BodySilentAimEnabled = [d boolForKey:@"aimkill_body_silent"];
//AimkillFiringEnabled = [d boolForKey:@"aimkill_firing"];
//AimkillBrutalEnabled = [d boolForKey:@"aimkill_brutal"];
//AimkillSendAutoSwitchEnabled = [d boolForKey:@"aimkill_autoswitch"];
//AimkillSendCoverPullEnabled = [d boolForKey:@"aimkill_coverpull"];
//Aimkill360Enabled = [d boolForKey:@"aimkill_360"];
//AimkillEnabled = [d boolForKey:@"aimkill_v2"];
//NoBulletTracking = [d boolForKey:@"aimkill_nobullet"];
//hidedamage = [d boolForKey:@"hidedamage"];
//AimkillSendV2Enabled = [d boolForKey:@"aimkill_send_v2"];
//SafeAimkillV2Enabled = [d boolForKey:@"aimkill_safe_v2"];
//HitFlyOnKillV2Enabled = [d boolForKey:@"hitfly_v2"];
//AimkillV2SafePullEnabled = [d boolForKey:@"aimkill_v2_safe_pull"];
//spoofname = [d boolForKey:@"spoofname"];
autoexecute = [d boolForKey:@"autoexecute"];
//fastswitch_enabled = [d boolForKey:@"aimkill_fastswitch"];

Vars.TireSuperJump = [d boolForKey:@"tire_super_jump"];
if ([d objectForKey:@"tire_jump_speed"])
    Vars.TireJumpSpeed = [d floatForKey:@"tire_jump_speed"];

Vars.SAPJumpAlt = (int)[d integerForKey:@"sap_jump_alt"];
if ([d objectForKey:@"sap_jump_boost_speed"])
    Vars.SAPJumpBoostSpeed = [d floatForKey:@"sap_jump_boost_speed"];

Vars.ForceSkateboard = [d boolForKey:@"force_skateboard"];
if ([d objectForKey:@"skateboard_speed"])
    Vars.SkateboardSpeed = [d floatForKey:@"skateboard_speed"];
if ([d objectForKey:@"skateboard_jump_h"])
    Vars.SkateboardJumpH = [d floatForKey:@"skateboard_jump_h"];


Vars.ShowAimKill = [d boolForKey:@"Vars.move"];

Vars.ShowAimkillTestV2 = [d boolForKey:@"show_aimkilltestv2"];

Vars.DisableSpeedTimeWithTele = [d boolForKey:@"DisableSpeedTimeWithTele"]; 


Vars.ShowAutoTLY = [d boolForKey:@"auto_tly"];

if ([d objectForKey:@"auto_tlyvit"]) 
    Vars.VitesTLY = [d floatForKey:@"auto_tlyvit"];


Vars.ShowAutoTelekill = [d boolForKey:@"show_autotelekill"];

Vars.ShowTeleportMark = [d boolForKey:@"teleport_to_mark"];
Vars.ShowTeleportWheel = [d boolForKey:@"show_teleportwheel"];



Vars.TelekillWithFly = [d boolForKey:@"Fly_disa"];

//Vars.ShowAutoTelekill


//Vars.SkyDuration = [d floatForKey:@"Sky_t"];


Vars.SkyHeight = [d floatForKey:@"Sky_h"];


Vars.MapTargetHeight = [d floatForKey:@"Map_h"];

Vars.MapDelay = [d floatForKey:@"Map_t"];

//Vars.VitssRond



Vars.VitssRond = [d floatForKey:@"tele_vitrond"];





Vars.MapSpeed = [d floatForKey:@"Map_s"];


Vars.TeleportSide = [d boolForKey:@"TeleportSide"];

//Vars.ShowEnableRadarTLY




if ([d objectForKey:@"radar_radius"]) 
    Vars.RadarRadius = [d floatForKey:@"radar_radius"];

if ([d objectForKey:@"radar_sweep_speed"]) 
    Vars.RadarSweepSpeed = [d floatForKey:@"radar_sweep_speed"];


//Vars.ShowAutoFire = [d boolForKey:@"show_autofire"];



//Vars.VitssRond = [d floatForKey:@"tele_SpeedMultiplier"];






ShowSilentAim = [d boolForKey:@"show_silent"];
    
    self.mtkView.device = self.device;
    self.mtkView.delegate = self;
    self.mtkView.clearColor = MTLClearColorMake(0, 0, 0, 0);
    self.mtkView.backgroundColor = [UIColor colorWithRed:0 green:0 blue:0 alpha:0];
    self.mtkView.clipsToBounds = YES;

Sniffer_Init();

Hook(0x612F3AC , BLAGCMCGEJG1, old_BLAGCMCGEJG1); // DONE

Hook(0x8E238AC, Hook_get_isGrounded, O_get_isGrounded);//public bool get_isGrounded() { }

Hook(0x5B6F2F0, hook_get_IsGrounded, orig_get_IsGrounded);//public bool IsGrounded() { }

//Hook(oxo("0x4A90904"), _OnMiniGameNewPhaseStarted, OnMiniGameNewPhaseStarted);


Hook(oxo("0x257B394"), hook_UpdateLocalMark, orig_UpdateLocalMark);

// F void li fih kol l-Hook dyalek:
Hook(0x71CA8E0, hook_DispatchMsg, orig_DispatchMsg);
Hook(0x5F11350, hook_MatchGame_CanTakeDamage, orig_MatchGame_CanTakeDamage);

Hook(oxo("0x62E30D8"), _NeedUseNewRoundTransition, NeedUseNewRoundTransition);

// ===== HIDE DAMAGE (SHOW) + SILENT DAMAGE (OB55) =====
// damage text

Hook(0x5587788, hook_ShowDamage, orig_ShowDamage);                              // UIHudNameController.ShowDamage
Hook(0x5CF98E4, hook_get_ShowDamageNum, orig_get_ShowDamageNum);                // Player.get_ShowDamageNum
Hook(0x6A69644, hook_get_IsShowDamageInfo, orig_get_IsShowDamageInfo);          // Player_TrainingHumanTarget.get_IsShowDamageInfo
Hook(0x6A6ED5C, hook_get_IsShowDamageInfo_Stand, orig_get_IsShowDamageInfo_Stand); // Player_TrainingHumanTarget_Stand override


// aimkill fire path
Hook(0x5F12050, hook_MatchGame_CanFire, orig_MatchGame_CanFire); 

// ===== BLOCK SEND TO LOBBY (OB56) =====
Hook(0x5F0EAA0, hook_MatchGame_SendQuitRequest, orig_MatchGame_SendQuitRequest);
Hook(0x5F0F088, hook_MatchGame_RequestQuitMatch, orig_MatchGame_RequestQuitMatch);
Hook(0x5F0F650, hook_MatchGame_OnQuitMatchToLobby, orig_MatchGame_OnQuitMatchToLobby);
Hook(0x5F0ECC4, hook_MatchGame_SendQuitFakeBotRequest, orig_MatchGame_SendQuitFakeBotRequest);
Hook(0x5F0EDFC, hook_MatchGame_RoomSpectatorRequestQuitMatch, orig_MatchGame_RoomSpectatorRequestQuitMatch);
Hook(0x5F0F004, hook_MatchGame_FriendObserverRequestQuitMatch, orig_MatchGame_FriendObserverRequestQuitMatch);
Hook(0x573CB9C, hook_UINavigationUtil_ReturnToLobby, orig_UINavigationUtil_ReturnToLobby);

// ===== BLOCK LOBBY REQUESTS (OB56) =====
Hook(0x4A2EFF4, hook_UIModelLogin_RequestLobbyMessage, orig_UIModelLogin_RequestLobbyMessage);
Hook(0x4A2F8D4, hook_UIModelLogin_RequestLobbyMessageLater, orig_UIModelLogin_RequestLobbyMessageLater);
Hook(0x4A30FCC, hook_UIModelLogin_RequestLobbyMessageLater_iOS, orig_UIModelLogin_RequestLobbyMessageLater_iOS);
Hook(0x5852FBC, hook_EventLogger_SendLobbyPerformanceStats, orig_EventLogger_SendLobbyPerformanceStats);
Hook(0x4CF1FC0, hook_UIModelSeasonYear_RequestHeroicCntInLobby, orig_UIModelSeasonYear_RequestHeroicCntInLobby);
Hook(0x45A8244, hook_UGCPremium_RequestUGCPremiumInfoInLobby, orig_UGCPremium_RequestUGCPremiumInfoInLobby);

// ===== BLOCK FFANTI (anti-cheat) lobby messages — cmd=29 =====
Hook(0x16275DC, hook_ServiceConnectionManager_SendMessageToLobby, orig_ServiceConnectionManager_SendMessageToLobby);

// ===== BLOCK FFANTI on match/RUDP channel — msg 431/453 =====
Hook(0x71C54D8, hook_MatchGameClient_Send, orig_MatchGameClient_Send);

// ===== BLOCK INCOMING FFANTI (server->client anti-cheat commands) =====
Hook(0x15D0F40, hook_LobbyServiceConnectionHandler_OnMsgFFAnti, orig_LobbyServiceConnectionHandler_OnMsgFFAnti);

// ===== BLOCK FFANTI at connection level — catches ALL service-connection sends =====
Hook(0x1627CEC, hook_ServiceConnectionHandler_Send, orig_ServiceConnectionHandler_Send);

// ===== DODGY HOOKS — kill GGP/ACE reports at the source =====
Hook(0x21F970C, hook_DAPAGLLINEL_FILJLLNLBLD, orig_DAPAGLLINEL_FILJLLNLBLD);
Hook(0x210E0C4, hook_CLFIIKMGKHI_HFNKPKPCCHL, orig_CLFIIKMGKHI_HFNKPKPCCHL);

// ===== BLOCK FFANTI on chat channel =====
Hook(0x1629A60, hook_ServiceConnectionManager_SendMessageToChatChannel, orig_ServiceConnectionManager_SendMessageToChatChannel);

// ===== DODGY HOOKS 2 — choke AnoSDK/ACE native data upload path =====
Hook(0x21FBFB8, hook_DAPAGLLINEL_OLGMEEBBEHA, orig_DAPAGLLINEL_OLGMEEBBEHA);
Hook(0x21FC13C, hook_DAPAGLLINEL_BDOEDAEPPDD, orig_DAPAGLLINEL_BDOEDAEPPDD);
Hook(0x21FBB30, hook_DAPAGLLINEL_KDADKFNCPCD, orig_DAPAGLLINEL_KDADKFNCPCD);

Hook(OFF_Player_GetAimRotation,
              hook_Player_GetAimRotation,
              orig_Player_GetAimRotation);

    Hook(OFF_Player_GetAuxAimRotation,
              hook_Player_GetAuxAimRotation,
          orig_Player_GetAuxAimRotation);

    Hook(OFF_Player_GetCameraTrackableEntityAimRotation,
              hook_Player_GetCameraTrackableEntityAimRotation,
              orig_Player_GetCameraTrackableEntityAimRotation);




Hook(0x5B082F8, hook_IsInGBFootBallTransform, orig_IsInGBFootBallTransform);   // 0x5622E70
 Hook(0x5af5c5c, hook_IsInSkillTransform, orig_IsInSkillTransform); // 0x5613220 
 Hook(0x5B34370, hook_IsTransformSkillTakingEffect, orig_IsTransformSkillTakingEffect);  




//X11

Hook(oxo("0x5B6F2F0"), hook_IsGrounded,             orig_IsGrounded);
    // [OB56] Player::IsGroundedByRayCastHit no longer exists in OB56 - this hook has no target.
// Hook(oxo("0x5687124"), hook_IsGroundedByRayCastHit, orig_IsGroundedByRayCastHit);
    Hook(oxo("0x5B1C17C"), hook_GetInFallingState,      orig_GetInFallingState);
    Hook(oxo("0x5BB8A28"), hook_IsFalling,              orig_IsFalling);
    Hook(oxo("0x5B034B0"), hook_GetIsFallingHigh,       orig_GetIsFallingHigh);
    Hook(oxo("0x5BB8A94"), hook_GetIsFallingLand,       orig_GetIsFallingLand);
    Hook(oxo("0x5B20384"), hook_GetIsFastFalling,       orig_GetIsFastFalling);
    Hook(oxo("0x5BF9DC4"), hook_GetFallingGravity,      orig_GetFallingGravity);


// === Underground hooks ===
//Hook(OFF_Entity_get_Position, hook_Entity_get_Position, orig_Entity_get_Position);
//Hook(OFF_CamCtrl_LateUpdate,  hook_CamCtrl_LateUpdate,  orig_CamCtrl_LateUpdate);


// 0x564CC38
/*
Hook(OFF_RoomWorkshopMapPlayBannedNtf_ctor, hook_RoomWorkshopMapPlayBannedNtf_ctor, orig_RoomWorkshopMapPlayBannedNtf_ctor);

    // ✅ 2) IsReconnectRoom
    Hook(OFF_IsReconnectRoom_get, hook_IsReconnectRoom_get, orig_IsReconnectRoom_get);
    Hook(OFF_IsReconnectRoom_set, hook_IsReconnectRoom_set, orig_IsReconnectRoom_set);

    // ✅ 3) ClearReconnectRoomFlag
    Hook(OFF_ClearReconnectRoomFlag, hook_ClearReconnectRoomFlag, orig_ClearReconnectRoomFlag);

    // ✅ 4) DispatchCloseCustomRoomUI
    Hook(OFF_DispatchCloseCustomRoomUI, hook_DispatchCloseCustomRoomUI, orig_DispatchCloseCustomRoomUI);

    // ✅ 5) OnCustomRoomDismissed
    Hook(OFF_OnCustomRoomDismissed, hook_OnCustomRoomDismissed, orig_OnCustomRoomDismissed);

    // ✅ 6) UpdateRoomInfo / UpdateCurrentRoomInfo
    Hook(OFF_UpdateRoomInfo, hook_UpdateRoomInfo, orig_UpdateRoomInfo);
    Hook(OFF_UpdateCurrentRoomInfo, hook_UpdateCurrentRoomInfo, orig_UpdateCurrentRoomInfo);

    // ✅ 7) AntiAddiction
    Hook(OFF_UIModelAntiAddiction_IsAntiAddictionBannedForOffline, hook_IsAntiAddictionBannedForOffline, orig_IsAntiAddictionBannedForOffline);

    // ✅ 8) Mail Bind Blacklist
    Hook(OFF_CrossMapMatchmakingErrCode_Check, hook_CrossMapMatchmakingErrCode_Check, orig_CrossMapMatchmakingErrCode_Check);
*/                   

// MatchGame.CanFire

 //Hook(0x4A8F908, hook_IsTransformSkillTakingEffect, orig_IsTransformSkillTakingEffect);  

//0x4A8F908

//Hook(oxo("0x61B7678"), _IEOLHKGFMGN, IEOLHKGFMGN);




// ===== AIM KILL TAKE (OB55 iOS) =====
// الـ TAKE كيستعمل هاذ الجوج hooks اللي مزيانين تسجلوا فوت (نفس styled ديال NEWROUND):
//   0x5C23B54 SetStartDamage  → BLAGCMCGEJG1/old_BLAGCMCGEJG1  (NoBulletTract)  — سطر 1948
//   0x5AA2820 MatchGame.CanFire → hook_MatchGame_CanFire/orig  (يسمح بالفاير)   — سطر 1971
// (ماشي غادي نعاود نزودهم بجوج مرات — غير الدعوة "RunAimkillTakeLoop" تسجلات كل فريم)
// الـ 360 (GetAimRotation/GetCameraTrackableEntityAimRotation) مازال كيما قرتي — removed.

StaticInlineHookPatch(ENCRYPT("Frameworks/UnityFramework.framework/UnityFramework"),
ENCRYPTOFFSET("0x66D096C"),
ENCRYPTHEX("C0035FD6"));



}

- (void)createSpeedHookButton {
    if (hasSpeedHookBeenDrawn) return;

    UIWindow *mainWindow = [[UIApplication sharedApplication] keyWindow];

    CGFloat btnW = 80.0f;
    CGFloat btnH = 50.0f;

    NSUserDefaults *d = [NSUserDefaults standardUserDefaults];
    CGFloat x = [d objectForKey:kSpeedHookPosX] ? [d floatForKey:kSpeedHookPosX] : 170;
    CGFloat y = [d objectForKey:kSpeedHookPosY] ? [d floatForKey:kSpeedHookPosY] : 280;

    speedHookButton = [[UIButton alloc] initWithFrame:CGRectMake(x-40, y-30, 80, 60)];
    speedHookButton.backgroundColor = [UIColor clearColor];
    speedHookButton.layer.borderWidth = 0.0f;
    speedHookButton.alpha = 1.0f;

    // Drag
    [speedHookButton addTarget:self
                        action:@selector(buttonDragged:withEvent:)
              forControlEvents:UIControlEventTouchDragInside];

    // Long press
    UILongPressGestureRecognizer *longPress = [[UILongPressGestureRecognizer alloc]
                                                initWithTarget:self
                                                action:@selector(handleSpeedHookLongPress:)];
    longPress.minimumPressDuration = 0.5;
    [speedHookButton addGestureRecognizer:longPress];

    // TITLE
    UILabel *titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, btnW, 16)];
    titleLabel.text = @"FAST FIR";
    titleLabel.textColor = [UIColor colorWithRed:1.0f green:0.0f blue:0.0f alpha:1.0f]; // لون أخضر فاتح
    titleLabel.font = [UIFont fontWithName:@"CourierNewPS-BoldMT" size:11];
    titleLabel.textAlignment = NSTextAlignmentCenter;
    titleLabel.backgroundColor = [UIColor clearColor];
    [speedHookButton addSubview:titleLabel];

    // Switch
    speedHookSwitch = [[UISwitch alloc] initWithFrame:CGRectZero];
    speedHookSwitch.transform = CGAffineTransformMakeScale(1.0, 1.0);
    speedHookSwitch.onTintColor = [UIColor colorWithRed:1.0f green:0.0f blue:0.0f alpha:1.0f];
    speedHookSwitch.thumbTintColor = [UIColor whiteColor];

    speedHookSwitch.frame = CGRectMake(
        (btnW - speedHookSwitch.bounds.size.width) * 0.5f,
        18,
        speedHookSwitch.bounds.size.width,
        speedHookSwitch.bounds.size.height
    );

    [speedHookSwitch addTarget:self
                        action:@selector(speedHookSwitchChanged:)
              forControlEvents:UIControlEventValueChanged];

    // تعيين الحالة من NSUserDefaults
//    BOOL saved = [[NSUserDefaults standardUserDefaults] boolForKey:kSpeedHookEnabled];
//    [speedHookSwitch setOn:saved animated:NO];


    [speedHookButton addSubview:speedHookSwitch];

    [mainWindow addSubview:speedHookButton];
    [mainWindow bringSubviewToFront:speedHookButton];

    hasSpeedHookBeenDrawn = YES;
}

- (void)removeSpeedHookButton {
    if (speedHookButton) {
        [speedHookButton removeFromSuperview];
        speedHookButton = nil;
        speedHookSwitch = nil;
        hasSpeedHookBeenDrawn = NO;
    }
} 

- (void)speedHookSwitchChanged:(UISwitch *)sender {
    Vars.SpeedHook = sender.on;

    // حفظ الحالة في NSUserDefaults
    [[NSUserDefaults standardUserDefaults] setBool:sender.on forKey:kSpeedHookEnabled];
    [[NSUserDefaults standardUserDefaults] synchronize];

    // ✅ الكود ديال SpeedHook
    if (Vars.SpeedHook && !wasEnabled) {
        fastr = true;

        JRMemoryEngine engine = JRMemoryEngine(mach_task_self());
        AddrRange range = {0x100000000, 0x160000000};

        uint64_t search = 4397530849764387586;
        engine.JRScanMemory(range, &search, JR_Search_Type_ULong);

        auto results = engine.getAllResults();

        speedAddresses = results;
        speedAddressesFound = true;

        uint64_t modify = 4397530849720000000;
        for (size_t i = 0; i < results.size(); i++) {
            engine.JRWriteMemory((unsigned long long)(results[i]), &modify, JR_Search_Type_ULong);
        }

        wasEnabled = true;
        NSLog(@"✅ SpeedHook Enabled - Speed X100 Activated");
    }

    // 🔴 OFF (تطفي)
    if (!Vars.SpeedHook && wasEnabled) {
        fastr = false;

        [self deactivateSpeedX100];  // يرجع القيم الأصلية
        wasEnabled = false;
        NSLog(@"❌ SpeedHook Disabled - Speed Restored");
    }
}


- (void)handleSpeedHookLongPress:(UILongPressGestureRecognizer *)gesture {
    if (gesture.state == UIGestureRecognizerStateBegan) {
        [UIView animateWithDuration:0.3 animations:^{
            speedHookButton.alpha = (speedHookButton.alpha == 0.3f) ? 0.9f : 0.3f;
        }];
    }
}


- (void)createMakroButton {
    if (hasMakroBeenDrawn) return;

    UIWindow *mainWindow = [[UIApplication sharedApplication] keyWindow];

    CGFloat btnW = 80.0f;
    CGFloat btnH = 50.0f;

    NSUserDefaults *d = [NSUserDefaults standardUserDefaults];
    CGFloat x = [d objectForKey:kMakroPosX] ? [d floatForKey:kMakroPosX] : 480;
    CGFloat y = [d objectForKey:kMakroPosY] ? [d floatForKey:kMakroPosY] : 220;

    makroButton = [[UIButton alloc] initWithFrame:CGRectMake(x-40, y-30, 80, 60)];
    makroButton.backgroundColor = [UIColor clearColor];
    makroButton.layer.borderWidth = 0.0f;
    makroButton.alpha = 1.0f;

    // Drag
    [makroButton addTarget:self
                        action:@selector(buttonDragged:withEvent:)
              forControlEvents:UIControlEventTouchDragInside];

    // Long press
    UILongPressGestureRecognizer *longPress = [[UILongPressGestureRecognizer alloc]
                                                initWithTarget:self
                                                action:@selector(handleMakroLongPress:)];
    longPress.minimumPressDuration = 0.5;
    [makroButton addGestureRecognizer:longPress];

    // TITLE
    UILabel *titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, btnW, 16)];
    titleLabel.text = @"LAG V1";
    titleLabel.textColor = [UIColor colorWithRed:1.0f green:1.0f blue:0.0f alpha:1.0f];
    titleLabel.font = [UIFont fontWithName:@"CourierNewPS-BoldMT" size:11];
    titleLabel.textAlignment = NSTextAlignmentCenter;
    titleLabel.backgroundColor = [UIColor clearColor];
    [makroButton addSubview:titleLabel];

    // Switch
    makroSwitch = [[UISwitch alloc] initWithFrame:CGRectZero];
    makroSwitch.transform = CGAffineTransformMakeScale(1.0, 1.0);
    makroSwitch.onTintColor = [UIColor colorWithRed:1.0f green:1.0f blue:0.0f alpha:1.0f];
    makroSwitch.thumbTintColor = [UIColor whiteColor];

    makroSwitch.frame = CGRectMake(
        (btnW - makroSwitch.bounds.size.width) * 0.5f,
        18,
        makroSwitch.bounds.size.width,
        makroSwitch.bounds.size.height
    );

    [makroSwitch addTarget:self
                        action:@selector(makroSwitchChanged:)
              forControlEvents:UIControlEventValueChanged];

    // تعيين الحالة من NSUserDefaults
    BOOL saved = [[NSUserDefaults standardUserDefaults] boolForKey:kMakroEnabled];
    [makroSwitch setOn:saved animated:NO];
    Vars.EnableGhost = saved;

    [makroButton addSubview:makroSwitch];

    [mainWindow addSubview:makroButton];
    [mainWindow bringSubviewToFront:makroButton];

    hasMakroBeenDrawn = YES;
}

- (void)removeMakroButton {
    if (makroButton) {
        [makroButton removeFromSuperview];
        makroButton = nil;
        makroSwitch = nil;
        hasMakroBeenDrawn = NO;
    }
}


- (void)makroSwitchChanged:(UISwitch *)sender {
    Vars.EnableGhost = sender.on;  // ✅ تعيين قيمة المتغير

    // حفظ الحالة في NSUserDefaults
    [[NSUserDefaults standardUserDefaults] setBool:sender.on forKey:kMakroEnabled];
    [[NSUserDefaults standardUserDefaults] synchronize];

    if (sender.on) {
        // ✅ التفعيل
        

        NSLog(@"✅ MAKRO Enabled - Code Patched");
    } else {
        // ✅ التعطيل
        

        NSLog(@"❌ MAKRO Disabled - Code Unpatched");
    }
}

- (void)handleMakroLongPress:(UILongPressGestureRecognizer *)gesture {
    if (gesture.state == UIGestureRecognizerStateBegan) {
        [UIView animateWithDuration:0.3 animations:^{
            makroButton.alpha = (makroButton.alpha == 0.3f) ? 0.9f : 0.3f;
        }];
    }
}


- (void)createEnableTLYButton {
    if (hasEnableTLYBeenDrawn) return;

    UIWindow *mainWindow = [[UIApplication sharedApplication] keyWindow];

    CGFloat btnW = 80.0f;
    CGFloat btnH = 50.0f;

    NSUserDefaults *d = [NSUserDefaults standardUserDefaults];
    CGFloat x = [d objectForKey:kEnableTLYPosX] ? [d floatForKey:kEnableTLYPosX] : 200;
    CGFloat y = [d objectForKey:kEnableTLYPosY] ? [d floatForKey:kEnableTLYPosY] : 260;

    enableTLYButton = [[UIButton alloc] initWithFrame:CGRectMake(x-40, y-30, 80, 60)];
    enableTLYButton.backgroundColor = [UIColor clearColor];
    enableTLYButton.layer.borderWidth = 0.0f;
    enableTLYButton.alpha = 1.0f;

    // Drag
    [enableTLYButton addTarget:self
                        action:@selector(buttonDragged:withEvent:)
              forControlEvents:UIControlEventTouchDragInside];

    // Long press
    UILongPressGestureRecognizer *longPress = [[UILongPressGestureRecognizer alloc]
                                                initWithTarget:self
                                                action:@selector(handleEnableTLYLongPress:)];
    longPress.minimumPressDuration = 0.5;
    [enableTLYButton addGestureRecognizer:longPress];

    // TITLE
    UILabel *titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, btnW, 16)];
    titleLabel.text = @"TLY V1";
    titleLabel.textColor = [UIColor colorWithRed:0.6f green:0.0f blue:0.0f alpha:1.0f]; // أحمر غامق
    titleLabel.font = [UIFont fontWithName:@"CourierNewPS-BoldMT" size:11];
    titleLabel.textAlignment = NSTextAlignmentCenter;
    titleLabel.backgroundColor = [UIColor clearColor];
    [enableTLYButton addSubview:titleLabel];

    // Switch
    enableTLYSwitch = [[UISwitch alloc] initWithFrame:CGRectZero];
    enableTLYSwitch.transform = CGAffineTransformMakeScale(1.0, 1.0);
    enableTLYSwitch.onTintColor = [UIColor colorWithRed:0.6f green:0.0f blue:0.0f alpha:1.0f];
    enableTLYSwitch.thumbTintColor = [UIColor whiteColor];

    enableTLYSwitch.frame = CGRectMake(
        (btnW - enableTLYSwitch.bounds.size.width) * 0.5f,
        18,
        enableTLYSwitch.bounds.size.width,
        enableTLYSwitch.bounds.size.height
    );

    [enableTLYSwitch addTarget:self
                        action:@selector(enableTLYSwitchChanged:)
              forControlEvents:UIControlEventValueChanged];

    // تعيين الحالة من NSUserDefaults
    BOOL saved = [[NSUserDefaults standardUserDefaults] boolForKey:kEnableTLYEnabled];
    [enableTLYSwitch setOn:saved animated:NO];
    Vars.EnableTLY = saved;

    [enableTLYButton addSubview:enableTLYSwitch];

    [mainWindow addSubview:enableTLYButton];
    [mainWindow bringSubviewToFront:enableTLYButton];

    hasEnableTLYBeenDrawn = YES;
}

- (void)removeEnableTLYButton {
    if (enableTLYButton) {
        [enableTLYButton removeFromSuperview];
        enableTLYButton = nil;
        enableTLYSwitch = nil;
        hasEnableTLYBeenDrawn = NO;
    }
}
- (void)enableTLYSwitchChanged:(UISwitch *)sender {
    Vars.EnableTLY = sender.on;

    // حفظ الحالة في NSUserDefaults
    [[NSUserDefaults standardUserDefaults] setBool:sender.on forKey:kEnableTLYEnabled];
    [[NSUserDefaults standardUserDefaults] synchronize];

    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        if (sender.on) {
            NSLog(@"✅ EnableTLY Enabled");
            // هنا دير الكود ديال تفعيل EnableTLY
        } else {
            NSLog(@"❌ EnableTLY Disabled");
            // هنا دير الكود ديال تعطيل EnableTLY
        }
    });
}

- (void)handleEnableTLYLongPress:(UILongPressGestureRecognizer *)gesture {
    if (gesture.state == UIGestureRecognizerStateBegan) {
        [UIView animateWithDuration:0.3 animations:^{
            enableTLYButton.alpha = (enableTLYButton.alpha == 0.3f) ? 0.9f : 0.3f;
        }];
    }
}


- (void)createAutoTLYButton {
    if (hasAutoTLYBeenDrawn) return;

    UIWindow *mainWindow = [[UIApplication sharedApplication] keyWindow];

    CGFloat btnW = 80.0f;
    CGFloat btnH = 50.0f;

    NSUserDefaults *d = [NSUserDefaults standardUserDefaults];
    CGFloat x = [d objectForKey:kAutoTLYPosX] ? [d floatForKey:kAutoTLYPosX] : 200;
    CGFloat y = [d objectForKey:kAutoTLYPosY] ? [d floatForKey:kAutoTLYPosY] : 260;

    autoTLYButton = [[UIButton alloc] initWithFrame:CGRectMake(x-40, y-30, 80, 60)];
    autoTLYButton.backgroundColor = [UIColor clearColor];
    autoTLYButton.layer.borderWidth = 0.0f;
    autoTLYButton.alpha = 1.0f;

    // Drag
    [autoTLYButton addTarget:self
                        action:@selector(buttonDragged:withEvent:)
              forControlEvents:UIControlEventTouchDragInside];

    // Long press
    UILongPressGestureRecognizer *longPress = [[UILongPressGestureRecognizer alloc]
                                                initWithTarget:self
                                                action:@selector(handleAutoTLYLongPress:)];
    longPress.minimumPressDuration = 0.5;
    [autoTLYButton addGestureRecognizer:longPress];

    // TITLE
    UILabel *titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, btnW, 16)];
    titleLabel.text = @"AUTO TELE V1";
    titleLabel.textColor = [UIColor colorWithRed:0.0f green:0.6f blue:1.0f alpha:1.0f]; // أزرق فاتح
    titleLabel.font = [UIFont fontWithName:@"CourierNewPS-BoldMT" size:11];
    titleLabel.textAlignment = NSTextAlignmentCenter;
    titleLabel.backgroundColor = [UIColor clearColor];
    [autoTLYButton addSubview:titleLabel];

    // Switch
    autoTLYSwitch = [[UISwitch alloc] initWithFrame:CGRectZero];
    autoTLYSwitch.transform = CGAffineTransformMakeScale(1.0, 1.0);
    autoTLYSwitch.onTintColor = [UIColor colorWithRed:0.0f green:0.6f blue:1.0f alpha:1.0f];
    autoTLYSwitch.thumbTintColor = [UIColor whiteColor];

    autoTLYSwitch.frame = CGRectMake(
        (btnW - autoTLYSwitch.bounds.size.width) * 0.5f,
        18,
        autoTLYSwitch.bounds.size.width,
        autoTLYSwitch.bounds.size.height
    );

    [autoTLYSwitch addTarget:self
                        action:@selector(autoTLYSwitchChanged:)
              forControlEvents:UIControlEventValueChanged];

    // تعيين الحالة من NSUserDefaults
    BOOL saved = [[NSUserDefaults standardUserDefaults] boolForKey:kAutoTLYEnabled];
    [autoTLYSwitch setOn:saved animated:NO];
    Vars.AutoTLY = saved;

    [autoTLYButton addSubview:autoTLYSwitch];

    [mainWindow addSubview:autoTLYButton];
    [mainWindow bringSubviewToFront:autoTLYButton];

    hasAutoTLYBeenDrawn = YES;
}

- (void)removeAutoTLYButton {
    if (autoTLYButton) {
        [autoTLYButton removeFromSuperview];
        autoTLYButton = nil;
        autoTLYSwitch = nil;
        hasAutoTLYBeenDrawn = NO;
    }
}


- (void)autoTLYSwitchChanged:(UISwitch *)sender {
    Vars.AutoTLY = sender.on;

    // حفظ الحالة في NSUserDefaults
    [[NSUserDefaults standardUserDefaults] setBool:sender.on forKey:kAutoTLYEnabled];
    [[NSUserDefaults standardUserDefaults] synchronize];

    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        if (sender.on) {
            NSLog(@"✅ AutoTLY Enabled");
            // هنا دير الكود ديال تفعيل AutoTLY
        } else {
            NSLog(@"❌ AutoTLY Disabled");
            // هنا دير الكود ديال تعطيل AutoTLY
        }
    });
}

- (void)handleAutoTLYLongPress:(UILongPressGestureRecognizer *)gesture {
    if (gesture.state == UIGestureRecognizerStateBegan) {
        [UIView animateWithDuration:0.3 animations:^{
            autoTLYButton.alpha = (autoTLYButton.alpha == 0.3f) ? 0.9f : 0.3f;
        }];
    }
}



#pragma mark - ARM Button Methods

// دالة إنشاء زر ARM
- (void)createARMButton {
    if (hasARMBeenDrawn) return;

    UIWindow *mainWindow = [[UIApplication sharedApplication] keyWindow];
    CGFloat btnW = 80.0f;
    CGFloat btnH = 50.0f;
    CGRect screen = [UIScreen mainScreen].bounds;

    NSUserDefaults *d = [NSUserDefaults standardUserDefaults];
    CGFloat x = [d objectForKey:kArmPosX] ? [d floatForKey:kArmPosX] : 420;
    CGFloat y = [d objectForKey:kArmPosY] ? [d floatForKey:kArmPosY] : 220;

    armButton = [[UIButton alloc] initWithFrame:CGRectMake(x-40, y-30, 80, 60)];
    armButton.backgroundColor = [UIColor clearColor];
    armButton.layer.borderWidth = 0.0f;
    armButton.alpha = 1.0f;

    [armButton addTarget:self action:@selector(buttonDragged:withEvent:) forControlEvents:UIControlEventTouchDragInside];

    UILongPressGestureRecognizer *longPress = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(handleARMLongPress:)];
    longPress.minimumPressDuration = 0.5;
    [armButton addGestureRecognizer:longPress];

    UILabel *armTitleLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, btnW, 16)];
    armTitleLabel.text = @"AUTO WEAPON";
    armTitleLabel.textColor = [UIColor colorWithRed:0.0f green:0.6f blue:1.0f alpha:1.0f];
    armTitleLabel.font = [UIFont fontWithName:@"CourierNewPS-BoldMT" size:11];
    armTitleLabel.textAlignment = NSTextAlignmentCenter;
    armTitleLabel.backgroundColor = [UIColor clearColor];
    [armButton addSubview:armTitleLabel];

    armSwitch = [[UISwitch alloc] initWithFrame:CGRectZero];
    armSwitch.transform = CGAffineTransformMakeScale(1.0, 1.0);
    armSwitch.onTintColor = [UIColor colorWithRed:0.0f green:0.6f blue:1.0f alpha:1.0f];
    armSwitch.thumbTintColor = [UIColor whiteColor];
    armSwitch.frame = CGRectMake((btnW - armSwitch.bounds.size.width) * 0.5f, 18, armSwitch.bounds.size.width, armSwitch.bounds.size.height);

    // رجعناها ديما تبدأ OFF فاش تدخل للعبة كيفما بغيتي
    armEnabled = NO; 
    [armSwitch setOn:NO animated:NO];

    [armSwitch addTarget:self action:@selector(armSwitchChanged:) forControlEvents:UIControlEventValueChanged];
    [armButton addSubview:armSwitch];

    [mainWindow addSubview:armButton];
    [mainWindow bringSubviewToFront:armButton];
    hasARMBeenDrawn = YES;
}

// 3. هاد الدالة كتبقى كيفما هي (ماتقيسهاش)
- (void)removeARMButton {
    if (armButton) {
        [armButton removeFromSuperview];
        armButton = nil;
        armSwitch = nil;
        hasARMBeenDrawn = NO;
    }
}

// 4. 🌟 هادي هي الدالة الوحيدة لي بدّلنا باش تشغلهم بجوج وماتحفظش الـ State فاش تخرج!
- (void)armSwitchChanged:(UISwitch *)sender {
    armEnabled = sender.on;
    AutoDoubleAWM = sender.on; // كتشغل وتطفي الـ C++ Auto Switch مَعَاها فوراً
    
    [self executeARMFunction];
    
    UILabel *titleLabel = [armButton.subviews firstObject];
    if ([titleLabel isKindOfClass:[UILabel class]]) {
        titleLabel.text = sender.on ? @"AUTO WEAPON" : @"AUTO WEAPON";
    }
    
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        if (sender.on) {
            NSLog(@"✅ ARM & AutoDoubleAWM Enabled");
        } else {
            NSLog(@"❌ ARM & AutoDoubleAWM Disabled");
        }
    });
    
    // محيدين منها الأسطر ديال الحفظ القديمة (NSUserDefaults) باش ترجع FALSE دايماً فاش تخرج
}

// 5. هاد الدالة كتبقى كيفما هي (ماتقيسهاش)
- (void)handleARMLongPress:(UILongPressGestureRecognizer *)gesture {
    if (gesture.state == UIGestureRecognizerStateBegan) {
        [UIView animateWithDuration:0.3 animations:^{ 
            armButton.alpha = (armButton.alpha == 0.3f) ? 0.9f : 0.3f;
        }];
    }
}

- (void)createEnableRadarTLYButton {
    if (hasEnableRadarTLYBeenDrawn) return;

    UIWindow *mainWindow = [[UIApplication sharedApplication] keyWindow];

    CGFloat btnW = 80.0f;
    CGFloat btnH = 50.0f;

    NSUserDefaults *d = [NSUserDefaults standardUserDefaults];
    CGFloat x = [d objectForKey:kEnableRadarTLYPosX] ? [d floatForKey:kEnableRadarTLYPosX] : 200;
    CGFloat y = [d objectForKey:kEnableRadarTLYPosY] ? [d floatForKey:kEnableRadarTLYPosY] : 260;

    enableRadarTLYButton = [[UIButton alloc] initWithFrame:CGRectMake(x-40, y-30, 80, 60)];
    enableRadarTLYButton.backgroundColor = [UIColor clearColor];
    enableRadarTLYButton.layer.borderWidth = 0.0f;
    enableRadarTLYButton.alpha = 1.0f;

    // Drag
    [enableRadarTLYButton addTarget:self
                        action:@selector(buttonDragged:withEvent:)
              forControlEvents:UIControlEventTouchDragInside];

    // Long press
    UILongPressGestureRecognizer *longPress = [[UILongPressGestureRecognizer alloc]
                                                initWithTarget:self
                                                action:@selector(handleEnableRadarTLYLongPress:)];
    longPress.minimumPressDuration = 0.5;
    [enableRadarTLYButton addGestureRecognizer:longPress];

    // TITLE
    UILabel *titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, btnW, 16)];
    titleLabel.text = @"RDAR 360";
    titleLabel.textColor = [UIColor colorWithRed:0.0f green:0.6f blue:1.0f alpha:1.0f]; // أزرق فاتح
    titleLabel.font = [UIFont fontWithName:@"CourierNewPS-BoldMT" size:11];
    titleLabel.textAlignment = NSTextAlignmentCenter;
    titleLabel.backgroundColor = [UIColor clearColor];
    [enableRadarTLYButton addSubview:titleLabel];

    // Switch
    enableRadarTLYSwitch = [[UISwitch alloc] initWithFrame:CGRectZero];
    enableRadarTLYSwitch.transform = CGAffineTransformMakeScale(1.0, 1.0);
    enableRadarTLYSwitch.onTintColor = [UIColor colorWithRed:0.0f green:0.6f blue:1.0f alpha:1.0f];
    enableRadarTLYSwitch.thumbTintColor = [UIColor whiteColor];

    enableRadarTLYSwitch.frame = CGRectMake(
        (btnW - enableRadarTLYSwitch.bounds.size.width) * 0.5f,
        18,
        enableRadarTLYSwitch.bounds.size.width,
        enableRadarTLYSwitch.bounds.size.height
    );

    [enableRadarTLYSwitch addTarget:self
                        action:@selector(enableRadarTLYSwitchChanged:)
              forControlEvents:UIControlEventValueChanged];

    // تعيين الحالة من NSUserDefaults
    BOOL saved = [[NSUserDefaults standardUserDefaults] boolForKey:kEnableRadarTLYEnabled];
    [enableRadarTLYSwitch setOn:saved animated:NO];
    Vars.EnableRadarTLY = saved;

    [enableRadarTLYButton addSubview:enableRadarTLYSwitch];

    [mainWindow addSubview:enableRadarTLYButton];
    [mainWindow bringSubviewToFront:enableRadarTLYButton];

    hasEnableRadarTLYBeenDrawn = YES;
}

- (void)removeEnableRadarTLYButton {
    if (enableRadarTLYButton) {
        [enableRadarTLYButton removeFromSuperview];
        enableRadarTLYButton = nil;
        enableRadarTLYSwitch = nil;
        hasEnableRadarTLYBeenDrawn = NO;
    }
} 


- (void)enableRadarTLYSwitchChanged:(UISwitch *)sender {
    Vars.EnableRadarTLY = sender.on;

    // حفظ الحالة في NSUserDefaults
    [[NSUserDefaults standardUserDefaults] setBool:sender.on forKey:kEnableRadarTLYEnabled];
    [[NSUserDefaults standardUserDefaults] synchronize];

    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        if (sender.on) {
            NSLog(@"✅ EnableRadarTLY Enabled");
            // هنا دير الكود ديال تفعيل EnableRadarTLY
        } else {
            NSLog(@"❌ EnableRadarTLY Disabled");
            // هنا دير الكود ديال تعطيل EnableRadarTLY
        }
    });
}

- (void)handleEnableRadarTLYLongPress:(UILongPressGestureRecognizer *)gesture {
    if (gesture.state == UIGestureRecognizerStateBegan) {
        [UIView animateWithDuration:0.3 animations:^{
            enableRadarTLYButton.alpha = (enableRadarTLYButton.alpha == 0.3f) ? 0.9f : 0.3f;
        }];
    }
}


#pragma mark - FLY AULTRA Button Methods

// دالة إنشاء زر FLY AULTRA
- (void)createFlyAultraButton {
    if (hasFlyAultraBeenDrawn) return;

    UIWindow *mainWindow = [[UIApplication sharedApplication] keyWindow];

    // حجم الزر container (نظام telekill)
    CGFloat btnW = 80.0f;   // نفس الحجم
    CGFloat btnH = 50.0f;

    CGRect screen = [UIScreen mainScreen].bounds;

    // وسط الشاشة (نظام التمركز)
    CGFloat posX = (screen.size.width  * 0.5f) - (btnW * 0.5f);
    CGFloat posY = (screen.size.height * 0.5f) - (btnH * 0.5f);

    // إنشاء الزر بلا خلفية (نظام telekill)
   NSUserDefaults *d = [NSUserDefaults standardUserDefaults];

CGFloat x = [d objectForKey:kFlyAultraPosX] ? [d floatForKey:kFlyAultraPosX] : 440;
CGFloat y = [d objectForKey:kFlyAultraPosY] ? [d floatForKey:kFlyAultraPosY] : 250;

flyAultraButton = [[UIButton alloc] initWithFrame:CGRectMake(x-40, y-30, 80, 60)];

    flyAultraButton.backgroundColor = [UIColor clearColor];  // شفاف تماماً
    flyAultraButton.layer.borderWidth = 0.0f;  // بدون حدود
    flyAultraButton.alpha = 1.0f;  // غير شفاف

    // Drag (نفس الميثود)
    [flyAultraButton addTarget:self
                       action:@selector(buttonDragged:withEvent:)
             forControlEvents:UIControlEventTouchDragInside];

    // Long press (نظام telekill)
    UILongPressGestureRecognizer *longPress = [[UILongPressGestureRecognizer alloc]
        initWithTarget:self action:@selector(handleFlyAultraLongPress:)];
    longPress.minimumPressDuration = 0.5;
    [flyAultraButton addGestureRecognizer:longPress];

    // TITLE فوق السويتش (نظام telekill)
    UILabel *flyAultraTitleLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, btnW, 16)];
    flyAultraTitleLabel.text = @"FAST TIR"; // النص كامل
    flyAultraTitleLabel.textColor = [UIColor colorWithRed:0.0f green:0.6f blue:1.0f alpha:1.0f]; // نفس اللون الأزرق
    flyAultraTitleLabel.font = [UIFont fontWithName:@"CourierNewPS-BoldMT" size:11]; // نفس الخط
    flyAultraTitleLabel.textAlignment = NSTextAlignmentCenter;
    flyAultraTitleLabel.backgroundColor = [UIColor clearColor];
    [flyAultraButton addSubview:flyAultraTitleLabel];

    // Switch (نظام telekill)
    flyAultraSwitch = [[UISwitch alloc] initWithFrame:CGRectZero];
    flyAultraSwitch.transform = CGAffineTransformMakeScale(1.0, 1.0); // الحجم الطبيعي

    flyAultraSwitch.onTintColor = [UIColor colorWithRed:0.0f green:0.6f blue:1.0f alpha:1.0f]; // نفس اللون
    flyAultraSwitch.thumbTintColor = [UIColor whiteColor];

    // تمركز السويتش وسط الزر (نظام telekill)
    flyAultraSwitch.frame = CGRectMake(
        (btnW - flyAultraSwitch.bounds.size.width) * 0.5f,
        18,
        flyAultraSwitch.bounds.size.width,
        flyAultraSwitch.bounds.size.height
    );

    [flyAultraSwitch addTarget:self
                       action:@selector(flyAultraSwitchChanged:)
             forControlEvents:UIControlEventValueChanged];
    
    // تعيين الحالة بناءً على flyAultraEnabled
    [flyAultraSwitch setOn:flyAultraEnabled animated:NO];
    
    [flyAultraButton addSubview:flyAultraSwitch];
/*
    BOOL saved = [[NSUserDefaults standardUserDefaults] boolForKey:kFlyAultraEnabled];
[flyAultraSwitch setOn:saved animated:NO];
flyAultraEnabled = saved;
*/

    [mainWindow addSubview:flyAultraButton];
    [mainWindow bringSubviewToFront:flyAultraButton];

    hasFlyAultraBeenDrawn = YES;
}
// دالة إزالة زر FLY AULTRA
- (void)removeFlyAultraButton {
    if (flyAultraButton) {
        [flyAultraButton removeFromSuperview];
        flyAultraButton = nil;
        flyAultraSwitch = nil;
        hasFlyAultraBeenDrawn = NO;
    }
}

// معالج تغيير حالة سويتش FLY AULTRA
- (void)flyAultraSwitchChanged:(UISwitch *)sender {
    flyAultraEnabled = sender.on;

    // تنفيذ دالة FLY AULTRA
    [self executeFlyAultraFunction];
    
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        if (sender.on) {
            NSLog(@"✅ FLY AULTRA Enabled");
        } else {
            NSLog(@"❌ FLY AULTRA Disabled");
        }
    });

    [[NSUserDefaults standardUserDefaults] setBool:sender.on forKey:kFlyAultraEnabled];
[[NSUserDefaults standardUserDefaults] synchronize];

}

// معالج النقر الطويل لـ FLY AULTRA
- (void)handleFlyAultraLongPress:(UILongPressGestureRecognizer *)gesture {
    if (gesture.state == UIGestureRecognizerStateBegan) {
        [UIView animateWithDuration:0.3 animations:^{
            flyAultraButton.alpha = (flyAultraButton.alpha == 0.3f) ? 0.9f : 0.3f;
        }];
    }
}

- (void)createAimkillTestV2Button {
    if (hasAimkillTestV2BeenDrawn) return;

    UIWindow *mainWindow = [[UIApplication sharedApplication] keyWindow];

    CGFloat btnW = 80.0f;
    CGFloat btnH = 50.0f;

    NSUserDefaults *d = [NSUserDefaults standardUserDefaults];
    CGFloat x = [d objectForKey:kAimkillTestV2PosX] ? [d floatForKey:kAimkillTestV2PosX] : 200;
    CGFloat y = [d objectForKey:kAimkillTestV2PosY] ? [d floatForKey:kAimkillTestV2PosY] : 260;

    aimkillTestV2Button = [[UIButton alloc] initWithFrame:CGRectMake(x-40, y-30, 80, 60)];
    aimkillTestV2Button.backgroundColor = [UIColor clearColor];
    aimkillTestV2Button.layer.borderWidth = 0.0f;
    aimkillTestV2Button.alpha = 1.0f;

    // Drag
    [aimkillTestV2Button addTarget:self
                        action:@selector(buttonDragged:withEvent:)
              forControlEvents:UIControlEventTouchDragInside];

    // Long press
    UILongPressGestureRecognizer *longPress = [[UILongPressGestureRecognizer alloc]
                                                initWithTarget:self
                                                action:@selector(handleAimkillTestV2LongPress:)];
    longPress.minimumPressDuration = 0.5;
    [aimkillTestV2Button addGestureRecognizer:longPress];

    // TITLE
    UILabel *titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, btnW, 16)];
    titleLabel.text = @"AIMKILL 360";
    titleLabel.textColor = [UIColor colorWithRed:0.0f green:0.6f blue:1.0f alpha:1.0f]; // أزرق فاتح
    titleLabel.font = [UIFont fontWithName:@"CourierNewPS-BoldMT" size:11];
    titleLabel.textAlignment = NSTextAlignmentCenter;
    titleLabel.backgroundColor = [UIColor clearColor];
    [aimkillTestV2Button addSubview:titleLabel];

    // Switch
    aimkillTestV2Switch = [[UISwitch alloc] initWithFrame:CGRectZero];
    aimkillTestV2Switch.transform = CGAffineTransformMakeScale(1.0, 1.0);
    aimkillTestV2Switch.onTintColor = [UIColor colorWithRed:0.0f green:0.6f blue:1.0f alpha:1.0f];
    aimkillTestV2Switch.thumbTintColor = [UIColor whiteColor];

    aimkillTestV2Switch.frame = CGRectMake(
        (btnW - aimkillTestV2Switch.bounds.size.width) * 0.5f,
        18,
        aimkillTestV2Switch.bounds.size.width,
        aimkillTestV2Switch.bounds.size.height
    );

    [aimkillTestV2Switch addTarget:self
                        action:@selector(aimkillTestV2SwitchChanged:)
              forControlEvents:UIControlEventValueChanged];

    // تعيين الحالة من NSUserDefaults
    BOOL saved = [[NSUserDefaults standardUserDefaults] boolForKey:kAimkillTestV2Enabled];
    [aimkillTestV2Switch setOn:saved animated:NO];
    Vars.AimkillTestV2 = saved;

    [aimkillTestV2Button addSubview:aimkillTestV2Switch];

    [mainWindow addSubview:aimkillTestV2Button];
    [mainWindow bringSubviewToFront:aimkillTestV2Button];

    hasAimkillTestV2BeenDrawn = YES;
}

- (void)removeAimkillTestV2Button {
    if (aimkillTestV2Button) {
        [aimkillTestV2Button removeFromSuperview];
        aimkillTestV2Button = nil;
        aimkillTestV2Switch = nil;
        hasAimkillTestV2BeenDrawn = NO;
    }
}

- (void)aimkillTestV2SwitchChanged:(UISwitch *)sender {
    Vars.AimkillTestV2 = sender.on;

    // حفظ الحالة في NSUserDefaults
    [[NSUserDefaults standardUserDefaults] setBool:sender.on forKey:kAimkillTestV2Enabled];
    [[NSUserDefaults standardUserDefaults] synchronize];

    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        if (sender.on) {
            NSLog(@"✅ AimkillTestV2 Enabled");
            // هنا دير الكود ديال تفعيل AimkillTestV2
        } else {
            NSLog(@"❌ AimkillTestV2 Disabled");
            // هنا دير الكود ديال تعطيل AimkillTestV2
        }
    });
}

- (void)handleAimkillTestV2LongPress:(UILongPressGestureRecognizer *)gesture {
    if (gesture.state == UIGestureRecognizerStateBegan) {
        [UIView animateWithDuration:0.3 animations:^{
            aimkillTestV2Button.alpha = (aimkillTestV2Button.alpha == 0.3f) ? 0.9f : 0.3f;
        }];
    }
}

#pragma mark - Ghost Button Methods


- (void)createGhostButton {
    if (hasGhostBeenDrawn) return;

    UIWindow *mainWindow = [[UIApplication sharedApplication] keyWindow];

    CGFloat btnW = 80.0f;
    CGFloat btnH = 50.0f;

    NSUserDefaults *d = [NSUserDefaults standardUserDefaults];
    CGFloat x = [d objectForKey:kGhostPosX] ? [d floatForKey:kGhostPosX] : 50;
    CGFloat y = [d objectForKey:kGhostPosY] ? [d floatForKey:kGhostPosY] : 200;

    ghostButton = [[UIButton alloc] initWithFrame:CGRectMake(x-40, y-30, 80, 60)];
    ghostButton.backgroundColor = [UIColor colorWithRed:0.05f green:0.08f blue:0.12f alpha:0.85f];
    ghostButton.layer.borderWidth = 1.5f;
    ghostButton.layer.borderColor = [UIColor colorWithRed:0.15f green:0.75f blue:1.00f alpha:1.0f].CGColor;
    ghostButton.layer.cornerRadius = 10.0f;
    ghostButton.alpha = 1.0f;

    // Neon glow effect
    ghostButton.layer.shadowColor = [UIColor colorWithRed:0.15f green:0.75f blue:1.00f alpha:0.50f].CGColor;
    ghostButton.layer.shadowOffset = CGSizeZero;
    ghostButton.layer.shadowRadius = 8.0f;
    ghostButton.layer.shadowOpacity = 1.0f;

    // Drag
    [ghostButton addTarget:self
                    action:@selector(buttonDragged:withEvent:)
          forControlEvents:UIControlEventTouchDragInside];

    // Long press
    UILongPressGestureRecognizer *longPress = [[UILongPressGestureRecognizer alloc]
                                                initWithTarget:self
                                                action:@selector(handleGhostLongPress:)];
    longPress.minimumPressDuration = 0.5;
    [ghostButton addGestureRecognizer:longPress];

    // TITLE
    UILabel *titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, btnW, 16)];
    titleLabel.text = @"GHOST";
    titleLabel.textColor = [UIColor colorWithRed:0.0f green:0.75f blue:1.0f alpha:1.0f];
    titleLabel.font = [UIFont fontWithName:@"Arial Rounded MT Bold" size:11];
    titleLabel.textAlignment = NSTextAlignmentCenter;
    titleLabel.backgroundColor = [UIColor clearColor];
    [ghostButton addSubview:titleLabel];

    // Switch
    ghostSwitch = [[UISwitch alloc] initWithFrame:CGRectZero];
    ghostSwitch.transform = CGAffineTransformMakeScale(1.0, 1.0);
    ghostSwitch.onTintColor = [UIColor colorWithRed:0.15f green:0.75f blue:1.00f alpha:1.0f];
    ghostSwitch.thumbTintColor = [UIColor whiteColor];

    ghostSwitch.frame = CGRectMake(
        (btnW - ghostSwitch.bounds.size.width) * 0.5f,
        18,
        ghostSwitch.bounds.size.width,
        ghostSwitch.bounds.size.height
    );

    [ghostSwitch addTarget:self
                    action:@selector(ghostSwitchChanged:)
          forControlEvents:UIControlEventValueChanged];

    // Setting state from NSUserDefaults
    BOOL saved = [[NSUserDefaults standardUserDefaults] boolForKey:kGhostEnabled];
    [ghostSwitch setOn:saved animated:NO];
    Vars.EnableGhost = saved;
    func_ghost = saved;

    [ghostButton addSubview:ghostSwitch];

    [mainWindow addSubview:ghostButton];
    [mainWindow bringSubviewToFront:ghostButton];

    hasGhostBeenDrawn = YES;
}
- (void)removeGhostButton {
    if (ghostButton) {
        [ghostButton removeFromSuperview];
        ghostButton = nil;
        ghostSwitch = nil;
        hasGhostBeenDrawn = NO;

        func_ghost = false;
        Vars.EnableGhost = false;
       // [self reapplyAllHooks];
    }
}
- (void)ghostSwitchChanged:(UISwitch *)sender {
    Vars.EnableGhost = sender.on;
    func_ghost = sender.on;
      //  [self reapplyAllHooks];


    if (ghostSwitch) {
        ghostSwitch.on = sender.on;
    }

    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        if (sender.on) NSLog(@"✅ GHOST Enabled");
        else NSLog(@"❌ GHOST Disabled");
    });

    // حفظ الحالة
    [[NSUserDefaults standardUserDefaults] setBool:sender.on forKey:kGhostEnabled];
    [[NSUserDefaults standardUserDefaults] synchronize];
}
#pragma mark - TeleKill Button Methods

// دالة إنشاء زر TeleKill
- (void)createTeleKillButton {
    if (hasTeleKillBeenDrawn) return;

    UIWindow *mainWindow = [[UIApplication sharedApplication] keyWindow];

    // حجم الزر container (صغير)
    CGFloat btnW = 80.0f;   // زدنا شوية باش السويتش يسع
    CGFloat btnH = 50.0f;

    CGRect screen = [UIScreen mainScreen].bounds;

    // وسط الشاشة
    CGFloat posX = (screen.size.width  * 0.5f) - (btnW * 0.5f);
    CGFloat posY = (screen.size.height * 0.5f) - (btnH * 0.5f);

    // إنشاء الزر بلا خلفية
   NSUserDefaults *d = [NSUserDefaults standardUserDefaults];

CGFloat x = [d objectForKey:kTeleKillPosX] ? [d floatForKey:kTeleKillPosX] : 150;
CGFloat y = [d objectForKey:kTeleKillPosY] ? [d floatForKey:kTeleKillPosY] : 200;

teleKillButton = [[UIButton alloc] initWithFrame:CGRectMake(x-40, y-30, 80, 60)];

    teleKillButton.backgroundColor = [UIColor clearColor];
    teleKillButton.layer.borderWidth = 0.0f;
    teleKillButton.alpha = 1.0f;

    // Drag
    [teleKillButton addTarget:self
                      action:@selector(buttonDragged:withEvent:)
            forControlEvents:UIControlEventTouchDragInside];

    // Long press (اختياري)
    UILongPressGestureRecognizer *longPress = [[UILongPressGestureRecognizer alloc]
        initWithTarget:self action:@selector(handleTeleKillLongPress:)];
    longPress.minimumPressDuration = 0.5;
    [teleKillButton addGestureRecognizer:longPress];

    // TITLE فوق السويتش (تكمل الكلمة كاملة)
    UILabel *titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, btnW, 16)];
    titleLabel.text = @"TELEKILL"; // كامل
    titleLabel.textColor = [UIColor colorWithRed:0.0f green:0.6f blue:1.0f alpha:1.0f];
    titleLabel.font = [UIFont fontWithName:@"CourierNewPS-BoldMT" size:11];
    titleLabel.textAlignment = NSTextAlignmentCenter;
    titleLabel.backgroundColor = [UIColor clearColor];
    [teleKillButton addSubview:titleLabel];

    // Switch أكبر شوي (Tool + Width)
    teleKillSwitch = [[UISwitch alloc] initWithFrame:CGRectZero];
    teleKillSwitch.transform = CGAffineTransformMakeScale(1.0, 1.0); // الحجم الطبيعي

    teleKillSwitch.onTintColor = [UIColor colorWithRed:0.0f green:0.6f blue:1.0f alpha:1.0f];
    teleKillSwitch.thumbTintColor = [UIColor whiteColor];

    // تمركز السويتش وسط الزر
    teleKillSwitch.frame = CGRectMake(
        (btnW - teleKillSwitch.bounds.size.width) * 0.5f,
        18,
        teleKillSwitch.bounds.size.width,
        teleKillSwitch.bounds.size.height
    );

    // Set initial state
    [teleKillSwitch setOn:Vars.Telekill animated:NO];

    [teleKillSwitch addTarget:self
                       action:@selector(teleKillSwitchChanged:)
             forControlEvents:UIControlEventValueChanged];

    [teleKillButton addSubview:teleKillSwitch];

    BOOL saved = [[NSUserDefaults standardUserDefaults] boolForKey:kTeleKillEnabled];
[teleKillSwitch setOn:saved animated:NO];
Vars.Telekill = saved;


    // أضف الزر للشاشة
    [mainWindow addSubview:teleKillButton];
    [mainWindow bringSubviewToFront:teleKillButton];

    hasTeleKillBeenDrawn = YES;
}
// دالة إزالة زر TeleKill
- (void)removeTeleKillButton {
    if (teleKillButton) {
        [teleKillButton removeFromSuperview];
        teleKillButton = nil;
        teleKillSwitch = nil;
        hasTeleKillBeenDrawn = NO;
    }
}

// معالج تغيير حالة سويتش TeleKill
- (void)teleKillSwitchChanged:(UISwitch *)sender {
    Vars.Telekill = sender.on;
    
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        if (sender.on) {
            NSLog(@"TeleKill Function Enabled");
        } else {
            NSLog(@"TeleKill Function Disabled");
        }
    });

    [[NSUserDefaults standardUserDefaults] setBool:sender.on forKey:kTeleKillEnabled];
[[NSUserDefaults standardUserDefaults] synchronize];

}


- (void)createAutoCrossPatrolButton {
    if (hasAutoCrossPatrolBeenDrawn) return;

    UIWindow *mainWindow = [[UIApplication sharedApplication] keyWindow];

    CGFloat btnW = 80.0f;
    CGFloat btnH = 50.0f;

    NSUserDefaults *d = [NSUserDefaults standardUserDefaults];
    CGFloat x = [d objectForKey:kAutoCrossPatrolPosX] ? [d floatForKey:kAutoCrossPatrolPosX] : 200;
    CGFloat y = [d objectForKey:kAutoCrossPatrolPosY] ? [d floatForKey:kAutoCrossPatrolPosY] : 260;

    autoCrossPatrolButton = [[UIButton alloc] initWithFrame:CGRectMake(x-40, y-30, 80, 60)];
    autoCrossPatrolButton.backgroundColor = [UIColor clearColor];
    autoCrossPatrolButton.layer.borderWidth = 0.0f;
    autoCrossPatrolButton.alpha = 1.0f;

    // Drag
    [autoCrossPatrolButton addTarget:self
                        action:@selector(buttonDragged:withEvent:)
              forControlEvents:UIControlEventTouchDragInside];

    // Long press
    UILongPressGestureRecognizer *longPress = [[UILongPressGestureRecognizer alloc]
                                                initWithTarget:self
                                                action:@selector(handleAutoCrossPatrolLongPress:)];
    longPress.minimumPressDuration = 0.5;
    [autoCrossPatrolButton addGestureRecognizer:longPress];

    // TITLE
    UILabel *titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, btnW, 16)];
    titleLabel.text = @"AUTO MARK V1";
    titleLabel.textColor = [UIColor colorWithRed:0.0f green:0.6f blue:1.0f alpha:1.0f]; // أزرق فاتح
    titleLabel.font = [UIFont fontWithName:@"CourierNewPS-BoldMT" size:11];
    titleLabel.textAlignment = NSTextAlignmentCenter;
    titleLabel.backgroundColor = [UIColor clearColor];
    [autoCrossPatrolButton addSubview:titleLabel];

    // Switch
    autoCrossPatrolSwitch = [[UISwitch alloc] initWithFrame:CGRectZero];
    autoCrossPatrolSwitch.transform = CGAffineTransformMakeScale(1.0, 1.0);
    autoCrossPatrolSwitch.onTintColor = [UIColor colorWithRed:0.0f green:0.6f blue:1.0f alpha:1.0f];
    autoCrossPatrolSwitch.thumbTintColor = [UIColor whiteColor];

    autoCrossPatrolSwitch.frame = CGRectMake(
        (btnW - autoCrossPatrolSwitch.bounds.size.width) * 0.5f,
        18,
        autoCrossPatrolSwitch.bounds.size.width,
        autoCrossPatrolSwitch.bounds.size.height
    );

    [autoCrossPatrolSwitch addTarget:self
                        action:@selector(autoCrossPatrolSwitchChanged:)
              forControlEvents:UIControlEventValueChanged];

    // تعيين الحالة من NSUserDefaults
    BOOL saved = [[NSUserDefaults standardUserDefaults] boolForKey:kAutoCrossPatrolEnabled];
    [autoCrossPatrolSwitch setOn:saved animated:NO];
    Vars.AutoCrossPatrol = saved;

    [autoCrossPatrolButton addSubview:autoCrossPatrolSwitch];

    [mainWindow addSubview:autoCrossPatrolButton];
    [mainWindow bringSubviewToFront:autoCrossPatrolButton];

    hasAutoCrossPatrolBeenDrawn = YES;
}



- (void)removeAutoCrossPatrolButton {
    if (autoCrossPatrolButton) {
        [autoCrossPatrolButton removeFromSuperview];
        autoCrossPatrolButton = nil;
        autoCrossPatrolSwitch = nil;
        hasAutoCrossPatrolBeenDrawn = NO;
    }
}

- (void)autoCrossPatrolSwitchChanged:(UISwitch *)sender {
    Vars.AutoCrossPatrol = sender.on;

    // حفظ الحالة في NSUserDefaults
    [[NSUserDefaults standardUserDefaults] setBool:sender.on forKey:kAutoCrossPatrolEnabled];
    [[NSUserDefaults standardUserDefaults] synchronize];

    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        if (sender.on) {
            NSLog(@"✅ AutoCrossPatrol Enabled");
            // هنا دير الكود ديال تفعيل AutoCrossPatrol
        } else {
            NSLog(@"❌ AutoCrossPatrol Disabled");
            // هنا دير الكود ديال تعطيل AutoCrossPatrol
        }
    });
}



- (void)handleAutoCrossPatrolLongPress:(UILongPressGestureRecognizer *)gesture {
    if (gesture.state == UIGestureRecognizerStateBegan) {
        [UIView animateWithDuration:0.3 animations:^{
            autoCrossPatrolButton.alpha = (autoCrossPatrolButton.alpha == 0.3f) ? 0.9f : 0.3f;
        }];
    }
}


#pragma mark - UnderKill Button Methods

// دالة إنشاء زر UnderKill

- (void)createUnderKillButton {
    if (hasUnderKillBeenDrawn) return;

    UIWindow *mainWindow = [[UIApplication sharedApplication] keyWindow];

    // حجم الزر container (نظام telekill)
    CGFloat btnW = 80.0f;   // نفس الحجم
    CGFloat btnH = 50.0f;

    CGRect screen = [UIScreen mainScreen].bounds;

    // وسط الشاشة (نظام التمركز)
    CGFloat posX = (screen.size.width  * 0.5f) - (btnW * 0.5f);
    CGFloat posY = (screen.size.height * 0.5f) - (btnH * 0.5f);

    // إنشاء الزر بلا خلفية (نظام telekill)
    NSUserDefaults *d = [NSUserDefaults standardUserDefaults];

CGFloat x = [d objectForKey:kUnderKillPosX] ? [d floatForKey:kUnderKillPosX] : 400;
CGFloat y = [d objectForKey:kUnderKillPosY] ? [d floatForKey:kUnderKillPosY] : 200;

underKillButton = [[UIButton alloc] initWithFrame:CGRectMake(x-40, y-30, 80, 60)];

    underKillButton.backgroundColor = [UIColor clearColor];  // شفاف تماماً
    underKillButton.layer.borderWidth = 0.0f;  // بدون حدود
    underKillButton.alpha = 1.0f;  // غير شفاف

    // Drag (نفس الميثود)
    [underKillButton addTarget:self
                       action:@selector(buttonDragged:withEvent:)
             forControlEvents:UIControlEventTouchDragInside];

    // Long press (نظام telekill)
    UILongPressGestureRecognizer *longPress = [[UILongPressGestureRecognizer alloc]
        initWithTarget:self action:@selector(handleUnderKillLongPress:)];
    longPress.minimumPressDuration = 0.5;
    [underKillButton addGestureRecognizer:longPress];

    // TITLE فوق السويتش (نظام telekill)
    UILabel *underKillTitleLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, btnW, 16)];
    underKillTitleLabel.text = @"UNDERKILL"; // النص كامل
    underKillTitleLabel.textColor = [UIColor colorWithRed:0.0f green:0.6f blue:1.0f alpha:1.0f]; // نفس اللون الأزرق
    underKillTitleLabel.font = [UIFont fontWithName:@"CourierNewPS-BoldMT" size:11]; // نفس الخط
    underKillTitleLabel.textAlignment = NSTextAlignmentCenter;
    underKillTitleLabel.backgroundColor = [UIColor clearColor];
    [underKillButton addSubview:underKillTitleLabel];

    // Switch (نظام telekill)
    underKillSwitch = [[UISwitch alloc] initWithFrame:CGRectZero];
    underKillSwitch.transform = CGAffineTransformMakeScale(1.0, 1.0); // الحجم الطبيعي

    underKillSwitch.onTintColor = [UIColor colorWithRed:0.0f green:0.6f blue:1.0f alpha:1.0f]; // نفس اللون
    underKillSwitch.thumbTintColor = [UIColor whiteColor];

    // تمركز السويتش وسط الزر (نظام telekill)
    underKillSwitch.frame = CGRectMake(
        (btnW - underKillSwitch.bounds.size.width) * 0.5f,
        18,
        underKillSwitch.bounds.size.width,
        underKillSwitch.bounds.size.height
    );

    [underKillSwitch addTarget:self
                       action:@selector(underKillSwitchChanged:)
             forControlEvents:UIControlEventValueChanged];

    [underKillButton addSubview:underKillSwitch];

    BOOL saved = [[NSUserDefaults standardUserDefaults] boolForKey:kUnderKillEnabled];
[underKillSwitch setOn:saved animated:NO];
Vars.Underground = saved;


    [mainWindow addSubview:underKillButton];
    [mainWindow bringSubviewToFront:underKillButton];

    hasUnderKillBeenDrawn = YES;
}
// دالة إزالة زر UnderKill
- (void)removeUnderKillButton {
    if (underKillButton) {
        [underKillButton removeFromSuperview];
        underKillButton = nil;
        underKillSwitch = nil;
        hasUnderKillBeenDrawn = NO;
        
        // إيقاف الوظيفة إذا كانت شغالة
        Vars.Underground = false;
    }
}

// معالج تغيير حالة سويتش UnderKill
- (void)underKillSwitchChanged:(UISwitch *)sender {
    Vars.Underground = sender.on;  // تعيين متغير Underground

    // حفظ الحالة في NSUserDefaults
    [[NSUserDefaults standardUserDefaults] setBool:sender.on forKey:kUnderKillEnabled];
    [[NSUserDefaults standardUserDefaults] synchronize];

    if (sender.on) {
        // ✅ التفعيل: تطبيق التصحيح (Code Patch)
         

        NSLog(@"✅ UNDERKILL Enabled - Code Patched");
    } else {
        // ❌ التعطيل: إلغاء التصحيح
        

        NSLog(@"❌ UNDERKILL Disabled - Code Unpatched");
    }
}

#pragma mark - AI Button Methods

// دالة إنشاء زر AI
- (void)createAIButton {
    if (hasAIBeenDrawn) return;

    UIWindow *mainWindow = [[UIApplication sharedApplication] keyWindow];

    // حجم الزر container (نظام telekill)
    CGFloat btnW = 80.0f;   // نفس الحجم
    CGFloat btnH = 50.0f;

    CGRect screen = [UIScreen mainScreen].bounds;

    // وسط الشاشة (نظام التمركز)
    CGFloat posX = (screen.size.width  * 0.5f) - (btnW * 0.5f);
    CGFloat posY = (screen.size.height * 0.5f) - (btnH * 0.5f);

    // إنشاء الزر بلا خلفية (نظام telekill)
    NSUserDefaults *d = [NSUserDefaults standardUserDefaults];

CGFloat x = [d objectForKey:kAiPosX] ? [d floatForKey:kAiPosX] : 350;
CGFloat y = [d objectForKey:kAiPosY] ? [d floatForKey:kAiPosY] : 200;

aiButton = [[UIButton alloc] initWithFrame:CGRectMake(x-40, y-30, 80, 60)];

    aiButton.backgroundColor = [UIColor clearColor];  // شفاف تماماً
    aiButton.layer.borderWidth = 0.0f;  // بدون حدود
    aiButton.alpha = 1.0f;  // غير شفاف

    // Drag (نفس الميثود)
    [aiButton addTarget:self
                action:@selector(buttonDragged:withEvent:)
      forControlEvents:UIControlEventTouchDragInside];

    // Long press (نظام telekill)
    UILongPressGestureRecognizer *longPress = [[UILongPressGestureRecognizer alloc]
        initWithTarget:self action:@selector(handleAILongPress:)];
    longPress.minimumPressDuration = 0.5;
    [aiButton addGestureRecognizer:longPress];

    // TITLE فوق السويتش (نظام telekill)
    UILabel *aiTitleLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, btnW, 16)];
    aiTitleLabel.text = @"AI"; // النص
    aiTitleLabel.textColor = [UIColor colorWithRed:0.0f green:0.6f blue:1.0f alpha:1.0f]; // نفس اللون الأزرق
    aiTitleLabel.font = [UIFont fontWithName:@"CourierNewPS-BoldMT" size:11]; // نفس الخط
    aiTitleLabel.textAlignment = NSTextAlignmentCenter;
    aiTitleLabel.backgroundColor = [UIColor clearColor];
    [aiButton addSubview:aiTitleLabel];

    // Switch (نظام telekill)
    aiSwitch = [[UISwitch alloc] initWithFrame:CGRectZero];
    aiSwitch.transform = CGAffineTransformMakeScale(1.0, 1.0); // الحجم الطبيعي

    aiSwitch.onTintColor = [UIColor colorWithRed:0.0f green:0.6f blue:1.0f alpha:1.0f]; // نفس اللون
    aiSwitch.thumbTintColor = [UIColor whiteColor];

    // تمركز السويتش وسط الزر (نظام telekill)
    aiSwitch.frame = CGRectMake(
        (btnW - aiSwitch.bounds.size.width) * 0.5f,
        18,
        aiSwitch.bounds.size.width,
        aiSwitch.bounds.size.height
    );

    [aiSwitch addTarget:self
                action:@selector(aiSwitchChanged:)
      forControlEvents:UIControlEventValueChanged];

    [aiButton addSubview:aiSwitch];

    BOOL saved = [[NSUserDefaults standardUserDefaults] boolForKey:kAiEnabled];
[aiSwitch setOn:saved animated:NO];
Vars.AITelekill = saved;


    [mainWindow addSubview:aiButton];
    [mainWindow bringSubviewToFront:aiButton];

    hasAIBeenDrawn = YES;
}

// دالة إزالة زر AI
- (void)removeAIButton {
    if (aiButton) {
        [aiButton removeFromSuperview];
        aiButton = nil;
        aiSwitch = nil;
        hasAIBeenDrawn = NO;
        
        // إيقاف الوظيفة إذا كانت شغالة
        Vars.AITelekill = false;
    }
}

// معالج تغيير حالة سويتش AI
- (void)aiSwitchChanged:(UISwitch *)sender {
    Vars.AITelekill = sender.on;
    
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        if (sender.on) {
            NSLog(@"✅ AI TELEKILL Enabled");
        } else {
            NSLog(@"❌ AI TELEKILL Disabled");
        }
    });

    [[NSUserDefaults standardUserDefaults] setBool:sender.on forKey:kAiEnabled];
[[NSUserDefaults standardUserDefaults] synchronize];

}

#pragma mark - fly Button Methods

// دالة إنشاء زر FLY
- (void)createflyButton {
    if (hasflyBeenDrawn) return;

    UIWindow *mainWindow = [[UIApplication sharedApplication] keyWindow];

    // حجم الزر container (نظام telekill)
    CGFloat btnW = 80.0f;   // نفس الحجم
    CGFloat btnH = 50.0f;

    CGRect screen = [UIScreen mainScreen].bounds;

    // وسط الشاشة (نظام التمركز)
    CGFloat posX = (screen.size.width  * 0.5f) - (btnW * 0.5f);
    CGFloat posY = (screen.size.height * 0.5f) - (btnH * 0.5f);

    // إنشاء الزر بلا خلفية (نظام telekill)
   NSUserDefaults *d = [NSUserDefaults standardUserDefaults];

CGFloat x = [d objectForKey:kFlyPosX] ? [d floatForKey:kFlyPosX] : 460;
CGFloat y = [d objectForKey:kFlyPosY] ? [d floatForKey:kFlyPosY] : 250;

flyButton = [[UIButton alloc] initWithFrame:CGRectMake(x-40, y-30, 80, 60)];

    flyButton.backgroundColor = [UIColor clearColor];  // شفاف تماماً
    flyButton.layer.borderWidth = 0.0f;  // بدون حدود
    flyButton.alpha = 1.0f;  // غير شفاف

    // Drag (نفس الميثود)
    [flyButton addTarget:self
                 action:@selector(buttonDragged:withEvent:)
       forControlEvents:UIControlEventTouchDragInside];

    // Long press (نظام telekill)
    UILongPressGestureRecognizer *longPress = [[UILongPressGestureRecognizer alloc]
        initWithTarget:self action:@selector(handleflyLongPress:)];
    longPress.minimumPressDuration = 0.5;
    [flyButton addGestureRecognizer:longPress];

    // TITLE فوق السويتش (نظام telekill)
    UILabel *flyTitleLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, btnW, 16)];
    flyTitleLabel.text = @"FLY"; // حروف كبيرة متسقة مع باقي الأزرار
    flyTitleLabel.textColor = [UIColor colorWithRed:0.0f green:0.6f blue:1.0f alpha:1.0f]; // نفس اللون الأزرق
    flyTitleLabel.font = [UIFont fontWithName:@"CourierNewPS-BoldMT" size:11]; // نفس الخط
    flyTitleLabel.textAlignment = NSTextAlignmentCenter;
    flyTitleLabel.backgroundColor = [UIColor clearColor];
    [flyButton addSubview:flyTitleLabel];

    // Switch (نظام telekill)
    flySwitch = [[UISwitch alloc] initWithFrame:CGRectZero];
    flySwitch.transform = CGAffineTransformMakeScale(1.0, 1.0); // الحجم الطبيعي

    flySwitch.onTintColor = [UIColor colorWithRed:0.0f green:0.6f blue:1.0f alpha:1.0f]; // نفس اللون
    flySwitch.thumbTintColor = [UIColor whiteColor];

    // تمركز السويتش وسط الزر (نظام telekill)
    flySwitch.frame = CGRectMake(
        (btnW - flySwitch.bounds.size.width) * 0.5f,
        18,
        flySwitch.bounds.size.width,
        flySwitch.bounds.size.height
    );

    [flySwitch addTarget:self
                 action:@selector(flySwitchChanged:)
       forControlEvents:UIControlEventValueChanged];

    [flyButton addSubview:flySwitch];

    BOOL saved = [[NSUserDefaults standardUserDefaults] boolForKey:kFlyEnabled];
[flySwitch setOn:saved animated:NO];
Vars.fly = saved;
 

    [mainWindow addSubview:flyButton];
    [mainWindow bringSubviewToFront:flyButton];

    hasflyBeenDrawn = YES;
}
// دالة إزالة زر FLY
- (void)removeflyButton {
    if (flyButton) {
        [flyButton removeFromSuperview];
        flyButton = nil;
        flySwitch = nil;
        hasflyBeenDrawn = NO;
        
        // إيقاف الوظيفة إذا كانت شغالة
        Vars.fly = false;
    }
}

// معالج تغيير حالة سويتش FLY
- (void)flySwitchChanged:(UISwitch *)sender {
    Vars.fly = sender.on;
    
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        if (sender.on) {
            NSLog(@"✅ FLY Enabled");
        } else {
            NSLog(@"❌ FLY Disabled");
        }
    });

    [[NSUserDefaults standardUserDefaults] setBool:sender.on forKey:kFlyEnabled];
[[NSUserDefaults standardUserDefaults] synchronize];

}

#pragma mark - NINJA Button Methods

// دالة إنشاء زر NINJA
- (void)createNinjaButton {
    if (hasNinjaBeenDrawn) return;

    UIWindow *mainWindow = [[UIApplication sharedApplication] keyWindow];

    // حجم الزر container (نظام telekill)
    CGFloat btnW = 80.0f;   // نفس الحجم
    CGFloat btnH = 50.0f;

    CGRect screen = [UIScreen mainScreen].bounds;

    // وسط الشاشة (نظام التمركز)
    CGFloat posX = (screen.size.width  * 0.5f) - (btnW * 0.5f);
    CGFloat posY = (screen.size.height * 0.5f) - (btnH * 0.5f);

    // إنشاء الزر بلا خلفية (نظام telekill)
    NSUserDefaults *d = [NSUserDefaults standardUserDefaults];

CGFloat x = [d objectForKey:kNinjaPosX] ? [d floatForKey:kNinjaPosX] : 250;
CGFloat y = [d objectForKey:kNinjaPosY] ? [d floatForKey:kNinjaPosY] : 200;

ninjaButton = [[UIButton alloc] initWithFrame:CGRectMake(x-40, y-30, 80, 60)];

    ninjaButton.backgroundColor = [UIColor clearColor];  // شفاف تماماً
    ninjaButton.layer.borderWidth = 0.0f;  // بدون حدود
    ninjaButton.alpha = 1.0f;  // غير شفاف

    // Drag (نفس الميثود)
    [ninjaButton addTarget:self
                   action:@selector(buttonDragged:withEvent:)
         forControlEvents:UIControlEventTouchDragInside];

    // Long press (نظام telekill)
    UILongPressGestureRecognizer *longPress = [[UILongPressGestureRecognizer alloc]
        initWithTarget:self action:@selector(handleNinjaLongPress:)];
    longPress.minimumPressDuration = 0.5;
    [ninjaButton addGestureRecognizer:longPress];

    // TITLE فوق السويتش (نظام telekill)
    ninjaTitleLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, btnW, 16)];
    ninjaTitleLabel.text = @"NINJA"; // النص كامل
    ninjaTitleLabel.textColor = [UIColor colorWithRed:0.0f green:0.6f blue:1.0f alpha:1.0f]; // نفس اللون الأزرق
    ninjaTitleLabel.font = [UIFont fontWithName:@"CourierNewPS-BoldMT" size:11]; // نفس الخط
    ninjaTitleLabel.textAlignment = NSTextAlignmentCenter;
    ninjaTitleLabel.backgroundColor = [UIColor clearColor];
    [ninjaButton addSubview:ninjaTitleLabel];

    // Switch (نظام telekill)
    ninjaSwitch = [[UISwitch alloc] initWithFrame:CGRectZero];
    ninjaSwitch.transform = CGAffineTransformMakeScale(1.0, 1.0); // الحجم الطبيعي

    ninjaSwitch.onTintColor = [UIColor colorWithRed:0.0f green:0.6f blue:1.0f alpha:1.0f]; // نفس اللون
    ninjaSwitch.thumbTintColor = [UIColor whiteColor];

    // تمركز السويتش وسط الزر (نظام telekill)
    ninjaSwitch.frame = CGRectMake(
        (btnW - ninjaSwitch.bounds.size.width) * 0.5f,
        18,
        ninjaSwitch.bounds.size.width,
        ninjaSwitch.bounds.size.height
    );

    [ninjaSwitch addTarget:self
                   action:@selector(ninjaSwitchChanged:)
         forControlEvents:UIControlEventValueChanged];
    
    // تعيين الحالة بناءً على Vars.Ninja
    [ninjaSwitch setOn:Vars.Ninja animated:NO];
    
    [ninjaButton addSubview:ninjaSwitch];
    BOOL saved = [[NSUserDefaults standardUserDefaults] boolForKey:kNinjaEnabled];
[ninjaSwitch setOn:saved animated:NO];
Vars.Ninja = saved;

 

    [mainWindow addSubview:ninjaButton];
    [mainWindow bringSubviewToFront:ninjaButton];

    hasNinjaBeenDrawn = YES;
}
// دالة إزالة زر NINJA
- (void)removeNinjaButton {
    if (ninjaButton) {
        [ninjaButton removeFromSuperview];
        ninjaButton = nil;
        ninjaSwitch = nil;
        ninjaTitleLabel = nil;
        hasNinjaBeenDrawn = NO;
    }
}

// معالج تغيير حالة سويتش NINJA
- (void)ninjaSwitchChanged:(UISwitch *)sender {
    Vars.Ninja = sender.on;
    
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        if (sender.on) {
            NSLog(@"✅ NINJA Enabled");
        } else {
            NSLog(@"❌ NINJA Disabled");
        }
    });

    [[NSUserDefaults standardUserDefaults] setBool:sender.on forKey:kNinjaEnabled];
[[NSUserDefaults standardUserDefaults] synchronize];
}



- (void)createEnableCrossPatrolButton {
    if (hasEnableCrossPatrolBeenDrawn) return;

    UIWindow *mainWindow = [[UIApplication sharedApplication] keyWindow];

    CGFloat btnW = 80.0f;
    CGFloat btnH = 50.0f;

    NSUserDefaults *d = [NSUserDefaults standardUserDefaults];
    CGFloat x = [d objectForKey:kEnableCrossPatrolPosX] ? [d floatForKey:kEnableCrossPatrolPosX] : 240;
    CGFloat y = [d objectForKey:kEnableCrossPatrolPosY] ? [d floatForKey:kEnableCrossPatrolPosY] : 280;

    enableCrossPatrolButton = [[UIButton alloc] initWithFrame:CGRectMake(x-40, y-30, 80, 60)];
    enableCrossPatrolButton.backgroundColor = [UIColor clearColor];
    enableCrossPatrolButton.layer.borderWidth = 0.0f;
    enableCrossPatrolButton.alpha = 1.0f;

    // Drag
    [enableCrossPatrolButton addTarget:self
                        action:@selector(buttonDragged:withEvent:)
              forControlEvents:UIControlEventTouchDragInside];

    // Long press
    UILongPressGestureRecognizer *longPress = [[UILongPressGestureRecognizer alloc]
                                                initWithTarget:self
                                                action:@selector(handleEnableCrossPatrolLongPress:)];
    longPress.minimumPressDuration = 0.5;
    [enableCrossPatrolButton addGestureRecognizer:longPress];

    // TITLE
    UILabel *titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, btnW, 16)];
    titleLabel.text = @"PATROL";
    titleLabel.textColor = [UIColor colorWithRed:0.0f green:0.0f blue:0.0f alpha:1.0f]; // أسود
    titleLabel.font = [UIFont fontWithName:@"CourierNewPS-BoldMT" size:11];
    titleLabel.textAlignment = NSTextAlignmentCenter;
    titleLabel.backgroundColor = [UIColor clearColor];
    [enableCrossPatrolButton addSubview:titleLabel];

    // Switch
    enableCrossPatrolSwitch = [[UISwitch alloc] initWithFrame:CGRectZero];
    enableCrossPatrolSwitch.transform = CGAffineTransformMakeScale(1.0, 1.0);
    enableCrossPatrolSwitch.onTintColor = [UIColor colorWithRed:0.0f green:0.0f blue:0.0f alpha:1.0f];
    enableCrossPatrolSwitch.thumbTintColor = [UIColor whiteColor];

    enableCrossPatrolSwitch.frame = CGRectMake(
        (btnW - enableCrossPatrolSwitch.bounds.size.width) * 0.5f,
        18,
        enableCrossPatrolSwitch.bounds.size.width,
        enableCrossPatrolSwitch.bounds.size.height
    );

    [enableCrossPatrolSwitch addTarget:self
                        action:@selector(enableCrossPatrolSwitchChanged:)
              forControlEvents:UIControlEventValueChanged];

    // تعيين الحالة من NSUserDefaults
    BOOL saved = [[NSUserDefaults standardUserDefaults] boolForKey:kEnableCrossPatrolEnabled];
    [enableCrossPatrolSwitch setOn:saved animated:NO];
    Vars.EnableCrossPatrol = saved;

    [enableCrossPatrolButton addSubview:enableCrossPatrolSwitch];

    [mainWindow addSubview:enableCrossPatrolButton];
    [mainWindow bringSubviewToFront:enableCrossPatrolButton];

    hasEnableCrossPatrolBeenDrawn = YES;
}


- (void)enableCrossPatrolSwitchChanged:(UISwitch *)sender {
    Vars.EnableCrossPatrol = sender.on;

    // حفظ الحالة في NSUserDefaults
    [[NSUserDefaults standardUserDefaults] setBool:sender.on forKey:kEnableCrossPatrolEnabled];
    [[NSUserDefaults standardUserDefaults] synchronize];

    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        if (sender.on) {
            NSLog(@"✅ EnableCrossPatrol Enabled");
            // هنا دير الكود ديال تفعيل EnableCrossPatrol
        } else {
            NSLog(@"❌ EnableCrossPatrol Disabled");
            // هنا دير الكود ديال تعطيل EnableCrossPatrol
        }
    });
}

- (void)handleEnableCrossPatrolLongPress:(UILongPressGestureRecognizer *)gesture {
    if (gesture.state == UIGestureRecognizerStateBegan) {
        [UIView animateWithDuration:0.3 animations:^{
            enableCrossPatrolButton.alpha = (enableCrossPatrolButton.alpha == 0.3f) ? 0.9f : 0.3f;
        }];
    }
}







#pragma mark - UPFLY Button Methods

// دالة إنشاء زر UPFLY
- (void)createUpflyButton {
    if (hasUpflyBeenDrawn) return;

    UIWindow *mainWindow = [[UIApplication sharedApplication] keyWindow];

    // حجم الزر container (نظام telekill)
    CGFloat btnW = 80.0f;   // نفس الحجم
    CGFloat btnH = 50.0f;

    CGRect screen = [UIScreen mainScreen].bounds;

    // وسط الشاشة (نظام التمركز)
    CGFloat posX = (screen.size.width  * 0.5f) - (btnW * 0.5f);
    CGFloat posY = (screen.size.height * 0.5f) - (btnH * 0.5f);

    // إنشاء الزر بلا خلفية (نظام telekill)
    NSUserDefaults *d = [NSUserDefaults standardUserDefaults];

CGFloat x = [d objectForKey:kUpflyPosX] ? [d floatForKey:kUpflyPosX] : 300;
CGFloat y = [d objectForKey:kUpflyPosY] ? [d floatForKey:kUpflyPosY] : 200;

upflyButton = [[UIButton alloc] initWithFrame:CGRectMake(x-40, y-30, 80, 60)];

    upflyButton.backgroundColor = [UIColor clearColor];  // شفاف تماماً
    upflyButton.layer.borderWidth = 0.0f;  // بدون حدود
    upflyButton.alpha = 1.0f;  // غير شفاف

    // Drag (نفس الميثود)
    [upflyButton addTarget:self
                   action:@selector(buttonDragged:withEvent:)
         forControlEvents:UIControlEventTouchDragInside];

    // Long press (نظام telekill)
    UILongPressGestureRecognizer *longPress = [[UILongPressGestureRecognizer alloc]
        initWithTarget:self action:@selector(handleUpflyLongPress:)];
    longPress.minimumPressDuration = 0.5;
    [upflyButton addGestureRecognizer:longPress];

    // TITLE فوق السويتش (نظام telekill)
    upflyTitleLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, btnW, 16)];
    upflyTitleLabel.text = @"UPFLY"; // النص كامل
    upflyTitleLabel.textColor = [UIColor colorWithRed:0.0f green:0.6f blue:1.0f alpha:1.0f]; // نفس اللون الأزرق
    upflyTitleLabel.font = [UIFont fontWithName:@"CourierNewPS-BoldMT" size:11]; // نفس الخط
    upflyTitleLabel.textAlignment = NSTextAlignmentCenter;
    upflyTitleLabel.backgroundColor = [UIColor clearColor];
    [upflyButton addSubview:upflyTitleLabel];

    // Switch (نظام telekill)
    upflySwitch = [[UISwitch alloc] initWithFrame:CGRectZero];
    upflySwitch.transform = CGAffineTransformMakeScale(1.0, 1.0); // الحجم الطبيعي

    upflySwitch.onTintColor = [UIColor colorWithRed:0.0f green:0.6f blue:1.0f alpha:1.0f]; // نفس اللون
    upflySwitch.thumbTintColor = [UIColor whiteColor];

    // تمركز السويتش وسط الزر (نظام telekill)
    upflySwitch.frame = CGRectMake(
        (btnW - upflySwitch.bounds.size.width) * 0.5f,
        18,
        upflySwitch.bounds.size.width,
        upflySwitch.bounds.size.height
    );

    [upflySwitch addTarget:self
                   action:@selector(upflySwitchChanged:)
         forControlEvents:UIControlEventValueChanged];
    
    // تعيين الحالة بناءً على Vars.Upfly
    [upflySwitch setOn:Vars.Upfly animated:NO];
    
    [upflyButton addSubview:upflySwitch];

BOOL saved = [[NSUserDefaults standardUserDefaults] boolForKey:kUpflyEnabled];
[upflySwitch setOn:saved animated:NO];
Vars.Upfly = saved;



    [mainWindow addSubview:upflyButton];
    [mainWindow bringSubviewToFront:upflyButton];

    hasUpflyBeenDrawn = YES;
}
// دالة إزالة زر UPFLY
- (void)removeUpflyButton {
    if (upflyButton) {
        [upflyButton removeFromSuperview];
        upflyButton = nil;
        upflySwitch = nil;
        upflyTitleLabel = nil;
        hasUpflyBeenDrawn = NO;
    }
}

// معالج تغيير حالة سويتش UPFLY
- (void)upflySwitchChanged:(UISwitch *)sender {
    Vars.Upfly = sender.on;
    
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        if (sender.on) {
            NSLog(@"✅ UPFLY Enabled");
        } else {
            NSLog(@"❌ UPFLY Disabled");
        }
    });

    [[NSUserDefaults standardUserDefaults] setBool:sender.on forKey:kUpflyEnabled];
[[NSUserDefaults standardUserDefaults] synchronize];

}



// دالة إنشاء زر MAP

- (void)createMapButton {
  if (hasMapBeenDrawn) return;
  UIWindow *mainWindow = [[UIApplication sharedApplication] keyWindow];
  // حجم الزر container (نفس telekill)
  CGFloat btnW = 80.0f;   // نفس الحجم
  CGFloat btnH = 50.0f;
  CGRect screen = [UIScreen mainScreen].bounds;
  // وسط الشاشة (نظام التمركز)
  CGFloat posX = (screen.size.width  * 0.5f) - (btnW * 0.5f);
  CGFloat posY = (screen.size.height * 0.5f) - (btnH * 0.5f);
  // إنشاء الزر بلا خلفية (نظام telekill)
  NSUserDefaults *d = [NSUserDefaults standardUserDefaults];
  CGFloat x = [d objectForKey:kMapPosX] ? [d floatForKey:kMapPosX] : 480;
  CGFloat y = [d objectForKey:kMapPosY] ? [d floatForKey:kMapPosY] : 280;
  mapButton = [[UIButton alloc] initWithFrame:CGRectMake(x-40, y-30, 80, 60)];
  mapButton.backgroundColor = [UIColor clearColor];  // شفاف تماماً
  mapButton.layer.borderWidth = 0.0f;  // بدون حدود
  mapButton.alpha = 1.0f;  // غير شفاف
  // Drag (نفس الميثود)
  [mapButton addTarget:self
  action:@selector(buttonDragged:withEvent:)
  forControlEvents:UIControlEventTouchDragInside];
  // Long press (نظام telekill)
  UILongPressGestureRecognizer *longPress = [[UILongPressGestureRecognizer alloc]
  initWithTarget:self action:@selector(handleMapLongPress:)];
  longPress.minimumPressDuration = 0.5;
  [mapButton addGestureRecognizer:longPress];
  // TITLE فوق السويتش (نظام telekill)
  UILabel *mapTitleLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, btnW, 16)];
  mapTitleLabel.text = @"FLY GRAV"; // النص
  mapTitleLabel.textColor = [UIColor colorWithRed:0.0f green:0.6f blue:1.0f alpha:1.0f]; // نفس اللون الأزرق
  mapTitleLabel.font = [UIFont fontWithName:@"CourierNewPS-BoldMT" size:11]; // نفس الخط
  mapTitleLabel.textAlignment = NSTextAlignmentCenter;
  mapTitleLabel.backgroundColor = [UIColor clearColor];
  [mapButton addSubview:mapTitleLabel];
  // Switch (نظام telekill)
  mapSwitch = [[UISwitch alloc] initWithFrame:CGRectZero];
  mapSwitch.transform = CGAffineTransformMakeScale(1.0, 1.0); // الحجم الطبيعي
  mapSwitch.onTintColor = [UIColor colorWithRed:0.0f green:0.6f blue:1.0f alpha:1.0f]; // نفس اللون
  mapSwitch.thumbTintColor = [UIColor whiteColor];
  // تمركز السويتش وسط الزر (نظام telekill)
  mapSwitch.frame = CGRectMake(
  (btnW - mapSwitch.bounds.size.width) * 0.5f,
  18,
  mapSwitch.bounds.size.width,
  mapSwitch.bounds.size.height
  );
  [mapSwitch addTarget:self
  action:@selector(mapSwitchChanged:)
  forControlEvents:UIControlEventValueChanged];
  // تعيين الحالة بناءً على mapEnabled
  [mapSwitch setOn:Vars.ShowMap animated:NO];
  [mapButton addSubview:mapSwitch];
  BOOL saved = [[NSUserDefaults standardUserDefaults] boolForKey:kMapEnabled];
  [mapSwitch setOn:saved animated:NO];
  Vars.Map = saved;
  [mainWindow addSubview:mapButton];
  [mainWindow bringSubviewToFront:mapButton];
  hasMapBeenDrawn = YES;
  }
// دالة إزالة زر MAP
- (void)removeMapButton {
    if (mapButton) {
        [mapButton removeFromSuperview];
        mapButton = nil;
        mapSwitch = nil;
        hasMapBeenDrawn = NO;
    }
}

// معالج تغيير حالة سويتش MAP
- (void)mapSwitchChanged:(UISwitch *)sender {
    Vars.Map = sender.on;
    
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        if (sender.on) {
            NSLog(@"✅ MAP Enabled");
        } else {
            NSLog(@"❌ MAP Disabled");
        }
    });
}

- (void)createSpeedTimeButton {
    if (hasSpeedTimeBeenDrawn) return;

    UIWindow *mainWindow = [[UIApplication sharedApplication] keyWindow];

    CGFloat btnW = 80.0f;
    CGFloat btnH = 50.0f;

    NSUserDefaults *d = [NSUserDefaults standardUserDefaults];
    CGFloat x = [d objectForKey:kSpeedTimePosX] ? [d floatForKey:kSpeedTimePosX] : 200;
    CGFloat y = [d objectForKey:kSpeedTimePosY] ? [d floatForKey:kSpeedTimePosY] : 260;

    speedTimeButton = [[UIButton alloc] initWithFrame:CGRectMake(x-40, y-30, 80, 60)];
    speedTimeButton.backgroundColor = [UIColor clearColor];
    speedTimeButton.layer.borderWidth = 0.0f;
    speedTimeButton.alpha = 1.0f;

    // Drag
    [speedTimeButton addTarget:self
                        action:@selector(buttonDragged:withEvent:)
              forControlEvents:UIControlEventTouchDragInside];

    // Long press
    UILongPressGestureRecognizer *longPress = [[UILongPressGestureRecognizer alloc]
                                                initWithTarget:self
                                                action:@selector(handleSpeedTimeLongPress:)];
    longPress.minimumPressDuration = 0.5;
    [speedTimeButton addGestureRecognizer:longPress];

    // TITLE
    UILabel *titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, btnW, 16)];
    titleLabel.text = @"CRYPT";
    titleLabel.textColor = [UIColor colorWithRed:0.0f green:0.6f blue:1.0f alpha:1.0f]; // أزرق فاتح
    titleLabel.font = [UIFont fontWithName:@"CourierNewPS-BoldMT" size:11];
    titleLabel.textAlignment = NSTextAlignmentCenter;
    titleLabel.backgroundColor = [UIColor clearColor];
    [speedTimeButton addSubview:titleLabel];

    // Switch
    speedTimeSwitch = [[UISwitch alloc] initWithFrame:CGRectZero];
    speedTimeSwitch.transform = CGAffineTransformMakeScale(1.0, 1.0);
    speedTimeSwitch.onTintColor = [UIColor colorWithRed:0.0f green:0.6f blue:1.0f alpha:1.0f];
    speedTimeSwitch.thumbTintColor = [UIColor whiteColor];

    speedTimeSwitch.frame = CGRectMake(
        (btnW - speedTimeSwitch.bounds.size.width) * 0.5f,
        18,
        speedTimeSwitch.bounds.size.width,
        speedTimeSwitch.bounds.size.height
    );

    [speedTimeSwitch addTarget:self
                        action:@selector(speedTimeSwitchChanged:)
              forControlEvents:UIControlEventValueChanged];

    // تعيين الحالة من NSUserDefaults
    BOOL saved = [[NSUserDefaults standardUserDefaults] boolForKey:kSpeedTimeEnabled];
    [speedTimeSwitch setOn:saved animated:NO];
    Vars.SpeedTime = saved;

    [speedTimeButton addSubview:speedTimeSwitch];

    [mainWindow addSubview:speedTimeButton];
    [mainWindow bringSubviewToFront:speedTimeButton];

    hasSpeedTimeBeenDrawn = YES;
}

- (void)speedTimeSwitchChanged:(UISwitch *)sender {
    Vars.SpeedTime = sender.on;

    // حفظ الحالة في NSUserDefaults
    [[NSUserDefaults standardUserDefaults] setBool:sender.on forKey:kSpeedTimeEnabled];
    [[NSUserDefaults standardUserDefaults] synchronize];

    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        if (sender.on) {
            NSLog(@"✅ SpeedTime Enabled");
            // هنا دير الكود ديال تفعيل SpeedTime
        } else {
            NSLog(@"❌ SpeedTime Disabled");
            // هنا دير الكود ديال تعطيل SpeedTime
        }
    });
}

- (void)handleSpeedTimeLongPress:(UILongPressGestureRecognizer *)gesture {
    if (gesture.state == UIGestureRecognizerStateBegan) {
        [UIView animateWithDuration:0.3 animations:^{
            speedTimeButton.alpha = (speedTimeButton.alpha == 0.3f) ? 0.9f : 0.3f;
        }];
    }
}



- (void)createSkyLaunchButton {
    if (hasSkyLaunchBeenDrawn) return;

    UIWindow *mainWindow = [[UIApplication sharedApplication] keyWindow];

    CGFloat btnW = 80.0f;
    CGFloat btnH = 50.0f;

    NSUserDefaults *d = [NSUserDefaults standardUserDefaults];
    CGFloat x = [d objectForKey:kSkyLaunchPosX] ? [d floatForKey:kSkyLaunchPosX] : 580; // موقع مختلف عن MAP
    CGFloat y = [d objectForKey:kSkyLaunchPosY] ? [d floatForKey:kSkyLaunchPosY] : 280;

    skyLaunchButton = [[UIButton alloc] initWithFrame:CGRectMake(x-40, y-30, 80, 60)];
    skyLaunchButton.backgroundColor = [UIColor clearColor];
    skyLaunchButton.layer.borderWidth = 0.0f;
    skyLaunchButton.alpha = 1.0f;

    // Drag
    [skyLaunchButton addTarget:self
                        action:@selector(buttonDragged:withEvent:)
              forControlEvents:UIControlEventTouchDragInside];

    // Long press
    UILongPressGestureRecognizer *longPress = [[UILongPressGestureRecognizer alloc]
                                                initWithTarget:self
                                                action:@selector(handleSkyLaunchLongPress:)];
    longPress.minimumPressDuration = 0.5;
    [skyLaunchButton addGestureRecognizer:longPress];

    // TITLE
    UILabel *titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, btnW, 16)];
    titleLabel.text = @"SKY V1";
    titleLabel.textColor = [UIColor colorWithRed:0.0f green:0.6f blue:1.0f alpha:1.0f]; 
 // سماوي
    titleLabel.font = [UIFont fontWithName:@"CourierNewPS-BoldMT" size:11];
    titleLabel.textAlignment = NSTextAlignmentCenter;
    titleLabel.backgroundColor = [UIColor clearColor];
    [skyLaunchButton addSubview:titleLabel];

    // Switch
    skyLaunchSwitch = [[UISwitch alloc] initWithFrame:CGRectZero];
    skyLaunchSwitch.transform = CGAffineTransformMakeScale(1.0, 1.0);
    skyLaunchSwitch.onTintColor = [UIColor colorWithRed:0.0f green:0.6f blue:1.0f alpha:1.0f];
    skyLaunchSwitch.thumbTintColor = [UIColor whiteColor];

    skyLaunchSwitch.frame = CGRectMake(
        (btnW - skyLaunchSwitch.bounds.size.width) * 0.5f,
        18,
        skyLaunchSwitch.bounds.size.width,
        skyLaunchSwitch.bounds.size.height
    );

    [skyLaunchSwitch addTarget:self
                        action:@selector(skyLaunchSwitchChanged:)
              forControlEvents:UIControlEventValueChanged];

 
  [skyLaunchSwitch setOn:Vars.ShowSkyLaunch animated:NO];
  [skyLaunchButton addSubview:skyLaunchSwitch];   
    BOOL saved = [[NSUserDefaults standardUserDefaults] boolForKey:kSkyLaunchEnabled];
    [skyLaunchSwitch setOn:saved animated:NO];
    Vars.SkyLaunch = saved;

    [skyLaunchButton addSubview:skyLaunchSwitch];

    [mainWindow addSubview:skyLaunchButton];
    [mainWindow bringSubviewToFront:skyLaunchButton];

    hasSkyLaunchBeenDrawn = YES;
}

- (void)removeSkyLaunchButton {
    if (skyLaunchButton) {
        [skyLaunchButton removeFromSuperview];
        skyLaunchButton = nil;
        skyLaunchSwitch = nil;
        hasSkyLaunchBeenDrawn = NO;
    }
}

- (void)skyLaunchSwitchChanged:(UISwitch *)sender {
    Vars.SkyLaunch = sender.on;

    // حفظ الحالة في NSUserDefaults
    [[NSUserDefaults standardUserDefaults] setBool:sender.on forKey:kSkyLaunchEnabled];
    [[NSUserDefaults standardUserDefaults] synchronize];

    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        if (sender.on) {
            NSLog(@"✅ SkyLaunch Enabled");
        } else {
            NSLog(@"❌ SkyLaunch Disabled");
        }
    });
}


- (void)createFlyUltraButton {
    if (hasFlyUltraBeenDrawn) return;

    UIWindow *mainWindow = [[UIApplication sharedApplication] keyWindow];

    CGFloat btnW = 80.0f;
    CGFloat btnH = 50.0f;

    NSUserDefaults *d = [NSUserDefaults standardUserDefaults];
    CGFloat x = [d objectForKey:kFlyUltraPosX] ? [d floatForKey:kFlyUltraPosX] : 680; // موقع جديد
    CGFloat y = [d objectForKey:kFlyUltraPosY] ? [d floatForKey:kFlyUltraPosY] : 280;

    flyUltraButton = [[UIButton alloc] initWithFrame:CGRectMake(x-40, y-30, 80, 60)];
    flyUltraButton.backgroundColor = [UIColor clearColor];
    flyUltraButton.layer.borderWidth = 0.0f;
    flyUltraButton.alpha = 1.0f;

    // Drag
    [flyUltraButton addTarget:self
                        action:@selector(buttonDragged:withEvent:)
              forControlEvents:UIControlEventTouchDragInside];

    // Long press
    UILongPressGestureRecognizer *longPress = [[UILongPressGestureRecognizer alloc]
                                                initWithTarget:self
                                                action:@selector(handleFlyUltraLongPress:)];
    longPress.minimumPressDuration = 0.5;
    [flyUltraButton addGestureRecognizer:longPress];

    // TITLE
    UILabel *titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, btnW, 16)];
    titleLabel.text = @"FLY ULTRA";
    titleLabel.textColor = [UIColor colorWithRed:0.4f green:0.2f blue:0.0f alpha:1.0f]; 
 // لون أرجواني غامق
    titleLabel.font = [UIFont fontWithName:@"CourierNewPS-BoldMT" size:11];
    titleLabel.textAlignment = NSTextAlignmentCenter;
    titleLabel.backgroundColor = [UIColor clearColor];
    [flyUltraButton addSubview:titleLabel];

    // Switch
    flyUltraSwitch = [[UISwitch alloc] initWithFrame:CGRectZero];
    flyUltraSwitch.transform = CGAffineTransformMakeScale(1.0, 1.0);
    flyUltraSwitch.onTintColor = [UIColor colorWithRed:0.4f green:0.2f blue:0.0f alpha:1.0f];
    flyUltraSwitch.thumbTintColor = [UIColor whiteColor];

    flyUltraSwitch.frame = CGRectMake(
        (btnW - flyUltraSwitch.bounds.size.width) * 0.5f,
        18,
        flyUltraSwitch.bounds.size.width,
        flyUltraSwitch.bounds.size.height
    );

    [flyUltraSwitch addTarget:self
                        action:@selector(flyUltraSwitchChanged:)
              forControlEvents:UIControlEventValueChanged];

    // تعيين الحالة من NSUserDefaults
    BOOL saved = [[NSUserDefaults standardUserDefaults] boolForKey:kFlyUltraEnabled];
    [flyUltraSwitch setOn:saved animated:NO];
    Vars.FlyUltra = saved;

    [flyUltraButton addSubview:flyUltraSwitch];

    [mainWindow addSubview:flyUltraButton];
    [mainWindow bringSubviewToFront:flyUltraButton];

    hasFlyUltraBeenDrawn = YES;
}



- (void)removeFlyUltraButton {
    if (flyUltraButton) {
        [flyUltraButton removeFromSuperview];
        flyUltraButton = nil;
        flyUltraSwitch = nil;
        hasFlyUltraBeenDrawn = NO;
    }
}


- (void)flyUltraSwitchChanged:(UISwitch *)sender {
    Vars.FlyUltra = sender.on;

    // حفظ الحالة في NSUserDefaults
    [[NSUserDefaults standardUserDefaults] setBool:sender.on forKey:kFlyUltraEnabled];
    [[NSUserDefaults standardUserDefaults] synchronize];

    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        if (sender.on) {
            NSLog(@"✅ FlyUltra Enabled");
            // هنا دير الكود ديال تفعيل FlyUltra
        } else {
            NSLog(@"❌ FlyUltra Disabled");
            // هنا دير الكود ديال تعطيل FlyUltra
        }
    });
}

- (void)createTeleportMarkButton {
    if (hasTeleportMarkBeenDrawn) return;

    UIWindow *mainWindow = [[UIApplication sharedApplication] keyWindow];

    CGFloat btnW = 80.0f;
    CGFloat btnH = 50.0f;

    NSUserDefaults *d = [NSUserDefaults standardUserDefaults];
    CGFloat x = [d objectForKey:kTeleportMarkPosX] ? [d floatForKey:kTeleportMarkPosX] : 200;
    CGFloat y = [d objectForKey:kTeleportMarkPosY] ? [d floatForKey:kTeleportMarkPosY] : 285;

    teleportMarkButton = [[UIButton alloc] initWithFrame:CGRectMake(x-40, y-30, 80, 60)];
    teleportMarkButton.backgroundColor = [UIColor clearColor];
    teleportMarkButton.layer.borderWidth = 0.0f;
    teleportMarkButton.alpha = 1.0f;

    // Drag
    [teleportMarkButton addTarget:self
                        action:@selector(buttonDragged:withEvent:)
              forControlEvents:UIControlEventTouchDragInside];

    // Long press
    UILongPressGestureRecognizer *longPress = [[UILongPressGestureRecognizer alloc]
                                                initWithTarget:self
                                                action:@selector(handleTeleportMarkLongPress:)];
    longPress.minimumPressDuration = 0.5;
    [teleportMarkButton addGestureRecognizer:longPress];

    // TITLE
    UILabel *titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, btnW, 16)];
    titleLabel.text = @"TELE MARK";
    titleLabel.textColor = [UIColor colorWithRed:0.0f green:0.6f blue:1.0f alpha:1.0f]; // أزرق فاتح
    titleLabel.font = [UIFont fontWithName:@"CourierNewPS-BoldMT" size:11];
    titleLabel.textAlignment = NSTextAlignmentCenter;
    titleLabel.backgroundColor = [UIColor clearColor];
    [teleportMarkButton addSubview:titleLabel];

    // Switch
    teleportMarkSwitch = [[UISwitch alloc] initWithFrame:CGRectZero];
    teleportMarkSwitch.transform = CGAffineTransformMakeScale(1.0, 1.0);
    teleportMarkSwitch.onTintColor = [UIColor colorWithRed:0.0f green:0.6f blue:1.0f alpha:1.0f];
    teleportMarkSwitch.thumbTintColor = [UIColor whiteColor];

    teleportMarkSwitch.frame = CGRectMake(
        (btnW - teleportMarkSwitch.bounds.size.width) * 0.5f,
        18,
        teleportMarkSwitch.bounds.size.width,
        teleportMarkSwitch.bounds.size.height
    );

    [teleportMarkSwitch addTarget:self
                        action:@selector(teleportMarkSwitchChanged:)
              forControlEvents:UIControlEventValueChanged];

    // تعيين الحالة من NSUserDefaults
    BOOL saved = [[NSUserDefaults standardUserDefaults] boolForKey:kTeleportMarkEnabled];
    [teleportMarkSwitch setOn:saved animated:NO];
    Vars.TeleportMark = saved;

    [teleportMarkButton addSubview:teleportMarkSwitch];

    [mainWindow addSubview:teleportMarkButton];
    [mainWindow bringSubviewToFront:teleportMarkButton];

    hasTeleportMarkBeenDrawn = YES;
}

- (void)removeTeleportMarkButton {
    if (teleportMarkButton) {
        [teleportMarkButton removeFromSuperview];
        teleportMarkButton = nil;
        teleportMarkSwitch = nil;
        hasTeleportMarkBeenDrawn = NO;
    }
}
- (void)teleportMarkSwitchChanged:(UISwitch *)sender {
    Vars.TeleportMark = sender.on;

    // حفظ الحالة في NSUserDefaults
    [[NSUserDefaults standardUserDefaults] setBool:sender.on forKey:kTeleportMarkEnabled];
    [[NSUserDefaults standardUserDefaults] synchronize];

    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        if (sender.on) {
            NSLog(@"✅ TeleportMark Enabled");
            // هنا دير الكود ديال تفعيل TeleportMark
        } else {
            NSLog(@"❌ TeleportMark Disabled");
            // هنا دير الكود ديال تعطيل TeleportMark
        }
    });
}
- (void)handleTeleportMarkLongPress:(UILongPressGestureRecognizer *)gesture {
    if (gesture.state == UIGestureRecognizerStateBegan) {
        [UIView animateWithDuration:0.3 animations:^{
            teleportMarkButton.alpha = (teleportMarkButton.alpha == 0.3f) ? 0.9f : 0.3f;
        }];
    }
}

- (void)createTeleportWheelButton {
    if (hasTeleportWheelBeenDrawn) return;

    UIWindow *mainWindow = [[UIApplication sharedApplication] keyWindow];

    CGFloat btnW = 80.0f;
    CGFloat btnH = 50.0f;

    NSUserDefaults *d = [NSUserDefaults standardUserDefaults];
    CGFloat x = [d objectForKey:kTeleportWheelPosX] ? [d floatForKey:kTeleportWheelPosX] : 180;
    CGFloat y = [d objectForKey:kTeleportWheelPosY] ? [d floatForKey:kTeleportWheelPosY] : 290;

    teleportWheelButton = [[UIButton alloc] initWithFrame:CGRectMake(x-40, y-30, 80, 60)];
    teleportWheelButton.backgroundColor = [UIColor clearColor];
    teleportWheelButton.layer.borderWidth = 0.0f;
    teleportWheelButton.alpha = 1.0f;

    // Drag
    [teleportWheelButton addTarget:self
                           action:@selector(buttonDragged:withEvent:)
                 forControlEvents:UIControlEventTouchDragInside];

    // Long press
    UILongPressGestureRecognizer *longPress = [[UILongPressGestureRecognizer alloc]
                                                initWithTarget:self
                                                action:@selector(handleTeleportWheelLongPress:)];
    longPress.minimumPressDuration = 0.5;
    [teleportWheelButton addGestureRecognizer:longPress];

    // TITLE
    UILabel *titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, btnW, 16)];
    titleLabel.text = @"WHEEL CAR";
    titleLabel.textColor = [UIColor colorWithRed:0.0f green:0.6f blue:1.0f alpha:1.0f]; // أزرق فاتح
    titleLabel.font = [UIFont fontWithName:@"CourierNewPS-BoldMT" size:11];
    titleLabel.textAlignment = NSTextAlignmentCenter;
    titleLabel.backgroundColor = [UIColor clearColor];
    [teleportWheelButton addSubview:titleLabel];

    // Switch
    teleportWheelSwitch = [[UISwitch alloc] initWithFrame:CGRectZero];
    teleportWheelSwitch.transform = CGAffineTransformMakeScale(1.0, 1.0);
    teleportWheelSwitch.onTintColor = [UIColor colorWithRed:0.0f green:0.6f blue:1.0f alpha:1.0f];
    teleportWheelSwitch.thumbTintColor = [UIColor whiteColor];

    teleportWheelSwitch.frame = CGRectMake(
        (btnW - teleportWheelSwitch.bounds.size.width) * 0.5f,
        18,
        teleportWheelSwitch.bounds.size.width,
        teleportWheelSwitch.bounds.size.height
    );

    [teleportWheelSwitch addTarget:self
                           action:@selector(teleportWheelSwitchChanged:)
                 forControlEvents:UIControlEventValueChanged];

    // تعيين الحالة من NSUserDefaults
    BOOL saved = [[NSUserDefaults standardUserDefaults] boolForKey:kTeleportWheelEnabled];
    [teleportWheelSwitch setOn:saved animated:NO];
    Vars.TeleportWheel = saved;

    [teleportWheelButton addSubview:teleportWheelSwitch];

    [mainWindow addSubview:teleportWheelButton];
    [mainWindow bringSubviewToFront:teleportWheelButton];

    hasTeleportWheelBeenDrawn = YES;
}

- (void)removeTeleportWheelButton {
    if (teleportWheelButton) {
        [teleportWheelButton removeFromSuperview];
        teleportWheelButton = nil;
        teleportWheelSwitch = nil;
        hasTeleportWheelBeenDrawn = NO;
    }
}

- (void)teleportWheelSwitchChanged:(UISwitch *)sender {
    Vars.TeleportWheel = sender.on;

    // حفظ الحالة في NSUserDefaults
    [[NSUserDefaults standardUserDefaults] setBool:sender.on forKey:kTeleportWheelEnabled];
    [[NSUserDefaults standardUserDefaults] synchronize];

    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        if (sender.on) {
            NSLog(@"✅ TeleportWheel Enabled");
        } else {
            NSLog(@"❌ TeleportWheel Disabled");
        }
    });
}

- (void)handleTeleportWheelLongPress:(UILongPressGestureRecognizer *)gesture {
    if (gesture.state == UIGestureRecognizerStateBegan) {
        [UIView animateWithDuration:0.3 animations:^{
            teleportWheelButton.alpha = (teleportWheelButton.alpha == 0.3f) ? 0.9f : 0.3f;
        }];
    }
}




- (void)createAutoTelekillButton {
    if (hasAutoTelekillBeenDrawn) return;

    UIWindow *mainWindow = [[UIApplication sharedApplication] keyWindow];

    CGFloat btnW = 80.0f;
    CGFloat btnH = 50.0f;

    NSUserDefaults *d = [NSUserDefaults standardUserDefaults];
    CGFloat x = [d objectForKey:kAutoTelekillPosX] ? [d floatForKey:kAutoTelekillPosX] : 680; // موقع جديد
    CGFloat y = [d objectForKey:kAutoTelekillPosY] ? [d floatForKey:kAutoTelekillPosY] : 280;

    autoTelekillButton = [[UIButton alloc] initWithFrame:CGRectMake(x-40, y-30, 80, 60)];
    autoTelekillButton.backgroundColor = [UIColor clearColor];
    autoTelekillButton.layer.borderWidth = 0.0f;
    autoTelekillButton.alpha = 1.0f;

    // Drag
    [autoTelekillButton addTarget:self
                        action:@selector(buttonDragged:withEvent:)
              forControlEvents:UIControlEventTouchDragInside];

    // Long press
    UILongPressGestureRecognizer *longPress = [[UILongPressGestureRecognizer alloc]
                                                initWithTarget:self
                                                action:@selector(handleAutoTelekillLongPress:)];
    longPress.minimumPressDuration = 0.5;
    [autoTelekillButton addGestureRecognizer:longPress];

    // TITLE
    UILabel *titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, btnW, 16)];
    titleLabel.text = @"AUTO-TELE 00";
    titleLabel.textColor = [UIColor colorWithRed:0.0f green:0.6f blue:1.0f alpha:1.0f]; // لون أحمر غامق
    titleLabel.font = [UIFont fontWithName:@"CourierNewPS-BoldMT" size:11];
    titleLabel.textAlignment = NSTextAlignmentCenter;
    titleLabel.backgroundColor = [UIColor clearColor];
    [autoTelekillButton addSubview:titleLabel];

    // Switch
    autoTelekillSwitch = [[UISwitch alloc] initWithFrame:CGRectZero];
    autoTelekillSwitch.transform = CGAffineTransformMakeScale(1.0, 1.0);
    autoTelekillSwitch.onTintColor = [UIColor colorWithRed:0.0f green:0.6f blue:1.0f alpha:1.0f];
    autoTelekillSwitch.thumbTintColor = [UIColor whiteColor];

    autoTelekillSwitch.frame = CGRectMake(
        (btnW - autoTelekillSwitch.bounds.size.width) * 0.5f,
        18,
        autoTelekillSwitch.bounds.size.width,
        autoTelekillSwitch.bounds.size.height
    );

    [autoTelekillSwitch addTarget:self
                        action:@selector(autoTelekillSwitchChanged:)
              forControlEvents:UIControlEventValueChanged];

    // تعيين الحالة من NSUserDefaults
    BOOL saved = [[NSUserDefaults standardUserDefaults] boolForKey:kAutoTelekillEnabled];
    [autoTelekillSwitch setOn:saved animated:NO];
    Vars.AutoTelekill = saved;

    [autoTelekillButton addSubview:autoTelekillSwitch];

    [mainWindow addSubview:autoTelekillButton];
    [mainWindow bringSubviewToFront:autoTelekillButton];

    hasAutoTelekillBeenDrawn = YES;
}


- (void)removeAutoTelekillButton {
    if (autoTelekillButton) {
        [autoTelekillButton removeFromSuperview];
        autoTelekillButton = nil;
        autoTelekillSwitch = nil;
        hasAutoTelekillBeenDrawn = NO;
    }
}


- (void)autoTelekillSwitchChanged:(UISwitch *)sender {
    Vars.AutoTelekill = sender.on;

    // حفظ الحالة في NSUserDefaults
    [[NSUserDefaults standardUserDefaults] setBool:sender.on forKey:kAutoTelekillEnabled];
    [[NSUserDefaults standardUserDefaults] synchronize];

    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        if (sender.on) {
            NSLog(@"✅ AutoTelekill Enabled");
            // هنا دير الكود ديال تفعيل AutoTelekill
        } else {
            NSLog(@"❌ AutoTelekill Disabled");
            // هنا دير الكود ديال تعطيل AutoTelekill
        }
    });
}


- (void)createAutoMapButton {
    if (hasAutoMapBeenDrawn) return;

    UIWindow *mainWindow = [[UIApplication sharedApplication] keyWindow];

    CGFloat btnW = 80.0f;
    CGFloat btnH = 50.0f;

    NSUserDefaults *d = [NSUserDefaults standardUserDefaults];
    CGFloat x = [d objectForKey:kAutoMapPosX] ? [d floatForKey:kAutoMapPosX] : 680; // موقع جديد
    CGFloat y = [d objectForKey:kAutoMapPosY] ? [d floatForKey:kAutoMapPosY] : 280;

    autoMapButton = [[UIButton alloc] initWithFrame:CGRectMake(x-40, y-30, 80, 60)];
    autoMapButton.backgroundColor = [UIColor clearColor];
    autoMapButton.layer.borderWidth = 0.0f;
    autoMapButton.alpha = 1.0f;

    // Drag
    [autoMapButton addTarget:self
                        action:@selector(buttonDragged:withEvent:)
              forControlEvents:UIControlEventTouchDragInside];

    // Long press
    UILongPressGestureRecognizer *longPress = [[UILongPressGestureRecognizer alloc]
                                                initWithTarget:self
                                                action:@selector(handleAutoMapLongPress:)];
    longPress.minimumPressDuration = 0.5;
    [autoMapButton addGestureRecognizer:longPress];

    // TITLE
    UILabel *titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, btnW, 16)];
    titleLabel.text = @"AUTO-FLY";
    titleLabel.textColor = [UIColor colorWithRed:0.0f green:0.6f blue:1.0f alpha:1.0f]; // لون أخضر
    titleLabel.font = [UIFont fontWithName:@"CourierNewPS-BoldMT" size:11];
    titleLabel.textAlignment = NSTextAlignmentCenter;
    titleLabel.backgroundColor = [UIColor clearColor];
    [autoMapButton addSubview:titleLabel];

    // Switch
    autoMapSwitch = [[UISwitch alloc] initWithFrame:CGRectZero];
    autoMapSwitch.transform = CGAffineTransformMakeScale(1.0, 1.0);
    autoMapSwitch.onTintColor = [UIColor colorWithRed:0.0f green:0.6f blue:1.0f alpha:1.0f];
    autoMapSwitch.thumbTintColor = [UIColor whiteColor];

    autoMapSwitch.frame = CGRectMake(
        (btnW - autoMapSwitch.bounds.size.width) * 0.5f,
        18,
        autoMapSwitch.bounds.size.width,
        autoMapSwitch.bounds.size.height
    );

    [autoMapSwitch addTarget:self
                        action:@selector(autoMapSwitchChanged:)
              forControlEvents:UIControlEventValueChanged];

    // تعيين الحالة من NSUserDefaults
    BOOL saved = [[NSUserDefaults standardUserDefaults] boolForKey:kAutoMapEnabled];
    [autoMapSwitch setOn:saved animated:NO];
    Vars.AutoMap = saved;

    [autoMapButton addSubview:autoMapSwitch];

    [mainWindow addSubview:autoMapButton];
    [mainWindow bringSubviewToFront:autoMapButton];

    hasAutoMapBeenDrawn = YES;
}


- (void)removeAutoMapButton {
    if (autoMapButton) {
        [autoMapButton removeFromSuperview];
        autoMapButton = nil;
        autoMapSwitch = nil;
        hasAutoMapBeenDrawn = NO;
    }
}


- (void)autoMapSwitchChanged:(UISwitch *)sender {
    Vars.AutoMap = sender.on;

    // حفظ الحالة في NSUserDefaults
    [[NSUserDefaults standardUserDefaults] setBool:sender.on forKey:kAutoMapEnabled];
    [[NSUserDefaults standardUserDefaults] synchronize];

    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        if (sender.on) {
            NSLog(@"✅ AutoMap Enabled");
            // هنا دير الكود ديال تفعيل AutoMap
        } else {
            NSLog(@"❌ AutoMap Disabled");
            // هنا دير الكود ديال تعطيل AutoMap
        }
    });
}



- (void)createAimKillButton {
    if (hasAimKillBeenDrawn) return;

    UIWindow *mainWindow = [[UIApplication sharedApplication] keyWindow];

    CGFloat btnW = 80.0f;
    CGFloat btnH = 50.0f;

    NSUserDefaults *d = [NSUserDefaults standardUserDefaults];
    CGFloat x = [d objectForKey:kAimKillPosX] ? [d floatForKey:kAimKillPosX] : 580; // موقع جديد
    CGFloat y = [d objectForKey:kAimKillPosY] ? [d floatForKey:kAimKillPosY] : 280;

    aimKillButton = [[UIButton alloc] initWithFrame:CGRectMake(x-40, y-30, 80, 60)];
    aimKillButton.backgroundColor = [UIColor clearColor];
    aimKillButton.layer.borderWidth = 0.0f;
    aimKillButton.alpha = 1.0f;

    // Drag
    [aimKillButton addTarget:self
                        action:@selector(buttonDragged:withEvent:)
              forControlEvents:UIControlEventTouchDragInside];

    // Long press
    UILongPressGestureRecognizer *longPress = [[UILongPressGestureRecognizer alloc]
                                                initWithTarget:self
                                                action:@selector(handleAimKillLongPress:)];
    longPress.minimumPressDuration = 0.5;
    [aimKillButton addGestureRecognizer:longPress];

    // TITLE
    UILabel *titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, btnW, 16)];
    titleLabel.text = @"MOV LONG";
    titleLabel.textColor = [UIColor colorWithRed:0.0f green:0.6f blue:1.0f alpha:1.0f];  // لون برتقالي
    titleLabel.font = [UIFont fontWithName:@"CourierNewPS-BoldMT" size:11];
    titleLabel.textAlignment = NSTextAlignmentCenter;
    titleLabel.backgroundColor = [UIColor clearColor];
    [aimKillButton addSubview:titleLabel];

    // Switch
    aimKillSwitch = [[UISwitch alloc] initWithFrame:CGRectZero];
    aimKillSwitch.transform = CGAffineTransformMakeScale(1.0, 1.0);
    aimKillSwitch.onTintColor = [UIColor colorWithRed:0.0f green:0.6f blue:1.0f alpha:1.0f]; 
    aimKillSwitch.thumbTintColor = [UIColor whiteColor];

    aimKillSwitch.frame = CGRectMake(
        (btnW - aimKillSwitch.bounds.size.width) * 0.5f,
        18,
        aimKillSwitch.bounds.size.width,
        aimKillSwitch.bounds.size.height
    );

    [aimKillSwitch addTarget:self
                        action:@selector(aimKillSwitchChanged:)
              forControlEvents:UIControlEventValueChanged];

    // تعيين الحالة من NSUserDefaults
    BOOL saved = [[NSUserDefaults standardUserDefaults] boolForKey:kAimKillEnabled];
    [aimKillSwitch setOn:saved animated:NO];
    Vars.move = saved;

    [aimKillButton addSubview:aimKillSwitch];

    [mainWindow addSubview:aimKillButton];
    [mainWindow bringSubviewToFront:aimKillButton];

    hasAimKillBeenDrawn = YES;
}

- (void)removeAimKillButton {
    if (aimKillButton) {
        [aimKillButton removeFromSuperview];
        aimKillButton = nil;
        aimKillSwitch = nil;
        hasAimKillBeenDrawn = NO;
    }
}

- (void)aimKillSwitchChanged:(UISwitch *)sender {
    Vars.move = sender.on;

    // حفظ الحالة في NSUserDefaults
    [[NSUserDefaults standardUserDefaults] setBool:sender.on forKey:kAimKillEnabled];
    [[NSUserDefaults standardUserDefaults] synchronize];

    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        if (sender.on) {
            NSLog(@"✅ AimKill Enabled");
            // هنا دير الكود ديال تفعيل AimKill
        } else {
            NSLog(@"❌ AimKill Disabled");
            // هنا دير الكود ديال تعطيل AimKill
        }
    });
}


- (void)createAutoFireButton {
    if (hasAutoFireBeenDrawn) return;

    UIWindow *mainWindow = [[UIApplication sharedApplication] keyWindow];

    CGFloat btnW = 80.0f;
    CGFloat btnH = 50.0f;

    NSUserDefaults *d = [NSUserDefaults standardUserDefaults];
    CGFloat x = [d objectForKey:kAutoFirePosX] ? [d floatForKey:kAutoFirePosX] : 50;
    CGFloat y = [d objectForKey:kAutoFirePosY] ? [d floatForKey:kAutoFirePosY] : 300;

    autoFireButton = [[UIButton alloc] initWithFrame:CGRectMake(x-40, y-30, 80, 60)];
    autoFireButton.backgroundColor = [UIColor clearColor];
    autoFireButton.layer.borderWidth = 0.0f;
    autoFireButton.alpha = 1.0f;

    // Drag
    [autoFireButton addTarget:self
                        action:@selector(buttonDragged:withEvent:)
              forControlEvents:UIControlEventTouchDragInside];

    // Long press
    UILongPressGestureRecognizer *longPress = [[UILongPressGestureRecognizer alloc]
                                                initWithTarget:self
                                                action:@selector(handleAutoFireLongPress:)];
    longPress.minimumPressDuration = 0.5;
    [autoFireButton addGestureRecognizer:longPress];

    // TITLE
    UILabel *titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, btnW, 16)];
    titleLabel.text = @"AUTO FIRE";
    titleLabel.textColor = [UIColor colorWithRed:1.0f green:0.0f blue:0.0f alpha:1.0f]; // لون برتقالي
    titleLabel.font = [UIFont fontWithName:@"CourierNewPS-BoldMT" size:11];
    titleLabel.textAlignment = NSTextAlignmentCenter;
    titleLabel.backgroundColor = [UIColor clearColor];
    [autoFireButton addSubview:titleLabel];

    // Switch
    autoFireSwitch = [[UISwitch alloc] initWithFrame:CGRectZero];
    autoFireSwitch.transform = CGAffineTransformMakeScale(1.0, 1.0);
    autoFireSwitch.onTintColor = [UIColor colorWithRed:1.0f green:0.0f blue:0.0f alpha:1.0f];
    autoFireSwitch.thumbTintColor = [UIColor whiteColor];

    autoFireSwitch.frame = CGRectMake(
        (btnW - autoFireSwitch.bounds.size.width) * 0.5f,
        18,
        autoFireSwitch.bounds.size.width,
        autoFireSwitch.bounds.size.height
    );

    [autoFireSwitch addTarget:self
                        action:@selector(autoFireSwitchChanged:)
              forControlEvents:UIControlEventValueChanged];

    // تعيين الحالة من NSUserDefaults
    BOOL saved = [[NSUserDefaults standardUserDefaults] boolForKey:kAutoFireEnabled];
    [autoFireSwitch setOn:saved animated:NO];
    Vars.AutoFire = saved;

    [autoFireButton addSubview:autoFireSwitch];

    [mainWindow addSubview:autoFireButton];
    [mainWindow bringSubviewToFront:autoFireButton];

    hasAutoFireBeenDrawn = YES;
}

- (void)removeAutoFireButton {
    if (autoFireButton) {
        [autoFireButton removeFromSuperview];
        autoFireButton = nil;
        autoFireSwitch = nil;
        hasAutoFireBeenDrawn = NO;
    }
}

- (void)autoFireSwitchChanged:(UISwitch *)sender {
    Vars.AutoFire = sender.on;

    // حفظ الحالة في NSUserDefaults
    [[NSUserDefaults standardUserDefaults] setBool:sender.on forKey:kAutoFireEnabled];
    [[NSUserDefaults standardUserDefaults] synchronize];

    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        if (sender.on) {
            NSLog(@"✅ AutoFire Enabled");
            // هنا دير الكود ديال تفعيل AutoFire
        } else {
            NSLog(@"❌ AutoFire Disabled");
            // هنا دير الكود ديال تعطيل AutoFire
        }
    });
}

- (void)createSilentAimButton {
    if (hasSilentAimBeenDrawn) return;

    UIWindow *mainWindow = [[UIApplication sharedApplication] keyWindow];

    CGFloat btnW = 80.0f;
    CGFloat btnH = 50.0f;

    NSUserDefaults *d = [NSUserDefaults standardUserDefaults];
    CGFloat x = [d objectForKey:kSilentAimPosX] ? [d floatForKey:kSilentAimPosX] : 60;
    CGFloat y = [d objectForKey:kSilentAimPosY] ? [d floatForKey:kSilentAimPosY] : 290;

    silentAimButton = [[UIButton alloc] initWithFrame:CGRectMake(x-40, y-30, 80, 60)];
    silentAimButton.backgroundColor = [UIColor clearColor];
    silentAimButton.layer.borderWidth = 0.0f;
    silentAimButton.alpha = 1.0f;

    // Drag
    [silentAimButton addTarget:self
                        action:@selector(buttonDragged:withEvent:)
              forControlEvents:UIControlEventTouchDragInside];

    // Long press
    UILongPressGestureRecognizer *longPress = [[UILongPressGestureRecognizer alloc]
                                                initWithTarget:self
                                                action:@selector(handleSilentAimLongPress:)];
    longPress.minimumPressDuration = 0.5;
    [silentAimButton addGestureRecognizer:longPress];

    // TITLE
    UILabel *titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, btnW, 16)];
    titleLabel.text = @"KILL FIRE";
    titleLabel.textColor = [UIColor colorWithRed:1.0f green:0.0f blue:0.0f alpha:1.0f];
    titleLabel.font = [UIFont fontWithName:@"CourierNewPS-BoldMT" size:11];
    titleLabel.textAlignment = NSTextAlignmentCenter;
    titleLabel.backgroundColor = [UIColor clearColor];
    [silentAimButton addSubview:titleLabel];

    // Switch
    silentAimSwitch = [[UISwitch alloc] initWithFrame:CGRectZero];
    silentAimSwitch.transform = CGAffineTransformMakeScale(1.0, 1.0);
    silentAimSwitch.onTintColor = [UIColor colorWithRed:1.0f green:0.0f blue:0.0f alpha:1.0f];
    silentAimSwitch.thumbTintColor = [UIColor whiteColor];

    silentAimSwitch.frame = CGRectMake(
        (btnW - silentAimSwitch.bounds.size.width) * 0.5f,
        18,
        silentAimSwitch.bounds.size.width,
        silentAimSwitch.bounds.size.height
    );

    [silentAimSwitch addTarget:self
                        action:@selector(silentAimSwitchChanged:)
              forControlEvents:UIControlEventValueChanged];

    // تعيين الحالة من NSUserDefaults
    BOOL saved = [[NSUserDefaults standardUserDefaults] boolForKey:kSilentAimEnabled];
    [silentAimSwitch setOn:saved animated:NO];
    SilentAim = saved;  // ✅ يستخدم SilentAim مباشرة

    [silentAimButton addSubview:silentAimSwitch];

    [mainWindow addSubview:silentAimButton];
    [mainWindow bringSubviewToFront:silentAimButton];

    hasSilentAimBeenDrawn = YES;
}

- (void)removeSilentAimButton {
    if (silentAimButton) {
        [silentAimButton removeFromSuperview];
        silentAimButton = nil;
        silentAimSwitch = nil;
        hasSilentAimBeenDrawn = NO;
    }
}

- (void)silentAimSwitchChanged:(UISwitch *)sender {
    SilentAim = sender.on;  // ✅ يستخدم SilentAim مباشرة

    // حفظ الحالة في NSUserDefaults
    [[NSUserDefaults standardUserDefaults] setBool:sender.on forKey:kSilentAimEnabled];
    [[NSUserDefaults standardUserDefaults] synchronize];

    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        if (sender.on) {
            NSLog(@"✅ SilentAim Enabled");
        } else {
            NSLog(@"❌ SilentAim Disabled");
        }
    });
}



- (void)createFlyaniButton {
    if (hasFlyaniBeenDrawn) return;

    UIWindow *mainWindow = [[UIApplication sharedApplication] keyWindow];

    CGFloat btnW = 80.0f;
    CGFloat btnH = 50.0f;

    NSUserDefaults *d = [NSUserDefaults standardUserDefaults];
    CGFloat x = [d objectForKey:kFlyaniPosX] ? [d floatForKey:kFlyaniPosX] : 500;
    CGFloat y = [d objectForKey:kFlyaniPosY] ? [d floatForKey:kFlyaniPosY] : 190;

    flyaniButton = [[UIButton alloc] initWithFrame:CGRectMake(x-40, y-30, 80, 60)];
    flyaniButton.backgroundColor = [UIColor clearColor];
    flyaniButton.layer.borderWidth = 0.0f;  // ✅ بدون حدود
    flyaniButton.alpha = 1.0f;

    // Drag
    [flyaniButton addTarget:self
                    action:@selector(buttonDragged:withEvent:)
          forControlEvents:UIControlEventTouchDragInside];

    // Long press
    UILongPressGestureRecognizer *longPress = [[UILongPressGestureRecognizer alloc]
                                                initWithTarget:self
                                                action:@selector(handleFlyaniLongPress:)];
    longPress.minimumPressDuration = 0.5;
    [flyaniButton addGestureRecognizer:longPress];

    // TITLE
    UILabel *titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, btnW, 16)];
    titleLabel.text = @"V89 FLY";
    titleLabel.textColor = [UIColor colorWithRed:0.0f green:0.6f blue:1.0f alpha:1.0f]; // لون أزرق
    titleLabel.font = [UIFont fontWithName:@"CourierNewPS-BoldMT" size:11];
    titleLabel.textAlignment = NSTextAlignmentCenter;
    titleLabel.backgroundColor = [UIColor clearColor];
    [flyaniButton addSubview:titleLabel];

    // Switch
    flyaniSwitch = [[UISwitch alloc] initWithFrame:CGRectZero];
    flyaniSwitch.transform = CGAffineTransformMakeScale(1.0, 1.0);
    flyaniSwitch.onTintColor = [UIColor colorWithRed:0.0f green:0.6f blue:1.0f alpha:1.0f];
    flyaniSwitch.thumbTintColor = [UIColor whiteColor];

    flyaniSwitch.frame = CGRectMake(
        (btnW - flyaniSwitch.bounds.size.width) * 0.5f,
        18,
        flyaniSwitch.bounds.size.width,
        flyaniSwitch.bounds.size.height
    );

    [flyaniSwitch addTarget:self
                    action:@selector(flyaniSwitchChanged:)
          forControlEvents:UIControlEventValueChanged];

    // تعيين الحالة من NSUserDefaults
    BOOL saved = [[NSUserDefaults standardUserDefaults] boolForKey:kFlyaniEnabled];
    [flyaniSwitch setOn:saved animated:NO];
    Vars.SkyRiseEnabled = saved;

    [flyaniButton addSubview:flyaniSwitch];

    [mainWindow addSubview:flyaniButton];
    [mainWindow bringSubviewToFront:flyaniButton];

    hasFlyaniBeenDrawn = YES;
}



- (void)removeFlyaniButton {
    if (flyaniButton) {
        [flyaniButton removeFromSuperview];
        flyaniButton = nil;
        flyaniSwitch = nil;
        hasFlyaniBeenDrawn = NO;
    }
}


- (void)flyaniSwitchChanged:(UISwitch *)sender {
    Vars.SkyRiseEnabled = sender.on;

    // حفظ الحالة في NSUserDefaults
    [[NSUserDefaults standardUserDefaults] setBool:sender.on forKey:kFlyaniEnabled];
    [[NSUserDefaults standardUserDefaults] synchronize];

    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        if (sender.on) {
            NSLog(@"✅ Flyani Enabled");
            // هنا دير الكود ديال تفعيل Flyani
        } else {
            NSLog(@"❌ Flyani Disabled");
            // هنا دير الكود ديال تعطيل Flyani
        }
    });
}


- (void)createFlyxnxButton {
    if (hasFlyxnxBeenDrawn) return;

    UIWindow *mainWindow = [[UIApplication sharedApplication] keyWindow];

    CGFloat btnW = 80.0f;
    CGFloat btnH = 50.0f;

    NSUserDefaults *d = [NSUserDefaults standardUserDefaults];
    CGFloat x = [d objectForKey:kFlyxnxPosX] ? [d floatForKey:kFlyxnxPosX] : 90;
    CGFloat y = [d objectForKey:kFlyxnxPosY] ? [d floatForKey:kFlyxnxPosY] : 310;

    flyxnxButton = [[UIButton alloc] initWithFrame:CGRectMake(x-40, y-30, 80, 60)];
    flyxnxButton.backgroundColor = [UIColor clearColor];
    flyxnxButton.layer.borderWidth = 0.0f;
    flyxnxButton.alpha = 1.0f;

    // Drag
    [flyxnxButton addTarget:self
                        action:@selector(buttonDragged:withEvent:)
              forControlEvents:UIControlEventTouchDragInside];

    // Long press
    UILongPressGestureRecognizer *longPress = [[UILongPressGestureRecognizer alloc]
                                                initWithTarget:self
                                                action:@selector(handleFlyxnxLongPress:)];
    longPress.minimumPressDuration = 0.5;
    [flyxnxButton addGestureRecognizer:longPress];

    // TITLE
    UILabel *titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, btnW, 16)];
    titleLabel.text = @"ULTRA JU";
    titleLabel.textColor = [UIColor colorWithRed:0.0f green:0.6f blue:1.0f alpha:1.0f]; // لون برتقالي غامق
    titleLabel.font = [UIFont fontWithName:@"CourierNewPS-BoldMT" size:11];
    titleLabel.textAlignment = NSTextAlignmentCenter;
    titleLabel.backgroundColor = [UIColor clearColor];
    [flyxnxButton addSubview:titleLabel];

    // Switch
    flyxnxSwitch = [[UISwitch alloc] initWithFrame:CGRectZero];
    flyxnxSwitch.transform = CGAffineTransformMakeScale(1.0, 1.0);
    flyxnxSwitch.onTintColor = [UIColor colorWithRed:0.0f green:0.6f blue:1.0f alpha:1.0f];
    flyxnxSwitch.thumbTintColor = [UIColor whiteColor];

    flyxnxSwitch.frame = CGRectMake(
        (btnW - flyxnxSwitch.bounds.size.width) * 0.5f,
        18,
        flyxnxSwitch.bounds.size.width,
        flyxnxSwitch.bounds.size.height
    );

    [flyxnxSwitch addTarget:self
                        action:@selector(flyxnxSwitchChanged:)
              forControlEvents:UIControlEventValueChanged];

    // تعيين الحالة من NSUserDefaults
    BOOL saved = [[NSUserDefaults standardUserDefaults] boolForKey:kFlyxnxEnabled];
    [flyxnxSwitch setOn:saved animated:NO];
    Vars.flyxnx = saved;

    [flyxnxButton addSubview:flyxnxSwitch];

    [mainWindow addSubview:flyxnxButton];
    [mainWindow bringSubviewToFront:flyxnxButton];

    hasFlyxnxBeenDrawn = YES;
}


- (void)removeFlyxnxButton {
    if (flyxnxButton) {
        [flyxnxButton removeFromSuperview];
        flyxnxButton = nil;
        flyxnxSwitch = nil;
        hasFlyxnxBeenDrawn = NO;
    }
}


- (void)flyxnxSwitchChanged:(UISwitch *)sender {
    Vars.flyxnx = sender.on;

    // حفظ الحالة في NSUserDefaults
    [[NSUserDefaults standardUserDefaults] setBool:sender.on forKey:kFlyxnxEnabled];
    [[NSUserDefaults standardUserDefaults] synchronize];

    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        if (sender.on) {
            NSLog(@"✅ Flyxnx Enabled");
        } else {
            NSLog(@"❌ Flyxnx Disabled");
        }
    });
}

- (void)createFlyAirButton {
    if (hasFlyAirBeenDrawn) return;

    UIWindow *mainWindow = [[UIApplication sharedApplication] keyWindow];

    CGFloat btnW = 80.0f;
    CGFloat btnH = 50.0f;

    NSUserDefaults *d = [NSUserDefaults standardUserDefaults];
    CGFloat x = [d objectForKey:kFlyAirPosX] ? [d floatForKey:kFlyAirPosX] : 100;
    CGFloat y = [d objectForKey:kFlyAirPosY] ? [d floatForKey:kFlyAirPosY] : 270;

    flyAirButton = [[UIButton alloc] initWithFrame:CGRectMake(x-40, y-30, 80, 60)];
    flyAirButton.backgroundColor = [UIColor clearColor];
    flyAirButton.layer.borderWidth = 0.0f;
    flyAirButton.alpha = 1.0f;

    // Drag
    [flyAirButton addTarget:self
                        action:@selector(buttonDragged:withEvent:)
              forControlEvents:UIControlEventTouchDragInside];

    // Long press
    UILongPressGestureRecognizer *longPress = [[UILongPressGestureRecognizer alloc]
                                                initWithTarget:self
                                                action:@selector(handleFlyAirLongPress:)];
    longPress.minimumPressDuration = 0.5;
    [flyAirButton addGestureRecognizer:longPress];

    // TITLE
    UILabel *titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, btnW, 16)];
    titleLabel.text = @"FLYAUTO";
    titleLabel.textColor = [UIColor colorWithRed:0.3f green:0.5f blue:0.0f alpha:1.0f]; // لون سماوي
    titleLabel.font = [UIFont fontWithName:@"CourierNewPS-BoldMT" size:11];
    titleLabel.textAlignment = NSTextAlignmentCenter;
    titleLabel.backgroundColor = [UIColor clearColor];
    [flyAirButton addSubview:titleLabel];

    // Switch
    flyAirSwitch = [[UISwitch alloc] initWithFrame:CGRectZero];
    flyAirSwitch.transform = CGAffineTransformMakeScale(1.0, 1.0);
    flyAirSwitch.onTintColor = [UIColor colorWithRed:0.3f green:0.5f blue:0.0f alpha:1.0f];
    flyAirSwitch.thumbTintColor = [UIColor whiteColor];

    flyAirSwitch.frame = CGRectMake(
        (btnW - flyAirSwitch.bounds.size.width) * 0.5f,
        18,
        flyAirSwitch.bounds.size.width,
        flyAirSwitch.bounds.size.height
    );

    [flyAirSwitch addTarget:self
                        action:@selector(flyAirSwitchChanged:)
              forControlEvents:UIControlEventValueChanged];

    // تعيين الحالة من NSUserDefaults
    BOOL saved = [[NSUserDefaults standardUserDefaults] boolForKey:kFlyAirEnabled];
    [flyAirSwitch setOn:saved animated:NO];
    Vars.FlyGlider = saved;

    [flyAirButton addSubview:flyAirSwitch];

    [mainWindow addSubview:flyAirButton];
    [mainWindow bringSubviewToFront:flyAirButton];

    hasFlyAirBeenDrawn = YES;
}

- (void)removeFlyAirButton {
    if (flyAirButton) {
        [flyAirButton removeFromSuperview];
        flyAirButton = nil;
        flyAirSwitch = nil;
        hasFlyAirBeenDrawn = NO;
    }
}

- (void)flyAirSwitchChanged:(UISwitch *)sender {
    Vars.FlyGlider = sender.on;

    // حفظ الحالة في NSUserDefaults
    [[NSUserDefaults standardUserDefaults] setBool:sender.on forKey:kFlyAirEnabled];
    [[NSUserDefaults standardUserDefaults] synchronize];

    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        if (sender.on) {
            NSLog(@"✅ FlyAir Enabled");
        } else {
            NSLog(@"❌ FlyAir Disabled");
        }
    });
}

- (void)createEnablePluieButton {
    if (hasEnablePluieBeenDrawn) return;

    UIWindow *mainWindow = [[UIApplication sharedApplication] keyWindow];

    CGFloat btnW = 80.0f;
    CGFloat btnH = 50.0f;

    NSUserDefaults *d = [NSUserDefaults standardUserDefaults];
    CGFloat x = [d objectForKey:kEnablePluiePosX] ? [d floatForKey:kEnablePluiePosX] : 190;
    CGFloat y = [d objectForKey:kEnablePluiePosY] ? [d floatForKey:kEnablePluiePosY] : 250;

    enablePluieButton = [[UIButton alloc] initWithFrame:CGRectMake(x-40, y-30, 80, 60)];
    enablePluieButton.backgroundColor = [UIColor clearColor];
    enablePluieButton.layer.borderWidth = 0.0f;
    enablePluieButton.alpha = 1.0f;

    // Drag
    [enablePluieButton addTarget:self
                        action:@selector(buttonDragged:withEvent:)
              forControlEvents:UIControlEventTouchDragInside];

    // Long press
    UILongPressGestureRecognizer *longPress = [[UILongPressGestureRecognizer alloc]
                                                initWithTarget:self
                                                action:@selector(handleEnablePluieLongPress:)];
    longPress.minimumPressDuration = 0.5;
    [enablePluieButton addGestureRecognizer:longPress];

    // TITLE
    UILabel *titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, btnW, 16)];
    titleLabel.text = @"F-ATTACK";
    titleLabel.textColor = [UIColor colorWithRed:0.8f green:0.3f blue:0.0f alpha:1.0f]; // برتقالي غامق
    titleLabel.font = [UIFont fontWithName:@"CourierNewPS-BoldMT" size:11];
    titleLabel.textAlignment = NSTextAlignmentCenter;
    titleLabel.backgroundColor = [UIColor clearColor];
    [enablePluieButton addSubview:titleLabel];

    // Switch
    enablePluieSwitch = [[UISwitch alloc] initWithFrame:CGRectZero];
    enablePluieSwitch.transform = CGAffineTransformMakeScale(1.0, 1.0);
    enablePluieSwitch.onTintColor = [UIColor colorWithRed:0.8f green:0.3f blue:0.0f alpha:1.0f];
    enablePluieSwitch.thumbTintColor = [UIColor whiteColor];

    enablePluieSwitch.frame = CGRectMake(
        (btnW - enablePluieSwitch.bounds.size.width) * 0.5f,
        18,
        enablePluieSwitch.bounds.size.width,
        enablePluieSwitch.bounds.size.height
    );

    [enablePluieSwitch addTarget:self
                        action:@selector(enablePluieSwitchChanged:)
              forControlEvents:UIControlEventValueChanged];

    // تعيين الحالة من NSUserDefaults
    BOOL saved = [[NSUserDefaults standardUserDefaults] boolForKey:kEnablePluieEnabled];
    [enablePluieSwitch setOn:saved animated:NO];
    Vars.EnablePluie = saved;

    [enablePluieButton addSubview:enablePluieSwitch];

    [mainWindow addSubview:enablePluieButton];
    [mainWindow bringSubviewToFront:enablePluieButton];

    hasEnablePluieBeenDrawn = YES;
}

- (void)removeEnablePluieButton {
    if (enablePluieButton) {
        [enablePluieButton removeFromSuperview];
        enablePluieButton = nil;
        enablePluieSwitch = nil;
        hasEnablePluieBeenDrawn = NO;
    }
}

- (void)enablePluieSwitchChanged:(UISwitch *)sender {
    Vars.EnablePluie = sender.on;

    // حفظ الحالة في NSUserDefaults
    [[NSUserDefaults standardUserDefaults] setBool:sender.on forKey:kEnablePluieEnabled];
    [[NSUserDefaults standardUserDefaults] synchronize];

    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        if (sender.on) {
            NSLog(@"✅ EnablePluie Enabled");
            // هنا دير الكود ديال تفعيل EnablePluie
        } else {
            NSLog(@"❌ EnablePluie Disabled");
            // هنا دير الكود ديال تعطيل EnablePluie
        }
    });
}


- (void)handleEnablePluieLongPress:(UILongPressGestureRecognizer *)gesture {
    if (gesture.state == UIGestureRecognizerStateBegan) {
        [UIView animateWithDuration:0.3 animations:^{
            enablePluieButton.alpha = (enablePluieButton.alpha == 0.3f) ? 0.9f : 0.3f;
        }];
    }
}

- (void)createAutoUndergroundButton {
    if (hasAutoUndergroundBeenDrawn) return;

    UIWindow *mainWindow = [[UIApplication sharedApplication] keyWindow];

    CGFloat btnW = 80.0f;
    CGFloat btnH = 50.0f;

    NSUserDefaults *d = [NSUserDefaults standardUserDefaults];
    CGFloat x = [d objectForKey:kAutoUndergroundPosX] ? [d floatForKey:kAutoUndergroundPosX] : 90;
    CGFloat y = [d objectForKey:kAutoUndergroundPosY] ? [d floatForKey:kAutoUndergroundPosY] : 280;

    autoUndergroundButton = [[UIButton alloc] initWithFrame:CGRectMake(x-40, y-30, 80, 60)];
    autoUndergroundButton.backgroundColor = [UIColor clearColor];
    autoUndergroundButton.layer.borderWidth = 0.0f;
    autoUndergroundButton.alpha = 1.0f;

    // Drag
    [autoUndergroundButton addTarget:self
                        action:@selector(buttonDragged:withEvent:)
              forControlEvents:UIControlEventTouchDragInside];

    // Long press
    UILongPressGestureRecognizer *longPress = [[UILongPressGestureRecognizer alloc]
                                                initWithTarget:self
                                                action:@selector(handleAutoUndergroundLongPress:)];
    longPress.minimumPressDuration = 0.5;
    [autoUndergroundButton addGestureRecognizer:longPress];

    // TITLE
    UILabel *titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, btnW, 16)];
    titleLabel.text = @"AUTO MARK 00";
    titleLabel.textColor = [UIColor colorWithRed:0.0f green:0.6f blue:1.0f alpha:1.0f]; // لون بنفسجي فاتح
    titleLabel.font = [UIFont fontWithName:@"CourierNewPS-BoldMT" size:11];
    titleLabel.textAlignment = NSTextAlignmentCenter;
    titleLabel.backgroundColor = [UIColor clearColor];
    [autoUndergroundButton addSubview:titleLabel];

    // Switch
    autoUndergroundSwitch = [[UISwitch alloc] initWithFrame:CGRectZero];
    autoUndergroundSwitch.transform = CGAffineTransformMakeScale(1.0, 1.0);
    autoUndergroundSwitch.onTintColor = [UIColor colorWithRed:0.0f green:0.6f blue:1.0f alpha:1.0f];
    autoUndergroundSwitch.thumbTintColor = [UIColor whiteColor];

    autoUndergroundSwitch.frame = CGRectMake(
        (btnW - autoUndergroundSwitch.bounds.size.width) * 0.5f,
        18,
        autoUndergroundSwitch.bounds.size.width,
        autoUndergroundSwitch.bounds.size.height
    );

    [autoUndergroundSwitch addTarget:self
                        action:@selector(autoUndergroundSwitchChanged:)
              forControlEvents:UIControlEventValueChanged];

    // تعيين الحالة من NSUserDefaults
    BOOL saved = [[NSUserDefaults standardUserDefaults] boolForKey:kAutoUndergroundEnabled];
    [autoUndergroundSwitch setOn:saved animated:NO];
    Vars.AutoUnderground = saved;

    [autoUndergroundButton addSubview:autoUndergroundSwitch];

    [mainWindow addSubview:autoUndergroundButton];
    [mainWindow bringSubviewToFront:autoUndergroundButton];

    hasAutoUndergroundBeenDrawn = YES;
}

- (void)removeAutoUndergroundButton {
    if (autoUndergroundButton) {
        [autoUndergroundButton removeFromSuperview];
        autoUndergroundButton = nil;
        autoUndergroundSwitch = nil;
        hasAutoUndergroundBeenDrawn = NO;
    }
}

- (void)autoUndergroundSwitchChanged:(UISwitch *)sender {
    Vars.AutoUnderground = sender.on;

    // حفظ الحالة في NSUserDefaults
    [[NSUserDefaults standardUserDefaults] setBool:sender.on forKey:kAutoUndergroundEnabled];
    [[NSUserDefaults standardUserDefaults] synchronize];

    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        if (sender.on) {
            NSLog(@"✅ AutoUnderground Enabled");
        } else {
            NSLog(@"❌ AutoUnderground Disabled");
        }
    });
}


#pragma mark - Common Methods

// دالة سحب مشتركة لكلا الزرين
- (void)buttonDragged:(UIButton *)button withEvent:(UIEvent *)event {
    UITouch *touch = [[event touchesForView:button] anyObject];
    CGPoint prev = [touch previousLocationInView:button];
    CGPoint loc = [touch locationInView:button];

    button.center = CGPointMake(
        button.center.x + (loc.x - prev.x),
        button.center.y + (loc.y - prev.y)
    );

    NSUserDefaults *d = [NSUserDefaults standardUserDefaults];

    if (button == ghostButton) {
        [d setFloat:button.center.x forKey:kGhostPosX];
        [d setFloat:button.center.y forKey:kGhostPosY];
    }
if (button == enablePluieButton) {
    [d setFloat:button.center.x forKey:kEnablePluiePosX];
    [d setFloat:button.center.y forKey:kEnablePluiePosY];
}

if (button == makroButton) {
    [d setFloat:button.center.x forKey:kMakroPosX];
    [d setFloat:button.center.y forKey:kMakroPosY];
}

if (button == speedHookButton) {
    [d setFloat:button.center.x forKey:kSpeedHookPosX];
    [d setFloat:button.center.y forKey:kSpeedHookPosY];
}

if (button == teleportMarkButton) {
    [d setFloat:button.center.x forKey:kTeleportMarkPosX];
    [d setFloat:button.center.y forKey:kTeleportMarkPosY];
}

if (button == teleportWheelButton) {
    [d setFloat:button.center.x forKey:kTeleportWheelPosX];
    [d setFloat:button.center.y forKey:kTeleportWheelPosY];
}

    if (button == teleKillButton) {
        [d setFloat:button.center.x forKey:kTeleKillPosX];
        [d setFloat:button.center.y forKey:kTeleKillPosY];
    }

    if (button == ninjaButton) {
    [d setFloat:button.center.x forKey:kNinjaPosX];
    [d setFloat:button.center.y forKey:kNinjaPosY];
}

if (button == speedTimeButton) {
    [d setFloat:button.center.x forKey:kSpeedTimePosX];
    [d setFloat:button.center.y forKey:kSpeedTimePosY];
}

    if (button == upflyButton) {
    [d setFloat:button.center.x forKey:kUpflyPosX];
    [d setFloat:button.center.y forKey:kUpflyPosY];
}



 if (button == aiButton) {
    [d setFloat:button.center.x forKey:kAiPosX];
    [d setFloat:button.center.y forKey:kAiPosY];
}

if (button == enableRadarTLYButton) {
    [d setFloat:button.center.x forKey:kEnableRadarTLYPosX];
    [d setFloat:button.center.y forKey:kEnableRadarTLYPosY];
}

  if (button == underKillButton) {
    [d setFloat:button.center.x forKey:kUnderKillPosX];
    [d setFloat:button.center.y forKey:kUnderKillPosY];
}

if (button == enableTLYButton) {
    [d setFloat:button.center.x forKey:kEnableTLYPosX];
    [d setFloat:button.center.y forKey:kEnableTLYPosY];
}
 
 if (button == armButton) {
    [d setFloat:button.center.x forKey:kArmPosX];
    [d setFloat:button.center.y forKey:kArmPosY];
}

 if (button == flyAultraButton) {
    [d setFloat:button.center.x forKey:kFlyAultraPosX];
    [d setFloat:button.center.y forKey:kFlyAultraPosY];
}

 if (button == flyButton) {
    [d setFloat:button.center.x forKey:kFlyPosX];
    [d setFloat:button.center.y forKey:kFlyPosY];
}

if (button == flyxnxButton) {
    [d setFloat:button.center.x forKey:kFlyxnxPosX];
    [d setFloat:button.center.y forKey:kFlyxnxPosY];
}

if (button == mapButton) {
    [d setFloat:button.center.x forKey:kMapPosX];
    [d setFloat:button.center.y forKey:kMapPosY];
}

if (button == enableCrossPatrolButton) {
    [d setFloat:button.center.x forKey:kEnableCrossPatrolPosX];
    [d setFloat:button.center.y forKey:kEnableCrossPatrolPosY];
}

if (button == autoMapButton) {
    [d setFloat:button.center.x forKey:kAutoMapPosX];
    [d setFloat:button.center.y forKey:kAutoMapPosY];
}


if (button == flyAirButton) {
    [d setFloat:button.center.x forKey:kFlyAirPosX];
    [d setFloat:button.center.y forKey:kFlyAirPosY];
}


if (button == autoTLYButton) {
    [d setFloat:button.center.x forKey:kAutoTLYPosX];
    [d setFloat:button.center.y forKey:kAutoTLYPosY];
}

if (button == aimkillTestV2Button) {
    [d setFloat:button.center.x forKey:kAimkillTestV2PosX];
    [d setFloat:button.center.y forKey:kAimkillTestV2PosY];
}

if (button == flyaniButton) {
    [d setFloat:button.center.x forKey:kFlyaniPosX];
    [d setFloat:button.center.y forKey:kFlyaniPosY];
}

if (button == autoCrossPatrolButton) {
    [d setFloat:button.center.x forKey:kAutoCrossPatrolPosX];
    [d setFloat:button.center.y forKey:kAutoCrossPatrolPosY];
}



if (button == skyLaunchButton) {
    [d setFloat:button.center.x forKey:kSkyLaunchPosX];
    [d setFloat:button.center.y forKey:kSkyLaunchPosY];
}

if (button == flyUltraButton) {
    [d setFloat:button.center.x forKey:kFlyUltraPosX];
    [d setFloat:button.center.y forKey:kFlyUltraPosY];
}

if (button == autoTelekillButton) {
    [d setFloat:button.center.x forKey:kAutoTelekillPosX];
    [d setFloat:button.center.y forKey:kAutoTelekillPosY];
}

if (button == aimKillButton) {
    [d setFloat:button.center.x forKey:kAimKillPosX];
    [d setFloat:button.center.y forKey:kAimKillPosY];
}

if (button == autoUndergroundButton) {
    [d setFloat:button.center.x forKey:kAutoUndergroundPosX];
    [d setFloat:button.center.y forKey:kAutoUndergroundPosY];
}

if (button == autoFireButton) {
    [d setFloat:button.center.x forKey:kAutoFirePosX];
    [d setFloat:button.center.y forKey:kAutoFirePosY];
}

if (button == silentAimButton) {
    [d setFloat:button.center.x forKey:kSilentAimPosX];
    [d setFloat:button.center.y forKey:kSilentAimPosY];
}

    [d synchronize];
}


// معالج النقر الطويل لـ Ghost
- (void)handleGhostLongPress:(UILongPressGestureRecognizer *)gesture {
    if (gesture.state == UIGestureRecognizerStateBegan) {
        [UIView animateWithDuration:0.3 animations:^{
            ghostButton.alpha = (ghostButton.alpha == 0.3f) ? 0.9f : 0.3f;
        }];
    }
}

// معالج النقر الطويل لـ TeleKill
- (void)handleTeleKillLongPress:(UILongPressGestureRecognizer *)gesture {
    if (gesture.state == UIGestureRecognizerStateBegan) {
        [UIView animateWithDuration:0.3 animations:^{
            teleKillButton.alpha = (teleKillButton.alpha == 0.3f) ? 0.9f : 0.3f;
        }];
    }
}



- (void)handleAutoFireLongPress:(UILongPressGestureRecognizer *)gesture {
    if (gesture.state == UIGestureRecognizerStateBegan) {
        [UIView animateWithDuration:0.3 animations:^{
            autoFireButton.alpha = (autoFireButton.alpha == 0.3f) ? 0.9f : 0.3f;
        }];
    }
}


- (void)handleSilentAimLongPress:(UILongPressGestureRecognizer *)gesture {
    if (gesture.state == UIGestureRecognizerStateBegan) {
        [UIView animateWithDuration:0.3 animations:^{
            silentAimButton.alpha = (silentAimButton.alpha == 0.3f) ? 0.9f : 0.3f;
        }];
    }
}

// معالج النقر الطويل لـ UnderKill
- (void)handleUnderKillLongPress:(UILongPressGestureRecognizer *)gesture {
    if (gesture.state == UIGestureRecognizerStateBegan) {
        [UIView animateWithDuration:0.3 animations:^{
            underKillButton.alpha = (underKillButton.alpha == 0.3f) ? 0.9f : 0.3f;
        }];
    }
}


- (void)handleAutoUndergroundLongPress:(UILongPressGestureRecognizer *)gesture {
    if (gesture.state == UIGestureRecognizerStateBegan) {
        [UIView animateWithDuration:0.3 animations:^{
            autoUndergroundButton.alpha = (autoUndergroundButton.alpha == 0.3f) ? 0.9f : 0.3f;
        }];
    }
}

- (void)handleFlyAirLongPress:(UILongPressGestureRecognizer *)gesture {
    if (gesture.state == UIGestureRecognizerStateBegan) {
        [UIView animateWithDuration:0.3 animations:^{
            flyAirButton.alpha = (flyAirButton.alpha == 0.3f) ? 0.9f : 0.3f;
        }];
    }
}


- (void)handleFlyxnxLongPress:(UILongPressGestureRecognizer *)gesture {
    if (gesture.state == UIGestureRecognizerStateBegan) {
        [UIView animateWithDuration:0.3 animations:^{
            flyxnxButton.alpha = (flyxnxButton.alpha == 0.3f) ? 0.9f : 0.3f;
        }];
    }
}

- (void)handleFlyaniLongPress:(UILongPressGestureRecognizer *)gesture {
    if (gesture.state == UIGestureRecognizerStateBegan) {
        [UIView animateWithDuration:0.3 animations:^{
            flyaniButton.alpha = (flyaniButton.alpha == 0.3f) ? 0.9f : 0.3f;
        }];
    }
}

- (void)handleAimKillLongPress:(UILongPressGestureRecognizer *)gesture {
    if (gesture.state == UIGestureRecognizerStateBegan) {
        [UIView animateWithDuration:0.3 animations:^{
            aimKillButton.alpha = (aimKillButton.alpha == 0.3f) ? 0.9f : 0.3f;
        }];
    }
}


// معالج النقر الطويل لـ AI
- (void)handleAILongPress:(UILongPressGestureRecognizer *)gesture {
    if (gesture.state == UIGestureRecognizerStateBegan) {
        [UIView animateWithDuration:0.3 animations:^{
            aiButton.alpha = (aiButton.alpha == 0.3f) ? 0.9f : 0.3f;
        }];
    }
}

// معالج النقر الطويل لـ FLY
- (void)handleflyLongPress:(UILongPressGestureRecognizer *)gesture {
    if (gesture.state == UIGestureRecognizerStateBegan) {
        [UIView animateWithDuration:0.3 animations:^{
            flyButton.alpha = (flyButton.alpha == 0.3f) ? 0.9f : 0.3f;
        }];
    }
}

// Ninja
// معالج النقر الطويل لـ NINJA
- (void)handleNinjaLongPress:(UILongPressGestureRecognizer *)gesture {
    if (gesture.state == UIGestureRecognizerStateBegan) {
        [UIView animateWithDuration:0.3 animations:^{
            ninjaButton.alpha = (ninjaButton.alpha == 0.3f) ? 0.9f : 0.3f;
        }];
    }
}
//Ninja
// معالج النقر الطويل لـ UPFLY
- (void)handleUpflyLongPress:(UILongPressGestureRecognizer *)gesture {
    if (gesture.state == UIGestureRecognizerStateBegan) {
        [UIView animateWithDuration:0.3 animations:^{
            upflyButton.alpha = (upflyButton.alpha == 0.3f) ? 0.9f : 0.3f;
        }];
    }
}

// معالج النقر الطويل لـ MAP
- (void)handleMapLongPress:(UILongPressGestureRecognizer *)gesture {
    if (gesture.state == UIGestureRecognizerStateBegan) {
        [UIView animateWithDuration:0.3 animations:^{
            mapButton.alpha = (mapButton.alpha == 0.3f) ? 0.9f : 0.3f;
        }];
    }
}

- (void)handleSkyLaunchLongPress:(UILongPressGestureRecognizer *)gesture {
    if (gesture.state == UIGestureRecognizerStateBegan) {
        [UIView animateWithDuration:0.3 animations:^{
            skyLaunchButton.alpha = (skyLaunchButton.alpha == 0.3f) ? 0.9f : 0.3f;
        }];
    }
}



- (void)handleFlyUltraLongPress:(UILongPressGestureRecognizer *)gesture {
    if (gesture.state == UIGestureRecognizerStateBegan) {
        [UIView animateWithDuration:0.3 animations:^{
            flyUltraButton.alpha = (flyUltraButton.alpha == 0.3f) ? 0.9f : 0.3f;
        }];
    }
}



- (void)handleAutoTelekillLongPress:(UILongPressGestureRecognizer *)gesture {
    if (gesture.state == UIGestureRecognizerStateBegan) {
        [UIView animateWithDuration:0.3 animations:^{
            autoTelekillButton.alpha = (autoTelekillButton.alpha == 0.3f) ? 0.9f : 0.3f;
        }];
    }
}

- (void)handleAutoMapLongPress:(UILongPressGestureRecognizer *)gesture {
    if (gesture.state == UIGestureRecognizerStateBegan) {
        [UIView animateWithDuration:0.3 animations:^{
            autoMapButton.alpha = (autoMapButton.alpha == 0.3f) ? 0.9f : 0.3f;
        }];
    }
}



#pragma mark - Interaction

- (void)updateIOWithTouchEvent:(UIEvent *)event {
    UITouch *anyTouch = event.allTouches.anyObject;
    CGPoint touchLocation = [anyTouch locationInView:self.view];
    ImGuiIO &io = ImGui::GetIO();
    io.AddMousePosEvent(touchLocation.x, touchLocation.y);

    BOOL hasActiveTouch = NO;
    for (UITouch *touch in event.allTouches) {
        if (touch.phase != UITouchPhaseEnded && touch.phase != UITouchPhaseCancelled) {
            hasActiveTouch = YES;
            break;
        }
    }
    io.AddMouseButtonEvent(0, hasActiveTouch);
}

- (void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    [self updateIOWithTouchEvent:event];
}

- (void)touchesMoved:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    [self updateIOWithTouchEvent:event];
}

- (void)touchesCancelled:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    [self updateIOWithTouchEvent:event];
}

- (void)touchesEnded:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    [self updateIOWithTouchEvent:event];
}
#pragma mark - MTKViewDelegate


// دالة drawInMTKView مع التصميم الجديد فقط
- (void)drawInMTKView:(MTKView*)view
{

static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        Expiry_Init();
        IL2Cpp::Attach();
        game_sdk->init();
        NSLog(@"[IVAN] IL2Cpp Attached + game_sdk initialized");
    });
    if (Expiry_IsExpired()) {
        Expiry_SilentlyKill();
        SILENT_KILL();
        return;
    }
    // Hada dyal Streamer Mode
    hideRecordTextfield.secureTextEntry = Vars.StreamerMode;

    ImGuiIO& io = ImGui::GetIO();
    io.DisplaySize.x = view.bounds.size.width;
    io.DisplaySize.y = view.bounds.size.height;

    CGFloat framebufferScale = view.window.screen.nativeScale ?: UIScreen.mainScreen.nativeScale;
    io.DisplayFramebufferScale = ImVec2(framebufferScale, framebufferScale);
    io.DeltaTime = 1 / float(view.preferredFramesPerSecond ?: 60);

    id<MTLCommandBuffer> commandBuffer = [self.commandQueue commandBuffer];

    // Interaction control
    if (MenDeal == true) {
        [self.view setUserInteractionEnabled:YES];
        [self.view.superview setUserInteractionEnabled:YES];
        if (menuTouchView) [menuTouchView setUserInteractionEnabled:YES];
    } else {
        [self.view setUserInteractionEnabled:NO];
        [self.view.superview setUserInteractionEnabled:NO];
        if (menuTouchView) [menuTouchView setUserInteractionEnabled:NO];
    }

    MTLRenderPassDescriptor* renderPassDescriptor = view.currentRenderPassDescriptor;
    if (renderPassDescriptor != nil)
    {
        id <MTLRenderCommandEncoder> renderEncoder = [commandBuffer renderCommandEncoderWithDescriptor:renderPassDescriptor];
        [renderEncoder pushDebugGroup:@(oxorany("RIOSSA_FIXED_UI"))];

        ImGui_ImplMetal_NewFrame(renderPassDescriptor);
        ImGui::NewFrame();

        Sniffer_Draw();

       if (MenDeal)
        {
            // HJEM L-WINDOW (Fix size bach may-t-khchach dakchi)
            const float WIN_W = 480.0f;
            const float WIN_H = 340.0f;
            const float SIDEBAR_W = 76.0f;
            const float TITLE_H = 38.0f; // L-fouqani fin "KAPI"
            const float STATUS_H = 26.0f; // L-tehtani fin l-magana

            ImGui::SetNextWindowPos(ImVec2((io.DisplaySize.x - WIN_W) * 0.5f, (io.DisplaySize.y - WIN_H) * 0.5f), ImGuiCond_Once);
            ImGui::SetNextWindowSize(ImVec2(WIN_W, WIN_H));
            
            // --- HNA L-MUCHIL: Hayedna NoTitleBar bash dik "RIOSSA" dyal ImGui thid ---
            ImGui::PushStyleVar(ImGuiStyleVar_WindowPadding, ImVec2(0, 0));
            ImGui::Begin("##MainUI", &MenDeal, ImGuiWindowFlags_NoTitleBar | ImGuiWindowFlags_NoResize | ImGuiWindowFlags_NoScrollbar | ImGuiWindowFlags_NoScrollWithMouse);

            ImDrawList* dl = ImGui::GetWindowDrawList();
            ImVec2 p = ImGui::GetWindowPos();

            // 1. CUSTOM TITLE BAR (Hadak li fih KAPI o Version)
            dl->AddRectFilledMultiColor(p, ImVec2(p.x + WIN_W, p.y + TITLE_H),
                                        IM_COL32(22, 27, 38, 255), IM_COL32(30, 37, 56, 255),
                                        IM_COL32(30, 37, 56, 255), IM_COL32(22, 27, 38, 255));
            dl->AddLine(ImVec2(p.x, p.y + TITLE_H), ImVec2(p.x + WIN_W, p.y + TITLE_H), IM_COL32(30, 42, 64, 255));

            // Badge KAPI
            dl->AddRectFilled(ImVec2(p.x + 14, p.y + 10), ImVec2(p.x + 70, p.y + 28), IM_COL32(45, 110, 245, 40), 3.0f);
            dl->AddText(ImVec2(p.x + 20, p.y + 13), IM_COL32(45, 110, 245, 255), (oxorany("BS")));


          // 1. Jib l-string men l-dashboard (Section: STRINGS)
const char *sal = oxorany("BLACKSWORD 1.135.1");

// 2. F7as l-7ala
ImU32 titleColor;

if (!sal) {
    // 🔴 Ila malqahx (NULL) ghadi ytl3 had l-msg b l-7mer
    sal = oxorany("BLACKSWORD");
    titleColor = IM_COL32(239, 68, 68, 255); // أحمر
} else {
    // ⚪ Ila lqah rah fih dak l-3onwan li derti f l-API
    titleColor = IM_COL32(200, 212, 232, 255); // اللون الأصلي
}

// 3. Affichi f ImGui
dl->AddText(ImVec2(p.x + 80, p.y + 13), titleColor, sal);

            
dl->AddCircleFilled
(ImVec2(p.x + WIN_W - 75, p.y + 17),
                                    3.0f, IM_COL32(34, 197, 94, 255));



// 1. Jib l-string men l-dashboard (Section: STRINGS)
const char *val = oxorany("|| ONLINE");

// 2. F7as l-7ala: ila malqahx (NULL) kaykon OFFLINE b l-7mer, ila lqah kayaffichi ONLINE b l-khder
ImU32 textColor;

if (!val) {
    val = oxorany("|| OFFLINE");
    textColor = IM_COL32(239, 68, 68, 255); // 🔴 أحمر (Offline)
} else {
    // val rah fih "|| ONLINE" li ktbti f l-dashboard
    textColor = IM_COL32(34, 197, 94, 255); // 🟢 أخضر (Online)
}

// 3. Affichi f ImGui
dl->AddText(ImVec2(p.x + WIN_W - 75, p.y + 13), textColor, val);

// 2. SIDEBAR
            ImGui::SetCursorPos(ImVec2(0, TITLE_H));
            ImGui::PushStyleColor(ImGuiCol_ChildBg, ImVec4(0.04f, 0.05f, 0.08f, 1.0f));
            ImGui::BeginChild("##sidebar", ImVec2(SIDEBAR_W, WIN_H - TITLE_H - STATUS_H), false);
            {
                ImVec2 tabSz = ImVec2(58, 58);
                ImGui::SetCursorPos(ImVec2(9, 12));
                if (SidebarTabButton(oxorany("AIM"), 0, currentSideTab, tabSz)) currentSideTab = 0;
                ImGui::SetCursorPosX(9);
                if (SidebarTabButton(oxorany("ESP"), 1, currentSideTab, tabSz)) currentSideTab = 1;
                ImGui::SetCursorPosX(9);
                
                if (SidebarTabButton(oxorany("MISC"), 2, currentSideTab, tabSz)) currentSideTab = 2;
                ImGui::SetCursorPosX(9);
                if (SidebarTabButton(oxorany("INFO"), 3, currentSideTab, tabSz)) currentSideTab = 3;
            }
            ImGui::EndChild();
            ImGui::PopStyleColor();

            // 3. CONTENT AREA
            ImGui::SameLine(0, 0);
            ImGui::BeginChild("##content", ImVec2(WIN_W - SIDEBAR_W, WIN_H - TITLE_H - STATUS_H), false);


ImGui::PopStyleVar();           
            
auto SectionTitle = [](const char* t) {
                ImGui::PushStyleColor(ImGuiCol_Text, ImVec4(0.48f, 0.54f, 0.67f, 1.0f));
                ImGui::TextUnformatted(t);
                ImGui::PopStyleColor();
                // line after
                ImVec2 p = ImGui::GetCursorScreenPos();
                float  w = ImGui::GetContentRegionAvail().x;
                ImGui::GetWindowDrawList()->AddLine(p, ImVec2(p.x+w, p.y),
                    IM_COL32(30, 42, 64, 255), 1.0f);
                ImGui::Spacing();
                ImGui::Spacing();
            };

            // Row helper: label on left, control pushed right
            auto RowLabel = [](const char* lbl){
    ImGui::AlignTextToFramePadding();
    ImGui::PushStyleColor(ImGuiCol_Text, ImVec4(0.78f, 0.83f, 0.91f, 1.0f));
    ImGui::TextUnformatted(lbl);
    ImGui::PopStyleColor();
    float avail = ImGui::GetContentRegionAvail().x;
    ImGui::SameLine(avail - 165.0f);
};
            // ─── ROW SEPARATOR helper ───
            auto RowSep = [](){
                ImVec2 p = ImGui::GetCursorScreenPos();
                float  w = ImGui::GetContentRegionAvail().x;
                ImGui::GetWindowDrawList()->AddLine(
                    ImVec2(p.x, p.y), ImVec2(p.x+w, p.y),
                    IM_COL32(26, 32, 53, 255), 1.0f);
                ImGui::Dummy(ImVec2(0, 1));
            };




            // باقي المحتوى يبقى كما هو...
             if (currentSideTab == 0)
            {
ImGui::Spacing();
ImGui::Spacing();
                SectionTitle(oxorany("|| Enable | Aimbot"));
                ImGui::Spacing();

ImGui::Checkbox(oxorany("Enable Cheats"), &Vars.Enable);




 ImGui::Checkbox(oxorany("Enable Aimbot"), &Vars.Aimbot);

ImGui::Separator(); 
//ImGui::Checkbox(oxorany("Glidd"), &b_FlyUp);

//ImGui::Checkbox(oxorany("SoldGil"), &b_EnableGliderFly);
//b_EnableGliderFly = true;
//bool b_FlyUp = false;

//ImGui::Spacing();


SAVE_CHECKBOX(oxorany("KILL FIRE"), ShowSilentAim, @"show_silent");



// 1. Jib l-key men l-dashboard (b l-key: SPEDKEY)
const char *isOnlineKey = oxorany("1");

if (isOnlineKey != nullptr) 
{
    // ==========================================
    // 🟢 ILA KAN ONLINE: Affichi l-slider 3adi
    // ==========================================

    // Kay-redha 1.50f mlli y-koun yallah t-fta7
    static bool wasOffline = true;
    if (wasOffline) {
        spedfloat = 1.50f;
        wasOffline = false;
    }

    // --- Rsem l-Buttons w l-Slider ---
    ImGui::PushID(oxorany("SPED FLOATT"));

    if (ImGui::Button(oxorany("_"), ImVec2(40, 25))) {
        spedfloat -= 0.01f;
        if (spedfloat < 0.0f) spedfloat = 0.0f;
    }

    ImGui::SameLine();

    // SliderFloat
    ImGui::SliderFloat(oxorany("SPEEDHOOK"), &spedfloat, 0.0f, 5.0f, "%.2f");

    ImGui::PopID();
} 
else 
{
    // ==========================================
    // 🔴 ILA KAN OFFLINE: Forcer 0.0f w mat-biyen walou
    // ==========================================
    spedfloat = 0.0f;
}


//static bool wasEnabled = false;

//SAVE_CHECKBOX(oxorany("FAST FIR"), Vars.ShowSpeedHook, @"show_fastfir");






ImGui::PushID("SPED VITS");

if (ImGui::Button(oxorany("<"), ImVec2(40, 25))) {
    Vars.SpeedMultiplier -= 0.00001f;
    if (Vars.SpeedMultiplier < 0.0f) Vars.SpeedMultiplier = 0.0f;

}

ImGui::SameLine();

SAVE_SLIDER_FLOAT(oxorany("MAX VIT SPEED"), Vars.SpeedMultiplier, 0.0f, 1.0f, "%.5f", @"Vars.SpeedMultiplier");

ImGui::PopID();


/*

// 🔵 ON (تشعل)
if (Vars.SpeedHook && !wasEnabled) {

            //spedfloat = ajisped;  // إيلا شعل كيرجع 0.1
            fastr = true;



    JRMemoryEngine engine = JRMemoryEngine(mach_task_self());
    AddrRange range = {0x100000000, 0x160000000};

    uint64_t search = 4397530849764387586;
    engine.JRScanMemory(range, &search, JR_Search_Type_ULong);

    auto results = engine.getAllResults();

    // ⭐ هنا السر
    speedAddresses = results;
    speedAddressesFound = true;

    uint64_t modify = 4397530849729900000;
    for (size_t i = 0; i < results.size(); i++) {
        engine.JRWriteMemory((unsigned long long)(results[i]), &modify, JR_Search_Type_ULong);
    }

    wasEnabled = true;
}

// 🔴 OFF (تطفي)
if (!Vars.SpeedHook && wasEnabled) {

            //spedfloat = ajisped;  // إيلا طفا كيرجع للقيمة الأصلية 1.2
            fastr = false;

    [self deactivateSpeedX100];  // يرجع القيم الأصلية
    wasEnabled = false;
}

*/
//ImGui::SliderFloat(oxorany("SPEEDJRA"), &ajisped, 0.0f, 10.0f, "%.2f");

//ajisped



















 
//SAVE_CHECKBOX(oxorany("Auto Fire"), Vars.ShowAutoFire, @"show_autofire");

/*


static bool wasEnabled = false;

ImGui::Checkbox(oxorany("FAST FIRE"), &Vars.SpeedHook);

// 🔵 ON (تشعل)
if (Vars.SpeedHook && !wasEnabled) {
    JRMemoryEngine engine = JRMemoryEngine(mach_task_self());
    AddrRange range = {0x100000000, 0x160000000};

    uint64_t search = 4397530849764387586;
    engine.JRScanMemory(range, &search, JR_Search_Type_ULong);

    auto results = engine.getAllResults();

    speedAddresses = results;
    speedAddressesFound = true;

    uint64_t modify = 4397530849735000000;
    for (size_t i = 0; i < results.size(); i++) {
        engine.JRWriteMemory((unsigned long long)(results[i]), &modify, JR_Search_Type_ULong);
    }

    wasEnabled = true;
}

// 🔴 OFF (تطفي)
if (!Vars.SpeedHook && wasEnabled) {
    [self deactivateSpeedX100];  // يرجع القيم الأصلية
    wasEnabled = false;
}





ImGui::PushID("SPED VITS");

if (ImGui::Button(oxorany("<"), ImVec2(40, 25))) {
    Vars.SpeedMultiplier -= 0.001f;
    if (Vars.SpeedMultiplier < 0.0f) Vars.SpeedMultiplier = 0.0f;
    [[NSUserDefaults standardUserDefaults] setFloat:Vars.SpeedMultiplier forKey:@"tele_SpeedMultiplier"];
}

ImGui::SameLine();

SAVE_SLIDER_FLOAT(oxorany("MAX VIT SPEED"), Vars.SpeedMultiplier, 0.0f, 1.0f, "%.3f", @"tele_SpeedMultiplier");

ImGui::PopID();

*/


// ImGui::Text(oxorany("SPEED JRMEMORY"));





/*






// 1. تعريف المتغيرات (حطهم فـ أول الملف برا ديال الـ Loop)
static bool speedChecked = false;   // هادي اللي شادة الحالة ديال الـ Checkbox واش ON ولا OFF
static bool lastSpeedState = false;  // هادي باش نعرفوا واش المستخدم عاد دابا بدل الحالة

// 2. وسط الـ ImGui Render Loop (فين كترسم الـ Menu):
if (ImGui::Checkbox("FAST FIRE", &speedChecked)) {
    // هاد الـ if كتخدم *فقط* ملي المستخدم كيكليكي على الـ Checkbox ويبدل الحالة ديالها
    if (speedChecked != lastSpeedState) {
        
        // تبديل قيمة الـ float على حساب الحالة ديال الـ Checkbox
        if (speedChecked) {
            spedfloat = 0.2f;  // إيلا شعل كيرجع 0.1
            fastr = true;

        } else {
            spedfloat = 1.5f;  // إيلا طفا كيرجع للقيمة الأصلية 1.2
            fastr = false;
        }


        
        // كانديروا الخدمة فـ Thread بوحدو باش الـ Menu ما تـ-freeze-يش أثناء الـ Scan
        dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
            JRMemoryEngine engine(mach_task_self());
            AddrRange range = { 0x100000000, 0x160000000 };

            if (speedChecked) {
                // ------------ [ الـ ACTIVE: بحال هاديك ديال h5gg.searchNumber ] ------------
                uint64_t searchNumber = 4397530849764387586ULL;
                engine.JRScanMemory(range, &searchNumber, JR_Search_Type_ULong);
                std::vector<void*> results = engine.getAllResults();

                uint64_t newValue = 4397530849735000000ULL;
                for (void* addr : results) {
                    uint64_t address = reinterpret_cast<uint64_t>(addr);
                    engine.JRWriteMemory(address, &newValue, JR_Search_Type_ULong);
                }
                
            } else {
                // ------------ [ الـ DESACTIVE (الـ CLEAR): يرجع القيمة الأصلية ] ------------
                uint64_t searchNumber = 4397530849735000000ULL; 
                engine.JRScanMemory(range, &searchNumber, JR_Search_Type_ULong);
                std::vector<void*> results = engine.getAllResults();

                uint64_t originalValue = 4397530849764387586ULL; 
                for (void* addr : results) {
                    uint64_t address = reinterpret_cast<uint64_t>(addr);
                    engine.JRWriteMemory(address, &originalValue, JR_Search_Type_ULong);
                }
            }
            
            // نـ-update-يو الـ State الأخيرة
            lastSpeedState = speedChecked;
        });
    }
}

*/


             
         //   ImGui::Separator();
/*



ImGui::Checkbox(oxorany("SilentAim"), &SilentAim);
 
ImGui::Checkbox(oxorany("AUTO FIRE "), &Vars.AutoFire);



static bool wasEnabled = false;

ImGui::Checkbox(oxorany("FAST FIRE"), &Vars.SpeedHook);

// 🔵 ON (تشعل)
if (Vars.SpeedHook && !wasEnabled) {
    JRMemoryEngine engine = JRMemoryEngine(mach_task_self());
    AddrRange range = {0x100000000, 0x160000000};

    uint64_t search = 4397530849764387586;
    engine.JRScanMemory(range, &search, JR_Search_Type_ULong);

    auto results = engine.getAllResults();

    speedAddresses = results;
    speedAddressesFound = true;

    uint64_t modify = 4397530849735000000;
    for (size_t i = 0; i < results.size(); i++) {
        engine.JRWriteMemory((unsigned long long)(results[i]), &modify, JR_Search_Type_ULong);
    }

    wasEnabled = true;
}

// 🔴 OFF (تطفي)
if (!Vars.SpeedHook && wasEnabled) {
    [self deactivateSpeedX100];  // يرجع القيم الأصلية
    wasEnabled = false;
}

                           ImGui::Checkbox(oxorany("CheckIsVisible"), &CheckWall1);

*/

                //SAVE_CHECKBOX(oxorany("AIM KILL"), Vars.ShowAimKill, @"show_aimkill")

//ImGui::SliderFloat(oxorany("AIM KILL"), &Vars.oimkill, 0.0f, 10.0f, "%.4f");
              // ImGui::Spacing();

                //ImGui::Checkbox(oxorany("Poff"), &Vars.POFFNNMOOBM);
                //ImGui::Spacing();

                //ImGui::Checkbox(oxorany("SoW Dmg"), &Vars.SowDamage);
                //ImGui::Spacing();

                //ImGui::Checkbox(oxorany("AUTO FIRE"), &Vars.AutoFire);


//ImGui::Checkbox(oxorany("AUTO WEAPON"), &AutoDoubleAWM);

//ImGui::Checkbox(oxorany("HAHAH"), &armEnabled);

//armEnabled

SAVE_CHECKBOX(oxorany("AUTO WEAPON"), Vars.ShowARMButton, @"show_arm");


//ImGui::SliderFloat(oxorany("Vitess SwapWeapon"), &Vars.AutoSawp, 0.0f, 1000.0f, "%.0f "); 



//AutoSawp
//AutoDoubleAWM
                ImGui::Separator();

//ImGui::Checkbox(oxorany("AUTO NEW"), &Vars.MultiTarget);

SAVE_CHECKBOX(oxorany("AUTO NEW"), Vars.MultiTarget, @"auto_c");

ImGui::SliderInt(oxorany("AUTO [SPED]"), &Vars.SwitchSpeed, 1, 30);



//SAVE_CHECKBOX(oxorany("MOD STREAM"), StreamerMode, @"stream_mode");








//ImGui::SliderInt(oxorany("Turbo Multiplier"), &Vars.TurboMultiplier, 1, 30);

ImGui::Separator();
                ImGui::Checkbox(oxorany("Ignore Knocked"), &Vars.IgnoreKnocked);

               


                ImGui::Checkbox(oxorany("Aim Wukong"), &Vars.skipwall);
                ImGui::Spacing();
                ImGui::Checkbox(oxorany("Fast Reload"), &Vars.FastReload);
                ImGui::Spacing();
                
                ImGui::Checkbox(oxorany("No Recoil"), &Norecoil);
                ImGui::Spacing();
                ImGui::Checkbox(oxorany("Ignore Visibility Check"), &Vars.VisibleCheck);
                ImGui::Spacing();
                
                ImGui::Combo(oxorany("Aim Direction"), &Vars.AimWhen, Vars.dir, 4);
                ImGui::Combo(oxorany("Target"), &Vars.AimHitbox, Vars.aimHitboxes, 3);
                ImGui::Combo(oxorany("Aim Style"), &Vars.aimMode, Vars.aimmode, IM_ARRAYSIZE(Vars.aimmode));

                ImGui::Spacing();
                ImGui::Checkbox(oxorany("Show Fov Circle"), &Vars.isAimFov);
                ImGui::Spacing();
                ImGui::SliderFloat(oxorany("Aim Fov"), &Vars.AimFov, 0.0f, 500.0f, "%.0f");
                ImGui::Spacing();
                ImGui::Checkbox(oxorany("FOV Glow"), &Vars.fovaimglow);

                ImGui::Separator();
            
                SAVE_CHECKBOX(oxorany("AIMKILL V1"), AimkillSendEnabled, @"aimkill_send");
              //  SAVE_CHECKBOX(oxorany("SAFE AIMKILL"), SafeAimkillEnabled, @"safe_aimkill");
                //SAVE_CHECKBOX(oxorany("HIT FLY ON KILL"), HitFlyOnKillEnabled, @"hitfly_onkill");
               // SAVE_CHECKBOX(oxorany("BODY KILL"), AimkillBodyEnabled, @"aimkill_body");
                //SAVE_CHECKBOX(oxorany("BODY SILENT AIM"), BodySilentAimEnabled, @"aimkill_body_silent");
                //SAVE_CHECKBOX(oxorany("AIMKILL FIRING"), AimkillFiringEnabled, @"aimkill_firing");
                SAVE_CHECKBOX(oxorany("AIMKILL V2"), AimkillBrutalEnabled, @"aimkill_brutal");
               // SAVE_CHECKBOX(oxorany("AUTO SWITCH"), AimkillSendAutoSwitchEnabled, @"aimkill_autoswitch");



                //SAVE_CHECKBOX(oxorany("COVER PULL"), AimkillSendCoverPullEnabled, @"aimkill_coverpull");
                SAVE_CHECKBOX(oxorany("AIMKILL V3"), AimkillEnabled, @"aimkill_v2");


//ImGui::Checkbox(oxorany("AimKill Take"),   &Vars.AimKillTake);
SAVE_CHECKBOX(oxorany("AIMKILL SEND (360) "), Vars.ShowAimkillTestV2, @"show_aimkilltestv2");

SAVE_CHECKBOX(oxorany("ANTI-AIMKILL"), AntiVars.AntiAimKill, @"AntiVars.AntiAimKill");


//ImGui::SliderFloat(oxorany("FORCE 360"), &Vars.RotForce, 0.0f, 500.0f, "%.0f");

//RotForce

/*
bool AK_Aimkillsend   = false;
bool AK_SafeSilentAim = false;
bool AK_EnableESP     = false;
*/


//autoreviveIl2CppReady

//SAVE_CHECKBOX(oxorany("RUN ATCH"), autoreviveIl2CppReady, @"VVAJhai");

//AK_AimkillTake

                //ImGui::Separator();

/*
                
SAVE_CHECKBOX(oxorany("AIM KILL SEND V2"), AimkillSendV2Enabled, @"aimkill_send_v2");
                SAVE_CHECKBOX(oxorany("AIM KILL SAFE V2"), SafeAimkillV2Enabled, @"aimkill_safe_v2");
                SAVE_CHECKBOX(oxorany("HIT FLY V2"), HitFlyOnKillV2Enabled, @"hitfly_v2");
                SAVE_CHECKBOX(oxorany("SAFE PULL V2"), AimkillV2SafePullEnabled, @"aimkill_v2_safe_pull");
*/

                //ImGui::Separator();
                //SAVE_CHECKBOX(oxorany("NEW SPOFNAME"), spoofname, @"spoofname");
                //SAVE_CHECKBOX(oxorany("AIMKILL 360"), Aimkill360Enabled, @"aimkill_360");
                //SAVE_CHECKBOX(oxorany("NO BULLET TRACK"), NoBulletTracking, @"aimkill_nobullet");
               // SAVE_CHECKBOX(oxorany("HIDE DAMAGE"), hidedamage, @"hidedamage");
               // SAVE_CHECKBOX(oxorany("FAST SWITCH"), fastswitch_enabled, @"aimkill_fastswitch");

                
            }

            // =====================================================
            //  TAB 1 — ESP / VISUALS
            // =====================================================
            else if (currentSideTab == 1)
            {

ImGui::Spacing();
ImGui::Spacing();
                SectionTitle(oxorany("|| Visuals"));




          

               
                ImGui::Separator();
                


SAVE_CHECKBOX(oxorany("Esp Line"), Vars.lines, @"Vars.lines");


//ImGui::Checkbox(oxorany("Esp Line"), &Vars.lines);


//linebool
                ImGui::Spacing();

SAVE_CHECKBOX(oxorany("Esp Box"), Vars.Box, @"Vars.Box");


                //ImGui::Checkbox(oxorany("Esp Box"), &Vars.Box);
                ImGui::Spacing();
ImGui::Checkbox(oxorany("Esp Enemy Count"), &Vars.counts);
   ImGui::Spacing();
                ImGui::Checkbox(oxorany("Esp Health"), &Vars.Health);
   ImGui::Spacing();
                ImGui::Checkbox(oxorany("Esp Name"), &Vars.Name);
                ImGui::Spacing();
                ImGui::Checkbox(oxorany("Esp Skeleton"), &Vars.skeleton);
   ImGui::Spacing();
                ImGui::Checkbox(oxorany("Esp Distance"), &Vars.Distance);
            
            
                
            }

            // =====================================================
            //  TAB 2 — MOVEMENT
            // =====================================================
            
            // =====================================================
            //  TAB 3 — MISC
            // =====================================================
            else if (currentSideTab == 2)
            {

ImGui::Spacing();
ImGui::Spacing();
                SectionTitle(oxorany("|| Misc"));




                
//ImGui::SliderFloat(oxorany("Speed [Fix]"), &SPOD, 0.0f, 20.0f, "%.0f");
      

        //ImGui::Spacing();
   

    if (ImGui::Button("Speed [RISK]")) {
        sp1 = true;
    }
    if (sp1) {
        static dispatch_once_t onceToken;
        dispatch_once(&onceToken, ^{
            JRMemoryEngine engine(mach_task_self());
            AddrRange range = { 0x100000000, 0x160000000 };

            uint64_t searchNumber = 4397530849764387586ULL;
            engine.JRScanMemory(range, &searchNumber, JR_Search_Type_ULong);
            std::vector<void*> results = engine.getAllResults();

            uint64_t newValue = 4366458311853765201ULL;

            for (void* addr : results) {
                uint64_t address = reinterpret_cast<uint64_t>(addr);
                engine.JRWriteMemory(address, &newValue, JR_Search_Type_ULong);
            }
        });

        ImGui::TextColored(ImVec4(0, 1, 0, 1), "ON");
    }
  
    ImGui::Spacing();

ImGui::Separator();





// radar

//ImGui::Separator();
//ImGui::Checkbox("AUTO RADAR ROUND", &Vars.EnableRadarAuto);

//if (Vars.EnableRadarAuto) {
    // Hada houwa l-Slider li gha-t-7kem bih f l-irtifa3
    //ImGui::SliderFloat("Scan Height (Y)", &Vars.RadarY, 0.0f, 150.0f, "Y: %.1f");
    
    //ImGui::Text("Radar Status: "); ImGui::SameLine();
    //if (Vars.RadarState == 0) ImGui::TextColored(ImVec4(0.5, 0.5, 0.5, 1), "IDLE");
    //if (Vars.RadarState == 1) ImGui::TextColored(ImVec4(1, 1, 1, 1), "ARMED (White)");
    //if (Vars.RadarState == 2) ImGui::TextColored(ImVec4(1, 0, 0, 1), "COUNTING (Red)");
//}
//ImGui::Separator();





//ImGui::Checkbox(oxorany("360"), &Vars.SpinCamera);                  

SAVE_CHECKBOX(oxorany("360"), Vars.SpinCamera, @"spin360");
SAVE_SLIDER_FLOAT(oxorany("VITESSE [360]"), Vars.SpinSpeed, 180.0f, 5000.0f, "%.0f", @"spinspeed");

ImGui::Separator();

SAVE_CHECKBOX(oxorany("AI"), Vars.ShowAIButton, @"show_ai");


SAVE_SLIDER_FLOAT(oxorany("CROSS RANGE"), Vars.CrosshairRange, 0.0f, 20.0f, "%.1f", @"range");


SAVE_SLIDER_FLOAT(oxorany("MAX TELE"), Vars.TelekillMaxDistance, 0.0f, 20.0f, "%.1f", @"maxdis");

// CrosshairRange = 10.0f;
    //float TelekillMaxDistance


ImGui::Separator();
//ImGui::Checkbox(oxorany("RIOS AI"), &Vars.EnemyOrbit);



//ImGui::Checkbox(oxorany("RIOS FLY"), &Vars.PingPong);


//ImGui::Checkbox(oxorany("MOVE ALALONG"), &Vars.move);

SAVE_CHECKBOX(oxorany("MOVE ALALONG"), Vars.ShowAimKill, @"Vars.move");
/*
ImGui::PushID("MOV AL");

if (ImGui::Button(oxorany("("), ImVec2(40, 25))) {
    Vars.moveNinja -= 0.01f;
    if (Vars.moveNinja < 0.0f) Vars.moveNinja = 0.0f;

}

ImGui::SameLine();

ImGui::SliderFloat(oxorany("MOVE ALONG"), &Vars.moveNinja, 0.0f, 3.0f, "%.2f "); 

ImGui::PopID();

*/


//moveNinja


ImGui::Checkbox(oxorany("SPIN PLAYERS"), &Vars.SpinBot);

ImGui::SliderFloat(oxorany("SPIN"), &Vars.SpinSpeedV, 0.0f, 400.0f, "%.0f "); 

//SpinSpeedV

//Vars.PingPong

//Vars.EnemyOrbit

//Vars.SpinBot

ImGui::Separator();

SAVE_CHECKBOX(oxorany("AUTO REVIVE"), autorevive, @"autorevive");

SAVE_CHECKBOX(oxorany("AUTO EXECUTE"), autoexecute, @"autoexecute");

SAVE_CHECKBOX(oxorany("INVISIBLE"), RunInvisibleEnabled, @"run_invisible");



//ImGui::Checkbox(oxorany("ANTI INVISIBLE"), &Vars.antiInvisible);




ImGui::Separator();

SAVE_CHECKBOX(oxorany("FLY"), Vars.ShowflyButton, @"show_fly");

 


//ImGui::Separator();


//SAVE_CHECKBOX(oxorany("FLY ULTRA"), Vars.ShowFlyUltra, @"ultra_bool");

//SAVE_SLIDER_FLOAT(oxorany("ULTRA [FAST]"), Vars.FlyUltraSpeed, 0.0f, 10.0f, "%.2f v", @"ULTRASPEED");


ImGui::Separator();
SAVE_CHECKBOX(oxorany("TELE MARK"), Vars.ShowTeleportMark, @"teleport_to_mark");

SAVE_SLIDER_FLOAT(oxorany("MARK [TIMER]"), Vars.TeleportMarkDelay, 0.0f, 3.0f, "%.2f", @"MARK_delay");

ImGui::Separator();
SAVE_CHECKBOX(oxorany("WHEEL CAR"), Vars.ShowTeleportWheel, @"show_teleportwheel");




ImGui::Separator();




SAVE_CHECKBOX(oxorany("FLYAUTO"), Vars.ShowFlyAir, @"AIRFLY");



//SAVE_CHECKBOX(oxorany("FORCE FLY"), Vars.ForceFly, @"forcefly_bool");

SAVE_SLIDER_FLOAT(oxorany("SPEED AUTO [ 0.110 v]"), Vars.FlyAirSpeedY, 0.0f, 0.500f, "%.2f v", @"xx2");

//FlyAirSpeedY

SAVE_SLIDER_FLOAT(oxorany("DELAY AUTO [ 1.8 v ]"), Vars.FlyGliderDelay, 0.0f, 10.0f, "%.1f v", @"xx1");

//SAVE_SLIDER_FLOAT(oxorany("FF UP"), Vars.GliderSpeedY, 0.0f, 30.0f, "%.2f v", @"forcefly_speedy");


SAVE_CHECKBOX(oxorany("CRYPT"), Vars.ShowSpeedTime, @"show_speedtime");

//SAVE_SLIDER_FLOAT(oxorany("CRYPT [ TIMER ]"), Vars.SpeedWhit, 0.0f, 30.0f, "%.2f", @"Ppp");



//ImGui::Checkbox(oxorany("CRYPT"), &Vars.ShowSpeedTime);

//ImGui::SliderFloat("Speed Multiplier", &Vars.SpeedTimeS, 0.0f, 5.0f, "%.2f");

ImGui::Separator();







//ImGui::Separator();











/*

SAVE_CHECKBOX(oxorany("FLY V3"), Vars.ShowFlyUltra, @"ultra_bool");

// 🚀 7t had l-bloc f l-dalla dial l-رسم (ImGui Draw Update Method)
static bool lastKnownPatchState = false;

if (Vars.ShouldTogglePatch != lastKnownPatchState) {
    lastKnownPatchState = Vars.ShouldTogglePatch;
    
    if (Vars.ShouldTogglePatch) {
        // ✅ Active direct 7it l-mktaba kayna hna
        ActiveCodePatch(
            ENCRYPT("Frameworks/UnityFramework.framework/UnityFramework"),
            ENCRYPTOFFSET("0x5D723F8"),
            ENCRYPTHEX("C0035FD6")
        );
        // NSLog(@"✅ Auto Patch via ImGui Loop: ACTIVE");
    } else {
        // ❌ Deactive direct
        DeactiveCodePatch(
            ENCRYPT("Frameworks/UnityFramework.framework/UnityFramework"),
            ENCRYPTOFFSET("0x5D723F8"),
            ENCRYPTHEX("C0035FD6")
        );
        // NSLog(@"❌ Auto Patch via ImGui Loop: DEACTIVE");
    }
}

// --- Daxl drawing method f ImGuiDrawView ---
static bool lastKnownFlyState = false;

if (Vars.FlyUltra != lastKnownFlyState) {
    lastKnownFlyState = Vars.FlyUltra;
    
    if (!Vars.FlyUltra) {
        // 🎯 L-Fly ylh tfa? Sefar l-weqt 3la l-Hooks mên hna direct!
        Vars.Makro = false;
        Vars.FlyUltraGraceStarted = false;
        Vars.FlyUltraTimer = 0.0f; 
        // NSLog(@"🎯 Absolute Reset to 0 via ImGui Drawing Loop");
    }
}

// 🛑 CLEANUP BLOCK: Ila tfa l-FlyUltra b-mara, n-dmnu l-patch deactive 100%
if (!Vars.FlyUltra && lastKnownPatchState) {
    DeactiveCodePatch(
        ENCRYPT("Frameworks/UnityFramework.framework/UnityFramework"),
        ENCRYPTOFFSET("0x5D723F8"),
        ENCRYPTHEX("C0035FD6")
    );
    lastKnownPatchState = false;
    Vars.ShouldTogglePatch = false;
}

// --- 7t had l-bloc daxl l-method dial draw/update dial ImGui ---
static bool lastKnownMakroState = false;

if (Vars.Makro != lastKnownMakroState) {
    lastKnownMakroState = Vars.Makro;
    
    if (Vars.Makro) {
        // ✅ Active l-patch otomatik mên l-loop
        ActiveCodePatch(
            ENCRYPT("Frameworks/UnityFramework.framework/UnityFramework"),
            ENCRYPTOFFSET("0x5D723F8"),
            ENCRYPTHEX("C0035FD6")
        );
    } else {
        // ❌ Deactive l-patch otomatik mên l-loop
        DeactiveCodePatch(
            ENCRYPT("Frameworks/UnityFramework.framework/UnityFramework"),
            ENCRYPTOFFSET("0x5D723F8"),
            ENCRYPTHEX("C0035FD6")
        );
    }
}
*/
/*



SAVE_SLIDER_FLOAT(oxorany("ULTRA [FAST]"), Vars.FlyUltraSpeed, 0.0f, 30.0f, "%.2f v", @"ultra_vit");




//FlyUltraSpeed
//SAVE_SLIDER_FLOAT(oxorany("ULTRA [SPEED]"), Vars.FlyUltraSpeed, 0.0f, 30.0f, "%.2f vitesse", @"ultra_speed");


SAVE_SLIDER_FLOAT(oxorany("ULTRA [TIMER]"), Vars.FlyUltraDelay, 0.0f, 100000000.0f, "%.2f s", @"ultra_timer");

*/
/*
ImGui::PushID("HIDE");

if (ImGui::Button(oxorany("|-"), ImVec2(40, 25))) {
    Vars.HideFix -= 0.01f;
    if (Vars.HideFix < 0.0f) Vars.HideFix = 0.0f;

}

ImGui::SameLine();

ImGui::SliderFloat(oxorany("HIDE"), &Vars.HideFix, 0.0f, 2.0f, "%.2f "); 

ImGui::PopID();

*/

//HideFix

/*
ImGui::Separator();

SAVE_CHECKBOX(oxorany("FLY"), Vars.ShowflyButton, @"show_fly");


SAVE_CHECKBOX(oxorany("FLY ULTRA  "), Vars.ShowFlyani, @"show_AirFly");

SAVE_SLIDER_FLOAT(oxorany("ULTRA [FAST]"), Vars.SkyRiseHeight, 0.0f, 30.0f, "%.2f v", @"ultra_vit");




//ShowFlyani

ImGui::Separator();
*/
/*

SAVE_CHECKBOX(oxorany("FLY GRAV"), Vars.ShowMap, @"show_Map");


//Vars.VitesFly = [d floatForKey:@"auto_flyvit"];

//ImGui::SliderFloat(oxorany("HEIGHT MAP"), &Vars.MapHeight, 0.0f, 400.0f, "%.0f");

//ImGui::SliderFloat(oxorany("HEIGHT MAP [FAST]"), &Vars.Maptll, 0.0f, 400.0f, "%.0f");

SAVE_SLIDER_FLOAT(oxorany("HEIGHT [MAX]"), Vars.MapTargetHeight, 0.0f, 100.0f, "%.0f m", @"Map_h");



//SAVE_SLIDER_FLOAT(oxorany("FLY V2 [TIMER]"), Vars.MapDelay, 0.0f, 100.0f, "%.2f s", @"Map_t");


//SAVE_SLIDER_FLOAT(oxorany("HEIGHT [SPEED]"), Vars.MapSpeed, 0.0f, 40.0f, "%.2f", @"Map_s");






ImGui::Separator();
*/
/*

SAVE_CHECKBOX(oxorany("SKY V1"), Vars.ShowSkyLaunch, @"show_skylaunch");


SAVE_SLIDER_FLOAT(oxorany("SKY ROND [TIME]"), Vars.SkyStartDelay, 0.0f, 5.0f, "%.3f s", @"Sky_r");


SAVE_SLIDER_FLOAT(oxorany("SKY [TIMER]"), Vars.SkyDuration, 0.0f, 6.0f, "%.2f s", @"Sky_t");


SAVE_SLIDER_FLOAT(oxorany("SKY [HEIGHT]"), Vars.SkyHeight, 0.0f, 400.0f, "%.0f m", @"Sky_h");


//SkyTriggerDist



ImGui::PushID("SKY LIMITED ");

// 1. Button dial Na9iss (-)
if (ImGui::Button(oxorany("<-"), ImVec2(40, 25))) {
    Vars.SkyTriggerDist -= 0.1f;
    if (Vars.SkyTriggerDist < 0.0f) Vars.SkyTriggerDist = 0.0f;
    [[NSUserDefaults standardUserDefaults] setFloat:Vars.SkyTriggerDist forKey:@"sky102"];
}

ImGui::SameLine();

// 2. Slider
ImGui::PushItemWidth(ImGui::GetContentRegionAvail().x - 55); 
SAVE_SLIDER_FLOAT(oxorany("SKY [AUTO] "), Vars.SkyTriggerDist, 0.0f, 250.0f, "%.1f m", @"sky102");
ImGui::PopItemWidth();

ImGui::PopID();


*/





SAVE_CHECKBOX(oxorany("UP BUTTON"), Vars.ShowUpflyButton, @"show_upfly");


SAVE_CHECKBOX(oxorany("TELE ENEMY"), Vars.AITelekille, @"AITelekille");

//AITelekille

//SAVE_CHECKBOX(oxorany("BYPASS ROM"), Vars.BypassWorkshopBan, @"ueueuueu");


//ImGui::SliderFloat(oxorany("UP [HEIGHT]"), &Vars.FLYMOVEheight, 0.0f, 10.0f, "%.2f m");              


//FLYMOVEheight


ImGui::Separator();

ImGui::Text(oxorany("AUTO NORMAL || AFTER ROUND  "));

SAVE_CHECKBOX(oxorany("|| AUTO MARK"), Vars.ShowAutoCrossPatrol, @"auto_crosspatrol");


SAVE_CHECKBOX(oxorany("|| AUTO TELEPORT"), Vars.ShowAutoTLY, @"auto_tly");


ImGui::Separator();


ImGui::Text(oxorany("AUTO 00 AURA +999"));

// Combo bach t-khtar 1v1, 2v2, 3v3, aw 4v4



//ImGui::Combo(oxorany("MOD CS"), &Vars.SelectedMatchMode, Vars.MatchTypeOptions, 6);
//SAVE_CHECKBOX(oxorany("New auto fix"), Vars.AutoTelekillDelay, @"show_hehehh");

//ImGui::SliderFloat(oxorany("MAX TELEKILL"), &Vars.PrepareZoneTarget, 0.0f, 30.0f, "%.1f "); 




/*
if (Vars.Auto00) {   // wla Vars.AutoTelekill — 7sab li bghiti
    ImGui::Indent();

    // ✅ Target time = RondOnTime - VitssRond
    float targetTime = Vars.RondOnTime - Vars.VitssRond;
    if (targetTime < 0.01f) targetTime = 0.01f; // protection

    ImGui::Text(oxorany("PREPARE TIMER: %.1f / %.1fs"), Vars.RunTimerMenu, targetTime);

    float progress = Vars.RunTimerMenu / targetTime;
    if (progress > 1.0f) progress = 1.0f;
    if (progress < 0.0f) progress = 0.0f;

    // ✅ Loun: Green mli ykml, White 9bel
    ImColor barColor = (progress >= 1.0f) ? ImColor(0, 255, 0) : ImColor(255, 255, 255);

    ImGui::PushStyleColor(ImGuiCol_PlotHistogram, barColor.Value);
    ImGui::ProgressBar(progress, ImVec2(-1, 15.0f), oxorany(""));
    ImGui::PopStyleColor();

    ImGui::Unindent();
}
*/

//ImGui::Spacing();

SAVE_CHECKBOX(oxorany("AUTO TELEKILL 00"), Vars.ShowAutoTelekill, @"show_autotelekill");


ImGui::PushID("vitesse_rond_section");

if (ImGui::Button(oxorany("<"), ImVec2(40, 25))) {
    Vars.VitssRond -= 0.001f;
    if (Vars.VitssRond < 0.0f) Vars.VitssRond = 0.0f;
    [[NSUserDefaults standardUserDefaults] setFloat:Vars.VitssRond forKey:@"tele_vitrond"];
}

ImGui::SameLine();

SAVE_SLIDER_FLOAT(oxorany("MAX VITESSE [AUTO]"), Vars.VitssRond, 0.0f, 1.0f, "%.3f", @"tele_vitrond");

ImGui::PopID();

ImGui::Spacing();

//Under

SAVE_CHECKBOX(oxorany("AUTO TELE MARK "), Vars.ShowAutoUnderground, @"show_autounder");


ImGui::PushID("vitess Under");

if (ImGui::Button(oxorany("<-|"), ImVec2(40, 25))) {
    Vars.VitesUnderground -= 0.001f;
    if (Vars.VitesUnderground < 0.0f) Vars.VitesUnderground = 0.0f;
    [[NSUserDefaults standardUserDefaults] setFloat:Vars.VitesUnderground forKey:@"vitground"];
}

ImGui::SameLine();

SAVE_SLIDER_FLOAT(oxorany("MAX VIT-ESSE [AUTO]"), Vars.VitesUnderground, 0.0f, 1.0f, "%.3f", @"vitground");

ImGui::PopID();



SAVE_CHECKBOX(oxorany("FLYFORCE"), Vars.ForceGround, @"HhhhaForce");



ImGui::Separator();

SAVE_CHECKBOX(oxorany("CYPT DISABLE AUTO"), Vars.DisableSpeedTimeWithTele, @"DisableSpeedTimeWithTele");

//SAVE_SLIDER_FLOAT(oxorany("CRYPT [ TIMER ]"), Vars.SpeedWhit, 0.0f, 1.0f, "%.3f", @"Ppp");



//SkyLaunchEnabledByTele


SAVE_CHECKBOX(oxorany("SKY ACTIVE  "), Vars.SkyLaunchEnabledByTele, @"SkyLaunchEnabledByTele");


//SAVE_SLIDER_FLOAT(oxorany("WAIT FOR SKY [TIME]"), Vars.SkyStartDelay, 0.0f, 5.0f, "%.3f s", @"Sky_r");


//SAVE_SLIDER_FLOAT(oxorany("SKY [TIMER]"), Vars.SkyDuration, 0.0f, 6.0f, "%.2f s", @"Sky_t");


SAVE_SLIDER_FLOAT(oxorany("SKY [HEIGHT]"), Vars.SkyHeight, 0.0f, 300.0f, "%.0f m", @"Sky_h");


ImGui::Separator();




SAVE_CHECKBOX(oxorany("TELEKILL [RIGHT]"), Vars.ShowTeleKillButton, @"show_telekill");
ImGui::Spacing();

//DisableSpeedTimeWithTele



SAVE_CHECKBOX(oxorany("TELEKILL [BEHIND]"), Vars.TelekillBehind, @"boolbeh");
ImGui::Spacing();


//bool TelekillBehind = false;

//float TelekillBehindDistance = 2.0f;

//SAVE_CHECKBOX(oxorany("TELE [SKY]"), Vars.TelekillWithSky, @"tele_sky");









ImGui::Spacing();

//Vars.TelekillWithFly

// --- [ AUTO TELEKILL SECTION ] ---
// Ghadi n-stakhdmo Vars.AutoTelekill li darna f l-Logic


/*




if (Vars.AutoTelekill) {
    ImGui::Indent();

    ImGui::Text(oxorany("ROUND TIME: %.1f / 30.0s"), Vars.RunTimerMenu);

    float progress = Vars.RunTimerMenu / 30.0f;
    if (progress > 1.0f) progress = 1.0f;

    ImColor barColor = (progress >= 1.0f) ? ImColor(0, 255, 0) : ImColor(255, 255, 255);
    
    // الحل: استخدم .Value لتحويل ImColor إلى ImVec4
    ImGui::PushStyleColor(ImGuiCol_PlotHistogram, barColor.Value);
    
    ImGui::ProgressBar(progress, ImVec2(-1, 15.0f), oxorany("")); 
    
    ImGui::PopStyleColor();
    ImGui::Unindent();
}


if (Vars.AutoMap) {
    ImGui::Indent();

    ImGui::Text(oxorany("MAP TIMER: %.1f / 30.0s"), Vars.RunTimerMap);

    float progress = Vars.RunTimerMap / 30.0f;
    if (progress > 1.0f) progress = 1.0f;

    ImColor barColor = (progress >= 1.0f) ? ImColor(0, 255, 0) : ImColor(255, 255, 255);
    
    // الحل: استخدم .Value لتحويل ImColor إلى ImVec4
    ImGui::PushStyleColor(ImGuiCol_PlotHistogram, barColor.Value);
    
    ImGui::ProgressBar(progress, ImVec2(-1, 15.0f), oxorany("")); 
    
    ImGui::PopStyleColor();
    ImGui::Unindent();
}


*/


//if (Vars.AutoTelekill) {
   // ImGui::Indent(); // Bach n-be3do chwiya l-ktiba 3la l-checkbox

    // 1. Text kiy-werrik l-waqt exact (Protected string)
    //ImGui::Text(oxorany("ROUND TIME: %.1f / 20.0s"), Vars.RunTimerMenu);

    // 2. Progress Bar Logic
    //float progress = Vars.RunTimerMenu / 20.0f;
    //if (progress > 1.0f) progress = 1.0f;

    // Alwan: Akhdar (0, 255, 0) f 20s, o Byed (255, 255, 255) l-b9iya
    // الحل: استخدام IM_COL32 باش نتفادو مشكلة الـ ambiguity
    //if (progress >= 1.0f) {
        //ImGui::PushStyleColor(ImGuiCol_PlotHistogram, IM_COL32(0, 255, 0, 255)); // أخضر
    //} else {
        //ImGui::PushStyleColor(ImGuiCol_PlotHistogram, IM_COL32(255, 255, 255, 255)); // أبيض
    //}
    
    // Empty string l-label dyal progress bar bach mat-khssrch l-mandar
    //ImGui::ProgressBar(progress, ImVec2(-1, 15.0f), oxorany("")); 
    
    //ImGui::PopStyleColor();

    //ImGui::Unindent();
//}
ImGui::Spacing();

//TelekillWithSky


//SAVE_CHECKBOX(oxorany("TELEKILL [RIGHT]"), Vars.TeleportSide, @"TeleportSide");
//ImGui::Spacing();

SAVE_SLIDER_FLOAT(oxorany("TELE [TIMER]"), Vars.TelekillDelay, 0.0f, 3.0f, "%.2f", @"tele_delay");
ImGui::SetNextItemWidth(170.0f);
//SAVE_SLIDER_FLOAT(oxorany("TELEKILL Y"), Vars.HeightTELKILLV, 0.0f, 250.0f, "%.1fm", @"telekill_height");

SAVE_SLIDER_FLOAT(oxorany("TELE [X-RIGHT]"), Vars.TelekillDistanceOffset, -150.0f, 150.0f, "%.1f", @"tele_offset");
SAVE_SLIDER_FLOAT(oxorany("TELE [X-BEHIND]"), Vars.TelekillBehindDistance, -150.0f, 150.0f, "%.1f", @"floatbeh");







//VitssRond


//RondOnTime


//SAVE_SLIDER_FLOAT(oxorany("AUTO TELE [ TIM ]"), Vars.RondOnTime, 0.0f, 30.0f, "%.3f s", @"tele_onrond");




//SAVE_SLIDER_FLOAT(oxorany("TELE [JUMP - Y]"), Vars.TeleHeight, 0.0f, 50.0f, "%.1f", @"tele_height");


//TeleHeight

ImGui::Separator();

SAVE_CHECKBOX(oxorany("LAG V1"), Vars.ShowMakro, @"show_makro");



ImGui::Separator();

SAVE_CHECKBOX(oxorany("UNDERKILL"), Vars.ShowUnderKillButton, @"show_underkill");

//SAVE_CHECKBOX(oxorany("ENEMY 200M"), Vars.UndergroundUseDistance, @"underground_max_distance");

ImGui::Separator();


//BasPlayers



//ImGui::Checkbox(oxorany("BAS PLAYERS"), &Vars.BasPlayers);



//SAVE_CHECKBOX(oxorany("JuFly"), juflyYy, @"juflyYy");


//ImGui::Checkbox("SHOOES", &Vars.FlyShoesPatch);


//ImGui::Checkbox(oxorany("JuFly"), &flyjump);


//SAVE_CHECKBOX(oxorany("FIRE [SPEED]"), Vars.ShowFlyAultraButton, @"show_flya");
SAVE_CHECKBOX(oxorany("NINJA RUN"), Vars.ShowNinjaButton, @"show_ninja");

ImGui::PushID("vitess ninja");

if (ImGui::Button(oxorany("<-|##Ninja"), ImVec2(40, 25))) {
    Vars.flyNinja -= 1.0f;
    if (Vars.flyNinja < 0.0f) Vars.flyNinja = 0.0f;
    [[NSUserDefaults standardUserDefaults] setFloat:Vars.flyNinja forKey:@"NINJAFL"];
}

ImGui::SameLine();

SAVE_SLIDER_FLOAT(oxorany("MOVE NINJA"), Vars.flyNinja, 0.0f, 500.0f, "%.0f ", @"NINJAFL");

ImGui::PopID();



//flyNinja

                
            }






            else if (currentSideTab == 3)
            {

ImGui::Spacing();
ImGui::Spacing();
                SectionTitle(oxorany("|| Settings"));
 ImGui::TextWrapped(oxorany("Dev : @RIOOSN1"));
                ImGui::Separator();
                ImGui::Checkbox(oxorany("Enable Guest Reset"), &rsttk);
                ImGui::Spacing();
                ImGui::Checkbox(oxorany("FPS 144"), &Vars.ForceFPS);
                //ImGui::Spacing();
                //SAVE_CHECKBOX(oxorany("MOD STREAM"), Vars.StreamerMode, @"stream_mode");
                ImGui::Spacing();
/*
if (ImGui::Combo(oxorany("Color Menu"), &style_idx, "Dark\0Light\0Classic\0")) {
                        switch (style_idx) {
                            case 0: ImGui::StyleColorsDark(); break;
                            case 1: ImGui::StyleColorsLight(); break;
                            case 2: ImGui::StyleColorsClassic(); break;
                        }
                    }


ImGui::Spacing();
*/

if (ImGui::Button(oxorany("TLGR DEV"))) {
                    [[UIApplication sharedApplication] openURL:[NSURL URLWithString:[NSString stringWithUTF8String:oxorany("https://t.me/Rioss_ios")]] options:@{} completionHandler:nil];
                }

                if (ImGui::Button(oxorany("Fix Login"))) {
                    self.mtkView.hidden = YES;
                    MenDeal = NO;
                    [self timer : Vars.Timer block:^{
                        self.mtkView.hidden = NO;
                        MenDeal = YES;
                    }];
                }
  ImGui::SliderFloat(oxorany("FIX LOGIN [TIM]"), &Vars.Timer, 0.0f, 90.0f, "TIMER FIX LOGIN  %.0f s");              

                
            }

            ImGui::EndChild(); // content
 // ─────────────────────────────────────────────────────
            //  STATUS BAR
            // ─────────────────────────────────────────────────────
            {
                ImDrawList* dl  = ImGui::GetWindowDrawList();
                ImVec2 winPos   = ImGui::GetWindowPos();
                float  sbY      = winPos.y + WIN_H - STATUS_H;

                dl->AddRectFilled(
                    ImVec2(winPos.x,         sbY),
                    ImVec2(winPos.x + WIN_W,  sbY + STATUS_H),
                    IM_COL32(10, 12, 16, 255)
                );
                dl->AddLine(
                    ImVec2(winPos.x,         sbY),
                    ImVec2(winPos.x + WIN_W,  sbY),
                    IM_COL32(30, 42, 64, 255), 1.0f
                );

                // Left text
                dl->AddText(ImVec2(winPos.x + 14, sbY + 7),
                            IM_COL32(122, 138, 170, 255),
                            (oxorany("DEV · @RIOOSN1")));

                // Ping dot + text
                dl->AddCircleFilled(ImVec2(winPos.x + WIN_W - 75.0f, sbY + 13.0f),
                                    3.0f, IM_COL32(34, 197, 94, 255));
                dl->AddText(ImVec2(winPos.x + WIN_W - 68.0f, sbY + 7),
                            IM_COL32(122, 138, 170, 255), (oxorany("12ms")));

                // Clock
                NSDateFormatter* fmt = [[NSDateFormatter alloc] init];
                [fmt setDateFormat:@(oxorany("HH:mm"))];
                NSString* timeStr = [fmt stringFromDate:[NSDate date]];
                dl->AddText(ImVec2(winPos.x + WIN_W - 36.0f, sbY + 7),
                            IM_COL32(122, 138, 170, 255),
                            [timeStr cStringUsingEncoding:NSUTF8StringEncoding]);
            }

          
            ImGui::End();
        }

        // ============ نفس الأزرار والدوال الأصلية ============
        
        // التحكم في ARM Button (نفس الكود الأصلي)
        if (Vars.ShowARMButton && !hasARMBeenDrawn) {
            [self createARMButton];
        } else if (!Vars.ShowARMButton && hasARMBeenDrawn) {
            [self removeARMButton];
        }
        
        // التحكم في FLY AULTRA Button (نفس الكود الأصلي)
        if (Vars.ShowFlyAultraButton && !hasFlyAultraBeenDrawn) {
            [self createFlyAultraButton];
        } else if (!Vars.ShowFlyAultraButton && hasFlyAultraBeenDrawn) {
            [self removeFlyAultraButton];
        }

if (Vars.ShowEnablePluie && !hasEnablePluieBeenDrawn) {
    [self createEnablePluieButton];
} else if (!Vars.ShowEnablePluie && hasEnablePluieBeenDrawn) {
    [self removeEnablePluieButton];
}

        
        
if (ShowSilentAim && !hasSilentAimBeenDrawn) {
    [self createSilentAimButton];
} else if (!ShowSilentAim && hasSilentAimBeenDrawn) {
    [self removeSilentAimButton];
}



if (Vars.ShowAutoFire && !hasAutoFireBeenDrawn) {
    [self createAutoFireButton];
} else if (!Vars.ShowAutoFire && hasAutoFireBeenDrawn) {
    [self removeAutoFireButton];
}

// التحكم في TeleportMark Button
if (Vars.ShowTeleportMark && !hasTeleportMarkBeenDrawn) {
    [self createTeleportMarkButton];
} else if (!Vars.ShowTeleportMark && hasTeleportMarkBeenDrawn) {
    [self removeTeleportMarkButton];
}

// التحكم في TeleportWheel Button
if (Vars.ShowTeleportWheel && !hasTeleportWheelBeenDrawn) {
    [self createTeleportWheelButton];
} else if (!Vars.ShowTeleportWheel && hasTeleportWheelBeenDrawn) {
    [self removeTeleportWheelButton];
}



        // التحكم في Ghost Button (نفس الكود الأصلي)
        if (Vars.showGhostButton && !hasGhostBeenDrawn) {
            [self createGhostButton];
        } else if (!Vars.showGhostButton && hasGhostBeenDrawn) {
            [self removeGhostButton];
        }

// التحكم في Flyani Button
if (Vars.ShowFlyani && !hasFlyaniBeenDrawn) {
    [self createFlyaniButton];
} else if (!Vars.ShowFlyani && hasFlyaniBeenDrawn) {
    [self removeFlyaniButton];
}

if (Vars.ShowAimkillTestV2 && !hasAimkillTestV2BeenDrawn) {
    [self createAimkillTestV2Button];
} else if (!Vars.ShowAimkillTestV2 && hasAimkillTestV2BeenDrawn) {
    [self removeAimkillTestV2Button];
}



        
        // التحكم في TeleKill Button (نفس الكود الأصلي)
        if (Vars.ShowTeleKillButton && !hasTeleKillBeenDrawn) {
            [self createTeleKillButton];
        } else if (!Vars.ShowTeleKillButton && hasTeleKillBeenDrawn) {
            [self removeTeleKillButton];
        }

        // التحكم في UnderKill Button (نفس الكود الأصلي)
        if (Vars.ShowUnderKillButton && !hasUnderKillBeenDrawn) {
            [self createUnderKillButton];
        } else if (!Vars.ShowUnderKillButton && hasUnderKillBeenDrawn) {
            [self removeUnderKillButton];
        }

// التحكم في AutoTelekill Button
if (Vars.ShowAutoTelekill && !hasAutoTelekillBeenDrawn) {
    [self createAutoTelekillButton];
} else if (!Vars.ShowAutoTelekill && hasAutoTelekillBeenDrawn) {
    [self removeAutoTelekillButton];
}


//Mss7

if (Vars.ShowAutoUnderground && !hasAutoUndergroundBeenDrawn) {
    [self createAutoUndergroundButton];
} else if (!Vars.ShowAutoUnderground && hasAutoUndergroundBeenDrawn) {
    [self removeAutoUndergroundButton];
}

// التحكم في Makro Button
if (Vars.ShowMakro && !hasMakroBeenDrawn) {
    [self createMakroButton];
} else if (!Vars.ShowMakro && hasMakroBeenDrawn) {
    [self removeMakroButton];
}








        // التحكم في AI Button (نفس الكود الأصلي)
        if (Vars.ShowAIButton && !hasAIBeenDrawn) {
            [self createAIButton];
        } else if (!Vars.ShowAIButton && hasAIBeenDrawn) {
            [self removeAIButton];
        }

if (Vars.ShowFlyAir && !hasFlyAirBeenDrawn) {
    [self createFlyAirButton];
} else if (!Vars.ShowFlyAir && hasFlyAirBeenDrawn) {
    [self removeFlyAirButton];
}





        // التحكم في FLY Button (نفس الكود الأصلي)
        if (Vars.ShowflyButton && !hasflyBeenDrawn) {
            [self createflyButton];
        } else if (!Vars.ShowflyButton && hasflyBeenDrawn) {
            [self removeflyButton];
        }

        // التحكم في NINJA Button (نفس الكود الأصلي)
        if (Vars.ShowNinjaButton && !hasNinjaBeenDrawn) {
            [self createNinjaButton];
        } else if (!Vars.ShowNinjaButton && hasNinjaBeenDrawn) {
            [self removeNinjaButton];
        }

        // التحكم في UPFLY Button (نفس الكود الأصلي)
        if (Vars.ShowUpflyButton && !hasUpflyBeenDrawn) {
            [self createUpflyButton];
        } else if (!Vars.ShowUpflyButton && hasUpflyBeenDrawn) {
            [self removeUpflyButton];
        }

   // التحكم في AimKill Button
if (Vars.ShowAimKill && !hasAimKillBeenDrawn) {
    [self createAimKillButton];
} else if (!Vars.ShowAimKill && hasAimKillBeenDrawn) {
    [self removeAimKillButton];
}


if (Vars.ShowSpeedHook && !hasSpeedHookBeenDrawn) {
    [self createSpeedHookButton];
} else if (!Vars.ShowSpeedHook && hasSpeedHookBeenDrawn) {
    [self removeSpeedHookButton];
}

// التحكم في EnableTLY Button
if (Vars.ShowEnableTLY && !hasEnableTLYBeenDrawn) {
    [self createEnableTLYButton];
} else if (!Vars.ShowEnableTLY && hasEnableTLYBeenDrawn) {
    [self removeEnableTLYButton];
}



        // التحكم في Map Button
if (Vars.ShowMap && !hasMapBeenDrawn) {
    [self createMapButton];
} else if (!Vars.ShowMap && hasMapBeenDrawn) {
    [self removeMapButton];
}

// التحكم في EnableRadarTLY Button
if (Vars.ShowEnableRadarTLY && !hasEnableRadarTLYBeenDrawn) {
    [self createEnableRadarTLYButton];
} else if (!Vars.ShowEnableRadarTLY && hasEnableRadarTLYBeenDrawn) {
    [self removeEnableRadarTLYButton];
}
// التحكم في SpeedTime Button
if (Vars.ShowSpeedTime && !hasSpeedTimeBeenDrawn) {
    [self createSpeedTimeButton];
} else if (!Vars.ShowSpeedTime && hasSpeedTimeBeenDrawn) {
    [self removeSpeedTimeButton];
}




// التحكم في SkyLaunch Button
if (Vars.ShowSkyLaunch && !hasSkyLaunchBeenDrawn) {
    [self createSkyLaunchButton];
} else if (!Vars.ShowSkyLaunch && hasSkyLaunchBeenDrawn) {
    [self removeSkyLaunchButton];
}

// التحكم في AutoTLY Button
if (Vars.ShowAutoTLY && !hasAutoTLYBeenDrawn) {
    [self createAutoTLYButton];
} else if (!Vars.ShowAutoTLY && hasAutoTLYBeenDrawn) {
    [self removeAutoTLYButton];
}



if (Vars.ShowFlyUltra && !hasFlyUltraBeenDrawn) {
    [self createFlyUltraButton];
} else if (!Vars.ShowFlyUltra && hasFlyUltraBeenDrawn) {
    [self removeFlyUltraButton];
}

// التحكم في AutoCrossPatrol Button
if (Vars.ShowAutoCrossPatrol && !hasAutoCrossPatrolBeenDrawn) {
    [self createAutoCrossPatrolButton];
} else if (!Vars.ShowAutoCrossPatrol && hasAutoCrossPatrolBeenDrawn) {
    [self removeAutoCrossPatrolButton];
}


if (Vars.ShowAutoMap && !hasAutoMapBeenDrawn) {
    [self createAutoMapButton];
} else if (!Vars.ShowAutoMap && hasAutoMapBeenDrawn) {
    [self removeAutoMapButton];
}

if (Vars.ShowEnableCrossPatrol && !hasEnableCrossPatrolBeenDrawn) {
    [self createEnableCrossPatrolButton];
} else if (!Vars.ShowEnableCrossPatrol && hasEnableCrossPatrolBeenDrawn) {
    [self removeEnableCrossPatrolButton];
}



if (Vars.ShowFlyxnx && !hasFlyxnxBeenDrawn) {
    [self createFlyxnxButton];
} else if (!Vars.ShowFlyxnx && hasFlyxnxBeenDrawn) {
    [self removeFlyxnxButton];
}




        
        // تحديث حالة سويتش ARM (نفس الكود الأصلي)
        if (armSwitch && armSwitch.on != armEnabled) {
            [armSwitch setOn:armEnabled animated:YES];
        }
        
        // تحديث حالة سويتش FLY AULTRA (نفس الكود الأصلي)
        if (flyAultraSwitch && flyAultraSwitch.on != flyAultraEnabled) {
            [flyAultraSwitch setOn:flyAultraEnabled animated:YES];
        }

if (flyaniSwitch && flyaniSwitch.on != Vars.SkyRiseEnabled) {
    [flyaniSwitch setOn:Vars.SkyRiseEnabled animated:YES];
}


if (silentAimSwitch && silentAimSwitch.on != SilentAim) {
    [silentAimSwitch setOn:SilentAim animated:YES];
}




if (makroSwitch && makroSwitch.on != Vars.EnableGhost) {
    [makroSwitch setOn:Vars.EnableGhost animated:YES];

}


// تحديث حالة السويتش إذا تغيرت من القائمة
if (enableTLYSwitch && enableTLYSwitch.on != Vars.EnableTLY) {
    [enableTLYSwitch setOn:Vars.EnableTLY animated:YES];
}


if (enablePluieSwitch && enablePluieSwitch.on != Vars.EnablePluie) {
    [enablePluieSwitch setOn:Vars.EnablePluie animated:YES];
}



if (autoFireSwitch && autoFireSwitch.on != Vars.AutoFire) {
    [autoFireSwitch setOn:Vars.AutoFire animated:YES];
}


if (speedHookSwitch && speedHookSwitch.on != Vars.SpeedHook) {
    [speedHookSwitch setOn:Vars.SpeedHook animated:YES];
}



if (aimkillTestV2Switch && aimkillTestV2Switch.on != Vars.AimkillTestV2) {
    [aimkillTestV2Switch setOn:Vars.AimkillTestV2 animated:YES];
}




if (flyAirSwitch && flyAirSwitch.on != Vars.FlyGlider) {
    [flyAirSwitch setOn:Vars.FlyGlider animated:YES];
}


if (teleportMarkSwitch && teleportMarkSwitch.on != Vars.TeleportMark) {
    [teleportMarkSwitch setOn:Vars.TeleportMark animated:YES];
}

if (teleportWheelSwitch && teleportWheelSwitch.on != Vars.TeleportWheel) {
    [teleportWheelSwitch setOn:Vars.TeleportWheel animated:YES];
}


if (speedTimeSwitch && speedTimeSwitch.on != Vars.SpeedTime) {
    [speedTimeSwitch setOn:Vars.SpeedTime animated:YES];
}


if (autoUndergroundSwitch && autoUndergroundSwitch.on != Vars.AutoUnderground) {
    [autoUndergroundSwitch setOn:Vars.AutoUnderground animated:YES];
}

        
        // تحديث حالة سويتش TeleKill (نفس الكود الأصلي)
        if (teleKillSwitch && teleKillSwitch.on != Vars.Telekill) {
            [teleKillSwitch setOn:Vars.Telekill animated:YES];
        }

        if (underKillSwitch && underKillSwitch.on != Vars.Underground) {
            [underKillSwitch setOn:Vars.Underground animated:YES];
        }
        if (aiSwitch && aiSwitch.on != Vars.AITelekill) {
            [aiSwitch setOn:Vars.AITelekill animated:YES];
        }
        if (flySwitch && flySwitch.on != Vars.fly) {
            [flySwitch setOn:Vars.fly animated:YES];
        }



if (flyxnxSwitch && flyxnxSwitch.on != Vars.flyxnx) {
    [flyxnxSwitch setOn:Vars.flyxnx animated:YES];
}


if (enableRadarTLYSwitch && enableRadarTLYSwitch.on != Vars.EnableRadarTLY) {
    [enableRadarTLYSwitch setOn:Vars.EnableRadarTLY animated:YES];
}




if (enableCrossPatrolSwitch && enableCrossPatrolSwitch.on != Vars.EnableCrossPatrol) {
    [enableCrossPatrolSwitch setOn:Vars.EnableCrossPatrol animated:YES];
}

      
if (aimKillSwitch && aimKillSwitch.on != Vars.move) {
    [aimKillSwitch setOn:Vars.move animated:YES];
}


        // تحديث حالة سويتش NINJA (نفس الكود الأصلي)
        if (ninjaSwitch && ninjaSwitch.on != Vars.Ninja) {
            [ninjaSwitch setOn:Vars.Ninja animated:YES];
        }

      

if (autoMapSwitch && autoMapSwitch.on != Vars.AutoMap) {
    [autoMapSwitch setOn:Vars.AutoMap animated:YES];
}




if (autoTelekillSwitch && autoTelekillSwitch.on != Vars.AutoTelekill) {
    [autoTelekillSwitch setOn:Vars.AutoTelekill animated:YES];
}






        // تحديث حالة سويتش UPFLY (نفس الكود الأصلي)
        if (upflySwitch && upflySwitch.on != Vars.Upfly) {
            [upflySwitch setOn:Vars.Upfly animated:YES];
        }

        // تحديث حالة السويتش إذا تغيرت من القائمة
if (mapSwitch && mapSwitch.on != Vars.Map) {
    [mapSwitch setOn:Vars.Map animated:YES];
}


// تحديث حالة السويتش إذا تغيرت من القائمة
if (autoCrossPatrolSwitch && autoCrossPatrolSwitch.on != Vars.AutoCrossPatrol) {
    [autoCrossPatrolSwitch setOn:Vars.AutoCrossPatrol animated:YES];
}


if (skyLaunchSwitch && skyLaunchSwitch.on != Vars.SkyLaunch) {
    [skyLaunchSwitch setOn:Vars.SkyLaunch animated:YES];
}


// تحديث حالة السويتش إذا تغيرت من القائمة
if (autoTLYSwitch && autoTLYSwitch.on != Vars.AutoTLY) {
    [autoTLYSwitch setOn:Vars.AutoTLY animated:YES];
}



if (flyUltraSwitch && flyUltraSwitch.on != Vars.FlyUltra) {
    [flyUltraSwitch setOn:Vars.FlyUltra animated:YES];
}
        
        // إحضار جميع الأزرار للأمام دائماً (نفس الكود الأصلي)
        UIWindow *mainWindow = [[UIApplication sharedApplication] keyWindow];
        if (armButton) [mainWindow bringSubviewToFront:armButton];
        if (flyAultraButton) [mainWindow bringSubviewToFront:flyAultraButton];
        if (ghostButton) [mainWindow bringSubviewToFront:ghostButton];
        if (teleKillButton) [mainWindow bringSubviewToFront:teleKillButton];
        if (underKillButton) [mainWindow bringSubviewToFront:underKillButton];
        if (aiButton) [mainWindow bringSubviewToFront:aiButton];
        if (flyButton) [mainWindow bringSubviewToFront:flyButton];
        if (ninjaButton) [mainWindow bringSubviewToFront:ninjaButton];
        if (upflyButton) [mainWindow bringSubviewToFront:upflyButton];
        if (skyLaunchButton) [mainWindow bringSubviewToFront:skyLaunchButton];

// إحضار الزر للأمام
if (autoCrossPatrolButton) [mainWindow bringSubviewToFront:autoCrossPatrolButton];

if (enablePluieButton) [mainWindow bringSubviewToFront:enablePluieButton];


if (speedHookButton) [mainWindow bringSubviewToFront:speedHookButton];

if (teleportMarkButton) [mainWindow bringSubviewToFront:teleportMarkButton];
if (teleportWheelButton) [mainWindow bringSubviewToFront:teleportWheelButton];

if (makroButton) [mainWindow bringSubviewToFront:makroButton];

if (autoUndergroundButton) [mainWindow bringSubviewToFront:autoUndergroundButton];



if (enableRadarTLYButton) [mainWindow bringSubviewToFront:enableRadarTLYButton];


if (autoTLYButton) [mainWindow bringSubviewToFront:autoTLYButton];

if (enableTLYButton) [mainWindow bringSubviewToFront:enableTLYButton];

if (flyAirButton) [mainWindow bringSubviewToFront:flyAirButton];

if (flyxnxButton) [mainWindow bringSubviewToFront:flyxnxButton];

if (flyaniButton) [mainWindow bringSubviewToFront:flyaniButton];

if (aimKillButton) [mainWindow bringSubviewToFront:aimKillButton];

if (flyUltraButton) [mainWindow bringSubviewToFront:flyUltraButton];


if (speedTimeButton) [mainWindow bringSubviewToFront:speedTimeButton];

if (autoTelekillButton) [mainWindow bringSubviewToFront:autoTelekillButton];

if (aimkillTestV2Button) [mainWindow bringSubviewToFront:aimkillTestV2Button];

if (autoMapButton) [mainWindow bringSubviewToFront:autoMapButton];

if (autoFireButton) [mainWindow bringSubviewToFront:autoFireButton];


if (enableCrossPatrolButton) [mainWindow bringSubviewToFront:enableCrossPatrolButton];

if (silentAimButton) [mainWindow bringSubviewToFront:silentAimButton];
    

        if (mapButton) [mainWindow bringSubviewToFront:mapButton]; // ✅ زدنا MAP هنا
        // نفس الوظائف الأصلية
        ImDrawList* draw_list = ImGui::GetBackgroundDrawList();
        get_players();
        aimbot();
        game_sdk->init();
        RunAimkillSendLoop();
        RunAimkillV2Loop();
        RunAimkillTakeLoop();
        //DrawAntiAimKillMenu();
        TAimkillTestV2();
        RunTeleportWheel();
        if (Vars.AimFov > 0) {
            Vars.isAimFov = true;
        } else {
            Vars.isAimFov = false;
        }
        
        ImGui::Render();
        ImDrawData* draw_data = ImGui::GetDrawData();
        ImGui_ImplMetal_RenderDrawData(draw_data, commandBuffer, renderEncoder);
          
        [renderEncoder popDebugGroup];
        [renderEncoder endEncoding];

        [commandBuffer presentDrawable:view.currentDrawable];
    }
    if (Expiry_IsExpired()) {
        Expiry_SilentlyKill();
        SILENT_KILL();
    }
    [commandBuffer commit];
}

- (void)mtkView:(MTKView*)view drawableSizeWillChange:(CGSize)size
{
    
}

- (UIColor *)getPixelColorAtPoint:(CGPoint)point {
    unsigned char pixel[4] = {0};
    CGColorSpaceRef colorSpace = CGColorSpaceCreateDeviceRGB();
    CGContextRef context = CGBitmapContextCreate(pixel, 1, 1, 8, 4, colorSpace,
        (CGBitmapInfo)kCGImageAlphaPremultipliedLast);
    UIGraphicsPushContext(context);
    [self.view drawViewHierarchyInRect:CGRectMake(-point.x, -point.y,
        self.view.bounds.size.width, self.view.bounds.size.height)
        afterScreenUpdates:NO];
    UIGraphicsPopContext();
    CGContextRelease(context);
    CGColorSpaceRelease(colorSpace);
    return [UIColor colorWithRed:pixel[0]/255.0
                           green:pixel[1]/255.0
                            blue:pixel[2]/255.0
                           alpha:pixel[3]/255.0];
}
/*
// Constructor to apply the hook
__attribute__((constructor))
static void INIT_PATCH_NAME(void) {
    InlineHook(ENCRYPTOFFSET("0x56524D4"), old_AutoFire, _AutoFire);
}
*/

@end