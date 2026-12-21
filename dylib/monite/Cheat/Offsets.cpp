// Offsets.cpp — FFTH 1.135.1 (OB56) method RVAs, migrated from the OB55
// table (see ../OFFSETS-OB55-to-OB56.md). Values below 0x100000 are field
// offsets: layout-stable, still unverified on device.
#include "Offsets.hpp"

uintptr_t Offsets::get_main = 0x8d444b8;
uintptr_t Offsets::get_transform = 0x8d9aa20;
uintptr_t Offsets::get_transformNode = 0x714d934;
uintptr_t Offsets::WorldToViewpoint = 0x8d43ac4;
uintptr_t Offsets::get_position = 0x8da9f3c;
uintptr_t Offsets::Team = 0x5b3d6fc;
uintptr_t Offsets::Local = 0x5ada6f0;
uintptr_t Offsets::get_HP = 0x5b93e38;
uintptr_t Offsets::get_maxHP = 0x5af5b4c;
uintptr_t Offsets::get_IsDieing = 0x5b03378;
uintptr_t Offsets::get_IsVisible = 0x5b21214;
uintptr_t Offsets::GetLocalPlayer = 0x5e5b124;
uintptr_t Offsets::CurrentMatch = 0x5db7f50;
uintptr_t Offsets::Camera_main = 0x8d444b8;
uintptr_t Offsets::GetRotation = 0x8daa22c;
uintptr_t Offsets::get_isLocalTeam = 0x5b3d6fc;
uintptr_t Offsets::get_IsSighting = 0x5b0f4bc;
uintptr_t Offsets::get_IsFiring = 0x5b05490;
uintptr_t Offsets::WorldToScreenPoint = 0x8d43dc4;
uintptr_t Offsets::GetHeadPositions = 0x5bb5d34;
uintptr_t Offsets::Component_GetTransform = 0x8d9aa20;
uintptr_t Offsets::GetForward = 0x8daa85c;
uintptr_t Offsets::Player_GetHeadCollider = 0x5b1a3a8;
uintptr_t Offsets::Transform_GetPosition = 0x8da9f3c;
uintptr_t Offsets::GetAnimator = 0;
uintptr_t Offsets::Physics_Raycast = 0x8e12f68;
uintptr_t Offsets::set_aim = 0x5b1c3e0;
uintptr_t Offsets::HipPosition = 0x6A8;
uintptr_t Offsets::LeftShoulderPosition = 0x708;
uintptr_t Offsets::RightShoulderPosition = 0x710;
uintptr_t Offsets::LeftAnklePosition = 0x6D8;
uintptr_t Offsets::RightAnklePosition = 0x6E0;
uintptr_t Offsets::LeftToePosition = 0x6E8;
uintptr_t Offsets::RightToePosition = 0x6F0;
uintptr_t Offsets::LeftHandPosition = 0x720;
uintptr_t Offsets::RightHandPosition = 0x718;
uintptr_t Offsets::RightForeArmPosition = 0x728;
uintptr_t Offsets::LeftForeArmPosition = 0x730;
uintptr_t Offsets::CameraMain = 0x3E8;
uintptr_t Offsets::IsClientBot = 0x4A0;
uintptr_t Offsets::IsAvatarInit = 0x4C0;
uintptr_t Offsets::MatchPlayers = 0x148;
uintptr_t Offsets::Transform_INTERNAL_SetPosition = 0x8daa078;
uintptr_t Offsets::get_IsWalking = 0x5b20900;
uintptr_t Offsets::get_IsCrouching = 0x5af7acc;
uintptr_t Offsets::get_InPhysicFreeze = 0x5b1de94;
uintptr_t Offsets::IsInVehicle = 0x5b03640;
uintptr_t Offsets::LocalPlayerID = 0xE0;
uintptr_t Offsets::TracePlayerID = 0;
uintptr_t Offsets::LocalPlayer = 0xD8;
uintptr_t Offsets::LocalObserver = 0x100;
uintptr_t Offsets::LocalSpectator = 0x108;
uintptr_t Offsets::ObserverIsInited = 0;
uintptr_t Offsets::SpectatorIsInited = 0;
uintptr_t Offsets::IsObserverTarget = 0;
uintptr_t Offsets::IsPendingRevive = 0xA6C;

