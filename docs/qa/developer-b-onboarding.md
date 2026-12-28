# Developer B: first run (M00-B01 to B03)

1. Accept the invite at https://github.com/manikkDev/space-ragdoll/invitations. Use your own account and tokens.
2. Install the tools in the README, clone, then give your IDE this prompt:

> Read AGENTS.md, README.md, the master plan, docs/PROJECT_STATE.md, docs/BOARD.md, docs/CONTRACTS.md and the latest
> handoff. I am Developer B. Run bootstrap and doctor, build and open the sandbox place, verify Rojo and Studio MCP,
> verify Blender MCP, and complete M00-B01 to B03 on a feature branch with a PR. Do not create another repository or
> change shared contracts. Tell me every step that needs my own hands.

Checklist (record real results in your handoff):
- [ ] `bootstrap` and `doctor` pass; OS and commit recorded
- [ ] Sandbox opens, Rojo connects, both `[SpaceRagdoll]` lines in Output
- [ ] Folder `Sentinel` added under `ReplicatedStorage.Content` survives an edit to a script and a reconnect
- [ ] Studio MCP: list places, read the tree, add and remove a temp part, start and stop play
- [ ] Blender MCP: cube, check size, export to a scratch folder, delete
- [ ] LFS: commit a small test `.blend` on your branch, clone elsewhere, `git lfs pull`, open it
- [ ] Access to the Roblox group / experience and packages (when A creates them)
- [ ] Branch pushed and PR opened
