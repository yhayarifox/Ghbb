# Hit colliders from the extracted cache_res prefabs (2026-12-19)

Source: `assets.zip` — OB55 `cache_res` AssetBundle JSONs extracted with UABEA
(`assetindexer` + `cache_res`), plus the OB56 `assetindexer` index (OB56 ships no
`cache_res`; the bundle is not present under that name in the OB56 files).

## What is in there

| object | meaning |
|---|---|
| `CapsuleCollider #…` | one per-bone hit capsule |
| `SABoneCollider` | SAColliderBuilder settings that generate the per-bone convex colliders |
| `HitDetectColliderHelper` | marks which body part a collider is |
| `CapsuleHumanSniperCollider` | the big sniper capsule (layer 28) |
| `Male_DTSCollider` / `Female_DTSCollider` | DTS variants |
| `bone_*` | the bone transforms |

## Real capsule numbers

```
m_Radius   0.08092713
m_Height   0.19964722
m_Direction 2
m_Center   (0.0128, 0.0032, 0.0012)
```

So bone capsules are **small** — 8 cm radius, 20 cm height. Any "hitbox
expand" must not assume a 0.3 m floor; the smallest real value is 0.081.

## HitDetectColliderHelper.ColliderType — the body-part map

| value | bones |
|---|---|
| **1** | `bone_Head` |
| **2** | `bone_Hips`, `bone_Hips_Dummy`, `bone_Spine`, `bone_Spine1` |
| **3** | arms, forearms, hands, fingers, clavicles, legs, ankles, toes |
| **13** | `CapsuleHumanSniperCollider` |

Consequence: the game itself tags the head with `ColliderType == 1`. Rewriting
`ColliderType` on the limb helpers to `1` would make every hit report as a head
hit — the next step after the capsule expand, and it needs only an int write on
the helper component (no transform, no hierarchy).

## Where it lives at runtime

`docs/OB55-DUMP-MAP.md`, on `Player`:

- `0x738` Collider, `0x900` Collider,
- `0xB28` CapsuleHuman, `0xB30` CapsuleCollider,
- `0xB58` `List<CapsuleCollider>` — the per-bone capsules above,
- `0x1658` `List<Collider>`.

`Cofi/Core/HitboxCtl.mm` walks `0xB30` + the whole `0xB58` list, discovers the
`m_Radius`/`m_Height` pair once per process (0x3C/0x40 first, then a window
scan), fattens every entry to r=0.60 / h=1.40, and restores the exact original
floats when the toggle goes off.
