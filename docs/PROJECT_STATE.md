# Project state (maintained by A)

- Milestone: **Phase 0, gate NOT yet passed** (waiting on Developer B and Roblox environments).
- Baseline: `main`; sandbox built from `test.project.json`. No gameplay, no art, no cloud places.
- Evidence: `docs/qa/phase0-evidence.md`.

## Acceptance gate (plan 4.9)
| Item | State |
|---|---|
| Reference audit with exact commit | PASS |
| Repo exists, pushed, plan tracked | PASS (public, not private: ADR 0002) |
| Both developers clone and bootstrap | A only; B NOT RUN |
| Separate GitHub auth, B access, no credentials in repo | B access NOT DONE |
| Wally, check/build, CI | PASS (CI run 52354101090) |
| Rojo sync, sentinel survives | PASS (local sandbox) |
| Studio MCP smoke per workstation | A PASS; B NOT RUN |
| B Blender MCP smoke | NOT RUN |
| Asset permissions and art workflow documented, placeholders | Workflow documented; permissions NOT RUN |
| Primitive test scene launches, no startup errors | PASS (one unrelated asset warning, see evidence) |
| Board, contracts, handoff templates | PASS |
| Both humans confirm they can work independently | NOT DONE |

## Owner actions
1. Send B's GitHub username (or invite at Settings > Collaborators).
2. Create the Dev experience (and later Asset, User, Stable) under the chosen owner or group, give B access.
