# Board
Status: BACKLOG, BLOCKED, READY, IN_PROGRESS, REVIEW, MERGED, VERIFIED. Only VERIFIED unblocks integration work.
Acceptance detail: master plan section 15.

| Ticket | Owner | Depends on | Status | Output / acceptance |
|---|---|---|---|---|
| M00-A01 | A | | VERIFIED | Reference audit (`docs/reuse/REFERENCE_AUDIT.md`; Studio assets not inspected) |
| M00-A02 | A | | MERGED | Ownership ADR, plan and agent files |
| M00-A03 | A | | VERIFIED | Pinned tools, scripts, CI, check and build |
| M00-A04 | A | | BLOCKED | Sandbox, sentinel, Rojo and MCP smoke pass. Dev/Asset/User/Stable experiences NOT created (owner) |
| M00-A05 | A | | MERGED | Public repo pushed. @Haripreet2006 invited with write access 2026-12-28, acceptance pending |
| M00-B01 | B | invite accepted | READY | Clean clone, bootstrap, check, Studio playtest on B's machine |
| M00-B02 | B | invite accepted | READY | Blender MCP smoke, LFS round trip, asset permissions |
| M00-B03 | B | M00-B01 | READY | Confirm audit art reuse, onboarding PR |
| M00-A06 | A | B01-B03 | BLOCKED | Review B evidence, mark gate, tag `dev-setup-v1` |
| M01-A01 | A | M00 (or isolated) | REVIEW | Service startup, typed config, IDs; clean play launch |
| M01-A02 | A | M01-A01 | BACKLOG | RigV1 contract, validator, primitive fixture |
| M01-A03 | A | M01-A02 | BACKLOG | Physics test range, dev overlay |
| M01-A04 | A | M01-A01 | BACKLOG | NetV1, state machine, input schema |
| M01-B01 | B | | READY | Visual direction, scale board, silhouette |
| M01-B02 | B | M01-A02 | BACKLOG | Rig test piece, export calibration |
| M01-B03 | B | | READY | Icon/inventory reference audit, theme proposal |
| M01-B04 | B | | READY | Arena graybox sketch |
| M01-A05 | A | M01-A02..B04 | BACKLOG | Freeze RigV1, AssetsV1, MapV1, NetV1 |

Phases 2 to 11: tickets `M02-*` to `M11-*` as listed in the plan; add them here when their phase opens.
