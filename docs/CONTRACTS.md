# Contract index

| Contract | Version | Where | Ticket |
|---|---|---|---|
| Asset manifest | 1 | `src/shared/Core/AssetManifest.luau` (the validator is the schema), `assets/manifest.json` | M00-A03 |
| Startup, lifecycle, content IDs | 1 | `docs/contracts/services.md`, `src/shared/Definitions/Ids.luau` | M01-A01 |
| Source ownership / sync boundaries | 1 | `default.project.json`, ADR 0001 | M00-A02 |
| RigV1 | 1 (draft until M01-A05) | `docs/contracts/rig.md`, `src/shared/Definitions/RigV1.luau` | M01-A02 |
| MapV1 | not written | planned `docs/contracts/map.md` | M01-A05 |
| NetV1 | 1 (draft until M01-A05) | `docs/contracts/networking.md`, `src/shared/Definitions/NetV1.luau` | M01-A04 |
| Data, UI, effects | not written | planned under `docs/contracts/` | Phases 4, 7, 8 |

Changing a contract needs an ADR and both developers' review.
