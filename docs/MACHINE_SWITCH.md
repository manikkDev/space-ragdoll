# Working from two machines (macOS and Windows)

One developer may work from either machine. **GitHub is the only shared state.** Agent memory, chat history,
`build/`, `Packages/` and tool installs stay on the machine that made them, so anything the next session needs
goes into the repository (never secrets or personal details: it is public).

## "I'm leaving this machine" (hand off)
1. Stop play in Studio. Nothing made only in the built place survives: source is on disk.
2. Never leave work uncommitted. Unfinished work goes on a feature branch (never `main`) as
   `wip(scope): ...` and is pushed. Do not merge unfinished work.
3. Overwrite `docs/handoffs/CURRENT.md`: date, machine, branch, what is done, the exact next step, what is
   broken or untested, and any decision made in chat. Commit and push it on the same branch.
4. If the game kit changed: commit it and push it (saying "I'm leaving" is the owner's word to push).
5. Confirm with `git status` and `git log @{u}..` in both repos: clean, nothing unpushed. Say so.

## "I switched to this machine" (pick up)
1. If this machine has uncommitted changes or unpushed commits, show them first. Never discard or reset them.
2. `git fetch --all --prune`. The branch to continue is the newest one not yet merged into `origin/main`
   (`git for-each-ref --no-merged origin/main --sort=-committerdate refs/remotes/origin`), else `main`.
3. Switch to it and `git pull --ff-only`. If it cannot fast-forward, stop and explain.
4. Game kit: `python3 "$ROBLOX_GAMEKIT/setup/kit.py" sync` (Windows: `python`).
5. `wally install`, then the check and build scripts (`.sh` on macOS, `.ps1` on Windows).
6. Read `docs/handoffs/CURRENT.md`, `docs/PROJECT_STATE.md` and `docs/BOARD.md`, then report where things
   stand and the next step before changing anything.

## Always
- Push the feature branch at the end of every finished task, so a forgotten hand off loses little.
- Playtests by the owner happen on the Windows machine.
