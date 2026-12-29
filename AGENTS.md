# Agent instructions

Two-developer Roblox mech PvP project (codename IRON SHIFT). Declare your role (A or B) and ONE ticket.

Read first: `MECH_PVP_MASTER_IMPLEMENTATION_PLAN.md`, `docs/PROJECT_STATE.md`, `docs/BOARD.md`,
`docs/CONTRACTS.md`, latest files in `docs/handoffs/`. Where an ADR in `docs/adr/` disagrees with the
plan, the ADR wins (the repository is PUBLIC: ADR 0002).

The owner works from macOS and Windows. When they say they switched to this machine, or are leaving it,
follow `docs/MACHINE_SWITCH.md` exactly.

## Commands (`scripts/*.sh` on macOS/Linux, `scripts/*.ps1` on Windows)
`bootstrap` (first run), `doctor`, `check` (all gates), `build` (sandbox place), `serve` (Rojo, port 34872).

## Rules
- Git owns code, config, contracts and docs. Studio packages own authored art (`ReplicatedStorage.Content`,
  `ServerStorage.ServerContent`). Never edit Rojo-managed scripts in Studio or write script source over MCP.
- One Studio, one `rojo serve`. Check the place name before mutating or play testing. Never touch a
  production place or the reference repository.
- Every client input is untrusted; the server decides.
- Public repo: no secrets, tokens, player data, private IDs or art you may not publish.
- No shared-contract, protocol or dependency change without an ADR.
- Feature branch, `type(scope): verb result [TASK-ID]`, unique handoff file, PR. Never force-push main.
- Say only what actually ran. A build is not a physics test.
