# Space Ragdoll (IRON SHIFT, working name)

A Roblox arena PvP game with physically simulated, force-driven mechs.
**Status: Phase 0 (workspace). No gameplay exists yet.** See [PROJECT_STATE](docs/PROJECT_STATE.md).

## Setup
Install once: Git, [Git LFS](https://git-lfs.com), [Rokit](https://github.com/rojo-rbx/rokit#installation),
Roblox Studio with the Rojo 7.7.1 plugin. Then:

macOS / Linux:
```sh
git clone https://github.com/manikkDev/space-ragdoll.git
cd space-ragdoll
./scripts/bootstrap.sh
./scripts/build.sh
./scripts/serve.sh
```
Windows PowerShell:
```powershell
git clone https://github.com/manikkDev/space-ragdoll.git
cd space-ragdoll
.\scripts\bootstrap.ps1
.\scripts\build.ps1
.\scripts\serve.ps1
```
Open `build/SpaceRagdollSandbox.rbxlx` in Studio, connect the Rojo plugin (port 34872), press Play.
Output must show `[SpaceRagdoll] Server started` and `Client started`.
If Rokit asks you to trust a tool, run `rokit trust <name>` for the tools listed in `rokit.toml`.

Studio MCP: in Studio open the Assistant's "Manage MCP Servers" and enable Studio as an MCP server, then add it
in your IDE ([official guide](https://create.roblox.com/docs/studio/mcp)).
Developer B: [onboarding](docs/qa/developer-b-onboarding.md).

## Layout
| Path | Holds |
|---|---|
| `src/shared`, `src/server`, `src/client` | Rojo-managed Luau; pure rules in `src/shared/Core` |
| `tests`, `lune` | Headless tests and tool scripts |
| `assets` | Asset manifest and art source (LFS) |
| `default.project.json` | Live sync. Leaves `Content` / `ServerContent` art alone |
| `test.project.json` | Reproducible sandbox place with a primitive test floor |

No license is granted: all rights reserved by the authors.
