# Phase 0 evidence (Developer A), 2026-12-28

Machine: macOS 27.2.1 (Apple silicon). git 2.55.0, gh 2.97.0, rokit 1.2.0, rojo 7.7.1 (Studio plugin 7.7.1),
wally 0.3.2, selene 0.32.0, stylua 2.6.0, lune 0.11.1, luau-lsp 1.71.0, git-lfs 3.8.1 (installed with Homebrew),
Blender 5.3.1 with MCP addon 1.8.

| Check | Result |
|---|---|
| `lune run check` (build x2, sourcemap, 4 tests, manifest, selene, stylua, types) | PASS |
| Gates can fail: planted type error / approved asset without id | PASS (both rejected, then reverted) |
| `lune run doctor` | PASS for tools, lock, manifest, build (before first commit git/origin rows failed as expected) |
| Sandbox opens in Studio, Rojo connected, MCP lists it (local file, not cloud) | PASS |
| MCP read tree and source; add and remove temp part | PASS |
| Live sync: stamp edit on disk appeared in play output | PASS |
| Sentinels in `Content` and `ServerContent` survive edit, server restart and reconnect | PASS |
| Play test: server and client stamps, character stands on floor, W moves it 16 studs, stop | PASS |
| Console | 3x `ContentId rbxassetid://203785492 ... Asset type does not match`. Not an ID in this repo; source not traced |
| Blender MCP: 2x2x2 cube, GLB export (1768 bytes), delete | PASS (A's machine only) |
| Multiplayer, mobile, physics of any mech | NOT RUN (nothing to test yet) |
| Cloud experience, asset permissions | NOT RUN |

## After push
| Check | Result |
|---|---|
| First CI run (`caa432b`) | FAIL: `wally install --locked` does not exist in wally 0.3.2 |
| CI run 52354101090 (`7a20153`) | PASS |
| Fresh clone from GitHub into a path with a space, same Mac: `bootstrap.sh` twice, `build.sh`, `doctor.sh` (`7a20153`) | PASS. Not a substitute for B's machine |
| Windows `.ps1` scripts | NOT RUN (no Windows or PowerShell here) |
| `main` ruleset | Force push and deletion blocked. Required PR and CI not enforced yet (turn on once B joins) |
