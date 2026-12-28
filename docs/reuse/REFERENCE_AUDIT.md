# Reference audit: manikkDev/Throw-Food-for-Anime (M00-A01)

- Inspected 2026-12-28, read-only local checkout, `main` at `b92b75709fb40140cbe70e0b895d2b3b728f9254` (89 commits).
- GitHub: public, no license file. Same owner account as this repository (Developer A).
- NOT inspected: the reference's Studio place (map, models, hero templates, anything not in Git). Those are BLOCKED
  until opened on purpose. No place or universe IDs, keys or data were copied.

| Area | Evidence (reference path) | Decision | Target / notes |
|---|---|---|---|
| Agent instructions | `CLAUDE.md` (91 KB), `.claude/hooks/luau_gate.py` | ADAPT | Keep the five standing rules, one short `AGENTS.md`. Hook depends on a private local skill: not copied |
| Rojo project | `default.project.json` | ADAPT | Same service paths, plus unmanaged art folders. `Ui`, `Loading` deferred |
| Toolchain | `rokit.toml`, `selene.toml`, `stylua.toml`, `.gitattributes`, `.luaurc` | REUSE_AS_IS (+ luau-lsp 1.71.0) | Repo root |
| Dependencies | `wally.toml`: Knit 1.7.0, Promise 4.0.0, Signal 2.0.3, Trove 1.8.0 | REUSE_AS_IS | `wally.toml`, new lockfile. Remove any still unused after Phase 2 |
| Boot | `src/server/init.server.luau`, `src/client/init.client.luau` (Knit, build stamp) | ADAPT | Done: stamp kept, game-specific cleanup dropped |
| Test runner | `lune/test.luau`, `tests/*.spec.luau`, `tests/Support.luau` | REUSE_AS_IS (runner) | `lune/test.luau` copied via the same template; no TestEZ needed |
| Networking | `src/shared/Net.luau` (all remote names in one file) | ADAPT | M01-A04, with NetV1 schema |
| Rate limiting | `src/server/Logic/Guard.luau` (token bucket, finite checks) | REUSE_AS_IS | Copy with the first remote (M01-A04) |
| Persistence | `src/server/Services/DataService.luau`, `src/shared/Core/{Schema,Session}.luau`, `tests/Persistence.spec.luau` (session lock, migrations, memory store) | ADAPT | Phase 7. New schema and store names; never the old ones |
| Inventory / shop | `src/server/Services/{Shop,Store}Service.luau`, `src/ui/Squad.model.json` | ADAPT patterns, REPLACE data | Phase 7. No currencies or paid randomness |
| UI layouts | `src/ui/*.model.json`, `design/ui/*.json` + `theme.json`, `src/client/Ui/{Screens,UiFx}.luau` | ADAPT, DEFER | Phase 7/8. Re-theme; `UiFx` shared loop is a candidate |
| Icons | `assets/ui/icons*`, `assets/ui/ids_*.json` (uploaded image IDs) | ADAPT generic icons only | UNVERIFIED that this experience may use them (M01-B03). Anime/food art: REPLACE |
| VFX | `src/client/Fx/{Vfx,VfxKit,Particles}.luau`, `assets/vfx` | DEFER | Phase 4/9. Helpers yes, character identity no |
| Audio | `src/shared/Sfx.luau`, `assets/sfx/manifest.json` (Creator Store IDs) | ADAPT helper; candidates only | Phase 9. Re-verify permission per ID |
| Models, map, animations | Studio place; `assets/meshes`, `assets/animations` | REPLACE / BLOCKED | Original mech art |
| CI / release | No `.github/workflows` in the reference; local gates only | REPLACE | `.github/workflows/checks.yml` |

Permission status: the code is the owner's own repository. Third-party content inside it (packages, Creator Store
assets) keeps its own terms; nothing of that kind was copied into this repository.
Test plan for each later copy: its existing spec (or a new one) passes `lune run check`, then a Studio play test.
