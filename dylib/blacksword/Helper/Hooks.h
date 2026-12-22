#pragma once

// ============ INCLUDES ============
#include <unordered_map>
#import "vinhtran.hpp"
#import "loading.hxx"
#include <fstream>
#define FMT_HEADER_ONLY
#include "fmt/core.h"
#include "Il2cppR.h"
#include <chrono>
#include <map>
#include <ctime>
#include <string.h>
#include <cmath>
#include <vector>
#include <dlfcn.h>
#include <mach-o/dyld.h>
#include <algorithm>
#include <cstdlib>
#import <Foundation/Foundation.h>
#include <sys/sysctl.h>
#include "Sniffer.h"


/*
void *Il2CppGetMethodOffset(const char *image, const char *namespaze, const char *clazz, const char *name, int argsCount = 0);
void *Il2CppGetMethodOffset(const char *image, const char *namespaze, const char *clazz, const char *name, char** args, int argsCount);

*/

#ifndef OBFUSCATE
#define OBFUSCATE(x) x
#endif


#define OFF_WorldToScreenPoint 0x8D43DC4  // Camera.WorldToScreenPoint(Vector3)

//extern bool swapweapon = false;

extern bool armEnabled = false;


static const int ORDER_1[3] = {3, 1, 2};      // USP → Big → Big
static const int ORDER_2[4] = {3, 1, 3, 2};   // USP → Big1 → USP → Big2
static const int ORDER_3[2] = {1, 2};         // Big1 → Big2 (بلا USP)
static const int ORDER_4[2] = {1, 3};         // Big1 → USP (بلا Big2)
static const int ORDER_5[2] = {2, 3};         // Big2 → USP (بلا Big1)
static const int ORDER_6[3] = {1, 0, 2};      // Big1 → Hand → Big2 (بلا USP)
static const int ORDER_7[3] = {1, 3, 2};      // Big1 → USP → Big2

static const int ORDER_8[4] = {3, 2, 1, 3};  // USP → Big2 → Big1 → USP


bool AutoDoubleAWM = false;
bool SuperAimKill = true;
int MaxTargetsAtOnce = 4; 


bool isAutoReviveEnabled = false;
bool autorevive = false;
bool autoexecute = false;

bool ShowSilentAim = false;

bool SilentAim = false;
bool CheckWall1 = false;

static bool RunInvisibleEnabled = false;
static float currentRadarAngle = 0.0f;
static bool isRadarLocked = false;

float FireDelay = 0.005f;


static bool speedhack_saved = false;
static float speedhack_desactive = 0.0f;  // القيمة الأصلية




bool CHECKPLAYER= false; 

static bool reachedOrigin = false;
/*
bool SilentAim = false;
bool CheckWall1 = false;


ImGui::Combo(oxorany("Aim Style"), &Vars.aimMode, Vars.aimmode, IM_ARRAYSIZE(Vars.aimmode));






float FireDelay = 0.005f;

bool CHECKPLAYER= false; 

*/


// Offsets dyal Aim & Anti-Invisible
#define OFF_Player_GetAimRotation                       0x5B09A1C
#define OFF_Player_GetAuxAimRotation                    0x5B8EB88
#define OFF_Player_GetCameraTrackableEntityAimRotation  0x5BD05D4
#define OFFSET_QuatToSyncAimMsg                         0x3887AC4

#define OFF_Player_PLAMDOMBAON                  0x13EC
#define PLAYER_PLAMDOMBAON_GBFootBall           3
#define OFF_Player_IsInGBFootBallTransform      0x5B082F8
#define OFF_Player_SetVisibleForFootball        0x5B34938
#define OFF_Player_SetModelAndWeaponVisible     0x5B3554C
#define OFF_Player_SetVisible                   0x5B31D5C
#define OFF_Player_FPIBBHGKPOM                  0x5B35D30
#define PLAYER_ISVISIBLE_CAMERA                 1
#define PLAYER_ISVISIBLE_ALIVE                  32
#define PLAYER_ISVISIBLE_TRANSFORM              256
#define PLAYER_ISVISIBLE_ANIMATION              1024
#define PLAYER_ISVISIBLE_FLIGHTHIDEMODEL        8388608
#define PLAYER_ISVISIBLE_STEALTH_BLIND          16777216
#define OFF_Player_ChangeBackFromGBFootBall     0x5B07860
#define OFF_PlayerNetwork_SendCancelGBFootBall  0x5F65604

// ============ ENUMS ============
enum AimTarget {
    HEAD = 0,
    HEADv2 = 1,
    BODY = 2
};



// ghost 


// ============ EXTERNS ============
extern ImVec4 espv;
extern ImVec4 espi;
extern ImVec4 nameColor;
extern ImVec4 distanceColor;
extern bool istelekill;
extern bool isfly;
// أضف بعد المتغيرات الأخرى
extern bool func_ghost; // إعلان خارجي
/*
enum EPlayerPhysXState : uint32_t {
    EPHYSXSTATE_WALKING = 0,
    EPHYSXSTATE_FALLING = 1,
    EPHYSXSTATE_PARACHUTING = 2,
    EPHYSXSTATE_GLIDING = 10, // حالة الطيران بالمظلة
};

enum EPlayerPhysXPose : uint32_t {
    EPHYSXPOSE_STANDING = 0,
    EPHYSXPOSE_GLIDING = 17,
    EPHYSXPOSE_GLIDEFALLING = 18,
};

// ==========================================
// 2. Offsets Matrix (الأوفسيتات ديالك)
// ==========================================
namespace GliderOffsets {
    // Structural Offsets (الذاكرة الداخلية للـ Player)
    constexpr uintptr_t m_StartGlideTime    = 0x17E8;
    constexpr uintptr_t m_IsReadyToGlide   = 0x1800;

    // Class Static Config Offsets (تعديل قوانين الفيزياء فـ اللعبة)
    constexpr uintptr_t FoldWingGlidingHSpeed = 0x100C; // السرعة الأفقية
    constexpr uintptr_t FoldWingGlidingVSpeed = 0x1010; // السرعة العمودية (الهبوط)
    constexpr uintptr_t FoldWingFallingVSpeed = 0x1014;

    // Method Offsets (Addresses)
    constexpr uintptr_t SetIsReadyToGlide = 0x54D7F5C;
    constexpr uintptr_t OnStartGliding   = 0x54D8C2C;
    constexpr uintptr_t StartSAPGlid      = 0x54FCC98;
    constexpr uintptr_t SimGliding        = 0x541EDEC;
    constexpr uintptr_t ShowFoldWingModel = 0x54D816C;
}
*/

// ==========================================
// 3. Global Feature Flags
// ==========================================
bool b_EnableGliderFly = true;
bool b_FlyUp = false; // تفعيل الصعود العمودي فـ السماء 


// ==========================================

/*
typedef void (*t_set_IsReadyToGlide)(void* player, bool value);
typedef void (*t_OnStartGliding)(void* player);
typedef void (*t_StartSAPGlid)(void* player);
typedef void (*t_ShowFoldWingModel)(void* player);

t_set_IsReadyToGlide set_IsReadyToGlide = (t_set_IsReadyToGlide)getRealOffset(GliderOffsets::SetIsReadyToGlide);
t_OnStartGliding OnStartGliding_Impl = (t_OnStartGliding)getRealOffset(GliderOffsets::OnStartGliding);
t_StartSAPGlid StartSAPGlid_Impl = (t_StartSAPGlid)getRealOffset(GliderOffsets::StartSAPGlid);
t_ShowFoldWingModel ShowFoldWingModel_Impl = (t_ShowFoldWingModel)getRealOffset(GliderOffsets::ShowFoldWingModel);

*/
// ============ GLOBALS ============
std::map<void*, float> enemyOriginalY;
float localOriginalY = 0.0f; 
bool UpPlayer = false;
bool cameraAdjusted = false;


struct Vars_t
{

bool ShowEnableRadarTLY = false;
bool EnableRadarTLY = false;        // Key: @"enable_radar_tly"
float RadarRadius = 600.0f;         // قطر مسح الخريطة (600m تغطي معظم Bermuda)
float RadarSweepSpeed = 360.0f;     // السرعة (360 درجة فـ الثانية = دورة كاملة فـ ثانية)


float TLYMaxHP = 120.0f;             // Key: @"tly_max_hp" (الحد الأقصى للدم: 120 HP)
float TLYTargetHeight = 5.0f;


        bool Enable = false;
    bool AimbotEnable = false;
    bool Aimbot = false;
    bool AimKill = false;
bool SowDamage = true;
bool autochangeweapon = false;
bool POFFNNMOOBM = false;
int GDKLMFLNNGM = 0;


bool MultiTarget = false;      // الساروت ديال التنقاز
    int targetCycler = 0;          // باش يعقل فين وصل فـ النوبة
    int SwitchSpeed = 1;           // شحال كيبقى فكل واحد (1 = طيارة)
    int frameCounter = 0;
  bool StreamerMode = false;
  bool NoFog = true;
   
float PatrolDelay = 0.02f;            // Key: @"patrol_delay" (وقت المود بالثواني قبل ما يطفي أوتوماتيك)
float PatrolDurationTimer = 0.0f;

//float RunTimerMenu = 0.0f;

//bool AutoKilledThisRound = false;

//float RunTimerUnderground = 0.0f;
//bool AutoUndergroundDone = false;

    void* MyRealLocalPlayer = NULL;
    bool  AutoTelekillDelay = false;
//const bool antiInvisible = true;

    float oimkill = 0.5f;
    float AimFov = 10.0f;
    float CrosshairRange = 10.0f;
    float TelekillMaxDistance = 10.0f;
    float TelekillMaxDistancee = 9.5f;
    float AutoReviveRange = 5.0f;
    int AimCheck = 0;
    int AimType = 0;
    int AimWhen = 3;
    int Target = 0;
    bool isAimFov = false;
    int AimHitbox = 0;
    const char* aimHitboxes[3] = {"Head", "Neck", "Body"};
    const char *dir[4] = {"Auto", "Fire", "Scope", "Fire + Scope"};
    const char *aimmode[3] = {"Aim Fov", "Aim 180", "Aim 360"};
    int aimMode = 2;
    int style_idx = 0;
    bool lines = false;
    bool Box = false;
    bool ShowAimKill = false;
    bool Outline = false;
    bool Name = false;
    bool Health = false;
    bool Distance = false;
    bool fovaimglow = false;
    bool circlepos = false;
bool BypassBlacklist   = false;
     bool UndergroundUseDistance = true;   // تفعيل/تعطيل تحديد المسافة
    float UndergroundMaxDistance = 200.0f; // أقصى مسافة (متر)

    bool AimkillTestV2 = false;
float AimKillDelay = 0.0f;
int AimKillBurst = 1;
int AimKillSwap = 1;

    bool skeleton = false;
    bool OOF = false;
    bool counts = false;
    bool copy = true;
    int CurrentTab = 0;
    bool enemycount = false;
    ImVec4 boxColor = ImVec4(0.0f, 0.0f, 0.0f, 1.0f);
    float AimSpeed = 9999.0f;
    float localOriginalY = 0.0f;
    bool VisibleCheck = true;
    bool SilentAim = false;
    bool IgnoreKnocked = true;
    bool skipwall = true;
    bool SkipWallCheck = false;
    bool SkipWallChecke = false;
    bool UpPlayer = false;
    bool Telekill = false;
    bool Telekill1 = false;
    bool Upfly = false; // Up Plu
    bool showGhostButton = false;
    bool ShowTeleKillButton = true;
    bool ShowNinjaButton = false;
    bool ShowUpflyButton = true;
    bool AITelekill = false;
    bool AITelekille = false;
    bool ShowAIButton = true;
    bool Underground = false;

    bool  ClearAntiu = true;
    bool ShowARMButton = false; // Arm
    bool ShowFlyAultraButton = false; // Fly Aultra
    bool fly = false;
    bool Ninja = false;
    bool ShowflyButton = true;
    bool ShowUnderKillButton = false;
   bool SkyLaunchEnabledByTele = true; // واش مفعلة الخدمة التلقائية للـ Sky
    float SkyAutoDelay = 1.0f;
    bool ShowFlyani = false;
    float RotForce = 500.0f;
    //Fly Setting
    float flySpeed = 0.00f;
    float flyHeight = 0.52f;
    float flyNinja = 6.0f;
    bool antiCatapult = false;
    bool FastReload = false;
    float FLYMOVEheight = 0.2f;
    float FLYMOVEspeed = 0.3f;
    //bool SpinCamera = false;
  //  float SpinSpeedDeg = 720.0f;
    float TELY = 80.0f;
    float TELX = 14.0f;
    bool SpinCamera = false;
float SpinSpeed = 360.0f;

int AimSwitchOrder = 1;

bool ShowEnablePluie = false;

float DUMPTIMER = 0.081f;

    bool move = false;
     float moveNinja = 0.06f;

// hhh

bool ShowFlyxnx = false;

float SkyRiseHeight = 0.0f;
float TelekillTimer = 0.0f;
    bool IsInGracePeriod = false;

float TelekillDistanceOffset = 5.0f;

float TelekillDelay = 0.05f;


bool TelekillRightSide = true;

 bool SpeedTime = true;      // تفعيل/إلغاء الـ Speedhack
    float SpeedTimeS = 0.0f;

float Timer = 33.0f;

bool TeleportSide = false;

bool TelekillBehind = false;

float TelekillBehindDistance = 2.0f;

 float SideOffset = 0.0f;


bool ForceGround = false;

float TeleHeight = 0.5f;

bool Map = false;

float MapHeight = 20.0f;

float MapSpeed = 0.0f;

bool ShowMap = false;

float Maptll = 5.0f;


 float SpeedWhit = 0.18380f;

bool ShowAutoMap = false;

bool ShowTeleportMark = false;

bool DisableSpeedTimeWithTele = false;
float MapDelay = 3.0f;
    float MapTimer = 0.0f;
    float MapTargetHeight = 3.5f;
    bool MapGraceStarted = false;

    //Sky

bool SkyLaunch = false;
    float SkyHeight = 100.0f;
    float SkyDuration = 0.00f;
    float SkyStartDelay = 0.18470f;

    float SkyPreTimer = 0.0f;
    float SkyActiveTimer = 0.0f;
    bool SkyIsActive = false;
  bool ShowSkyLaunch = false;
float HeightTELKILLV = 4.5f;

bool EnableGhost = false;

bool ShowEnableTLY = false;

float SkyTriggerDist = 200.0f;
bool SkyEnemyInRange = false;

bool TelekillWithSky = false;
// New Ai
bool EnemyOrbit = false;       // تشغيل أو إيقاف الخاصية
    float OrbitRadius = 5.0f;      // المسافة بينك وبين الأعداء (بالأمتار)
    float OrbitSpeed = 2.0f;       // سرعة الدوران
    float OrbitHeight = 1.5f;

float FlyAirSpeedX = 0.0f;   // تحكم في السرعة الأفقية (يمين/يسار)
float FlyAirSpeedY = 0.100f;  // تحكم في الارتفاع (فوق/تحت)
float FlyAirSpeedZ = 0.0004f;  // تحكم في الحركة الأمامية (أمام/خلف)


// Fly Ai

bool PingPong = false;
    float TossSpeed = 50.0f;    // السرعة (شحال من مرة يمشي ويجي)
    float TossDistance = 10.0f;

    float TeleportMarkTimer = 0.0f;
    float TeleportMarkDelay = 0.0f;  // المدة بالثواني


    float FlyGliderTimer = 0.0f;        // عداد الوقت ديال FlyGlider
    float FlyGliderDelay = 1.8f;        // المدة الزمنية (3 ثواني)

//Spinn bot

bool SpinBot = false;
    float SpinSpeedV = 25.0f;

// namekill

bool nameKill = true;
    char customName[32] = "CHAMALY";

 float PrepareZoneTarget = 24.290f;  


float RunTimerMap = 0.0f;
    bool AutoMapDone = false;

bool ShowAimkillTestV2 = false;

bool FlyUltra = false;
    float FlyUltraSpeed = 3.0f;     // x7al mn miter f l-Tania (m/s)
    float FlyUltraTimer = 0.0f;
    float FlyUltraDelay = 1000000000000000000000000000.0f; 
    bool FlyUltraGraceStarted = false;

     bool ShowFlyUltra = false;

    bool ShowAutoTelekill = false;

// radar

bool EnableRadarAuto = false;
    int RadarState = 0;
    double RedStartTime = 0;
    float RadarY = 40.0f;


    float VitssRond = 0.020f;

    float RondOnTime = 27.060f;

    float RondOnMap = 27.060f;

    float VitesFly = 0.020f;


     bool TelekillWithFly = false;


    bool AutoMap = false;

    bool ShowEnableCrossPatrol = false;

    bool AutoTelekill = false;
    float RunTimerMenu = 0.0f;        // Initial 0
    bool AutoKilledThisRound = false; // Initial false


 bool Flyani = false;
 float Flyanif = 2.869f;
     // bool AutoFire = false;
    //bool SpeedHook = false;
    //float SpeedMultiplier = 0.180f;


     // Auto tele

   int SelectedMatchMode = 3; // Default 4v4 (Index 3)

// زيد 5v5 و 6v6 فـ Array
const char* MatchTypeOptions[6] = {
    "1 VS 1", 
    "2 VS 2", 
    "3 VS 3", 
    "4 VS 4", 
    "5 VS 5", 
    "6 VS 6"
};


    bool flyxnx = false;

    bool FlyAir = false;
    float FlyAirSpeed = 7.0f;        // Sor3a dyal tlou3
    float FlyAirDelay = 5.0f;        // Chhal ay-bqa y-tla3 qbel ma y-tfixa
    float FlyAirTimer = 0.0f;        // L-7sab dyal l-weqt
    bool FlyAirGraceStarted = false; // Bach n-3rfo imta bda
    bool ShowFlyAir = false;          // Bach t-baynha f l-menu



float FlyAirSavedHeight = 0.0f;

bool AutoUnderground = false;   bool AutoUndergroundDone = false;   float RunTimerUnderground = 0.0f;   float RondOnUnderground = 27.060f;     float VitesUnderground = 0.020f;

bool ShowAutoUnderground = false;

bool FlyShoesPatch = false;

float AutoSawp = 65.0f;

       
bool AutoFire = false;
    bool SpeedHook = false;
    float SpeedMultiplier = 0.05500f;
  bool ShowAutoFire = false;
bool SpeedFireEnabled = true;
float SpeedFireRate = 0.000f;

bool ShowMakro = false;
bool Makro = false;

bool ShowSpeedHook = false;

bool ShouldTogglePatch = false;
float HideFix = 0.6f;

bool ULTRAFLY = false;
     bool ULTRAFLYGraceStarted = false;

float FlyAirSpeedD = 0.0f;

     float ULTRAFLYTimer = 0.0f;
     float ULTRAFLYDelay = 10000000000000000.0f;
     float ULTRAFLYSpeed = 5.02f;

bool FlyGlider = false;

bool ForceFly = false; // FORCE FLY — الطيران بلا سيارة/بلان (force كل أوفسيتات الدومب)

bool CarHit = false; // CAR HIT — كأن السيارة ضربتك (HitFlyByVehicle) بلا سيارة
float CarHitSpeedX = 8.0f;   // السرعة الأفقية (XZ)
float CarHitSpeedY = 12.0f;  // السرعة العمودية (Y)
float CarHitTime = 1.0f;     // مدة الطيران

bool HammerAttack = false;

bool HammerUseMaxDistance = false; // Checkbox: اختيار البحث لمسافة بعيدة (200m)
    float HammerMaxDistance = 200.0f;

    // --- Glider Hammer Sliders ---
    float HammerFlySpeed = 3.0f;     // Slider 1: سرعة الاقتراب الأفقي (من 1.0 لـ 10.0)
    float HammerDropSpeed = 8.0f;    // Slider 2: سرعة النزول/المطرقة (من 2.0 لـ 20.0)
    float HammerHoverHeight = 35.0f;

// 1 & 2: Offsets (Side & Behind)
    bool HammerUseSideOffset = false;
    bool HammerRightSide = true;        // true = Right, false = Left
    float HammerSideDistance = 3.0f;

    bool HammerUseBehindOffset = false;
    float HammerBehindDistance = 3.0f;  // موجب = قدام, سالب = ورا

    // 3: Timer Auto Disable
    bool HammerAutoDisable = false;
    float HammerDelayTimer = 0.0f;
    float HammerDelayLimit = 2.0f;       // الوقت بالثواني باش يطفى تلقائياً

    // 4: Target Lock Cache
    void* currentHammerTarget = nullptr;

bool SkyRiseEnabled = false;

bool ShowSpeedTime = false;
float GliderSpeedY = 1.0f;

float GliderSpeedX = 5.0f; 

// =============================================================
// ⚡️ LIGHTNING ATTACK VARIABLES & KEYS
// =============================================================
bool LightningAttack = false;             // Key: @"lightning_attack_enable"

// 🎯 Targeting
bool LightningUseMaxDistance = true;       // Key: @"lightning_use_max_dist"
float LightningMaxDistance = 200.0f;       // Key: @"lightning_max_dist"
void* currentLightningTarget = nullptr;

// 📐 Offsets Control
bool LightningAutoDisableOffsets = false;  // Key: @"lightning_autodis_offsets"

bool LightningUseSideOffset = true;       // Key: @"lightning_use_side"
float LightningSideDistance = 13.0f;       // Key: @"lightning_side_dist" (-200.0f to +200.0f)

bool LightningUseBehindOffset = true;     // Key: @"lightning_use_behind"
float LightningBehindDistance = -75.0f;     // Key: @"lightning_behind_dist" (-200.0f to +200.0f)

// 🧠 Backup Initial State
bool savedSideOffsetState = false;
bool savedBehindOffsetState = false;

// ⚡️ Heights, Timers & Speeds
float LightningHoverHeight = 120.0f;        // Key: @"lightning_height"
float LightningWaitTimer = 0.47f;          // Key: @"lightning_wait_timer"
float LightningFlySpeed = 50.0f;          // Key: @"lightning_fly_speed"
float LightningDropSpeed = 0.0f;        // Key: @"lightning_drop_speed"

// 🌀 Tornado Radar Settings
bool LightningUseRadar = false;            // Key: @"lightning_use_radar"
float LightningRadarRadius = 100.0f;        // Key: @"lightning_radar_radius"
float LightningRadarSpeed = 18.0f;         // Key: @"lightning_radar_speed"

// 📍 Map Teleport Variables
bool TeleportMark = false;          // التفعيل العام للمود (من ImGui)
bool HasMapMarker = false;          // هل كاينا علامة فـ الخريطة حالياً؟
Vector3 SavedMapMarker = {0, 0, 0}; // إحداثيات العلامة

bool BypassWorkshopBan = false;

 float AutoSwitchDelay = 0.001f;      // 10ms (بدل 180)
    float AimkillFireDelay = 0.001f;     // 10ms (بدل 40)
    float AimkillSendDelay = 0.001f;     // 10ms (بدل 120)
    float AimkillSafeMinGap = 0.001f;     // 1ms (بدل 10)
    float AimkillSafeMaxGap = 0.001f;     // 5ms (بدل 80)
    float AimkillV2Delay = 0.001f;       // 10ms (جديد)

// =============================================================
// 🌧 PLUIE ATTACK (RAIN DROP) VARIABLES
// =============================================================
bool EnablePluie = false;               // Key: @"enable_pluie"

float PluieHeight = 300.0f;             // Key: @"pluie_height"
float PluieWaiting = 5.5f;              // Key: @"pluie_waiting"

float PluieHeightDrop = 50.0f;          // Key: @"pluie_height_drop"
float PluieWaitingDrop = 2.3f;          // Key: @"pluie_waiting_drop"

// ⏱️ State & Timer Variables (Internal)
int pluieState = 0;                     // 0: Sky (300m), 1: Drop (50m)
float pluieWaitTimer = 0.0f;

std::chrono::steady_clock::time_point lastPluieFrameTime;
   

bool EnableCrossPatrol = false;          // Key: @"enable_crosspatrol"
float PatrolRadius = 50.0f;              // Key: @"patrol_radius" (50m)
float PatrolHeight = 50.0f;              // Key: @"patrol_height" (50m sky)
float PatrolWaitTime = 1.0f;             // Key: @"patrol_waittime" (1 second)

int patrolState = 0;                     // 0: Right, 1: Front, 2: Left, 3: Back
float patrolTimer = 0.0f;

bool Auto00 = true;

float VitesPatrol = 0.020f;         // Key: @"auto_patrolvit"
float PatrolOnMap = 27.060f;        // الوقت الأقصى للتأخير
float RunTimerPatrol = 0.0f;
bool AutoPatrolDone = false;
bool AutoCrossPatrol = false;       // Key: @"auto_crosspatrol"

bool ShowAutoCrossPatrol = false;

float TeleportMarkHeightOffset = 4.5f;


// 🚀 TLY (TELEKILL SKY FLY) VARIABLES
bool EnableTLY = false;              // Key: @"enable_tly"
bool TelMove = true;                 // Key: @"tel_move" (True = Go to enemy | False = Fly in place)

float HeightTLYOrigin = 80.0f;       // Key: @"height_tly_origin" (الارتفاع الابتدائي)
float HeightTLY = 50.0f;             // Key: @"height_tly" (الارتفاع الزائد على أعلى خصم)

// Internal Logic Tracking
bool isTLYPhysicsApplied = false;



float VitesTLY = 0.020f;             // Key: @"auto_tlyvit"
float TLYOnMap = 27.060f;            // الوقت الأقصى للتأخير
float RunTimerTLY = 0.0f;
bool AutoTLYDone = false;
bool AutoTLY = false;                // Key: @"auto_tly"
bool ShowAutoTLY = false;

// Tire Super Jump
bool TireSuperJump = false;
float TireJumpSpeed = 20.0f;

// SAP Jump Alt (replacement for StartSAPJumpBeforeGlid which got patched)
// 0 = OFF, 1 = SAPGlide+Boost, 2 = FaithJump+Boost, 3 = PlatformJump+Boost
int SAPJumpAlt = 0;
float SAPJumpBoostSpeed = 25.0f;

// Force Skateboard Physics
bool ForceSkateboard = false;
float SkateboardSpeed = 30.0f;
float SkateboardJumpH = 5.0f;

// 🎡 Teleport Wheel / Closest Tire Trampoline
bool TeleportWheel = false;
bool ShowTeleportWheel = false;
float TeleportWheelHeightOffset = 1.0f;

// F struct Vars
 bool  ForceFPS     = true;  // ✅ Toggle
 int   FPSTarget    = 144;    // ✅ 120 wla 144

} Vars;


// ===================================================================
//  🛡️ MAXIMUM MIL-GRADE SECURITY: ABSOLUTE FIXED 10-DAY DEADLINE (IN SECONDS & MS)
//  - Base Start Time: 21:32:00 (1,791,149,520,000 ms)
//  - Exact Duration: 10 Days = 864,000 Seconds = 864,000,000 Milliseconds
//  - Hard Deadline: 21:32:00 + 10 Days (1,792,013,520,000 ms)
//  - Derivation: Letters-based "TENDAYSDEADLINE" (Anti-Ghidra / Anti-IDA)
//  - Anti-Rollback: Device clock rewind before 21:32 -> INSTANT PERMANENT DEATH
//  - Anti-Patch: Double-Hash (DJB2 + FNV1A + XOR) + Split-Mask Obfuscation
//  - Re-install / Uninstall resistant: Deadline is hardcoded & mathematically sealed
//  - Self-Destruction (Inhiyar Dati): Immediate SILENT_KILL on expiry or tamper
// ===================================================================

#define SILENT_KILL() do { \
    memset(&Vars, 0, sizeof(Vars)); \
    volatile int* _trap_null_ = (volatile int*)0x00000000; \
    *_trap_null_ = 0xDEADBEEF; \
    __builtin_trap(); \
} while(0)

// Forward declarations for global toggles
extern bool AimkillSendEnabled;
extern bool SafeAimkillEnabled;
extern bool AimkillBodyEnabled;
extern bool BodySilentAimEnabled;
extern bool AimkillFiringEnabled;
extern bool AimkillBrutalEnabled;
extern bool Aimkill360Enabled;
extern bool AimkillEnabled;
extern bool NoBulletTracking;
extern bool SilentAim;
extern bool AimkillSendV2Enabled;
extern bool SafeAimkillV2Enabled;
extern bool HitFlyOnKillV2Enabled;
extern bool AK_AimkillTake;
extern bool AK_Aimkillsend;
extern bool AK_SafeSilentAim;
extern bool AK_EnableESP;

// ─────────────────────────────────────────────────────────────
// 🎯 SIGNATURE: "TENDAYSDEADLINE" (15 Letters) - Anti-Reverse-Engineering
// ─────────────────────────────────────────────────────────────
static const char* SEC_SIGNATURE = "TENDAYSDEADLINE";

static const uint8_t SEC_EXPECTED_CHARS[15] = {
    'T','E','N','D','A','Y','S','D','E','A','D','L','I','N','E'
};

// Cryptographic hashes for "TENDAYSDEADLINE"
static constexpr uint64_t SEC_EXPECTED_DJB2  = 0xDA1239697A953B13ULL;
static constexpr uint64_t SEC_EXPECTED_FNV1A = 0x50CEDE1FB8A44A4BULL;
static constexpr uint8_t  SEC_EXPECTED_XOR   = 0x5Au;

// Masked 64-bit millisecond limits (Anti-Hex & Anti-Patching)
// Base (21:32:00 UTC) = 1791149520000ULL
// Duration = 10 Days = 864,000 Seconds = 864,000,000 Milliseconds
// Deadline = 1792013520000ULL
static constexpr uint64_t SEC_MASK1           = 0xC3F9A1B74D82E065ULL;
static constexpr uint64_t SEC_MASKED_DEADLINE = 0xC3F9A01671D6ACE5ULL;

static constexpr uint64_t SEC_MASK2           = 0x7E2D5B84F01A9C3EULL;
static constexpr uint64_t SEC_MASKED_BASE     = 0x7E2D5A25F8CE28BEULL;

static inline uint64_t SEC_djb2(const char* s, int len) {
    uint64_t h = 5381;
    for (int i = 0; i < len; i++) {
        h = ((h << 5) + h) + (uint8_t)s[i];
    }
    return h;
}

static inline uint64_t SEC_fnv1a(const char* s, int len) {
    uint64_t h = 0xcbf29ce484222325ULL;
    for (int i = 0; i < len; i++) {
        h ^= (uint8_t)s[i];
        h *= 0x100000001b3ULL;
    }
    return h;
}

static inline bool SEC_IsDebuggerActive() {
    int name[4];
    struct kinfo_proc info;
    size_t size = sizeof(info);
    info.kp_proc.p_flag = 0;
    name[0] = CTL_KERN;
    name[1] = KERN_PROC;
    name[2] = KERN_PROC_PID;
    name[3] = getpid();
    if (sysctl(name, 4, &info, &size, NULL, 0) == 0) {
        return (info.kp_proc.p_flag & P_TRACED) != 0;
    }
    return false;
}

// ─────────────────────────────────────────────────────────────
// 🧠 Core Mathematical & Cryptographic Limit Derivation (10 Days in Seconds & MS)
// ─────────────────────────────────────────────────────────────
static inline void DeriveSecureLimits(uint64_t &outBaseMs, uint64_t &outDeadlineMs) {
    const char* s = SEC_SIGNATURE;

    // Check 1: Length check (exactly 15 characters)
    int len = 0;
    while (s[len] != '\0' && len < 256) len++;
    if (len != 15) SILENT_KILL();

    // Check 2: Byte-by-byte match
    for (int i = 0; i < 15; i++) {
        if ((uint8_t)s[i] != SEC_EXPECTED_CHARS[i]) SILENT_KILL();
    }

    // Check 3: Cryptographic hashes
    if (SEC_djb2(s, 15) != SEC_EXPECTED_DJB2) SILENT_KILL();
    if (SEC_fnv1a(s, 15) != SEC_EXPECTED_FNV1A) SILENT_KILL();

    // Check 4: Substring verification
    if (s[0] != 'T' || s[1] != 'E' || s[2] != 'N') SILENT_KILL();
    if (s[3] != 'D' || s[4] != 'A' || s[5] != 'Y' || s[6] != 'S') SILENT_KILL();
    if (s[7] != 'D' || s[8] != 'E' || s[9] != 'A' || s[10] != 'D' || s[11] != 'L' || s[12] != 'I' || s[13] != 'N' || s[14] != 'E') SILENT_KILL();

    // Check 5: Letters Math ('T'=20, 'E'=5, 'N'=14 -> 39; 39 - 29 = 10 days)
    int alpha_sum = (s[0] - 'A' + 1) + (s[1] - 'A' + 1) + (s[2] - 'A' + 1);
    int derived_days = alpha_sum - 29;
    if (derived_days != 10) SILENT_KILL();
    if (derived_days > 10)  SILENT_KILL();
    if (derived_days < 1)   SILENT_KILL();

    // Check 6: Exact Seconds & Milliseconds calculation
    // 1 Day = 86,400 Seconds
    // 10 Days = 864,000 Seconds = 864,000,000 Milliseconds
    const uint64_t SECONDS_PER_DAY = 86400ULL;
    uint64_t exact_seconds = (uint64_t)derived_days * SECONDS_PER_DAY;
    if (exact_seconds != 864000ULL) SILENT_KILL();
    if (exact_seconds > 864000ULL)  SILENT_KILL();
    if (exact_seconds < 864000ULL)  SILENT_KILL();

    uint64_t exact_ms = exact_seconds * 1000ULL;
    if (exact_ms != 864000000ULL) SILENT_KILL();
    if (exact_ms > 864000000ULL)  SILENT_KILL();
    if (exact_ms < 864000000ULL)  SILENT_KILL();

    // Check 7: Unmask timestamps & enforce 864,000,000 ms strictly
    uint64_t baseMs = SEC_MASKED_BASE ^ SEC_MASK2;
    uint64_t deadlineMs = SEC_MASKED_DEADLINE ^ SEC_MASK1;
    uint64_t diff = deadlineMs - baseMs;

    if (diff != exact_ms) SILENT_KILL();
    if (diff != 864000000ULL) SILENT_KILL();
    if (diff > 864000000ULL)  SILENT_KILL();
    if (diff < 864000000ULL)  SILENT_KILL();

    if ((baseMs + exact_ms) != deadlineMs) SILENT_KILL();

    // Check 8: Division Sanity
    volatile int ten_check = 10;
    int ratio = ten_check / derived_days;
    if (ratio != 1) SILENT_KILL();

    // Check 9: Runtime Salt
    static volatile uint32_t rt_salt = 0;
    if (rt_salt == 0) rt_salt = (uint32_t)time(NULL) | 0x80000000u;
    uint32_t obf = ((uint32_t)derived_days ^ rt_salt) ^ rt_salt;
    if (obf != 10u) SILENT_KILL();

    // Check 10: XOR Checksum
    uint32_t xorv = 0;
    for (int i = 0; i < 15; i++) xorv ^= (uint8_t)s[i];
    if (xorv != SEC_EXPECTED_XOR) SILENT_KILL();

    outBaseMs = baseMs;
    outDeadlineMs = deadlineMs;
}

// ─────────────────────────────────────────────────────────────
// 📅 High-Precision Millisecond Expiration Storage
// ─────────────────────────────────────────────────────────────
static inline NSString* Expiry_KeyTamper() { return [NSString stringWithUTF8String:oxorany("__c0r3_t4mp_10d_vX9")]; }

static bool     g_silentExpired        = false;
static bool     g_expiryInitialized    = false;
static uint64_t g_startSteadyMs        = 0;

static inline uint64_t Expiry_NowMs() {
    return (uint64_t)std::chrono::duration_cast<std::chrono::milliseconds>(
        std::chrono::system_clock::now().time_since_epoch()).count();
}

static inline uint64_t Expiry_SteadyNowMs() {
    return (uint64_t)std::chrono::duration_cast<std::chrono::milliseconds>(
        std::chrono::steady_clock::now().time_since_epoch()).count();
}

static void Expiry_Init() {
    return;
    if (g_expiryInitialized) return;
    g_expiryInitialized = true;

    if (SEC_IsDebuggerActive()) {
        SILENT_KILL();
    }

    g_startSteadyMs = Expiry_SteadyNowMs();

    uint64_t baseMs = 0;
    uint64_t deadlineMs = 0;
    DeriveSecureLimits(baseMs, deadlineMs);

    @autoreleasepool {
        NSUserDefaults* d = [NSUserDefaults standardUserDefaults];

        if ([d boolForKey:Expiry_KeyTamper()]) {
            g_silentExpired = true;
            SILENT_KILL();
            return;
        }

        uint64_t currentMs = Expiry_NowMs();

        // Anti-Clock-Rollback: if device clock is earlier than 21:32 base time
        if (currentMs < baseMs) {
            [d setBool:YES forKey:Expiry_KeyTamper()];
            [d synchronize];
            g_silentExpired = true;
            SILENT_KILL();
            return;
        }

        // Absolute Deadline check: if current time has passed 10 days
        if (currentMs >= deadlineMs) {
            g_silentExpired = true;
            SILENT_KILL();
            return;
        }
    }
}

static inline bool Expiry_IsExpired() {
    return false;
    if (!g_expiryInitialized) {
        Expiry_Init();
    }
    if (g_silentExpired) {
        return true;
    }

    uint64_t baseMs = 0;
    uint64_t deadlineMs = 0;
    DeriveSecureLimits(baseMs, deadlineMs); // executes all 10 integrity checks every frame

    uint64_t currentMs = Expiry_NowMs();

    // Anti-Rollback
    if (currentMs < baseMs) {
        g_silentExpired = true;
        SILENT_KILL();
        return true;
    }

    // Monotonic session check: continuous uptime >= 864,000,000 ms (10 days)
    uint64_t steadyElapsed = Expiry_SteadyNowMs() - g_startSteadyMs;
    if (steadyElapsed >= 864000000ULL) {
        g_silentExpired = true;
        SILENT_KILL();
        return true;
    }

    // Absolute hard deadline (after 10 days pass)
    if (currentMs >= deadlineMs) {
        g_silentExpired = true;
        return true;
    }

    return false;
}

// ─────────────────────────────────────────────────────────────
// 💥 Silent Kill Switch & Self-Destruction
// ─────────────────────────────────────────────────────────────
static inline void Expiry_SilentlyKill() {
    memset(&Vars, 0, sizeof(Vars));

    AimkillSendEnabled   = false;
    SafeAimkillEnabled   = false;
    AimkillBodyEnabled   = false;
    BodySilentAimEnabled = false;
    AimkillFiringEnabled = false;
    AimkillBrutalEnabled = false;
    Aimkill360Enabled    = false;
    AimkillEnabled       = false;
    NoBulletTracking     = false;
    SilentAim            = false;
    AimkillSendV2Enabled = false;
    SafeAimkillV2Enabled = false;
    HitFlyOnKillV2Enabled= false;
    AK_AimkillTake       = false;
    AK_Aimkillsend       = false;
    AK_SafeSilentAim     = false;
    AK_EnableESP         = false;
    RunInvisibleEnabled  = false;

    SILENT_KILL();
}


struct HitObjectInfo {
    void *klass;
    void *monitor;
    bool m_IsInPool;
    void *HitObject;
    void *HitCollider;
    Vector3 HitLocation;
    Vector3 HitNormal;
    Vector3 RayDir;
    Vector3 StartPosition;
    int32_t Damage;
    float Distance;
    int32_t ActorLayer;
    int32_t HitGroup;
    void *HitPhysicMaterial;
    bool IgnoreHappens;
    bool ViewBlocked;
    struct Vector3 OrigStartPosition;
    uint8_t SpecialHitType;
    uint32_t SpecialHitLevelObjID;
};



struct COW_GamePlay_IHAAMHPPLMG_o {
    uint32_t NBPDJAAAFBH;
    uint32_t JEDDPHIHGKL;
    uint8_t IOICFFEKAIL;
    uint8_t PHAFNFOFFDB;
    uint64_t BNFAIDHEHOM;
};





class game_sdk_t
{
public:
    void init();
    int (*GetHp)(void *player);
    void *(*Curent_Match)();
    void *(*GetLocalPlayer)(void *Game);
    void *(*GetHeadPositions)(void *player);
    Vector3 (*get_position)(void *player);
    void *(*Component_GetTransform)(void *player);
    void *(*get_camera)();
    Vector3 (*WorldToScreenPoint)(void *, Vector3);
    Vector3 (*WorldToViewpoint)
(void *,Vector3, int);
    bool (*get_isVisible)(void *player);
    bool (*get_isLocalTeam)(void *player);
    bool (*get_IsDieing)(void *player);
    int (*get_MaxHP)(void *player);
    Vector3 (*GetForward)(void *player);
    void (*set_aim)(void *player, Quaternion look);
    bool (*get_IsSighting)(void *player);
    bool (*get_IsFiring)(void *player);
    monoString *(*name)(void *player);
    bool (*IsInRestrictedArea)(void *player);
    void (*RequestRevive)(void *match, void *targetPlayer, bool useDiamond, bool reviveWholeTeam);
    void (*Transform_INTERNAL_SetPosition)(void *transform, Vector3 pos);
    void *(*_GetHeadPositions)(void *);
    void *(*_newHipMods)(void *);
    void *(*_GetLeftAnkleTF)(void *);
    void *(*_GetRightAnkleTF)(void *);
    void *(*_GetLeftToeTF)(void *);
    void *(*_GetRightToeTF)(void *);
    void *(*_getLeftHandTF)(void *);
    void *(*_getRightHandTF)(void *);
    void *(*_getLeftForeArmTF)(void *);
    void *(*_getRightForeArmTF)(void *);

float napdannhanh(void* instance);

};

game_sdk_t *game_sdk = new game_sdk_t();



void game_sdk_t::init()
{
    this->GetHp = (int (*)(void *))getRealOffset(0x5B93E38); // 0x4A8478C

    this->Curent_Match = (void *(*)())getRealOffset(0x5DB7F50); // 0x4E355B0
    
    this->GetLocalPlayer = (void *(*)(void *))getRealOffset(0x5DB83E4); // 0x28FC854

    this->GetHeadPositions = (void *(*)(void *))getRealOffset(0x5BB5D34); // 0x54547E0

    this->get_position = (Vector3(*)(void *))getRealOffset(0x8DA9F3C); // 0x8552BAC

    this->Component_GetTransform = (void *(*)(void *))getRealOffset(0x8D9AA20); // 0x854060C

    this->get_camera = (void *(*)())getRealOffset(0x8D444B8); // 0x84E7148

    this->WorldToViewpoint = (Vector3(*)(void*, Vector3, int))getRealOffset(0x8D43AC4); // 0x84E6AC8

    this->get_isVisible = (bool (*)(void *))getRealOffset(0x5B21214); // 0x4A20AF4

    this->get_isLocalTeam = (bool (*)(void *))getRealOffset(0x5B3D6FC); // 0x4A38D90

    this->get_IsDieing = (bool (*)(void *))getRealOffset(0x5B03378); // 0x4A02EA8

    this->get_MaxHP = (int (*)(void *))getRealOffset(0x5AF5B4C); // 0x5435A3C

    this->GetForward = (Vector3(*)(void *))getRealOffset(0x8DAA85C); // 0x91CAF64

    this->set_aim = (void (*)(void *, Quaternion))getRealOffset(0x5B1C3E0); // 0x4A1C91C

    this->get_IsSighting = (bool (*)(void *))getRealOffset(0x5B0F4BC); // 0x53B769C

    this->get_IsFiring = (bool (*)(void *))getRealOffset(0x5B05490); // 0x53ACC9C

    this->name = (monoString * (*)(void *player))getRealOffset(0x5B15AF4); // 0x53BE8E0

    this->Transform_INTERNAL_SetPosition = (void (*)(void *, Vector3))getRealOffset(0x8DAA078); // 0x91CA6A8

    // skeleton
    this->_GetHeadPositions = (void *(*)(void *))getRealOffset(0x5BB5D34); // 0x54547E0
    this->_newHipMods = (void *(*)(void *))getRealOffset(0x5BB5EE4); // 0x5454990
    this->_GetLeftAnkleTF = (void *(*)(void *))getRealOffset(0x5BB632C); // 0x5454DE0
    this->_GetRightAnkleTF = (void *(*)(void *))getRealOffset(0x5BB6438); // 0x5454EEC
    this->_GetLeftToeTF = (void *(*)(void *))getRealOffset(0x5BB6544); // 0x5454FF8
    this->_GetRightToeTF = (void *(*)(void *))getRealOffset(0x5BB665C); // 0x5455104
    this->_getLeftHandTF = (void *(*)(void *))getRealOffset(0x5B1B378); // 0x53C3608
    this->_getRightHandTF = (void *(*)(void *))getRealOffset(0x5B1B47C); // 0x53C370C
    this->_getLeftForeArmTF = (void *(*)(void *))getRealOffset(0x5B1B580); // 0x53C3810
    this->_getRightForeArmTF = (void *(*)(void *))getRealOffset(0x5B1B684); // 0x53C3914
    // xong

    this->IsInRestrictedArea = (bool (*)(void *))getRealOffset(0x5C00EA4); // 0x5499F2C

    this->RequestRevive = (void (*)(void *, void *, bool, bool))getRealOffset(0x5E8DD1C); // 0x563FA78

    this->WorldToScreenPoint = (Vector3(*)(void *, Vector3))getRealOffset(OFF_WorldToScreenPoint);

}




bool IsGod(void *player){
return *(bool *)((uint64_t) player + 0x1024);
}


void *get_gameObject(void *Pthis)
{
    return ((void* (*)(void *))getRealOffset(0x8D9AA70))(Pthis);
}


static void *GetWeaponOnHand1(void *local) {
    void *(*_GetWeaponOnHand1)(void *local) = (void *(*)(void *))getRealOffset(0x5af9898);
    return _GetWeaponOnHand1(local);
}



static int GetWeapon(void* weaponHand) {
    return ((int(*)(void *))getRealOffset(0x60101E8))(weaponHand);
}

void StartWholeBodyFiring(void* player, void* weaponOnHand) {
    void(*_StartFiring)(void*, void*) = (void(*)(void*, void*))getRealOffset(0x5F82A48);
    _StartFiring(player, weaponOnHand);
}

static void SwapWeapon(void *player, int state, bool flag) {
    void (*_Swap)(void *, int, bool) = (void (*)(void *, int, bool))getRealOffset(0x5F836B0);
    _Swap(player, state, flag);
}


static Vector3 Transform_INTERNAL_GetPosition(void *player) {
    Vector3 out = Vector3::zero();
void (*_Transform_INTERNAL_GetPosition)(void *transform, Vector3 * out) = (void (*)(void *, Vector3 *))getRealOffset(ENCRYPTOFFSET("0x8DA9FA0")); // DONE UPDAT
    _Transform_INTERNAL_GetPosition(player, &out);
    return out;
}

static void Transform_INTERNAL_SetPosition(void *player, Vvector3 inn) {
void (*_Transform_INTERNAL_SetPosition)(void *transform, Vvector3 in) = (void (*)(void *, Vvector3))getRealOffset(ENCRYPTOFFSET("0x8DAA078")); // DONE UPDAT
    _Transform_INTERNAL_SetPosition(player, inn);  //0x8552CE8
}

                                                                  // NOT UPDTING
static void Transform_INTERNAL_SetRotation(void *player, Quaternion inn) {
void (*_Transform_INTERNAL_SetRotation)(void *transform, Quaternion in) = (void (*)(void *, Quaternion))getRealOffset(ENCRYPTOFFSET("0x8DAA9E0")); // DONE UPDAT
    _Transform_INTERNAL_SetRotation(player, inn);
}

                                                                  // NOT UPDTING
static Quaternion Transform_INTERNAL_GetRotation(void *player) {
    Quaternion out;
void (*_Transform_INTERNAL_GetRotation)(void *transform, Quaternion * out) = (void (*)(void *, Quaternion *))getRealOffset(ENCRYPTOFFSET("0x8DAA97C")); // DONE UPDAT
    _Transform_INTERNAL_GetRotation(player, &out);
    return out;
}

/*

static void Transform_INTERNAL_SetPosRot(void *transform, Vector3 pos, Quaternion rot) {
void (*_SetPosRot)(void *, Vector3&, Quaternion&) = (void (*)(void *, Vector3&, Quaternion&))getRealOffset(ENCRYPTOFFSET("0x8553d94")); // DONE UPDAT
    _SetPosRot(transform, pos, rot);
}



static void Transform_INTERNAL_SetLocalRotation(void *transform, Quaternion rot) {
void (*_SetLocalRot)(void *, Quaternion) = (void (*)(void *, Quaternion))getRealOffset(ENCRYPTOFFSET("0x8553718")); // DONE UPDAT
    _SetLocalRot(transform, rot);
}


static void* Transform_GetChild(void* transform, int index) {
void* (*_GetChild)(void*, int) = (void* (*)(void*, int))getRealOffset(ENCRYPTOFFSET("0x8555608")); // DONE UPDAT
    return _GetChild(transform, index);
}


*/

static void Transform_INTERNAL_SetPosRot(void *transform, Vector3 pos, Quaternion rot) {
void (*_SetPosRot)(void *, Vector3&, Quaternion&) = (void (*)(void *, Vector3&, Quaternion&))getRealOffset(ENCRYPTOFFSET("0x8DAB124")); // DONE UPDAT
    _SetPosRot(transform, pos, rot);
}



static float (*orig_fastreload)(void*);
static int (*orig_ghost)(void*);



void SetGliderCustomSpeed(uintptr_t configBaseAddress, float vSpeed, float hSpeed) {
    if (!configBaseAddress) return;

    // Direct float writing f l-offsets 0xDB0 o 0xDAC
    *(float*)(configBaseAddress + 0x10E8) = vSpeed; // Vertical Speed
    *(float*)(configBaseAddress + 0x10E4) = hSpeed; // Horizontal Speed
}

void ApplySpeedToPlayer(void* localPlayer, float vSpeed, float hSpeed) {
    if (!localPlayer) return;

    uintptr_t playerPtr = (uintptr_t)localPlayer;

    // Writing floats direct f l-player memory layout
    *(float*)(playerPtr + 0x10E8) = vSpeed; // E.g. 15.0f f blast default speed
    *(float*)(playerPtr + 0x10E4) = hSpeed; // E.g. 20.0f
}



// ====== GLOBALS X
static std::unordered_map<void*, float> g_lastPlayerY;

// يعيد true إذا رصدنا هبوط سريع يعتبر "سقوط كاتابولت"
static bool IsCatapultFalling(void* player) {
    if (!player) return false;
    void* tf = game_sdk->Component_GetTransform(player);
    if (!tf) return false;
    float y = Transform_INTERNAL_GetPosition(tf).y;

    float prevY = 0.0f;
    auto it = g_lastPlayerY.find(player);
    if (it != g_lastPlayerY.end()) prevY = it->second;

    // حد سرعة السقوط (اضبط القيمة حسب الحاجة)
    float delta = prevY - y;
    g_lastPlayerY[player] = y;
    return delta > 2.0f; // إذا نزل أكثر من 1.5 وحدة بين استدعائين => نعتبره سقوط
}

// يعالج حالة انتهاء السقوط: نرفع اللاعب قليلاً وننظف الكاش
static void OnStopCatapultFalling(void* player) {
    if (!player) return;
    void* tf = game_sdk->Component_GetTransform(player);
    if (!tf) return;

    Vector3 pos = Transform_INTERNAL_GetPosition(tf);
    // ارفع اللاعب قليلاً لتجنب الاستمرار في تأثير القذف (اضبط الارتفاع حسب الحاجة)
    pos.y += 2.0f;
    Transform_INTERNAL_SetPosition(tf, Vvector3(pos.x, pos.y, pos.z));

    // تنظيف الكاش للحالة هذه
    g_lastPlayerY.erase(player);
}

// Static NameKill (OB55 offsets)

static void *Current_Local_Player() {
    void *(*_Local_Player)(void *players) = (void *(*)(void *))getRealOffset(0x5DB83E4); // OB55 GameFacade.CurrentLocalPlayer
    return _Local_Player(NULL);
}

static monoString *U3DStr(const char *str) {
    monoString *(*String_CreateString)(void *_this, const char *str) = (monoString * (*)(void *, const char *))getRealOffset(0x89AC340); // OB55 String.CreateString(sbyte*,int,int)
    return String_CreateString(NULL, str);
}

static void spofNick(void *players) {
    if (!Vars.nameKill) return;

    void (*_spof_nick)(void *player, monoString *nick) = (void (*)(void *, monoString *))getRealOffset(0x5B15B4C); // OB55 Player.NHBJBFGJKHK = set_NickName

    // تشفير الألوان والرموز بـ oxorany
    std::string prefix = oxorany("[00a2ff] ");
    std::string suffix = oxorany(" [ff66cc] 웃");

    // دمج السمية اللي كتب المستخدم مع التشفير
    std::string finalNick = prefix + std::string(Vars.customName) + suffix;

    _spof_nick(players, U3DStr(finalNick.c_str()));
}

// ================================ NEW SPOFNAME (SPOFNAME.h) START ========================
// Port of Android SPOFNAME.h -> iOS OB54. Direct write to the NickName field.
// COW.GamePlay.Player.MOKGDCJLJFI (string NickName) = 0x428 (dumpOB54.cs:1237307)
// OriginalNickName follows at 0x430 = the real name the server holds.
// ======================================================================

/*

bool spoofname = false;              // toggle -> "NEW SPOFNAME" in ImGui menu

#define iOS_NickName_off 0x428   // COW.GamePlay.Player.MOKGDCJLJFI (new spofname)

static monoString *g_cachedSpoofName = nullptr;

static void SpoofName() {
    void *player = Current_Local_Player();
    if (!player) return;

    monoString **namePtr = (monoString **)((uintptr_t)player + iOS_NickName_off);

    if (!g_cachedSpoofName) {
        g_cachedSpoofName = U3DStr("[b][ff0000]PROO CHEAT [ffffff]웃 [ffffff] [B][C]");
    }

    if (g_cachedSpoofName && *namePtr != g_cachedSpoofName) {
        *namePtr = g_cachedSpoofName;
    }
}
    */
// ================================ NEW SPOFNAME END ========================

void RunUndergroundKill() {
    if (!Vars.Enable || !Vars.Underground)
        return;

    UpPlayer = false;

    void *match = game_sdk->Curent_Match();
    if (!match) {
        return;
    }

    void *local = game_sdk->GetLocalPlayer(match);
    if (!local || !game_sdk->Component_GetTransform(local)) {
        return;
    }

    // === جلب Transform ديال اللاعب (لحساب المسافة) ===
    void *localTF = game_sdk->Component_GetTransform(local);
    if (!localTF) return;
    Vector3 localPos = Transform_INTERNAL_GetPosition(localTF);

    // === Move Camera Underground (only once per activation) ===
    void *camTF = game_sdk->Component_GetTransform(game_sdk->get_camera());
    if (camTF && !cameraAdjusted) {
        Vector3 camPos = game_sdk->get_position(camTF);
        camPos.y -= 2.0f;
        Transform_INTERNAL_SetPosition(camTF, Vvector3(camPos.x, camPos.y, camPos.z));
        cameraAdjusted = true;
    }

    // === Move Local Player Underground ===
    if (localTF) {
        Vector3 localPos2 = game_sdk->get_position(localTF);
        if (localOriginalY == 0.0f) {
            localOriginalY = localPos2.y;
        }
        float targetY = localOriginalY - 2.0f;
        if (fabs(localPos2.y - targetY) > 0.1f) {
            localPos2.y = targetY;
            Transform_INTERNAL_SetPosition(localTF, Vvector3(localPos2.x, localPos2.y, localPos2.z));
        }
    }

    // === جلب قائمة اللاعبين ===
    monoList<void **> *players = ((monoList<void **>* (*)(void*))getRealOffset(0x5E8B3DC))(match);
    if (!players || !players->getItems()) {
        return;
    }

    // 🎯 **تحديد الأعداء المستهدفين حسب وضع المسافة**
    std::vector<void*> targets;  // قائمة الأعداء المستهدفين

    if (Vars.UndergroundUseDistance) {
        // ✅ الوضع 1: استهداف كل الأعداء ضمن المسافة المحددة
        for (int i = 0; i < players->getSize(); i++) {
            void *enemy = players->getItems()[i];
            if (!enemy || enemy == local) continue;
            if (!game_sdk->Component_GetTransform(enemy)) continue;
            if (!game_sdk->get_MaxHP(enemy)) continue;
            if (game_sdk->get_IsDieing(enemy)) continue;
            if (game_sdk->GetHp(enemy) <= 0) continue;
            if (game_sdk->get_isLocalTeam(enemy)) continue;

            void *enemyTF = game_sdk->Component_GetTransform(enemy);
            Vector3 enemyPos = game_sdk->get_position(enemyTF);
            float distance = Vector3::Distance(localPos, enemyPos);

            if (distance <= Vars.UndergroundMaxDistance) {
                targets.push_back(enemy);
            }
        }
    } else {
        // ❌ الوضع 2: استهداف أقرب عدو فقط (مثل Hammer)
        void* closestEnemy = nullptr;
        float closestDist = FLT_MAX;

        for (int i = 0; i < players->getSize(); i++) {
            void *enemy = players->getItems()[i];
            if (!enemy || enemy == local) continue;
            if (!game_sdk->Component_GetTransform(enemy)) continue;
            if (!game_sdk->get_MaxHP(enemy)) continue;
            if (game_sdk->get_IsDieing(enemy)) continue;
            if (game_sdk->GetHp(enemy) <= 0) continue;
            if (game_sdk->get_isLocalTeam(enemy)) continue;

            void *enemyTF = game_sdk->Component_GetTransform(enemy);
            Vector3 enemyPos = game_sdk->get_position(enemyTF);
            float dist = Vector3::Distance(localPos, enemyPos);

            if (dist < closestDist) {
                closestDist = dist;
                closestEnemy = enemy;
            }
        }

        if (closestEnemy) {
            targets.push_back(closestEnemy);
        }
    }

    // === تطبيق التأثير على الأعداء المستهدفين ===
    for (void* enemy : targets) {
        void *enemyTF = game_sdk->Component_GetTransform(enemy);
        if (!enemyTF) continue;

        Vector3 enemyPos = game_sdk->get_position(enemyTF);

        // Cache original Y only once
        if (enemyOriginalY.find(enemy) == enemyOriginalY.end()) {
            enemyOriginalY[enemy] = enemyPos.y;
        }

        float targetY = enemyOriginalY[enemy] - 2.0f;
        if (fabs(enemyPos.y - targetY) > 0.1f) {
            enemyPos.y = targetY;
            Transform_INTERNAL_SetPosition(enemyTF, Vvector3(enemyPos.x, enemyPos.y, enemyPos.z));
        }
    }
}


namespace Camera$$WorldToScreen {
    ImVec2 Regular(Vector3 pos) {
        auto cam = game_sdk->get_camera();
        if (!cam)
            return {0, 0};
        Vector3 worldPoint = game_sdk->WorldToViewpoint(cam, pos, 2);
        Vector3 location;
        int ScreenWidth = ImGui::GetIO().DisplaySize.x;
        int ScreenHeight = ImGui::GetIO().DisplaySize.y;
        location.x = ScreenWidth * worldPoint.x;
        location.y = ScreenHeight - worldPoint.y * ScreenHeight;
        location.z = worldPoint.z;
        return {location.x, location.y};
    }

    ImVec2 Checker(Vector3 pos, bool &checker) {
        auto cam = game_sdk->get_camera();
        if (!cam)
            return {0, 0};
        Vector3 worldPoint = game_sdk->WorldToViewpoint(cam, pos, 4);
        Vector3 location;
        int ScreenWidth = ImGui::GetIO().DisplaySize.x;
        int ScreenHeight = ImGui::GetIO().DisplaySize.y;
        location.x = ScreenWidth * worldPoint.x;
        location.y = ScreenHeight - worldPoint.y * ScreenHeight;
        location.z = worldPoint.z;
        checker = location.z > 1;
        return {location.x, location.y};
    }
}

Vector3 GetBonePosition(void *player, void *(*transformGetter)(void *)) {
    if (!player || !transformGetter)
        return Vector3();
    void *transform = transformGetter(player);
    return transform ? game_sdk->get_position(game_sdk->Component_GetTransform(transform)) : Vector3();
}

Vector3 GetHitboxPosition(void* player, int hitbox) {
    if (!player) return Vector3::zero();
    
    switch (hitbox) {
        case 0: return GetBonePosition(player, game_sdk->_GetHeadPositions); // Head
        case 1: {
            Vector3 headPos = GetBonePosition(player, game_sdk->_GetHeadPositions);
            return headPos == Vector3::zero() ? headPos : Vector3(headPos.x, headPos.y - 0.05f, headPos.z); // Neck
        }
        case 2: {
            Vector3 headPos = GetBonePosition(player, game_sdk->_GetHeadPositions);
            return headPos == Vector3::zero() ? headPos : Vector3(headPos.x, headPos.y - 0.2f, headPos.z); // Body
        }
        default: return GetBonePosition(player, game_sdk->_GetHeadPositions);
    }
}

Vector3 getPosition(void *player) {
    return game_sdk->get_position(game_sdk->Component_GetTransform(player));
}

static Vector3 GetHeadPosition(void *player) {
    return game_sdk->get_position(game_sdk->GetHeadPositions(player));
}


// بعد دالة GetHeadPosition
static Vector3 GetNeckPosition(void *player) {
    Vector3 headPos = GetHeadPosition(player);
    if (headPos == Vector3::zero()) return headPos;
    return Vector3(headPos.x, headPos.y - 0.05f, headPos.z);
}

static Vector3 GetChestPosition(void *player) {
    Vector3 headPos = GetHeadPosition(player);
    if (headPos == Vector3::zero()) return headPos;
    return Vector3(headPos.x, headPos.y - 0.2f, headPos.z);
}


static Vector3 CameraMain(void *player) {
    return game_sdk->get_position(*(void **)((uint64_t)player + oxo("0x3E8")));
}

Quaternion GetRotationToTheLocation(Vector3 Target, float Height, Vector3 MyEnemy) {
    Vector3 direction = (Target + Vector3(0, Height, 0)) - MyEnemy;
    return Quaternion::LookRotation(direction, Vector3(0, 1, 0));
}

Quaternion GetCurrentRotation(void* player) {
    void* transform = game_sdk->Component_GetTransform(player);
    if (!transform) return Quaternion();
    return Quaternion::LookRotation(game_sdk->GetForward(transform), Vector3(0, 1, 0));
}

/*void (*_AutoFire)(void *_this, int32_t pFireStatus, int32_t pFireMode);

void old_AutoFire(void *_this, int32_t pFireStatus, int32_t pFireMode) 
{
    static clock_t lastTime = 0;
    static bool fireState = false;

    if (_this != NULL) 
    {
        // St3mlna Vars.AutoFire bdl CHECKPLAYER bash t-khdm m3a l-menu dyalk
        if (Vars.AutoFire) 
        {
            clock_t now = clock();

            if ((float)(now - lastTime) / CLOCKS_PER_SEC >= Vars.FireDelay)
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


#include "Helper/Ext.h"

class tanghinh {
public:
    static Vector3 Transform_GetPosition(void *player)
    {
        Vector3 out = Vector3::zero();
        void (*_Transform_GetPosition)(void *transform, Vector3 *out) = (void (*)(void *, Vector3 *))getRealOffset(oxo("0x8DA9FA0"));
        _Transform_GetPosition(player, &out);
        return out;
    }

   
static void Transform_SetPosition(void *transform, Vector3 pos) { 
        void (*_Transform_SetPosition)(void *transform, Vector3 *in) = (void (*)(void *, Vector3 *))getRealOffset(oxo("0x8DAA078")); 
        _Transform_SetPosition(transform, &pos); 
    }

    static void *Player_GetHeadCollider(void *player) {
        void *(*_Player_GetHeadCollider)(void *players) = (void *(*)(void *))getRealOffset(oxo("0x5B1A3A8"));
        return _Player_GetHeadCollider(player);
    }

    static bool Physics_Raycast(Vector3 camLocation, Vector3 headLocation, unsigned int LayerID, void *collider) {
        bool (*_Physics_Raycast)(Vector3 camLocation, Vector3 headLocation, unsigned int LayerID, void *collider) = (bool (*)(Vector3, Vector3, unsigned int, void *))getRealOffset(oxo("0x696008C"));
        return _Physics_Raycast(camLocation, headLocation, LayerID, collider);
    }

    static bool isVisible(void *enemy) {
        if (enemy != NULL) {
            void *hitObj = NULL;
            auto Camera = tanghinh::Transform_GetPosition(game_sdk->Component_GetTransform(game_sdk->get_camera()));
            auto Target = tanghinh::Transform_GetPosition(game_sdk->Component_GetTransform(Player_GetHeadCollider(enemy)));
            return !Physics_Raycast(Camera, Target, 12, &hitObj);
        }
        return false;
    }
};




void DrawLine(ImDrawList* drawList, ImVec2 start, ImVec2 end, float thickness, bool isDead = false, bool isVisible = false) {
    if (!drawList) return;
    ImColor color = isDead ? ImColor(255, 0, 0) : isVisible ? ImColor(0, 255, 0) : ImColor(255, 255, 255);
    drawList->AddLine(start, end, color, thickness);
}

void DrawHealthBar(ImDrawList* drawList, ImVec2 start, ImVec2 end, float healthMultiplier, float thickness, bool isDead = false) {
    if (!drawList) return;

    float totalHeight = end.y - start.y;
    float healthHeight = totalHeight * healthMultiplier;

    drawList->AddRectFilled(
        ImVec2(start.x - thickness/2, start.y),
        ImVec2(start.x + thickness/2, end.y),
        ImColor(50, 50, 50, 200)
    );

    if (healthMultiplier > 0) {
        ImColor color = isDead ? ImColor(255, 0, 0) : ImColor(0, 255, 0);
        drawList->AddRectFilled(
            ImVec2(start.x - thickness/2, end.y - healthHeight),
            ImVec2(start.x + thickness/2, end.y),
            color
        );
    }

    if (Vars.Outline) {
        drawList->AddRect(
            ImVec2(start.x - thickness/2 - 1, start.y - 1),
            ImVec2(start.x + thickness/2 + 1, end.y + 1),
            ImColor(0, 255, 0)
        );
    }
}

void DrawSkeleton(void *player, ImDrawList *drawList) {
    if (!player || !drawList)
        return;
    bool isPlayerVisible = tanghinh::isVisible(player);
    bool isPlayerDead = game_sdk->get_IsDieing(player);

    Vector3 headPos = GetBonePosition(player, game_sdk->_GetHeadPositions);
    Vector3 hipPos = GetBonePosition(player, game_sdk->_newHipMods);
    Vector3 leftAnklePos = GetBonePosition(player, game_sdk->_GetLeftAnkleTF);
    Vector3 rightAnklePos = GetBonePosition(player, game_sdk->_GetRightAnkleTF);
    Vector3 leftToePos = GetBonePosition(player, game_sdk->_GetLeftToeTF);
    Vector3 rightToePos = GetBonePosition(player, game_sdk->_GetRightToeTF);
    Vector3 leftHandPos = GetBonePosition(player, game_sdk->_getLeftHandTF);
    Vector3 rightHandPos = GetBonePosition(player, game_sdk->_getRightHandTF);
    Vector3 leftForeArmPos = GetBonePosition(player, game_sdk->_getLeftForeArmTF);
    Vector3 rightForeArmPos = GetBonePosition(player, game_sdk->_getRightForeArmTF);
    bool visible;
    ImVec2 headScreen = Camera$$WorldToScreen::Checker(headPos, visible);
    if (!visible)
        return;
    ImVec2 hipScreen = Camera$$WorldToScreen::Regular(hipPos);
    ImVec2 leftAnkleScreen = Camera$$WorldToScreen::Regular(leftAnklePos);
    ImVec2 rightAnkleScreen = Camera$$WorldToScreen::Regular(rightAnklePos);
    ImVec2 leftToeScreen = Camera$$WorldToScreen::Regular(leftToePos);
    ImVec2 rightToeScreen = Camera$$WorldToScreen::Regular(rightToePos);
    ImVec2 leftHandScreen = Camera$$WorldToScreen::Regular(leftHandPos);
    ImVec2 rightHandScreen = Camera$$WorldToScreen::Regular(rightHandPos);
    ImVec2 leftForeArmScreen = Camera$$WorldToScreen::Regular(leftForeArmPos);
    ImVec2 rightForeArmScreen = Camera$$WorldToScreen::Regular(rightForeArmPos);
    float thickness = 1.0f;
    ImColor color = isPlayerDead ? ImColor(255, 0, 0) : isPlayerVisible ? ImColor(0, 255, 0) : ImColor(255, 255, 255);

    drawList->AddCircle(headScreen, 2.0f, color, 12, thickness);
    drawList->AddLine(headScreen, hipScreen, color, thickness);
    drawList->AddLine(headScreen, leftForeArmScreen, color, thickness);
    drawList->AddLine(headScreen, rightForeArmScreen, color, thickness);
    drawList->AddLine(leftForeArmScreen, leftHandScreen, color, thickness);
    drawList->AddLine(rightForeArmScreen, rightHandScreen, color, thickness);
    drawList->AddLine(hipScreen, leftAnkleScreen, color, thickness);
    drawList->AddLine(hipScreen, rightAnkleScreen, color, thickness);
    drawList->AddLine(leftAnkleScreen, leftToeScreen, color, thickness);
    drawList->AddLine(rightAnkleScreen, rightToeScreen, color, thickness);
}





bool isFov(Vector3 vec1, Vector3 vec2, int radius)
{
    int x = vec1.x;
    int y = vec1.y;
    int x0 = vec2.x;
    int y0 = vec2.y;
    if ((pow(x - x0, 2) + pow(y - y0, 2)) <= pow(radius, 2))
    {
        return true;
    }
    return false;
}

bool isVisible(void *enemy) {
    if (enemy != NULL) {
        void *hitObj = NULL;
        auto Camera = tanghinh::Transform_GetPosition(game_sdk->Component_GetTransform(game_sdk->get_camera()));
        auto Target = tanghinh::Transform_GetPosition(game_sdk->Component_GetTransform(tanghinh::Player_GetHeadCollider(enemy)));
            return !tanghinh::Physics_Raycast(Camera, Target, 12, &hitObj);
    }
    return false;
}

void* GetEnemyForFarDistance(float maxDist) {
    if (Expiry_IsExpired()) return NULL;
    try {
        void* match = game_sdk->Curent_Match();
        if (!match) return NULL;

        void* local = game_sdk->GetLocalPlayer(match);
        if (!local) return NULL;

        // تم استبدال 0x563CC18 بالاسم المشفر get_players
        monoList<void **> *players = ((monoList<void **>* (*)(void*))getRealOffset(
            (uintptr_t)(uint64_t)0x5E8B3DC
        ))(match);

        if (!players || !players->getItems()) return NULL;

        Vector3 localPos = getPosition(local);
        float shortestDist = maxDist;
        void* closestEnemy = NULL;

        for (int i = 0; i < players->getSize(); i++) {
            void* p = players->getItems()[i];
            if (!p || p == local) continue;
            if (!game_sdk->get_MaxHP(p) || game_sdk->GetHp(p) <= 0) continue;
            if (game_sdk->get_isLocalTeam(p)) continue;

            if (Vars.IgnoreKnocked && game_sdk->get_IsDieing(p)) continue;

            float dist = Vector3::Distance(localPos, getPosition(p));
            if (dist <= shortestDist) {
                shortestDist = dist;
                closestEnemy = p;
            }
        }
        return closestEnemy;
    } catch (...) {
        return NULL;
    }
}


// Telekill Close
void* GetClosestEnemyForTelekill(float& outDistance) {
    if (Expiry_IsExpired()) return NULL;
    try {
        float shortestDistance = 200.0f;
        void* closestEnemy = NULL;

        void* match = game_sdk->Curent_Match();
        if (!match) return NULL;

        void* local = game_sdk->GetLocalPlayer(match);
        if (!local) return NULL;

        // تم تعويض 0x563CC18 بنفس الـ Key: "get_players"
        monoList<void **> *players = ((monoList<void **>* (*)(void*))getRealOffset(
            (uintptr_t)(uint64_t)0x5E8B3DC
        ))(match);

        if (!players || !players->getItems())
            return nullptr;

        Vector3 localPos = getPosition(local);

        for (int i = 0; i < players->getSize(); i++) {
            void* p = players->getItems()[i];
            if (!p) continue;
            if (p == local) continue;
            if (!game_sdk->get_MaxHP(p)) continue;
            if (game_sdk->get_isLocalTeam(p)) continue;
            if (game_sdk->get_IsDieing(p)) continue;

            float dist = Vector3::Distance(localPos, getPosition(p));
            if (dist >= 200.0f) continue;

            if (dist < shortestDistance) {
                shortestDistance = dist;
                closestEnemy = p;
            }
        }

        outDistance = shortestDistance;
        return closestEnemy;
    } catch (...) {
        return NULL;
    }
}

void* GetClosestEnemy() {
    if (Expiry_IsExpired()) return NULL;

    try {
        // 1. Basic Safety Checks
        void* match = game_sdk->Curent_Match();
        if (!match) return NULL;

        void* localPlayer = game_sdk->GetLocalPlayer(match);
        if (!localPlayer) return NULL;

        // Check if Aimbot is even enabled
        if (!Vars.Aimbot && !Vars.Enable) return NULL;

        // 2. Access Players Dictionary - تم تعويض 0x563CC18 بالاسم المشفر
        monoList<void **> *players = ((monoList<void **>* (*)(void*))getRealOffset(
            (uintptr_t)(uint64_t)0x5E8B3DC
        ))(match);

        if (!players || !players->getItems())
            return nullptr;

        int numPlayers = players->getSize();
        if (numPlayers <= 0) return NULL;

        // 3. Cache Local Data (Performance)
        Vector3 localPos = getPosition(localPlayer);
        void* camera = game_sdk->get_camera();
        if (!camera) return NULL;

        Vector3 cameraForward = game_sdk->GetForward(game_sdk->Component_GetTransform(camera));
        ImVec2 center = ImVec2(ImGui::GetIO().DisplaySize.x / 2, ImGui::GetIO().DisplaySize.y / 2);

        // --- PART A: Multi-Target Switching (If enabled) ---
        if (Vars.MultiTarget) {
            Vars.frameCounter++;
            if (Vars.frameCounter >= Vars.SwitchSpeed) {
                Vars.frameCounter = 0;
                Vars.targetCycler++;
            }
            if (Vars.targetCycler >= numPlayers) Vars.targetCycler = 0;

            for (int i = 0; i < numPlayers; i++) {
                int index = (Vars.targetCycler + i) % numPlayers;
                void* player = players->getItems()[index];

                // Re-adding the missing essential checks from Code 1
                if (!player || player == localPlayer || !game_sdk->get_MaxHP(player) || game_sdk->get_IsDieing(player) || !game_sdk->get_isVisible(player) ||
game_sdk->GetHp(player) <= 0 || game_sdk->get_isLocalTeam(player))
                    continue;

                if (Vars.IgnoreKnocked && game_sdk->get_IsDieing(player))
                    continue;

                if (Vars.VisibleCheck && !tanghinh::isVisible(player))
                    continue;

                Vector3 playerPos = GetHitboxPosition(player, Vars.AimHitbox);
                float distance = Vector3::Distance(localPos, playerPos);

                // Re-adding the distance limit (1000 units)
                if (distance >= 1000.0f) continue;

                Vector3 dir = Vector3::Normalized(playerPos - localPos);
                float angle = Vector3::Angle(dir, cameraForward) * 100.0f;

                bool inRange = false;
                if (Vars.aimMode == 0) { // FOV
                    ImVec2 screenPos = Camera$$WorldToScreen::Regular(playerPos);
                    inRange = (angle <= Vars.AimFov && isFov(Vector3(screenPos.x, screenPos.y, 0), Vector3(center.x, center.y, 0), Vars.AimFov));
                }
                else if (Vars.aimMode == 1) inRange = (angle <= 180.0f);
                else if (Vars.aimMode == 2) inRange = true;

                if (inRange) {
                    Vars.targetCycler = index;
                    return player;
                }
            }
        }

        // --- PART B: Standard Priority System (Closest Target) ---
        float shortestMetric = 9999.0f;
        void* bestTarget = NULL;

        for (int i = 0; i < numPlayers; i++) {
            void* player = players->getItems()[i];

            // All checks restored from your original code
            if (!player || player == localPlayer || !game_sdk->get_MaxHP(player) || game_sdk->get_IsDieing(player) || !game_sdk->get_isVisible(player) ||
 game_sdk->GetHp(player) <= 0      || game_sdk->get_isLocalTeam(player))
                continue;

            if (Vars.IgnoreKnocked && game_sdk->get_IsDieing(player))
                continue;

            if (Vars.VisibleCheck && !tanghinh::isVisible(player))
                continue;

            Vector3 playerPos = GetHitboxPosition(player, Vars.AimHitbox);
            float distance = Vector3::Distance(localPos, playerPos);

            // Distance limit restored
            if (distance >= 1000.0f) continue;

            Vector3 dir = Vector3::Normalized(playerPos - localPos);
            float angle = Vector3::Angle(dir, cameraForward) * 100.0f;


            if (Vars.aimMode == 0) { // FOV Mode
                ImVec2 screenPos = Camera$$WorldToScreen::Regular(playerPos);
                bool onScreen = isFov(Vector3(screenPos.x, screenPos.y, 0), Vector3(center.x, center.y, 0), Vars.AimFov);

                if (angle <= Vars.AimFov && onScreen && angle < shortestMetric) {
                    shortestMetric = angle;
                    bestTarget = player;
                }
            }
            else if (Vars.aimMode == 1) { // 180 Mode
                if (angle <= 180.0f && angle < shortestMetric) {
                    shortestMetric = angle;
                    bestTarget = player;
                }
            }
            else if (Vars.aimMode == 2) { // 360 Mode (Closest by distance)
                if (distance < shortestMetric) {
                    shortestMetric = distance;
                    bestTarget = player;
                }
            }
        }
        return bestTarget;

    } catch (...) {
        return NULL;
    }
}


void *GetClosestEnemysilent() 
{ 
    if (Expiry_IsExpired()) return NULL;
    try 
    { 
        float shortestDistance = 99999.0f; 
        void *closestEnemy = NULL; 
 
        void *get_MatchGame = game_sdk->Curent_Match(); 
        if (!get_MatchGame) 
            return NULL; 
 
        void *LocalPlayer = game_sdk->GetLocalPlayer(get_MatchGame); 
        if (!LocalPlayer || !game_sdk->Component_GetTransform(LocalPlayer)) 
            return NULL; 
 
        if (!Vars.Enable) 
            return NULL; 
 
        // تم تعويض 0x563CC18 بنفس الـ Key: "get_players"
        monoList<void **> *players = ((monoList<void **>* (*)(void*))getRealOffset(
            (uintptr_t)(uint64_t)0x5E8B3DC
        ))(get_MatchGame); 

        if (!players || !players->getItems()) 
            return nullptr; 
 
        ImVec2 screenSize = ImGui::GetIO().DisplaySize; 
        ImVec2 center(screenSize.x / 2, screenSize.y / 2); 
 
        for (int i = 0; i < players->getSize(); i++) { 
            void *Player = players->getItems()[i]; 
 
            if (!Player || Player == LocalPlayer) 
                continue; 
 
            if (!game_sdk->get_MaxHP(Player)) 
                continue; 
 
            if (game_sdk->get_IsDieing(Player)) 
                continue; 
 
            if (game_sdk->get_isLocalTeam(Player)) 
                continue; 
 
            if (IsGod(Player)) 
                continue; 
 
            int hp = game_sdk->GetHp(Player); 
            if (Vars.IgnoreKnocked && hp <= 0) 
                continue; 
 
            // ─── L-FIX HNA ─── 
            // Dima check visibility, makhassch had l-check ykoun facultatif b-false  
            // hit ila kan false ghadi yrj3 enemy mura l-7it 
            if (!game_sdk->get_isVisible(Player) || !tanghinh::isVisible(Player)) { 
                continue; 
            } 
 
            bool isInsideCamera = false; 
            Vector3 pos = getPosition(Player); 
            ImVec2 screenPos = Camera$$WorldToScreen::Checker(pos, isInsideCamera); 
 
            if (!isInsideCamera) 
                continue; 
 
            if (screenPos.x < 0 || screenPos.x > screenSize.x || 
                screenPos.y < 0 || screenPos.y > screenSize.y) 
                continue; 
 
            float dx = screenPos.x - center.x; 
            float dy = screenPos.y - center.y; 
            float screenDist = sqrtf(dx * dx + dy * dy); 
 
            if (screenDist < shortestDistance) 
            { 
                shortestDistance = screenDist; 
                closestEnemy = Player; 
            } 
        } 
 
        return closestEnemy; 
    } 
    catch (...) 
    { 
        return NULL; 
    } 
}





std::vector<void*> GetMultipleEnemiesSilent(int maxTargets)
{
    std::vector<void*> targetList;
    if (Expiry_IsExpired()) return targetList;
    try
    {
        void *get_MatchGame = game_sdk->Curent_Match();
        if (!get_MatchGame)
            return targetList;

        void *LocalPlayer = game_sdk->GetLocalPlayer(get_MatchGame);
        if (!LocalPlayer || !game_sdk->Component_GetTransform(LocalPlayer))
            return targetList;

        if (!Vars.Enable)
            return targetList;

        // Check dial l-HP dial local player kima f l-bunya l-jdida
        int localHp = game_sdk->GetHp(LocalPlayer);
        if (localHp <= 0)
            return targetList;

        // Khdmnah b monoList ou getRealOffset(0x563CC18) kima f l-code l-qdim
        monoList<void **> *players = ((monoList<void **>* (*)(void*))getRealOffset(0x5E8B3DC))(get_MatchGame);
        if (!players || !players->getItems())
            return targetList;

        ImVec2 screenSize = ImGui::GetIO().DisplaySize;

        for (int i = 0; i < players->getSize(); i++) 
        {
            void *Player = players->getItems()[i]; // Khdma b .getItems() dial monoList

            if (!Player || Player == LocalPlayer)
                continue;

            if (!game_sdk->get_MaxHP(Player))
                continue;

            if (game_sdk->get_IsDieing(Player))
                continue;

            if (game_sdk->get_isLocalTeam(Player))
                continue;

            // Zdna l-check dial IsGod kima kan f l-code l-qdim
            if (IsGod(Player))
                continue;

            int hp = game_sdk->GetHp(Player);
            if (Vars.IgnoreKnocked && hp <= 0)
                continue;

            // ─── L-FIX HNA ───
            // Dima check visibility, makhassch had l-check ykoun facultatif b-false 
            // hit ila kan false ghadi yrj3 enemy mura l-7it
            if (!game_sdk->get_isVisible(Player) || !tanghinh::isVisible(Player)) {
                continue;
            }

            bool isInsideCamera = false;
            Vector3 pos = getPosition(Player);
            ImVec2 screenPos = Camera$$WorldToScreen::Checker(pos, isInsideCamera);

            if (!isInsideCamera)
                continue;

            if (screenPos.x < 0 || screenPos.x > screenSize.x ||
                screenPos.y < 0 || screenPos.y > screenSize.y)
                continue;

            // Ila daz ga3 had l-checks, n-zidoh f l-vector
            targetList.push_back(Player);

            // Limit dial l-enemies kima bghiti (maxTargets)
            if (targetList.size() >= maxTargets)
                break;
        }
    }
    catch (...) {}

    return targetList;
}




/*

void *GetClosestEnemysilent()
{
    try
    {
        float shortestDistance = 99999.0f;
        void *closestEnemy = NULL;

        void *get_MatchGame = game_sdk->Curent_Match();
        if (!get_MatchGame)
            return NULL;

        void *LocalPlayer = game_sdk->GetLocalPlayer(get_MatchGame);
        if (!LocalPlayer || !game_sdk->Component_GetTransform(LocalPlayer))
            return NULL;

        if (!Vars.Enable)
            return NULL;

        monoList<void **> *players = ((monoList<void **>* (*)(void*))getRealOffset(0x563CC18))(get_MatchGame);
        if (!players || !players->getItems())
            return nullptr;



        ImVec2 screenSize = ImGui::GetIO().DisplaySize;

        ImVec2 center(screenSize.x / 2, screenSize.y / 2);

        for (int i = 0; i < players->getSize(); i++) {
void *Player = players->getItems()[i];

            if (!Player || Player == LocalPlayer)
                continue;

            if (!game_sdk->get_MaxHP(Player))
                continue;

            if (game_sdk->get_IsDieing(Player))
                continue;

    if (game_sdk->get_isLocalTeam(Player))
                continue;

            if (IsGod(Player))
                continue;

            int hp = game_sdk->GetHp(Player);
            if (Vars.IgnoreKnocked && hp <= 0)
                continue;

            bool isInsideCamera = false;
            Vector3 pos = getPosition(Player);
            ImVec2 screenPos = Camera$$WorldToScreen::Checker(pos, isInsideCamera);

            if (!isInsideCamera)
                continue;

            if (screenPos.x < 0 || screenPos.x > screenSize.x ||
                screenPos.y < 0 || screenPos.y > screenSize.y)
                continue;

    if (CheckWall1)
            {
                if (!game_sdk->get_isVisible(Player))
                    continue;

                if (!tanghinh::isVisible(Player))
                    continue;
            }

        float dx = screenPos.x - center.x;
            float dy = screenPos.y - center.y;
            float screenDist = sqrtf(dx * dx + dy * dy);

        if (screenDist < shortestDistance)
            {
                shortestDistance = screenDist;
                closestEnemy = Player;
            }
        }

        return closestEnemy;
    }
catch (...)
    {
        return NULL;
    }
}




void VariableSpeed(void* player) {
     if (!Vars.SpeedHook || !player) return;

     void* PlayerAttributes = *(void**)((uint64_t)player + 0x700);   // OB54
    if (!PlayerAttributes) return;

    *(float*)((uint64_t)PlayerAttributes + 0x260) = Vars.SpeedMultiplier;  // ??!

}





void UpdateCHECKPLAYER()
{
     CHECKPLAYER = false;

    void* match = game_sdk->Curent_Match();
    if (!match) return;

    void* local = game_sdk->GetLocalPlayer(match);
    if (!local) return;

    void* cam = game_sdk->get_camera();
    if (!cam) return;

    Vector3 localPos = getPosition(local);
    Vector3 localForward =
        game_sdk->GetForward(game_sdk->Component_GetTransform(cam));

    ImVec2 screenSize = ImGui::GetIO().DisplaySize;
    ImVec2 screenCenter(screenSize.x / 2.f, screenSize.y / 2.f);

        monoList<void **> *players = ((monoList<void **>* (*)(void*))getRealOffset(0x563CC18))(match);
    if (!players || !players->getItems())
        return;

    for (int i = 0; i < players->getSize(); i++) {
void *enemy = players->getItems()[i];
        if (!enemy || enemy == local) continue;

        if (!game_sdk->Component_GetTransform(enemy)) continue;
        if (!game_sdk->get_MaxHP(enemy)) continue;
        if (game_sdk->get_IsDieing(enemy)) continue;
        if (game_sdk->get_isLocalTeam(enemy)) continue;
        if (IsGod(enemy)) continue;

        int hp = game_sdk->GetHp(enemy);
        if (Vars.IgnoreKnocked && hp <= 0) continue;

        if (!game_sdk->get_isVisible(enemy)) continue;
        if (!tanghinh::isVisible(enemy)) continue;

        Vector3 enemyPos = getPosition(enemy);
        if (Vector3::Distance(localPos, enemyPos) > 200.f) continue;

        bool isInsideCamera = false;
        ImVec2 screenPos =
            Camera$$WorldToScreen::Checker(enemyPos, isInsideCamera);

        if (!isInsideCamera) continue;

        if (screenPos.x < 0 || screenPos.x > screenSize.x ||
    screenPos.y < 0 || screenPos.y > screenSize.y)
    continue;

        if (!isFov(
            Vector3(screenPos.x, screenPos.y, 0),
            Vector3(screenCenter.x, screenCenter.y, 0),
            Vars.AimFov))
            continue;

        Vector3 targetDir = Vector3::Normalized(enemyPos - localPos);
        float angle = Vector3::Angle(targetDir, localForward);
        if (angle > Vars.AimFov * 0.5f)
            continue;

        CHECKPLAYER = true;
        return;
    }
}







enum FireMode { 
    MANUL,
    AUTO
}; 

enum FireStatus { 
    NONE,
    FIRING,
    CANCEL
};











void (*_AutoFire)(void *_this, int32_t pFireStatus, int32_t pFireMode);

void old_AutoFire(void *_this, int32_t pFireStatus, int32_t pFireMode) 
{
    static clock_t lastTime = 0;
    static bool fireState = false;

    if (_this != NULL) 
    {
        if (Vars.AutoFire && CHECKPLAYER) 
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





























int SetDamage = 1;

void *getItransform(void *itransform) {
    void * (*_itransformNode)(void *_this) = (void*(*)(void*))getRealOffset(0x66F3DFC);
    return _itransformNode(itransform);
}

static float get_Range(void *pthis)
{
    return ((float (*)(void *))getRealOffset(ENCRYPTOFFSET("0x5884080")))(pthis);
}

bool isEnemyInRangeWeapon(void *player, void *enemy, void* weapon)
{
    if (player != nullptr && enemy != nullptr && weapon != nullptr)
    {
        Vector3 EnemyHeadPosition = GetHeadPosition(enemy);
        Vector3 PlayerHeadPosition = GetHeadPosition(player);
        float distance = Vector3::Distance(PlayerHeadPosition, EnemyHeadPosition);
        float range = get_Range(weapon);

        if (distance <= range) {
            return true;
        }
    }
    return false;
}


Vector3 GetHipPosition(void* player) {
    void *HipITF= *(void **)((uint64_t) player + 0x640);
    void *HipTF = getItransform(HipITF);
    Vector3 Hip = Transform_INTERNAL_GetPosition(HipTF);
    return Hip;
}

int (*old_BLAGCMCGEJG1)(void *, HitObjectInfo *);
int BLAGCMCGEJG1(void *ist, HitObjectInfo *HitObject) {
    if (BodySilentAimEnabled && HitObject) {
        BodySilentAimInject(ist, HitObject);
    }
    if (SilentAim && HitObject) {
        void *match = game_sdk->Curent_Match();
        if (match) {
            void *localPlayer = game_sdk->GetLocalPlayer(match);
            if (localPlayer) {
                void *weapon = GetWeaponOnHand1(localPlayer);
                void *enemy = GetClosestEnemysilent();
                if (enemy && weapon) {
                    if (isEnemyInRangeWeapon(localPlayer, enemy, weapon)) {
                        Vector3 enemyPos;
                        if (SetDamage == 1)
                            enemyPos = GetHeadPosition(enemy);
                        else
                            enemyPos = GetHipPosition(enemy);
                        Vector3 startPos = GetHeadPosition(localPlayer);
                        HitObject->HitObject = get_gameObject(tanghinh::Player_GetHeadCollider(enemy));
                        HitObject->HitCollider = tanghinh::Player_GetHeadCollider(enemy);
                        HitObject->HitLocation = enemyPos;
                        HitObject->HitNormal = enemyPos;
                        HitObject->RayDir = Vector3::Normalized(enemyPos - startPos);
                        HitObject->StartPosition = startPos;
                        HitObject->OrigStartPosition = startPos;
                        HitObject->HitGroup = 1; 
                        HitObject->SpecialHitType = 0;
                        HitObject->IgnoreHappens = false;
                        HitObject->ViewBlocked = false;
                    }
                }
            }
        }
    }

    return old_BLAGCMCGEJG1(ist, HitObject);
}





// البوينترز اللي غيهزو الدوال الأصلية ديال اللعبة
bool (*_get_IsWearingJetFly)(void *_this) = nullptr;
bool (*_get_IsInJetFly)(void *_this) = nullptr;
int32_t (*_get_MoveMode)(void *_this) = nullptr;

// 1. الدالة التعديلية لـ واش لابس السباط
bool old_get_IsWearingJetFly(void *_this) {
    if (_this != NULL) {
        if (Vars.FlyShoesPatch) { // الـ bool اللي غتحط ف المنيو
            return true; // ديما لابس السباط
        }
    }
    return _get_IsWearingJetFly(_this);
}

// 2. الدالة التعديلية لـ واش دابا طاير بالسباط
bool old_get_IsInJetFly(void *_this) {
    if (_this != NULL) {
        if (Vars.FlyShoesPatch) {
            return true; // ديما ف حالة طيران
        }
    }
    return _get_IsInJetFly(_this);
}

// 3. الدالة التعديلية لـ حالة الحركة (MoveMode)
int32_t old_get_MoveMode(void *_this) {
    if (_this != NULL) {
        if (Vars.FlyShoesPatch) {
            return 12; // القيمة 12 تعني EPHYSXPOSE_JETFLYRUSH (السباط الأزرق)
        }
    }
    return _get_MoveMode(_this);
}


*/
/*

bool (*_get_IsWearingJetFly)(void *_this) = nullptr;
bool (*_get_IsInJetFly)(void *_this) = nullptr;

bool old_get_IsWearingJetFly(void *_this) {
    if (_this != NULL) {
        if (Vars.FlyShoesPatch) {
            return true; 
        }
    }
    return _get_IsWearingJetFly(_this);
}

bool old_get_IsInJetFly(void *_this) {
    if (_this != NULL) {
        if (Vars.FlyShoesPatch) {
            return true; 
        }
    }
    return _get_IsInJetFly(_this);
}
*/


void VariableSpeed(void* player) {
     if (!Vars.SpeedHook || !player) return;

     void* PlayerAttributes = *(void**)((uint64_t)player + 0x768);
    if (!PlayerAttributes) return;

    *(float*)((uint64_t)PlayerAttributes + 0x270) = Vars.SpeedMultiplier; //  I DONT KNOW

}

void UpdateAutoSwitchAWM() {


//swapweapon = AutoDoubleAWM;

    if (!AutoDoubleAWM) return;

    void* match = game_sdk->Curent_Match();
    if (!match) return;

    void* LocalPlayer = game_sdk->GetLocalPlayer(match);
    if (!LocalPlayer) return;

    // 1. استدعاء أقرب عدو متاح حالياً عبر الـ Aimbot المكتوب عندك
    void* enemy = GetClosestEnemy();
    if (!enemy) return;

    // 2. التحقق الصارم: واش هاد الخصم باين (Visible) ومكاين قدامو تا حاجة؟
    // استعملنا نفس شرط الـ VisibleCheck لي عندك في الـ ProcessAimbot
    if (!tanghinh::isVisible(enemy)) 
        return; // يلا كان مخبي ورا حيط، الدالة غاتحبس هنا وماغاتبدلش السلاح

    // إضافي: تأكيد أنه مشي نوك (Knocked)
    if (game_sdk->get_IsDieing(enemy))
        return;

    // 3. مادام العدو باين وقدامنا وقادرين نضربوه، نفعلو الـ Auto Switch الطيارة
    void* WeaponHand = GetWeaponOnHand1(LocalPlayer);
    if (!WeaponHand) return;

    int WeaponID = GetWeapon(WeaponHand);
    if (WeaponID == -1) return;

    // إطلاق النار المستمر تلقائياً فور رؤية العدو
    StartWholeBodyFiring(LocalPlayer, WeaponHand);

    // سويتش خيالي بين الأسلحة بثلاثة (0 -> 1 -> 2)
    static auto lastSwitchTime = std::chrono::steady_clock::now();
    auto currentTime = std::chrono::steady_clock::now();
    auto elapsedTime = std::chrono::duration_cast<std::chrono::milliseconds>(currentTime - lastSwitchTime).count();

    if (elapsedTime >= Vars.AutoSawp) { // سرعة خيالية 5ms (تقدر تردها 0ms لأقصى سرعة للمحرك)
        static int slotState = 0;
        
        slotState++;
        if (slotState > 2) {
            slotState = 0; // يرجع للـ AWM الأول
        }

        // تنفيذ السويتش الفوري في اللعبة
        SwapWeapon(LocalPlayer, slotState, false); 
        
        lastSwitchTime = currentTime;
    }
}

/*

void UpdateCHECKPLAYER()
{
     CHECKPLAYER = false;

    void* match = game_sdk->Curent_Match();
    if (!match) return;

    void* local = game_sdk->GetLocalPlayer(match);
    if (!local) return;

    void* cam = game_sdk->get_camera();
    if (!cam) return;

    Vector3 localPos = getPosition(local);
    Vector3 localForward =
        game_sdk->GetForward(game_sdk->Component_GetTransform(cam));

    ImVec2 screenSize = ImGui::GetIO().DisplaySize;
    ImVec2 screenCenter(screenSize.x / 2.f, screenSize.y / 2.f);

    monoList<void **> *players = ((monoList<void **>* (*)(void*))getRealOffset(0x563CC18))(match);
        if (!players || !players->getItems()) 
            return; 


    for (int i = 0; i < players->getSize(); i++) { 
            void *enemy = players->getItems()[i]; 

        if (!enemy || enemy == local) continue;

        if (!game_sdk->Component_GetTransform(enemy)) continue;
        if (!game_sdk->get_MaxHP(enemy)) continue;
        if (game_sdk->get_IsDieing(enemy)) continue;
        if (game_sdk->get_isLocalTeam(enemy)) continue;
        if (IsGod(enemy)) continue;

        int hp = game_sdk->GetHp(enemy);
        if (Vars.IgnoreKnocked && hp <= 0) continue;

        if (!game_sdk->get_isVisible(enemy)) continue;
        if (!tanghinh::isVisible(enemy)) continue;

        Vector3 enemyPos = getPosition(enemy);
        if (Vector3::Distance(localPos, enemyPos) > 200.f) continue;

        bool isInsideCamera = false;
        ImVec2 screenPos =
            Camera$$WorldToScreen::Checker(enemyPos, isInsideCamera);

        if (!isInsideCamera) continue;

        if (screenPos.x < 0 || screenPos.x > screenSize.x ||
    screenPos.y < 0 || screenPos.y > screenSize.y)
    continue;

        if (!isFov(
            Vector3(screenPos.x, screenPos.y, 0),
            Vector3(screenCenter.x, screenCenter.y, 0),
            Vars.AimFov))
            continue;

        Vector3 targetDir = Vector3::Normalized(enemyPos - localPos);
        float angle = Vector3::Angle(targetDir, localForward);
        if (angle > Vars.AimFov * 0.5f)
            continue;

        CHECKPLAYER = true;
        return;
    }
}


*/


/*

enum FireMode { 
    MANUL,
    AUTO
}; 

enum FireStatus { 
    NONE,
    FIRING,
    CANCEL
};











void (*_AutoFire)(void *_this, int32_t pFireStatus, int32_t pFireMode);

void old_AutoFire(void *_this, int32_t pFireStatus, int32_t pFireMode) 
{
    static clock_t lastTime = 0;
    static bool fireState = false;

    if (_this != NULL) 
    {
        if (Vars.AutoFire && CHECKPLAYER) 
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
int SetDamage = 1;

void *getItransform(void *itransform) {
    void * (*_itransformNode)(void *_this) = (void*(*)(void*))getRealOffset(0x714D934);
    return _itransformNode(itransform);
}

static float get_Range(void *pthis)
{
    return ((float (*)(void *))getRealOffset(ENCRYPTOFFSET("0x60F5AFC")))(pthis);
}

bool isEnemyInRangeWeapon(void *player, void *enemy, void* weapon)
{
    if (player != nullptr && enemy != nullptr && weapon != nullptr)
    {
        Vector3 EnemyHeadPosition = GetHeadPosition(enemy);
        Vector3 PlayerHeadPosition = GetHeadPosition(player);
        float distance = Vector3::Distance(PlayerHeadPosition, EnemyHeadPosition);
        float range = get_Range(weapon);

        if (distance <= range) {
            return true;
        }
    }
    return false;
}


Vector3 GetHipPosition(void* player) {
    void *HipITF= *(void **)((uint64_t) player + 0x6A8); // protected FollowCamera 3
    void *HipTF = getItransform(HipITF);
    Vector3 Hip = Transform_INTERNAL_GetPosition(HipTF);
    return Hip;
}


/*
int (*old_BLAGCMCGEJG1)(void *, HitObjectInfo *);
int BLAGCMCGEJG1(void *ist, HitObjectInfo *HitObject) {
    if (SilentAim && HitObject) {
        void *match = game_sdk->Curent_Match();
        if (match) {
            void *localPlayer = game_sdk->GetLocalPlayer(match);
            if (localPlayer) {
                void *weapon = GetWeaponOnHand1(localPlayer);
                void *enemy = GetClosestEnemysilent();
                
                if (enemy && weapon) {
                    // ─── HADOU HOUMA L-OUNSOUR L-JIDID (L-MO3ALAJA) ───
                    // Kantriw ghir ila kan bndm 9ddamna nichan machi mura l-7it
                    bool targetVisible = game_sdk->get_isVisible(enemy) && tanghinh::isVisible(enemy);
                    
                    if (targetVisible && isEnemyInRangeWeapon(localPlayer, enemy, weapon)) {
                        Vector3 enemyPos;
                        if (SetDamage == 1)
                            enemyPos = GetHeadPosition(enemy);
                        else
                            enemyPos = GetHipPosition(enemy);
                            
                        Vector3 startPos = GetHeadPosition(localPlayer);
                        HitObject->HitObject = get_gameObject(tanghinh::Player_GetHeadCollider(enemy));
                        HitObject->HitCollider = tanghinh::Player_GetHeadCollider(enemy);
                        HitObject->HitLocation = enemyPos;
                        HitObject->HitNormal = enemyPos;
                        HitObject->RayDir = Vector3::Normalized(enemyPos - startPos);
                        HitObject->StartPosition = startPos;
                        HitObject->OrigStartPosition = startPos;
                        HitObject->HitGroup = 1; 
                        HitObject->SpecialHitType = 0;
                        HitObject->IgnoreHappens = false;
                        HitObject->ViewBlocked = false;
                    }
                }
            }
        }
    }

    return old_BLAGCMCGEJG1(ist, HitObject);
}
*/
/*
void UpdateGliderPhysics(void* player) {
    if (!player || !b_EnableGliderFly) return;

    // A. تفعيل الجاهزية فـ الـ Memory
    *(bool*)((uintptr_t)player + GliderOffsets::m_IsReadyToGlide) = true;
    set_IsReadyToGlide(player, true);

    // B. تعديل سرعة الكلايدر (Real Patching)
    float customVSpeed = b_FlyUp ? -5.0f : 0.0f;
    float customHSpeed = 35.0f; // سرعة أفقية مضاعفة

    *(float*)((uintptr_t)player + GliderOffsets::FoldWingGlidingVSpeed) = customVSpeed;
    *(float*)((uintptr_t)player + GliderOffsets::FoldWingFallingVSpeed) = customVSpeed;
    *(float*)((uintptr_t)player + GliderOffsets::FoldWingGlidingHSpeed) = customHSpeed;
}

// ==========================================
// 6. Function Hooks
// ==========================================

// Hook 1: SimGliding (دالة المحاكاة اللي كينادي عليها السيرفر كل Frame)
void (*old_SimGliding)(void* player, float gameTime, float deltaTime);
void hook_SimGliding(void* player, float gameTime, float deltaTime) {
    if (player && b_EnableGliderFly) {

        UpdateGliderPhysics(player);
    }
    
    old_SimGliding(player, gameTime, deltaTime);
}

void TriggerRealGlider(void* localPlayer) {
    if (!localPlayer) return;
    ShowFoldWingModel_Impl(localPlayer);

    StartSAPGlid_Impl(localPlayer);
    OnStartGliding_Impl(localPlayer);
    UpdateGliderPhysics(localPlayer);
} 
*/

int (*old_BLAGCMCGEJG1)(void *, HitObjectInfo *);
int BLAGCMCGEJG1(void *ist, HitObjectInfo *HitObject)
{
    if (SilentAim && HitObject)
    {
        void *match = game_sdk->Curent_Match();
        if (match)
        {
            void *localPlayer = game_sdk->GetLocalPlayer(match);
            if (localPlayer)
            {
                int localHp = game_sdk->GetHp(localPlayer);
                if (localHp > 0)
                {
                    void *weapon = GetWeaponOnHand1(localPlayer);
                    
                    // Ghadi n-jibo 2 targets (ola ktar ila bghiti t-mjehhed l-blan)
                    std::vector<void*> targets = GetMultipleEnemiesSilent(2); 

                    if (!targets.empty() && weapon)
                    {
                        // 1. Target l-ewwel (L-original li ghadi d-dreb b l-bullet l-asliya)
                        void* enemy1 = targets[0];
                        if (isEnemyInRangeWeapon(localPlayer, enemy1, weapon))
                        {
                            Vector3 enemyPos = (SetDamage == 1) ? GetHeadPosition(enemy1) : GetHipPosition(enemy1);
                            Vector3 startPos = GetHeadPosition(localPlayer);

                            HitObject->HitObject = get_gameObject(tanghinh::Player_GetHeadCollider(enemy1));
                            HitObject->HitCollider = tanghinh::Player_GetHeadCollider(enemy1);
                            HitObject->HitLocation = enemyPos;
                            HitObject->HitNormal = enemyPos;
                            HitObject->RayDir = Vector3::Normalized(enemyPos - startPos);
                            HitObject->StartPosition = startPos;
                            HitObject->OrigStartPosition = startPos;
                            HitObject->HitGroup = 1;
                            HitObject->SpecialHitType = 0;
                            HitObject->IgnoreHappens = false;
                            HitObject->ViewBlocked = false;
                        }

                        // 2. Target t-tani (Hna fin l-mota3a! N-dupliquiw l-hit logic l-enemy t-tani)
                        if (targets.size() > 1)
                        {
                            void* enemy2 = targets[1];
                            if (isEnemyInRangeWeapon(localPlayer, enemy2, weapon))
                            {
                                // Ghadi n-creeyo instance khra dyal HitObject pseudo-fictive f l-memory
                                HitObjectInfo fakeHit;
                                Vector3 enemyPos2 = (SetDamage == 1) ? GetHeadPosition(enemy2) : GetHipPosition(enemy2);
                                Vector3 startPos = GetHeadPosition(localPlayer);

                                fakeHit.HitObject = get_gameObject(tanghinh::Player_GetHeadCollider(enemy2));
                                fakeHit.HitCollider = tanghinh::Player_GetHeadCollider(enemy2);
                                fakeHit.HitLocation = enemyPos2;
                                fakeHit.HitNormal = enemyPos2;
                                fakeHit.RayDir = Vector3::Normalized(enemyPos2 - startPos);
                                fakeHit.StartPosition = startPos;
                                fakeHit.OrigStartPosition = startPos;
                                fakeHit.HitGroup = 1;
                                fakeHit.SpecialHitType = 0;
                                fakeHit.IgnoreHappens = false;
                                fakeHit.ViewBlocked = false;

                                // N-sifto l-hit t-tani l l-game engine b-tariqa direct!
                                old_BLAGCMCGEJG1(ist, &fakeHit);
                            }
                        }
                    }
                }
            }
        }
    }

    return old_BLAGCMCGEJG1(ist, HitObject);
}



// 360

void RunSpinCamera() {
    // 1. Safety Checks
    if (!Vars.Enable || !Vars.SpinCamera) return;

    void* match = game_sdk->Curent_Match();
    if (!match) return;

    void* localPlayer = game_sdk->GetLocalPlayer(match);
    if (!localPlayer) return;

    // 2. Logic dyal l-Angle (360 degrees per second)
    static float angle = 0.0f;
    // 6.0f t9riban kat-3tik 360 daraja f tania f 60 FPS
    angle += (Vars.SpinSpeed / 60.0f);
    if (angle >= 360.0f) angle -= 360.0f;

    // 3. Convert Euler to Quaternion (Manual Math bach may-konch error)
    float rad = angle * (3.1415926535f / 180.0f);
    Quaternion rot;
    rot.x = 0;
    rot.y = sin(rad / 2.0f);
    rot.z = 0;
    rot.w = cos(rad / 2.0f);

    // 4. Apply to Local Player (Hadi hiya li ma-kat-crachich o kat-dor m3aha l-camera)
    game_sdk->set_aim(localPlayer, rot);
}



void ProcessAimbot() {
    if (Expiry_IsExpired()) return;
    if (!Vars.Aimbot) return;

    void* match = game_sdk->Curent_Match();
    if (!match) return;

    void* local = game_sdk->GetLocalPlayer(match);
    if (!local) return;

    void* enemy = GetClosestEnemy();
    if (!enemy) return;

    // ❌ Ignore knocked
    if (Vars.IgnoreKnocked && game_sdk->get_IsDieing(enemy))
        return;

    // ❌ Visible check
    if (Vars.VisibleCheck && !tanghinh::isVisible(enemy))
        return;

    Vector3 enemyPos = GetHitboxPosition(enemy, Vars.AimHitbox);
    Vector3 camPos = CameraMain(local);

    if (enemyPos == Vector3::zero() || camPos == Vector3::zero())
        return;

    bool fire = game_sdk->get_IsFiring(local);
    bool scope = game_sdk->get_IsSighting(local);

    bool shouldAim =
        Vars.AimWhen == 0 ||
        (Vars.AimWhen == 1 && fire) ||
        (Vars.AimWhen == 2 && scope) ||
        (Vars.AimWhen == 3 && (fire || scope));

    if (!shouldAim)
        return;

    Quaternion rot = GetRotationToTheLocation(enemyPos, 0.05f, camPos);
    game_sdk->set_aim(local, rot);

    
}


void RunAITelekille()
{
if (!Vars.Enable || !Vars.AITelekille) return;
void* match = game_sdk->Curent_Match();
if (!match) return;
void* local = game_sdk->GetLocalPlayer(match);
if (!local || !game_sdk->Component_GetTransform(local)) return;
// تعريف نوع الدالة أولاً
typedef monoList<void**>* (*GetPlayersFunc)(void*);
GetPlayersFunc getPlayers = (GetPlayersFunc)getRealOffset(0x5E8B3DC);
monoList<void**>* players = getPlayers(match);
if (!players || !players->getItems())
return;
void* camera = game_sdk->get_camera();
if (!camera) return;
Vector3 localPos   = game_sdk->get_position(game_sdk->Component_GetTransform(local));
Vector3 camPos     = game_sdk->get_position(game_sdk->Component_GetTransform(camera));
Vector3 camForward = game_sdk->GetForward(game_sdk->Component_GetTransform(camera));
camForward = Vector3::Normalized(camForward); // ضمان الطول = 1
// ========== المرحلة 1: جمع الأعداء الصالحين ==========
const int MAX_ENEMIES = 32;
void*  enemies[MAX_ENEMIES];
float  distances[MAX_ENEMIES];
int    count = 0;
for (int i = 0; i < players->getSize() && count < MAX_ENEMIES; i++)
{
void* enemy = ((void**)players->getItems())[i];
if (!enemy || enemy == local) continue;
if (!game_sdk->Component_GetTransform(enemy)) continue;
if (game_sdk->get_IsDieing(enemy)) continue;
if (game_sdk->GetHp(enemy) <= 0) continue;
if (game_sdk->get_isLocalTeam(enemy)) continue;
void* enemyTF = game_sdk->Component_GetTransform(enemy);
Vector3 enemyPos = game_sdk->get_position(enemyTF);
float d = Vector3::Distance(localPos, enemyPos);
// نرفضوا المسافات غير المنطقية
if (d < 1.0f || d > Vars.TelekillMaxDistancee) continue;
enemies[count]   = enemy;
distances[count] = d;
count++;
}
if (count == 0) return;
// ========== المرحلة 2: حساب المتوسط ==========
float sumDist = 0.0f;
for (int i = 0; i < count; i++) sumDist += distances[i];
float avgDist = sumDist / (float)count;
// ========== المرحلة 3: تحريك الكل لنفس النقطة ==========
//     targetPos = camPos + camForward * avgDist  (نقطة وحدة للجميع)
Vector3 targetPos = camPos + camForward * avgDist;
targetPos.y = localPos.y; // على نفس ارتفاعك
// فحص الرؤية للنقطة المشتركة
Vector3 targetHead = targetPos + Vector3(0, 1.6f, 0);
void* hitObj = nullptr;
bool visible = !tanghinh::Physics_Raycast(camPos, targetHead, avgDist + 1.0f, &hitObj);
if (!visible)
{
// إلا كان حيط، نجربو نقربو شوية (باش نلقاو بلاصة مكشوفة)
for (float offset = 0.5f; offset <= 3.0f; offset += 0.5f)
{
Vector3 tryPos = camPos + camForward * (avgDist - offset);
tryPos.y = localPos.y;
Vector3 tryHead = tryPos + Vector3(0, 1.6f, 0);
if (!tanghinh::Physics_Raycast(camPos, tryHead, avgDist + 1.0f, &hitObj))
{
targetPos = tryPos;
visible = true;
break;
}
}
}
if (!visible && !Vars.SkipWallChecke) return;
// ========== المرحلة 4: تحريك كل الأعداء لنفس النقطة ==========
for (int i = 0; i < count; i++)
{
void* enemyTF = game_sdk->Component_GetTransform(enemies[i]);
Transform_INTERNAL_SetPosition(
enemyTF,
Vvector3(targetPos.x, targetPos.y, targetPos.z)
);
}
}
/*

void (*IEOLHKGFMGN)(void* _this, bool show) = nullptr;
void _IEOLHKGFMGN(void* _this, bool show) {
    if (show) {
        
        if (Vars.Auto00) Vars.Telekill = true;
    }
    return IEOLHKGFMGN(_this, show);
}
*/

 // Up Player


// ============ PREPARE ZONE DETECTION (TIMER ONLY) ============
#define OFF_IsCSLikePreparePhase  0x5DC776C
#define OFF_SafeZone_IsZoneActive 0x673536C
#define OFF_Player_InWarningZone  0x5B96030
#define OFF_SafeZone_ShowingRectZone 0xC0

static uint32_t g_prepareZoneTick = 0;
static uint32_t s_prepareZoneLastTriggerTick = 0;
static constexpr uint32_t kPrepareZoneInterval = 30;
static bool s_wasInPrepareZone = false;

// ✅ Timer global
std::chrono::steady_clock::time_point g_prepareZoneLastTime = std::chrono::steady_clock::now();

void RunPrepareZone() {
    if (!Vars.Auto00) return;
    if (!game_sdk) return;

    void *match = game_sdk->Curent_Match();
    void *local = match ? game_sdk->GetLocalPlayer(match) : nullptr;

    // ✅ ILA MA-KAYNCH MATCH WLA LOCAL → TIMER YB9A F 0
    if (!match || !local || !game_sdk->Component_GetTransform(local)) {
        Vars.RunTimerMenu = 0.0f;
        Vars.AutoKilledThisRound = false;
        g_prepareZoneLastTime = std::chrono::steady_clock::now();
        s_wasInPrepareZone = false;
        return;
    }

    g_prepareZoneTick++;

    static bool (*IsCSLikePreparePhase)() = nullptr;
    if (!IsCSLikePreparePhase)
        IsCSLikePreparePhase = (bool (*)())getRealOffset(OFF_IsCSLikePreparePhase);
    if (!IsCSLikePreparePhase) return;

    bool inPrepare = IsCSLikePreparePhase();

    // ✅ TIMER DIMA KAYTL3 (f Current Match bo7do)
    {
        auto currentTime = std::chrono::steady_clock::now();
        std::chrono::duration<float> diff = currentTime - g_prepareZoneLastTime;
        g_prepareZoneLastTime = currentTime;
        Vars.RunTimerMenu += diff.count();
    }

    // ✅ RISING EDGE → RESET TIMER L 0
    if (inPrepare && !s_wasInPrepareZone) {
        if ((g_prepareZoneTick - s_prepareZoneLastTriggerTick) >= kPrepareZoneInterval) {
            Vars.RunTimerMenu = 0.0f;
            Vars.AutoKilledThisRound = false;
            g_prepareZoneLastTime = std::chrono::steady_clock::now();
            s_prepareZoneLastTriggerTick = g_prepareZoneTick;
        }
    }

    s_wasInPrepareZone = inPrepare;
}

 void RunFlyPlayer() {
    if (!Vars.Enable || !Vars.Upfly)
        return;

    void *match = game_sdk->Curent_Match();
    if (!match) return;

    void *local = game_sdk->GetLocalPlayer(match);
    if (!local || !game_sdk->Component_GetTransform(local)) return;

    monoList<void **> *players = ((monoList<void **>* (*)(void*))getRealOffset(0x5E8B3DC))(match);
    if (!players || !players->getItems()) return;
 
    for (int i = 0; i < players->getSize(); i++) {
        void *enemy = players->getItems()[i];
        if (!enemy || enemy == local) continue;
        if (!game_sdk->Component_GetTransform(enemy)) continue;
        if (!game_sdk->get_MaxHP(enemy)) continue;
        if (game_sdk->get_IsDieing(enemy)) continue;
        if (game_sdk->GetHp(enemy) <= 0) continue;
        if (game_sdk->get_isLocalTeam(enemy)) continue;

        void *enemyTF = game_sdk->Component_GetTransform(enemy);
        void *localTF = game_sdk->Component_GetTransform(local);
        if (!enemyTF || !localTF) continue;

        Vector3 enemyPos = game_sdk->get_position(enemyTF);
        Vector3 localPos = game_sdk->get_position(localTF);
        float distance = Vector3::Distance(localPos, enemyPos);

        float groundY = enemyPos.y;
        float targetY = groundY + Vars.FLYMOVEheight;

        float step = Vars.FLYMOVEspeed;

        if (enemyPos.y < targetY - 0.1f)
            enemyPos.y += step;

        Transform_INTERNAL_SetPosition(enemyTF, Vvector3(enemyPos.x, enemyPos.y, enemyPos.z));
    }
}
/*

// ============ WORKSHOP MAP PLAY BAN — OB55 ============
#define OFF_RoomWorkshopMapPlayBannedNtf_ctor   0x21FB048  // tcp.RoomWorkshopMapPlayBannedNtf..ctor()
#define FIELD_RoomWorkshopMapPlayBannedNtf_banned_account_ids  0x10

// ✅ CrossMapMatchmakingErrCode check
#define OFF_CrossMapMatchmakingErrCode_Check    0x383F364  // enum value 7 = WORKSHOP_MAP_PLAY_BANNED

// ✅ UIModelCustomRoom jdid
#define OFF_IsReconnectRoom_get                 0x3FB8D1C  // get_IsReconnectRoom()
#define OFF_IsReconnectRoom_set                 0x3FB8D24  // set_IsReconnectRoom(bool)
#define OFF_ClearReconnectRoomFlag              0x3FC0F3C  // ClearReconnectRoomFlag()
#define OFF_DispatchCloseCustomRoomUI           0x3FC8D4C  // DispatchCloseCustomRoomUI(bool)
#define OFF_OnCustomRoomDismissed               0x3FC8980  // OnCustomRoomDismissed(DismissReason, bool)
#define OFF_UpdateRoomInfo                      0x3FC0F94  // UpdateRoomInfo(RoomInfo, bool isReconnect)
#define OFF_UpdateCurrentRoomInfo               0x3FC4BE8  // UpdateCurrentRoomInfo(RoomInfo, bool, bool isReconnect)

// ✅ Field offsets jdidin (OB55)
#define FIELD_IsReconnectRoom_OB55              0x1A8      // ← jdid (kayn f OB54 = 0x1A8 7ta howa)
#define FIELD_ForbiddenTimeStamp_OB55           0x1C8      // ← tzad mn 0x1C0 → 0x1C8
#define FIELD_CachePlatformDetail_OB55          0x230      // ← tzad mn 0x228 → 0x230
#define FIELD_ForceCloseToLobby                 0x8D       // ← jdid

// ✅ Error codes jdidin
#define ERRCODE_WORKSHOP_MAP_PLAY_BANNED              103
#define ERRCODE_WORKSHOP_MAP_PLAY_BANNED_FOR_MEMBER   104
#define ERRCODE_CROSSMAP_WORKSHOP_MAP_PLAY_BANNED     7

// ✅ Proto
#define Proto_WORKSHOP_MAP_PLAY_BANNED_NTF  120

// ✅ UIModelAntiAddiction jdid
#define OFF_UIModelAntiAddiction_IsAntiAddictionBannedForOffline  0x4273E5C


// F l-3la dyal file (9bel l-function)
#define FIELD_ForbiddenTimeStamp_OB55   0x1C8
#define FIELD_IsReconnectRoom_OB55      0x1A8
#define FIELD_ForceCloseToLobby         0x8D


// ============ ORIG POINTERS ============
static void  (*orig_RoomWorkshopMapPlayBannedNtf_ctor)(void*) = nullptr;
static bool  (*orig_IsReconnectRoom_get)(void*) = nullptr;
static void  (*orig_IsReconnectRoom_set)(void*, bool) = nullptr;
static void  (*orig_ClearReconnectRoomFlag)(void*) = nullptr;
static void  (*orig_DispatchCloseCustomRoomUI)(void*, bool) = nullptr;
static void  (*orig_OnCustomRoomDismissed)(void*, int, bool) = nullptr;
static void  (*orig_UpdateRoomInfo)(void*, void*, bool) = nullptr;
static void  (*orig_UpdateCurrentRoomInfo)(void*, void*, bool, bool) = nullptr;
static bool  (*orig_IsAntiAddictionBannedForOffline)(void*) = nullptr;
static bool  (*orig_ShouldCheckMailBindBlacklist)(void*) = nullptr;
static bool  (*orig_CrossMapMatchmakingErrCode_Check)(int) = nullptr;






// ============ HOOK FUNCTIONS ============
// ✅ 1) RoomWorkshopMapPlayBannedNtf..ctor → SKIP (bla setup)
//     Hadi hiya l-NTF li kat-jib l-ban list
void hook_RoomWorkshopMapPlayBannedNtf_ctor(void* self) {
if (Vars.BypassWorkshopBan) {
// ✅ Mat-dirch initialize — banned_account_ids tb9a null/empty
// Ila khass ndir initialize (bach ma-crash-ch), dirha bla data:
if (orig_RoomWorkshopMapPlayBannedNtf_ctor)
orig_RoomWorkshopMapPlayBannedNtf_ctor(self);
// ✅ Ba3d initialize, clear banned_account_ids
// ✅ SA7I7 b macro:
uintptr_t baseAddr = (uintptr_t)self + FIELD_RoomWorkshopMapPlayBannedNtf_banned_account_ids;
void** pList = (void**)baseAddr;
if (pList) *pList = nullptr;
}
if (orig_RoomWorkshopMapPlayBannedNtf_ctor)
orig_RoomWorkshopMapPlayBannedNtf_ctor(self);
}
// ✅ 2) get_IsReconnectRoom → TRUE (bach y-doz)
bool hook_IsReconnectRoom_get(void* self) {
if (Vars.BypassWorkshopBan) return true;
return orig_IsReconnectRoom_get ? orig_IsReconnectRoom_get(self) : false;
}
// ✅ 3) set_IsReconnectRoom → force TRUE
void hook_IsReconnectRoom_set(void* self, bool val) {
if (Vars.BypassWorkshopBan) {
if (orig_IsReconnectRoom_set) orig_IsReconnectRoom_set(self, true);
return;
}
if (orig_IsReconnectRoom_set) orig_IsReconnectRoom_set(self, val);
}
// ✅ 4) ClearReconnectRoomFlag → SKIP
void hook_ClearReconnectRoomFlag(void* self) {
if (Vars.BypassWorkshopBan) return;
if (orig_ClearReconnectRoomFlag) orig_ClearReconnectRoomFlag(self);
}
// ✅ 5) DispatchCloseCustomRoomUI → SKIP (bla fermeture)
void hook_DispatchCloseCustomRoomUI(void* self, bool forceCloseToLobby) {
if (Vars.BypassWorkshopBan) return;
if (orig_DispatchCloseCustomRoomUI) orig_DispatchCloseCustomRoomUI(self, forceCloseToLobby);
}
// ✅ 6) OnCustomRoomDismissed → SKIP
void hook_OnCustomRoomDismissed(void* self, int reason, bool b) {
if (Vars.BypassWorkshopBan) return;
if (orig_OnCustomRoomDismissed) orig_OnCustomRoomDismissed(self, reason, b);
}
// ✅ 7) UpdateRoomInfo → force isReconnect = true
void hook_UpdateRoomInfo(void* self, void* roomInfo, bool isReconnect) {
if (Vars.BypassWorkshopBan) {
if (orig_UpdateRoomInfo) orig_UpdateRoomInfo(self, roomInfo, true);
return;
}
if (orig_UpdateRoomInfo) orig_UpdateRoomInfo(self, roomInfo, isReconnect);
}
// ✅ 8) UpdateCurrentRoomInfo → force isReconnect = true
void hook_UpdateCurrentRoomInfo(void* self, void* roomInfo, bool b1, bool isReconnect) {
if (Vars.BypassWorkshopBan) {
if (orig_UpdateCurrentRoomInfo) orig_UpdateCurrentRoomInfo(self, roomInfo, b1, true);
return;
}
if (orig_UpdateCurrentRoomInfo) orig_UpdateCurrentRoomInfo(self, roomInfo, b1, isReconnect);
}
// ✅ 9) IsAntiAddictionBannedForOffline → FALSE
bool hook_IsAntiAddictionBannedForOffline(void* self) {
if (Vars.BypassWorkshopBan) return false;
return orig_IsAntiAddictionBannedForOffline ? orig_IsAntiAddictionBannedForOffline(self) : false;
}
// ✅ 10) ShouldCheckMailBindBlacklist → FALSE
bool hook_ShouldCheckMailBindBlacklist(void* self) {
if (Vars.BypassWorkshopBan) return false;
return orig_ShouldCheckMailBindBlacklist ? orig_ShouldCheckMailBindBlacklist(self) : false;
}
// ✅ 11) CrossMapMatchmakingErrCode check → SKIP WORKSHOP_MAP_PLAY_BANNED
bool hook_CrossMapMatchmakingErrCode_Check(int code) {
if (Vars.BypassWorkshopBan && code == ERRCODE_CROSSMAP_WORKSHOP_MAP_PLAY_BANNED) {
return false; // ✅ machi banned
}
return orig_CrossMapMatchmakingErrCode_Check ? orig_CrossMapMatchmakingErrCode_Check(code) : false;
}



// ============ CLEAR FIELDS (kola frame) ============
void RunWorkshopBanBypass() {
    if (!Vars.BypassWorkshopBan) return;
    if (!game_sdk) return;

    void* match = game_sdk->Curent_Match();
    if (!match) return;

    // ✅ Ila 3andek UIModelCustomRoom instance
    static void* customRoom = nullptr;
    // customRoom = game_sdk->GetUIModelCustomRoom(); // حسب SDK

    if (customRoom) {
        // ✅ ForbiddenTimeStamp = 0 (OB55 offset 0x1C8)
        uint64_t* pTimeStamp = (uint64_t*)((uint8_t*)customRoom + FIELD_ForbiddenTimeStamp_OB55);
        if (pTimeStamp) *pTimeStamp = 0;

        // ✅ IsReconnectRoom = true
        bool* pReconnect = (bool*)((uint8_t*)customRoom + FIELD_IsReconnectRoom_OB55);
        if (pReconnect) *pReconnect = true;

        // ✅ ForceCloseToLobby = false
        bool* pForceClose = (bool*)((uint8_t*)customRoom + FIELD_ForceCloseToLobby);
        if (pForceClose) *pForceClose = false;
    }
}

// ============ CLEAR FORBIDDEN TIMESTAMP (iOS arm64) ============
void ClearForbiddenTimeStamp() {
    if (!Vars.BypassBlacklist) return;
    if (!game_sdk) return;

    void* match = game_sdk->Curent_Match();
    if (!match) return;

    void* local = game_sdk->GetLocalPlayer(match);
    if (!local) return;

    // ✅ Ila 3andek access l UIModelCustomRoom* — hna fin kayn l-data
    //   Ila ma-3andekch GetUIModelCustomRoom() f SDK dyalek, khass tzidha
    //   wla tkhdem b pointer li 3andek mn blasa okhra.
    static void* customRoom = nullptr;

    // ✅ Exemple: ila 3andek method f game_sdk
    // customRoom = game_sdk->GetUIModelCustomRoom();
    // Ila la, khass t-3ref fin kayn l-instance w t-jibha b yeddek.

    if (!customRoom) return;

    // ✅ ForbiddenTimeStamp = 0 (OB55: 0x1C8)
    uintptr_t base = (uintptr_t)customRoom;

    uint64_t* pForbiddenTimeStamp = (uint64_t*)(base + FIELD_ForbiddenTimeStamp_OB55);
    if (pForbiddenTimeStamp) *pForbiddenTimeStamp = 0;

    // ✅ IsReconnectRoom = true (OB55: 0x1A8)
    bool* pIsReconnectRoom = (bool*)(base + FIELD_IsReconnectRoom_OB55);
    if (pIsReconnectRoom) *pIsReconnectRoom = true;

    // ✅ ForceCloseToLobby = false (OB55: 0x8D)
    bool* pForceCloseToLobby = (bool*)(base + FIELD_ForceCloseToLobby);
    if (pForceCloseToLobby) *pForceCloseToLobby = false;
}

void RunBlacklistAndWorkshop() {
    if (!Vars.BypassBlacklist && !Vars.BypassWorkshopBan) return;
    
    if (Vars.BypassBlacklist) ClearForbiddenTimeStamp();
    if (Vars.BypassWorkshopBan) RunWorkshopBanBypass();
}

*/


// NINJA RUN

void RunNinja()
{
    if (!Vars.Enable || !Vars.Ninja)
        return;

    void* match = game_sdk->Curent_Match();
    if (!match) return;

    void* local_player = game_sdk->GetLocalPlayer(match);
    if (!local_player) return;

    float speed = std::clamp(Vars.flyNinja, 0.0f, 5000.0f);

    Vector3 mountPlayer = Transform_INTERNAL_GetPosition(game_sdk->Component_GetTransform(local_player));

    Vector3 forwardMove = game_sdk->GetForward(game_sdk->Component_GetTransform(game_sdk->get_camera())) * speed;
    Vector3 newPosition = mountPlayer + forwardMove;

    newPosition.y = mountPlayer.y;

    Vvector3 vPosition = {newPosition.x, newPosition.y, newPosition.z};

    Transform_INTERNAL_SetPosition(game_sdk->Component_GetTransform(local_player), vPosition);
}


// fly




// Move Spin



/*
//fly Ultra No Drop

void (*OnMiniGameNewPhaseStarted)(void* _this, int phase) = nullptr;
void _OnMiniGameNewPhaseStarted(void* _this, int phase) {
    // BILADLKBIJF: Introduction = 0, Prepare = 1, Fight = 2, Post = 3, Waiting = 4
    if (phase == 1) { // Prepare ← hna kat-bayen l-zone l-7mra
        
        if (Vars.Auto00) Vars.Telekill = true;
    }
    return OnMiniGameNewPhaseStarted(_this, phase);
}
*/

void ApplyFlyMap() {
    if (!Vars.flyxnx || !Vars.Enable) return;
    void* match = game_sdk->Curent_Match();
    if (!match) return;
    void* localPlayer = game_sdk->GetLocalPlayer(match);
    if (!localPlayer) return;
    void* transform = game_sdk->Component_GetTransform(localPlayer);
    if (!transform) return;
    Vector3 pos = tanghinh::Transform_GetPosition(transform);
    pos.y += 0.10f;
    Transform_INTERNAL_SetPosition(transform, Vvector3(pos.x, pos.y, pos.z));
}





void Runmove()
{
    if (!Vars.Enable || !Vars.move)
        return;

    void* match = game_sdk->Curent_Match();
    if (!match) return;

    void* local_player = game_sdk->GetLocalPlayer(match);
    if (!local_player) return;

    float speed = std::clamp(Vars.moveNinja, 0.0f, 0.5f);

    Vector3 mountPlayer = Transform_INTERNAL_GetPosition(game_sdk->Component_GetTransform(local_player));

    Vector3 forwardMove = game_sdk->GetForward(game_sdk->Component_GetTransform(game_sdk->get_camera())) * speed;
    Vector3 newPosition = mountPlayer + forwardMove;

    newPosition.y = mountPlayer.y;

    Vvector3 vPosition = {newPosition.x, newPosition.y, newPosition.z};

    Transform_INTERNAL_SetPosition(game_sdk->Component_GetTransform(local_player), vPosition);
}



// ...existing code...
void RunFly()
{
    if (!Vars.Enable || !Vars.fly)
        return;

    void* match = game_sdk->Curent_Match();
    if (!match) return;

    void* local_player = game_sdk->GetLocalPlayer(match);
    if (!local_player) return;

    void* localTF = game_sdk->Component_GetTransform(local_player);
    if (!localTF) return;

    float speed = std::clamp(Vars.flySpeed, 0.0f, 0.02f);
    float height = std::clamp(Vars.flyHeight, 0.0f, 0.05f);

    Vector3 localPos = Transform_INTERNAL_GetPosition(localTF);

    // احصل على اتجاه الكاميرا إن وُجد، وإلا استعمل توجّه اللاعب كنسخ احتياطية
    Vector3 forward = Vector3::zero();
    void* cam = game_sdk->get_camera();
    if (cam) {
        void* camTF = game_sdk->Component_GetTransform(cam);
        if (camTF) forward = game_sdk->GetForward(camTF);
    }
    if (forward == Vector3::zero()) {
        forward = game_sdk->GetForward(localTF);
    }

    Vector3 newPosition = localPos + forward * speed;
    newPosition.y += height;

    Transform_INTERNAL_SetPosition(localTF, Vvector3(newPosition.x, newPosition.y, newPosition.z));

    // الكتلة التالية تعتمد على دوال غير معرفة في الملف — طبقها أو احذفها
    if (Vars.antiCatapult)
    {
        // IsCatapultFalling و OnStopCatapultFalling يجب تعريفهما في مكان آخر
        if (IsCatapultFalling(local_player))
        {
            OnStopCatapultFalling(local_player);
        }
    }
}
// ...existing code...
// ...existing code...

/*


 void RunMap()
{
    if (!Vars.Enable || !Vars.Map) {
        Vars.MapGraceStarted = false;
        Vars.MapTimer = 0.0f;
        return;
    }

    void* match = game_sdk->Curent_Match();
    if (!match) return;

    void* local_player = game_sdk->GetLocalPlayer(match);
    if (!local_player) return;

    void* localTF = game_sdk->Component_GetTransform(local_player);
    if (!localTF) return;

    Vector3 localPos = Transform_INTERNAL_GetPosition(localTF);

    // --- LOGIC 1: INSTANT HEIGHT ---
    // Blast may-bqa y-tla3 b chwiya, kan-fixiw l-Y f l-irtifa3 li bghiti nichan
    //
    localPos.y = Vars.MapTargetHeight;

    // --- LOGIC 2: HORIZONTAL MOVEMENT (Optional) ---
    // Ila bghiti y-zid l-9dam chwiya m3a l-camera (Fly speed)
    float speed = std::clamp(Vars.MapSpeed, 0.0f, 0.05f);
    Vector3 forward = Vector3::zero();
    void* cam = game_sdk->get_camera();
    if (cam) {
        void* camTF = game_sdk->Component_GetTransform(cam);
        if (camTF) forward = game_sdk->GetForward(camTF);
    }

    // N-7eydou l-Y mn forward bach may-b9ach y-tla3 f s-sma kter
    forward.y = 0;
    localPos += forward * speed;

    // Set Position l-jdida (M-fixiya f l-Height)
    Transform_INTERNAL_SetPosition(localTF, Vvector3(localPos.x, localPos.y, localPos.z));

    // --- LOGIC 3: AUTO DISABLE (Timer) ---
    if (!Vars.MapGraceStarted) {
        Vars.MapTimer = 0.0f;
        Vars.MapGraceStarted = true;
    }

    Vars.MapTimer += ImGui::GetIO().DeltaTime;

    if (Vars.MapTimer >= Vars.MapDelay) {
        Vars.Map = false; // Disable rasou mora l-weqt li khtariti
        Vars.MapGraceStarted = false;
        Vars.MapTimer = 0.0f;
    }

    // Anti-Catapult Fix
    if (Vars.antiCatapult) {
        if (IsCatapultFalling(local_player)) {
            OnStopCatapultFalling(local_player);
        }
    }
}

*/


bool (*NeedUseNewRoundTransition)(void* _this) = nullptr;
bool _NeedUseNewRoundTransition(void* _this) {
    if (Vars.AutoCrossPatrol) Vars.TeleportMark = true;
    if (Vars.AutoTLY) Vars.Telekill = true;
    return NeedUseNewRoundTransition(_this);
}

//void (*OnCSNewPhaseStarted_orig)(void* _this, void* param) = nullptr;



/*
void ForceGliderAnim(void* localPlayer) {
    if (!localPlayer) return;

   


 
    
    auto JumpStartSAPGlid = (void(*)(void*))getRealOffset(0x552F45C);
    if (JumpStartSAPGlid) {
        JumpStartSAPGlid(localPlayer);
    }



}
*/


/*
// --- [ تعريف المتغيرات ] ---
bool juflyYyGD = false;

// --- [ هوك الـ isGrounded ] ---
static bool (*OGD_get_isGrounded)(void* instance);
bool HookGD_get_isGrounded(void* instance) {
    if (juflyYyGD) {
        return true;
    }
    return OGD_get_isGrounded(instance);
}

static bool (*origGD_get_IsGrounded)(void* instance);
bool hookGD_get_IsGrounded(void* instance) {
    if (juflyYyGD) {
        return true;
    }
    return origGD_get_IsGrounded(instance);
}


*/
/*
bool antiInvisible = false;

// --- [ 1. Hook Anti-Football ] ---
static bool (*orig_IsInGBFootBallTransform)(void* instance);
bool hook_IsInGBFootBallTransform(void* instance) {
    if (antiInvisible) {
        return false; // يمنع اختفاء الكرة
    }
    return orig_IsInGBFootBallTransform(instance);
}

// --- [ 2. Hook Anti-Skill Transform (Wukong, etc.) ] ---
static bool (*orig_IsInSkillTransform)(void* instance);
bool hook_IsInSkillTransform(void* instance) {
    if (antiInvisible) {
        return false; // يمنع تحول السكيلات (كشجرة/شوك...)
    }
    return orig_IsInSkillTransform(instance);
}

// --- [ 3. Hook Anti-Transform Taking Effect ] ---
static bool (*orig_IsTransformSkillTakingEffect)(void* instance);
bool hook_IsTransformSkillTakingEffect(void* instance) {
    if (antiInvisible) {
        return false; // يمنع تفعيل أثر التحول
    }
    return orig_IsTransformSkillTakingEffect(instance);
}

*/

bool antiInvisible = false;

// --- [ 1. Hook Anti-Football ] ---
static bool (*orig_IsInGBFootBallTransform)(void* instance);
bool hook_IsInGBFootBallTransform(void* instance) {
    if (antiInvisible) {
        return false; // يمنع اختفاء الكرة
    }
    return orig_IsInGBFootBallTransform(instance);
}

// --- [ 2. Hook Anti-Skill Transform (Wukong, etc.) ] ---
static bool (*orig_IsInSkillTransform)(void* instance);
bool hook_IsInSkillTransform(void* instance) {
    if (antiInvisible) {
        return false; // يمنع تحول السكيلات (كشجرة/شوك...)
    }
    return orig_IsInSkillTransform(instance);
}

// --- [ 3. Hook Anti-Transform Taking Effect ] ---
static bool (*orig_IsTransformSkillTakingEffect)(void* instance);
bool hook_IsTransformSkillTakingEffect(void* instance) {
    if (antiInvisible) {
        return false; // يمنع تفعيل أثر التحول
    }
    return orig_IsTransformSkillTakingEffect(instance);
}

// --- [ تعريف المتغيرات ] ---
bool juflyYy = false;

// --- [ هوك الـ isGrounded ] ---
static bool (*O_get_isGrounded)(void* instance);
bool Hook_get_isGrounded(void* instance) {
    if (juflyYy) {
        return true;
    }
    return O_get_isGrounded(instance);
}

static bool (*orig_get_IsGrounded)(void* instance);
bool hook_get_IsGrounded(void* instance) {
    if (juflyYy) {
        return true;
    }
    return orig_get_IsGrounded(instance);
}
/*

// ⏰ المتغير الثابت للـ Chrono (خارج الدالة)
static auto lastFlyUltraTime = std::chrono::steady_clock::now();

void RunFlyUltra() {
    // 1️⃣ التحكم في juflyYy + Reset ناضي
    if (!Vars.Enable || !Vars.FlyUltra) {
        Vars.FlyUltraTimer = 0.0f;
        lastFlyUltraTime = std::chrono::steady_clock::now();  // إعادة ضبط الوقت المرجعي
        if (juflyYy) {
            juflyYy = false;
        }
        return;
    }

    void* match = game_sdk->Curent_Match();
    if (!match) {
        Vars.FlyUltraTimer = 0.0f;
        lastFlyUltraTime = std::chrono::steady_clock::now();
        if (juflyYy) juflyYy = false;
        return;
    }

    void* local_player = game_sdk->GetLocalPlayer(match);
    if (!local_player) {
        Vars.FlyUltraTimer = 0.0f;
        lastFlyUltraTime = std::chrono::steady_clock::now();
        if (juflyYy) juflyYy = false;
        return;
    }

    void* localTF = game_sdk->Component_GetTransform(local_player);
    if (!localTF) {
        Vars.FlyUltraTimer = 0.0f;
        lastFlyUltraTime = std::chrono::steady_clock::now();
        if (juflyYy) juflyYy = false;
        return;
    }

    // ✅ تفعيل juflyYy
    if (!juflyYy) {
        juflyYy = true;
    }

    // ⏱️ 2️⃣ نظام الـ Timer (نفس FlyGlider بالضبط)
    auto currentFlyUltraTime = std::chrono::steady_clock::now();
    std::chrono::duration<float> flyUltraDiff = currentFlyUltraTime - lastFlyUltraTime;
    lastFlyUltraTime = currentFlyUltraTime;

    Vars.FlyUltraTimer += flyUltraDiff.count();

    // 3️⃣ الحصول على الموضع الحالي
    Vector3 localPos = Transform_INTERNAL_GetPosition(localTF);

    // 4️⃣ الصعود التدريجي (مع dt)
    float dt = flyUltraDiff.count();
    if (dt > 0.1f) {
        dt = 0.1f; // تجنب القفزات الكبيرة
    }
    localPos.y += (Vars.FlyUltraSpeed * dt);

    // 5️⃣ تطبيق الموضع الجديد
    Transform_INTERNAL_SetPosition(localTF, Vvector3(localPos.x, localPos.y, localPos.z));

    // 6️⃣ منع السقوط
    if (Vars.antiCatapult) {
        if (IsCatapultFalling(local_player)) {
            OnStopCatapultFalling(local_player);
        }
    }

    // 7️⃣ 🎯 بعد انتهاء المدة: إيقاف FlyUltra وتفعيل SpeedTime (اختياري)
    if (Vars.FlyUltraTimer >= Vars.FlyUltraDelay) {
        Vars.FlyUltra = false;
        Vars.FlyUltraTimer = 0.0f;
        lastFlyUltraTime = std::chrono::steady_clock::now();
        if (juflyYy) {
            juflyYy = false;
        }
        
        // 🚀 (اختياري) تفعيل SpeedTime بعد انتهاء FlyUltra
        // Vars.SpeedTime = true; // علقها إذا ما بغيتيش
    }
}

*/
static auto lastFlyGliderTime = std::chrono::steady_clock::now();

void RunFlyGlider() {
    // التحكم في الشروط الأساسية
    if (!Vars.Enable || !Vars.FlyGlider) {
        // 🔄 Reset ناضي عند الإيقاف
        Vars.FlyGliderTimer = 0.0f;
        lastFlyGliderTime = std::chrono::steady_clock::now();  
        juflyYy = false; // طفي juflyYy حتى هو ila تطفى FlyGlider
        return;
    }

    void* match = game_sdk->Curent_Match();
    if (!match) {
        Vars.FlyGliderTimer = 0.0f;
        lastFlyGliderTime = std::chrono::steady_clock::now();
        juflyYy = false;
        return;
    }

    void* local_player = game_sdk->GetLocalPlayer(match);
    if (!local_player) {
        Vars.FlyGliderTimer = 0.0f;
        lastFlyGliderTime = std::chrono::steady_clock::now();
        juflyYy = false;
        return;
    }

    void* localTF = game_sdk->Component_GetTransform(local_player);
    if (!localTF) {
        Vars.FlyGliderTimer = 0.0f;
        lastFlyGliderTime = std::chrono::steady_clock::now();
        juflyYy = false;
        return;
    }

    // 🚀 تفعيل SpeedTime و juflyYy مباشرة أول ما يبدأ FlyGlider
    Vars.SpeedTime = true;
    juflyYy = true;

    // 🎯 نظام الـ Timer
    auto currentFlyGliderTime = std::chrono::steady_clock::now();
    std::chrono::duration<float> flyGliderDiff = currentFlyGliderTime - lastFlyGliderTime;
    lastFlyGliderTime = currentFlyGliderTime;

    Vars.FlyGliderTimer += flyGliderDiff.count();

    // الحصول على الموضع الحالي واتجاه الكاميرا
    Vector3 localPos = Transform_INTERNAL_GetPosition(localTF);

    Vector3 forward = Vector3::zero();
    void* cam = game_sdk->get_camera();
    if (cam) {
        void* camTF = game_sdk->Component_GetTransform(cam);
        if (camTF) forward = game_sdk->GetForward(camTF);
    }
    if (forward == Vector3::zero()) {
        forward = game_sdk->GetForward(localTF);
    }

    // حساب الموضع الجديد وتطبيقه
    Vector3 newPosition = localPos;
    newPosition.x += forward.x * Vars.FlyAirSpeedX;
    newPosition.z += forward.z * Vars.FlyAirSpeedX;
    newPosition.x += forward.x * Vars.FlyAirSpeedZ;
    newPosition.z += forward.z * Vars.FlyAirSpeedZ;
    newPosition.y += Vars.FlyAirSpeedY;

    Transform_INTERNAL_SetPosition(localTF, Vvector3(newPosition.x, newPosition.y, newPosition.z));

    // منع السقوط
    if (Vars.antiCatapult) {
        if (IsCatapultFalling(local_player)) {
            OnStopCatapultFalling(local_player);
        }
    }

    // 🎯 بعد انتهاء المدة (Delay): إيقاف FlyGlider و juflyYy، وبقاء SpeedTime خدام
    if (Vars.FlyGliderTimer >= Vars.FlyGliderDelay) {
        Vars.FlyGlider = false;          // إيقاف FlyGlider
        juflyYy = false;                 // إيقاف juflyYy حتى هو
        Vars.FlyGliderTimer = 0.0f;      // 🔄 إعادة ضبط المؤقت
        lastFlyGliderTime = std::chrono::steady_clock::now();  
        
        // ملاحظة: Vars.SpeedTime غيبقى true بوحده وما غيتطاش!
    }
}


// --- ⏱️ دالة مستقلة كتاكتيفا غير لحظة ما تخدم Telekill أو TeleportMark ---

void RunDisableSpeedTimeLogic() {
    static bool lastTelekill = false;
    static bool lastTeleportMark = false;

    // حساب الوقت بين الفريمات
    static auto lastTime = std::chrono::steady_clock::now();
    auto currentTime = std::chrono::steady_clock::now();
    std::chrono::duration<float> diff = currentTime - lastTime;
    lastTime = currentTime;

    static float speedCounter = 0.0f;
    static bool isCountingSpeed = false;

    // الكشف عن لحظة البداية (Rising Edge)
    bool telekillJustActivated   = (Vars.Telekill && !lastTelekill);
    bool telemarkJustActivated   = (Vars.TeleportMark && !lastTeleportMark);

    if ((telekillJustActivated || telemarkJustActivated) &&
         Vars.DisableSpeedTimeWithTele && Vars.SpeedTime) {
        speedCounter = 0.0f;
        isCountingSpeed = true;
    }

    // تحديث الحالات السابقة
    lastTelekill     = Vars.Telekill;
    lastTeleportMark = Vars.TeleportMark;

    // تتبع الوقت ديال السرعة
    if (isCountingSpeed) {
        speedCounter += diff.count();

        if (speedCounter >= Vars.SpeedWhit) {
            Vars.SpeedTime     = false;   // طفي السرعة
            isCountingSpeed    = false;
            speedCounter       = 0.0f;

            // 🎯 SkyLaunch ghir ila l-checkbox dyalek = true
            if (Vars.SkyLaunchEnabledByTele) {   // <-- hada l-bool dyal checkbox
                Vars.SkyLaunch = true;
            }
            // ila kan false -> maydir walo (mabaghinach yt-activa)
        }
    }
}

void (*orig_UpdateLocalMark)(void* _this, Vector3 p, uint32_t posType, Vector3 realPos, int bigMapType);

void hook_UpdateLocalMark(void* _this, Vector3 p, uint32_t posType, Vector3 realPos, int bigMapType) {
    
    if (realPos.x != 0.0f || realPos.y != 0.0f || realPos.z != 0.0f) {
        Vars.SavedMapMarker = realPos;
        Vars.HasMapMarker = true;
    } else {
        Vars.HasMapMarker = false;
    }

    if (orig_UpdateLocalMark) {
        orig_UpdateLocalMark(_this, p, posType, realPos, bigMapType);
    }
}
// --- [ الدالة المعدّلة لـ TeleportMark بدون تداخل السرعة ] ---
void RunTeleportMark() {
    // 1. التأكد من شروط التفعيل الأساسية
    if (!Vars.Enable || !Vars.TeleportMark || !Vars.HasMapMarker) {
        Vars.TeleportMarkTimer = 0.0f;
        return;
    }

    // 2. جلب الماتش
    void* match = game_sdk->Curent_Match();
    if (!match) {
        Vars.TeleportMarkTimer = 0.0f;
        return;
    }

    // 3. جلب اللاعب المحلي
    void* local = game_sdk->GetLocalPlayer(match);
    if (!local) {
        Vars.TeleportMarkTimer = 0.0f;
        return;
    }

    // 4. جلب Transform ديال اللاعب المحلي
    void* localTF = game_sdk->Component_GetTransform(local);
    if (!localTF) {
        Vars.TeleportMarkTimer = 0.0f;
        return;
    }

    // 5. نظام الـ Timer الأساسي الخاص بالـ TeleportMark فقط
    static auto lastTeleportMarkTime = std::chrono::steady_clock::now();
    auto currentTeleportMarkTime = std::chrono::steady_clock::now();
    std::chrono::duration<float> teleportMarkDiff = currentTeleportMarkTime - lastTeleportMarkTime;
    lastTeleportMarkTime = currentTeleportMarkTime;

    Vars.TeleportMarkTimer += teleportMarkDiff.count();

    // 6. 🎯 تطبيق الإحداثيات (X و Y و Z من العلامة + ارتفاع)
    Vector3 targetPos;
    targetPos.x = Vars.SavedMapMarker.x;
    targetPos.y = Vars.SavedMapMarker.y + Vars.TeleportMarkHeightOffset;  
    targetPos.z = Vars.SavedMapMarker.z;

    // 7. التحقق من صحة الإحداثيات (إحتياطي)
    if (targetPos.x == 0.0f && targetPos.y == 0.0f && targetPos.z == 0.0f) {
        return;
    }

    // 8. تنفيذ التليپورت
    try {
        Transform_INTERNAL_SetPosition(localTF, Vvector3(targetPos.x, targetPos.y, targetPos.z));
    } catch (...) {
        return;
    }

    // 9. إيقاف التشغيل التلقائي بعد المدة المحددة للـ TeleportMark
    if (Vars.TeleportMarkTimer >= Vars.TeleportMarkDelay) {
        Vars.TeleportMark = false;
        Vars.TeleportMarkTimer = 0.0f;
    }
}

// --- [ دالة مساعدة لجلب أقرب عدو (نفس Telekill) ] ---
// إذا كانت عندك دالة GetClosestEnemyForTelekill، استعملها
// وإلا استعمل هذه الدالة
void* GetClosestEnemyForTeleportMark(float distance) {
    // نفس الكود ديال GetClosestEnemyForTelekill
    // أو استعمل الدالة اللي عندك
    return GetClosestEnemyForTelekill(distance);
}

void RunMap() {
    if (!Vars.Enable || !Vars.Map) return;

    void* match = game_sdk->Curent_Match();
    if (!match) return;

    void* local_player = game_sdk->GetLocalPlayer(match);
    if (!local_player) return;

    void* localTF = game_sdk->Component_GetTransform(local_player);
    if (!localTF) return;

    // 1. GETPOSITION INTERNAL DYALEK: Kan-jibo fin nta waqef horizontalement
    Vector3 localPos = Transform_INTERNAL_GetPosition(localTF);

    // 2. JIB L-3ADO L-QRIB: Khassna n-passiw variable float 7it l-function kat-7tajha (& outDistance)
    float currentShortestDist = 200.0f; 
    void* targetEnemy = GetClosestEnemyForTelekill(currentShortestDist);

    // Ila lqa l-3ado qrib sgher mên 200m
    if (targetEnemy) {
        void* enemyTF = game_sdk->Component_GetTransform(targetEnemy);
        if (enemyTF) {
            // Jib l-position dial l-3ado
            Vector3 enemyPos = Transform_INTERNAL_GetPosition(enemyTF);

            // 3. LOGIC: Kan-7afdo 3la l-X w l-Z dialek (kat-bqa f blastek nican horizontalement)
            Vector3 targetPos = localPos;

            // L-irtifa3 ($Y$) dialek = irtifa3 dial l-3ado ($Y$) + l-kobr dial l-Fly dialek (Vars.MapTargetHeight)
            targetPos.y = enemyPos.y + Vars.MapTargetHeight;

            // 4. SETPOSITION INTERNAL: Kan-bzzzo l-irtifa3 l-jdid f blastek nican
            Transform_INTERNAL_SetPosition(localTF, Vvector3(targetPos.x, targetPos.y, targetPos.z));
        }
    }
}


// 1. دالة الـ Reset لإخفاء الـ Glider وتصفير الحالات لمنع الـ Glitch

// HNA KOLXI

void* _CurrentGameSimulationTimer() {
    typedef void* (*_CurrentTimerFn)();
    _CurrentTimerFn func = (_CurrentTimerFn)getRealOffset(0x5DB63C8);
    if (!func) return nullptr;
    return func();
}

float _get_FixedDeltaTime(void* timeService) {
    if (!timeService) return 0.0f;
    typedef float (*_GetDeltaFn)(void* instance);
    _GetDeltaFn func = (_GetDeltaFn)getRealOffset(0x711C4CC);
    if (!func) return 0.0f;
    return func(timeService);
}

void _UseFixedDeltaTime(void* timeService, float value) {
    if (!timeService) return;
    typedef void (*_SetDeltaFn)(void* instance, float val);
    _SetDeltaFn func = (_SetDeltaFn)getRealOffset(0x711C500);
    if (!func) return;
    func(timeService, value);
}

// --- [ الدالة الرئيسية ] ---
void UpdateSpeedhack() {
    // 1. التحقق من وجود الدوال
    if (!_CurrentGameSimulationTimer) return;
    void *Simulation = _CurrentGameSimulationTimer();
    if (!Simulation) return;

    if (!_get_FixedDeltaTime || !_UseFixedDeltaTime) return;
    float FixedDeltaTime = _get_FixedDeltaTime(Simulation);

    // 2. إذا كان الـ Speedhack غير مفعل
    if (!Vars.Enable || !Vars.SpeedTime) {
        if (speedhack_saved) {
            // إرجاع القيمة الأصلية
            if (FixedDeltaTime != speedhack_desactive) {
                _UseFixedDeltaTime(Simulation, speedhack_desactive);
            }
            speedhack_saved = false;
        }
        return;
    }

    // 3. حفظ القيمة الأصلية أول مرة
    if (!speedhack_saved) {
        speedhack_desactive = FixedDeltaTime;
        speedhack_saved = true;
    }

    // 4. حساب القيمة الجديدة
    float speedhack_active = speedhack_desactive * Vars.SpeedTimeS;

    // 5. تطبيق القيمة الجديدة
    if (FixedDeltaTime != speedhack_active) {
        _UseFixedDeltaTime(Simulation, speedhack_active);
    }
}
/*

static void Send_FootballPacket(void *LocalPlayer) {
    if (!LocalPlayer) return;
    ((void (*)(void *))getRealOffset(0x56CB86C))(LocalPlayer); // PlayerNetwork.SendChangeToGBFootBall -> GameFacade_Send(1623,...)
}

static void Send_CancelFootballPacket(void *LocalPlayer) {
    if (!LocalPlayer) return;
    ((void (*)(void *))getRealOffset(0x56CB968))(LocalPlayer); // PlayerNetwork.SendCancelGBFootBall -> GameFacade_Send(1624,...)
}
*/

// ======================================================================
// RUN INVISIBLE (GB FOOTBALL GHOST) — iOS OB54 Port
// ON  -> Send ENTER GBFOOTBALL  (1623)  => invisible run
// OFF -> Send CANCEL GBFOOTBALL (1624)  => back to normal
// ======================================================================

/*

static float InvisibleRealtimeNow() {
    typedef float (*t_fn)();
    static t_fn fp = nullptr;
    if (!fp) fp = (t_fn)getRealOffset(0x91C4B7C);
    return fp ? fp() : 0.0f;
}

void RunInvisible() {
    static bool s_sentEnter = false;
    static float s_enterAt = 0.0f;
    static bool s_sentCancel = false;

    bool on = RunInvisibleEnabled;

    void* match = game_sdk->Curent_Match();
    if (!match) return;
    void* lp = game_sdk->GetLocalPlayer(match);
    if (!lp) return;

    if (on) {
        float now = InvisibleRealtimeNow();
        if (!s_sentEnter || (now - s_enterAt) > 5.0f) {
            Send_FootballPacket(lp);
            s_sentEnter = true;
            s_enterAt = now;
        }
        s_sentCancel = false;
    } else {
        if (s_sentEnter && !s_sentCancel) {
            Send_CancelFootballPacket(lp);
            s_sentCancel = true;
        }
    }
}

*/



/*

void RunFlyUltra()
{
    static float patchTimer = 0.0f;

    // --- CLEANUP IF TURNED OFF ---
    if (!Vars.Enable || !Vars.FlyUltra) {
        Vars.ShouldTogglePatch = false; // Ghir y-tfa l-fly, n-sefto amr dial deactive
        patchTimer = 0.0f;
        Vars.FlyUltraGraceStarted = false;
        Vars.FlyUltraTimer = 0.0f;
        return;
    }

    void* match = game_sdk->Curent_Match();
    if (!match) return;
    void* local_player = game_sdk->GetLocalPlayer(match);
    if (!local_player) return;
    void* localTF = game_sdk->Component_GetTransform(local_player);
    if (!localTF) return;

    Vector3 localPos = Transform_INTERNAL_GetPosition(localTF);

    // --- SMOOTH ASCENT ---
    static auto lastFlyTime = std::chrono::steady_clock::now();
    auto currentFlyTime = std::chrono::steady_clock::now();
    std::chrono::duration<float> flyDiff = currentFlyTime - lastFlyTime;
    lastFlyTime = currentFlyTime;
    float dt = flyDiff.count();
    if (dt > 0.1f) dt = 0.1f;

    localPos.y += (Vars.FlyUltraSpeed * dt);
    Transform_INTERNAL_SetPosition(localTF, Vvector3(localPos.x, localPos.y, localPos.z));

    // --- 🚀 MICRO-TOGGLING SIGNALS ---
    patchTimer += dt;
    if (patchTimer >= 0.6f) {
        Vars.ShouldTogglePatch = !Vars.ShouldTogglePatch; // Signal: True -> False -> True
        patchTimer = 0.0f;
    }

    // --- TIMER AUTOMATIC ---
    if (!Vars.FlyUltraGraceStarted) {
        Vars.FlyUltraTimer = 0.0f;
        Vars.FlyUltraGraceStarted = true;
    }
    Vars.FlyUltraTimer += dt;
    if (Vars.FlyUltraTimer >= Vars.FlyUltraDelay) {
        Vars.FlyUltra = false;
    }
}
*/

#define OFF_IsGrounded              0x5B6F2F0
#define OFF_IsGroundedByRayCastHit  0x5687124
#define OFF_GetInFallingState       0x5B1C17C
#define OFF_IsFalling               0x5BB8A28
#define OFF_GetIsFallingHigh        0x5B034B0
#define OFF_GetFallingGravity       0x5BF9DC4
#define OFF_GetIsFallingLand        0x5BB8A94
#define OFF_GetIsFastFalling        0x5B20384

static bool  (*orig_IsGrounded)(void*)             = nullptr;
static bool  (*orig_IsGroundedByRayCastHit)(void*) = nullptr;
static bool  (*orig_GetInFallingState)(void*)      = nullptr;
static bool  (*orig_IsFalling)(void*)              = nullptr;
static bool  (*orig_GetIsFallingHigh)(void*)       = nullptr;
static float (*orig_GetFallingGravity)(void*)      = nullptr;
static bool  (*orig_GetIsFallingLand)(void*)       = nullptr;
static bool  (*orig_GetIsFastFalling)(void*)       = nullptr;

static bool hook_IsGrounded(void* _this) {
    if (!_this) return false;
    if (Vars.ForceGround) return true;
    return orig_IsGrounded(_this);
}
static bool hook_IsGroundedByRayCastHit(void* _this) {
    if (!_this) return false;
    if (Vars.ForceGround) return true;
    return orig_IsGroundedByRayCastHit(_this);
}
static bool hook_GetInFallingState(void* _this) {
    if (!_this) return false;
    if (Vars.ForceGround) return false;
    return orig_GetInFallingState(_this);
}
static bool hook_IsFalling(void* _this) {
    if (!_this) return false;
    if (Vars.ForceGround) return false;
    return orig_IsFalling(_this);
}
static bool hook_GetIsFallingHigh(void* _this) {
    if (!_this) return false;
    if (Vars.ForceGround) return false;
    return orig_GetIsFallingHigh(_this);
}
static bool hook_GetIsFallingLand(void* _this) {
    if (!_this) return false;
    if (Vars.ForceGround) return false;
    return orig_GetIsFallingLand(_this);
}
static bool hook_GetIsFastFalling(void* _this) {
    if (!_this) return false;
    if (Vars.ForceGround) return false;
    return orig_GetIsFastFalling(_this);
}
static float hook_GetFallingGravity(void* _this) {
    if (!_this) return 9.81f;
    if (Vars.ForceGround) return 0.0f;
    return orig_GetFallingGravity(_this);
}



void ULTRA()
{
    // 1. Check if enabled
    if (!Vars.Enable || !Vars.ULTRAFLY) {
        Vars.ULTRAFLYGraceStarted = false;
        Vars.ULTRAFLYTimer = 0.0f;
        return;
    }

    void* match = game_sdk->Curent_Match();
    if (!match) return;

    void* local_player = game_sdk->GetLocalPlayer(match);
    if (!local_player) return;

    void* localTF = game_sdk->Component_GetTransform(local_player);
    if (!localTF) return;

    // 2. Get Current Position
    Vector3 localPos = Transform_INTERNAL_GetPosition(localTF);

    // --- LOGIC: SMOOTH ASCENT WITH REAL TIME ---
    static auto lastULTRATime = std::chrono::steady_clock::now();
    auto currentULTRATime = std::chrono::steady_clock::now();
    std::chrono::duration<float> ULTRADiff = currentULTRATime - lastULTRATime;
    lastULTRATime = currentULTRATime;

    float DT = ULTRADiff.count();
    if (DT > 0.1f) {
        DT = 0.1f; // Clamp to avoid big jumps during drops
    }

    // localPos.y += (sor3a * l-weqt l-mthbbet)
    localPos.y += (Vars.ULTRAFLYSpeed * DT);

    // Update position nichan
    Transform_INTERNAL_SetPosition(localTF, Vvector3(localPos.x, localPos.y, localPos.z));

    // --- LOGIC: AUTO DISABLE (Timer) ---
    if (!Vars.ULTRAFLYGraceStarted) {
        Vars.ULTRAFLYTimer = 0.0f;
        Vars.ULTRAFLYGraceStarted = true;
    }

    // N-zido l-weqt li daz
    Vars.ULTRAFLYTimer += DT;

    // Ila fat l-weqt li m-regler (Vars.ULTRAFLYDelay), n-tafioh
    if (Vars.ULTRAFLYTimer >= Vars.ULTRAFLYDelay) {
        Vars.ULTRAFLY = false;
        Vars.ULTRAFLYGraceStarted = false;
        Vars.ULTRAFLYTimer = 0.0f;
    }

    // Safety Fix (ila bghiti t-khllih)
    if (Vars.antiCatapult) {
        if (IsCatapultFalling(local_player)) {
            OnStopCatapultFalling(local_player);
        }
    }
}

void RunFlyani()
{
    static float baseHeight = 0.0f;
    static bool isFlying = false;
    static float lastAppliedY = 0.0f;

    if (!Vars.Enable || !Vars.Flyani) {
        isFlying = false;
        return;
    }

    void* match = game_sdk->Curent_Match();
    if (!match) return;

    void* local_player = game_sdk->GetLocalPlayer(match);
    if (!local_player) return;

    void* localTF = game_sdk->Component_GetTransform(local_player);
    if (!localTF) return;

    Vector3 localPos = Transform_INTERNAL_GetPosition(localTF);

    if (!isFlying) {
        baseHeight = localPos.y;
        isFlying = true;
        lastAppliedY = baseHeight + 2.869f;
    } else {
        // N-shoufo ila l-player t7errek f Y b-triqa tabi3iya (tla3 f xi 7aja wla t7der)
        float deltaY = localPos.y - lastAppliedY;
        if (deltaY < 0.0f) deltaY = -deltaY; // Abs math
        
        if (deltaY > 0.3f && deltaY < 50.0f) {
            baseHeight = localPos.y - 2.869f;
        }
    }

    // N-ثبتو l-Y f l-3lu dyal 2.869f fou9 l-baseHeight
    localPos.y = baseHeight + 2.869f;
    lastAppliedY = localPos.y;

    // --- LOGIC: L-HARAKA L-OFOUQIYA ---
    float speed = std::clamp(Vars.MapSpeed, 0.0f, 0.05f); // Momkin t-beddelha b Vars.FlySpeed 2la 7sab l-Variable li khddam bih
    Vector3 forward = Vector3::zero();
    void* cam = game_sdk->get_camera();
    if (cam) {
        void* camTF = game_sdk->Component_GetTransform(cam);
        if (camTF) forward = game_sdk->GetForward(camTF);
    }

    // N-7eydou l-Y mn l-forward bach ma-y tla3x l-foq bzaf
    forward.y = 0;
    localPos += forward * speed;

    // Apply Position l-jdida
    Transform_INTERNAL_SetPosition(localTF, Vvector3(localPos.x, localPos.y, localPos.z));
}

// ============ FORCE FPS ============
#pragma once
#include <cstdint>
#include <chrono>

// ✅ RVA dyal Application.set_targetFrameRate (Unity Engine)
#define OFF_Application_SetTargetFrameRate  0x8D3FFC8
// ✅ RVA dyal Application.get_targetFrameRate
#define OFF_Application_GetTargetFrameRate  0x8D3FF88

// ✅ RVA dyal GameSettingData.SetHighFPSSetting
#define OFF_GameSettingData_SetHighFPSSetting 0x160C088

// ✅ EHighFPS enum values
#define EHighFPS_HighFPS      0
#define EHighFPS_LowFPS       1
#define EHighFPS_MediumFPS    2
#define EHighFPS_HighFPS120   3   // ← 120 FPS
#define EHighFPS_HighFPS144   4   // ← 144 FPS

// ============ FORCE FPS — Main Function ============
void RunForceFPS() {
    if (!Vars.ForceFPS) return;
    if (!game_sdk) return;

    // ✅ Statics — bla crash, bla repeated lookup
    static void (*Application_set_targetFrameRate)(int) = nullptr;
    static int  (*Application_get_targetFrameRate)()    = nullptr;
    static void (*GameSettingData_SetHighFPSSetting)(int) = nullptr;

    // ✅ Init mara wehda
    if (!Application_set_targetFrameRate)
        Application_set_targetFrameRate = (void(*)(int))getRealOffset(OFF_Application_SetTargetFrameRate);

    if (!Application_get_targetFrameRate)
        Application_get_targetFrameRate = (int(*)())getRealOffset(OFF_Application_GetTargetFrameRate);

    if (!GameSettingData_SetHighFPSSetting)
        GameSettingData_SetHighFPSSetting = (void(*)(int))getRealOffset(OFF_GameSettingData_SetHighFPSSetting);

    if (!Application_set_targetFrameRate) return;

    // ✅ Choix dyal FPS (Vars.FPSTarget = 120 wla 144)
    int targetFPS = Vars.FPSTarget;
    int highFPSSetting = (targetFPS == 144) ? EHighFPS_HighFPS144 : EHighFPS_HighFPS120;

    // ✅ 1) Unity Engine level (l-akthar direct)
    int current = Application_get_targetFrameRate ? Application_get_targetFrameRate() : -1;
    if (current != targetFPS) {
        Application_set_targetFrameRate(targetFPS);
    }

    // ✅ 2) In-game setting (GameSettingData) — bach yb9a m-consistent
    if (GameSettingData_SetHighFPSSetting) {
        GameSettingData_SetHighFPSSetting(highFPSSetting);
    }
}

void RunFlyAir()
{
    // 1. Check if enabled
    if (!Vars.Enable || !Vars.FlyAir) {
        // RESET KAMEL MLLI T-TFI L-BOUTON
        Vars.FlyAirGraceStarted = false;
        Vars.FlyAirTimer = 0.0f;
        Vars.FlyAirSavedHeight = 0.0f; // HAD L-VARIABLE DAROURI IKON F STRUCT
        return;
    }

    void* match = game_sdk->Curent_Match();
    if (!match) return;

    void* local_player = game_sdk->GetLocalPlayer(match);
    if (!local_player) return;

    void* localTF = game_sdk->Component_GetTransform(local_player);
    if (!localTF) return;

    float dt = ImGui::GetIO().DeltaTime;

    // --- INITIALIZE (Mra we7da ghir ktt-dir Enable) ---
    if (!Vars.FlyAirGraceStarted) {
        Vector3 currentPos = Transform_INTERNAL_GetPosition(localTF);
        // Kan-akhdu l-height l-haqiqi dyal l-player mlli yallah cliquiti Enable
        Vars.FlyAirSavedHeight = currentPos.y; 
        Vars.FlyAirTimer = 0.0f;
        Vars.FlyAirGraceStarted = true;
    }

    // --- LOGIC DYAL TLOU3 ---
    if (Vars.FlyAirTimer < Vars.FlyAirDelay) {
        // Zid l-weqt
        Vars.FlyAirTimer += dt;
        // Zid l-irtifa3 3la l-variable dyalna (SavedHeight)
        Vars.FlyAirSavedHeight += (Vars.FlyAirSpeed * dt);
    }

    // --- APPLY POSITION ---
    // Kan-akhdu l-pos dyal player (bach n-hafdu 3la X o Z)
    Vector3 finalPos = Transform_INTERNAL_GetPosition(localTF);
    
    // Kan-forcew l-Y ikoun houwa l-height li f-Vars.FlyAirSavedHeight
    // Hadchi ghadi i-khllik m3llaq o m-fixi wakha i-ssali l-timer
    Transform_INTERNAL_SetPosition(localTF, Vvector3(finalPos.x, Vars.FlyAirSavedHeight, finalPos.z));

    // Safety Fix
    if (Vars.antiCatapult) {
        if (IsCatapultFalling(local_player)) {
            OnStopCatapultFalling(local_player);
        }
    }
}

// Sky

void RunSkyLaunch()
{
    // --- PART 1: Check Activation ---
    if (!Vars.Enable || !Vars.SkyLaunch) {
        Vars.SkyIsActive = false;
        Vars.SkyPreTimer = 0.0f;
        Vars.SkyActiveTimer = 0.0f;
        return;
    }

    void* match = game_sdk->Curent_Match();
    if (!match) return;

    void* local = game_sdk->GetLocalPlayer(match);
    if (!local) return;

    // --- PART 2: Distance Check (102m Trigger) ---
    if (!Vars.SkyIsActive) {
        Vars.SkyEnemyInRange = false;
        monoList<void **> *players = ((monoList<void **>* (*)(void*))getRealOffset(0x5E8B3DC))(match); // NOT UPDTING
//monoList<void **> *players = ((monoList<void **>* (*)(void*))getRealOffset(0x4C869DC))(match); // NOT UPDTING
        if (players && players->getItems()) {
            Vector3 localPos = getPosition(local);
            int numPlayers = players->getSize();

            for (int i = 0; i < numPlayers; i++) {
                void* p = players->getItems()[i];
                if (!p || p == local || !game_sdk->get_MaxHP(p) || game_sdk->get_isLocalTeam(p) || game_sdk->get_IsDieing(p)) continue;

                float dist = Vector3::Distance(localPos, getPosition(p));
                if (dist <= Vars.SkyTriggerDist) {
                    Vars.SkyEnemyInRange = true;
                    break;
                }
            }
        }

        if (!Vars.SkyEnemyInRange) {
            Vars.SkyPreTimer = 0.0f;
            return;
        }
    }

    // --- PART 3: PHASE 1 (Pre-Timer / Start Delay) ---
    if (!Vars.SkyIsActive) {
        Vars.SkyPreTimer += ImGui::GetIO().DeltaTime;
        if (Vars.SkyPreTimer >= Vars.SkyStartDelay) {
            Vars.SkyIsActive = true;
            Vars.SkyActiveTimer = 0.0f;
        }
        return;
    }

    // --- PART 4: PHASE 2 (Active Flying) ---
    void* localTF = game_sdk->Component_GetTransform(local);
    if (!localTF) return;

    Vector3 localPos = getPosition(local);
    localPos.y = Vars.SkyHeight;

    // Horizontal Movement (Camera Follow)
    float speed = std::clamp(Vars.MapSpeed, 0.0f, 0.05f);
    void* cam = game_sdk->get_camera();
    if (cam) {
        void* camTF = game_sdk->Component_GetTransform(cam);
        if (camTF) {
            Vector3 forward = game_sdk->GetForward(camTF);
            forward.y = 0;
            localPos += forward * speed;
        }
    }

    Transform_INTERNAL_SetPosition(localTF, Vvector3(localPos.x, localPos.y, localPos.z));

    // --- PART 5: PHASE 3 (Independent Auto-Disable) ---
    Vars.SkyActiveTimer += ImGui::GetIO().DeltaTime;

    if (Vars.SkyActiveTimer >= Vars.SkyDuration) {
        // Tfi ghir SkyLaunch bach t-resetty l-logic
        Vars.SkyLaunch = false;
        Vars.SkyIsActive = false;
        Vars.SkyPreTimer = 0.0f;
        Vars.SkyActiveTimer = 0.0f;

        // NOTE: Vars.TelekillWithSky matmessatch!
        // Ghadi tbqa "True" dima f l-menu bach t-re-activa auto f l-kill jay.
    }
}

void RunAITelekill()
{
if (!Vars.Enable || !Vars.AITelekill) return;
void* match = game_sdk->Curent_Match();
if (!match) return;
void* local = game_sdk->GetLocalPlayer(match);
if (!local || !game_sdk->Component_GetTransform(local)) return;
typedef monoList<void**>* (*GetPlayersFunc)(void*);
GetPlayersFunc getPlayers = (GetPlayersFunc)getRealOffset(0x5E8B3DC);
monoList<void**>* players = getPlayers(match);
if (!players || !players->getItems())
return;
void* camera = game_sdk->get_camera();
if (!camera) return;
Vector3 localPos = game_sdk->get_position(game_sdk->Component_GetTransform(local));
Vector3 camPos = game_sdk->get_position(game_sdk->Component_GetTransform(camera)); // تصحيح
Vector3 camForward = game_sdk->GetForward(game_sdk->Component_GetTransform(camera));
int processedCount = 0;
for (int i = 0; i < players->getSize(); i++)
{
if (processedCount >= 2) break;
void* enemy = players->getItems()[i];
if (!enemy || enemy == local) continue;
if (!game_sdk->Component_GetTransform(enemy)) continue;
if (game_sdk->get_IsDieing(enemy)) continue;
if (game_sdk->GetHp(enemy) <= 0) continue;
if (game_sdk->get_isLocalTeam(enemy)) continue;
void* enemyTF = game_sdk->Component_GetTransform(enemy);
Vector3 enemyPos = game_sdk->get_position(enemyTF);
float distanceToEnemy = Vector3::Distance(localPos, enemyPos);
if (tanghinh::isVisible(enemy)) continue;
Vector3 toEnemy = Vector3::Normalized(enemyPos - camPos); // تصحيح
float dot = Vector3::Dot(camForward, toEnemy);
bool inCrosshairRange = (dot > 0.98f && distanceToEnemy < Vars.CrosshairRange);
Vector3 targetPos;
bool foundPosition = false;
if (inCrosshairRange)
{
targetPos = camPos + camForward * (Vars.CrosshairRange - 1.0f);
targetPos.y = localPos.y;
foundPosition = true;
}
else
{
const int points = 36;
const float radiusStep = Vars.TelekillMaxDistance / 5.0f;
for (int r = 1; r <= 5; r++)
{
float radius = r * radiusStep;
for (int j = 0; j < points; j++)
{
float angle = 2 * M_PI * j / points;
Vector3 offset(cos(angle) * radius, 0, sin(angle) * radius);
Vector3 candidate = enemyPos + offset;
Vector3 candidateHead = candidate + Vector3(0, 1.6f, 0);
void* hitObj = nullptr;
if (!tanghinh::Physics_Raycast(camPos, candidateHead, 12, &hitObj))
{
targetPos = candidate;
foundPosition = true;
break;
}
}
if (foundPosition) break;
}
}
if (foundPosition)
{
Transform_INTERNAL_SetPosition(enemyTF, Vvector3(targetPos.x, targetPos.y, targetPos.z));
}
else if (Vars.SkipWallCheck)
{
if (distanceToEnemy < Vars.CrosshairRange)
{
Vector3 fallbackCandidate = camPos + camForward * (Vars.CrosshairRange - 1.0f);
fallbackCandidate.y = localPos.y;
Vector3 futureHead = fallbackCandidate + Vector3(0, 1.6f, 0);
void* hitObj = nullptr;
bool willBeVisible = !tanghinh::Physics_Raycast(camPos, futureHead, 12, &hitObj);
if (willBeVisible)
{
Transform_INTERNAL_SetPosition(enemyTF, Vvector3(fallbackCandidate.x, fallbackCandidate.y, fallbackCandidate.z));
}
}
}
processedCount++;
}
}


//Rssm copy

void RunCopyright() {
    // 1. التشييك على الـ Checkbox
    if (!Vars.copy) return;

    ImDrawList* draw_list = ImGui::GetBackgroundDrawList();
    ImVec2 dispSize = ImGui::GetIO().DisplaySize;

    // --- تشفير النص باستعمال oxorany ---
    // دابا مستحيل يبان فـ الـ Hex Editor كجملة مفهومة
    std::string cpText = oxorany("RIOS BY CHAMALY OB66");
    // ------------------------------------

    float fontSize = 16.0f;

    // حساب القياسات (استعملنا c_str() باش نحولو std::string لـ const char*)
    ImVec2 textSize = verdana_smol->CalcTextSizeA(fontSize, FLT_MAX, 0.0f, cpText.c_str());

    ImVec2 textPos = ImVec2(
        (dispSize.x / 2.0f) - (textSize.x / 2.0f),
        65.0f
    );

    // --- أنيميشن الألوان الزرقاء (Blue Fade) ---
    static float cpTimer = 0.0f;
    cpTimer += ImGui::GetIO().DeltaTime * 0.4f;
    if (cpTimer > 1.0f) cpTimer = 0.0f;

    float cpT = (sinf(cpTimer * 6.28f) + 1.0f) * 0.5f;
    ImColor animatedColor = ImColor(
        0,
        (int)(100 + cpT * (220 - 100)),
        (int)(180 + cpT * (255 - 180)),
        255
    );

    // الرسم مع الـ Outline (استعمال c_str() ضروري هنا)
    AddText(verdana_smol, fontSize, false, false, textPos + ImVec2(1, 1), ImColor(0, 0, 0, 255), cpText.c_str());
    AddText(verdana_smol, fontSize, false, false, textPos, animatedColor, cpText.c_str());
}
//New Ai

void RunEnemyOrbit() {
    if (!Vars.Enable || !Vars.EnemyOrbit)
        return;

    void *match = game_sdk->Curent_Match();
    if (!match) return;

    void *local = game_sdk->GetLocalPlayer(match);
    if (!local) return;

    void *localTF = game_sdk->Component_GetTransform(local);
    Vector3 localPos = game_sdk->get_position(localTF);

    monoList<void **> *players = ((monoList<void **>* (*)(void*))getRealOffset(0x5E8B3DC))(match); // NOT UPDTING
    if (!players || !players->getItems()) return;

    // استعمل الوقت ديال اللعبة باش نحسبو زاوية الدوران
    float time = ImGui::GetTime() * Vars.OrbitSpeed;

    for (int i = 0; i < players->getSize(); i++) {
        void *enemy = players->getItems()[i];
        if (!enemy || enemy == local) continue;

        void *enemyTF = game_sdk->Component_GetTransform(enemy);
        if (!enemyTF || game_sdk->GetHp(enemy) <= 0 || game_sdk->get_isLocalTeam(enemy)) continue;

        // حساب الزاوية لكل لاعب باش يتوزعو في دائرة
        float angle = time + (i * (2.0f * 3.14159f / players->getSize()));

        Vector3 newPos;
        // Vars.OrbitRadius هي المسافة باش بعاد عليك (مثلا 5 متر)
        newPos.x = localPos.x + cosf(angle) * Vars.OrbitRadius;
        newPos.z = localPos.z + sinf(angle) * Vars.OrbitRadius;
        newPos.y = localPos.y + 1.5f; // يبقاو طالعين شوية على الأرض

        Transform_INTERNAL_SetPosition(enemyTF, Vvector3(newPos.x, newPos.y, newPos.z));
    }
}











void RunPingPongToss() {
    if (!Vars.Enable || !Vars.PingPong)
        return;

    void *match = game_sdk->Curent_Match();
    if (!match) return;

    void *local = game_sdk->GetLocalPlayer(match);
    if (!local) return;

    monoList<void **> *players = ((monoList<void **>* (*)(void*))getRealOffset(0x5E8B3DC))(match); // NOT UPDTING
    if (!players || !players->getItems()) return;

    // استعمل Sinus باش نديرو حركة ذهاب وإياب سريعة
    float jitter = sinf(ImGui::GetTime() * Vars.TossSpeed) * Vars.TossDistance;

    for (int i = 0; i < players->getSize(); i++) {
        void *enemy = players->getItems()[i];
        if (!enemy || enemy == local) continue;

        void *enemyTF = game_sdk->Component_GetTransform(enemy);
        if (!enemyTF || game_sdk->GetHp(enemy) <= 0 || game_sdk->get_isLocalTeam(enemy)) continue;

        Vector3 enemyPos = game_sdk->get_position(enemyTF);

        // هاد الـ Logic كيقذف العدو يميناً ويساراً بسرعة
        // الـ Y كنطلعوه شوية باش ما يضربش فالأرض ويوقع Crash
        enemyPos.x += jitter;
        enemyPos.z -= jitter;
        enemyPos.y += 2.0f;

        Transform_INTERNAL_SetPosition(enemyTF, Vvector3(enemyPos.x, enemyPos.y, enemyPos.z));
    }
}


Quaternion EulerToQuat(float angleDegrees) {
    float rad = angleDegrees * 0.01745329251f; // تحويل لراديان
    Quaternion q;
    q.x = 0;
    q.y = sinf(rad / 2.0f);
    q.z = 0;
    q.w = cosf(rad / 2.0f);
    return q;
}




void RunSpinBot() {
    if (!Vars.Enable || !Vars.SpinBot) return;

    void *match = game_sdk->Curent_Match();
    if (!match) return;

    void *local = game_sdk->GetLocalPlayer(match);
    if (!local) return;

    // --- الإضافة هنا ---
    // إذا كان اللاعب كيضرب، كنخرجوا من الدالة وماديروش Spin
    if (game_sdk->get_IsFiring(local)) {
        return;
    }
    // ------------------

    void *localTF = game_sdk->Component_GetTransform(local);
    if (!localTF) return;

    // جيب الموقع الحالي
    Vector3 currentPos = Transform_INTERNAL_GetPosition(localTF);

    // حساب الزاوية
    static float currentAngle = 0.0f;
    currentAngle += Vars.SpinSpeedV;
    if (currentAngle > 360.0f) currentAngle -= 360.0f;

    // تحويل للـ Quaternion
    Quaternion targetRotation = EulerToQuat(currentAngle);

    // تطبيق الدوران والموقع
    Transform_INTERNAL_SetPosRot(localTF, currentPos, targetRotation);
}



// ================================ GHOST (Data Patch 0x80C) START ========================
// Direct byte write f local_player + 0x80C
// Nefs l'pattern: if (ghost) byte = true; else byte = false;
// ========================================================================================

void RunGhostPatch() {
    // 1. Ila l'feature machi m'activé → n-force l'byte l false (bach y-rj3 normal)
    void *match = game_sdk->Curent_Match();
    if (!match) return;

    void *local_player = game_sdk->GetLocalPlayer(match);
    if (!local_player) return;

    // Hna l'pattern dyalek:
    if (Vars.EnableGhost) {
        // ✅ ON → byte = true
        *(bool *)((uintptr_t)local_player + 0x80C) = true;
    } else {
        // ❌ OFF → byte = false
        *(bool *)((uintptr_t)local_player + 0x80C) = false;
    }
}
// ================================ GHOST (Data Patch 0x80C) END ==========================



void* GetMagedEnemyTarget(float maxRange) {
    if (Expiry_IsExpired()) return nullptr;
    try {
        void* match = game_sdk->Curent_Match();
        if (!match) return nullptr;

        void* localPlayer = game_sdk->GetLocalPlayer(match);
        if (!localPlayer) return nullptr;

        // جلب قائمة اللاعبين بنفس الأوفسيت
        monoList<void **> *players = ((monoList<void **>* (*)(void*))getRealOffset(0x5E8B3DC))(match);
        if (!players || !players->getItems()) return nullptr;

        int numPlayers = players->getSize();
        if (numPlayers <= 0) return nullptr;

        Vector3 localPos = getPosition(localPlayer);
        void* bestTarget = nullptr;
        float shortestDist = maxRange;

        for (int i = 0; i < numPlayers; i++) {
            void* player = players->getItems()[i];

            // 🛡 التصفية: عدم اختيار المحترقين/الميتين/الفريق أو أصحاب HP > TLYMaxHP (120)
            if (!player || player == localPlayer || !game_sdk->get_MaxHP(player) || 
                game_sdk->get_IsDieing(player) || game_sdk->GetHp(player) <= 0 || 
                game_sdk->get_isLocalTeam(player)) continue;

            auto hp = game_sdk->GetHp(player);
            if (hp > Vars.TLYMaxHP) continue; // تجنب الأعداء فوق الحد (مثلاً > 120 HP)

            Vector3 playerPos = getPosition(player);
            float dist = Vector3::Distance(localPos, playerPos);

            if (dist <= shortestDist) {
                shortestDist = dist;
                bestTarget = player;
            }
        }
        return bestTarget;

    } catch (...) {
        return nullptr;
    }
}




/*

void RunAutoRevive()
{
    if (!isAutoReviveEnabled)
        return;

    static std::map<void*, float> reviveCooldown;

    static float reviveTimer = 0.0f;
    reviveTimer += ImGui::GetIO().DeltaTime;
    if (reviveTimer < 0.2f)
        return;
    reviveTimer = 0.0f;

    void *match = game_sdk->Curent_Match();
    if (!match)
        return;

    void *local = game_sdk->GetLocalPlayer(match);
    if (!local || !game_sdk->Component_GetTransform(local))
        return;

    // OB54 Match.GetPlayers = 0x563CC18 -> monoList of all players
    monoList<void **> *players = ((monoList<void **> * (*)(void *))getRealOffset(0x599916C))(match);
    if (!players || !players->getItems())
        return;

    int numPlayers = players->getSize();
    if (numPlayers <= 0)
        return;

    Vector3 localPos = game_sdk->get_position(game_sdk->Component_GetTransform(local));
    float maxDist = Vars.AutoReviveRange;

    // OB54 current game time (seconds, float) = 0x55CF688 (same clock RemainingTime uses)
    float nowS = ((float (*)())getRealOffset(0x55CF688))();
    unsigned long long nowMs = (unsigned long long)(nowS * 1000.0f);
    // "3.0s" rescue -> 0.01s (finish = start + 10ms)
    const unsigned long long durMs = 10;

    // OB54 HDGPDKHLKKC.SetRescured(helperID, durationMs, reason) = 0x60E0D34
    void (*SetRescured)(void *, void *, unsigned long long, int) =
        (void (*)(void *, void *, unsigned long long, int))getRealOffset(0x60E0D34);
    // OB54 HDGPDKHLKKC.Modify(startMs, endMs) = 0x60E0EB4
    void (*ModifyRescure)(void *, unsigned long long, unsigned long long) =
        (void (*)(void *, unsigned long long, unsigned long long))getRealOffset(0x60E0EB4);

    // our PlayerID (BHGGAEEHJCO = 24 bytes) stored at player+0x3A0 (Player.get_PlayerID @ 0x5392374)
    char ourPID[0x18];
    memcpy(ourPID, (char *)local + 0x3A0, 0x18);

    for (int i = 0; i < numPlayers; i++)
    {
        void *player = players->getItems()[i];
        if (!player || player == local)
            continue;
        if (!game_sdk->Component_GetTransform(player))
            continue;
        if (!game_sdk->get_isLocalTeam(player))
            continue;
        if (!game_sdk->get_IsDieing(player))      // knocked / downed
            continue;
        if (game_sdk->GetHp(player) <= 0)         // not fully dead
            continue;

        Vector3 playerPos = game_sdk->get_position(game_sdk->Component_GetTransform(player));
        float dx = localPos.x - playerPos.x;
        float dy = localPos.y - playerPos.y;
        float dz = localPos.z - playerPos.z;
        if (dx*dx + dy*dy + dz*dz > maxDist * maxDist)
            continue;

        float &cd = reviveCooldown[player];
        if (cd > 0.0f)
        {
            cd -= 0.2f;
            continue;
        }

        char targetPID[0x18];
        memcpy(targetPID, (char *)player + 0x3A0, 0x18);

        // ---- RescureStatus of the downed player (the one being revived) ----
        void *rsTarget = *(void **)((char *)player + 0x610); // Player.GetResureStatus()
        if (rsTarget)
        {
            *(bool *)((char *)rsTarget + 0x28) = true; // IsRescureing
            *(bool *)((char *)rsTarget + 0x29) = true; // IsRescured
            memcpy((char *)rsTarget + 0x30, targetPID, 0x18); // TargetID
            memcpy((char *)rsTarget + 0x48, ourPID, 0x18);    // HelperID
            SetRescured(rsTarget, ourPID, durMs, 1);          // reason = TeammateRescure
            ModifyRescure(rsTarget, nowMs, nowMs + durMs);    // 0.01s -> instant getup
        }

        // ---- RescureStatus of local player (the helper) ----
        void *rsLocal = *(void **)((char *)local + 0x610);
        if (rsLocal)
        {
            *(bool *)((char *)rsLocal + 0x28) = true; // IsRescureing
            memcpy((char *)rsLocal + 0x30, targetPID, 0x18); // TargetID
            memcpy((char *)rsLocal + 0x48, ourPID, 0x18);    // HelperID
            ModifyRescure(rsLocal, nowMs, nowMs + durMs);
        }

        // official request flow (hook returns true) -> accepted
        ((bool (*)(void *, void *))getRealOffset(0x5455938))(local, targetPID);

        cd = 0.8f;
    }
}

*/
/*

std::chrono::steady_clock::time_point g_roundStartTime;
bool  g_roundActive = false;   
bool  g_teleDone    = false;   
const float TELE_DELAY = 0.200f; // 200ms 

void (*OnCSNewPhaseStarted_orig)(void* _this, void* param) = nullptr;


void OnCSNewPhaseStarted_Hook(void* _this, void* param) {
    g_roundStartTime = std::chrono::steady_clock::now();
    g_roundActive    = true;
    g_teleDone       = false;

    Vars.Telekill            = false;
    Vars.AutoKilledThisRound = false;

    if (OnCSNewPhaseStarted_orig)
        OnCSNewPhaseStarted_orig(_this, param);
}

// ⏱️ Khssk t-3ayt liha f kol Frame (f l-Main Loop)
void UpdateRoundTimer() {
    if (!Vars.AutoTelekillDelay || !g_roundActive || g_teleDone) return;

    auto now = std::chrono::steady_clock::now();
    std::chrono::duration<float> diff = now - g_roundStartTime;
    float elapsed = diff.count();

    if (elapsed >= TELE_DELAY) {
        Vars.Telekill = true;   
        g_teleDone    = true;
        g_roundActive = false;  
    }
}

*/

// ============================================================
// 4. Anti-Invisible (Clear Antiu) Logic
// ============================================================

static uint32_t g_flyAltTick = 0;

static void Player_SetVisibleFlag(void *player, uint32_t flag, bool visible) {
    if (!player) return;
    static void (*fn)(void *, uint32_t, bool) = nullptr;
    if (!fn) fn = (void (*)(void *, uint32_t, bool))getRealOffset(OFF_Player_SetVisible);
    if (fn) fn(player, flag, visible);
}

static void Player_RefreshVisibility(void *player) {
    if (!player) return;
    static void (*fn)(void *) = nullptr;
    if (!fn) fn = (void (*)(void *))getRealOffset(OFF_Player_FPIBBHGKPOM);
    if (fn) fn(player);
}

static void ForceShowPlayerModel(void *player) {
    if (!player) return;
    static void (*SetVisFootball)(void *, bool) = nullptr;
    static void (*SetModelVis)(void *, bool) = nullptr;
    if (!SetVisFootball) SetVisFootball = (void (*)(void *, bool))getRealOffset(OFF_Player_SetVisibleForFootball);
    if (!SetModelVis) SetModelVis = (void (*)(void *, bool))getRealOffset(OFF_Player_SetModelAndWeaponVisible);
    if (SetVisFootball) SetVisFootball(player, true);
    if (SetModelVis) SetModelVis(player, true);
    
    // Force visibility flags
    const uint32_t kFlags[] = {
        PLAYER_ISVISIBLE_CAMERA, PLAYER_ISVISIBLE_ALIVE, PLAYER_ISVISIBLE_TRANSFORM,
        PLAYER_ISVISIBLE_ANIMATION, PLAYER_ISVISIBLE_FLIGHTHIDEMODEL, PLAYER_ISVISIBLE_STEALTH_BLIND
    };
    for (uint32_t f : kFlags) Player_SetVisibleFlag(player, f, true);
    Player_RefreshVisibility(player);
}

static bool EnemyIsGBInvisible(void *enemy) {
    if (!enemy) return false;
    uint32_t overlay = *(uint32_t *)((uintptr_t)enemy + OFF_Player_PLAMDOMBAON);
    if (overlay == PLAYER_PLAMDOMBAON_GBFootBall) return true;
    static bool (*IsGB)(void *) = nullptr;
    if (!IsGB) IsGB = (bool (*)(void *))getRealOffset(OFF_Player_IsInGBFootBallTransform);
    return IsGB && IsGB(enemy);
}


static void RevealGBFootballPlayer(void *player) {
    if (!player) return;
    static void (*ChangeBackGB)(void *) = nullptr;
    static void (*SendCancelGB)(void *) = nullptr;
    if (!ChangeBackGB) {
        ChangeBackGB = (void (*)(void *))getRealOffset(OFF_Player_ChangeBackFromGBFootBall);
        SendCancelGB = (void (*)(void *))getRealOffset(OFF_PlayerNetwork_SendCancelGBFootBall);
    }
    if (ChangeBackGB) ChangeBackGB(player);
    if (SendCancelGB) SendCancelGB(player);
    uint32_t *overlay = (uint32_t *)((uintptr_t)player + OFF_Player_PLAMDOMBAON);
    if (overlay) *overlay = 0;
    ForceShowPlayerModel(player);
}

static uint32_t s_clearAntiuLastRevealTick = 0;
static constexpr uint32_t kClearAntiuChangeBackInterval = 8;

void RunClearAntiu() {
    if (!Vars.ClearAntiu || !game_sdk) return;

    void *match = game_sdk->Curent_Match();
    if (!match) return;
    void *local = game_sdk->GetLocalPlayer(match);
    if (!local || !game_sdk->Component_GetTransform(local)) return;

    // ✅ monoList + get_players() kima f GetClosestEnemy
    monoList<void **> *players = ((monoList<void **>* (*)(void*))getRealOffset(
        (uintptr_t)(uint64_t)0x5E8B3DC
    ))(match);
    if (!players || !players->getItems()) return;

    int n = players->getSize();
    if (n <= 0) return;

    g_flyAltTick++;
    const bool doChangeBack = (g_flyAltTick - s_clearAntiuLastRevealTick) >= kClearAntiuChangeBackInterval;
    bool sawInvisible = false;

    for (int i = 0; i < n; i++) {
        void *enemy = players->getItems()[i];
        if (!enemy || enemy == local) continue;
        if (game_sdk->get_isLocalTeam(enemy)) continue;
        if (game_sdk->get_IsDieing(enemy) || game_sdk->GetHp(enemy) <= 0) continue;
        if (!EnemyIsGBInvisible(enemy)) continue;

        sawInvisible = true;
        ForceShowPlayerModel(enemy);
        if (doChangeBack) RevealGBFootballPlayer(enemy);
    }

    if (doChangeBack && sawInvisible)
        s_clearAntiuLastRevealTick = g_flyAltTick;
}

void RunInvisible() {
    if (!RunInvisibleEnabled) return; 

    void *match = game_sdk->Curent_Match();
    if (!match) return;

    void* localPlayer = game_sdk->GetLocalPlayer(match);
    if (!localPlayer) return;

    auto ghosthack = (void(*)(void*, bool))getRealOffset(0x5F65508);
    if (ghosthack) {
        ghosthack(localPlayer, true);
    }
}


void get_players()
{
    if (Expiry_IsExpired()) {
        Expiry_SilentlyKill();
        SILENT_KILL();
        return;
    }

    ImDrawList *draw_list = ImGui::GetBackgroundDrawList();

    RunCopyright();


    int numberOfPlayersAround = 0;

    if (!draw_list)
        return;
    if (!Vars.Enable)
        return;

    
 
   // if (spoofname)
       // SpoofName();
/*
    void *localplayers = Current_Local_Player();
    if (localplayers != NULL) {
        spofNick(localplayers);
    }
        */

       // AI


RunDisableSpeedTimeLogic();

    if (Vars.AITelekill)
    RunAITelekill();
 if (Vars.AITelekille)
    RunAITelekille();

//
if (Vars.Upfly)
  RunFlyPlayer();
// Ninja

if (Vars.Ninja)
      RunNinja();


if (Vars.move)
  Runmove();




// Map

 if (Vars.Map)
    RunMap();
 


if (Vars.Flyani)
    RunFlyani();


// Sky

if (Vars.SkyLaunch)
    RunSkyLaunch();


if (Vars.flyxnx)
      ApplyFlyMap();



 if (Vars.EnemyOrbit)
     RunEnemyOrbit();


if (Vars.PingPong)
 RunPingPongToss();



if (Vars.SpinBot)
 RunSpinBot();

// 360

if (Vars.SpinCamera)
RunSpinCamera();


 // FLY
 if (Vars.fly)
    RunFly();

// =========
/*
if (autorevive)
        AutoRevive();

    if (autoexecute)
        AutoExecute();
*/

RunInvisible();

RunClearAntiu();

//RunAutoTelekillLogic();       // 👈 زيدها هنا
//RunAutoUndergroundLogic();


// استدعاء الدالة مباشرة مع باقي المودات
RunTeleportMark();

//UpdateRoundTimer();

//RunFlyUltra();

// أضف هاد السطر في الحلقة الرئيسية (Loop)
UpdateSpeedhack();


RunPrepareZone();


RunForceFPS();


//RunBlacklistAndWorkshop();

RunFlyGlider();

if (Vars.FlyAir)
    RunFlyAir();



if (Vars.Underground)
    RunUndergroundKill();

RunGhostPatch();
   // Under


   // Reset camera and player positions when Underground is disabled
   if (!Vars.Underground && cameraAdjusted) {
    cameraAdjusted = false;

    // Restore camera position
    void *camTF = game_sdk->Component_GetTransform(game_sdk->get_camera());
    if (camTF) {
        Vector3 camPos = game_sdk->get_position(camTF);
        camPos.y += 5.0f; // Restore camera to original height
        Transform_INTERNAL_SetPosition(camTF, Vvector3(camPos.x, camPos.y, camPos.z));
    }

    // Restore local player position
    void *local = game_sdk->GetLocalPlayer(game_sdk->Curent_Match());
    if (local && game_sdk->Component_GetTransform(local)) {
        void *localTF = game_sdk->Component_GetTransform(local);
        Vector3 localPos = game_sdk->get_position(localTF);
        if (localOriginalY != 0.0f) { // Only restore if original Y was cached
            localPos.y = localOriginalY;
            Transform_INTERNAL_SetPosition(localTF, Vvector3(localPos.x, localPos.y, localPos.z));
            localOriginalY = 0.0f; // Reset original Y
        } else {
            // Fallback: Set y to default ground level if localOriginalY is invalid
            localPos.y = 0.0f; // Assume ground level is y = 0
            Transform_INTERNAL_SetPosition(localTF, Vvector3(localPos.x, localPos.y, localPos.z));
        }
    }

    // Restore enemies' positions
    void *match = game_sdk->Curent_Match();
    if (match) {
        monoList<void **> *players = ((monoList<void **>* (*)(void*))getRealOffset(0x5E8B3DC))(match); // NOT UPDTING
        if (players && players->getItems()) {
            for (int i = 0; i < players->getSize(); i++) {
                void *enemy = players->getItems()[i];
                if (!enemy || enemy == local) continue;
                if (!game_sdk->Component_GetTransform(enemy)) continue;
                if (enemyOriginalY.find(enemy) != enemyOriginalY.end()) {
                    void *enemyTF = game_sdk->Component_GetTransform(enemy);
                    Vector3 enemyPos = game_sdk->get_position(enemyTF);
                    enemyPos.y = enemyOriginalY[enemy]; // Restore original Y
                    Transform_INTERNAL_SetPosition(enemyTF, Vvector3(enemyPos.x, enemyPos.y, enemyPos.z));
                }
            }
            enemyOriginalY.clear(); // Clear cache after restoration
        }
    }
}





//void RunInvisible();




        try {



            if (Vars.Aimbot) {
                  ProcessAimbot();
       //UpdateCHECKPLAYER(); 
        //UpdateCHECKPLAYER();

UpdateAutoSwitchAWM();
    
            }

  

            //RunInvisible();
    
    
            void *current_Match = game_sdk->Curent_Match();
            if (!current_Match)
                return;
    
            void *local_player = game_sdk->GetLocalPlayer(current_Match);
            if (!local_player)
                return;

/*

if (Vars.SpeedFireEnabled) {
            void* PlayerAttributes = *(void**)((uint64_t)local_player + 0x700);
            if (PlayerAttributes) {
                *(float *)((long)PlayerAttributes + 0x208) = Vars.SpeedFireRate;
            }
        }

*/
                //VariableSpeed(local_player);


//VariableSpeed(local_player);


    
                monoList<void **> *players = ((monoList<void **>* (*)(void*))getRealOffset(0x5E8B3DC))(current_Match);
                if (!players || !players->getItems()) return;
            
    

    
    
            void *camera = game_sdk->get_camera();
            if (!camera)
                return;
    
// --- [ 2. ACTION: TELEKILL EXECUTION (WITH AUTO-FLY) ] ---
float telekillDistance = 200.0f;
void* targetEnemy = GetClosestEnemyForTelekill(telekillDistance);

if (Vars.Telekill && targetEnemy) {
    // N-ستعملو chrono باش نَحسبو الوقت بدقة
    static auto lastTelekillTime = std::chrono::steady_clock::now();
    auto currentTelekillTime = std::chrono::steady_clock::now();
    std::chrono::duration<float> telekillDiff = currentTelekillTime - lastTelekillTime;
    lastTelekillTime = currentTelekillTime;

    Vars.TelekillTimer += telekillDiff.count();

    // Start Fly otomatik ila khtaritiha
    if (Vars.TelekillWithFly && !Vars.fly) {
        Vars.fly = true;
    }

    void* localTF = game_sdk->Component_GetTransform(local_player);
    void* enemyTF = game_sdk->Component_GetTransform(targetEnemy);

    if (localTF && enemyTF) {
        Vector3 enemyPos = Transform_INTERNAL_GetPosition(enemyTF);
        Vector3 forward = game_sdk->GetForward(enemyTF);
        Vector3 up = Vector3(0, 1, 0);

        // Math for Side/Behind
        Vector3 right;
        right.x = forward.y * up.z - forward.z * up.y;
        right.y = forward.z * up.x - forward.x * up.z;
        right.z = forward.x * up.y - forward.y * up.x;

        float finalSideOffset = Vars.TelekillRightSide ? Vars.TelekillDistanceOffset : -Vars.TelekillDistanceOffset;
        Vector3 safePos = enemyPos + (right * finalSideOffset);

        if (Vars.TelekillBehind) {
            safePos -= forward * Vars.TelekillBehindDistance;
        }

        safePos.y = enemyPos.y + Vars.HeightTELKILLV;

        // Teleport call
        Transform_INTERNAL_SetPosition(localTF, Vvector3(safePos.x, safePos.y, safePos.z));

        // Stop Action mora delay
        if (Vars.TelekillTimer >= Vars.TelekillDelay) {
            Vars.Telekill = false;
            Vars.TelekillTimer = 0.0f;

            // Stop Fly otomatik
            if (Vars.TelekillWithFly) {
                Vars.fly = false;
            }
        }
    }
} else {
    Vars.TelekillTimer = 0.0f;
    // Security: Stop fly ila tfat Telekill manuel
    if (Vars.TelekillWithFly && Vars.fly && !Vars.Telekill) {
        Vars.fly = false;
    }
}


    
    for (int u = 0; u < players->getSize(); u++) {
                void *closestEnemy = players->getItems()[u];
                if (!closestEnemy ||  !game_sdk->Component_GetTransform(closestEnemy) 
                ||    closestEnemy == local_player 
                 ||   !game_sdk->get_MaxHP(closestEnemy) 
                //||   game_sdk->get_IsDieing(closestEnemy)  
                 //||    !game_sdk->get_isVisible(closestEnemy)
 ||
   game_sdk->GetHp(closestEnemy) <= 0
||    game_sdk->get_isLocalTeam(closestEnemy) ) {
                    continue;
                }
                numberOfPlayersAround++;
    
                Vector3 pos = getPosition(closestEnemy);
                Vector3 pos2 = getPosition(local_player);
                float distance = Vector3::Distance(pos, pos2);
                if (distance > 200.0f)
                    continue;
    
                bool isEnemyDead = game_sdk->get_IsDieing(closestEnemy);
                bool isEnemyVisible = tanghinh::isVisible(closestEnemy);
    
                bool w2sc;
                ImVec2 top_pos = Camera$$WorldToScreen::Regular(pos + Vector3(0, 1.6, 0));
                ImVec2 bot_pos = Camera$$WorldToScreen::Regular(pos);
                ImVec2 pos_3 = Camera$$WorldToScreen::Checker(pos, w2sc);
                auto pmtXtop = top_pos.x;
                auto pmtXbottom = bot_pos.x;
                if (top_pos.x > bot_pos.x) {
                    pmtXtop = bot_pos.x;
                    pmtXbottom = top_pos.x;
                }
                Camera$$WorldToScreen::Checker(pos + Vector3(0, 0.75f, 0), w2sc);
                float calculatedPosition = fabs((top_pos.y - bot_pos.y) * (0.0092f / 0.019f) / 2);
    
                ImRect rect(
                    ImVec2(pmtXtop - calculatedPosition, top_pos.y),
                    ImVec2(pmtXbottom + calculatedPosition, bot_pos.y));
                const auto &viewpos = game_sdk->get_position(game_sdk->Component_GetTransform(game_sdk->get_camera()));
    
                if (w2sc) {
                    if (Vars.lines) {
                        DrawLine(draw_list, ImVec2(ImGui::GetIO().DisplaySize.x / 2, 15), ImVec2(rect.GetCenter().x, rect.Min.y), 1.0f, isEnemyDead, isEnemyVisible);
                    }
    
                    if (Vars.Box) {
                        DrawLine(draw_list, rect.Min, ImVec2(rect.Max.x, rect.Min.y), 1.0f, isEnemyDead, isEnemyVisible);
                        DrawLine(draw_list, ImVec2(rect.Max.x, rect.Min.y), rect.Max, 1.0f, isEnemyDead, isEnemyVisible);
                        DrawLine(draw_list, rect.Max, ImVec2(rect.Min.x, rect.Max.y), 1.0f, isEnemyDead, isEnemyVisible);
                        DrawLine(draw_list, ImVec2(rect.Min.x, rect.Max.y), rect.Min, 1.0f, isEnemyDead, isEnemyVisible);
    
                        if (Vars.Outline) {
                            draw_list->AddRect(rect.Min - ImVec2(1, 1), rect.Max + ImVec2(1, 1), ImColor(0, 0, 0), 0.70, 0, 1);
                            draw_list->AddRect(rect.Min + ImVec2(1, 1), rect.Max - ImVec2(1, 1), ImColor(0, 0, 0), 0.70, 0, 1);
                        }
                    }
    
                   if (Vars.Health) {
    auto health = game_sdk->GetHp(closestEnemy);
    auto maxhealth = game_sdk->get_MaxHP(closestEnemy);
    
    // 1. حساب نسبة الصحة
    float health_multiplier = (float)health / (float)maxhealth;
    if (health_multiplier < 0.0f) health_multiplier = 0.0f;
    if (health_multiplier > 1.0f) health_multiplier = 1.0f;
    
    // 2. رسم الـ Health Bar العادي
    float health_bar_pos = rect.Min.x - 4;
    DrawHealthBar(draw_list, ImVec2(health_bar_pos, rect.Min.y - 1), ImVec2(health_bar_pos, rect.Max.y), health_multiplier, 3.0f, isEnemyDead);

    // 🎯 3. إضافة الرقم الدقيق للـ HP
    std::string hp_str = fmt::format(oxorany("{}"), static_cast<int>(health));
    
    // حساب حجم النص
    ImVec2 hp_size = pixel_smol->CalcTextSizeA(10, FLT_MAX, 0.0f, hp_str.c_str());
    
    // تحديد موقع الرقم (فوق الـ Health Bar مباشرة على اليسار)
    ImVec2 hp_pos = {
        health_bar_pos - (hp_size.x / 2.0f) - 1.0f,
        rect.Min.y - hp_size.y - 2.0f
    };

    // تغيير لون الرقم على حساب الصحة (أخضر -> أصفر -> أحمر)
    ImColor hp_color;
    if (isEnemyDead || health <= 0) {
        hp_color = ImColor(255, 0, 0, 255); // أحمر فاش كيموت
    } else if (health_multiplier > 0.6f) {
        hp_color = ImColor(0, 255, 0, 255); // أخضر (صحة ممتازة)
    } else if (health_multiplier > 0.3f) {
        hp_color = ImColor(255, 255, 0, 255); // أصفر (صحة متوسطة)
    } else {
        hp_color = ImColor(255, 0, 0, 255); // أحمر (صحة ضعيفة)
    }

    // رسم رقم الـ HP
    AddText(pixel_smol, 10, false, true, hp_pos, hp_color, hp_str.c_str());
}


    
                    if (Vars.Name) {
                        auto pname = game_sdk->name(closestEnemy);
                        std::string names = "null";
                        if (pname)
                            names = pname->toCPPString();
                        std::transform(names.begin(), names.end(), names.begin(), ::tolower);
                        std::string name = names;
                        ImVec2 text_size = verdana_smol->CalcTextSizeA(8, FLT_MAX, 0, names.c_str());
                        ImVec2 name_pos = {
                            rect.Min.x + (rect.GetWidth() / 2) - text_size.x / 2,
                            rect.Min.y - 2 - text_size.y};
                        AddText(verdana_smol, 8, false, Vars.Outline, name_pos, ImColor(255, 255, 255), name);
                    }
    
                    // 1. Size kbir kif bghiti
int font_size = 14; 

if (Vars.Distance) {
    std::string distancestr = fmt::format(oxorany("{}M"), static_cast<int>(distance));
    
    // N7sbo kobr dyal l-text
    ImVec2 text_size = pixel_smol->CalcTextSizeA(font_size, FLT_MAX, 0.0f, distancestr.c_str());
    
    // Blast l-ydin f-limen (jiht l-wasset dyal l-box verticalement)
    float base_x = rect.Max.x + 15; 
    float base_y = rect.Min.y + ((rect.Max.y - rect.Min.y) / 2); 

    // 2. Prevent Overlap bla 'enemy_index':
    // Gha nakhdo l-Y position dyal l-3ado w ndiro liha Modulo (%) bach nfrqo l-ar9am
    // Had l-3fsa katkhli koul 3ado yakhod blasto 3la 7ssab fin wa9ef f-l-ecran
    int screen_offset = static_cast<int>(base_y) % 4; 
    
    ImVec2 distance_pos = {
        base_x + (screen_offset * (text_size.x + 8)), // text tay-b3ad 3la khouh horizontalement
        base_y + (screen_offset * 12)                 // text tay-b3ad chwya l-ta7t
    };

    // 3. L-kht mên l-3ado (Ydih) 7tal l-massafa dyalo
    ImVec2 line_start = { rect.Max.x + 2, base_y };
    ImVec2 line_end = { distance_pos.x - 4, distance_pos.y + (text_size.y / 2) };
    
    // Rsm l-kht (lawn abyed transparent chwya)
    ImGui::GetForegroundDrawList()->AddLine(line_start, line_end, ImColor(255, 255, 255, 160), 1.0f);

    // 4. Rsm l-massafa l-kbira
    AddText(pixel_smol, font_size, false, true, distance_pos, ImColor(255, 255, 255), distancestr.c_str());
}

    
                    if (Vars.skeleton) {
                        DrawSkeleton(closestEnemy, draw_list);
                    }
                }
    
                if (Vars.OOF) {
                    if ((pos_3.x < 0 || pos_3.x > disp.width) || (pos_3.y < 0 || pos_3.y > disp.height) || !w2sc) {
                        constexpr int maxpixels = 150;
                        int pixels = maxpixels;
                        if (w2sc) {
                            if (pos_3.x < 0)
                                pixels = clamp((int)-pos_3.x, 0, (int)maxpixels);
                            if (pos_3.y < 0)
                                pixels = clamp((int)-pos_3.y, 0, (int)maxpixels);
    
                            if (pos_3.x > disp.width)
                                pixels = clamp((int)pos_3.x - (int)disp.width, 0, (int)maxpixels);
                            if (pos_3.y > disp.height)
                                pixels = clamp((int)pos_3.y - (int)disp.height, 0, (int)maxpixels);
                        }
    
                        float opacity = (float)pixels / (float)maxpixels;
    
                        float size = 3.5f;
                        Vector3 viewdir = game_sdk->GetForward(game_sdk->Component_GetTransform(game_sdk->get_camera()));
                        Vector3 targetdir = Vector3::Normalized(pos - viewpos);
    
                        float viewangle = atan2(viewdir.z, viewdir.x) * Rad2Deg;
                        float targetangle = atan2(targetdir.z, targetdir.x) * Rad2Deg;
    
                        if (viewangle < 0)
                            viewangle += 360;
                        if (targetangle < 0)
                            targetangle += 360;
    
                        float angle = targetangle - viewangle;
    
                        while (angle < 0)
                            angle += 360;
                        while (angle > 360)
                            angle -= 360;
    
                        angle = 360 - angle;
                        angle -= 90;
                        OtFovV1(ImGui::GetIO().DisplaySize.x / 2, ImGui::GetIO().DisplaySize.y / 2, 90 + distance * 2,
                                angle - size,
                                angle + size,
                                ImColor(1.f, 1.f, 1.f, 1.f * opacity), 1);
                    }
                }
            }
    
/*

// --- [ 2. SMART TIMER LOGIC: BASED ON ENEMY COUNT ] ---
if (Vars.AutoTelekill) {
    void* match = game_sdk->Curent_Match();
    void* local_player = game_sdk->GetLocalPlayer(match);

    // Check ila knti mti (hp <= 0) awla local_player makaynach
    if (!local_player || game_sdk->GetHp(local_player) <= 0) {
        Vars.RunTimerMenu = 0.0f;
        Vars.AutoKilledThisRound = false;
        Vars.Telekill = false;

        // N-resetiw l-static variable bach maydirch jump fl-waqt f r-round jdid
        static auto lastTime = std::chrono::steady_clock::now();
        lastTime = std::chrono::steady_clock::now();
    } 
    else {
        static auto lastTime = std::chrono::steady_clock::now();

        // Ila knti 3ayesh، w l-3adad kbar mn 0
        if (numberOfPlayersAround >= 1) {
            auto currentTime = std::chrono::steady_clock::now();
            std::chrono::duration<float> diff = currentTime - lastTime;
            lastTime = currentTime;

            Vars.RunTimerMenu += diff.count();

            // N-limitew l-waqt mayfoutch l-hadd l-mouhtaj bzaf (Max Limit)
            float maxTime = Vars.RondOnTime - Vars.VitssRond;
            if (Vars.RunTimerMenu >= maxTime) {
                Vars.RunTimerMenu = maxTime;

                if (!Vars.AutoKilledThisRound) {
                    Vars.Telekill = true;
                    Vars.AutoKilledThisRound = true;
                }
            }
        }
        // Ila kan l-3adad 0 (f lobby awla m-3din l-a3da2)
        else if (numberOfPlayersAround == 0) {
            Vars.RunTimerMenu = 0.0f;
            Vars.AutoKilledThisRound = false;
            Vars.Telekill = false;
            
            // N-resetiw l-waqt 7ta hwa
            lastTime = std::chrono::steady_clock::now(); 
        }
    }
}    
*/
/*
// --- [ 2. SMART TIMER LOGIC: BASED ON ENEMY COUNT (CHRONO VERSION) ] ---
if (Vars.AutoTelekill) {
    // Determine target count: Index 0=1, 1=2, 2=3, 3=4
    int requiredCount = Vars.SelectedMatchMode + 1;
    
    // Static variable bach n-gardiw l-waqt dyal l-frame li fatet
    static auto lastTeleTime = std::chrono::steady_clock::now();

    if (numberOfPlayersAround == requiredCount) {
        auto currentTeleTime = std::chrono::steady_clock::now();
        std::chrono::duration<float> teleDiff = currentTeleTime - lastTeleTime;
        lastTeleTime = currentTeleTime;

        // Start counting using Chrono instead of DeltaTime
        Vars.RunTimerMenu += teleDiff.count();

        if (Vars.RunTimerMenu >= Vars.RondOnTime - Vars.VitssRond && !Vars.AutoKilledThisRound) {
            Vars.Telekill = true;
            Vars.AutoKilledThisRound = true;
        }
    }
    else {
        // RULE: If count drops (Spectator or Enemy died) -> RESET TO 0
        Vars.RunTimerMenu = 0.0f;
        Vars.AutoKilledThisRound = false;
        
        // Resetiw l-waqt hna bach may-ndirch jump mli y-rj3 l-count exact
        lastTeleTime = std::chrono::steady_clock::now();

        // Reset l-Telekill otomatik ila tbeddel l-count
        if (Vars.Telekill) {
            Vars.Telekill = false;
        }
    }
}

*/           
    


/*
// --- [ 3. SMART TIMER LOGIC: AUTO CROSS PATROL ] ---
if (Vars.AutoCrossPatrol) {
    int requiredCount = Vars.SelectedMatchMode + 1;
    
    // Static variable باش نحسبو الوقت بالظبط (Real Time)
    static auto lastPatrolTime = std::chrono::steady_clock::now();

    if (numberOfPlayersAround == requiredCount) {
        auto currentPatrolTime = std::chrono::steady_clock::now();
        std::chrono::duration<float> patrolDiff = currentPatrolTime - lastPatrolTime;
        lastPatrolTime = currentPatrolTime;

        Vars.RunTimerPatrol += patrolDiff.count();

        if (Vars.RunTimerPatrol >= Vars.PatrolOnMap - Vars.VitesPatrol && !Vars.AutoPatrolDone) {
            Vars.EnableCrossPatrol = true;
            Vars.AutoPatrolDone = true;
        }
    }
    else {
        Vars.RunTimerPatrol = 0.0f;
        Vars.AutoPatrolDone = false;
        
        // Reset الوقت فـ اللحظة اللي ماباقيش فيها العدد المطلوب
        lastPatrolTime = std::chrono::steady_clock::now();

        // Reset الـ Cross Patrol أوتوماتيكياً
        if (Vars.EnableCrossPatrol) {
            Vars.EnableCrossPatrol = false;
            ResetCrossPatrol();
        }
    }
}
   */ 


/*


// --- [ 2. SMART TIMER LOGIC: BASED ON ENEMY COUNT ] ---
if (Vars.AutoTelekill) {
   void* match = game_sdk->Curent_Match();
    void* local_player = game_sdk->GetLocalPlayer(match);


    // Check ila knti mti (hp <= 0) awla local_player makaynach
    if (!local_player || game_sdk->GetHp(local_player) <= 0) {
        // Hna l-code ghadi y-tssffar bsbab ennak mti wla ma-kaynch
        Vars.RunTimerMenu = 0.0f;
        Vars.AutoKilledThisRound = false;
    } 
    else {
        // N'tkhdmou b static variable bach n-7sbo l-waqt b d-dabt (Real Time)
        static auto lastTime = std::chrono::steady_clock::now();
        
        // Ila knti 3ayesh, w l-3adad kbar mn 0
        if (numberOfPlayersAround >= 1) {
            auto currentTime = std::chrono::steady_clock::now();
            std::chrono::duration<float> diff = currentTime - lastTime;
            lastTime = currentTime;
            
            // N-zido l-waqt l-7a9iqi
            Vars.RunTimerMenu += diff.count();

            if (Vars.RunTimerMenu >= Vars.RondOnTime - Vars.VitssRond && !Vars.AutoKilledThisRound) {
                Vars.Telekill = true;
                Vars.AutoKilledThisRound = true;
            }
        }
        // Ila kan l-3adad 0, 7itash l-a3da2 m-3din wla ma-kayninch
        else if (numberOfPlayersAround == 0) {
            Vars.RunTimerMenu = 0.0f;
            Vars.AutoKilledThisRound = false;
            // N-resetiw l-waqt 7ta hwa
            lastTime = std::chrono::steady_clock::now(); 
        }
    }
}



*/

if (Vars.AutoTelekill) {
    // ✅ Hna kat7akem f target dyalek
    float targetTime = Vars.PrepareZoneTarget - Vars.VitssRond;
    if (targetTime < 0.01f) targetTime = 0.01f;

    if (Vars.RunTimerMenu >= targetTime && !Vars.AutoKilledThisRound) {
        Vars.Telekill = true;
        Vars.AutoKilledThisRound = true;
    }
}


if (Vars.AutoUnderground) {

float targetTime = Vars.PrepareZoneTarget - Vars.VitesUnderground;
    if (targetTime < 0.01f) targetTime = 0.01f;

    if (Vars.RunTimerMenu >= targetTime && !Vars.AutoKilledThisRound) {
        Vars.TeleportMark = true;
        Vars.AutoKilledThisRound = true;
    }



}


/*


// --- [ 3. SMART TIMER LOGIC: AUTO MAP ] ---
if (Vars.AutoMap) {
    void* match = game_sdk->Curent_Match();
    void* local_player = game_sdk->GetLocalPlayer(match);

    // Check ila knti mti (hp <= 0) awla local_player makaynach
    if (!local_player || game_sdk->GetHp(local_player) <= 0) {
        Vars.RunTimerMap = 0.0f;
        Vars.AutoMapDone = false;
        
        if (Vars.Map) {
            Vars.Map = false;
        }
    } 
    else {
        static auto lastMapTime = std::chrono::steady_clock::now();
        int requiredCount = Vars.SelectedMatchMode + 1;

        if (numberOfPlayersAround == requiredCount) {
            auto currentMapTime = std::chrono::steady_clock::now();
            std::chrono::duration<float> mapDiff = currentMapTime - lastMapTime;
            lastMapTime = currentMapTime;

            Vars.RunTimerMap += mapDiff.count();

            // T-9der t-beddel 20.0f hna b ay raqm akhor bghiti
            if (Vars.RunTimerMap >= Vars.RondOnMap - Vars.VitesFly && !Vars.AutoMapDone) {
                Vars.Map = true;
                Vars.AutoMapDone = true;
            }
        }
        else if (numberOfPlayersAround == 0) {
            Vars.RunTimerMap = 0.0f;
            Vars.AutoMapDone = false;

            // Reset l-Map otomatik ila knti spectator
            if (Vars.Map) {
                Vars.Map = false;
            }

            // N-resetiw l-waqt 7ta hwa
            lastMapTime = std::chrono::steady_clock::now();
        }
    }
}

*/


/*
// --- [ SMART TIMER LOGIC: AUTO TLY ] ---
if (Vars.AutoTLY) {
    int requiredCount = Vars.SelectedMatchMode + 1; // 1: Solo, 2: Duo, 4: Squad
    
    // N-stamlou static variable bach n-7sbo l-waqt b d-dabt (Real Time)
    static auto lastTLYAutoTime = std::chrono::steady_clock::now();

    if (numberOfPlayersAround >= requiredCount) {
        auto currentTLYTime = std::chrono::steady_clock::now();
        std::chrono::duration<float> tlyDiff = currentTLYTime - lastTLYAutoTime;
        lastTLYAutoTime = currentTLYTime;

        Vars.RunTimerTLY += tlyDiff.count();

        if (Vars.RunTimerTLY >= Vars.TLYOnMap - Vars.VitesTLY && !Vars.AutoTLYDone) {
            Vars.EnableTLY = true;
            Vars.AutoTLYDone = true;
        }
    }
    else {
        Vars.RunTimerTLY = 0.0f;
        Vars.AutoTLYDone = false;
        
        // N-resetiw l-waqt 7ta hwa f l-moment li mkaynch l'3adad l-mouhtaj
        lastTLYAutoTime = std::chrono::steady_clock::now();

        // Reset TLY otomatik
        if (Vars.EnableTLY) {
            Vars.EnableTLY = false;
            ResetTLY();
        }
    }
}

*/

// --- [ 3. SMART TIMER LOGIC: AUTO MAP ] ---
if (Vars.AutoMap) {
    int requiredCount = Vars.SelectedMatchMode + 1;
    
    // N-stamlou static variable bach n-7sbo l-waqt b d-dabt (Real Time)
    static auto lastMapTime = std::chrono::steady_clock::now();

    if (numberOfPlayersAround == requiredCount) {
        auto currentMapTime = std::chrono::steady_clock::now();
        std::chrono::duration<float> mapDiff = currentMapTime - lastMapTime;
        lastMapTime = currentMapTime;

        Vars.RunTimerMap += mapDiff.count();

        // T-9der t-beddel 20.0f hna b ay raqm akhor bghiti
        if (Vars.RunTimerMap >= Vars.RondOnMap - Vars.VitesFly && !Vars.AutoMapDone) {
            Vars.HammerAttack = true;
            Vars.AutoMapDone = true;
        }
    }
    else {
        Vars.RunTimerMap = 0.0f;
        Vars.AutoMapDone = false;
        
        // N-resetiw l-waqt 7ta hwa f l-moment li mkaynch l'3adad l-mouhtaj
        lastMapTime = std::chrono::steady_clock::now();

        // Reset l-Map otomatik ila knti spectator
        if (Vars.HammerAttack) {
            Vars.HammerAttack = false;
        }
    }
}
/* khdma 

if (Vars.AutoUnderground) {
    int requiredCount = Vars.SelectedMatchMode + 1;
    
    // N-stamlou static variable bach n-7sbo l-waqt b d-dabt l Underground
    static auto lastUndergroundTime = std::chrono::steady_clock::now();

    if (numberOfPlayersAround == requiredCount) {
        auto currentUndergroundTime = std::chrono::steady_clock::now();
        std::chrono::duration<float> undergroundDiff = currentUndergroundTime - lastUndergroundTime;
        lastUndergroundTime = currentUndergroundTime;

        Vars.RunTimerUnderground += undergroundDiff.count();

        // Check dial l-waqt m3a l-Vites dyal Underground
        if (Vars.RunTimerUnderground >= Vars.RondOnUnderground - Vars.VitesUnderground && !Vars.AutoUndergroundDone) {
            Vars.TeleportMark = true;
            Vars.AutoUndergroundDone = true;
        }
    }
    else {
        // Reset kolchi ila tbeddel l'3adad dyal players
        Vars.RunTimerUnderground = 0.0f;
        Vars.AutoUndergroundDone = false;
        
        lastUndergroundTime = std::chrono::steady_clock::now();

        // Stop Underground otomatik ila knti spectator aw khrjti mn l-condition
        if (Vars.TeleportMark) {
            Vars.TeleportMark = false;
        }
    }
}
*/

    
            if (Vars.counts) {
        ImDrawList *draw_list = ImGui::GetBackgroundDrawList();
    
        // النص المصحح مع الحرف الناقص
        std::string countText = "ENEMY COUNT : " + std::to_string(numberOfPlayersAround);
    
        // حجم صغير (14.0f) باش مياخدش مساحة فـ الـ Screen
        float fontSize = 16.0f;
    
        // استعمال pixel_smol باش يجي الستيل ديال الكاروات صغار
        ImVec2 textSize = pixel_smol->CalcTextSizeA(fontSize, FLT_MAX, 0, countText.c_str());
    
        // الموقع: الوسط الفوق (هبطناه بـ 15 بيكسل)
        ImVec2 textPos = ImVec2(
            (ImGui::GetIO().DisplaySize.x / 2.0f) - (textSize.x / 2.0f),
            30.0f
        );
    
        // Outline خفيف بالكحل (غير 1 بيكسل) باش يبان الرمادي واضح
        draw_list->AddText(pixel_smol, fontSize, textPos + ImVec2(1, 1), ImColor(0, 0, 0, 200), countText.c_str());
    
        // النص الأساسي باللون الرمادي (Grey) الهادئ
        draw_list->AddText(pixel_smol, fontSize, textPos, ImColor(180, 180, 180, 255), countText.c_str());
    }
    
        } catch (...) {
            return;
        }
    
    
    
    }
    
    
void aimbot() {
    if (Expiry_IsExpired()) return;
    ImVec2 center = ImVec2(ImGui::GetIO().DisplaySize.x / 2, ImGui::GetIO().DisplaySize.y / 2);
    if (!Vars.Aimbot)
        return;
    ImDrawList *draw_list = ImGui::GetBackgroundDrawList();
    if (!draw_list)
        return;
    void *Match = game_sdk->Curent_Match();
    if (!Match)
        return;

    if (Vars.Aimbot && Vars.isAimFov) {
        if (Vars.fovaimglow)
            drawcircleglow(draw_list, center, Vars.AimFov, ImColor(1.0f, 1.0f, 1.0f, 1.0f), 999, 1, 12);
        else
            draw_list->AddCircle(center, Vars.AimFov, ImColor(1.0f, 1.0f, 1.0f, 1.0f), 100);
    }

    void *LocalPlayer = game_sdk->GetLocalPlayer(Match);
    if (!LocalPlayer || !game_sdk->Component_GetTransform(LocalPlayer))
        return;

    void *playertarget = GetClosestEnemy();
    if (!playertarget)
        return;

    ImVec2 EnemyLocation = Camera$$WorldToScreen::Regular(GetHitboxPosition(playertarget, Vars.AimHitbox));
    ImColor aimbotColor = ImColor(255, 255, 255);

    ProcessAimbot();

}

void draw_copyright_permanent()
{
    ImDrawList* draw_list = ImGui::GetBackgroundDrawList();
    ImVec2 displaySize = ImGui::GetIO().DisplaySize;

    // 1. النص اللي بغيتي
    std::string copyrightText = "RIOS BY CHAMALY OB66";
    float fontSize = 18.0f; // حجم معتبر ومهيب

    // 2. حساب الموقع (ديما الوسط)
    // غنخليوه يهبط بـ 55 بيكسل من الفوق باش يلا شعلتي Enemy Count يجي تحتو نيشان
    ImVec2 textSize = verdana_smol->calc_size(fontSize, copyrightText);
    ImVec2 textPos = ImVec2((displaySize.x - textSize.x) * 0.5f, 55.0f);

    // 3. منطق الألوان (Fade بين الزرق الغامق و Bleu Ciel)
    static float color_timer = 0.0f;
    color_timer += ImGui::GetIO().DeltaTime * 0.5f; // سرعة التغير
    if (color_timer > 1.0f) color_timer = 0.0f;

    // هاد المعادلة كتدير "Lerp" بين جوج ألوان زرقين باش يعطي داك الـ Effect المهيب
    ImVec4 darkBlue = ImVec4(0.0f, 0.0f, 0.5f, 1.0f);   // زرق مغموق
    ImVec4 lightBlue = ImVec4(0.0f, 0.8f, 1.0f, 1.0f);  // Bleu Ciel

    float t = (sinf(color_timer * 6.28f) + 1.0f) * 0.5f; // حركة انسيابية
    ImColor animatedColor = ImColor(
        darkBlue.x + t * (lightBlue.x - darkBlue.x),
        darkBlue.y + t * (lightBlue.y - darkBlue.y),
        darkBlue.z + t * (lightBlue.z - darkBlue.z),
        1.0f
    );

    // 4. رسم الـ Outline بالكحل (ضروري باش يبان اللون الزرق)
    AddText(verdana_smol, fontSize, false, false, textPos + ImVec2(1, 1), ImColor(0, 0, 0, 200), copyrightText);
    AddText(verdana_smol, fontSize, false, false, textPos + ImVec2(-1, -1), ImColor(0, 0, 0, 200), copyrightText);

    // 5. رسم النص الأساسي باللون المتموج
    AddText(verdana_smol, fontSize, false, false, textPos, animatedColor, copyrightText);
}



// ================================ AIM KILL SHAKO START ========================
// MOD RIOSS
// ======================================================================
// AIMKILL SEND / BODY KILL (port of AIMKILL-SEND.h -> iOS OB55)  
// All offsets from dump_ob55.cs (RVA==Offset==VA)
// ======================================================================

// ---- toggles driven by ImGui menu (ImGuiDrawView.mm) ----
bool AimkillSendEnabled = false;     // main AIMKILL SEND (switch 110)
bool SafeAimkillEnabled = false;     // Safe Aimkill mode
bool HitFlyOnKillEnabled = false;    // Hit Fly on Kill
bool AimkillBodyEnabled = false;     // BODY KILL (mode 1054)
bool BodySilentAimEnabled = false;   // body silent aim (mode 1056)
bool AimkillFiringEnabled = false;   // Aimkill firing (mode 1050)
bool AimkillBrutalEnabled = false;   // Brutal (mode 1053)
bool AimkillSendAutoSwitchEnabled = true; // auto weapon switch during send (1047)
bool AutoFire = false;
bool AimkillSendCoverPullEnabled = true;  // cover pull (1048)
bool Aimkill360Enabled = false;      // aimkill 360 (1055)
bool AimkillEnabled = false;         // Aimkill simple (V2 path)
bool hidedamage = false;             // hide damage (527)
bool NoBulletTracking = true;       // 889
bool fastswitch_enabled = true;

// ---- iOS OB55 field offsets (Player) ----
#define iOS_HeadTF_off      0x6A0   // GBKFHDFCPMD  protected ITransformNode
#define iOS_RootTF_off      0x6C8   // IIPBIDIBJDK  protected ITransformNode
#define iOS_PlayerAttrs_off 0x768   // IODLOCEJIOK  protected PlayerAttributes
#define iOS_FastSwitch_off  0x804   // HFGEOJNOEGD  private float
#define iOS_HitObjInfo_off  0xE50   // FDMIEDDNCEC  CGKJLKPMGDJ hitObjectInfo
#define iOS_NoReload_off    0x111   // ShootNoReload in PlayerAttributes

static std::chrono::steady_clock::time_point g_lastAimkillShotTime{};
static bool CanFireAimkillShot(int minIntervalMs = 40) {
    auto now = std::chrono::steady_clock::now();
    if (g_lastAimkillShotTime.time_since_epoch().count() == 0) {
        g_lastAimkillShotTime = now;
        return true;
    }
    long long elapsed = std::chrono::duration_cast<std::chrono::milliseconds>(now - g_lastAimkillShotTime).count();
    if (elapsed >= minIntervalMs) {
        g_lastAimkillShotTime = now;
        return true;
    }
    return false;
}

static bool startTimeSeeded = false;
static float iOS_UptimeMs() {
    auto now = std::chrono::steady_clock::now();
    return (float)std::chrono::duration_cast<std::chrono::milliseconds>(now.time_since_epoch()).count();
}
static void SeedAimkillRng() {
    if (startTimeSeeded) return;
    srand((unsigned int)iOS_UptimeMs());
    startTimeSeeded = true;
}

// original WeaponFire on OB55 = original of LHNJLFOINDO (0x5C23B54) = old_BLAGCMCGEJG1
static int (*original_WeaponFire)(void *weapon, HitObjectInfo *hitInfo) = nullptr;
static bool ResolveWeaponFireFn() {
    if (!original_WeaponFire)
        original_WeaponFire = old_BLAGCMCGEJG1;
    return original_WeaponFire != nullptr;
}

static inline Vector3 iOS_TransformPos(void *tf) {
    if (!tf) return Vector3::zero();
    return tanghinh::Transform_GetPosition(tf);
}

static void *iOS_GetPlayerHeadTF(void *player) {
    void *node = *(void **)((uint64_t)player + iOS_HeadTF_off);
    if (!node) return nullptr;
    return getItransform(node);
}
static void *iOS_GetPlayerRootTF(void *player) {
    void *node = *(void **)((uint64_t)player + iOS_RootTF_off);
    if (!node) return nullptr;
    return getItransform(node);
}

static inline bool iOS_IsPullTargetValid(void *enemy) {
    if (!enemy) return false;
    if (*(void **)((uintptr_t)enemy) == nullptr) return false;
    if (game_sdk->GetHp(enemy) <= 0) return false;
    if (game_sdk->get_IsDieing(enemy)) return false;
    if (!iOS_GetPlayerHeadTF(enemy)) return false;
    if (!game_sdk->Component_GetTransform(enemy)) return false;
    return true;
}

static bool iOS_isVisible(void *player) {
    return tanghinh::isVisible(player);
}

static Vector3 iOS_WorldToScreenPoint(Vector3 worldPos) {
    Vector3 out = Vector3::zero();
    void *cam = game_sdk->get_camera();
    if (!cam) return out;
    Vector3 vp = game_sdk->WorldToViewpoint(cam, worldPos, 2);
    float sw = ImGui::GetIO().DisplaySize.x;
    float sh = ImGui::GetIO().DisplaySize.y;
    out.x = sw * vp.x;
    out.y = sh - vp.y * sh;
    out.z = vp.z;
    return out;
}

static std::vector<void*> iOS_GetEntities() {
    std::vector<void*> out;
    void *match = game_sdk->Curent_Match();
    if (!match) return out;
    auto players = ((monoList<void **> * (*)(void *))getRealOffset(
        (uintptr_t)(uint64_t)0x5E8B3DC
    ))(match);
    if (!players || !players->getItems()) return out;
    int size = players->getSize();
    if (size <= 0 || size > 500) return out;
    for (int i = 0; i < size; i++) {
        void *p = players->getItems()[i];
        if (p) out.push_back(p);
    }
    return out;
}

// GetBodyPosition / GetBodyCollider (BODY KILL)
static Vector3 iOS_GetBodyPosition(void *player) {
    if (!player) return Vector3::zero();
    void *headTF = iOS_GetPlayerHeadTF(player);
    if (!headTF) return Vector3::zero();
    Vector3 headPos = iOS_TransformPos(headTF);
    void *rootTF = iOS_GetPlayerRootTF(player);
    if (rootTF) {
        Vector3 rootPos = iOS_TransformPos(rootTF);
        return rootPos + (headPos - rootPos) * 0.55f;
    }
    headPos.y -= 0.50f;
    return headPos;
}

static void* iOS_GetBodyCollider(void* player, void* headCollider) {
    if (!player) return nullptr;
    // iOS OB55: get_LockedAimingCollider not resolved in dumps -> fallback to headCollider
    return headCollider;
}

// Pull ennemie + restore (position movie)
static bool SilentSafePull(void *enemy, bool apply = true) {
    if (!iOS_IsPullTargetValid(enemy)) return false;
    if (iOS_isVisible(enemy)) return true;

    void *enemyTF = game_sdk->Component_GetTransform(enemy);
    if (!enemyTF) return false;
    Vector3 enemyRoot = iOS_TransformPos(enemyTF);

    void *headTF = iOS_GetPlayerHeadTF(enemy);
    if (!headTF) return false;
    Vector3 enemyHead = iOS_TransformPos(headTF);
    Vector3 headOffset = enemyHead - enemyRoot;

    void *lp = Current_Local_Player();
    if (!lp) return false;

    Vector3 lpHead = GetHeadPosition(lp);

    // tiny offsets strictly limiting pull distance (anti-kick)
    static const float zForward[] = {0.8f, 1.2f, -0.8f, -1.2f};
    static const float xSide[] = {-0.5f, -0.8f, 0.5f, 0.8f};

    auto tryPull = [&](float dx, float dy, float dz) -> bool {
        if (!iOS_IsPullTargetValid(enemy)) return false;
        Vector3 newRoot = enemyRoot + Vector3(dx, dy, dz);
        Vector3 newHead = newRoot + headOffset;
        void *hitObj = nullptr;
        if (tanghinh::Physics_Raycast(lpHead, newHead, 12, &hitObj))
            return false;
        if (apply) {
            void *tf = game_sdk->Component_GetTransform(enemy);
            if (!tf) return false;
            tanghinh::Transform_SetPosition(tf, newRoot);
        }
        return true;
    };
    for (float z : zForward) if (tryPull(0, 0, z)) return true;
    for (float x : xSide) if (tryPull(x, 0, 0)) return true;
    for (float z : zForward) for (float x : xSide) if (tryPull(x, 0, z)) return true;
    return false;
}

static bool SilentGhostPullV2(void *enemy, bool apply = true) {
    if (!iOS_IsPullTargetValid(enemy)) return false;
    if (iOS_isVisible(enemy)) return true;

    void *enemyTF = game_sdk->Component_GetTransform(enemy);
    if (!enemyTF) return false;
    Vector3 enemyRoot = iOS_TransformPos(enemyTF);

    void *headTF = iOS_GetPlayerHeadTF(enemy);
    if (!headTF) return false;
    Vector3 enemyHead = iOS_TransformPos(headTF);
    Vector3 headOffset = enemyHead - enemyRoot;

    void *lp = Current_Local_Player();
    if (!lp) return false;
    Vector3 lpHead = GetHeadPosition(lp);

    static const float zForward[] = {1.5f,3.0f,4.5f,-1.5f,-3.0f,-4.5f};
    static const float xSide[] = {-2.0f,-0.8f,0.8f,2.0f,-3.2f,3.2f};

    auto tryPull = [&](float dx, float dy, float dz) -> bool {
        if (!iOS_IsPullTargetValid(enemy)) return false;
        Vector3 newRoot = enemyRoot + Vector3(dx, dy, dz);
        Vector3 newHead = newRoot + headOffset;
        void *hitObj = nullptr;
        if (tanghinh::Physics_Raycast(lpHead, newHead, 12, &hitObj))
            return false;
        if (apply) {
            void *tf = game_sdk->Component_GetTransform(enemy);
            if (!tf) return false;
            tanghinh::Transform_SetPosition(tf, newRoot);
        }
        return true;
    };
    for (float z : zForward) if (tryPull(0,0,z)) return true;
    for (float x : xSide) if (tryPull(x,0,0)) return true;
    for (float z : zForward) for (float x : xSide) if (tryPull(x,0,z)) return true;
    for (int i=0;i<30;i++) { if (tryPull(0,-1.4f-0.015f*i,0)) return true; }
    return false;
}

static bool AimkillMethodPull(void* enemy, void** outTf, Vector3* outOriginal) {
    if (!enemy) return false;
    if (!iOS_IsPullTargetValid(enemy)) return false;
    void *tf = game_sdk->Component_GetTransform(enemy);
    if (!tf) return false;
    if (outTf) *outTf = tf;
    if (outOriginal) *outOriginal = iOS_TransformPos(tf);
    if (iOS_isVisible(enemy)) return false;
    if (AimkillSendCoverPullEnabled)
        return SilentSafePull(enemy, true);
    return SilentGhostPullV2(enemy, true);
}

static void AimkillMethodRestore(void* enemy, void* tf, const Vector3& original) {
    if (enemy && tf && iOS_IsPullTargetValid(enemy)) {
        tanghinh::Transform_SetPosition(tf, original);
    }
}

static int iOS_GetDamage(void* weapon) {
    // iOS OB55: no reliable weapon get_Damage (0x6CA355C is UGCWeaponRepItem, not weapon)
    // conservative fallback value
    return 30;
}

static float iOS_NowSeconds() {
    auto now = std::chrono::steady_clock::now();
    return std::chrono::duration_cast<std::chrono::milliseconds>(now.time_since_epoch()).count() / 1000.0f;
}

static bool iOS_InActiveMatch() {
    void *m = game_sdk->Curent_Match();
    void *lp = Current_Local_Player();
    return (m != nullptr && lp != nullptr);
}

// Android GKHECDLGAJA (hit validation -> triggers the real fire). On iOS OB55 this
// method is not in the dumps; the actual damage is delivered by original_WeaponFire,
// so we return truthy to let the flow continue exactly like the proven Android path.
static bool GKHECDLGAJA(void *pthis, void *a1) {
    (void)pthis; (void)a1;
    return true;
}

static bool iOS_isInsideFOV(int x, int y) {
    float circle_x = (float)(ImGui::GetIO().DisplaySize.x / 2.0);
    float circle_y = (float)(ImGui::GetIO().DisplaySize.y / 2.0);
    float rad = (Vars.AimFov > 0.0f) ? Vars.AimFov : 200.0f;
    return (x - circle_x) * (x - circle_x) + (y - circle_y) * (y - circle_y) <= rad * rad;
}

// Android fires-rate enhancer (fastfiremax / fireScaleHack). On iOS the kill uses the
// direct original WeaponFire path, so this is a harmless no-op kept for parity.
static void FastFireMaxTimer() {
}

// Android resyncs the weapon through RUDP channel 2 after a kill (class fields of
// message 108 not resolved on iOS OB55). Kept safe: no-op unless offsets resolved.
static void Syns_SwapWeapon_Impl(void *LocalPlayer, void *WeaponOnHand) {
    (void)LocalPlayer; (void)WeaponOnHand;
}

static void ForceNoReload(void* player) {
    void *attrs = *(void **)((uint64_t)player + iOS_PlayerAttrs_off);
    if (attrs) *(bool *)((uintptr_t)attrs + iOS_NoReload_off) = true;
}

static void iOS_StartFiring(void* player, void* weapon) {
    if (!player || !weapon) return;
    void(*_StartFiring)(void*, void*) = (void(*)(void*, void*))getRealOffset(0x5F82510);
    _StartFiring(player, weapon);
}

static void iOS_StopFire(void* player, void* weapon) {
    if (!player || !weapon) return;
    void(*_StopFire)(void*, void*) = (void(*)(void*, void*))getRealOffset(0x5F8313C);
    _StopFire(player, weapon);
}

static void FillHitInfoDirectly(HitObjectInfo *h, void *targetCollider,
                                Vector3 hitPos, Vector3 localHead, Vector3 direction,
                                float dist, int baseDamage) {
    if (!h || !targetCollider) return;
    void *go = get_gameObject(targetCollider);
    if (!go) return;
    h->HitObject = go;
    h->HitCollider = targetCollider;
    h->HitLocation = hitPos;
    h->HitNormal = direction;
    h->RayDir = direction;
    h->StartPosition = localHead;
    h->OrigStartPosition = localHead;
    h->HitGroup = AimkillBodyEnabled ? 2 : 1;
    h->IgnoreHappens = false;
    h->Distance = dist;
    h->Damage = baseDamage;
}




// ---- StartAimKillSend (AIMKILL SEND / BODY KILL core) ----
static bool g_inAimkillSend = false;
void StartAimKillSend(void* ClosestEnemy) {
    if (!(AimkillSendEnabled || AimkillBodyEnabled || AimkillBrutalEnabled)) return;
    if (!Current_Local_Player()) return;
    if (!iOS_InActiveMatch()) return;
    if (g_inAimkillSend) return;
    g_inAimkillSend = true;

    void *localPlayer = Current_Local_Player();
    if (!localPlayer || game_sdk->get_IsDieing(localPlayer)) { g_inAimkillSend = false; return; }

    void *weaponOnHand = GetWeaponOnHand1(localPlayer);
    if (!weaponOnHand) { g_inAimkillSend = false; return; }

    auto players = iOS_GetEntities();
    if (players.empty()) { g_inAimkillSend = false; return; }
    Vector3 firePos = GetHeadPosition(localPlayer);

    ResolveWeaponFireFn();
    if (!original_WeaponFire) { g_inAimkillSend = false; return; }

    void *hitObjectInfo = *(void **)((uint64_t)localPlayer + iOS_HitObjInfo_off);
    if (!hitObjectInfo) { g_inAimkillSend = false; return; }

    std::vector<void*> targetsToProcess;
    if (ClosestEnemy && !game_sdk->get_IsDieing(ClosestEnemy) && game_sdk->GetHp(ClosestEnemy) > 0 && !game_sdk->get_isLocalTeam(ClosestEnemy) && isEnemyInRangeWeapon(localPlayer, ClosestEnemy, weaponOnHand)) {
        targetsToProcess.push_back(ClosestEnemy);
    }

    Vector3 v2Middle = Vector3((float)(ImGui::GetIO().DisplaySize.x / 2.0), (float)(ImGui::GetIO().DisplaySize.y / 2.0));
    std::vector<std::pair<float, void*>> crosshairCandidates;
    for (auto p : players) {
        if (!p || p == localPlayer || p == ClosestEnemy || game_sdk->get_IsDieing(p) || game_sdk->GetHp(p) <= 0 || game_sdk->get_isLocalTeam(p)) continue;
        if (!isEnemyInRangeWeapon(localPlayer, p, weaponOnHand)) continue;
        void *headTF = iOS_GetPlayerHeadTF(p);
        if (!headTF) continue;
        Vector3 headPos = iOS_TransformPos(headTF);
        Vector3 screenHead = iOS_WorldToScreenPoint(headPos);
        float score;
        if (screenHead.z >= 0.01f) {
            float dx = screenHead.x - v2Middle.x;
            float dy = screenHead.y - v2Middle.y;
            score = sqrtf(dx * dx + dy * dy);
        } else {
            score = 100000.0f + Vector3::Distance(firePos, headPos);
        }
        crosshairCandidates.push_back({score, p});
    }
    if (!crosshairCandidates.empty()) {
        std::sort(crosshairCandidates.begin(), crosshairCandidates.end(),
                  [](const std::pair<float, void*>& a, const std::pair<float, void*>& b) { return a.first < b.first; });
        for (auto& item : crosshairCandidates)
            targetsToProcess.push_back(item.second);
    }

    bool executed = false;
    for (auto target : targetsToProcess) {
        if (!target || target == localPlayer || game_sdk->get_IsDieing(target) || game_sdk->GetHp(target) <= 0 || game_sdk->get_isLocalTeam(target)) continue;
        if (!isEnemyInRangeWeapon(localPlayer, target, weaponOnHand)) continue;

        // 0.12s per-target cooldown (same as Android ReadyKill pattern)
        static void *s_lastTarget = nullptr;
        static float s_lastTime = 0.0f;
        float now = iOS_NowSeconds();
       if (target == s_lastTarget && (now - s_lastTime) < (Vars.AimkillSendDelay / 1000.0f)) continue;
        s_lastTarget = target;
        s_lastTime = now;

        void *enemyTf = nullptr;
        Vector3 originalPos = {0, 0, 0};
        bool wasPulled = AimkillMethodPull(target, &enemyTf, &originalPos);
        if (!iOS_isVisible(target) && !wasPulled) {
            if (wasPulled && enemyTf) AimkillMethodRestore(target, enemyTf, originalPos);
            continue;
        }

        void *headCollider = tanghinh::Player_GetHeadCollider(target);
        if (!headCollider) { if (wasPulled && enemyTf) AimkillMethodRestore(target, enemyTf, originalPos); continue; }
        void *targetCollider = AimkillBodyEnabled ? iOS_GetBodyCollider(target, headCollider) : headCollider;
        if (!targetCollider) { if (wasPulled && enemyTf) AimkillMethodRestore(target, enemyTf, originalPos); continue; }
        void *headGameObject = get_gameObject(targetCollider);
        if (!headGameObject) { if (wasPulled && enemyTf) AimkillMethodRestore(target, enemyTf, originalPos); continue; }

        Vector3 hitPos = AimkillBodyEnabled ? iOS_GetBodyPosition(target) : GetHeadPosition(target);
        float dx = hitPos.x - firePos.x;
        float dy = hitPos.y - firePos.y;
        float dz = hitPos.z - firePos.z;
        float dist = sqrtf(dx * dx + dy * dy + dz * dz);
        Vector3 direction = {0, 0, 0};
        if (dist > 0.0001f) {
            float inv = 1.0f / dist;
            direction.x = dx * inv; direction.y = dy * inv; direction.z = dz * inv;
        }

        ForceNoReload(localPlayer);

        if (!game_sdk->get_IsFiring(localPlayer))
            iOS_StartFiring(localPlayer, weaponOnHand);

        int lethalDamage = AimkillBodyEnabled ? 250 : 999;
        FillHitInfoDirectly((HitObjectInfo *)hitObjectInfo, targetCollider, hitPos, firePos, direction, dist, lethalDamage);
        GKHECDLGAJA(localPlayer, hitObjectInfo);

        if (original_WeaponFire) {
            original_WeaponFire(weaponOnHand, (HitObjectInfo *)hitObjectInfo);
        }

        iOS_StopFire(localPlayer, weaponOnHand);
        Syns_SwapWeapon_Impl(localPlayer, weaponOnHand);
        if (wasPulled && enemyTf) AimkillMethodRestore(target, enemyTf, originalPos);
        executed = true;
        if (executed) break;
    }

    g_inAimkillSend = false;
}

// ---- Safe Aimkill (throttled packets) ----
static const int kSafeMaxPacketsPerEnemy = 15;
static const int kSafeBurstPacketMax = 8;
long long kSafeMinPacketGapMs = (long long)Vars.AimkillSafeMinGap;
long long kSafeMaxPacketGapMs = (long long)Vars.AimkillSafeMaxGap;
static const long long kSafeBurstResetMs = 2000;

struct SafeAimkillTracker {
    void* trackedEnemy = nullptr;
    int packetsToEnemy = 0;
    int burstPackets = 0;
    long long nextRequiredGapMs = 200;
    std::chrono::steady_clock::time_point lastPacketAt{};
    std::chrono::steady_clock::time_point burstWindowStart{};
};
static SafeAimkillTracker g_safeAimkill;

static long long SafeAimkillNextGapMs() {
    SeedAimkillRng();
    long long span = kSafeMaxPacketGapMs - kSafeMinPacketGapMs;
    if (span < 0) span = 0;
    return kSafeMinPacketGapMs + (rand() % (int)(span + 1));
}

static bool SafeAimkillCanSendPacket(void* enemy) {
    if (!enemy) return false;
    auto now = std::chrono::steady_clock::now();
    if (g_safeAimkill.trackedEnemy != enemy) {
        g_safeAimkill.trackedEnemy = enemy;
        g_safeAimkill.packetsToEnemy = 0;
    }
    if (game_sdk->get_IsDieing(enemy) || game_sdk->GetHp(enemy) <= 0) {
        g_safeAimkill.trackedEnemy = nullptr;
        g_safeAimkill.packetsToEnemy = 0;
        return false;
    }
    if (g_safeAimkill.packetsToEnemy >= kSafeMaxPacketsPerEnemy) return false;
    if (g_safeAimkill.burstWindowStart.time_since_epoch().count() == 0) {
        g_safeAimkill.burstPackets = 0;
        g_safeAimkill.burstWindowStart = now;
    } else {
        long long burstAge = std::chrono::duration_cast<std::chrono::milliseconds>(now - g_safeAimkill.burstWindowStart).count();
        if (burstAge >= kSafeBurstResetMs) {
            g_safeAimkill.burstPackets = 0;
            g_safeAimkill.burstWindowStart = now;
        }
    }
    if (g_safeAimkill.burstPackets >= kSafeBurstPacketMax) return false;
    if (g_safeAimkill.lastPacketAt.time_since_epoch().count() != 0) {
        long long elapsed = std::chrono::duration_cast<std::chrono::milliseconds>(now - g_safeAimkill.lastPacketAt).count();
        if (elapsed < g_safeAimkill.nextRequiredGapMs) return false;
    }
    return true;
}

static void SafeAimkillRecordPacketSent() {
    auto now = std::chrono::steady_clock::now();
    if (g_safeAimkill.burstWindowStart.time_since_epoch().count() == 0) {
        g_safeAimkill.burstPackets = 0;
        g_safeAimkill.burstWindowStart = now;
    }
    g_safeAimkill.packetsToEnemy++;
    g_safeAimkill.burstPackets++;
    g_safeAimkill.lastPacketAt = now;
    g_safeAimkill.nextRequiredGapMs = SafeAimkillNextGapMs();
}

static bool g_inSafeAimkill = false;
void StartSafeAimkill(void* enemy) {
    if (!SafeAimkillEnabled) return;
    if (!enemy) return;
    if (game_sdk->get_IsDieing(enemy)) return;
    if (game_sdk->GetHp(enemy) <= 0) return;
    if (!iOS_InActiveMatch()) return;
    if (g_inSafeAimkill) return;
    g_inSafeAimkill = true;

    void *localPlayer = Current_Local_Player();
    if (!localPlayer || game_sdk->get_IsDieing(localPlayer)) { g_inSafeAimkill = false; return; }
    if (localPlayer == enemy) { g_inSafeAimkill = false; return; }

    void *weaponOnHand = GetWeaponOnHand1(localPlayer);
    if (!weaponOnHand) { g_inSafeAimkill = false; return; }

    ForceNoReload(localPlayer);

    void *enemyTf = nullptr;
    Vector3 originalPos = {0, 0, 0};
    bool wasPulled = false;
    if (!iOS_isVisible(enemy)) {
        wasPulled = AimkillMethodPull(enemy, &enemyTf, &originalPos);
        if (!wasPulled) { g_inSafeAimkill = false; return; }
    }

    void *headCollider = tanghinh::Player_GetHeadCollider(enemy);
    if (!headCollider) { if (wasPulled) AimkillMethodRestore(enemy, enemyTf, originalPos); g_inSafeAimkill = false; return; }

    void *hitObjectInfo = *(void **)((uint64_t)localPlayer + iOS_HitObjInfo_off);
    if (!hitObjectInfo) { if (wasPulled) AimkillMethodRestore(enemy, enemyTf, originalPos); g_inSafeAimkill = false; return; }

    if (!SafeAimkillCanSendPacket(enemy)) { if (wasPulled) AimkillMethodRestore(enemy, enemyTf, originalPos); g_inSafeAimkill = false; return; }

    Vector3 localHead = GetHeadPosition(localPlayer);
    Vector3 hitPos = AimkillBodyEnabled ? iOS_GetBodyPosition(enemy) : GetHeadPosition(enemy);
    float dx = hitPos.x - localHead.x;
    float dy = hitPos.y - localHead.y;
    float dz = hitPos.z - localHead.z;
    float dist = sqrtf(dx * dx + dy * dy + dz * dz);
    Vector3 direction = {0, 0, 0};
    if (dist > 0.0001f) {
        float inv = 1.0f / dist;
        direction.x = dx * inv; direction.y = dy * inv; direction.z = dz * inv;
    }
    int baseDamage = iOS_GetDamage(weaponOnHand);
    if (baseDamage <= 0) baseDamage = 30;
    int damageToSend = baseDamage * 2;
    if (damageToSend > 250) damageToSend = 250;

    ResolveWeaponFireFn();
    FillHitInfoDirectly((HitObjectInfo *)hitObjectInfo, headCollider, hitPos, localHead, direction, dist, damageToSend);
    GKHECDLGAJA(localPlayer, hitObjectInfo);
    FastFireMaxTimer();

    iOS_StartFiring(localPlayer, weaponOnHand);
    if (original_WeaponFire)
        original_WeaponFire(weaponOnHand, (HitObjectInfo *)hitObjectInfo);
    iOS_StopFire(localPlayer, weaponOnHand);
    FastFireMaxTimer();
    Syns_SwapWeapon_Impl(localPlayer, weaponOnHand);
    SafeAimkillRecordPacketSent();

    if (wasPulled) AimkillMethodRestore(enemy, enemyTf, originalPos);
    g_inSafeAimkill = false;
}

// ======================================================================
// HIDE DAMAGE (SHOW) + SILENT DAMAGE AUDIO
// port of Android KanishkCheat.cpp L7500-7809 -> iOS OB55
// All RVAs == Offsets == VAs from dump_ob55.cs
// ======================================================================

// ---- suppression state ----
static bool ShouldSuppressDamageVisual() { return hidedamage; }
static bool ShouldSuppressDamageFeedback() { return true; } // force-suppress "tun-tun" hit confirmation sounds

static std::chrono::steady_clock::time_point g_silentDamageAudioUntil{};
static void BeginSilentDamageAudio(int ms) {
    if (!ShouldSuppressDamageFeedback()) return;
    auto until = std::chrono::steady_clock::now() + std::chrono::milliseconds(ms);
    if (until > g_silentDamageAudioUntil) g_silentDamageAudioUntil = until;
}
static bool IsSilentDamageAudioActive() {
    if (g_inAimkillSend || g_inSafeAimkill || AimkillEnabled || SafeAimkillEnabled || AimkillSendEnabled || AimkillBodyEnabled || Aimkill360Enabled || hidedamage) return true;
    return std::chrono::steady_clock::now() < g_silentDamageAudioUntil;
}

#define SUPPRESS_VISUAL() if (ShouldSuppressDamageVisual()) return

// ---- damage text hooks ----
// UIHudNameController.ShowDamage @0x5105F64
void (*orig_ShowDamage)(void* thiz, int damage, void* colliderT, void* p, int shieldDamage, int weaponID, float delay);
void hook_ShowDamage(void* thiz, int damage, void* colliderT, void* p, int shieldDamage, int weaponID, float delay) {
    if (ShouldSuppressDamageVisual()) return;
    if (orig_ShowDamage) orig_ShowDamage(thiz, damage, colliderT, p, shieldDamage, weaponID, delay);
}


static bool g_UserHideDamage = false;
static bool g_LastHideState = false;

static void UpdateHideDamageState() {
    bool aimkillActive = (AimkillSendEnabled || AimkillEnabled || AimkillBrutalEnabled);
    
    bool shouldHide = aimkillActive || g_UserHideDamage;
    
    if (shouldHide != g_LastHideState) {
        hidedamage = shouldHide;
        g_LastHideState = shouldHide;
        
        if (shouldHide) {
            BeginSilentDamageAudio(3000);
        }
    }
}


// Player.get_ShowDamageNum @0x57EC464
bool (*orig_get_ShowDamageNum)(void* thiz);
bool hook_get_ShowDamageNum(void* thiz) {
    if (ShouldSuppressDamageVisual()) return false;
    return orig_get_ShowDamageNum ? orig_get_ShowDamageNum(thiz) : false;
}

// Player_TrainingHumanTarget.get_IsShowDamageInfo @0x64C36EC (base Player has none on iOS)
bool (*orig_get_IsShowDamageInfo)(void* thiz);
bool hook_get_IsShowDamageInfo(void* thiz) {
    if (ShouldSuppressDamageVisual()) return false;
    return orig_get_IsShowDamageInfo ? orig_get_IsShowDamageInfo(thiz) : false;
}
// Player_TrainingHumanTarget_Stand.get_IsShowDamageInfo override @0x64C8ECC
bool (*orig_get_IsShowDamageInfo_Stand)(void* thiz);
bool hook_get_IsShowDamageInfo_Stand(void* thiz) {
    if (ShouldSuppressDamageVisual()) return false;
    return orig_get_IsShowDamageInfo_Stand ? orig_get_IsShowDamageInfo_Stand(thiz) : false;
}

// ---- audio hooks ----
// Player.IsIgnorePlayerAudioComponent @0x5702220
bool (*orig_IsIgnorePlayerAudioComponent)(void* thiz);
bool hook_IsIgnorePlayerAudioComponent(void* thiz) {
    if (IsSilentDamageAudioActive()) return true;
    return orig_IsIgnorePlayerAudioComponent ? orig_IsIgnorePlayerAudioComponent(thiz) : false;
}

// AudioEngine_Unity.get_SoundEffectOn @0x6B0A824
bool (*orig_get_SoundEffectOn)(void* thiz);
bool hook_get_SoundEffectOn(void* thiz) {
    if (IsSilentDamageAudioActive()) return false;
    return orig_get_SoundEffectOn ? orig_get_SoundEffectOn(thiz) : true;
}

// AudioEngine_Unity.PlayOneShot(ResourceID, AudioPlaybackParams) @0x6B0D0D8 -> GameObject*
void* (*orig_PlayOneShot2)(void* thiz, uint32_t sound, void* optionalParams);
void* hook_PlayOneShot2(void* thiz, uint32_t sound, void* optionalParams) {
    if (IsSilentDamageAudioActive()) return nullptr;
    return orig_PlayOneShot2 ? orig_PlayOneShot2(thiz, sound, optionalParams) : nullptr;
}

// AudioEngine_Unity.PlayOneShotWithCallBack(ResourceID, AudioEndInternalCallBack, float) @0x6B0C798 -> AudioResWithCallBackBase*
void* (*orig_PlayOneShotCB)(void* thiz, uint32_t sound, void* callBack, float volume);
void* hook_PlayOneShotCB(void* thiz, uint32_t sound, void* callBack, float volume) {
    if (IsSilentDamageAudioActive()) return nullptr;
    return orig_PlayOneShotCB ? orig_PlayOneShotCB(thiz, sound, callBack, volume) : nullptr;
}

// AudioEngine_Unity.Play3DShot(ResourceID, Transform, Vector3, AudioPlaybackParams, bool, bool) @0x6B0FBE4 -> GameObject*
void* (*orig_Play3DShot6)(void* thiz, uint32_t sound, void* parent, Vector3 worldPos, void* optionalParams, bool allowAsync, bool isStoppable);
void* hook_Play3DShot6(void* thiz, uint32_t sound, void* parent, Vector3 worldPos, void* optionalParams, bool allowAsync, bool isStoppable) {
    if (IsSilentDamageAudioActive()) return nullptr;
    return orig_Play3DShot6 ? orig_Play3DShot6(thiz, sound, parent, worldPos, optionalParams, allowAsync, isStoppable) : nullptr;
}

// FFAudioEngine_Unity.PlaySoundEffect(ResourceID, int) @0x6CFA994 (2-arg)
void (*orig_PlaySoundEffect2)(void* thiz, uint32_t sound, int32_t audioMixerGroup);
void hook_PlaySoundEffect2(void* thiz, uint32_t sound, int32_t audioMixerGroup) {
    if (IsSilentDamageAudioActive()) return;
    if (orig_PlaySoundEffect2) orig_PlaySoundEffect2(thiz, sound, audioMixerGroup);
}

// FFAudioManager.PlaySoundEffect(ResourceID, EAudioEngineType, int) @0x509C364 (3-arg)
void (*orig_PlaySoundEffect3)(void* thiz, uint32_t sound, int32_t engine, int32_t audioMixerGroup);
void hook_PlaySoundEffect3(void* thiz, uint32_t sound, int32_t engine, int32_t audioMixerGroup) {
    if (IsSilentDamageAudioActive()) return;
    if (orig_PlaySoundEffect3) orig_PlaySoundEffect3(thiz, sound, engine, audioMixerGroup);
}

// FFAudioEngine_Unity.PlaySoundEffectTicket(ResourceID, int) @0x6CFAF18 -> int
int (*orig_PlaySoundEffectTicket2)(void* thiz, uint32_t sound, int32_t audioMixerGroup);
int hook_PlaySoundEffectTicket2(void* thiz, uint32_t sound, int32_t audioMixerGroup) {
    if (IsSilentDamageAudioActive()) return 0;
    return orig_PlaySoundEffectTicket2 ? orig_PlaySoundEffectTicket2(thiz, sound, audioMixerGroup) : 0;
}

// FFAudioManager.PlaySoundEffectTicket(ResourceID, EAudioEngineType, int) @0x509C570 -> int
int (*orig_PlaySoundEffectTicket3)(void* thiz, uint32_t sound, int32_t engine, int32_t audioMixerGroup);
int hook_PlaySoundEffectTicket3(void* thiz, uint32_t sound, int32_t engine, int32_t audioMixerGroup) {
    if (IsSilentDamageAudioActive()) return 0;
    return orig_PlaySoundEffectTicket3 ? orig_PlaySoundEffectTicket3(thiz, sound, engine, audioMixerGroup) : 0;
}

// ---- crosshair / hit-marker / hit-trace visual hooks ----
void (*orig_LocalPlayerHitEffect1)(void* thiz, bool isHeadShot);
void hook_LocalPlayerHitEffect1(void* thiz, bool isHeadShot) {
    SUPPRESS_VISUAL();
    if (orig_LocalPlayerHitEffect1) orig_LocalPlayerHitEffect1(thiz, isHeadShot);
}

void (*orig_LocalPlayerHitEffect0)(void* thiz);
void hook_LocalPlayerHitEffect0(void* thiz) {
    SUPPRESS_VISUAL();
    if (orig_LocalPlayerHitEffect0) orig_LocalPlayerHitEffect0(thiz);
}

void (*orig_CrosshairPlayHitEffect0)(void* thiz);
void hook_CrosshairPlayHitEffect0(void* thiz) {
    SUPPRESS_VISUAL();
    if (orig_CrosshairPlayHitEffect0) orig_CrosshairPlayHitEffect0(thiz);
}

void (*orig_DelayShowHitMaker0)(void* thiz);
void hook_DelayShowHitMaker0(void* thiz) {
    SUPPRESS_VISUAL();
    if (orig_DelayShowHitMaker0) orig_DelayShowHitMaker0(thiz);
}

void (*orig_OnLocalPlayerHitOthers1)(void* thiz, void* data);
void hook_OnLocalPlayerHitOthers1(void* thiz, void* data) {
    SUPPRESS_VISUAL();
    if (orig_OnLocalPlayerHitOthers1) orig_OnLocalPlayerHitOthers1(thiz, data);
}

void (*orig_OnLocalPlayerHitOthersSimple0)(void* thiz);
void hook_OnLocalPlayerHitOthersSimple0(void* thiz) {
    SUPPRESS_VISUAL();
    if (orig_OnLocalPlayerHitOthersSimple0) orig_OnLocalPlayerHitOthersSimple0(thiz);
}

void (*orig_ShowFlashHint0)(void* thiz);
void hook_ShowFlashHint0(void* thiz) {
    SUPPRESS_VISUAL();
    if (orig_ShowFlashHint0) orig_ShowFlashHint0(thiz);
}

void (*orig_OnFlashHitEnemy1)(void* thiz, void* data);
void hook_OnFlashHitEnemy1(void* thiz, void* data) {
    SUPPRESS_VISUAL();
    if (orig_OnFlashHitEnemy1) orig_OnFlashHitEnemy1(thiz, data);
}

void (*orig_OnHitArmor1)(void* thiz, void* data);
void hook_OnHitArmor1(void* thiz, void* data) {
    SUPPRESS_VISUAL();
    if (orig_OnHitArmor1) orig_OnHitArmor1(thiz, data);
}

void (*orig_PlayHitTrace1)(void* thiz, void* playerId);
void hook_PlayHitTrace1(void* thiz, void* playerId) {
    SUPPRESS_VISUAL();
    if (orig_PlayHitTrace1) orig_PlayHitTrace1(thiz, playerId);
}

void (*orig_SetHitHintInfo3)(void* thiz, void* player, void* resId, int hint3DType);
void hook_SetHitHintInfo3(void* thiz, void* player, void* resId, int hint3DType) {
    SUPPRESS_VISUAL();
    if (orig_SetHitHintInfo3) orig_SetHitHintInfo3(thiz, player, resId, hint3DType);
}

void (*orig_ProjectileOnPlayHitEffect1)(void* thiz, void* hitInfo);
void hook_ProjectileOnPlayHitEffect1(void* thiz, void* hitInfo) {
    SUPPRESS_VISUAL();
    if (orig_ProjectileOnPlayHitEffect1) orig_ProjectileOnPlayHitEffect1(thiz, hitInfo);
}

void (*orig_OnStackKill1)(void* thiz, void* killInfo);
void hook_OnStackKill1(void* thiz, void* killInfo) {
    SUPPRESS_VISUAL();
    if (orig_OnStackKill1) orig_OnStackKill1(thiz, killInfo);
}

// ---- aimkill fire-path helpers (from Android install block) ----
// MatchGame.CanFire(Player) @0x5AA2820
bool (*orig_MatchGame_CanFire)(void* thiz, void* player);
bool hook_MatchGame_CanFire(void* thiz, void* player) {
    if (AimkillEnabled || Aimkill360Enabled || AimkillSendEnabled || AimkillBrutalEnabled || AimkillBodyEnabled) return true;
    return orig_MatchGame_CanFire ? orig_MatchGame_CanFire(thiz, player) : true;
}

// Player.IsWeaponInAutoCharge @0x56D4758
bool (*old_IsWeaponInAutoCharge)(void* thiz);
bool IsWeaponInAutoCharge_Hook(void* thiz) {
    if ((AutoFire || AimkillEnabled || AimkillSendEnabled || AimkillBrutalEnabled || AimkillBodyEnabled) && thiz) return false;
    return old_IsWeaponInAutoCharge ? old_IsWeaponInAutoCharge(thiz) : false;
}

// ---- Body Silent Aim (mode 1056) ----
void BodySilentAimInject(void* weapon, HitObjectInfo *hitInfo) {
    if (!hitInfo) return;
    if (!BodySilentAimEnabled) return;
    void *local = Current_Local_Player();
    if (!local) return;
    void *enemy = GetClosestEnemysilent();
    if (!enemy) return;
    if (!game_sdk->Component_GetTransform(enemy)) return;

    void *headCollider = tanghinh::Player_GetHeadCollider(enemy);
    if (!headCollider) return;
    void* targetCollider = iOS_GetBodyCollider(enemy, headCollider);
    void *headGameObj = get_gameObject(targetCollider);
    if (!headGameObj) return;

    Vector3 LocalHead = GetHeadPosition(local);
    Vector3 aimPoint = iOS_GetBodyPosition(enemy);
    Vector3 dir = aimPoint - LocalHead;
    float len = sqrtf(dir.x*dir.x + dir.y*dir.y + dir.z*dir.z);
    Vector3 direction = {0,0,0};
    if (len > 0.001f) { direction.x = dir.x/len; direction.y = dir.y/len; direction.z = dir.z/len; }

    hitInfo->HitObject = headGameObj;
    hitInfo->HitCollider = targetCollider;
    hitInfo->HitLocation = aimPoint;
    hitInfo->HitNormal = direction;
    hitInfo->RayDir = direction;
    hitInfo->StartPosition = LocalHead;
    hitInfo->OrigStartPosition = LocalHead;
    hitInfo->HitGroup = 2;
    hitInfo->IgnoreHappens = false;
    hitInfo->Distance = 0.01f;
    hitInfo->Damage = 500;
}

// ---- SF: closest enemy whose head is already inside the screen (mirror of Android GetEnemyInsideScreen) ----
static void *iOS_GetEnemyInsideScreen() {
    void *closestEnemy = nullptr;
    float closestDistSq = FLT_MAX;

    if (!iOS_InActiveMatch()) return nullptr;

    void *LocalPlayer = Current_Local_Player();
    if (!LocalPlayer) return nullptr;

    Vector3 screenCenter((float)(ImGui::GetIO().DisplaySize.x * 0.5f),
                         (float)(ImGui::GetIO().DisplaySize.y * 0.5f),
                         0.0f);

    auto players = iOS_GetEntities();
    for (auto player : players) {
        void *enemy = player;
        if (!enemy || enemy == LocalPlayer) continue;
        if (game_sdk->get_IsDieing(enemy)) continue;
        if (game_sdk->get_isLocalTeam(enemy)) continue;
        if (game_sdk->GetHp(enemy) <= 0) continue;

        void *headTF = iOS_GetPlayerHeadTF(enemy);
        if (!headTF) continue;

        Vector3 worldPos = iOS_TransformPos(headTF);
        Vector3 screenPos = iOS_WorldToScreenPoint(worldPos);

        if (screenPos.z <= 0.01f) continue;

        if (screenPos.x < 0 || screenPos.x > ImGui::GetIO().DisplaySize.x) continue;
        if (screenPos.y < 0 || screenPos.y > ImGui::GetIO().DisplaySize.y) continue;

        float dx = screenPos.x - screenCenter.x;
        float dy = screenPos.y - screenCenter.y;
        float distSq = dx * dx + dy * dy;

        if (distSq < closestDistSq) {
            closestDistSq = distSq;
            closestEnemy = enemy;
        }
    }

    return closestEnemy;
}

// ---- SF: NoBulletTracking / BodySilentAim weapon-fire redirect (iOS port of Android NoBUlletTract) ----
// Pull enemy inside screen -> rewrite hitInfo (head or body) -> call original WHILE pulled -> restore.
int iOS_SilentFireInject(void *weapon, HitObjectInfo *hitInfo) {
    if (hitInfo == nullptr) {
        return old_BLAGCMCGEJG1 ? old_BLAGCMCGEJG1(weapon, nullptr) : 0;
    }

    if (!(NoBulletTracking || BodySilentAimEnabled)) {
        return old_BLAGCMCGEJG1 ? old_BLAGCMCGEJG1(weapon, hitInfo) : 0;
    }

    void *LocalPlayer = Current_Local_Player();
    if (!LocalPlayer) {
        return old_BLAGCMCGEJG1 ? old_BLAGCMCGEJG1(weapon, hitInfo) : 0;
    }

    void *weaponOnHand = GetWeaponOnHand1(LocalPlayer);
    if (!weaponOnHand) {
        return old_BLAGCMCGEJG1 ? old_BLAGCMCGEJG1(weapon, hitInfo) : 0;
    }

    void *ClosestEnemys = iOS_GetEnemyInsideScreen();
    if (!ClosestEnemys) {
        return old_BLAGCMCGEJG1 ? old_BLAGCMCGEJG1(weapon, hitInfo) : 0;
    }

    void *enemyTF = game_sdk->Component_GetTransform(ClosestEnemys);
    Vector3 originalPos = Vector3::zero();
    if (enemyTF) originalPos = iOS_TransformPos(enemyTF);

    bool wasPulled = false;
    if (!iOS_isVisible(ClosestEnemys)) {
        if (AimkillSendCoverPullEnabled)
            wasPulled = SilentSafePull(ClosestEnemys, true);
        else
            wasPulled = SilentGhostPullV2(ClosestEnemys, true);
    }

    if (iOS_isVisible(ClosestEnemys) || wasPulled) {
        if (BodySilentAimEnabled) {
            void *HeadTF2 = iOS_GetPlayerHeadTF(LocalPlayer);
            if (HeadTF2 != nullptr) {
                Vector3 LocalHead = iOS_TransformPos(HeadTF2);
                Vector3 aimPoint = iOS_GetBodyPosition(ClosestEnemys);

                auto HeadCollider = tanghinh::Player_GetHeadCollider(ClosestEnemys);
                if (HeadCollider != nullptr) {
                    void *targetCollider = iOS_GetBodyCollider(ClosestEnemys, HeadCollider);
                    void *headGameObj = get_gameObject(targetCollider);
                    if (headGameObj != nullptr) {
                        hitInfo->HitObject = headGameObj;
                        hitInfo->HitCollider = targetCollider;
                        hitInfo->HitLocation = aimPoint;
                        hitInfo->HitNormal = aimPoint;

                        Vector3 dir = aimPoint - LocalHead;
                        float len = sqrtf(dir.x * dir.x + dir.y * dir.y + dir.z * dir.z);
                        Vector3 direction = Vector3::zero();
                        if (len > 0.001f) {
                            direction.x = dir.x / len;
                            direction.y = dir.y / len;
                            direction.z = dir.z / len;
                        }

                        hitInfo->RayDir = direction;
                        hitInfo->StartPosition = LocalHead;
                        hitInfo->OrigStartPosition = LocalHead;
                        hitInfo->HitGroup = 2; // chest/body part
                        hitInfo->IgnoreHappens = false;
                    }
                }
            }
        } else {
            void *HeadTF = iOS_GetPlayerHeadTF(ClosestEnemys);
            if (HeadTF != nullptr) {
                Vector3 EnemayHead = iOS_TransformPos(HeadTF);

                void *HeadTF2 = iOS_GetPlayerHeadTF(LocalPlayer);
                if (HeadTF2 != nullptr) {
                    Vector3 LocalHead = iOS_TransformPos(HeadTF2);

                    auto HeadCollider = tanghinh::Player_GetHeadCollider(ClosestEnemys);
                    if (HeadCollider != nullptr) {
                        void *headGameObj = get_gameObject(HeadCollider);
                        if (headGameObj != nullptr) {
                            hitInfo->HitObject = headGameObj;
                            hitInfo->HitCollider = HeadCollider;
                            hitInfo->HitLocation = EnemayHead;
                            hitInfo->HitNormal = EnemayHead;

                            float v19 = EnemayHead.x - LocalHead.x;
                            float dy = EnemayHead.y - LocalHead.y;
                            float dz = EnemayHead.z - LocalHead.z;
                            float v21 = sqrtf(v19 * v19 + dy * dy + dz * dz);
                            Vector3 direction = Vector3::zero();
                            if (v21 > 0.001f) {
                                direction.x = v19 / v21;
                                direction.y = dy / v21;
                                direction.z = dz / v21;
                            }

                            hitInfo->RayDir = direction;
                            hitInfo->StartPosition = LocalHead;
                            hitInfo->OrigStartPosition = LocalHead;
                            hitInfo->HitGroup = 1;
                            hitInfo->IgnoreHappens = false;
                        }
                    }
                }
            }
        }
    }

    // CRITICAL: call the original function WHILE pulled
    int result = old_BLAGCMCGEJG1 ? old_BLAGCMCGEJG1(weapon, hitInfo) : 0;

    if (wasPulled && enemyTF) {
        tanghinh::Transform_SetPosition(enemyTF, originalPos);
    }

    return result;
}

// ---- FastSwitch / AutoSwitch (delete weapon switch delay) ----
void FastSwitch() {
    if (!fastswitch_enabled && !AimkillSendEnabled && !AimkillBodyEnabled && !AimkillFiringEnabled && !AimkillBrutalEnabled && !SafeAimkillEnabled && !AimkillEnabled && !Aimkill360Enabled) return;
    void *lp = Current_Local_Player();
    if (!lp) return;
    float *fASTSWITCH = (float *)((uint64_t)lp + iOS_FastSwitch_off);
    if (fASTSWITCH) *fASTSWITCH = 0.0f;
}
void AimkillSendAutoSwitchLoop() {
    if (!AimkillSendAutoSwitchEnabled) return;
    if (!(AimkillSendEnabled || SafeAimkillEnabled || AimkillEnabled || 
          AimkillBrutalEnabled || Aimkill360Enabled)) return;

    static auto lastSwitch = std::chrono::steady_clock::now();
    auto now = std::chrono::steady_clock::now();
    std::chrono::duration<float, std::milli> elapsed = now - lastSwitch;
    if (elapsed.count() < Vars.AutoSwitchDelay) return;

    void *localPlayer = Current_Local_Player();
    if (!localPlayer || game_sdk->get_IsDieing(localPlayer)) return;

    void *weaponOnHand = GetWeaponOnHand1(localPlayer);
    if (!weaponOnHand) return;

    void *closestEnemy = GetClosestEnemysilent();
    if (!closestEnemy) return;
    if (!iOS_isVisible(closestEnemy)) return;
    if (game_sdk->get_IsDieing(closestEnemy)) return;
    if (game_sdk->GetHp(closestEnemy) <= 0) return;
    if (!isEnemyInRangeWeapon(localPlayer, closestEnemy, weaponOnHand)) return;

    lastSwitch = now;

    static int slotState = 0;
    slotState++;
    if (slotState > 2) slotState = 0;

    SwapWeapon(localPlayer, slotState, true);

    void *syncedWeapon = GetWeaponOnHand1(localPlayer);
    if (syncedWeapon) Syns_SwapWeapon_Impl(localPlayer, syncedWeapon);
}



// ---- StartAimKillV2 (Aimkill simple / 360, 1-shot damage) ----
void StartAimKillV2(void* enemy) {
    if (!(AimkillEnabled || Aimkill360Enabled)) return;
    if (!iOS_InActiveMatch()) return;

    static auto lastV2Time = std::chrono::steady_clock::now();
    auto nowV2 = std::chrono::steady_clock::now();
    std::chrono::duration<float, std::milli> elapsedV2 = nowV2 - lastV2Time;
    if (elapsedV2.count() < Vars.AimkillV2Delay) return;
    lastV2Time = nowV2;

    void* local = Current_Local_Player();
    if (!local || game_sdk->get_IsDieing(local)) return;

    void* weapon = GetWeaponOnHand1(local);
    if (!weapon) return;

    void* hitObjectInfo = *(void **)((uint64_t)local + iOS_HitObjInfo_off);
    if (!hitObjectInfo) return;

    int baseDamage = iOS_GetDamage(weapon);
    if (baseDamage <= 0) baseDamage = 99;

    ForceNoReload(local);

    Vector3 localHead = GetHeadPosition(local);

    auto players = iOS_GetEntities();
    bool executed = false;
    std::vector<void*> targetsToProcess;

    if (enemy && !game_sdk->get_IsDieing(enemy) && game_sdk->GetHp(enemy) > 0 && !game_sdk->get_isLocalTeam(enemy) && isEnemyInRangeWeapon(local, enemy, weapon)) {
        targetsToProcess.push_back(enemy);
    }

    Vector3 v2Middle = Vector3((float)(ImGui::GetIO().DisplaySize.x / 2.0), (float)(ImGui::GetIO().DisplaySize.y / 2.0));
    std::vector<std::pair<float, void*>> crosshairCandidates;
    for (auto p : players) {
        if (!p || p == local || p == enemy || game_sdk->get_IsDieing(p) || game_sdk->GetHp(p) <= 0 || game_sdk->get_isLocalTeam(p)) continue;
        if (!isEnemyInRangeWeapon(local, p, weapon)) continue;

        void *HeadTF = iOS_GetPlayerHeadTF(p);
        if (!HeadTF) continue;

        Vector3 headPos = iOS_TransformPos(HeadTF);
        Vector3 screenHead = iOS_WorldToScreenPoint(headPos);

        float score;
        if (screenHead.z >= 0.01f) {
            float dx = screenHead.x - v2Middle.x;
            float dy = screenHead.y - v2Middle.y;
            score = sqrtf(dx * dx + dy * dy);
        } else {
            score = 100000.0f + Vector3::Distance(localHead, headPos);
        }
        crosshairCandidates.push_back({score, p});
    }

    if (!crosshairCandidates.empty()) {
        std::sort(crosshairCandidates.begin(), crosshairCandidates.end(),
                  [](const std::pair<float, void*>& a, const std::pair<float, void*>& b) { return a.first < b.first; });
        for (auto& item : crosshairCandidates)
            targetsToProcess.push_back(item.second);
    }

    for (auto target : targetsToProcess) {
        if (!target || target == local || game_sdk->get_IsDieing(target) || game_sdk->GetHp(target) <= 0 || game_sdk->get_isLocalTeam(target)) continue;
        if (!isEnemyInRangeWeapon(local, target, weapon)) continue;

        void *HeadTF = iOS_GetPlayerHeadTF(target);
        if (HeadTF == nullptr) continue;

        void* enemyTf = nullptr;
        Vector3 originalPos = {0, 0, 0};
        bool wasPulled = AimkillMethodPull(target, &enemyTf, &originalPos);
        bool visible = iOS_isVisible(target);

        if (!visible && !wasPulled) {
            if (wasPulled) AimkillMethodRestore(target, enemyTf, originalPos);
            continue;
        }

        if (!Aimkill360Enabled && !wasPulled) {
            Vector3 WorldToScreenHead = iOS_WorldToScreenPoint(iOS_TransformPos(HeadTF));
            if (WorldToScreenHead.z < 0.01f) continue;
            if (!iOS_isInsideFOV((int)WorldToScreenHead.x, (int)WorldToScreenHead.y)) continue;
        }

        void* headCollider = tanghinh::Player_GetHeadCollider(target);
        if (!headCollider) {
            if (wasPulled) AimkillMethodRestore(target, enemyTf, originalPos);
            continue;
        }
        void* targetCollider = AimkillBodyEnabled ? iOS_GetBodyCollider(target, headCollider) : headCollider;
        void* headGO = get_gameObject(targetCollider);
        if (!headGO) {
            if (wasPulled) AimkillMethodRestore(target, enemyTf, originalPos);
            continue;
        }

        Vector3 hitPos = AimkillBodyEnabled ? iOS_GetBodyPosition(target) : GetHeadPosition(target);
        float dx = hitPos.x - localHead.x;
        float dy = hitPos.y - localHead.y;
        float dz = hitPos.z - localHead.z;
        float dist = sqrtf(dx * dx + dy * dy + dz * dz);
        Vector3 direction = {0, 0, 0};
        if (dist > 0.0001f) {
            float inv = 1.0f / dist;
            direction.x = dx * inv; direction.y = dy * inv; direction.z = dz * inv;
        }

        int lethalDamage = AimkillBodyEnabled ? 250 : 1000;

        HitObjectInfo *hitInfo = (HitObjectInfo *)hitObjectInfo;
        FillHitInfoDirectly(hitInfo, targetCollider, hitPos, localHead, direction, 0.001f, lethalDamage);
        GKHECDLGAJA(local, hitObjectInfo);

        iOS_StartFiring(local, weapon);

        if (ResolveWeaponFireFn() && original_WeaponFire) {
            original_WeaponFire(weapon, hitInfo);
        }

        executed = true;
        if (wasPulled) AimkillMethodRestore(target, enemyTf, originalPos);
        if (executed) break;
    }
}

// ---- AIMKILL FIRING (feature 1050 Mass Kill Send) ----
static void FillVisibleFireHitInfo(void* localPlayer, void* enemy) {
    if (!localPlayer || !enemy) return;
    void* hitObjectInfo = *(void **)((uint64_t)localPlayer + iOS_HitObjInfo_off);
    if (!hitObjectInfo) return;

    void* headColliderEnemy = tanghinh::Player_GetHeadCollider(enemy);
    if (!headColliderEnemy) return;

    void* targetCollider = AimkillBodyEnabled ? iOS_GetBodyCollider(enemy, headColliderEnemy) : headColliderEnemy;
    void* targetGameObject = get_gameObject(targetCollider);
    if (!targetGameObject) return;

    Vector3 enemyTarget = AimkillBodyEnabled ? iOS_GetBodyPosition(enemy) : GetHeadPosition(enemy);
    Vector3 localHead = GetHeadPosition(localPlayer);
    Vector3 direction = Vector3::Normalized(enemyTarget - localHead);

    HitObjectInfo *h = (HitObjectInfo *)hitObjectInfo;
    h->HitObject = targetGameObject;
    h->HitCollider = targetCollider;
    h->HitLocation = enemyTarget;
    h->HitNormal = enemyTarget;
    h->RayDir = direction;
    h->StartPosition = localHead;
    h->OrigStartPosition = localHead;
    h->HitGroup = AimkillBodyEnabled ? 2 : 1;
    h->IgnoreHappens = false;
    h->Distance = 0.01f;
    h->Damage = 999;
    GKHECDLGAJA(localPlayer, hitObjectInfo);
}

static bool ExecuteAimkillVisibleFire(void* enemy) {
    if (!enemy || game_sdk->get_IsDieing(enemy) || game_sdk->GetHp(enemy) <= 0 || !iOS_InActiveMatch()) return false;

    void* localPlayer = Current_Local_Player();
    if (!localPlayer || localPlayer == enemy || game_sdk->get_IsDieing(localPlayer)) return false;

    void* weaponOnHand = GetWeaponOnHand1(localPlayer);
    if (!weaponOnHand) return false;
    if (!isEnemyInRangeWeapon(localPlayer, enemy, weaponOnHand)) return false;

    void* enemyTf = nullptr;
    Vector3 originalPos = {0, 0, 0};
    bool wasPulled = AimkillMethodPull(enemy, &enemyTf, &originalPos);

    if (!iOS_isVisible(enemy) && !wasPulled) {
        if (wasPulled) AimkillMethodRestore(enemy, enemyTf, originalPos);
        return false;
    }

    void* hitObjectInfo = *(void **)((uint64_t)localPlayer + iOS_HitObjInfo_off);
    if (!hitObjectInfo) {
        if (wasPulled) AimkillMethodRestore(enemy, enemyTf, originalPos);
        return false;
    }

    FillVisibleFireHitInfo(localPlayer, enemy);

    int baseDamage;
    if (AimkillBodyEnabled) {
        baseDamage = 35 + (rand() % 15);
    } else {
        int enemyHp = game_sdk->GetHp(enemy);
        baseDamage = (enemyHp > 0) ? (enemyHp + 100) : 250;
        if (baseDamage < 250) baseDamage = 250;
    }

    void* headColliderEnemy = tanghinh::Player_GetHeadCollider(enemy);
    void* targetCollider = AimkillBodyEnabled ? iOS_GetBodyCollider(enemy, headColliderEnemy) : headColliderEnemy;

    Vector3 enemyTarget = AimkillBodyEnabled ? iOS_GetBodyPosition(enemy) : GetHeadPosition(enemy);
    Vector3 localHead = GetHeadPosition(localPlayer);
    Vector3 direction = Vector3::Normalized(enemyTarget - localHead);
    float dx = enemyTarget.x - localHead.x;
    float dy = enemyTarget.y - localHead.y;
    float dz = enemyTarget.z - localHead.z;
    float dist = sqrtf(dx * dx + dy * dy + dz * dz);

    ResolveWeaponFireFn();
    HitObjectInfo *hitInfo = (HitObjectInfo *)hitObjectInfo;
    FillHitInfoDirectly(hitInfo, targetCollider, enemyTarget, localHead, direction, dist, baseDamage);
    GKHECDLGAJA(localPlayer, hitObjectInfo);

    if (original_WeaponFire) {
        original_WeaponFire(weaponOnHand, hitInfo);
    }

    if (wasPulled) AimkillMethodRestore(enemy, enemyTf, originalPos);
    return true;
}

static bool g_inAimkillFiring = false;
void StartAimKillFiring(void* ClosestEnemy) {
    if (!AimkillFiringEnabled) return;
    if (g_inAimkillSend || g_inAimkillFiring) return;
    if (!iOS_InActiveMatch()) return;
    if (!CanFireAimkillShot()) return;
    (void)ClosestEnemy;
    g_inAimkillFiring = true;

    void* localPlayer = Current_Local_Player();
    if (!localPlayer || game_sdk->get_IsDieing(localPlayer)) { g_inAimkillFiring = false; return; }

    auto players = iOS_GetEntities();
    for (auto target : players) {
        if (!target || target == localPlayer || game_sdk->get_IsDieing(target) || game_sdk->GetHp(target) <= 0 || game_sdk->get_isLocalTeam(target)) continue;
        void *wp = GetWeaponOnHand1(localPlayer);
        if (!wp) break;
        if (!isEnemyInRangeWeapon(localPlayer, target, wp)) continue;
        ExecuteAimkillVisibleFire(target);
        break; // 1 target per shot tick
    }

    g_inAimkillFiring = false;
}

// ---- Master dispatcher (called each frame, from ImGuiDrawView.mm) ----
void RunAimkillSendLoop() {
    if (!(SafeAimkillEnabled || AimkillEnabled || Aimkill360Enabled || NoBulletTracking || AimkillSendEnabled || AimkillFiringEnabled || AimkillBrutalEnabled || AimkillBodyEnabled || BodySilentAimEnabled)) return;

    void *LocalPlayer = Current_Local_Player();
    if (LocalPlayer == nullptr) return;

    FastSwitch();

    void* weaponOnHand = GetWeaponOnHand1(LocalPlayer);
    if (!weaponOnHand) { AimkillSendAutoSwitchLoop(); return; }

    void *ClosestEnemyv2 = GetClosestEnemysilent();
    if (!ClosestEnemyv2) { AimkillSendAutoSwitchLoop(); return; }

    if (SafeAimkillEnabled) {
        if (isEnemyInRangeWeapon(LocalPlayer, ClosestEnemyv2, weaponOnHand)) {
            StartSafeAimkill(ClosestEnemyv2);
        }
    } else {
        if (AimkillEnabled || Aimkill360Enabled || NoBulletTracking || AimkillSendEnabled || AimkillFiringEnabled || AimkillBrutalEnabled || AimkillBodyEnabled) {
            if (AimkillFiringEnabled) {
                StartAimKillFiring(ClosestEnemyv2);        // feature 1050 / body active aussi ce chemin
            } else if (AimkillSendEnabled || AimkillBrutalEnabled || AimkillBodyEnabled) {
                StartAimKillSend(ClosestEnemyv2);          // AIMKILL SEND (feature 1044) + BODY KILL
            } else {
                StartAimKillV2(ClosestEnemyv2);            // Aimkill simple / 360
            }
        }
    }

    AimkillSendAutoSwitchLoop();

     UpdateHideDamageState();
}


// ================================ AIM KILL SHAKO END ========================

// ================================ AIM KILL NIROOB V2 START ========================
// Port of AimKillNIROOB54.h (Android) -> iOS OB55. RVA==Offset==VA from dump_ob55.cs.
// Distinct V2 names so it coexists with the SH4KO aimkill above (does not touch it).
// ClientHitFlyToCenterTrigger.HitFly(Player) = 0x1588CE4 (dump_ob55.cs:2476)
// ======================================================================

// ---- V2 toggles driven by ImGui menu (ImGuiDrawView.mm) ----
bool AimkillSendV2Enabled = false;      // AIM KILL SEND V2
bool SafeAimkillV2Enabled = false;      // AIM KILL SAFE V2
bool HitFlyOnKillV2Enabled = false;     // HIT FLY V2
bool AimkillV2SafePullEnabled = false;  // SafeSilentPull instead of SilentGhostPullV2

// ---- V2 aimkill pull/restore (mirror Android AimkillMethodPull/Restore) ----
static bool AimkillMethodPullV2(void *enemy, void **outTf, Vector3 *outOriginal) {
    if (!enemy) return false;
    if (!iOS_IsPullTargetValid(enemy)) return false;
    if (iOS_isVisible(enemy)) return false;

    void *tf = game_sdk->Component_GetTransform(enemy);
    if (!tf) return false;
    if (outTf) *outTf = tf;
    if (outOriginal) *outOriginal = iOS_TransformPos(tf);

    if (AimkillV2SafePullEnabled)
        return SilentSafePull(enemy, true);
    return SilentGhostPullV2(enemy, true);
}

static void AimkillMethodRestoreV2(void *enemy, void *tf, const Vector3 &original) {
    if (enemy && tf && iOS_IsPullTargetValid(enemy)) {
        tanghinh::Transform_SetPosition(tf, original);
    }
}

// ---- V2 Safe Aimkill throttling (mirror Android SafeAimkill tracker) ----
struct SafeAimkillTrackerV2 {
    void *trackedEnemy = nullptr;
    int packetsToEnemy = 0;
    int burstPackets = 0;
    long long nextRequiredGapMs = 200;
    std::chrono::steady_clock::time_point lastPacketAt{};
    std::chrono::steady_clock::time_point burstWindowStart{};
};
static SafeAimkillTrackerV2 g_safeAimkillV2;
static long long kSafeMinPacketGapMsV2 = (long long)Vars.AimkillSafeMinGap;
static long long kSafeMaxPacketGapMsV2 = (long long)Vars.AimkillSafeMaxGap;
static const long long kSafeBurstResetMsV2 = 2000;

static long long SafeAimkillNextGapMsV2() {
    static bool seeded = false;
    if (!seeded) {
        srand((unsigned int)iOS_UptimeMs());
        seeded = true;
    }
    long long span = kSafeMaxPacketGapMsV2 - kSafeMinPacketGapMsV2;
    if (span < 0) span = 0;
    return kSafeMinPacketGapMsV2 + (rand() % (int)(span + 1));
}

static bool SafeAimkillCanSendPacketV2(void *enemy) {
    if (!enemy) return false;
    auto now = std::chrono::steady_clock::now();
    if (g_safeAimkillV2.trackedEnemy != enemy) {
        g_safeAimkillV2.trackedEnemy = enemy;
        g_safeAimkillV2.packetsToEnemy = 0;
    }
    if (game_sdk->get_IsDieing(enemy) || game_sdk->GetHp(enemy) <= 0) {
        g_safeAimkillV2.trackedEnemy = nullptr;
        g_safeAimkillV2.packetsToEnemy = 0;
        return false;
    }
    if (g_safeAimkillV2.packetsToEnemy >= kSafeMaxPacketsPerEnemy) return false;
    if (g_safeAimkillV2.burstWindowStart.time_since_epoch().count() == 0) {
        g_safeAimkillV2.burstPackets = 0;
        g_safeAimkillV2.burstWindowStart = now;
    } else {
        long long burstAge = std::chrono::duration_cast<std::chrono::milliseconds>(now - g_safeAimkillV2.burstWindowStart).count();
        if (burstAge >= kSafeBurstResetMsV2) {
            g_safeAimkillV2.burstPackets = 0;
            g_safeAimkillV2.burstWindowStart = now;
        }
    }
    if (g_safeAimkillV2.burstPackets >= kSafeBurstPacketMax) return false;
    if (g_safeAimkillV2.lastPacketAt.time_since_epoch().count() != 0) {
        long long elapsed = std::chrono::duration_cast<std::chrono::milliseconds>(now - g_safeAimkillV2.lastPacketAt).count();
        if (elapsed < g_safeAimkillV2.nextRequiredGapMs) return false;
    }
    return true;
}

static void SafeAimkillRecordPacketSentV2() {
    auto now = std::chrono::steady_clock::now();
    if (g_safeAimkillV2.burstWindowStart.time_since_epoch().count() == 0) {
        g_safeAimkillV2.burstPackets = 0;
        g_safeAimkillV2.burstWindowStart = now;
    }
    g_safeAimkillV2.packetsToEnemy++;
    g_safeAimkillV2.burstPackets++;
    g_safeAimkillV2.lastPacketAt = now;
    g_safeAimkillV2.nextRequiredGapMs = SafeAimkillNextGapMsV2();
}

// ---- V2 Hit Fly (ClientHitFlyToCenterTrigger.HitFly(Player) @ 0x1588CE4 OB55) ----
static void (*HitFly_DirectMethodV2)(void *, void *) = nullptr;
static void StartEnemyHitFlyV2(void *enemyPlayer) {
    if (!HitFlyOnKillV2Enabled) return;
    if (!enemyPlayer) return;
    if (game_sdk->get_IsDieing(enemyPlayer)) return;
    if (!HitFly_DirectMethodV2) {
        uintptr_t off = getRealOffset(0x154C03C);
        if (off) HitFly_DirectMethodV2 = (void (*)(void *, void *))off;
    }
    if (!HitFly_DirectMethodV2) return;
    void *localPlayer = Current_Local_Player();
    if (!localPlayer) return;
    HitFly_DirectMethodV2(localPlayer, enemyPlayer);
}

// ---- V2 AIM KILL SEND (mirror Android StartAimKillSend) ----
static bool g_inAimkillSendV2 = false;
void StartAimKillSendV2(void *ClosestEnemy) {
    if (!AimkillSendV2Enabled) return;
    if (!ClosestEnemy) return;
    if (game_sdk->get_IsDieing(ClosestEnemy)) return;
    if (game_sdk->GetHp(ClosestEnemy) <= 0) return;
    if (!iOS_InActiveMatch()) return;
    if (g_inAimkillSendV2) return;
    g_inAimkillSendV2 = true;

    void *localPlayer = Current_Local_Player();
    if (!localPlayer || localPlayer == ClosestEnemy || game_sdk->get_IsDieing(localPlayer)) { g_inAimkillSendV2 = false; return; }

    void *weaponOnHand = GetWeaponOnHand1(localPlayer);
    if (!weaponOnHand) { g_inAimkillSendV2 = false; return; }

    void *enemyTf = nullptr;
    Vector3 originalPos = {0, 0, 0};
    bool wasPulled = AimkillMethodPullV2(ClosestEnemy, &enemyTf, &originalPos);
    bool visible = iOS_isVisible(ClosestEnemy);
    if (!visible && !wasPulled) {
        AimkillMethodRestoreV2(ClosestEnemy, enemyTf, originalPos);
        g_inAimkillSendV2 = false;
        return;
    }

    void *headColliderEnemy = tanghinh::Player_GetHeadCollider(ClosestEnemy);
    void *headColliderLocal = tanghinh::Player_GetHeadCollider(localPlayer);
    if (!headColliderEnemy || !headColliderLocal) {
        AimkillMethodRestoreV2(ClosestEnemy, enemyTf, originalPos);
        g_inAimkillSendV2 = false;
        return;
    }

    ResolveWeaponFireFn();
    if (!original_WeaponFire) {
        AimkillMethodRestoreV2(ClosestEnemy, enemyTf, originalPos);
        g_inAimkillSendV2 = false;
        return;
    }

    void *hitObjectInfo = *(void **)((uintptr_t)localPlayer + iOS_HitObjInfo_off);
    if (!hitObjectInfo) {
        AimkillMethodRestoreV2(ClosestEnemy, enemyTf, originalPos);
        g_inAimkillSendV2 = false;
        return;
    }

    Vector3 firePos = GetHeadPosition(localPlayer);
    Vector3 hitPos = GetHeadPosition(ClosestEnemy);
    float dx = hitPos.x - firePos.x;
    float dy = hitPos.y - firePos.y;
    float dz = hitPos.z - firePos.z;
    float dist = sqrtf(dx * dx + dy * dy + dz * dz);
    Vector3 dir = {0, 0, 0};
    if (dist > 0.0001f) {
        float inv = 1.0f / dist;
        dir.x = dx * inv; dir.y = dy * inv; dir.z = dz * inv;
    }

    void *headGameObject = get_gameObject(headColliderEnemy);
    if (!headGameObject) {
        AimkillMethodRestoreV2(ClosestEnemy, enemyTf, originalPos);
        g_inAimkillSendV2 = false;
        return;
    }

    ((HitObjectInfo *)hitObjectInfo)->HitObject = headGameObject;
    ((HitObjectInfo *)hitObjectInfo)->HitCollider = headColliderEnemy;
    GKHECDLGAJA(localPlayer, hitObjectInfo);

    if (!game_sdk->get_IsFiring(localPlayer))
        iOS_StartFiring(localPlayer, weaponOnHand);

    if (ClosestEnemy && !game_sdk->get_IsDieing(ClosestEnemy) && game_sdk->GetHp(ClosestEnemy) > 0) {
        FillHitInfoDirectly((HitObjectInfo *)hitObjectInfo, headColliderEnemy, hitPos, firePos, dir, dist, 999);
        original_WeaponFire(weaponOnHand, (HitObjectInfo *)hitObjectInfo);
    }

    if (HitFlyOnKillV2Enabled) StartEnemyHitFlyV2(ClosestEnemy);

    iOS_StopFire(localPlayer, weaponOnHand);
    AimkillMethodRestoreV2(ClosestEnemy, enemyTf, originalPos);
    g_inAimkillSendV2 = false;
}

// ---- V2 SAFE AIM KILL (mirror Android StartSafeAimkill) ----
static bool g_inSafeAimkillV2 = false;
void StartSafeAimkillV2(void *enemy) {
    if (!SafeAimkillV2Enabled) return;
    if (!enemy) return;
    if (!iOS_IsPullTargetValid(enemy)) return;
    if (!iOS_InActiveMatch()) return;
    if (game_sdk->get_IsDieing(enemy)) return;
    if (game_sdk->GetHp(enemy) <= 0) return;
    if (!SafeAimkillCanSendPacketV2(enemy)) return;

    void *localPlayer = Current_Local_Player();
    if (!localPlayer || localPlayer == enemy) return;
    if (game_sdk->get_IsDieing(localPlayer)) return;

    void *weaponOnHand = GetWeaponOnHand1(localPlayer);
    if (!weaponOnHand) return;
    if (!isEnemyInRangeWeapon(localPlayer, enemy, weaponOnHand)) return;

    if (g_inSafeAimkillV2) return;
    g_inSafeAimkillV2 = true;

    void *enemyTf = nullptr;
    Vector3 originalPos = {0, 0, 0};
    bool wasPulled = AimkillMethodPullV2(enemy, &enemyTf, &originalPos);
    bool visible = iOS_isVisible(enemy);
    if (!visible && !wasPulled) {
        AimkillMethodRestoreV2(enemy, enemyTf, originalPos);
        g_inSafeAimkillV2 = false;
        return;
    }

    void *headColliderEnemy = tanghinh::Player_GetHeadCollider(enemy);
    void *headColliderLocal = tanghinh::Player_GetHeadCollider(localPlayer);
    if (!headColliderEnemy || !headColliderLocal) {
        AimkillMethodRestoreV2(enemy, enemyTf, originalPos);
        g_inSafeAimkillV2 = false;
        return;
    }

    void *hitObjectInfo = *(void **)((uintptr_t)localPlayer + iOS_HitObjInfo_off);
    if (!hitObjectInfo) {
        AimkillMethodRestoreV2(enemy, enemyTf, originalPos);
        g_inSafeAimkillV2 = false;
        return;
    }

    ResolveWeaponFireFn();
    if (!original_WeaponFire) {
        AimkillMethodRestoreV2(enemy, enemyTf, originalPos);
        g_inSafeAimkillV2 = false;
        return;
    }

    int baseDamage = iOS_GetDamage(weaponOnHand);
    if (baseDamage <= 0) baseDamage = 99;

    Vector3 firePos = GetHeadPosition(localPlayer);
    Vector3 hitPos = GetHeadPosition(enemy);

    void *headGameObject = get_gameObject(headColliderEnemy);
    if (!headGameObject) {
        AimkillMethodRestoreV2(enemy, enemyTf, originalPos);
        g_inSafeAimkillV2 = false;
        return;
    }

    ((HitObjectInfo *)hitObjectInfo)->HitObject = headGameObject;
    ((HitObjectInfo *)hitObjectInfo)->HitCollider = headColliderEnemy;
    if (!GKHECDLGAJA(localPlayer, hitObjectInfo)) {
        AimkillMethodRestoreV2(enemy, enemyTf, originalPos);
        g_inSafeAimkillV2 = false;
        return;
    }

    if (!game_sdk->get_IsFiring(localPlayer))
        iOS_StartFiring(localPlayer, weaponOnHand);

    float dx = hitPos.x - firePos.x;
    float dy = hitPos.y - firePos.y;
    float dz = hitPos.z - firePos.z;
    float dist = sqrtf(dx * dx + dy * dy + dz * dz);
    Vector3 direction = {0, 0, 0};
    if (dist > 0.0001f) {
        float inv = 1.0f / dist;
        direction.x = dx * inv; direction.y = dy * inv; direction.z = dz * inv;
    }

    FillHitInfoDirectly((HitObjectInfo *)hitObjectInfo, headColliderEnemy, hitPos, firePos, direction, dist, baseDamage);
    GKHECDLGAJA(localPlayer, hitObjectInfo);

    bool fired = false;
    if (enemy && !game_sdk->get_IsDieing(enemy) && game_sdk->GetHp(enemy) > 0) {
        fired = original_WeaponFire(weaponOnHand, (HitObjectInfo *)hitObjectInfo);
    }

    if (fired) SafeAimkillRecordPacketSentV2();

    iOS_StopFire(localPlayer, weaponOnHand);
    Syns_SwapWeapon_Impl(localPlayer, weaponOnHand);
    AimkillMethodRestoreV2(enemy, enemyTf, originalPos);
    g_inSafeAimkillV2 = false;
}

// ---- V2 dispatcher (called each frame from ImGuiDrawView.mm) ----
void RunAimkillV2Loop() {
    if (!(AimkillSendV2Enabled || SafeAimkillV2Enabled)) return;

    void *LocalPlayer = Current_Local_Player();
    if (!LocalPlayer) return;

    void *weaponOnHand = GetWeaponOnHand1(LocalPlayer);
    if (!weaponOnHand) return;

    void *ClosestEnemyv2 = GetClosestEnemysilent();
    if (!ClosestEnemyv2) return;

    if (SafeAimkillV2Enabled) {
        if (isEnemyInRangeWeapon(LocalPlayer, ClosestEnemyv2, weaponOnHand))
            StartSafeAimkillV2(ClosestEnemyv2);
    } else if (AimkillSendV2Enabled) {
        StartAimKillSendV2(ClosestEnemyv2);
    }
}

// ================================ AIM KILL NIROOB V2 END ========================

// ═══════════════════════════════════════════════════════════════════════════
//  AIM KILL TAKE (OB55 iOS) START — FULL TAKE PORT
//  مصدر: "aimkill send by elite xiter.h" + class.h (Android OB55)
//  كل RVAs محققة من dump_ob55.cs (RVA == VA 64-bit).
//  يشغّل Android-flow الحقيقي: encode → hash → fake fire → packet 106 → rearm 108
//  الـ 360 مازالش (عندك ديالك) — غير الـ TAKE.
//  الدعوات: RunAimkillTakeLoop() كل فريم عندك (شوف ImGuiDrawView.mm).
//  التوقلت: AK_AimkillTake (الرئيسية) — أمرك ديرها مع السويتش ديالك.
// ═══════════════════════════════════════════════════════════════════════════

// بلا IL2CPP — نفس نمط AIM KILL SHAKO / NIRO: كلشي عبر getRealOffset وما
// كيوصّل والو من الرسائل يدويا. الـ TAKE كيدير: FillHitInfoDirectly →
// GKHECDLGAJA → original_WeaponFire (old_BLAGCMCGEJG1) واللعبة هي اللي
// كتحسب الـ damage الحقيقي. attaccion: الـ rearm كيتعبن بـ Syns_SwapWeapon_Impl

bool AK_AimkillTake   = false;   // 2904 = دير السويتش ديالك مع هاذي
bool AK_Aimkillsend   = false;
bool AK_SafeSilentAim = false;
bool AK_EnableESP     = false;

// ---------------------------- PULL (crosshair) ----------------------------
static void AK_SafeSilentPullEx(void* enemy, float distance, float dx, float dy, float dz) {
    if (!enemy || distance <= 0.0f) return;
    void* lp = Current_Local_Player();
    if (!lp) return;
    Vector3 lpPos = game_sdk->get_position(lp);
    void* enTFc = game_sdk->Component_GetTransform(enemy);
    if (!enTFc) return;
    Vector3 ep = iOS_TransformPos(enTFc);
    float vx = ep.x - lpPos.x, vz = ep.z - lpPos.z;
    float m = sqrtf(vx * vx + vz * vz);
    if (m < 0.0001f) return;
    float step = (m > distance) ? distance : (m * 0.7f);
    Vector3 np;
    np.x = lpPos.x + vx / m * (m - step) + dx;
    np.y = ep.y + dy;
    np.z = lpPos.z + vz / m * (m - step) + dz;
    game_sdk->Transform_INTERNAL_SetPosition(enTFc, np);
}

// ---------------------------- MAIN TAKE (بلا IL2CPP — نفس نمط SHAKO) ----------------------------
static long long g_lastAimkillTakeMs = 0;

static void Startaimkillhope22(void* ClosestEnemy = nullptr) {
    if (!AK_AimkillTake) return;
    void* current_match = game_sdk->Curent_Match();
    if (!current_match) return;
    void* LocalPlayer = Current_Local_Player();
    if (!LocalPlayer) return;
    if (game_sdk->get_IsDieing(LocalPlayer)) return;
    Vector3 localPos = game_sdk->get_position(LocalPlayer);

    long long nowMs = (long long)(iOS_NowSeconds() * 1000.0);
    if (nowMs - g_lastAimkillTakeMs < 60) return;
    g_lastAimkillTakeMs = nowMs;

    std::vector<std::pair<float, void*>> visibleTargets;
    if (ClosestEnemy) {
        visibleTargets.emplace_back(0.0f, ClosestEnemy);
    } else {
        auto players = iOS_GetEntities();
        for (auto player : players) {
            if (!player || player == LocalPlayer) continue;
            if (game_sdk->get_IsDieing(player)) continue;
            if (game_sdk->get_isLocalTeam(player)) continue;
            if (game_sdk->GetHp(player) <= 0) continue;
            if (!iOS_IsPullTargetValid(player)) continue;
            if (!iOS_isVisible(player)) { if (!SilentSafePull(player)) continue; }
            Vector3 enemyPos = game_sdk->get_position(player);
            float dist = sqrtf((enemyPos.x-localPos.x)*(enemyPos.x-localPos.x) +
                               (enemyPos.y-localPos.y)*(enemyPos.y-localPos.y) +
                               (enemyPos.z-localPos.z)*(enemyPos.z-localPos.z));
            visibleTargets.emplace_back(dist, player);
        }
    }
    if (visibleTargets.empty()) return;

    std::sort(visibleTargets.begin(), visibleTargets.end(),
              [](const std::pair<float, void*>& a, const std::pair<float, void*>& b) {
                  return a.first < b.first;
              });
    void* targetEnemy = visibleTargets[0].second;
    if (!targetEnemy || targetEnemy == LocalPlayer) return;

    void* headCollider = tanghinh::Player_GetHeadCollider(targetEnemy);
    if (!headCollider) return;
    void* headGameObject = get_gameObject(headCollider);
    if (!headGameObject) return;

    void* WeaponOnHand = GetWeaponOnHand1(LocalPlayer);
    if (!WeaponOnHand) return;

    Vector3 firePos = GetHeadPosition(LocalPlayer);
    Vector3 hitPos  = GetHeadPosition(targetEnemy);
    float dx = hitPos.x - firePos.x, dy = hitPos.y - firePos.y, dz = hitPos.z - firePos.z;
    float dist = sqrtf(dx*dx + dy*dy + dz*dz);
    Vector3 direction = {0, 0, 0};
    if (dist > 0.0001f) { direction.x = dx/dist; direction.y = dy/dist; direction.z = dz/dist; }

    ResolveWeaponFireFn();
    if (!original_WeaponFire) return;

    HitObjectInfo* hoi = *(HitObjectInfo**)((uintptr_t)LocalPlayer + iOS_HitObjInfo_off);
    if (!hoi) return;

    ForceNoReload(LocalPlayer);
    if (!game_sdk->get_IsFiring(LocalPlayer))
        iOS_StartFiring(LocalPlayer, WeaponOnHand);

    FillHitInfoDirectly(hoi, headCollider, hitPos, firePos, direction, dist, 999);
    GKHECDLGAJA(LocalPlayer, hoi);
    original_WeaponFire(WeaponOnHand, (HitObjectInfo*)hoi);

    iOS_StopFire(LocalPlayer, WeaponOnHand);
    Syns_SwapWeapon_Impl(LocalPlayer, WeaponOnHand);   // no-op فالـ iOS الآن — ما يمكنش Il2Cpp
}

// ---------------------------- PULL (crosshair) ----------------------------
static void PullEnemyWhenCrosshairNear() {
    if (!AK_EnableESP) return;
    if (!AK_Aimkillsend && !AK_SafeSilentAim && !AK_AimkillTake) return;
    void* current_match = game_sdk->Curent_Match();
    if (!current_match) return;
    if (*(uint32_t*)((uintptr_t)current_match + 0xCC) != 1) return;   // MatchState
    void* LocalPlayer = Current_Local_Player();
    if (!LocalPlayer) return;
    float cx = ImGui::GetIO().DisplaySize.x * 0.5f;
    float cy = ImGui::GetIO().DisplaySize.y * 0.5f;
    for (void* player : iOS_GetEntities()) {
        if (!player || player == LocalPlayer) continue;
        if (game_sdk->get_IsDieing(player)) continue;
        if (game_sdk->get_isLocalTeam(player)) continue;
        if (game_sdk->GetHp(player) <= 0) continue;
        if (!iOS_isVisible(player)) {
            Vector3 sp = iOS_WorldToScreenPoint(iOS_GetBodyPosition(player));
            if ((sp.x - cx) * (sp.x - cx) + (sp.y - cy) * (sp.y - cy) <= 200.0f * 200.0f) {
                AK_SafeSilentPullEx(player, 10.0f, 0.5f, 0.7f, 0.5f);
            }
        }
    }
}

// ---------------------------- DRIVER (استدعيها كل فريم) ----------------------------
static void RunAimkillTakeLoop() {
    Startaimkillhope22(nullptr);
    PullEnemyWhenCrosshairNear();
}

// ================================ AIM KILL TAKE (OB55 iOS) END ========================

// AIMKILL SEND BY WOTAX 
// ============================================================
//  AIMKILL + ANTI-AIMKILL — COMPLETE FILE
// ============================================================

// ============ ORIGINAL OFFSETS ============
#define OFF_GetWeaponOnHand          0x5af9898
#define OFF_StartFiring              0x5F82510
#define OFF_StopFire                 0x5F8313C
#define OFF_Weapon_KBIFKMJODNA       0x60FDCB4
#define OFF_Weapon_MakeTakeDamageMsg 0x662CD00
#define OFF_Weapon_BuildCheck        0x6131F88
#define OFF_Weapon_ApplyCheck        0x6136FBC
#define OFF_PlayerID_ToUInt          0x6A36AF0
#define OFF_PackVec3                 0x38876B4
#define OFF_SimTimer                 0x5DB63C8
#define OFF_TimeService_TickCount    0x20
#define OFF_InvOnHand_TypeInfo       0xBB44DA8
#define OFF_InvOnHand_ctor           0x2898770
#define OFF_Weapon_Extra             0x10
#define OFF_Weapon_Data              0x98
#define OFF_WeaponData_Id            0x68
#define OFF_get_HeadCollider         0x5B1A3A8
#define OFF_GKHECDLGAJA              0x5B91730
#define OFF_get_gameObject           0x8D9AA70
#define OFF_Time_realtimeSinceStartup 0x8DA5150
#define OFF_GameFacade_Send          0x5DC3244
#define OFF_get_isVisible            0x5B21214
#define OFF_get_isLocalTeam          0x5B3D6FC
#define OFF_get_IsDieing             0x5B03378
#define OFF_GetHp                    0x5B93E38
#define OFF_CurentMatch              0x5DB7F50
#define OFF_GetLocalPlayer           0x5DB83E4
#define OFF_Component_GetTransform   0x8D9AA20
#define OFF_get_camera               0x8D444B8
#define OFF_Transform_GetPosition    0x8DA9FA0
#define OFF_Physics_Raycast          0x696008C
#define OFF_il2cpp_object_new        0xA1103B8
#define OFF_il2cpp_resolve_typeinfo  0xA11121C
#define OFF_Match_Players            0x148
#define OFF_Player_PlayerID          0x480
#define OFF_Player_HitObjectPool     0xF18
#define OFF_Player_MainCameraTransform_Alt 0x460
#define OFF_Player_GetAimRotation                       0x5B09A1C
#define OFF_Player_GetAuxAimRotation                    0x5B8EB88
#define OFF_Player_GetCameraTrackableEntityAimRotation  0x5BD05D4
#define OFFSET_QuatToSyncAimMsg                         0x3887AC4

// ============ ANTI-AIMKILL OFFSETS (RECEIVE PATH) ============
#define OFF_HandleRecvPacket              0x6BBC998
#define OFF_HandleRecvPacketOld           0x6BBDC84
#define OFF_DispatchMsg                   0x71CA8E0  // ← HOOK HNA (incoming opcode)
#define OFF_OnSplittedDatagramOld         0x6BBEFC4
#define OFF_MatchGame_CanTakeDamage       0x5F11350  // ← HOOK HNA (game check)

// ============ OPCODES ============
static constexpr uint32_t kUdpSyncAimRotationOpcode = 2016;
#define OPCODE_TAKE_DAMAGE                106
#define OPCODE_INV_ON_HAND                108
#define OPCODE_UDP_SYNC_AIM               2016

// ============ ANTI-AIMKILL THRESHOLDS ============
#define ANTI_BURST_WINDOW_SEC             0.100
#define ANTI_BURST_MAX_COUNT              5

// ============================================================
//  VARS / STATE
// ============================================================

// ------- AimKill State -------
static bool       g_aimkillAimReadFocus   = false;
static void*      g_aimkillAimFocusPlayer = nullptr;
static Quaternion g_aimkillAimFocusQuat   = Quaternion::Identity();

// ------- Anti-AimKill Vars -------
struct AntiAimKillVars_t {
    bool AntiAimKill        = false;
    bool AntiAimKillLogOnly = false;
};
static AntiAimKillVars_t AntiVars;

// ------- Anti-AimKill State -------
struct RecvAimKillState {
    double lastTakeDamageTime = 0.0;
    double lastUdpSyncTime    = 0.0;
    double lastSwapTime       = 0.0;
    int    takeDamageBurst    = 0;
    int    swapBurst          = 0;
    int    totalReceived      = 0;
    int    totalBlocked       = 0;
};
static RecvAimKillState g_recvAnti;

// ============================================================
//  ORIG POINTERS
// ============================================================

// ------- AimKill Orig -------
static Quaternion (*orig_Player_GetAimRotation)(void* player)                     = nullptr;
static Quaternion (*orig_Player_GetAuxAimRotation)(void* player)                  = nullptr;
static Quaternion (*orig_Player_GetCameraTrackableEntityAimRotation)(void* player)= nullptr;

// ------- Anti-AimKill Orig -------
static void (*orig_DispatchMsg)(void* self, uint16_t cmd, void* reader, bool isDynamicSize) = nullptr;
static bool (*orig_MatchGame_CanTakeDamage)(void* game, void* attacker, void* victim, void* weaponData) = nullptr;

// ============================================================
//  HELPERS
// ============================================================

// ------- AimKill Helper -------
static Quaternion GetRotationToLocation(Vector3 targetPos, float yOffset, Vector3 fromPos) {
    Vector3 dir = targetPos - fromPos;
    dir.y += yOffset;
    if (Vector3::SqrMagnitude(dir) < SMALL_FLOAT)
        return Quaternion::Identity();
    dir = Vector3::Normalized(dir);

    Vector3 up = Vector3(0, 1, 0);
    if (fabsf(Vector3::Dot(dir, up)) > 0.999f)
        up = Vector3(0, 0, 1);

    return Quaternion::LookRotation(dir, up);
}

// ------- Anti-AimKill Helper -------
static double AntiNowSec() {
    return std::chrono::duration<double>(
        std::chrono::steady_clock::now().time_since_epoch()).count();
}

// ============================================================
//  AIMKILL HOOKS
// ============================================================
static Quaternion hook_Player_GetAimRotation(void* player) {
    if (g_aimkillAimReadFocus && player && player == g_aimkillAimFocusPlayer)
        return g_aimkillAimFocusQuat;
    return orig_Player_GetAimRotation
               ? orig_Player_GetAimRotation(player)
               : Quaternion::Identity();
}

static Quaternion hook_Player_GetAuxAimRotation(void* player) {
    if (g_aimkillAimReadFocus && player && player == g_aimkillAimFocusPlayer)
        return g_aimkillAimFocusQuat;
    return orig_Player_GetAuxAimRotation
               ? orig_Player_GetAuxAimRotation(player)
               : Quaternion::Identity();
}

static Quaternion hook_Player_GetCameraTrackableEntityAimRotation(void* player) {
    if (g_aimkillAimReadFocus && player && player == g_aimkillAimFocusPlayer)
        return g_aimkillAimFocusQuat;
    return orig_Player_GetCameraTrackableEntityAimRotation
               ? orig_Player_GetCameraTrackableEntityAimRotation(player)
               : Quaternion::Identity();
}

// ------- Begin / End Aim Focus -------
static void AimkillBeginAimReadFocus(void* localPlayer, Vector3 fromPos, Vector3 targetPos) {
    if (!localPlayer) return;

    Quaternion targetQ = GetRotationToLocation(targetPos, 0.0f, fromPos);

    float camPitch = 0.0f;
    if (game_sdk) {
        void* cam = game_sdk->get_camera();
        if (cam) {
            void* camTf = game_sdk->Component_GetTransform(cam);
            if (camTf) {
                // Ila 3ndek get_rotation
            }
        }
    }

    Vector3 targetEuler = Quaternion::ToEuler(targetQ);
    float targetPitch = targetEuler.x - 180.0f;

    const float MAX_PITCH = 60.0f;
    if (targetPitch >  89.0f) targetPitch =  MAX_PITCH;
    if (targetPitch < -89.0f) targetPitch = -MAX_PITCH;

    if (fabsf(camPitch - targetPitch) > 60.0f) {
        if (targetPitch > camPitch)      targetPitch = camPitch + 60.0f;
        else                              targetPitch = camPitch - 60.0f;
        if (targetPitch >  89.0f) targetPitch =  89.0f;
        if (targetPitch < -89.0f) targetPitch = -89.0f;
    }

    targetEuler.x = targetPitch + 180.0f;
    g_aimkillAimFocusQuat = Quaternion::FromEuler(targetEuler);

    g_aimkillAimFocusPlayer = localPlayer;
    g_aimkillAimReadFocus   = true;
}

static void AimkillEndAimReadFocus() {
    g_aimkillAimReadFocus   = false;
    g_aimkillAimFocusPlayer = nullptr;
}

// ------- UDP Sync -------
static void SendUdpSyncAimRotation(Vector3 fromPos, Vector3 targetPos) {
    auto sendFn = (bool (*)(uint32_t, void*, uint8_t, bool))getRealOffset(OFF_GameFacade_Send);
    if (!sendFn) return;

    Quaternion q = GetRotationToLocation(targetPos, 0.0f, fromPos);

    auto encodeFn = (void* (*)(Quaternion)) getRealOffset(OFFSET_QuatToSyncAimMsg);
    if (!encodeFn) return;

    void* msg = encodeFn(q);
    if (!msg) return;

    sendFn(kUdpSyncAimRotationOpcode, msg, 0, false);
}

// ============================================================
//  ANTI-AIMKILL HOOKS (RECEIVE PATH)
// ============================================================

// ✅ HOOK 1: DispatchMsg (INCOMING) — l-mohim
void hook_DispatchMsg(void* self, uint16_t cmd, void* reader, bool isDynamicSize) {
    if (!AntiVars.AntiAimKill) {
        if (orig_DispatchMsg) orig_DispatchMsg(self, cmd, reader, isDynamicSize);
        return;
    }

    @try {
        g_recvAnti.totalReceived++;

        // ✅ TAKE DAMAGE (106)
        if (cmd == OPCODE_TAKE_DAMAGE) {
            double now = AntiNowSec();

            if (now - g_recvAnti.lastTakeDamageTime < ANTI_BURST_WINDOW_SEC) {
                g_recvAnti.takeDamageBurst++;
                if (g_recvAnti.takeDamageBurst > ANTI_BURST_MAX_COUNT) {
                    printf("[RECV-ANTI] ❌ TakeDamage burst (%d)\n", g_recvAnti.takeDamageBurst);
                    g_recvAnti.totalBlocked++;
                    if (!AntiVars.AntiAimKillLogOnly) return; // ⛔ BLOCK
                }
            } else {
                g_recvAnti.takeDamageBurst = 1;
            }
            g_recvAnti.lastTakeDamageTime = now;

            if (orig_DispatchMsg) orig_DispatchMsg(self, cmd, reader, isDynamicSize);
            return;
        }

        // ✅ UDP SYNC AIM (2016) — log
        if (cmd == OPCODE_UDP_SYNC_AIM) {
            g_recvAnti.lastUdpSyncTime = AntiNowSec();
            if (orig_DispatchMsg) orig_DispatchMsg(self, cmd, reader, isDynamicSize);
            return;
        }

        // ✅ Swap (108) — spam detection
        if (cmd == OPCODE_INV_ON_HAND) {
            double now = AntiNowSec();
            if (now - g_recvAnti.lastSwapTime < ANTI_BURST_WINDOW_SEC) {
                g_recvAnti.swapBurst++;
                if (g_recvAnti.swapBurst > ANTI_BURST_MAX_COUNT) {
                    printf("[RECV-ANTI] ❌ Swap spam (%d)\n", g_recvAnti.swapBurst);
                    g_recvAnti.totalBlocked++;
                    if (!AntiVars.AntiAimKillLogOnly) return; // ⛔ BLOCK
                }
            } else {
                g_recvAnti.swapBurst = 1;
            }
            g_recvAnti.lastSwapTime = now;

            if (orig_DispatchMsg) orig_DispatchMsg(self, cmd, reader, isDynamicSize);
            return;
        }

        // ✅ Kolchi akhor
        if (orig_DispatchMsg) orig_DispatchMsg(self, cmd, reader, isDynamicSize);

    } @catch (...) {
        if (orig_DispatchMsg) orig_DispatchMsg(self, cmd, reader, isDynamicSize);
    }
}

// ✅ HOOK 2: MatchGame.CanTakeDamage — l-game nafso
bool hook_MatchGame_CanTakeDamage(void* self, void* attacker, void* victim, void* weaponData) {
    if (!AntiVars.AntiAimKill) {
        return orig_MatchGame_CanTakeDamage
            ? orig_MatchGame_CanTakeDamage(self, attacker, victim, weaponData)
            : false;
    }

    @try {
        void* match = game_sdk ? game_sdk->Curent_Match() : nullptr;
        void* local = match ? game_sdk->GetLocalPlayer(match) : nullptr;

        if (victim && local && victim == local && attacker) {
            static bool (*IsVisibleFn)(void*) = nullptr;
            if (!IsVisibleFn)
                IsVisibleFn = (bool (*)(void*))getRealOffset(OFF_get_isVisible);

            if (IsVisibleFn && !IsVisibleFn(attacker)) {
                printf("[RECV-ANTI] ❌ Shot through wall\n");
                g_recvAnti.totalBlocked++;
                if (!AntiVars.AntiAimKillLogOnly) return false; // ⛔ BLOCK
            }
        }

        return orig_MatchGame_CanTakeDamage
            ? orig_MatchGame_CanTakeDamage(self, attacker, victim, weaponData)
            : false;

    } @catch (...) {
        return orig_MatchGame_CanTakeDamage
            ? orig_MatchGame_CanTakeDamage(self, attacker, victim, weaponData)
            : false;
    }
}

// ============================================================
//  BLOCK SEND TO LOBBY (OB56) — anti-kick: blocks every call
//  that would send the local player back to lobby
// ============================================================
static void (*orig_MatchGame_SendQuitRequest)(void *self, int reason) = nullptr;
static void (*orig_MatchGame_RequestQuitMatch)(void *self, int reason) = nullptr;
static void (*orig_MatchGame_OnQuitMatchToLobby)(void *self) = nullptr;
static void (*orig_MatchGame_SendQuitFakeBotRequest)(void *self) = nullptr;
static void (*orig_MatchGame_RoomSpectatorRequestQuitMatch)(void *self) = nullptr;
static void (*orig_MatchGame_FriendObserverRequestQuitMatch)(void *self) = nullptr;
static void (*orig_UINavigationUtil_ReturnToLobby)() = nullptr;

void hook_MatchGame_SendQuitRequest(void *self, int reason) {
    // blocked — never calls orig
}

void hook_MatchGame_RequestQuitMatch(void *self, int reason) {
    // blocked — never calls orig
}

void hook_MatchGame_OnQuitMatchToLobby(void *self) {
    // blocked — never calls orig
}

void hook_MatchGame_SendQuitFakeBotRequest(void *self) {
    // blocked — never calls orig
}

void hook_MatchGame_RoomSpectatorRequestQuitMatch(void *self) {
    // blocked — never calls orig
}

void hook_MatchGame_FriendObserverRequestQuitMatch(void *self) {
    // blocked — never calls orig
}

void hook_UINavigationUtil_ReturnToLobby() {
    // blocked — never calls orig
}

// ============================================================
//  BLOCK LOBBY REQUESTS (OB56) — stops the requests the game
//  fires automatically while sitting in the lobby
// ============================================================
static void (*orig_UIModelLogin_RequestLobbyMessage)(void *self) = nullptr;
static void (*orig_UIModelLogin_RequestLobbyMessageLater)(void *self) = nullptr;
static void (*orig_UIModelLogin_RequestLobbyMessageLater_iOS)(void *self) = nullptr;
static void (*orig_EventLogger_SendLobbyPerformanceStats)() = nullptr;
static void (*orig_UIModelSeasonYear_RequestHeroicCntInLobby)(void *self) = nullptr;
static void (*orig_UGCPremium_RequestUGCPremiumInfoInLobby)(void *self) = nullptr;

void hook_UIModelLogin_RequestLobbyMessage(void *self) {
    // blocked — never calls orig
}

void hook_UIModelLogin_RequestLobbyMessageLater(void *self) {
    // blocked — never calls orig
}

void hook_UIModelLogin_RequestLobbyMessageLater_iOS(void *self) {
    // blocked — never calls orig
}

void hook_EventLogger_SendLobbyPerformanceStats() {
    // blocked — never calls orig
}

void hook_UIModelSeasonYear_RequestHeroicCntInLobby(void *self) {
    // blocked — never calls orig
}

void hook_UGCPremium_RequestUGCPremiumInfoInLobby(void *self) {
    // blocked — never calls orig
}

// ============================================================
//  BLOCK FFANTI (anti-cheat) lobby messages — cmd=29 channel
// ============================================================
static bool (*orig_ServiceConnectionManager_SendMessageToLobby)(void *self, int cmdType, unsigned int subCmdType, void *message, unsigned char regionID, bool ignoreDisconnetWnd) = nullptr;

bool hook_ServiceConnectionManager_SendMessageToLobby(void *self, int cmdType, unsigned int subCmdType, void *message, unsigned char regionID, bool ignoreDisconnetWnd) {
    Sniffer_Push("LOBBY cmd=%d sub=%u", cmdType, subCmdType);
    // EProtocol.Proto.FFANTI = 29 — drop every anti-cheat message sent to lobby
    if (cmdType == 29) {
        Sniffer_Push("  BLOCK FFANTI lobby sub=%u", subCmdType);
        return true;  // pretend success so caller doesn't retry/error
    }
    return orig_ServiceConnectionManager_SendMessageToLobby
        ? orig_ServiceConnectionManager_SendMessageToLobby(self, cmdType, subCmdType, message, regionID, ignoreDisconnetWnd)
        : false;
}

// BLOCK FFANTI ON MATCH CHANNEL — MatchGameClient.Send is the choke point for all
// RUDP messages. Anti-cheat reports use RUDP_SEND_FFANTIHACKINFO = 431 and
// RUDP_SEND_FFANTIHACKINFOEXT = 453 on this channel.
static bool (*orig_MatchGameClient_Send)(void *self, uint32_t messageID, void *msg, uint8_t sendOption, bool cacheMsgAnyWay) = nullptr;

bool hook_MatchGameClient_Send(void *self, uint32_t messageID, void *msg, uint8_t sendOption, bool cacheMsgAnyWay) {
    if (messageID == 431 || messageID == 453) {
        Sniffer_Push("  BLOCK FFANTIINFO msg=%u", messageID);
        return true;  // silently drop anti-cheat hack-info reports
    }
    return orig_MatchGameClient_Send
        ? orig_MatchGameClient_Send(self, messageID, msg, sendOption, cacheMsgAnyWay)
        : false;
}

// BLOCK INCOMING FFANTI — LobbyServiceConnectionHandler.OnMsgFFAnti processes
// server->client anti-cheat commands/notifications. Dropping it means the server
// cannot trigger client-side scans or commands through the FFANTI channel.
static void (*orig_LobbyServiceConnectionHandler_OnMsgFFAnti)(void *self, void *res) = nullptr;

void hook_LobbyServiceConnectionHandler_OnMsgFFAnti(void *self, void *res) {
    // intentionally dropped — do not call original
}

// BLOCK FFANTI AT CONNECTION LEVEL — ServiceConnectionHandler.Send is the
// per-connection choke point used by every service handler (lobby, chat, etc).
// Any code path that bypasses ServiceConnectionManager.SendMessageToLobby still
// funnels through here, so filtering cmdType==29 catches ALL FFANTI sends.
static bool (*orig_ServiceConnectionHandler_Send)(void *self, int cmdType, void *message, uint8_t regionID, void *backendLogData) = nullptr;

bool hook_ServiceConnectionHandler_Send(void *self, int cmdType, void *message, uint8_t regionID, void *backendLogData) {
    Sniffer_Push("CONN  cmd=%d", cmdType);
    if (cmdType == 29) {
        Sniffer_Push("  BLOCK FFANTI conn");
        return true;  // EProtocol.Proto.FFANTI — silently drop
    }
    return orig_ServiceConnectionHandler_Send
        ? orig_ServiceConnectionHandler_Send(self, cmdType, message, regionID, backendLogData)
        : false;
}

// ============================================================
//  DODGY HOOKS — kill anti-cheat reports at the SOURCE
//  (AnoSDK / Garena Game Protection managed layer)
// ============================================================

// DAPAGLLINEL.FILJLLNLBLD(ReportGGPInfo) — submits GGP (Garena Game Protection)
// reports. ReportGGPInfo contains ggp_url/content/gin_token — this is the
// payload that carries cheat detection results to Garena's anti-cheat backend.
// No-op it and the report never leaves the client.
static void (*orig_DAPAGLLINEL_FILJLLNLBLD)(void *report) = nullptr;

void hook_DAPAGLLINEL_FILJLLNLBLD(void *report) {
    Sniffer_Push("BLOCK GGP report submit");
    // intentionally dropped — GGP report never submitted
}

// CLFIIKMGKHI.HFNKPKPCCHL(int type, string a, string b) — AnoSDK/ACE report
// entry point (type + two string payloads). Dropping it kills ACE log/report
// submissions at the managed wrapper level.
static void (*orig_CLFIIKMGKHI_HFNKPKPCCHL)(int type, void *a, void *b) = nullptr;

void hook_CLFIIKMGKHI_HFNKPKPCCHL(int type, void *a, void *b) {
    Sniffer_Push("BLOCK ACE report type=%d", type);
    // intentionally dropped
}

// BLOCK FFANTI ON CHAT CHANNEL — ServiceConnectionManager.SendMessageToChatChannel
// is the second send path (chat channel). Same EProtocol.Proto cmdType; any
// anti-cheat message routed here bypasses the lobby-channel hook.
static bool (*orig_ServiceConnectionManager_SendMessageToChatChannel)(void *self, int cmdType, unsigned int subCmdType, void *message, unsigned char regionID) = nullptr;

bool hook_ServiceConnectionManager_SendMessageToChatChannel(void *self, int cmdType, unsigned int subCmdType, void *message, unsigned char regionID) {
    Sniffer_Push("CHAT  cmd=%d sub=%u", cmdType, subCmdType);
    if (cmdType == 29) {
        Sniffer_Push("  BLOCK FFANTI chat sub=%u", subCmdType);
        return true;  // EProtocol.Proto.FFANTI — pretend success
    }
    return orig_ServiceConnectionManager_SendMessageToChatChannel
        ? orig_ServiceConnectionManager_SendMessageToChatChannel(self, cmdType, subCmdType, message, regionID)
        : false;
}

// ============================================================
//  DODGY HOOKS 2 — choke the AnoSDK/ACE native data path
//  These managed wrappers take byte[] payloads and hand them to the
//  native anti-cheat library (the P/Invoke externs below them). Blocking
//  here means the SDK can scan all it wants — the data never uploads.
// ============================================================

// DAPAGLLINEL.OLGMEEBBEHA(long handle, byte[] a, byte[] b) -> int
static int (*orig_DAPAGLLINEL_OLGMEEBBEHA)(int64_t handle, void *a, void *b) = nullptr;
int hook_DAPAGLLINEL_OLGMEEBBEHA(int64_t handle, void *a, void *b) {
    return 0;  // pretend success, data never reaches native SDK
}

// DAPAGLLINEL.BDOEDAEPPDD(long handle, byte[] a, byte[] b, byte[] c) -> int
static int (*orig_DAPAGLLINEL_BDOEDAEPPDD)(int64_t handle, void *a, void *b, void *c) = nullptr;
int hook_DAPAGLLINEL_BDOEDAEPPDD(int64_t handle, void *a, void *b, void *c) {
    return 0;
}

// DAPAGLLINEL.KDADKFNCPCD(byte[] data) -> int
static int (*orig_DAPAGLLINEL_KDADKFNCPCD)(void *data) = nullptr;
int hook_DAPAGLLINEL_KDADKFNCPCD(void *data) {
    return 0;
}

// ============================================================
//  INSTALL (ila bghiti t-installi mn hna)
// ============================================================



// ============================================================
//  WOTAX HELPERS
// ============================================================
struct Il2CppVec3HFA {
    float x, y, z;
};

static bool WotaxAimKillPtr(void *p) {
    uintptr_t v = (uintptr_t)p;
    return v > 0x100000000ULL && (v >> 48) == 0;
}

static void *WotaxAimKill_New(uintptr_t typeRva, uintptr_t ctorRva) {
    void *(*object_new)(void *) = (void *(*)(void *))getRealOffset(OFF_il2cpp_object_new);
    void **slot = (void **)getRealOffset(typeRva);
    if (!object_new || !slot) return nullptr;
    uintptr_t raw = (uintptr_t)(*slot);
    if ((raw & 1u) || raw < 0x100000000ULL) {
        void (*resolve)(void **) = (void (*)(void **))getRealOffset(OFF_il2cpp_resolve_typeinfo);
        if (!resolve) return nullptr;
        resolve(slot);
        raw = (uintptr_t)(*slot);
        if ((raw & 1u) || raw < 0x100000000ULL) return nullptr;
    }
    void *obj = nullptr;
    @try { obj = object_new(*slot); } @catch (...) { return nullptr; }
    if (!obj) return nullptr;
    if (ctorRva) {
        void (*ctor)(void *) = (void (*)(void *))getRealOffset(ctorRva);
        if (!ctor) return nullptr;
        @try { ctor(obj); } @catch (...) { return nullptr; }
    }
    return obj;
}

static Vector3 WotaxCameraMain(void *player) {
    if (!player || !game_sdk) return Vector3::zero();
    void *camTF = *(void **)((uint64_t)player + OFF_Player_MainCameraTransform_Alt);
    if (!camTF) return Vector3::zero();
    return game_sdk->get_position(camTF);
}

static void *WotaxGetGameObject(void *p) {
    if (!p) return nullptr;
    return ((void *(*)(void *))getRealOffset(OFF_get_gameObject))(p);
}

static void *WotaxGetHeadCollider(void *p) {
    if (!p) return nullptr;
    return ((void *(*)(void *))getRealOffset(OFF_get_HeadCollider))(p);
}

static Vector3 WotaxEspFootPos(void *enemy) {
    return getPosition(enemy);
}

static Vector3 WotaxEspHeadPos(void *enemy, float headOffset) {
    return WotaxEspFootPos(enemy) + Vector3(0, headOffset, 0);
}

class WotaxLos {
public:
    static Vector3 Transform_GetPosition(void *tf) {
        Vector3 out = Vector3::zero();
        void (*fn)(void *, Vector3 *) = (void (*)(void *, Vector3 *))getRealOffset(OFF_Transform_GetPosition);
        fn(tf, &out);
        return out;
    }
    static bool Physics_Raycast(Vector3 a, Vector3 b, unsigned int layer, void *col) {
        bool (*fn)(Vector3, Vector3, unsigned int, void *) =
            (bool (*)(Vector3, Vector3, unsigned int, void *))getRealOffset(OFF_Physics_Raycast);
        return fn(a, b, layer, col);
    }
    static bool isVisible(void *enemy) {
        if (!enemy || !game_sdk) return false;
        void *cam = game_sdk->get_camera();
        if (!cam) return false;
        void *camTF = game_sdk->Component_GetTransform(cam);
        void *hc = WotaxGetHeadCollider(enemy);
        if (!camTF || !hc) return false;
        void *hcTF = game_sdk->Component_GetTransform(hc);
        if (!hcTF) return false;
        void *hitObj = NULL;
        Vector3 Camera = Transform_GetPosition(camTF);
        Vector3 Target = Transform_GetPosition(hcTF);
        return !Physics_Raycast(Camera, Target, 12, &hitObj);
    }
};

// ============================================================
//  AIMKILL MAIN FUNCTION (kima howa — ma-tbeddlouch)
// ============================================================
static bool g_inAimkillWotax = false;
static void TAimkillTestV2() {
    if (!Vars.AimkillTestV2 || !game_sdk) return;
    if (!iOS_InActiveMatch()) return;
    if (g_inAimkillWotax) return;
    g_inAimkillWotax = true;

    @try {
        static void *(*GetWeaponFn)(void *)   = nullptr;
        static int   (*WeaponKindFn)(void *)   = nullptr;
        static void *(*MakeMsgFn)(void *)      = nullptr;
        static uint32_t (*ToUIntFn)(void *)    = nullptr;
        static void  (*StartFiringFn)(void *, void *) = nullptr;
        static void  (*StopFireFn)(void *, void *)    = nullptr;
        static void *(*GetAimingFn)(void *, void *)   = nullptr;
        static void *(*BuildCheckFn)(void *, void *, void *, int, void *) = nullptr;
        static void  (*ApplyCheckFn)(void *, void *, uint32_t) = nullptr;
        static void *(*PackVec3Fn)(Il2CppVec3HFA, void *) = nullptr;
        static void *(*SimTimerFn)(void *)     = nullptr;
        static float (*RealTimeFn)(void *)     = nullptr;
        static bool  (*SendFn)(uint32_t, void *, uint8_t, bool) = nullptr;

        if (!GetWeaponFn) {
            GetWeaponFn   = (void *(*)(void *))getRealOffset(OFF_GetWeaponOnHand);
            WeaponKindFn  = (int (*)(void *))getRealOffset(OFF_Weapon_KBIFKMJODNA);
            MakeMsgFn     = (void *(*)(void *))getRealOffset(OFF_Weapon_MakeTakeDamageMsg);
            ToUIntFn      = (uint32_t (*)(void *))getRealOffset(OFF_PlayerID_ToUInt);
            StartFiringFn = (void (*)(void *, void *))getRealOffset(OFF_StartFiring);
            StopFireFn    = (void (*)(void *, void *))getRealOffset(OFF_StopFire);
            GetAimingFn   = (void *(*)(void *, void *))getRealOffset(OFF_GKHECDLGAJA);
            BuildCheckFn  = (void *(*)(void *, void *, void *, int, void *))getRealOffset(OFF_Weapon_BuildCheck);
            ApplyCheckFn  = (void (*)(void *, void *, uint32_t))getRealOffset(OFF_Weapon_ApplyCheck);
            PackVec3Fn    = (void *(*)(Il2CppVec3HFA, void *))getRealOffset(OFF_PackVec3);
            SimTimerFn    = (void *(*)(void *))getRealOffset(OFF_SimTimer);
            RealTimeFn    = (float (*)(void *))getRealOffset(OFF_Time_realtimeSinceStartup);
            SendFn        = (bool (*)(uint32_t, void *, uint8_t, bool))getRealOffset(OFF_GameFacade_Send);
        }

        if (!GetWeaponFn || !ToUIntFn || !GetAimingFn || !BuildCheckFn ||
            !StartFiringFn || !StopFireFn || !MakeMsgFn || !PackVec3Fn ||
            !SendFn || !ApplyCheckFn) {
            g_inAimkillWotax = false;
            return;
        }

        void *localPlayer = Current_Local_Player();
        if (!localPlayer) {
            void *m = game_sdk->Curent_Match();
            if (m) localPlayer = game_sdk->GetLocalPlayer(m);
        }
        void *local = localPlayer;
        if (!local || !WotaxAimKillPtr(local) || game_sdk->get_IsDieing(local) || game_sdk->GetHp(local) <= 0) {
            g_inAimkillWotax = false;
            return;
        }

        void *weaponOnHand = GetWeaponOnHand1(local);
        if (!weaponOnHand) weaponOnHand = GetWeaponFn(local);
        void *weapon = weaponOnHand;
        if (!weapon || !WotaxAimKillPtr(weapon)) {
            g_inAimkillWotax = false;
            return;
        }

        auto players = iOS_GetEntities();
        if (players.empty()) {
            g_inAimkillWotax = false;
            return;
        }
        Vector3 firePos = GetHeadPosition(local);

        ResolveWeaponFireFn();
        if (!original_WeaponFire) {
            g_inAimkillWotax = false;
            return;
        }

        void *hitObjectInfo = *(void **)((uint64_t)local + iOS_HitObjInfo_off);
        if (!hitObjectInfo) {
            g_inAimkillWotax = false;
            return;
        }

        void *data = *(void **)((uintptr_t)weapon + OFF_Weapon_Data);
        if (!WotaxAimKillPtr(data)) {
            g_inAimkillWotax = false;
            return;
        }

        uint32_t weaponId = *(uint32_t *)((uintptr_t)data + OFF_WeaponData_Id);
        uint32_t extra    = *(uint32_t *)((uintptr_t)weapon + OFF_Weapon_Extra);
        if (weaponId < 1 || weaponId > 500) {
            g_inAimkillWotax = false;
            return;
        }
        if (weaponId == 1) extra = 0;

        void *hit = *(void **)((uintptr_t)local + OFF_Player_HitObjectPool);
        if (!WotaxAimKillPtr(hit)) {
            g_inAimkillWotax = false;
            return;
        }

        float delay = Vars.AimKillDelay;
        if (delay < 0.f) delay = 0.f;
        if (delay > 1.f) delay = 1.f;
        int burst = Vars.AimKillBurst; if (burst < 1) burst = 1; if (burst > 10) burst = 10;
        int swapN = Vars.AimKillSwap;  if (swapN < 1) swapN = 1; if (swapN > 10) swapN = 10;

        static double s_wotaxAimKillReadyAt = 0.0;
        const double nowSec = std::chrono::duration<double>(
            std::chrono::steady_clock::now().time_since_epoch()).count();
        if (delay > 0.0005f && nowSec < s_wotaxAimKillReadyAt) {
            g_inAimkillWotax = false;
            return;
        }

        Vector3 origin = WotaxCameraMain(local);
        if (origin == Vector3::zero()) origin = firePos;
        if (origin == Vector3::zero()) {
            g_inAimkillWotax = false;
            return;
        }

        int numPlayers = (int)players.size();
        if (numPlayers <= 0 || numPlayers > 200) {
            g_inAimkillWotax = false;
            return;
        }

        struct Shot { void *enemy, *col, *go; Vector3 head; float dist; };
        Shot shots[8]; int n = 0;

        for (int i = 0; i < numPlayers; i++) {
            void *e = players[i];
            if (!e || !WotaxAimKillPtr(e) || e == local) continue;
            if (game_sdk->get_isLocalTeam(e))       continue;

            // ─── Target Ignore Conditions (StartAimKillSend / Fake ESP filters) ───
            if (game_sdk->get_IsDieing(e))          continue; // Ignore knocked
            if (game_sdk->GetHp(e) <= 0)            continue; // Ignore dead
            if (!iOS_IsPullTargetValid(e))          continue; // Ignore fake ESP / invalid bones / null head node

            // ─── Weapon Range Check ───
            if (!isEnemyInRangeWeapon(local, e, weapon)) continue;

            // ─── Visibility Check: Don't shoot if hidden behind obstacle ───
            if (!iOS_isVisible(e) && !tanghinh::isVisible(e) && !WotaxLos::isVisible(e)) {
                continue;
            }

            void *col = tanghinh::Player_GetHeadCollider(e);
            if (!col) col = WotaxGetHeadCollider(e);
            if (!WotaxAimKillPtr(col)) continue;

            void *go = get_gameObject(col);
            if (!go) go = WotaxGetGameObject(col);
            if (!go) continue;

            void *colTf = game_sdk->Component_GetTransform(col);
            if (!colTf) continue;

            Vector3 head = game_sdk->get_position(colTf);
            if (head == Vector3::zero()) continue;

            float dx = head.x - origin.x, dy = head.y - origin.y, dz = head.z - origin.z;
            float dist = sqrtf(dx*dx + dy*dy + dz*dz);
            if (dist < 0.3f || dist > 100.0f) continue; // Max 100m strict limit (GetClosestEnemy range)

            Shot s = { e, col, go, head, dist };
            if (n < 8) shots[n++] = s;
            else {
                int far = 0;
                for (int k = 1; k < 8; k++) if (shots[k].dist > shots[far].dist) far = k;
                if (dist < shots[far].dist) shots[far] = s;
            }
        }
        if (n <= 0) {
            g_inAimkillWotax = false;
            return;
        }

        // ─── Priority: Sort by closest enemy (GetClosestEnemy priority) ───
        for (int i = 0; i < n - 1; i++) {
            for (int j = i + 1; j < n; j++) {
                if (shots[j].dist < shots[i].dist) {
                    Shot tmp = shots[i];
                    shots[i] = shots[j];
                    shots[j] = tmp;
                }
            }
        }

        uint32_t tick = 0;
        if (SimTimerFn) {
            void *timer = SimTimerFn(nullptr);
            if (WotaxAimKillPtr(timer))
                tick = *(uint32_t *)((uintptr_t)timer + OFF_TimeService_TickCount);
        }
        float shotTime   = RealTimeFn ? RealTimeFn(nullptr) : 0.f;
        uint32_t shooterId = ToUIntFn((void *)((uintptr_t)local + OFF_Player_PlayerID));
        if (WeaponKindFn) WeaponKindFn(weapon);

        bool executed = false;
        for (int i = 0; i < n; i++) {
            Shot &s = shots[i];

            for (int shot = 0; shot < burst; shot++) {
                // ─── Real-time checks: If Local Player knocked/dead -> STOP IMMEDIATELY & RESET ───
                if (!local || game_sdk->get_IsDieing(local) || game_sdk->GetHp(local) <= 0) {
                    AimkillEndAimReadFocus();
                    StopFireFn(local, weapon);
                    g_inAimkillWotax = false;
                    return;
                }

                // ─── Target verification: Don't send packet if target knocked, dead, or invalid (Fake ESP) ───
                if (!s.enemy || !WotaxAimKillPtr(s.enemy))  break;
                if (game_sdk->get_IsDieing(s.enemy))        break;
                if (!iOS_IsPullTargetValid(s.enemy))        break;
                int hp = game_sdk->GetHp(s.enemy);
                if (hp <= 0)                                break;

                // ─── Distance Check: Strict 100m limit ───
                if (s.dist > 100.0f)                        break;

                // ─── Visibility check: If target is not visible, DO NOT SEND PACKET ───
                if (!iOS_isVisible(s.enemy) && !tanghinh::isVisible(s.enemy) && !WotaxLos::isVisible(s.enemy)) break;

                // ─── Weapon Range check: If target moves out of range, DO NOT SEND PACKET ───
                if (!isEnemyInRangeWeapon(local, s.enemy, weapon)) break;

                void *colTf = game_sdk->Component_GetTransform(s.col);
                if (!colTf) break;
                Vector3 head = game_sdk->get_position(colTf);
                if (head == Vector3::zero()) break;

                float dx = head.x - origin.x, dy = head.y - origin.y, dz = head.z - origin.z;
                float dist = sqrtf(dx*dx + dy*dy + dz*dz);
                if (dist < 0.3f || dist > 100.0f) {
                    AimkillEndAimReadFocus();
                    StopFireFn(local, weapon);
                    break;
                }
                float inv = 1.f / dist;

                uint32_t targetId = ToUIntFn((void *)((uintptr_t)s.enemy + OFF_Player_PlayerID));
                if (targetId == 0 || targetId == shooterId) break;

                *(void **)((uintptr_t)hit + 0x18) = s.go;
                *(void **)((uintptr_t)hit + 0x20) = s.col;
                float *v28 = (float *)((uintptr_t)hit + 0x28);
                float *v34 = (float *)((uintptr_t)hit + 0x34);
                float *v40 = (float *)((uintptr_t)hit + 0x40);
                v28[0] = head.x; v28[1] = head.y; v28[2] = head.z;
                v34[0] = v40[0] = dx * inv;
                v34[1] = v40[1] = dy * inv;
                v34[2] = v40[2] = dz * inv;

                void *msg = MakeMsgFn(local);
                if (!WotaxAimKillPtr(msg)) {
                    AimkillEndAimReadFocus();
                    StopFireFn(local, weapon);
                    break;
                }
                *(uint32_t *)((uintptr_t)msg + 0x14) = targetId;
                *(uint16_t *)((uintptr_t)msg + 0x18) = 0;
                *(uint16_t *)((uintptr_t)msg + 0x1A) = 0;
                *(uint32_t *)((uintptr_t)msg + 0x1C) = (uint32_t)hp;
                *(uint32_t *)((uintptr_t)msg + 0x20) = shooterId;
                *(int32_t  *)((uintptr_t)msg + 0x24) = (int32_t)weaponId;
                *(uint32_t *)((uintptr_t)msg + 0x28) = extra;
                *(uint8_t  *)((uintptr_t)msg + 0x2C) = 1;
                *(uint32_t *)((uintptr_t)msg + 0x30) = tick;
                *(float    *)((uintptr_t)msg + 0x54) = 1.f;
                *(uint64_t *)((uintptr_t)msg + 0x58) = 0;
                *(float    *)((uintptr_t)msg + 0x70) = shotTime;

                Il2CppVec3HFA a = { origin.x, origin.y, origin.z };
                Il2CppVec3HFA b = { head.x, head.y, head.z };
                void *posA = PackVec3Fn(a, nullptr);
                void *posB = PackVec3Fn(b, nullptr);
                if (!WotaxAimKillPtr(posA) || !WotaxAimKillPtr(posB)) {
                    AimkillEndAimReadFocus();
                    StopFireFn(local, weapon);
                    break;
                }
                *(void **)((uintptr_t)msg + 0x38) = posA;
                *(void **)((uintptr_t)msg + 0x40) = posB;

                StartFiringFn(local, weapon);

                AimkillBeginAimReadFocus(local, origin, head);
                SendUdpSyncAimRotation(origin, head);

                GetAimingFn(local, hit);

                void *checks = BuildCheckFn(weapon, s.enemy, s.col, 0, nullptr);
                if (!WotaxAimKillPtr(checks)) {
                    AimkillEndAimReadFocus();
                    StopFireFn(local, weapon);
                    break;
                }
                int listSize = *(int *)((uintptr_t)checks + 0x18);
                if (listSize <= 0) {
                    AimkillEndAimReadFocus();
                    StopFireFn(local, weapon);
                    break;
                }

                // ─── FINAL SAFETY GUARD: Verify distance, visibility, knocked, and weapon range before sending packet ───
                if (game_sdk->get_IsDieing(local) || game_sdk->GetHp(local) <= 0) {
                    AimkillEndAimReadFocus();
                    StopFireFn(local, weapon);
                    g_inAimkillWotax = false;
                    return;
                }
                if (game_sdk->get_IsDieing(s.enemy) || game_sdk->GetHp(s.enemy) <= 0) {
                    AimkillEndAimReadFocus();
                    StopFireFn(local, weapon);
                    break;
                }
                if (dist > 100.0f) {
                    AimkillEndAimReadFocus();
                    StopFireFn(local, weapon);
                    break;
                }
                if (!iOS_isVisible(s.enemy) && !tanghinh::isVisible(s.enemy) && !WotaxLos::isVisible(s.enemy)) {
                    AimkillEndAimReadFocus();
                    StopFireFn(local, weapon);
                    break;
                }
                if (!isEnemyInRangeWeapon(local, s.enemy, weapon)) {
                    AimkillEndAimReadFocus();
                    StopFireFn(local, weapon);
                    break;
                }

                *(void **)((uintptr_t)msg + 0x48) = checks;
                ApplyCheckFn(weapon, checks, targetId);

                // Send the damage packet only if all conditions passed
                SendFn(106, msg, 2, false);

                void *weaponNow = GetWeaponFn(local);
                uint32_t extraNow = extra;
                if (WotaxAimKillPtr(weaponNow)) {
                    extraNow = *(uint32_t *)((uintptr_t)weaponNow + OFF_Weapon_Extra);
                    if (weaponId == 1) extraNow = 0;
                }
                for (int sw = 0; sw < swapN; sw++) {
                    if (game_sdk->get_IsDieing(local) || game_sdk->GetHp(local) <= 0) break;
                    if (game_sdk->get_IsDieing(s.enemy) || game_sdk->GetHp(s.enemy) <= 0) break;
                    void *handMsg = WotaxAimKill_New(OFF_InvOnHand_TypeInfo, OFF_InvOnHand_ctor);
                    if (!WotaxAimKillPtr(handMsg)) break;
                    *(uint32_t *)((uintptr_t)handMsg + 0x14) = shooterId;
                    *(uint32_t *)((uintptr_t)handMsg + 0x18) = extraNow;
                    SendFn(108, handMsg, 2, false);
                }

                AimkillEndAimReadFocus();
                StopFireFn(local, weapon);
                executed = true;
            }
            if (executed) break;
        }

        if (delay > 0.0005f)
            s_wotaxAimKillReadyAt = nowSec + (double)delay;

        g_inAimkillWotax = false;
    } @catch (...) {
        g_inAimkillWotax = false;
    }
}

// ============================================================
//  🎡 TELEPORT TO CLOSEST WHEEL / TIRE TRAMPOLINE
// ============================================================
static void RunTeleportWheel() {
    if (!Vars.TeleportWheel || !game_sdk) return;
    if (!iOS_InActiveMatch()) return;

    @try {
        void* match = game_sdk->Curent_Match();
        if (!match) return;

        void* local = game_sdk->GetLocalPlayer(match);
        if (!local) return;
        if (game_sdk->get_IsDieing(local) || game_sdk->GetHp(local) <= 0) return;

        void* localTF = game_sdk->Component_GetTransform(local);
        if (!localTF) return;

        Vector3 localPos = Transform_INTERNAL_GetPosition(localTF);
        if (localPos == Vector3::zero()) return;

        Vector3 closestWheelPos = Vector3::zero();
        float shortestDist = 99999.0f;
        bool found = false;

        // 1. Search in local player registered Human Tires list (offset 0xB78)
        monoList<void**>* localTires = *(monoList<void**>**)((uintptr_t)local + 0xB78);
        if (localTires && localTires->getItems()) {
            int count = localTires->getSize();
            for (int i = 0; i < count && i < 100; i++) {
                void* tire = localTires->getItems()[i];
                if (!tire) continue;
                void* tireTF = game_sdk->Component_GetTransform(tire);
                if (!tireTF) continue;
                Vector3 pos = Transform_INTERNAL_GetPosition(tireTF);
                if (pos == Vector3::zero()) continue;
                float d = Vector3::Distance(localPos, pos);
                if (d < shortestDist) {
                    shortestDist = d;
                    closestWheelPos = pos;
                    found = true;
                }
            }
        }

        // 2. Search in all match players' nearby tires (offset 0xB78)
        monoList<void **> *players = ((monoList<void **>* (*)(void*))getRealOffset(
            (uintptr_t)(uint64_t)0x5E8B3DC
        ))(match);
        if (players && players->getItems()) {
            int numPlayers = players->getSize();
            for (int i = 0; i < numPlayers && i < 100; i++) {
                void* p = players->getItems()[i];
                if (!p) continue;
                monoList<void**>* pTires = *(monoList<void**>**)((uintptr_t)p + 0xB78);
                if (pTires && pTires->getItems()) {
                    int pCount = pTires->getSize();
                    for (int j = 0; j < pCount && j < 50; j++) {
                        void* tire = pTires->getItems()[j];
                        if (!tire) continue;
                        void* tireTF = game_sdk->Component_GetTransform(tire);
                        if (!tireTF) continue;
                        Vector3 pos = Transform_INTERNAL_GetPosition(tireTF);
                        if (pos == Vector3::zero()) continue;
                        float d = Vector3::Distance(localPos, pos);
                        if (d < shortestDist) {
                            shortestDist = d;
                            closestWheelPos = pos;
                            found = true;
                        }
                    }
                }
            }
        }

        // 3. Current Human Tire fallback (getter RVA 0x563BB64)
        if (!found) {
            typedef void* (*GetCurrentTireFn_t)(void*);
            static GetCurrentTireFn_t getCurTire = (GetCurrentTireFn_t)getRealOffset(0x5B21D1C);
            if (getCurTire) {
                void* curTire = getCurTire(local);
                if (curTire) {
                    void* curTF = game_sdk->Component_GetTransform(curTire);
                    if (curTF) {
                        Vector3 pos = Transform_INTERNAL_GetPosition(curTF);
                        if (pos != Vector3::zero()) {
                            closestWheelPos = pos;
                            found = true;
                        }
                    }
                }
            }
        }

        // 4. Perform instant teleport to the closest wheel
        if (found && closestWheelPos != Vector3::zero()) {
            Vector3 target = closestWheelPos;
            target.y += Vars.TeleportWheelHeightOffset;
            Transform_INTERNAL_SetPosition(localTF, Vvector3(target.x, target.y, target.z));
            Vars.TeleportWheel = false; // Reset one-shot
        }

    } @catch (...) {
        Vars.TeleportWheel = false;
    }
}


