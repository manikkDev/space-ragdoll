# RigV1: the mech template (M01-A02)

Draft until the joint review in M01-A05 freezes it. After that, a change needs an ADR and both developers.
The numbers live in `src/shared/Definitions/RigV1.luau`; this file explains them. Same rig for all three chassis.

## Frame and size
Studs. Ground is y = 0, +X is the mech's right, +Y up, **-Z forward**. Height 8.0 (with the cockpit shell), width 4.7.
Every body is axis aligned with Core at rest (within 1 degree). Sizes and positions within 0.05.

## Hierarchy
```text
Model (PrimaryPart = Bodies.Core; attributes RigVersion=1, ContractVersion="RigV1", ChassisId, AssetKey, Variant)
  Bodies   Core, L/RUpperArm, L/RForearm, L/RThigh, L/RShin, L/RFoot   (11 parts, names are case sensitive)
  Visuals  any parts; each has attribute Body = the body it follows
  Joints   empty in a template: the rig factory fills it (M02-A01)
```
V1 has no separate Torso or Head body: the torso is Core and the cockpit is a visual on it.

## Rules the validator enforces
- Bodies: tag `MechCollider`, unanchored, CanCollide, not Massless, exact size and rest position.
- Visuals: unanchored, CanCollide off, Massless, `Body` set. Weld them with WeldConstraint or Weld.
- No scripts, Constraints or Motor6Ds anywhere, and no parts outside Bodies and Visuals.
- Mounts are Attachments on a body, position within 0.05. Extra attachments are allowed. Orientation is not checked.

## Bodies (size / centre)
| Body | Size x,y,z | Position (left is -x) |
|---|---|---|
| Core | 2.4, 2.4, 1.6 | 0, 4.7, 0 |
| UpperArm | 1.0, 1.25, 0.9 | ±1.85, 4.875, 0 |
| Forearm | 0.9, 1.25, 0.9 | ±1.85, 3.625, 0 |
| Thigh | 0.8, 1.5, 0.8 | ±1.0, 2.75, 0 |
| Shin | 0.7, 1.5, 0.7 | ±1.0, 1.25, 0 |
| Foot | 1.3, 0.5, 1.7 | ±1.0, 0.25, 0 |

## Mounts
| Mount | Body | Position |
|---|---|---|
| PilotMount / CameraTarget | Core | 0, 6.0, 0 / 0, 6.8, 0 |
| BalanceRoot / AimPivot | Core | 0, 4.7, 0 / 0, 5.5, 0 |
| UtilityMount | Core | 0, 5.2, 0.8 |
| L/RShoulderFx | Core | ±1.2, 5.9, 0 |
| WeaponPrimary / WeaponSecondary | RForearm / LForearm | ±1.85, 3.3, -0.45 |
| L/RFootContact | LFoot / RFoot | ±1.0, 0, 0 |

A weapon model carries its own `Muzzle` attachment; it is not part of the rig.

## Joints (built by `Shared/Rig/installJoints`, M02-A01)
Drop-tested unpowered: joint gap at rest 0.002 studs or less, up to 0.33 for an instant on a hard landing.
A limb does not collide with itself or Core; left and right limbs and other mechs do.
| Joint | Type | Pivot | Axis | Degrees |
|---|---|---|---|---|
| Shoulder | BallSocket | ±1.45, 5.5, 0 | down | swing 90, twist ±45 |
| Elbow | Hinge | ±1.85, 4.25, 0 | +X | 0 to 130 |
| Hip | BallSocket | ±1.0, 3.5, 0 | down | swing 60, twist ±20 |
| Knee | Hinge | ±1.0, 2.0, 0 | +X | -120 to 0 |
| Ankle | Hinge | ±1.0, 0.5, 0 | +X | ±30 |

## Checking a model (Developer B)
Select it in Studio and run in the command bar; an empty table means it passes:
```lua
print(require(game.ReplicatedStorage.Shared.Rig.validateModel)(game.Selection:Get()[1]))
```
To make the primitive fixture to build shells around:
```lua
require(game.ReplicatedStorage.Shared.Rig.buildPrimitive)(Vector3.zero).Parent = workspace
```
It is unanchored and has no joints: anchor it before playing.
