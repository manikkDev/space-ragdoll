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
| M01-A01 | A | M00 (or isolated) | MERGED | Service startup, typed config, IDs; clean play launch |
| M01-A02 | A | M01-A01 | MERGED | RigV1 contract, validator, primitive fixture |
| M01-A03 | A | M01-A02 | MERGED | Physics test range, dev overlay |
| M01-A04 | A | M01-A01 | MERGED | NetV1, state machine, input schema |
| M01-B01 | B | | READY | Visual direction, scale board, silhouette |
| M01-B02 | B | M01-A02 | BACKLOG | Rig test piece, export calibration |
| M01-B03 | B | | READY | Icon/inventory reference audit, theme proposal |
| M01-B04 | B | | READY | Arena graybox sketch |
| M01-A05 | A | M01-A02..B04 | BACKLOG | Freeze RigV1, AssetsV1, MapV1, NetV1 |
| M02-A01 | A | M01-A02 | MERGED | Ragdoll constraints, self-collision, drop tests, debug drawing |
| M02-A02 | A | M02-A01 | MERGED | Bounded upright torso, yaw, support; 60 s idle tests |
| M02-A03 | A | M02-A02 | MERGED | Mass-scaled accel/brake/turn, input and camera |
| M02-A04 | A | M02-A03 | MERGED | Assisted gait and slopes |
| M02-A05 | A | M02-A04 | MERGED | Tilt state, stability, fall/recover, safe reset |
| M02-A06 | A | M02-A05 | MERGED | Pilot attach/detach and cleanup |
| M02-B01..B03 | B | M02-A02 | BACKLOG | Shell blockout, test kit, gameplay observations |
| M02-A07 | A | M02-A06, B03 | BLOCKED | Tune from human tests (needs both developers to play) |
| M03-A01 | A | M02-A06 | MERGED | Server Authority spike and net decision (ADR 0004, proposed) |
| M03-A02 | A | M03-A01 | BACKLOG | Server spawn and inputs under the chosen net mode |
| M03-A03..A05 | A | M03-A02 | BACKLOG | Multi-client physics, dev damage hook, latency and stress; resolve ADR 0004 |
| M03-B01..B03 | B | M03-A02 | BACKLOG | As listed in the plan |

Phases 3 to 11: tickets `M02-*` to `M11-*` as listed in the plan; add them here when their phase opens.