uintptr_t Offsets::IsFiringPlayer = 0x5b05490;
uintptr_t Offsets::GetWeaponOnHand = 0x5af9898;
uintptr_t Offsets::Alloc = 0;
uintptr_t Offsets::AllocCopyFrom = 0;
uintptr_t Offsets::GetItemDataID = 0;
uintptr_t Offsets::GetDamage = 0;
uintptr_t Offsets::GetplayerID = 0;
uintptr_t Offsets::TransformNode = 0x714d934;
uintptr_t Offsets::get_gameObject = 0x8d9aa70;
uintptr_t Offsets::get_HeadCollider = 0x5b1a3a8;
uintptr_t Offsets::get_sharedMaterial = 0;
uintptr_t Offsets::GenerateCheckParams = 0;
uintptr_t Offsets::GetAimingAttackableEntity = 0;
uintptr_t Offsets::Player_TakeDamage = 0x5b923dc;
uintptr_t Offsets::GameFacade_Send = 0x5dc3244;
uintptr_t Offsets::PlayerID_op_Implicit = 0;
uintptr_t Offsets::CurrentGameSimulationTimer = 0;
uintptr_t Offsets::GetCheckData = 0;
uintptr_t Offsets::PackVector3Pos = 0;
uintptr_t Offsets::get_CurHP = 0x5b93e38;
uintptr_t Offsets::DPPPFBHIHJA = 0;
uintptr_t Offsets::get_realtimeSinceStartup = 0x8da5150;

uintptr_t Offsets::Class_RUDP_CHANGE_INVENTORY_ON_HAND_c = 0;
uintptr_t Offsets::ChangeInventoryOnHand = 0;

uintptr_t Offsets::Class_message_StartFiring_c = 0;
uintptr_t Offsets::Player_StartFiring_Internal = 0;

uintptr_t Offsets::Message_Common_Ctor = 0;

uintptr_t Offsets::List_Add_Float = 0;
uintptr_t Offsets::List_Add_RuntimeType = 0;
uintptr_t Offsets::List_Clear_Float = 0;
uintptr_t Offsets::List_Clear_RuntimeType = 0;

uintptr_t Offsets::Weapon_GetScatterNum = 0;
uintptr_t Offsets::Weapon_InitWarmup = 0;
uintptr_t Offsets::DamageMessage_Ctor = 0;
uintptr_t Offsets::StopFire = 0x5b9b590;

uintptr_t Offsets::Player_AimQuaternion = 0x614;
uintptr_t Offsets::Player_AimCounter = 0x810;

uintptr_t Offsets::Match_State = 0xCC;
uintptr_t Offsets::HeadPosition = 0x6A0;
uintptr_t Offsets::Weapon_CheckParams = 0;

uintptr_t Offsets::LocalPlayer_PlayerAttributes = 0x768;
uintptr_t Offsets::PlayerAttributes_DamageModule = 0;

uintptr_t Offsets::GetHipTF = 0x5bb5ee4;
uintptr_t Offsets::Weapon_GetType = 0;
uintptr_t Offsets::LocalPlayer_PlayerID2 = 0;
uintptr_t Offsets::IsFalling = 0x5b1c17c;
uintptr_t Offsets::get_CurrentLocalPlayer = 0x5db83e4;
uintptr_t Offsets::Transform_INTERNAL_GetPosition = 0x8da9fa0;

uintptr_t Offsets::GetNickname = 0x5b15af4;
uintptr_t Offsets::NeckPosition = 0x6B0;
uintptr_t Offsets::Player_AnimSystem = 0x760;
uintptr_t Offsets::RaycastHit_GetCollider = 0x8e1eec8;
uintptr_t Offsets::IsLocalObservered = 0x5af7b8c;
uintptr_t Offsets::SilentAim_VTableMethod = 0x5C59B94;
