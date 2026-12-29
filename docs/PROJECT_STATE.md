# Project state (maintained by A)

- Milestone: **Phase 2 (mech physics), A's tickets M02-A01..A06 merged.** A07 (tuning) waits for B and people.
- Baseline: `main`; sandbox built from `test.project.json` (`scripts/build`, open `build/SpaceRagdollSandbox.rbxlx`).
- Playable there: one mech per player (WASD, mouse to aim, Shift brace, Space to get up, F3/F4 debug). Placeholder
  blocks, no art, no weapons, no match, no cloud places.
- Net mode (M03-A01): Server Authority proposed, not adopted (`docs/adr/0004-net-001-server-authority.md`).
- Phase 0 gate and the M01-A05 contract freeze are still open (need Developer B).
- Evidence: `docs/qa/phase0-evidence.md`, `docs/handoffs/`.

## Phase 2 gate (RIG-01..06, PIL-01)
Studio checks with one client on A's Mac are in the M02 handoffs. **Not passed as a gate:** no second player,
no mech-on-mech bumps, no gamepad or touch, no network latency, no R6 player, no human play judgement.

## Acceptance gate (plan 4.9)
| Item | State |
|---|---|
| Reference audit with exact commit | PASS |
| Repo exists, pushed, plan tracked | PASS (public, not private: ADR 0002) |
| Both developers clone and bootstrap | A only; B NOT RUN |
| Separate GitHub auth, B access, no credentials in repo | B (@Haripreet2006) accepted the invite; B-side sign-in NOT RUN |
| Wally, check/build, CI | PASS (CI run 52354101090) |
| Rojo sync, sentinel survives | PASS (local sandbox) |
| Studio MCP smoke per workstation | A PASS; B NOT RUN |
| B Blender MCP smoke | NOT RUN |
| Asset permissions and art workflow documented, placeholders | Workflow documented; permissions NOT RUN |
| Primitive test scene launches, no startup errors | PASS (one unrelated asset warning, see evidence) |
| Board, contracts, handoff templates | PASS |
| Both humans confirm they can work independently | NOT DONE |

## Owner actions
1. Ask B to clone, run `scripts/bootstrap` and `scripts/doctor` (invite already accepted).
2. Create the Dev experience (and later Asset, User, Stable) under the chosen owner or group, give B access.
