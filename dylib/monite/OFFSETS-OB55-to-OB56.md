# Offset migration OB55 → OB56

| symbol | kind | old | new | how |
|---|---|---|---|---|
| `get_main` | method | `0x8cff0b4` `UnityEngine.Camera$$get_main` | `0x8d444b8` | exact name+signature |
| `get_transform` | method | `0x8d59c2c` `UnityEngine.Component$$get_transform` | `0x8d9aa20` | exact name+signature |
| `get_transformNode` | method | `0x6b4964c` `GCommon.TransformNode$$get_transform` | `0x714d934` | exact name+signature |
| `WorldToViewpoint` | method | `0x8cfe6c0` `UnityEngine.Camera$$WorldToViewportPoint` | `0x8d43ac4` | exact name+signature |
| `get_position` | method | `0x8d6c1ec` `UnityEngine.Transform$$get_position` | `0x8da9f3c` | exact name+signature |
| `Team` | method | `0x5655f1c` `COW.GamePlay.Player$$IsLocalTeammate` | `0x5b3d6fc` | unique name (signature changed) |
| `Local` | method | `0x55fbd24` `COW.GamePlay.Player$$IsLocalPlayer` | `0x5ada6f0` | exact name+signature |
| `get_HP` | method | `0x56aa7c8` `COW.GamePlay.Player$$get_CurHP` | `0x5b93e38` | exact name+signature |
| `get_maxHP` | method | `0x5613110` `COW.GamePlay.Player$$get_MaxHP` | `0x5af5b4c` | exact name+signature |
| `get_IsDieing` | method | `0x561c768` `COW.GamePlay.Player$$get_IsDieing` | `0x5b03378` | exact name+signature |
| `get_IsVisible` | method | `0x563b10c` `COW.GamePlay.Player$$IsVisible` | `0x5b21214` | exact name+signature |
| `GetLocalPlayer` | method | `0x5969054` `COW.GamePlay.JMAGGLCNGIG$$IKKLCLKFBHM` | `0x5e5b124` | type flow via COW.GamePlay.HGLGCJPLLHH + ordinal 0/2 |
| `CurrentMatch` | method | `0x591b898` `COW.GameFacade$$CurrentMatch` | `0x5db7f50` | unique name (signature changed) |
| `Camera_main` | method | `0x8cff0b4` `UnityEngine.Camera$$get_main` | `0x8d444b8` | exact name+signature |
| `GetRotation` | method | `0x8d6c5b4` `UnityEngine.Transform$$get_rotation` | `0x8daa22c` | exact name+signature |
| `get_isLocalTeam` | method | `0x5655f1c` `COW.GamePlay.Player$$IsLocalTeammate` | `0x5b3d6fc` | unique name (signature changed) |
| `get_IsSighting` | method | `0x5629c84` `COW.GamePlay.Player$$get_IsSighting` | `0x5b0f4bc` | exact name+signature |
| `get_IsFiring` | method | `0x56200f0` `COW.GamePlay.Player$$IsFiring` | `0x5b05490` | exact name+signature |
| `WorldToScreenPoint` | method | `0x8cfe9c0` `UnityEngine.Camera$$WorldToScreenPoint` | `0x8d43dc4` | exact name+signature |
| `GetHeadPositions` | method | `0x56ca948` `COW.GamePlay.Player$$GetHeadTF` | `0x5bb5d34` | exact name+signature |
| `Component_GetTransform` | method | `0x8d59c2c` `UnityEngine.Component$$get_transform` | `0x8d9aa20` | exact name+signature |
| `GetForward` | method | `0x8d6cbe4` `UnityEngine.Transform$$get_forward` | `0x8daa85c` | exact name+signature |
| `Player_GetHeadCollider` | method | `0x5634f3c` `COW.GamePlay.Player$$get_HeadCollider` | `0x5b1a3a8` | exact name+signature |
| `Transform_GetPosition` | method | `0x8d6c1ec` `UnityEngine.Transform$$get_position` | `0x8da9f3c` | exact name+signature |
| `Physics_Raycast` | method | `0x8de4fdc` `UnityEngine.Physics$$Raycast` | `0x8e12f68` | exact name+signature |
| `set_aim` | method | `0x5636f80` `COW.GamePlay.Player$$SetAimRotation` | `0x5b1c3e0` | unique name (signature changed) |
| `HipPosition` | field | `0x6a8` | — | field offset — assumed stable, verify against dump.cs |
| `LeftShoulderPosition` | field | `0x708` | — | field offset — assumed stable, verify against dump.cs |
| `RightShoulderPosition` | field | `0x710` | — | field offset — assumed stable, verify against dump.cs |
| `LeftAnklePosition` | field | `0x6d8` | — | field offset — assumed stable, verify against dump.cs |
| `RightAnklePosition` | field | `0x6e0` | — | field offset — assumed stable, verify against dump.cs |
| `LeftToePosition` | field | `0x6e8` | — | field offset — assumed stable, verify against dump.cs |
| `RightToePosition` | field | `0x6f0` | — | field offset — assumed stable, verify against dump.cs |
| `LeftHandPosition` | field | `0x720` | — | field offset — assumed stable, verify against dump.cs |
| `RightHandPosition` | field | `0x718` | — | field offset — assumed stable, verify against dump.cs |
| `RightForeArmPosition` | field | `0x728` | — | field offset — assumed stable, verify against dump.cs |
| `LeftForeArmPosition` | field | `0x730` | — | field offset — assumed stable, verify against dump.cs |
| `CameraMain` | field | `0x3e8` | — | field offset — assumed stable, verify against dump.cs |
| `IsClientBot` | field | `0x4a0` | — | field offset — assumed stable, verify against dump.cs |
| `IsAvatarInit` | field | `0x4c0` | — | field offset — assumed stable, verify against dump.cs |
| `MatchPlayers` | field | `0x148` | — | field offset — assumed stable, verify against dump.cs |
| `Transform_INTERNAL_SetPosition` | method | `0x8d6c328` `UnityEngine.Transform$$set_position_Injected` | `0x8daa078` | exact name+signature |
| `get_IsWalking` | method | `0x563aa0c` `COW.GamePlay.Player$$get_IsWalking` | `0x5b20900` | exact name+signature |
| `get_IsCrouching` | method | `0x5614f0c` `COW.GamePlay.Player$$IsCrouching` | `0x5af7acc` | exact name+signature |
| `get_InPhysicFreeze` | method | `0x5638640` `COW.GamePlay.Player$$get_InPhysicFreeze` | `0x5b1de94` | exact name+signature |
| `IsInVehicle` | method | `0x561ca30` `COW.GamePlay.Player$$IsInVehicle` | `0x5b03640` | exact name+signature |
| `LocalPlayerID` | field | `0xe0` | — | field offset — assumed stable, verify against dump.cs |
| `LocalPlayer` | field | `0xd8` | — | field offset — assumed stable, verify against dump.cs |
| `LocalObserver` | field | `0x100` | — | field offset — assumed stable, verify against dump.cs |
| `LocalSpectator` | field | `0x108` | — | field offset — assumed stable, verify against dump.cs |
| `IsPendingRevive` | field | `0xa6c` | — | field offset — assumed stable, verify against dump.cs |
| `IsFiringPlayer` | method | `0x56200f0` `COW.GamePlay.Player$$IsFiring` | `0x5b05490` | exact name+signature |
| `GetWeaponOnHand` | method | `0x5616118` `COW.GamePlay.Player$$GetWeaponOnHand` | `0x5af9898` | unique name (signature changed) |
| `TransformNode` | method | `0x6b4964c` `GCommon.TransformNode$$get_transform` | `0x714d934` | exact name+signature |
| `get_gameObject` | method | `0x8d59c7c` `UnityEngine.Component$$get_gameObject` | `0x8d9aa70` | exact name+signature |
| `get_HeadCollider` | method | `0x5634f3c` `COW.GamePlay.Player$$get_HeadCollider` | `0x5b1a3a8` | exact name+signature |
| `Player_TakeDamage` | method | `0x56a8c10` `COW.GamePlay.Player$$TakeDamage` | `0x5b923dc` | overload by return type + arg count |
| `GameFacade_Send` | method | `0x5926d78` `COW.GameFacade$$Send` | `0x5dc3244` | exact name+signature |
| `get_CurHP` | method | `0x56aa7c8` `COW.GamePlay.Player$$get_CurHP` | `0x5b93e38` | exact name+signature |
| `get_realtimeSinceStartup` | method | `0x8d667ec` `UnityEngine.Time$$get_realtimeSinceStartup` | `0x8da5150` | exact name+signature |
| `StopFire` | method | `0x56b1618` `COW.GamePlay.Player$$StopFire` | `0x5b9b590` | unique name (signature changed) |
| `Player_AimQuaternion` | field | `0x614` | — | field offset — assumed stable, verify against dump.cs |
| `Player_AimCounter` | field | `0x810` | — | field offset — assumed stable, verify against dump.cs |
| `Match_State` | field | `0xcc` | — | field offset — assumed stable, verify against dump.cs |
| `HeadPosition` | field | `0x6a0` | — | field offset — assumed stable, verify against dump.cs |
| `LocalPlayer_PlayerAttributes` | field | `0x768` | — | field offset — assumed stable, verify against dump.cs |
| `GetHipTF` | method | `0x56caaf8` `COW.GamePlay.Player$$GetHipTF` | `0x5bb5ee4` | exact name+signature |
| `IsFalling` | method | `0x5636d1c` `COW.GamePlay.Player$$get_InFallingState` | `0x5b1c17c` | exact name+signature |
| `get_CurrentLocalPlayer` | method | `0x591bd2c` `COW.GameFacade$$CurrentLocalPlayer` | `0x5db83e4` | exact name+signature |
| `Transform_INTERNAL_GetPosition` | method | `0x8d6c250` `UnityEngine.Transform$$get_position_Injected` | `0x8da9fa0` | exact name+signature |
| `GetNickname` | method | `0x5630f10` `COW.GamePlay.Player$$get_NickName` | `0x5b15af4` | exact name+signature |
| `NeckPosition` | field | `0x6b0` | — | field offset — assumed stable, verify against dump.cs |
| `Player_AnimSystem` | field | `0x760` | — | field offset — assumed stable, verify against dump.cs |
| `RaycastHit_GetCollider` | method | `0x8df0730` `UnityEngine.RaycastHit$$get_collider` | `0x8e1eec8` | exact name+signature |
| `IsLocalObservered` | method | `0x5614fcc` `COW.GamePlay.Player$$IsLocalObservered` | `0x5af7b8c` | exact name+signature |
| `SilentAim_VTableMethod` | method | `0x5c59b94` | — | unused in dylib source — no need to migrate |

Methods resolved: **48/49**
Field offsets reported for review: **27**
