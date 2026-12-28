# MECH PvP — Master implementation plan and agent operating instructions

**Document version:** 1.0  
**Project codename:** IRON SHIFT (working name; rename before release)  
**Audience:** Two developers and their agentic IDEs  
**Platform:** Roblox / Luau  
**Status:** Proposed specification with executable implementation milestones; not evidence that any game code has been built.

> **Read this entire document before modifying the project.** This is the master brief, repository bootstrap instruction, implementation contract, game design document, technical design document, creative asset guide, and two-person collaboration protocol. Do not treat it as an instruction to generate the entire game in one enormous operation. Execute the active milestone, prove its acceptance criteria, commit the work, and leave a clear handoff. The team must be able to stop and resume at any checkpoint.

## Contents

- [0. How to use this document](#0-how-to-use-this-document)
- [1. Mandatory rules for agents](#1-mandatory-rules-for-agents)
- [2. Product vision and release definition](#2-product-vision-and-release-definition)
- [3. Team ownership and coordination](#3-team-ownership-and-coordination)
- [4. Phase 0: project setup and reproducible workspace](#4-phase-0-project-setup-and-reproducible-workspace)
- [5. Engineering architecture](#5-engineering-architecture)
- [6. Active ragdoll and movement specification](#6-active-ragdoll-and-movement-specification)
- [7. Combat, chassis and abilities](#7-combat-chassis-and-abilities)
- [8. Networking, security and simulation verification](#8-networking-security-and-simulation-verification)
- [9. Match, level design and game loop implementation](#9-match-level-design-and-game-loop-implementation)
- [10. Inventory, progression and persistence](#10-inventory-progression-and-persistence)
- [11. UX, interface and accessibility](#11-ux-interface-and-accessibility)
- [12. Technical art, 3D models, Blender and asset pipeline](#12-technical-art-3d-models-blender-and-asset-pipeline)
- [13. Animation, VFX and audio](#13-animation-vfx-and-audio)
- [14. Testing, observability and quality gates](#14-testing-observability-and-quality-gates)
- [15. Implementation roadmap: 12 gated phases](#15-implementation-roadmap-12-gated-phases)
- [16. Practical release operations and risk register](#16-practical-release-operations-and-risk-register)
- [17. Task execution templates and agent prompt pack](#17-task-execution-templates-and-agent-prompt-pack)
- [18. First week sequence (ordering, not time promise)](#18-first-week-sequence-ordering-not-time-promise)
- [19. Official technical reference index](#19-official-technical-reference-index)
- [20. Final requirements for the implementing agent](#20-final-requirements-for-the-implementing-agent)

## 0. How to use this document

### Inputs and unresolved discoveries

| Input | Initial value or rule |
|---|---|
| Reference project | https://github.com/manikkDev/Throw-Food-for-Anime.git — owner-provided reference; direct access from this drafting workspace failed, so Phase 0 must inspect the authorized checkout before adopting anything |
| New repository | New private GitHub repository under the owner's chosen account or organization; never repurpose the reference repo |
| Project owner | Developer A (gameplay, engineering, release coordination) |
| Creative owner | Developer B (3D, rig visuals, maps, VFX, art) |
| Workstation | Detect Windows/macOS/Linux; provide Windows PowerShell and shell equivalents where applicable |
| Agent IDE | A: Claude Code (user-specified Sonnet 5.6) and optionally Antigravity; B: Antigravity. Detect installed versions/configuration and actual tool availability; verify Studio/Blender MCP with smoke tests |
| Wally | Required for existing dependency conventions where compatible; inspect wally.toml, wally.lock and package installation workflow in the reference |
| Roblox group/experience | Owner chooses and authorizes the development group/experience; assets must be accessible to both developers and usable by the target experience |
| First release scope | One arena, one team mode, three chassis variants, a small weapon pool, complete onboarding, UI, inventory/loadouts, persistence, accessibility, multiplayer validation |
| Prototype scope | One primitive active ragdoll, one gun, one bomb, one two-player test arena |
| Art and content | Original stylized sci-fi robot combat, plus assets the team owns or has sufficient permission to reuse |

The values and numbers in this plan are starting design decisions, not measurements. Tune them against recorded playtests. A reference-dependent conclusion must be marked UNVERIFIED until the reference is inspected. Never fabricate an existing asset name, asset ID, package ID, tool version, Studio result, or implementation status.

### Entry prompts

**Developer A — first run**

> Read MECH_PVP_MASTER_IMPLEMENTATION_PLAN.md completely. I am Developer A. Execute Phase 0 only. Detect the workspace, preserve any existing files, inspect the authorized reference project and record concrete reuse findings, then create a separate new private repository, configure the reproducible Roblox dev workflow and produce a working clone/bootstrap/Studio integration. Use existing authenticated GitHub and officially supported MCP access. Ask me only for unavailable inputs or actions requiring my authorization. Do not publish a public game or overwrite an existing place. Follow the acceptance gates and update the repository's agent instructions, task board, decisions, and handoff. After validating, commit and push the bootstrap and give me the clone URL and exact next step for Developer B.

**Developer B — first run from the repository link**

> Clone the new repo into a dedicated empty project folder (or inspect the existing clone if present). Read AGENTS.md, README.md, the master plan, docs/PROJECT_STATE.md, docs/BOARD.md, docs/CONTRACTS.md and the latest relevant handoff. I am Developer B. Run the documented bootstrap and doctor checks, install pinned tools and dependencies, verify Rojo and the assigned Studio place, verify Blender MCP and source asset access, and complete the Phase 0 teammate acceptance checklist. Never create a competing repository or independently change shared contracts. After setup, take the first ready B task, work on a feature branch, test and provide a documented PR/handoff. Report steps requiring my manual account login, Studio UI action, import or art judgment.

**Any subsequent session**

> Act as Developer [A or B] on this repository. Read AGENTS.md and the current state/board/contracts plus handoffs. Fetch and inspect current main, check local dirty state, select exactly one ready task assigned to this role, and identify its expected inputs, ownership, tests and acceptance gate. Execute that task, not the entire roadmap. Keep implementation in scoped files, use MCP to inspect and test the correct development place, preserve compatible existing code/assets, document the evidence, update task status and handoff, and push the feature branch for review. If blocked, document the blocker and do independent ready work only when it does not conflict with the milestone.

## 1. Mandatory rules for agents

1. Inspect before changing. Read root and nested agent instructions, repository status, manifests, actual runtime hierarchy, and relevant reference code.
2. Preserve existing work. Never execute broad cleanup, hard reset, force push, destructive Syncback, unscoped mass renaming, or recursive deletion to resolve confusion. Do not overwrite another developer's local files.
3. The Git repository is authoritative for source code, typed gameplay config, contracts, scripts, documentation and reproducible test content. Studio packages and art source have their own explicit owners and versioning (Section 4). Never maintain two authoritative copies of the same thing.
4. Do not edit Rojo-managed scripts in Studio through MCP. Write to the filesystem and let Rojo sync. Use Studio MCP for inspection, controlled instance work in art-owned areas, queries, runtime playtests, and evidence.
5. Never use a production experience for development or write test progress to production data stores. Verify the Studio instance and place identity before mutation or playtest.
6. Keep the reference repo read-only; reuse only approved code/art whose ownership and permissions are known. Copy/adapt selectively and document provenance. Never copy secrets, player data, build caches, place IDs, credentials, or private service URLs.
7. Prefer small modules and existing proven patterns; avoid invented frameworks, "mega scripts", unnecessary dependencies, speculative abstraction, or replacing a working framework without a recorded reason.
8. No giant all-at-once implementation. Work by ticket; each ticket has prerequisites, non-goals, acceptance criteria, owner, test evidence, and handoff.
9. Every remote request is untrusted. Every gameplay-critical decision is server-owned. Do not use client health, claimed damage, position, credited elimination, or inventory as authority.
10. No unbounded forces, uncontrolled instance growth, permanent connections, untracked timers, or remote spam. Bound values and clean up on state transitions, death, disconnect, shutdown and round end.
11. Content remains age-appropriate, stylized, and non-graphic. Combat damages machines and produces sparks, smoke, armor flashes and mechanical knockdowns; no gore or graphic human harm.
12. No paid randomness, wagering, loot-box mechanics, or manipulative monetization. Initial progression is earnable and fairness-oriented. Monetization is deliberately outside release scope.
13. Do not log credentials, account information, cookies, tokens, or personally identifying player data. Use approved APIs and owner-provided access. Do not ask for credentials to be pasted into prompts or committed.
14. Document uncertain API availability, limitations and failures. Claim a test passed only when it actually ran and passed.
15. If a tool fails, diagnose the error, try a supported workaround, isolate a minimal reproduction, and record any human-only step. Never fake success or use unsupported internal APIs.
16. Check current official documentation for changing Roblox or tool APIs. Verify features in the actual installed Studio and pinned tools; examples in this plan are not promises that names/settings exist in every version.
17. Keep game IDs, names, tuning, input mapping and asset references centralized. Avoid magic strings across modules.
18. No unreviewed scope additions, schema-breaking changes, dependency upgrades, shared rig hierarchy changes, or protocol changes. Record an ADR (architecture decision record) and coordinate.
19. Keep local format/lint/type checks narrow first; run the standard verification commands before PR. CI is not a substitute for Studio physics testing.
20. Finish each ticket with a clean feature-branch commit, accurate status, test evidence and a next-step handoff. Do not claim unreleased work is deployed.

## 2. Product vision and release definition

### 2.1 Pitch

An original third-person arena PvP game in which Roblox avatars pilot physically articulated, force-driven combat mechs. A mech is a collection of real rigid bodies that tries to maintain posture and execute player-directed movement. Recoil, impacts, collisions and explosions can destabilize it; balance management, timing, aim and team positioning determine success. Players fight for short rounds, earn deterministic progression, change loadouts in a garage, and return for another match.

### 2.2 Design pillars

- **Readable physical chaos:** hits and falls visibly affect the machine; players understand why they lost balance and how to recover.
- **Responsive controls with weight:** input feels immediate, but acceleration, braking, turning and recoil have inertia.
- **Counterplay:** every ability and weapon has a readable tell, resource cost, limited uptime, and a way for opponents to respond.
- **Fair competition:** no paid power, hidden damage multipliers, arbitrary ragdoll deaths, or permanent progression advantage.
- **Avatar identity:** visible pilot in the cockpit, stylized suit customization, distinct silhouettes and team identification.
- **Small, polished first release:** prioritize one repeatable, stable match loop over a sprawling content catalog.
- **Maintainable production:** reusable rig contract, data-driven definitions, validated asset manifests, documented APIs and reproducible setup.

### 2.3 Decisions for release 1

| Category | Baseline |
|---|---|
| Camera | Third-person over shoulder, optional shoulder swap; cockpit view not required |
| Platform | Keyboard/mouse first; touch and gamepad supported before public release |
| Players | 6-player 3v3 target; test at 2, 4, and 6; 8-player stress test before considering expansion |
| Match mode | Team elimination score (respawning team deathmatch); training arena and private test mode |
| Round | 6 minutes or first to 20 eliminations; ties trigger 60-second overtime; if still tied, draw |
| Teams | Two visually distinct teams; friendly fire and friendly knockback disabled by default |
| Mech selection | Three initial chassis using a shared skeleton and different tuning/visuals |
| Combat | Fictional pulse/projectile weapons, throwable blast charge, melee shove and chassis skill |
| Recovery | Assisted get-up with readable delay, limited control and brief spawn/recovery protection rules |
| Progression | XP and deterministic unlocks; all core combat roles available immediately |
| World | One compact industrial test-yard/shipyard arena; no open world in v1 |
| Persistence | Versioned profile with cosmetics, loadout choices, settings and statistics |
| Cosmetics | Colors, decals, trims; no hitbox-changing cosmetics |
| Solo experience | Movement and combat training with non-player mechanical targets |
| Release style | Public beta only after stability, fair multiplayer and device gates pass |

Do not add vehicles beyond the player's mech, complex environmental destruction, ranked matchmaking, clans, trading, multiple currencies, procedural worlds, building systems, advanced AI combatants, social voice features, battle passes, or a marketplace for v1. Keep those in a future backlog. A prototype is not a full release, and a polished garage is not a substitute for working physics.

### 2.4 Core player loop

1. Load profile and controls; first-time player enters short tutorial or can skip after a clear prompt.
2. Garage/lobby: preview mech, inspect stats, select chassis, primary, secondary, utility and cosmetic.
3. Queue/join round. Match service assigns a balanced team and validates the saved loadout.
4. Deploy in protected team spawn; camera and input enter mech mode.
5. Move, aim, shoot, use utility, manage heat and balance, recover from knockdowns, cooperate.
6. On mech disable, show cause and teammate score; player respawns after a countdown.
7. Round finishes; display outcome, stats and earned progression; save once, return to garage/intermission.
8. Requeue or adjust loadout. Prevent reward duplications and infinite farming.

### 2.5 What counts as a full game

The release is complete if a fresh authorized player can join, receive a profile, learn controls, customize a valid loadout, join a fair match, move/aim/fire, get knocked down/recover, respawn, finish a complete round, obtain deterministic rewards, equip a cosmetic, rejoin with saved data, and repeat with multiple real clients. A fresh authorized developer can clone, bootstrap, run checks, open the correct Studio test place, obtain required asset versions, playtest, and submit a reviewed change.

## 3. Team ownership and coordination

### 3.1 Roles

| Area | Developer A: engineering/product | Developer B: creative/technical art |
|---|---|---|
| Phase 0 bootstrap, GitHub, CI, agent files | Accountable; implements | Verifies fresh clone and access |
| Roblox hierarchy, services, type conventions, networking | Owns | Consulted on contract |
| Active ragdoll physics and runtime rig builder | Owns physical behavior and joints | Owns visual proportions, collision proxies and naming validation |
| Core game, match, spawn, health, combat | Owns implementation and tuning | Designs visual feedback/readability |
| Weapons, abilities and balancing | Owns data/behavior | Owns weapon meshes, mount alignment, effect assets |
| Character, cockpit/pilot integration | Owns runtime attach/lifecycle | Owns visual seat/cockpit, avatar clearance |
| Maps and level design | Owns match spawn systems/gameplay constraints | Owns blockout, geometry, props, lighting and iteration |
| Inventory, UI, profile, controls | Owns logic and data | Owns icon art, UI art style, motion design; coordinates hierarchy |
| VFX/audio | Owns event API, replication, performance controls | Owns effect templates, visual design, audio selection/asset sourcing |
| Testing and release | Owns integration, server/CI/release | Owns art QA, visual/device testing, playtest feedback |
| Schemas and shared contracts | Joint review; A merges | Joint review; B approves art-impacting revisions |

A owns shared code contracts and B owns art authoring. Either can open a PR outside their normal ownership if coordinated; the receiving owner reviews it. A is not expected to personally create final models; B is not expected to build the entire match service.

### 3.2 Dependencies and parallel work

- Phase 0 must complete before shared feature work.
- A releases the rig contract and dimensions before B builds final chassis. B can produce moodboard, visual tests and low-detail mocks meanwhile.
- A builds primitive test arena and physics rig independent of final art. B builds graybox arena using agreed scale, then tests it with the actual rig.
- Combat event, weapon mount and impact contracts must stabilize before B makes final weapons and impact effects.
- UI data, icon keys and screenflow contracts must stabilize before B finishes UI art. Reuse prior-project components early, not their old gameplay assumptions.
- Networking and 2-player tests must pass before final visual complexity increases.
- Do not wait for all art to start feature work. Use placeholders with explicit manifest entries and replace them only after valid art packages are available.
- B can work on a map, VFX palette, props and UI icons in parallel with A's mechanics after each necessary contract is agreed.
- A and B must integrate weekly or after each gate, not at the end of the project.

### 3.3 Daily workflow

Before starting:
1. Read the latest board, state, contract versions and handoffs locally.
2. Run git status; if dirty, determine whether they are your files and preserve them. Fetch origin. Compare current branch/main. Never pull blindly over uncommitted edits.
3. Review remote PRs and handoffs. Update local main only when clean, preferably using fast-forward only; create branch from current main.
4. Pick a ready assigned task. Mark IN_PROGRESS by an issue/board update or separate owned handoff; avoid both agents editing the same board file concurrently.
5. Identify precise files and Studio package paths. Announce any contract or shared asset changes.

While working:
- Use a single feature branch for one cohesive ticket. Make small commits.
- Sync only your local user/test place, verify Studio MCP active place, never share a running Rojo server blindly.
- Watch the developer console, use structured diagnostics, keep screenshots or videos as test evidence where useful.
- Stop and ask the other owner when a contract needs changing; create an ADR and compatibility migration rather than silently renaming something.

Before finishing:
1. Review git diff (including non-code files and manifest changes). Check for credentials, machine paths, package data, accidental asset overrides.
2. Run prescribed checks and the ticket's Studio test.
3. Update owned handoff file with changes, contracts, package references, checks, caveats and next task.
4. Commit using the format below; push only your feature branch. Create a draft/normal PR with evidence.
5. A or B reviews the other's changes. Merge to main only after required gates and human review; preserve a linear or clearly documented history.
6. Receiver fetches, reads PR changes and matches manifest/package versions before running tests. Pull alone does not import a Studio package automatically unless configured and verified.

### 3.4 Branch, commits and PR

Branches: `feat/A-M03-physics-controller`, `art/B-M04-mech-blockout`, `fix/A-NET-021-spawn-reset`, `docs/B-ART-012-effect-contract`.

Commit subject format: `type(scope): verb + concrete result [TASK-ID]`

Examples:
- `feat(mech): add bounded torso stabilization and fall state [M02-A03]`
- `art(rig): register v2 striker shell and shoulder mounts [M03-B02]`
- `fix(net): reject stale input after respawn [M05-A07]`
- `docs(handoff): record arena package revision and checks [M06-B04]`

Body for contract-changing commits:
- What changed and why
- Public behavior or asset hierarchy changes
- Contract/config version and data migration, if any
- Checks run; exact Studio scenario and result
- Known limitation, remaining work, compatible dependent PR
- Package asset/version, hashes if relevant

PRs must use `.github/pull_request_template.md`:
```md
## Task
ID / Goal / Owner / Dependent tasks
## Changes
Behavior, relevant paths, asset or contract version
## Verification
- Commands and actual results
- Studio place and test scenario (no secret IDs)
- Device/latency/player count if relevant
- Screenshots/videos if art changed
## Compatibility
Contracts, migration, old asset compatibility, data schema
## Handoff
Next task, blockers, human QA needed
## Checklist
- [ ] Repository diff reviewed
- [ ] No secrets or unrelated changes
- [ ] Existing behavior retained where appropriate
- [ ] Ownership boundaries respected
- [ ] Checks actually run or skipped with reason
```

### 3.5 Agent-to-agent communication is repository-based

Agents on separate machines do not share memory. Their durable interface is Git, issue/PR discussion and tracked manifests. Avoid relying on chat history, private local notes or instructions only sent verbally.

Use:
- `AGENTS.md`: permanent operating rules and where to find current information.
- `docs/PROJECT_STATE.md`: integrated status, currently working baseline, active milestone, last validated commit/package combination.
- `docs/BOARD.md`: ticket register with IDs, owner, dependencies, status, acceptance criteria.
- `docs/CONTRACTS.md`: versioned interface index; links to schemas, rig, asset, UI, networking.
- `docs/adr/NNNN-topic.md`: decision, alternatives, consequences, owner, date, status.
- `docs/handoffs/YYYY-MM-DD-ROLE-TASK.md`: immutable, unique task handoff files (avoids conflicts).
- `docs/reuse/REFERENCE_AUDIT.md`: inspected reference facts and reuse decisions.
- `docs/qa/`: test scenarios, run evidence, issue repros, performance observations.
- `assets/manifest.json`: approved runtime asset references and exact version metadata.
- `CHANGELOG.md`: integrated user-visible changes only; do not dump every commit.

Handoff template:
```md
# Handoff — TASK-ID — A/B
Status: READY_FOR_REVIEW | MERGED | BLOCKED
Base commit: <actual hash>
Branch/PR: <actual reference>
Owner: A/B
## Delivered
Precise behavior and files.
## Contract impact
Old/new versions, compatibility, migration, consumers.
## Art/package impact
Manifest keys, version/update action, source path, screenshots.
## Verification
Commands and real outcomes, Studio place/environment, repro steps, player count.
## Known issues and blockers
Unresolved problem, severity, how to reproduce, owner.
## Receiver next step
What to pull/import/run and which ticket is now unblocked.
```

Rules: don't mark a dependency DONE merely because code exists. DONE means merged and integration verified. A maintains PROJECT_STATE after integration; B adds separate handoffs. For conflict, merge compatible branches carefully, inspect shared contract diffs and re-run checks. If two incompatible schema designs appear, stop and decide jointly.

## 4. Phase 0: project setup and reproducible workspace

### 4.1 Discover, preserve, audit

A's agent begins in an explicitly selected workspace. If the new project folder already exists, inventory it and inspect Git status/remotes before changes. If a Studio place is open, use MCP to read identity, hierarchy, active play mode, and relevant existing models/scripts without mutation. Do not connect Rojo to the reference project by accident.

Reference repo: https://github.com/manikkDev/Throw-Food-for-Anime.git

Inspect an authorized checkout at a separate path from the new repo. Use existing GitHub authentication; if private access fails, ask A to grant access through GitHub or provide a local checkout. Do not have B use A's token. Do not disable TLS verification. Record inspected revision; reference remains read-only.

The mandatory reference audit is a deliverable, not just a vague instruction. Create `docs/reuse/REFERENCE_AUDIT.md` with the actual source paths, commit hash, screenshots or asset IDs when relevant, dependencies, adaptation notes and permission status. Inspect:

| Reference evidence | What to discover | New project's decision |
|---|---|---|
| Root instructions, IDE configs, rules, docs | Agent prompt approach, hooks, check commands, coding conventions | Keep proven portable instructions; replace old game-specific state |
| Rojo project files | Exact sync boundaries, service paths, ignored content, build commands | Reuse compatible structure; never inherit old production IDs |
| Tool manifests and Wally | Pinning tool, dependency lock, formatter/linter, LSP, test libraries | Preserve working versions initially; remove unused dependencies only after audit |
| Library/module framework | Boot order, dependency injection, event/signal cleanup, state replication | Adapt only verified patterns that fit mech gameplay |
| UI templates and icon assets | ScreenGui paths, image IDs, layout, theme, font, icon atlas, scaling, navigation | Reuse owned assets and components; re-theme colors and labels for industrial sci-fi |
| Inventory/profile/shop patterns | Schema, item definitions, slots, persistence, transaction flow, UI adapters | Adapt to chassis/loadouts/cosmetics; separate legacy currencies and gameplay from new design |
| Remotes and server services | Validation boundary, remote naming, rate limiting, replication, service lifecycle | Preserve architecture if secure; refactor any trust-in-client assumptions |
| VFX/audio/animation | Asset conventions, pool or playback helpers, packaging, attachment names | Reuse suitable general helpers and owned templates, not old game-specific visual identity |
| Studio hierarchy/assets | Models, UI, images, attributes, tags, place/package ownership and permissions | Inspect independently; Git may not contain Studio-owned art |
| Existing test and release process | Commands, CI, regression patterns, staging, logging | Preserve effective automation; add active ragdoll/multiplayer-specific tests |

For each candidate mark REUSE_AS_IS / ADAPT / REPLACE / DEFER / BLOCKED, with actual evidence, license/ownership, dependencies, test plan, owner, and expected target path. For copied Luau retain required notices and provenance. Import only approved files/assets; no wholesale copy of a game. Run old and new dependency checks separately. If the reference's UI is only in Studio, request appropriate access/export rather than fabricate it. Ensure Roblox image/mesh/audio asset permissions allow the new experience to use them. If no access, continue with placeholders and explicitly mark all reuse candidates blocked. Re-audit before completing release.

### 4.2 Architecture decision: partially managed production, reproducible code-only test

Use the reference's proven file layout when compatible. Baseline recommendation:

- Git/Rojo manages Luau, remote descriptors, tests, contract data, UI layout templates suitable for serialization, small generated primitive assets, and user-independent configs.
- Roblox Studio/Roblox Packages manages authored MeshParts, textures, complex models, maps, VFX hierarchies and Studio-only art. B authors source in Blender and commits/versions source according to asset policy.
- A and B each work in their own development place/copy. Shared Dev integration place is updated by review. Stable is frozen for test; Prod is release-only.
- Commit a script-generated primitive test scene or small reproducible sandbox place build config so a clone can validate physics/core logic with no premium/later art. The full visual game additionally requires the authorized Studio assets/package access recorded in the manifest.
- Git does not automatically contain published Roblox assets or make them accessible to another account. A must grant B legitimate group, experience and package permissions. A clone alone reproduces source and placeholder tests; full visual setup requires these permissions and packages. Ensure onboarding explains it plainly.
- Alternative fully managed art is allowed only after a real round-trip test proves the chosen Rojo/toolchain preserves mesh references, attachments, constraints, texture/appearance and asset permissions; document an ADR. Never pretend unsupported live sync is lossless.
- Use `$ignoreUnknownInstances` or version-appropriate Rojo configuration narrowly for unmanaged art folders and verify it preserves a sentinel instance in a disposable place. Avoid mapping whole Workspace with deletion behavior.
- Syncback is a scoped snapshot migration, not routine bidirectional sync. Use only with clean branch, saved snapshot, dry-run preview if supported, reviewed diff and backup. Never let Studio edit files that Git owns during normal development.

Suggested service mapping (adapt ONLY after comparing actual reference):
```text
ReplicatedStorage
  Shared          [Rojo src/shared]
  Packages        [Wally-generated when used]
  ManagedContent  [Rojo definition descriptors/UI templates]
  Content         [unmanaged approved audiovisual packages]
  Remotes         [Rojo or server-created from central schema, single owner]
ServerScriptService
  Server          [Rojo src/server]
ServerStorage
  ServerContent   [unmanaged mech prefab and arena template packages]
  ServerPackages  [Wally if needed]
StarterPlayer/StarterPlayerScripts
  Client          [Rojo src/client]
StarterGui
  GameUI          [choose Rojo-managed UI or art package, not both]
Workspace
  ArenaRoot       [runtime cloned map]
  ActiveMechs     [runtime]
  Projectiles     [runtime, limited]
  TestFixture     [generated in a test context only]
Lighting          [Studio art presets or explicit managed config]
```

Use `default.project.json` for development sync, `test.project.json` for clean headless build/test fixtures where useful, and a separately reviewed production workflow. Avoid copying a full place binary on every code change. No source code in runtime clones or untrusted imported assets.

### 4.3 Repository tree (recommended baseline)

Adapt folder conventions to reference findings and update all agent files consistently. Do not create empty placeholder module files just to satisfy a tree.

```text
/
  AGENTS.md
  CLAUDE.md                      # references AGENTS.md; minimal Claude-specific guidance
  README.md
  MECH_PVP_MASTER_IMPLEMENTATION_PLAN.md
  CHANGELOG.md
  default.project.json
  test.project.json
  rokit.toml                    # or reference's working equivalent, one version manager
  wally.toml
  wally.lock
  stylua.toml
  selene.toml
  .gitignore
  .gitattributes
  .editorconfig
  .github/
    workflows/checks.yml
    pull_request_template.md
    ISSUE_TEMPLATE/
    CODEOWNERS                  # optional path review; document owner handles
  .agent/                       # only portable agent rules, if supported by Antigravity
  scripts/
    bootstrap.ps1
    bootstrap.sh
    doctor.ps1
    doctor.sh
    check.ps1
    check.sh
    build.ps1
    build.sh
    serve.ps1
    serve.sh
    validate-assets.*          # choose actual supported language/runtime
  src/
    shared/
      Config/
      Definitions/
      Types/
      Net/
      Math/
      Util/
      Physics/                 # pure shared controller math, no server secrets
      UI/                      # reusable presentation types/tokens where suitable
    server/
      Bootstrap.server.luau
      Services/
      Mechs/
      Combat/
      Match/
      Persistence/
      Validation/
      Tests/
    client/
      Bootstrap.client.luau
      Controllers/
      Input/
      Camera/
      UI/
      Effects/
      Audio/
    managed-content/
  assets/
    manifest.json
    manifest.schema.json
    SOURCE_README.md
    source/                    # approved .blend sources/exports or pinned external version references
    previews/
    licenses/
  tests/
    unit/
    integration/
    fixtures/
  docs/
    PROJECT_STATE.md
    BOARD.md
    CONTRACTS.md
    adr/
    reuse/
    handoffs/
    contracts/
      rig.md
      assets.md
      networking.md
      data.md
      ui.md
      map.md
      effects.md
    design/
      game-design.md
      balance.md
    qa/
    art/
  build/                       # ignored
  Packages/                    # generated, ignored by default if reference workflow supports regeneration
  ServerPackages/              # generated, ignored
```

Agent-specific instructions: Claude Code reads `CLAUDE.md`; make it point to the same AGENTS/master/current-state documents, and include a short instruction to read them before changes. Configure Antigravity's supported workspace rules as discovered in its installed version; if uncertain, use explicit session prompt/README rather than making up magic file names. Both agents use the same tracked rules, not divergent copies. Put local MCP endpoint configs only in supported local user/workspace settings without secrets; repository may contain safe example templates.

### 4.4 Install and pin tools

First inspect the reference and local tool availability. The exact version of each tool must come from the repo or a verified compatible release and be locked in tracked manifests. Do not select a version just because an AI claims it is latest.

| Tool | Purpose | Setup rule |
|---|---|---|
| Git and GitHub CLI or authenticated IDE connector | Versioning, private repo, PRs | Use existing authorized accounts; check auth without exposing tokens |
| Roblox Studio and Rojo plugin | Author/test/sync | Human installs or updates from official channel if missing; test connection |
| Rojo CLI | File-to-Studio sync and builds | Pin via reference's version manager (Rokit/Aftman/etc.) |
| Wally | Versioned Luau dependencies | Preserve compatible reference manifests; commit lockfile; install deterministically |
| StyLua | Formatting | Reuse config and run check mode |
| Selene | Lint | Pin and use Roblox-aware config |
| Luau language server/analyzer | Typechecking/code intelligence | Generate Rojo sourcemap; use verified version-compatible CLI or reference workflow |
| Test runner | Pure module and Studio tests | Reuse proven reference TestEZ or other library where appropriate; avoid duplicate frameworks |
| Lune | Optional offline scripts/test tooling | Add only if reference uses it or bootstrap benefits; document Studio API limitations |
| Roblox Studio MCP | Read data model, safe authoring and playtests | Use official supported setup for current Studio and IDE |
| Blender and Blender MCP | Asset preparation and auxiliary props | Use verified MCP implementation installed by B; manual art remains B's responsibility |
| Git LFS or approved private source asset storage | Large .blend, texture source, approved binaries | Decide before first large commit; document retrieval and permissions; don't use LFS for secrets |
| GitHub Actions | Repeatable format/lint/type/test/build | Mirror local checks; no automatic production publish |

Bootstrap must be idempotent; running twice should not recreate a repo, change unrelated settings, or overwrite files. Avoid machine-specific absolute paths. Detect missing tools, print exact official install instructions and resume. Commands below are examples to adapt to actual pinned tools; inspect help and platform behavior before adding them:
```sh
git --version
rokit --version
rokit install
rojo --version
wally --version
wally install
rojo sourcemap default.project.json --output sourcemap.json
rojo build test.project.json -o build/MechSandbox.rbxlx
rojo serve default.project.json
```
Never claim that a headless Rojo build runs Roblox physics. It validates assembly of source content. Studio runtime checks are separate.

PowerShell and shell scripts must:
- derive root from script path, work with spaces in paths;
- exit nonzero on failed required step, distinguish optional tool absence;
- avoid arbitrary downloads/pipe-to-shell installation from unknown sources;
- detect pinned package manager and verify versions;
- generate dependencies/sourcemap, run checks, create build directory;
- leave Rojo server as separately invoked process after reporting port;
- never print credentials or modify user auth configuration automatically;
- provide actionable recovery instructions.

`doctor` checks git root, branch/remotes, pinned tool versions, Wally lock consistency, project JSON parse/build, expected src dirs, manifest/schema validity, correct required node paths, duplicate IDs, asset package access (Studio check separately), and whether the assigned test place connects. If Studio/Blender MCP access needs human action, report it rather than falsely pass it.

### 4.5 Roblox Studio MCP and Blender MCP

For each IDE, open official Roblox Studio MCP setup page, use the compatible client configuration and verify that the connection is listed. Developer B configures their own Blender MCP with documentation for the selected implementation; A only needs it for joint inspection or small props if desired. Do not embed fragile generated executable paths or secrets in shared JSON. Validate versions and document platform-specific steps in README.

Roblox MCP smoke test (in disposable place):
1. List open places/instances using available supported tools; select the intended development place by identity.
2. Read data model paths; inspect Rojo-synced test script and unmanaged sentinel.
3. Add a temporary test instance in dedicated sandbox location only; verify its existence; remove only that temporary instance.
4. Start playtest and check expected startup marker; stop playtest.
5. Where supported, simulate basic input; where not supported, request manual controls test and record evidence.
6. Verify MCP modifications to a test art-owned folder do not alter Rojo-managed sources.
7. Record which capabilities actually work (read, Studio playtest, input, logs, instance editing, import). Do not assume MCP can publish packages, create remote cloud places or automate all Studio dialogs.

Blender MCP smoke test (B):
1. Open a disposable Blender scene, verify correct scene/tool connection.
2. Create a simple cube/prop via supported operations, inspect dimensions and transform.
3. Save/export to a scratch directory, verify actual file.
4. Delete test object or close scratch scene. Never overwrite a production scene.
5. Record exporter settings and limitations, only then author minor props/mocks automatically.

The human team handles interactive sign-in, account authorization, group/experience rights, plugin install dialogs, final art and animation judgment, import/publish steps not exposed to MCP, real multiplayer playtests, and production release approval. Agents automate all supported deterministic work around those actions.

### 4.6 GitHub bootstrap procedure (A)

1. Ensure GitHub account/organization is correct; new private repo name approved by A or choose working codename after informing A. If repo already exists, verify remote and permissions; do not create duplicate.
2. Create fresh named folder and initialize Git only if not present. Preserve the read-only reference separately.
3. Copy this plan to repository root. Generate README, agent entrypoint files, docs, manifests, scripts, minimal code, fixtures and CI based on audited reference. Adapt only permission-confirmed reused content.
4. Create initial project mapping and sentinel script; verify clean build and sync on disposable Studio place.
5. Commit code/doc baseline after local checks. Example when authenticated and authorized: `gh repo create OWNER/REPO --private --source=. --remote=origin --push`; use actual owner/name and avoid if existing remote. If GitHub CLI unavailable, supported connector or developer manual create/authorize. Check actual remote and pushed commit via Git.
6. Configure main and feature branches. Prefer one review and required CI (subject to repository/account capability). Never force-push main. Optional branch protection rules with human authorization if required; document limitations.
7. Add B to repo and Roblox development assets through legitimate invitation/group workflow; B accepts on own account. Do not copy A's credentials. No accidental public repo.
8. Record environment names and IDs in private documentation only if appropriate, not secret tokens. Create/choose private Dev/Asset/User/Stable experience places. No Prod public publish yet.
9. Provide B the repo URL, initial validated commit hash, required asset/package access, selected development place, and entry prompt. Ensure B can access sources and permissions.

### 4.7 Teammate clean-clone setup (B)

1. Authenticate to own GitHub account and accept invitation; authorize the IDE if necessary.
2. Clone using provided remote into a new folder. Verify clone remote, branch and commit. If already cloned, fetch and preserve changes.
3. Read all tracked onboarding and agent instructions; run `bootstrap`, `doctor`, `check`, `build` as documented. If LFS is chosen, fetch actual LFS objects using own access; detect pointer files instead of mistakenly importing them.
4. Open assigned Roblox User/Dev place or generated sandbox for code-only tests. Connect Rojo to correct port/project. Verify startup marker and sentinel.
5. Connect official Studio MCP; verify correct instance, art folder and test play session.
6. Connect Blender MCP and source/export smoke test.
7. Read asset manifest and resolve required published package versions and permissions; import/update package copies according to manifest. When package asset not accessible, continue with test fixtures and mark art integration blocked.
8. Verify B can create feature branch/commit/push and open PR. Use a low-impact onboarding handoff as test change, not fake gameplay code. A reviews.
9. Record actual setup and any human-required step. Then take ready B ticket.

### 4.8 CI, secrets, backup, reproducibility

CI should run on PR and main: checkout, install pinned tools, Wally install with lock verification, formatting check, lint, type check, pure tests, asset/config schema checks and Rojo build of reproducible test scene. Cache only version-keyed dependency data, not credentials. CI cannot verify runtime physics on hosted runners without supported Studio runner; keep runtime QA as required evidence and do not claim otherwise. CI workflow permissions should be minimal, no production tokens on PR runs, no automatic deploy. Keep tool lock and Wally lock tracked; generated dependencies/source map/build artifacts ignored unless the audited reference requires a deliberate alternative. Use separate local/example config for paths. Scan commits for unintended binary files and credentials. Back up source art independently of Roblox package history and confirm actual retrieval.

### 4.9 Phase 0 acceptance gate

- [ ] Reference audit has exact accessible commit and concrete evidence, OR documented access blocker with owner, no fabricated reuse facts.
- [ ] New private repo exists; initial commit pushed, correct origin and tracked plan.
- [ ] Both developers can clone and bootstrap from same revision; tool versions resolve.
- [ ] GitHub authentication separate; B access verified; no credentials in repo.
- [ ] Wally package installation, check/build commands and CI run successfully.
- [ ] Rojo sync works in intended Studio place; unmanaged sentinel survives.
- [ ] Studio MCP read and playtest smoke test passes for each workstation.
- [ ] B Blender MCP smoke test passes or limitations recorded with manual equivalent.
- [ ] Asset/package permissions and source/art workflow documented; missing assets have placeholders.
- [ ] Basic primitive test scene built and launches; no startup errors.
- [ ] A/B task ownership, board, contract index, and handoff templates exist.
- [ ] Both humans confirm they can independently work and review without overwriting each other.

Gate result must include actual commit, commands, platform, place environment and skipped checks. A can continue isolated prototype tasks while B resolves local tool access, but shared "setup complete" requires both.

## 5. Engineering architecture

### 5.1 Module boundaries

Follow verified reference architecture when it satisfies these boundaries. Prefer strict typed Luau for new domain code; avoid circular dependencies. Central startup explicitly initializes services in dependency order and starts callbacks only after dependencies ready.

| Module/service | Responsibility | Authority |
|---|---|---|
| Bootstrap/ServiceRegistry | Init/start lifecycle, fail fast, dependencies | Server |
| PlayerSessionService | Join, loaded profile, cleanup, spawn admission | Server |
| ProfileService | Load/save/migrate/lock/retry and defaults | Server |
| InventoryService | Valid owned item IDs, loadout operations | Server |
| LoadoutService | Validate constraints, build definitions, snapshot for match | Server |
| MechService | Spawn/despawn prefab, attach pilot, index player/mech | Server |
| MechRigFactory | Validate template, build physical constraints and collider mappings | Server |
| MechController | Force/torque, stance/leg state, balance and fall recovery | Authoritative simulation |
| Grounding/ControllerMath | Contacts, force limits, target calculations | Pure or simulation-safe |
| InputService | Receive validated input intent/epoch, stale cutoff | Server/simulation |
| CombatService | Fire ability/weapon intents, cooldown, hit validation | Server |
| ProjectileService | Simulate bounded projectiles and blast events | Server |
| DamageService | Health, shields if added, attribution, elimination | Server |
| MatchService | Round lifecycle, score, teams, time, outcomes | Server |
| SpawnService | Safe spawn selection, occupancy and protection | Server |
| RewardService | Deterministic rewards, idempotent round result | Server |
| ArenaService | Load/validate arena manifest and tags | Server |
| ReplicationService | Public state snapshots/deltas and presentation events | Server |
| TelemetryService | Bounded aggregate counts, health, slow events | Server |
| InputController | Device bindings, intent, UI mode guards | Client |
| CameraController | Follow/smooth/collision, shoulder swap, aim | Client |
| HUDController/UIStore | Read-only replicated state, screen transitions | Client |
| EffectsController | Pooled tracers, impacts, particles, screen shake | Client |
| AudioController | Localized/personal mix and settings | Client |
| AssetRegistry | Resolve approved manifest keys; fallback or reject missing | Shared validation/client/server subsets |
| Config/Definitions/Types/Net | Single data source, public definitions and schemas | Shared |

A service owns its mutable state; consumers use typed public methods/events. Avoid direct writes to another service's tables. On spawn create a per-mech lifecycle owner; dispose all connections, constraints, UI state, timers and projectiles on cleanup. Use a vetted signal/cleanup utility already in the reference if available. Provide dependency injection/test adapters for time, random source, network and persistence. No infinite WaitForChild without timeout/error in startup; use explicit validation.

### 5.2 Data-driven content

Use stable immutable IDs (e.g. chassis.striker, weapon.pulse, utility.blast_charge, cosmetic.paint_oxide). Separate display text and asset keys from IDs. Define tables for ChassisDef, WeaponDef, AbilityDef, ItemDef, ArenaDef, MatchDef, EffectDef. Validate on server startup: unique IDs; known asset/mount keys; finite nonnegative values; consistent slots, cooldowns, ranges; compatible chassis attachments; valid unlock rules. Reject unknown IDs and invalid config at build/check rather than silently accept. Shared public definitions may contain display stats; server authoritative values read from server-trusted config. Keep secret/private enforcement values server-only. Version schemas and immutable IDs through migrations, not silent renames.

### 5.3 Runtime state and lifecycle

Player session: JOINING → PROFILE_LOADING → LOBBY → QUEUED → IN_MATCH → RESPAWNING → RESULTS → LOBBY; DISCONNECTED from any state. On load failure show retry and safe non-persistent training if desired; never overwrite unread profile with defaults.

Mech state: DEPLOYING → STANDING ↔ UNBALANCED → FALLEN → RECOVERING → STANDING; DISABLED terminal until despawn. STANDING/UNBALANCED are locomotion states; actions have separate flags (aim/boost/reload/cooldown). A single state machine owns transitions and valid actions. Use explicit epoch per spawn and round ID to invalidate old input, projectiles and callbacks.

Match state: WAITING → INTERMISSION → DEPLOYING → ACTIVE → OVERTIME if tied → RESULTS → CLEANUP → INTERMISSION. Pausing only for development. Use server clock and absolute end time, client presentation calculates countdown and reconciles. Idempotent cleanup and round end.

### 5.4 Match physics ordering

Apply movement forces at the actual simulation step, not from arbitrary render frame intervals. Fixed-step/engine-step logic and smoothing must use dt, bounded catch-up and stable time source. Avoid independent conflicting controllers applying forces to same core. Separate simulation from render VFX and UI. Use no persistent per-part heartbeat connection; one controlled scheduler or engine-supported simulation binding plus per-mech records. Profile actual CPU cost.

## 6. Active ragdoll and movement specification

### 6.1 Rig architecture

The main technical risk is a stable, responsive articulated mechanism. Prototype physical proportions before final model. Use Roblox rigid body physics and constraints, not a standard Humanoid walking animation with cosmetic mechs attached. A pilot may have a Humanoid for avatar lifecycle but disable competing locomotion and physics while deployed. No teleported core every frame; poses express desired controller targets, not forced world transforms. Transport/spawn/reset can place a complete model safely at known transforms when out of combat. Avoid anchored parts connected to dynamic rig.

Start with ~10–12 physical segments: Pelvis/Core, torso (may be same rigid body initially), head/cockpit visual, left/right upper arm, forearm, thigh, shin and foot. Decide whether head is a separate physical member only if gameplay benefits. Weapon shells weld to the intended physical link. Each physical moving link is one rigid assembly of simple collider plus welded visual geometry; constrained limbs are distinct assemblies in a mechanism. Accessories must not become loose physical objects.

Contract RigV1:
```text
MechTemplate (Model; PrimaryPart = Core)
  Bodies (Folder)
    Core (BasePart)
    Torso (optional separately articulated BasePart)
    LUpperArm, LForearm, RUpperArm, RForearm
    LThigh, LShin, LFoot, RThigh, RShin, RFoot
    [Head if specified]
  Visuals (Folder; each piece bound to one Bodies link)
  Joints (Folder; constraints installed or generated by RigFactory)
  Mounts represented by Attachments on required physical bodies:
    PilotMount, CameraTarget, BalanceRoot, AimPivot (Core/Torso)
    WeaponPrimary (RForearm), WeaponSecondary (LForearm or Torso)
    UtilityMount (Torso), Muzzle (weapon part), Eject/EffectMount (optional)
    LFootContact, RFootContact, LShoulderFx, RShoulderFx
  Metadata attributes:
    RigVersion, ChassisId, AssetKey, Variant, ContractVersion
```
Attachment locations and axes, parent link, rest transform, optional joint limits, and collider extents are specified in rig contract, not by guesswork. All body names case-sensitive and stable. Each limb's joint attachment pair shares a world position in rest pose; axes follow consistent local orientation. B supplies source/export and markers; A owns runtime-generated constraints math and validates. If using preinstalled joint constraints, define single owner and assert no duplicates. For procedural fixture A can create corresponding joints entirely in code. Use NoCollisionConstraint for adjacent parts as needed and collision groups to reduce unwanted self-collision; verify collisions against world and opponents. Avoid accidentally disabling collision between unrelated mech bodies. Roblox collision groups are limited/shared, so use scalable rules instead of one group per player.

### 6.2 Baseline dimensions (studs; test and revise)

| Quantity | Initial |
|---|---:|
| Overall height | 8.0 |
| Total width including shoulders | 4.7 |
| Core collider | ~2.4 x 2.4 x 1.6 |
| Hip height | ~3.5 |
| Thigh / shin link lengths | ~1.5 / 1.5 |
| Foot footprint | ~1.3 x 1.7 |
| Neutral stance foot separation | ~2.0 |
| Shoulder to hand reach | ~2.5 |
| Step clearance | 0.45–0.7 |
| Candidate step height | 0.55 |
| Max intended walkable slope | ~22 degrees |
| Door clear width/height | 7 / 11 minimum |
| Two-mech corridor width | 12–16 |
| Safe overhead | 12+ |

Validate actual proportions relative to Roblox avatar, camera and world. Do not use Blender unit assumptions blindly; export scale test cube and check dimensions in Studio. Record axes and transforms. Keep center of mass low with denser core/lower parts and lightweight visual shells. Explicitly tune density/friction/elasticity and avoid enormous mass ratios; record measured total mass. Body visuals noncolliding, no touch/query unless needed; massless welded visuals where appropriate. Collider boxes/capsule-like primitives are the gameplay geometry. Keep weapon visual collision disabled; physical knockback uses controlled impulses, not mesh detail. Debug drawing displays center of mass, joint axes, support contacts, target tilt and body hit zones.

### 6.3 Joints and actuators

Start with ball sockets for shoulders/hips with swing/twist limits, hinges for knees and elbows, limited ankles or simple foot joints. Confirm correct constraint axis orientation and rest pose. Use limited motor/servo torque if supported, or separate force/torque control. Do not use rigid constraints that lock all ragdoll motion or align each body globally without intentional targets. Keep physically unforced degree(s) of freedom where needed for natural response. Apply realistic tunable limits to prevent physically implausible folding. Configure collision filtering once per prefab and validate all referenced attachments.

Prototype stages:
1. Unactuated ragdoll drops naturally, joints hold without exploding or stretching grossly.
2. Torso stabilized relative to world up with limited torque and controlled yaw.
3. Static planted feet and stance width.
4. Horizontal acceleration/braking assist with mass-scaled force; feet maintain real contact.
5. Procedural alternating leg step targets actuated by constraints; add foot placement and terrain adaptation.
6. Knockdown/recovery and weapon recoil.
7. Different chassis tuning after one passes multiplayer.

Never begin walking by scripting every body CFrame each frame or welding entire mech into one rigid body. Do not turn `RigidityEnabled` on for the balance device just to hide instability; test limited torque/responsiveness. If physics becomes unstable, check joint axes, collisions, mass ratios, dt, force caps, penetration and ownership before increasing torque.

### 6.4 Balance controller and locomotion

Inputs: normalized move vector (world direction from camera-relative basis), desire yaw/aim, boost/brace/recovery, state, current grounded contacts. Observer reads center/core pose and linear/angular velocity, raycasts/spherecasts near feet against approved world geometry. Keep a support contact record: left/right foot grounded, normals, contact points, last valid support time; ignore own rig and effects. Compute support center and grounded confidence. Use bounded step timings and ground normal smoothing. Handle slopes/edges; avoid pushing upward through ceilings.

Torso target orientation combines world-up or controlled slope compensation, intended yaw, and lean proportional to acceleration/turn with a lean cap. Start with AlignOrientation in OneAttachment mode using finite MaxTorque, MaxAngularVelocity and responsiveness. Alternative PD torque controller in simulation if tests justify: error in orientation (axis-angle), desired angular velocity, damping term, clamp to mass/inertia-aware limits. Use one method per controlled degree of freedom. For horizontal movement calculate desired velocity from input and chassis speed, use proportional acceleration plus drag/clamp; apply capped VectorForce near center of mass or intended force point. Force budgets scale with measured assembly/mechanism mass and gravity. Use bounded support assistance only when ground contact or valid near-ground support exists; never let active ragdoll hover indefinitely.

Footstep logic: phase drives left/right stance and swing. On stance, target relative planted contact with sufficient compliance, not hard-lock the foot. On swing, choose next contact ahead based on speed, raycast to valid floor, lift and plant with capped joint commands. Use step duration and stride length as curves by speed. Avoid foot placement inside walls or beyond reachable limb length; use fallback shorter step. A controller may simplify initially to a visual/physical assisted gait, then increase physical dependence only if playable. Actual physics collision/impacts are mandatory. Ground aid improves playability; ragdoll behavior remains physically driven. No need to simulate full real robotics or ML control for v1.

Handling:
- Acceleration and deceleration separate; no instantaneous top speed.
- Yaw rate limited, independent aiming within mount range; when aim/torso target differs beyond limit, rotate chassis smoothly.
- Backward/strafe movement slightly slower; no unrestricted aerial acceleration.
- Brake when input released, preserve some inertia; brake stronger when brace.
- No full free jump in prototype. Short constrained hop/boost optional only after slope and edge tests.
- Spawn on validated floor, ensure clearance, initialize rest pose with no deep overlap.
- If no support, reduce leg assistance; fall naturally, clamp only pathological extreme motion according to verified rules.
- For collisions, allow mechs to bump but cap gameplay impulses and prevent indefinite pinning; robust depenetration/reset only at safe state.

### 6.5 Tuning variables and fall detection

Place tuning in chassis/config modules, expose developer-only test readout, record each tuning change in balance docs. Initial targets, subject to actual measured mass and solver behavior:

| Variable | Medium starting design |
|---|---:|
| Max ground speed | 19 studs/s |
| Acceleration to near top speed | ~0.6 s |
| Brake to near stop | ~0.4 s |
| Back speed multiplier | 0.7 |
| Strafe multiplier | 0.85 |
| Max intended lean | 12 degrees |
| Desired yaw turn cap | ~150 deg/s |
| Unbalanced tilt | >24 degrees sustained 0.18 s |
| Fallen tilt | >55 degrees sustained 0.35 s or core low with no viable support |
| Recovery action | 1.2–1.8 s |
| Minimum fallen time | ~0.6 s |
| Recovery cooldown | 3 s after completion |
| Stability resource | 100 units, recovers when grounded and not hit |
| Stability regen delay | 0.8 s |
| Stability regen rate | 20 per s baseline |

Add hysteresis: return STANDING only after tilt below threshold (e.g. 15 deg) with support for a stable interval. Filter noisy contacts; fall classification must not flicker between states every frame. Tilt computed from core up versus world up, with clamps before inverse trig. Also track core height and angular speed; prevent brief slope traversal from triggering false falls. Stability resource is gameplay-readable model of how much assistance has been stressed; physical pose must remain causal, do not make health loss itself teleport the mech to ground. Applied impulse and hit stress affect balance in limited windows; actual observed pose determines fall. Strong impacts can temporarily reduce controller budget rather than forcibly set entire body's velocity. Do not impose arbitrary forced falls for every hit.

State behavior:
- Standing: full movement/fire, standard budget.
- Unbalanced: modest speed/aim penalties, clear indicator and feedback; retain player control.
- Fallen: neutralize horizontal drive, allow limited crawl/turn and recover; firing limited/disabled for readability by tested rule.
- Recovering: seek reachable restored posture with staged joint targets and support-aware lift/torque; cap duration, cancel on severe new destabilization, prevent permanent loops. Never snap upright while under an enemy or inside obstacle.
- Disabled: stop gameplay controllers and actions, briefly display mechanical powerdown, cleanup within bounded time. No loose pilot as combat target; safe respawn.
- Soft stuck recovery: if stuck for several seconds and valid floor/clearance, provide safe relocation only after disabled/reset or a controlled anti-stuck rule with no invulnerability exploit; log occurrence.

Measure time-to-fall, falls without external events, standing time after spawn, recovery success, foot slip, actual top speed, joint separation, peak angular velocity, performance and input response. If a fall cannot be recovered after reasonable attempts, develop safe reset with no reward advantage. Prefer a mechanically readable failure over infinite uncontrolled simulation.

### 6.6 Pilot lifecycle and camera

A owns integration: choose custom mech entity controlled by player and disable default character movement controls while piloting. Retain appropriate character lifecycle; weld/attach avatar root to approved PilotMount with collision disabled and neutralize its extra mass/forces. Ensure avatar accessories do not produce active collider spikes. Set visible pilot pose (seated or attached), hide obstructive avatar components only for camera if needed. Account for R6/R15 and unusual avatar scales with bounds or presentation fallback. Do not depend on Humanoid death as sole match state. On disable, respawn, disconnect, round end remove pilot attachment and restore camera/control exactly once. No reset-loop duplicate rigs. Keep pilot cosmetic, no independent health hitbox.

Camera follows stable target near core/cockpit rather than every violent limb motion. Smooth position and yaw with dt-aware damping; camera collision ray/sphere queries avoid own mech. Camera distance by settings/chassis; FOV ~70 default adjust within accessible range. Shoulder swap, aim reticle, optional camera shake toggle/intensity, no uncontrolled roll, spectator focus safe. Handle first load, respawn, spectating, garage, UI modal and streaming gaps. Reduce nausea: visual shake short, never tie camera roll directly to ragdoll. Aim intent comes from camera ray but actual shot originates at server muzzle with obstruction check; do not let camera around wall shoot through it.

## 7. Combat, chassis and abilities

### 7.1 Initial balance tables

All values are fictional game tuning, not real-world weapon parameters. Start with these and tune after repeated controlled tests. Default HP 100–140 by chassis; use clearly readable health/stability/heat bars. Design TTK around ~4–7 s of consistent primary pressure before movement, cover, accuracy and abilities complicate it. Avoid a single unavoidable hit disabling a fully healthy opponent. Focus on machine hits and non-graphic feedback.

| Chassis | HP | Speed studs/s | Stability cap | Distinctiveness | Chassis skill |
|---|---:|---:|---:|---|---|
| Striker (medium) | 120 | 19 | 100 | Balanced, default onboarding | Pulse Dash |
| Scout (light) | 95 | 23 | 80 | Faster acceleration, weaker resistance | Evasive Burst |
| Bastion (heavy) | 150 | 15 | 125 | Slow turn, higher resistance, broad silhouette | Anchor Brace |

These variants share RigV1 joint/mount names; geometry proportions and collision changes must be deliberate, not cosmetics. Ensure light/heavy remain fair under knockback and mass scaling. Striker: Pulse Dash 6s cooldown, short grounded speed burst and brief additional heat; no teleport. Scout: Evasive Burst 7s cooldown, short lateral assist with momentum and no invulnerability. Bastion: Anchor Brace 9s cooldown after release, reduces knockback and speed for up to 1.6s, no total immunity, readable glow and movement cost. Start with three primary choices, one secondary, one utility, one melee. Add only when each weapon has differentiated role and counterplay.

| ID | Role | Damage/activation | Rate/resource | Impact/readability |
|---|---|---|---|---|
| weapon.pulse | Mid-range automatic | 5 HP per validated hit | 5/s; 20 energy shots; ~1.7s reload | Low stress; clear blue tracer, modest recoil |
| weapon.scatter | Short-range spread | 4 pellets x 4 HP max | 1.2/s; 6 shots; ~2s reload | Moderate stress; deterministic seeded spread |
| weapon.charge | Deliberate long shot | 18 HP | 1/s maximum incl. readable windup; 6 shots; 2s reload | Higher stress, bright charge tell |
| weapon.sidearm | Backup | 7 HP | 2/s; 10 shots; ~1.5s reload | Light impact |
| utility.blast_charge | Arc/bounce projectile | Up to 24 HP (distance falloff) | 10s cooldown | Strong knockback/stress at center; visible indicator/fuse |
| action.shove | Close mechanical push | 8 HP | 2.5s cooldown | Strong short directional push; short windup |

Ranges, speed, cooldown, magazine, reload, spread curve, heat cost, impact stress and effect IDs live in WeaponDef/AbilityDef, with validation. Example effective ranges (game studs) pulse 100, scatter 45, charge 150, sidearm 70, utility radius 10–14. Firing is blocked during spawn invulnerability unless protection is canceled by initiating valid attack; clearly communicate. Friendly fire and friendly combat knockback disabled; world collisions remain separately assessed. No friendly damage farming.

### 7.2 Health, damage, attribution and round rules

Server validates target is live opponent in same active round, not protected, input belongs to current mech epoch, weapon equipped and available, and team rule allows. DamageService applies clamped finite damage exactly once per shot/target event; never trust client claimed hit/damage. Use max HP and current health. v1 no location-based HP multipliers unless playtests justify readable mechanics; impact location affects torque only. Optional armor visual hit feedback without hidden HP bonuses. Shield ability deferred until base balance passes.

If HP reaches zero, disable once; assign elimination to validated final attacker or recent opponent impact within a defined attribution window (e.g. 8s for ring-out). Assists awarded for meaningful recent damage within e.g. 10s; track damage event log bounded per target. Environmental self-disable without recent validated opponent does not grant score. No duplicate rewards on disconnect, simultaneous defeat or round reset. Server match scoring updates atomically; tie policy centralized. Respawn ~4s at safe team spawn, protection up to 2s or until fire/move beyond spawn rules; avoid chain spawn kills. Disabled rig no collision griefing after short visual interval, no dropped gameplay loot v1.

### 7.3 Bullet / projectile game simulation

Hitscan pulse/sidearm/scatter/charge: render client muzzle/tracer immediately for responsiveness; server verifies intent, muzzle from current authoritative prefab, validates aim direction finite/unit/clamped to plausible aim, range and cooldown, performs workspace query filtered against own mech and effects. World blockers must intercept. Scatter uses a server-generated deterministic seed per shot, cap pellets, aggregate per-target damage/impact to avoid repeated excessive impulses. Hit markers confirmed only by server. Tracer drawn cosmetically from validated muzzle/end location; don't create unbounded replicated parts. Support bounded lag compensation only after first multiplayer gates: evaluate fairness, history memory and server validation; no accepting arbitrary client timestamps/rewinds. First version can use server current pose with measured latency tradeoff.

Blast charge: server owns path/fuse, with bounded number per player/server and bounded lifetime; visual can be predicted locally, but detonation server authoritative and never client damage. Use raycast/sweep along movement to reduce tunneling where necessary; ensure valid spawn clearance and exclude own visual pieces. Explosion uses spatial query or approved target index, line-of-sight rule (cover reduces/blocks effect), distance falloff per target once. Compute impulse in game units with chassis-adjusted caps at core/impact assembly; prevent energy escalation by stacking excessive impulses. Avoid relying on client-owned Touched as hit proof. Decorative audio/particles do not damage. Garbage collect on explode, timeout, invalid geometry, round end or owner disconnect according to documented rule.

Melee shove: server checks current state, short range, cone, line of sight and cooldown; apply at most one validated target hit per activation; use readable windup and brief recovery. No required precise animation contact until core works; use timing data and an effect event. Recoil from guns applied as limited physics effect (start primarily chassis/core yaw response), cosmetic muzzle shake separate. Firing must not cause accidental frequent self-falls with normal stance; brace helps resist.

### 7.4 Heat/ammo and ability resource rules

Use clear ammo/magazine and reload; choose either simple heat overlay or ammo-only prototype, not multiple obscure resources. Add heat after prototype: 0–100, increases per shot/boost, dissipates after short idle; overheated prevents primary fire until below 60, with visible indicator, secondary remains usable if configured. No hidden weapon power gain from progression. Reload begins on R/auto empty if setting; cancel on weapon swap, disabled, or fall according to consistent rule; use server timers tied to epoch. Swap lock ~0.3s. Cooldowns server timestamps, UI predicts countdown. Queued ability input after death ignored. Input buffering bounded; no infinite queued actions. Utility charges/cooldown reset on new life or round per rule (start reset on respawn). Keep all rules in definitions and UI descriptions.

### 7.5 Inputs

| Action | Keyboard/mouse default | Gamepad concept | Touch concept |
|---|---|---|---|
| Move | WASD | Left stick | Virtual move stick |
| Aim/camera | Mouse | Right stick | Drag right region |
| Primary fire | LMB | RT | Fire button |
| Aim/alternate | RMB | LT | Aim toggle |
| Weapon swap | 1/2 or Q | Y | Weapon slot |
| Reload | R | X | Reload button |
| Utility | G | RB | Utility icon |
| Chassis ability | E | LB | Skill icon |
| Shove | F | B or mapped action | Shove icon |
| Brace/recover | Shift/Space contextual action | A or contextual | Dynamic recover/brace |
| Scoreboard | Tab | View | Score button |
| Menu | Esc | Menu | Pause/menu |

Finalize non-overlapping bindings for each device via supported input action system or reference input module. Avoid overlapping built-in Roblox reset/chat controls. Respect UI focus and text entry, device switching, deadzones, held vs pressed input, release on focus lost, and remapping if feasible. Mobile controls must allow aim+move+fire simultaneously, large enough buttons and no overlap with safe area. No aim-assist that creates unfair advantage; if adding gentle gamepad/touch assistance, tune transparently and server-validate. Tutorial reflects active device.

## 8. Networking, security and simulation verification

### 8.1 Authority model decision gate

Real articulated mechs are the hardest networking problem, not packet definitions. In Phase 2/3 compare:
- **Preferred:** Roblox server authority with supported client prediction if compatible with this actual constrained mechanism, input system and engine configuration. Read official current docs; check eligibility/settings and simulation-access APIs. Build test with shared deterministic simulation code where supported, fixed-step state and rollback-safe events (never award damage/play irreversible effects twice during resimulation). Verify complete mechanism prediction and correction behavior. Do not assume older network ownership methods and new authority mode work together unchanged.
- **Fallback:** traditional server-owned mechanism with validated input intent and client cosmetic anticipation. Measure jitter/latency. Keep freely simulated gameplay objects server-owned where possible; use supported network ownership settings on eligible parts/assemblies, confirm actual ownership and mechanism behavior, not just core. Do not assign separate conflicting network owners to constrained limbs.
- **Experimental alternative:** client-owned movement only if necessary and explicitly approved after threat model. Client ownership grants significant physical control; server health checks alone do not prevent teleport/fling exploits. Requires movement envelope, velocity limits, server correction, ownership audit, protected objective/other players and exploit testing. If insufficient for fair PvP, do not ship this mode.

A must document ADR NET-001 with measured results on actual clients at representative latency and chose mode. Do not implement parallel redundant netcode permanently. Use Roblox native physics replication for body transforms; avoid sending every limb CFrame as custom remote per frame. UI/authoritative state replicated separately; never depend on client-only changes for damage. Native engine feature availability may evolve; if unsupported, clearly identify fallback and tradeoffs.

### 8.2 Remote contracts

Use one central schema and a typed adapter; do not create remotes ad hoc in multiple scripts. Schema defines direction, payload, frequency, reject behavior, server owner and allowed states. Example contracts:

| Channel | Direction | Payload (conceptual) | Rule |
|---|---|---|---|
| InputIntent | C→S or engine input system | epoch, seq, moveX/Z [-1,1], aim direction/yaw, action held flags | latest-state only, max ~20–30/s if custom transport; stale expiry ~0.25s |
| ActionRequest | C→S | epoch, action ID, seq, bounded aim hint when required | discrete, reliable, per-action rate limit |
| LoadoutRequest | C→S | requestId, chassis/slot item ID | lobby only, validated ownership, idempotent |
| QueueRequest | C→S | requestId, queue/leave intent | valid session transitions |
| StateSnapshot | S→C | roundID, epoch, version, score, HP, ammo, status, timestamps | reliable initial state, no secret fields |
| StateDelta | S→C | revision, changed fields | reliable critical state; ignore older versions |
| CombatFX | S→C | eventId, effectKey, origin, normal, finite visual magnitude, actor/target reference | cosmetic only, bounded radius/size |
| ShotAck | S→C | seq, accepted, confirmed hit cue if any | shooter feedback, dedup |
| MatchResult | S→C | unique roundID, result, validated summary/rewards | server truth |
| ProfileView | S→C | allowed client projection of owned unlocks/settings | never raw persistence internals |

If using engine prediction input, adapt InputIntent to supported InputAction/contexts; no redundant stream. Use reliable for state transitions, unreliable only for transient cosmetic/latest aim/movement where packet loss is acceptable and supported. Do not encode arbitrary Instance/table graph from clients. Avoid blocking RemoteFunction for continuous gameplay. Input sequence monotonically increases per epoch; stale/duplicate actions ignored, reliable retried requests idempotent. No client-provided target ID accepted as proof; server queries. Server receives player identity from connection, not payload. Use rate limiter/token buckets per player/channel/action and cleanup. Validate numeric NaN/infinity, units, strings length, enums, table depth/key count, IDs and ownership. Reject gracefully and log bounded aggregate metrics; never kick for one suspicious jitter event. Severe repeated invalid patterns follow reviewed policy.

### 8.3 Security threat model and mitigations

- Spam weapon/ability requests: cooldown, per-channel rate limits, ammo authority.
- Replay across respawn/round: epoch, roundID, request sequence, idempotency.
- Fake hit or damage: server queries, authoritative damage service.
- Shoot through geometry: server muzzle collision and line-of-sight, occlusion queries.
- Inventory spoof/unlock: server item definitions, ownership and atomic profile mutations.
- Physics manipulation: preferred server authority, verify network ownership; caps and correction for fallback.
- Score/rewards duplicate: centralized unique round result, no client totals, transaction/retry design.
- Malformed input/oversized payload: narrow schema, bounds validation, reject early before costly operations.
- Client disconnection/timeout: stale input neutral within reasonable time, cleanup and safe round state.
- Spawn protection abuse: cancel on valid attack or leave conditions, server timestamps, measurable.
- Asset/third-party model scripts: inspect and strip unapproved scripts/modules before import; audit dependencies and licenses. Avoid unknown free model executables.
- Production data contamination: distinct development experience and data namespace/test adapter; fail closed on wrong environment.
- Logs privacy: internal aggregate telemetry, no auth info/private data.
- No indiscriminate bans on latency; distinguish invalid protocol from ordinary network delays. Record evidence and use staged mitigations.

### 8.4 Replication quality and tests

Separate visual responsiveness from authority: client anticipates muzzle/sound/recoil HUD; server confirms ammo/HP/hits. Deduplicate predicted effect events by local sequence and authoritative event ID. Remote player camera/limbs use engine replication; do not client-write replicated physics to smooth other players. HUD receives initial snapshot before deltas; request/resync only when necessary, rate-limited. Server match clock synchronizes scoreboard. Use StreamingEnabled only after testing rigs and arena availability; choose appropriate atomic/persistent streaming configuration for critical rig/map pieces with measured memory tradeoff, wait for essential assets with timeout and fallback. Test distant spectator, join mid-round, missing visual art, respawn, app focus, high ping and packet loss.

Record tests at two or more real clients and Studio multi-client. Latency targets are test scenarios, not promised production results: 0–30 ms local; 80–120 ms moderate; 180–220 ms high. Use supported Studio network emulation where available; if unavailable record real measured ping. Test full interactions: moving and turning, both fire, hits, blast knockdown, recover, simultaneous disable, reconnect, round transition, ownership observation. Measure p95 input-to-visible response, visible corrections, server CPU, FPS, bandwidth using official profiling methods.

## 9. Match, level design and game loop implementation

### 9.1 Match rules

Server runs a single arena/match per server at release; avoid cross-server matchmaking until basic queue works. Players join a lobby/garage area or presentation scene, then opt into queue. Minimum 2 players; target 6; matches start when sufficient players and intermission expires. In test allow 1 plus dummies with rewards off. Balance teams by player count and avoid placing everyone on one team; if party support later, preserve party fairness and capacity. No ranked skill matchmaking v1. Late joins wait for next round by default, or allow fill only before first 60s if one team lacks players and fair balance possible; document choice. Disconnect cleanup: remove active mech, stop input, update count; if team empty after reasonable grace (e.g. 15s), end as abandoned without excessive rewards; no infinite farming. If a match has insufficient players, return to waiting state. At overtime, first valid elimination wins; timeout draw. Server scoreboard includes kills/assists/deaths/damage and team score; no public shaming presentation.

Round:
- WAITING: queue count, training option.
- INTERMISSION: 20s countdown, loadout selection; lock final loadout near deploy.
- DEPLOYING: choose player/team spawn and create validated rig; ready timeout; handle failed asset with known fixture only in Dev, disable in live if critical.
- ACTIVE: countdown, score, player disable/respawn, anti-idle handling respectful.
- OVERTIME: tie rule, visible timer and no sudden hidden rule change.
- RESULTS: 12–18s outcome, personal stats, rewards, requeue.
- CLEANUP: close old event scopes, clear runtime instances, reset arena state, save reward results, return to lobby.
- Profile saving asynchronous and bounded, no infinite round waits if data store transient failures. UI distinguishes pending saved status if necessary.

### 9.2 Arena recommendation: Foundry Yard

Working theme: industrial sci-fi scrapyard / mech testing facility with high readability. Original art, visual team colors restricted to spawn markers and team cues; neutral environment palette. Design for 3v3 with cover, flanks, medium open zones and enough room for unstable mechs to turn/recover. Build graybox entirely before detail. No destructible buildings in v1; small local cosmetic debris only.

Suggested starting dimensions (studs): playable 160 x 130, floor to ceiling 35 or open above; central contested plaza ~45 x 40; two side lanes ~16–24 wide; approach route length ~65–90 from spawn to center; medium/short sightlines alternating cover. Symmetric or rotationally balanced traversal, not necessarily identical aesthetics. Place a central low platform with wide gradual ramp on both sides, avoid stairs with individual risers until controller handles them; use invisible smooth ramp where visual stairs exist. Maximum tested walkable slope governs ramp pitch. Provide hard cover at ~15–30 stud intervals, avoid too many small colliders. Ensure key covers block raycasts and physical travel, not decorative transparency. Use map bounds plus clear visual walls, not invisible arbitrary death plane. Fall/out-of-bounds returns/disable according to match rule with anti-abuse scoring; protect recovery zones. Avoid spawn-to-spawn direct sight, campable single exit, door narrower than mech clearance, deep prop pockets and colliders that snag limbs.

Conceptual top-down layout:
```text
Team A protected staging
    north flank route -- cover -- side platform
    main approach ----- contested plaza ----- main approach
    south flank route -- cover -- side platform
                               Team B protected staging
```
B can make a better graybox after testing actual mechs. Do not lock final map art before step, turning, recovery, camera and weapon range metrics are measured. A provides spawn/cover query contracts and test fixture. B builds readable asymmetrical dressing over balanced routes. At least two exits per spawn, protected spawn volume, no firing from safe zone indefinitely, and cover near exit. Longer objective mode may come later; no capture points in v1 unless scope revised.

### 9.3 Arena contract

```text
ArenaTemplate (Model)
  Geometry (Folder)                    [world colliders/anchored models]
  Collision (Folder, optional)         [simple invisible geometry]
  Dressing (Folder)                    [noncolliding props]
  Gameplay (Folder)
    SpawnA_01..04 (tagged markers)
    SpawnB_01..04 (tagged markers)
    LobbySpawn
    CameraPreview
    Bounds (volume)
    KillPlane or OutOfBounds volume
    SpawnProtectionA/B (volumes)
    TestCheckpoints (optional only in dev)
  LightingPreset or manifest key
  Metadata: ArenaId, ArenaContractVersion, AssetKey
```
Markers: anchored, invisible, noncolliding, query/touch as specified, orientation indicates facing. Use tags/attributes validated by ArenaService, avoid reliance on child ordering. No unapproved scripts in prefab. All gameplay geometry anchored; no dozens of live movable props until performance measured. Scene clone into ArenaRoot, clean up existing arena safely, load lighting preset intentionally, ensure streaming. Validate spawn count, team ID, floor clearance for largest chassis, overlap, bounds, spawn exits, raycast occlusion, no unanchored map clutter.

Graybox playtest route: spawn A/B; perform longest sprint, 180-degree turn, strafe between covers, ramp ascent/descent, edge stop, blast near wall, recover at cover corner, camera near pillar, shoot from all lanes, spawn camping attempt. Compare route times and coverage; adjust before final model. B records readout and screenshots; A changes controller only when appropriate.

### 9.4 Training and onboarding run

Training zone separate from live combat, isolated target set and no rewards exploitable. Guided stages using interaction completion instead of long text: move/turn, aim target, fire/reload, throw utility at stationary target, experience a scripted safe mechanical bump and recover, select loadout, join queue. Provide skip/replay. Show contextual controls and cooldown, success feedback and short progress. Dummies use simple server-owned mech body or target fixture; no AI combat opponent required. Test training with fresh profile and mobile/gamepad. If tutorial interrupted, persist completion only if completed or chosen skip according to design. Repeatable sandbox for developers with diagnostics disabled in public servers.

## 10. Inventory, progression and persistence

### 10.1 Item model and inventory

Reuse the prior project's working inventory UI components, icon templates and server patterns after the reference audit, preserving visual hierarchy and reliable pieces. This game inventory is a collection and loadout manager, not physical backpack loot. Every item metadata has id, item type, display name/description key, icon asset key, rarity-style presentation only if purely visual, slot, compatible chassis/mounts, unlock condition, and optional cosmetic material. All core chassis, primary choices and abilities available initially to test fairness; progression unlocks cosmetic paint/decal/trim, banners, alternate nonfunctional shell skins. No randomized purchases. No duplicate inventory entries for nonstackable cosmetics; no trading or scarcity economy in v1.

Inventory categories: Chassis, Primary, Secondary, Utility, Cosmetics. Ability fixed by chassis (display explanation); melee universal. Loadout slots: chassisId, primaryId, secondaryId, utilityId, cosmetics by slot. Server validates slot type, ownership, chassis compatibility, unique item constraints and state. Changes only in lobby/intermission before lock; match snapshot prevents mid-round gear swap exploit (switch primary/secondary allowed in match). On missing/deprecated item migrate to safe defaults and notify UI. Revalidate after schema updates. No cosmetic changes affecting collider geometry, hitbox or attributes.

### 10.2 Progression baseline

Level is deterministic from lifetime XP; formula/config table displayed. Starting example XP: 50 completion, 20 win, 10 draw, 5 per valid elimination (cap 30), 3 per assist (cap 18), participation eligibility based on actual activity/time and match integrity. Adjust rates through playtesting; avoid incentivizing abandoning objectives for damage spam. No reward for aborted developer test, intentionally repeated self-disable, friendly damage or private debug matches. A player who disconnects receives only documented eligible reward if result computed and transaction applied; never duplicate through reconnect. Example cosmetic unlock milestones: level 2 color, level 4 decal, level 6 trim, level 10 banner. All unlock triggers idempotent; UI explains next milestone. Fairness first: cosmetics and titles only; no paid or earned damage advantages. Progression can remain deliberately lightweight for v1.

### 10.3 Profile schema

Sample conceptual JSON (server-owned, actual serialization validated):
```json
{
  "schemaVersion": 1,
  "xp": 0,
  "unlocks": {"cosmetics": ["cosmetic.paint_default"]},
  "loadout": {
    "chassis": "chassis.striker",
    "primary": "weapon.pulse",
    "secondary": "weapon.sidearm",
    "utility": "utility.blast_charge",
    "cosmetics": {"paint": "cosmetic.paint_default"}
  },
  "stats": {"matches": 0, "wins": 0, "eliminations": 0, "assists": 0},
  "tutorial": {"status": "new"},
  "settings": {"musicVolume": 0.7, "sfxVolume": 0.8, "shake": 0.5, "sensitivity": 1},
  "recentRewardIds": []
}
```
Server derives level from XP, clamp and migrate settings/fields. Stable IDs independent from asset versions. Do not store entire player rig or arbitrary Instance objects. Bound recent transaction IDs and use transaction design robust against retries; don't assume simply trimming dedup history guarantees exactly once for delayed retries. Architect durable reward idempotency with conflict/retry rules and documented limits. Data store keys versioned by environment; no production data reads from Studio unless specifically safe. Respect current Roblox data budgets, session locking/ownership and shutdown timing. Reuse audited reference profile library if suitable rather than write risky custom session lock. If custom persistence is necessary, design testable abstraction and atomic update semantics; use current official APIs, protect concurrent servers, retries with backoff/jitter and request budget. Use a local in-memory adapter for Studio tests by default. Save periodically with randomized interval, on critical changes if budget permits, on leave and shutdown bounded; do not save on every shot. Never save fallback default when load failure left unknown real data. Log safe aggregate error counts; give player retry message and avoid destructive loops. Migration pure functions and fixtures; test corrupt/missing/old/future schema handling. Client only sees projection of relevant profile fields, never lock metadata or data store keys.

### 10.4 Inventory and UI server API

Server operations: Get initial profile projection after load, Equip(slot, itemId, requestId), ChooseChassis, SetCosmetic, UpdateSettings with allowed keys and bounded values; client requests only, server responds state revision or reason enum and UI updates. Use optimistic visual selection if desired but authoritative acknowledgment determines equipped state. Idempotent request IDs scoped/session; no client mutation of ownership. Reject unknown fields, invalid slot/item combinations, in-match modifications. Persist profile after accepted changes using owned session. Add tests for item compatibility, defaults, migrations, invalid payload, duplicate equip, lost acknowledgment, reconnect and reward dedup.

## 11. UX, interface and accessibility

### 11.1 Visual direction

Use reference project's proven UI icon templates, inventory interaction structure, theme tokens, component patterns, navigation and responsive layouts after evidence/permission audit. B should capture reference screenshots (where authorized), list reusable component paths, import suitable icons and adapt to the industrial mech theme. Do not copy old text, existing anime/game-specific artwork or unnecessary features. The new visual identity: dark gunmetal/graphite, restrained cyan/amber accents, strong team colors, clear typography, compact sci-fi panels. Avoid excessive neon gradients/glow, cluttered labels, tiny typography or motion competing with aim. Use visual cues plus shapes/text for teams and statuses, never color alone. Aim at clean premium presentation with readable information in action.

Token file: palette background/surface/outline/primary/accent/success/warning/damage, typography sizes/weights, corners, spacing steps, icon size, transition timing, focus indicators; B owns design tokens and icons with A review if code changes. Reuse existing licensed font/icon assets. Build one set of atomic controls: button, tab, stat bar, weapon tile, item tile, tooltip, modal, badge, toast, timer, settings toggle/slider, score row. Use consistent component API and theme; avoid duplicated GUIs. If reference uses Fusion/React/other verified framework, preserve it if compatible and team knows it. Otherwise use native Roblox GUI plus simple controllers, not multiple frameworks. Decide one ownership model per ScreenGui: Git-managed layout/scripts or Studio package, explicit binding contract; do not let Rojo overwrite B's layout.

### 11.2 Screen flows

| Screen | Required content/actions | State/data |
|---|---|---|
| Loading | Progress, clear retry/failure, accessibility | bootstrap/profile/asset readiness |
| Main garage | Visible original mech preview, Play, Loadout, Training, Settings | profile, availability |
| Chassis selection | 3 cards, stats comparison and readable ability description | chassis defs/loadout |
| Inventory/loadout | category tabs, equipped slots, inspect item, equip confirmation/rejection, locked cosmetics reason | item defs/ownership |
| Queue/intermission | joined status, player count, countdown, cancel, loadout lock | match snapshot |
| Live HUD | HP, stability, heat/ammo, utility and ability cooldown, crosshair, score/timer, contextual recover prompt | replicated game state |
| Scoreboard | teams, player stats, team score; clear focus/close | match state |
| Disabled/respawn | reason, countdown, controls guidance, spectate if supported | state/epoch |
| Results | team outcome, personal KPIs, XP earned, new cosmetic unlock, continue | unique round result |
| Settings | volume, shake/reduced motion, sensitivity, aim controls, UI scale where possible, bindings info | profile settings |
| Tutorial/training | step, action prompt, progress, skip/restart | training state |
| Error/toast | actionable concise reason, retry/back | structured error codes |

HUD positions: score/time top center; health/stability bottom left or lower center; primary/secondary/ammo bottom right; ability/utility icons adjacent; reticle center; contextual instructions near lower center, do not obscure aim; hit confirmation brief. Contrast sufficient over bright arena. Team names/markers readable and occlusion policy consistent. Fall HUD shows RECOVER action and stability without screen lock. Damage indicator direction and intensity capped, no flashing full-screen effect. Garage preview via ViewportFrame or safe demo scene, no runtime physical controller needed. Replace preview assets when manifest updates; camera not affected by gameplay. Inventory empty states, failed initial data, loading, disabled equip, unknown icon fallback, missing art and localization overflow. Use actual scaled test across 16:9, ultrawide, 4:3 and mobile safe areas. No hover-required actions on touch. Focus order for gamepad and visible selection. Modal only when necessary; input captured by UI correctly. UI animation short 0.15–0.3s standard, reduced-motion mode removes unnecessary movement; do not block state transitions on animation completion. Pool dynamic entries, disconnect on rebuild.

### 11.3 UI implementation contract

A provides `UIStore` with immutable/observed projections: session, match, mech, loadout, inventory, settings, notifications; client controllers dispatch intent through Net. B provides token spec, icons, layout template/asset keys and motion examples. Bind nodes by documented key/group; check required descendants/class before use and fail with clear error in Dev. No UI directly updates server owned stats. Developer data fixture populates each screen in Studio without live production data. Use same fixtures and localization strings in tests. Test real data transitions, not only screenshots. For every UI component specify expected properties, events, disabled/loading states, key navigation and asset fallback. Preserve reference template ownership and exact reusable icons only with approved access.

## 12. Technical art, 3D models, Blender and asset pipeline

### 12.1 Art deliverables and style

B directs original silhouettes: Striker modular medium, Scout thinner articulated shell with readable feet and compact cockpit, Bastion broad armored chest and stable feet. All share agreed rig/mount contract; differences deliberate. Example style: hard-surface sci-fi panels, bevels, mechanical joint housings, weathering restrained, readable silhouettes at camera distance. No direct recreation of named existing game characters/assets. Pilot visible in safe cockpit window/open harness. Avoid sharp transparent surfaces masking pilot. Distinguish chassis by silhouette + badge + animation/ability telegraph, not color alone.

Deliverables v1:
- 1 RigV1 primitive fixture (A with B input), 1 final shared compatible shell family, 3 chassis variations (reuse shared parts when sensible).
- Primary pulse, scatter, charge weapons; sidearm; utility charge visual; optional shove fist effect (same mount contract).
- Common weapon mounts, pilot cockpit marker, balance/foot/effect markers.
- 1 graybox arena, 1 final industrial arena, modular cover kit.
- Prop set: crates, barriers, industrial beams, floor panels, vents, spawn gates, signs, lights, pipes, shielded machinery. B decides final quality; Blender MCP may produce simple blockouts/utility props, not replace curated mech design.
- UI icons, chassis portraits/preview, team markers, skill icons, cosmetic palette.
- VFX templates for hit, blast, muzzle, smoke, recovery, boost/brace, disable/powerup.
- Animation/pose assets where necessary, original or approved audio.
- Source files, export presets, preview thumbnails, manifest and validation evidence.

### 12.2 Blender authoring standard

B owns manually authored important suit models and final art. Agents can assist with naming, modular geometry generation, export scripts, transform cleanup, UV checks, preview, simple repetitive props. Use reference assets if owned and compatible. Work on copies of source .blend. Structure scene collections: Reference (non-export), Blockout, Colliders, ChassisVisuals, MountMarkers, Weapons, MapKit, Export. Each asset has one clear root, object names match contract, no duplicate suffix confusion. Keep origins/pivots at attachment/joint locations or documented transforms; apply intended rotation/scale before export, ensure positive scale/no accidental mirror normals. Avoid hidden objects included accidentally; remove unused materials and non-export helpers from export selection. Use reasonable bevels, smoothing/custom normals, UV islands, texture packing/material separation, consistent texel density. Check mesh normals and holes/artifacts. Do not merge parts across joints. One visible object per mechanical section where practical; multi-piece visual armor can weld to same collider. Avoid relying on full armature skinned animation to drive physical colliders; bones may animate cosmetic elements only.

Create scale/axis calibration export first (known 1/2-stud cube after conversion) and verify in Studio. Choose Roblox-supported import formats/settings (e.g. FBX or glTF where supported) after actual importer test. Use consistent export preset in source docs including selected objects, transforms, axis/scale, material export, triangulation strategy and texture path policy. Validate resulting dimensions/orientation and marker offsets in Studio. Re-import one test asset and compare collider and mount alignment. Studio MeshPart collision fidelity choose appropriate simple/box/hull based on gameplay; for rig collision prefer proxies. Avoid high fidelity collisions on decorative visuals. Set render fidelity appropriately and measure.

### 12.3 Asset budgets (initial targets; measure actual place)

| Asset type | Initial budget/preferences |
|---|---|
| Rig physical links | ~10–12, keep total dynamic constraint count bounded; no loose parts |
| Mech visual triangles | target 12–25k total at close LOD per chassis, reduce if performance warrants |
| Weapon meshes | target 1–4k triangles each |
| Modular props | ~100–1500 triangles depending size, reuse/instance patterns |
| Texture | typically 512–1024 per asset/material atlas, 2048 only justified focal mech/details and tested device memory |
| Materials | limit unique materials/texture sets, reuse atlas/surface appearances |
| Map geometry | anchored modular kits with simplified collision; profile actual part/mesh count and draw calls |
| VFX | pooled, bounded emitters/particles, afterglow limited; scale down with setting/device |
| Sound | short spatial cues with distance falloff and concurrency cap; no dozens of layered loops |
| Animation | short reusable pose clips; no physics-invalidating locomotion animation |
| Package increments | one cohesive asset family per revision, no dependency hidden in untracked scene |

These are internal targets, not Roblox hard limits. Verify platform import limits and performance with current official docs; lower complexity when actual devices need it. Texture source may be higher res retained outside runtime. Optimize real bottleneck (physics, draw calls, particles, memory, network) based on profiling, not triangles alone.

### 12.4 Source storage, exports and runtime manifests

Use Git LFS for approved large editable binaries if repository/account supports it and both installed; otherwise choose shared authorized source storage with immutable version/hash and exact retrieval instructions. Do not commit enormous intermediate mesh caches, render output, automatic Blender backups or user paths. Commit small docs, source markers, low-detail previews and export scripts. Never assume a .blend uploaded to Git automatically becomes a Roblox MeshPart. Roblox import and publish permissions separately verified by B/A. Integrate final art as Roblox packages in Asset place; record package/version in manifest, update selected Dev copy deliberately; do not auto-update uncontrolled stable/prod package copies. Validate version-specific behavior of Roblox packages. For binary change Git PR links source metadata and Studio package version, plus before/after evidence. Keep A/B assigned user places; only merge reviewed package revision into integration. Revert to previous compatible package and code if problem.

Manifest shape (example; fill actual IDs only after creation):
```json
{
  "schemaVersion": 1,
  "assets": [
    {
      "key": "mech.striker.shell",
      "kind": "RobloxPackage",
      "status": "placeholder",
      "owner": "B",
      "contractVersion": "RigV1",
      "sourcePath": "assets/source/mechs/striker.blend",
      "sourceRevision": null,
      "robloxAssetId": null,
      "packageVersion": null,
      "expectedRoot": "Striker",
      "requiredMounts": ["PilotMount", "WeaponPrimary", "CameraTarget"],
      "licenseStatus": "original_team_work",
      "fallbackKey": "fixture.mech.primitive"
    }
  ]
}
```
Add entries for map, weapon visual, icon, texture, VFX, sound, animation. Include status placeholder/review/approved/deprecated, owner, dimensions where needed, version/hash, permission verification, dependent contract, safe fallback. Validate duplicate keys, missing approved ID/version, required attachment/class/tag counts, extra scripts, anchored dynamic bodies, collisions, geometry extents, asset loading and permission. Missing final art may use fixture only in development; public release cannot silently use debug placeholders for core assets. B handoff includes exact import path and data model observation, A tests actual prefab with current controller.

### 12.5 B's model delivery checklist

- [ ] Original/authorized source with clean named hierarchy.
- [ ] Studio scale/orientation verified with calibration object.
- [ ] Each dynamic visual component maps to one physical body; no mesh spans moving joints.
- [ ] Collider and mount offsets fit frozen rig contract; cockpit avatar clearance tested.
- [ ] Mesh surfaces, UVs, normals, textures and materials inspected at intended camera distance.
- [ ] Visual parts correctly noncolliding/massless where applicable; no rogue scripts/constraints.
- [ ] Required marker attachments named and verified; no duplicate names.
- [ ] Preview in rest, walking, fallen, recovery and weapon aim poses (not just static render).
- [ ] Package/source versions and access verified by other account/Dev place.
- [ ] Manifest updated, screenshot and actual Studio QA recorded in handoff.
- [ ] Integration with rig fixture passes; no substantial measured performance regression.

## 13. Animation, VFX and audio

### 13.1 Physics-aligned animation

Mech locomotion is the physical active ragdoll. Procedural stance/step controllers and joint target curves drive physics; authored animation can inform desired joint angles offline or serve purely cosmetic pistons, cockpit posture, antenna, recoil flashes, weapon parts and garage preview. Do not Motor6D animate physical limb assemblies while constraints simultaneously try to drive them. If desired animation reference is converted to joint angle targets, sample bounded curves and actuator limits; test compatibility, do not snap. Pilot animation (seated idle, aim posture) is cosmetic and should not fight attached mechanism. Author reset/get-up reference poses with exact orientation; A converts to bounded controller targets, not direct forced position. Trigger state-specific feedback from authoritative state and timestamps; transitions interrupted safely on disable/respawn. Avatar type differences tested. Any uploaded animations use approved group ownership and permission, record asset ID in manifest.

### 13.2 Effects design matrix

| Event key | Visual feedback | Audio feedback | Owner/authority |
|---|---|---|---|
| fx.mech.spawn | brief powerup ring/light | startup chime | B assets, server event |
| fx.weapon.muzzle | small flash, directional tracer | concise pulse sound | local predicted + server dedup |
| fx.impact.armor | sparks, small armor flash | metallic ping | validated hit event |
| fx.utility.warning | clearly visible timed marker | warning tone | server timing, client render |
| fx.utility.blast | stylized expanding shock ring, dirt/smoke | spatial low burst | server detonation event |
| fx.mech.unbalanced | core status glow, leg sparks lightly | cue optional | state change |
| fx.mech.fallen | ground puff on physical contact | mechanical thud | bounded contact event |
| fx.mech.recover | actuator glow | recovery cue | state event |
| fx.ability.dash | airflow/trail | brief thrust | server approval, local anticipation |
| fx.ability.brace | readable grounded shield-like accents | lock-in cue | state event |
| fx.mech.disabled | lights dim, short mechanical smoke/sparks | power-down | server disable, bounded lifetime |
| fx.ui.confirm | reticle marker or slot effect | UI blip | confirmed UI/action |

EffectDef includes key, template asset key, attachment slot or world origin, lifetime, max count, quality tier, emission count, scale range, distance cull, audio key. All callbacks tracked. VFX effects only cosmetic; cannot modify damage/collision or trust arbitrary client-sent magnitude. Pool tracers and noninteractive local effect containers; reuse instances with reset rather than clone per pellet; cap active effect count and distance. For effects originating from another player, render only when visible/relevant where feasible. No extended full-screen flash, flashing repetition or obscuring reticle; reduce-motion/quality options. Team cues readable even without color; use shapes/symbols. B builds templates in approved Content and documents emitter names/lifetime; A exposes typed event adapter and guarantees effect contract. Missing effect key uses harmless fallback and logs once.

### 13.3 Audio pipeline

Use team-authored or properly licensed audio and assets authorized for the target experience. Do not copy protected tracks or reconstruct reference music. Record source/license/asset ID, trim/crop approved sources, normalize within sensible mix, test on low-volume headphones/device. Separate master, music, environment, SFX and UI categories; per-player volume settings, spatial falloff, max concurrent voices. Important sounds: movement servo/footsteps (rate based on actual step/contact, not per frame), pulse/impact, utility warning, brace/recovery, disable, menu confirmation, score/time cues. Music optional original/authorized, avoid masking combat cues. B owns audio selection and creative mix; A event triggers, pooling, settings persistence. No voice chat required. Missing audio never blocks gameplay.

## 14. Testing, observability and quality gates

### 14.1 Automated checks

Reference's actual testing framework takes precedence if compatible. Pure Luau fixture tests for math, finite validation, state transitions, data definitions, schema migration, loadout compatibility, reward idempotency, damage falloff and score rules. Use deterministic time/random sources. Integration tests in Studio for instance hierarchy, joints, spawn/despawn, remotes, world raycasts, match and cleanup. Never mock Roblox physics and claim it passed real physics. Automated checks should catch meaningful failure; do not generate trivial mirror tests. Register test names and expected failure evidence; when fixing bug add targeted regression if appropriate. Use disabled development-only diagnostics in production; guarantee no debug remote allows bypass. CI fails on invalid contract/config, shared require cycles where detected, formatting/lint/type/build/test failures. Check asset manifest independently of actual Studio access; actual package QA in Studio.

### 14.2 Test matrix

| ID | Scenario | Pass criteria |
|---|---|---|
| SET-01 | Fresh clone (A/B) | Pinned tools install, build/check, correct Rojo sync, actual startup |
| RIG-01 | Primitive ragdoll drop | Constraints preserve links; no repeated physics explosions or body detach |
| RIG-02 | Stand idle 60s x 5 | No spontaneous fall on flat floor, bounded drift/velocity |
| RIG-03 | Move/turn/brake 30 cycles | Predictable acceleration/stop, no uncontrolled flings, no foot lock |
| RIG-04 | Slopes/edges/cover | Intended ramp traversable, fail gracefully beyond limits, recovery possible |
| RIG-05 | Controlled external bump | Small hit stagger, strong hit can fall, no teleport, recovery returns control |
| RIG-06 | Spawn/fall/recover 20x | No stuck permanent state, bounded reset, no accumulating constraints |
| PIL-01 | R6/R15/avatar accessories | Pilot follows mount, no conflicting force, camera/reset works |
| CBT-01 | Gun/pulse/empty/reload | Server ammo and damage correct, no wall shot, client feedback reconciles |
| CBT-02 | Blast near/far/cover | Damage/knockback falloff, one target hit per detonation, cover rule |
| CBT-03 | Ability cooldown/heat | Valid use only, no bypass on swap/respawn, visible feedback |
| CBT-04 | Friendly/no-protection/spawn | Correct team damage rules, protection cancels appropriately |
| NET-01 | 2 players movement/impact | Both observe consistent position, fall and recovery within measured tolerance |
| NET-02 | 4–6 players 3 matches | No score/HP divergence, no persistent desync, cleanup stable |
| NET-03 | Latency 80–220ms scenarios | Input responsive enough; corrections documented; fairness gate |
| NET-04 | Invalid payload/spam/stale epoch | No unauthorized damage, score, inventory or physics action |
| MAT-01 | Round time/score/overtime | All transitions and timers correct, draw rule, one results event |
| MAT-02 | Mid-round join/disconnect | Safe state, roster updates, no stale mechs |
| MAT-03 | Respawn/camping | Safe spawn selection, protection and camera reset |
| DAT-01 | New/old profile | Defaults/migration correct, unknown fields safe |
| DAT-02 | Failed load/save/retry | No overwrite, clear UI, retry bounded |
| DAT-03 | Duplicate result/reconnect | No duplicate reward or unlock |
| UI-01 | Loadout/locked/empty/failed | All states rendered correctly, invalid equip denied |
| UI-02 | Mobile/gamepad/resolution | Reachable buttons, no clipping or stuck focus, usable aim |
| MAP-01 | Spawn/routes/clearance | Both teams balanced travel, no choke from mech geometry |
| ART-01 | Final mech import and rig | Contract validation, visuals retain pose/scale, no rogue scripts |
| ART-02 | Effects and audio stress | No runaway emitters/voices, readable during fight |
| PERF-01 | 6-player normal, 8 stress | Profile actual FPS/server step/network/memory; within agreed budget |
| PERF-02 | 20 rounds or 30min soak | No unbounded active instances, connections, memory or repeated errors |
| REL-01 | New-player release walkthrough | Entire loop and save/rejoin verified; no dev controls exposed |

Use precise pass criteria for physics after baseline: record target and actual measurements. Example: on flat floor static idle drift ≤1.5 studs over 60s after settling; no fall in 5 runs; recovery succeeds within 3s at least 9/10 clear-floor trials; core velocity never exceeds defined sanity cap during normal inputs at target chassis. These are provisional and refine after test. Avoid misleading claims: a human may decide a 120ms correction is unacceptable even if logic works. Compare active ragdoll to assisted version and capture videos. Mark PASS, FAIL, BLOCKED or NOT_RUN and why, include commit, package version, place environment, player/device count, test conditions. Create issue IDs for failures and rerun affected tests.

### 14.3 Performance budgets and measurement

Baseline target: 60 FPS desktop mid-range, 30 FPS stable on supported lower-end mobile; actual device profiling determines release. Server simulation should maintain target engine step budget without sustained spikes at 6 players. Example 60 FPS client frame budget ~16.7ms, 30 FPS ~33.3ms; profile CPU/GPU separately. Aim p95 client frame time ≤33ms on baseline mobile in actual 6-player match; desktop good experience aim ≤16.7ms typical. Track server script CPU time, physics step, memory, replication traffic, instance count, active constraints, active projectiles, particles, audio voices, UI update rate, reconnect cleanup. Use Roblox MicroProfiler, developer console, performance stats and Studio reports as supported, document exact tools. Compare primitive and final art versions. Start with 6 active rigs, stress 8 for headroom; do not advertise >6 before tests. Optimize collision simplification, reduce self-collision, bound force loops, share query filters carefully, avoid per-frame allocations and remotes, cull VFX and map detail, use pooling, reduce render update work. No fake precision: test results reported from actual measurements, adapt budgets.

### 14.4 Diagnostics and QA

Dev-only debug overlay: state, epoch, owner mode/observed ownership, grounded flags, core tilt/speed/angular speed, force/torque budget, stability, active joint count, current target velocity, network sequence/reject counts, simulation rate, match state, active projectile and effect counts. Draw support, foot contacts and collider axes only when enabled in Dev. Disable diagnostics and fixture spawn commands in production by environment check. Use test command interface restricted to local/authorized Dev; never client grants itself debug access. Log structured categories with task/round IDs and reason codes, sample repetitive events, cap storage. Error triage severity: P0 crash/data corruption/security bypass; P1 match impossible/major physics or network bug; P2 visible bug/workaround; P3 polish. Block Release for any P0/P1 unresolved. For bug report include exact steps, observed/expected, commit, package versions, device, latency, screenshot/video, relevant sanitized logs.

## 15. Implementation roadmap: 12 gated phases

This is 12 phases numbered 0–11. Work can overlap only where dependency is satisfied. Time estimates deliberately omitted until actual team availability, AI capability and reference complexity measured. Scope is for two developers; favor an excellent vertical slice before expanding. `Mxx-Axx` and `Mxx-Bxx` identify initial tickets. During Phase 0 put these into BOARD with status READY/BLOCKED, explicit prerequisites, acceptance and owner. Split tickets into smaller tasks where appropriate, preserving dependency relationships. Every gate requires recorded evidence, not a plan or commit alone.

### Phase 0 — Repository, toolchain, reference audit and onboarding

Goal: new private repo and both environments working independently. A starts, B verifies; no gameplay dependencies.

| Ticket | Owner | Output / acceptance |
|---|---|---|
| M00-A01 | A | Inspect authorized reference checkout and Studio assets, record actual commit and reuse matrix; blocker if private inaccessible |
| M00-A02 | A | Decide source ownership ADR and private repo mapping; create tracked master plan/AGENTS/CLAUDE/shared IDE rules |
| M00-A03 | A | Pin Rojo/Wally/tools, scripts, CI, simple source mapping; verify local check and build |
| M00-A04 | A | Create correct Dev/Asset/User/Stable development environment and sentinel; verify Rojo/MCP smoke test |
| M00-A05 | A | Create private GitHub repo, initial reviewed code/doc commit, push and handoff URL+revision; arrange B permissions |
| M00-B01 | B | Clean clone, bootstrap, actual check and Studio playtest from B account |
| M00-B02 | B | Blender MCP smoke and source storage/LFS/asset permission verification |
| M00-B03 | B | Read audit, confirm art reuse and UI icon permissions, PR onboarding evidence |
| M00-A06 | A | Review B evidence, merge and mark gate; baseline tag dev-setup-v1 |

Gate: Section 4.9. Parallel note: B can inspect the old project's art without waiting for new repo permissions, but cannot commit into new project before bootstrap.

### Phase 1 — Contracts, design and primitive testbed

Dependency: validated Phase 0 or isolated contract-only work with known tool blockers. No final 3D.

| Ticket | Owner | Output / acceptance |
|---|---|---|
| M01-A01 | A | Create explicit service startup, typed config, IDs, controller lifecycle conventions; clean play launch |
| M01-A02 | A | Define RigV1 segments/axes/dimensions/mounts, collider tags, asset validator and primitive fixture |
| M01-A03 | A | Build flat physics test range, slopes, walls, targets; dev-only diagnostic overlay skeleton |
| M01-A04 | A | Define NetV1, state machine and client input schema; mock state fixture |
| M01-B01 | B | Original visual direction, scale board, silhouette and pilot mock; approve target sizes |
| M01-B02 | B | Rig visual test piece + Blender export/import calibration, marker naming proof |
| M01-B03 | B | Inventory/icon reference audit with actual paths/asset permissions and proposed theme |
| M01-B04 | B | Arena route concept graybox sketch; map clearance requirements jointly reviewed |
| M01-A05 | A | Joint review freeze RigV1, AssetsV1, MapV1, NetV1 initial; update contracts and validators |

Gate: primitive model imports/spawns and validates; B can create a correctly aligned test shell; A/B agree on dimensions and mount names; dev fixture runs; actual reference reuse findings tracked. Do not start final shell prior to contract review.

### Phase 2 — Active ragdoll proof of concept

Dependency: RigV1 and primitive fixture. A mostly coding; B blockout and feedback.

| Ticket | Owner | Output / acceptance |
|---|---|---|
| M02-A01 | A | Ragdoll constraints/anti-self-collision, drop and rest tests, debug drawing |
| M02-A02 | A | Bounded torso upright, yaw and support detection; idle 60s tests |
| M02-A03 | A | Mass-scaled acceleration/brake/turn, basic input/camera, no CFrame locomotion |
| M02-A04 | A | Procedural assisted gait and slopes; measurable walk/turn/stop criteria |
| M02-A05 | A | Tilt/state, stability, fall/recover, safe reset; 10 recovery trials |
| M02-A06 | A | Pilot attach/detach, spawn/reset/disconnect cleanup; R6/R15 check |
| M02-B01 | B | Iterate low-detail mech visual shell on actual fixture; provide proportion/clearance feedback |
| M02-B02 | B | Build graybox cover/ramp/door test kit, not final arena |
| M02-B03 | B | Capture gameplay feel observations and model movement poses; flag joint clipping |
| M02-A07 | A | Tune from human tests, record config and benchmark, verify no idle collapses |

Gate: RIG-01–06 and PIL-01 pass baseline. The mech feels controllable, heavy, reacts to bump and recovers. A and B actually play it. If core fails, fix architecture here; do not hide behind polished art. Lock rig dimensions or approve revised contract before B final modeling.

### Phase 3 — Multiplayer physics and network vertical slice

Dependency: stable local ragdoll. B can begin model shell after RigV1 freeze, but no expensive texture polish until physics multiplayer passes.

| Ticket | Owner | Output / acceptance |
|---|---|---|
| M03-A01 | A | Test server authority/prediction compatibility and traditional server fallback; documented ADR NET-001 |
| M03-A02 | A | Server spawn/session inputs, epochs, validation, state snapshots; reliable lifecycle |
| M03-A03 | A | Multi-client physics interactions, ownership observation, stale input behavior, latency tests |
| M03-A04 | A | Basic target damage and controlled knockback test hook limited to Dev |
| M03-B01 | B | Review final rig markers and start modular Striker shell with approved dimensions |
| M03-B02 | B | Graybox arena modular kit, route scale/cover prototypes |
| M03-B03 | B | Two-client collaborative test; record visual desync or clipping with evidence |
| M03-A05 | A | Resolve net mode, measure 2/4 players and 6-player stress with fixture; update contract |

Gate: actual 2-player interaction reproducibly passes NET-01/03 baseline, invalid input validated, no severe jitter/fling or score-critical ownership bug. Document unresolved 6-player performance targets. If network mode fails, reduce constraint complexity/tune before adding weapons. Do not ship client-owned unsafe physics.

### Phase 4 — Core combat vertical slice

Dependency: network ADR and physics controller.

| Ticket | Owner | Output / acceptance |
|---|---|---|
| M04-A01 | A | DamageService, HP, state guards, attribution, disable/respawn prototype |
| M04-A02 | A | Pulse hitscan, ammo/reload/swap, server muzzle/occlusion and predicted feedback |
| M04-A03 | A | Server blast projectile/game effect, bounded falloff, knockback/stability |
| M04-A04 | A | Shove and recovery integration, ability/weapon definitions and cooldown |
| M04-A05 | A | Core HUD/debug health, ammo, recovery prompt; run CBT/NET scenarios |
| M04-B01 | B | Weapon visual scale/mount blockout and muzzle attachments from contract |
| M04-B02 | B | First hit/muzzle/blast effect template + cue tests (contract version) |
| M04-B03 | B | Finish Striker visual shell if rig stable; package candidate and source export |
| M04-A06 | A | Test one-on-one/2v2 combat on fixture + shell, baseline weapon tuning |

Gate: two players can move, aim, hit, fall, recover, disable and respawn. Server rejects invalid requests and friendly/protected targets correctly. Small controlled prototype is now playable. Freeze initial effect/mount/weapon contracts.

### Phase 5 — Complete match loop and arena graybox

Dependency: vertical slice. B and A work concurrently; match config governs map.

| Ticket | Owner | Output / acceptance |
|---|---|---|
| M05-A01 | A | Match state machine, roster/team/queue/intermission and server clock |
| M05-A02 | A | ArenaService/SpawnService, safe spawn, out-of-bounds, respawn protection |
| M05-A03 | A | Score, overtime/draw, results/reward intent, disconnect/late-join rules |
| M05-A04 | A | Round reset, resource cleanup, basic spectator/garage transitions |
| M05-B01 | B | Foundry Yard full graybox, balanced approaches, required marker volumes |
| M05-B02 | B | Test map with actual mechs, camera, recovery, occlusion and three-route balance |
| M05-B03 | B | On approved graybox, begin original modular art kit and lighting lookdev |
| M05-A05 | A | 3v3 round integration, 3 complete matches, MAT tests and fixes |

Gate: queue to results, score and respawn work in graybox. Both teams have safe spawn routes and movement clearance. No final map detail until route review.

### Phase 6 — Chassis, weapons and skill diversity

Dependency: one mode and core combat. Expand from one verified rig/data-driven behavior.

| Ticket | Owner | Output / acceptance |
|---|---|---|
| M06-A01 | A | Chassis definitions/scaling/validated variants and loadout snapshots |
| M06-A02 | A | Scatter, charge, sidearm, heat if desired; deterministic spread and balance configs |
| M06-A03 | A | Three chassis skills, readable cooldowns/counterplay, no immunity exploits |
| M06-A04 | A | Tune TTK, stability, knockback, acceleration; compare match data |
| M06-B01 | B | Scout and Bastion modular visual variants and verified colliders/mounts |
| M06-B02 | B | Final weapon visuals, utility prop, skill telegraphs and icons |
| M06-B03 | B | Package approved model revisions; all states and performance visual QA |
| M06-A05 | A | Multi-client all combinations smoke test, validator catches bad assets |

Gate: all launch chassis and weapon slots work, no paid/persistent power advantage, match balance readable, final assets fit controller and fixture. If time slips, retain Striker plus fewer weapons and mark reduced scope explicitly rather than ship broken variants.

### Phase 7 — Inventory, persistence and progression

Dependency: stable item and loadout definitions; UI can begin earlier from fixtures/reuse audit.

| Ticket | Owner | Output / acceptance |
|---|---|---|
| M07-A01 | A | Implement/adapt audited profile library, versioned schema and dev adapter |
| M07-A02 | A | Inventory/loadout services, server validation, settings and migrations |
| M07-A03 | A | XP/unlocks/stats with deterministic reward/idempotency and save retries |
| M07-A04 | A | Test failure/reconnect/concurrent scenarios; avoid real prod data |
| M07-B01 | B | Adapt prior inventory visual templates/icons, design cosmetic cards and garage preview |
| M07-B02 | B | Author initial earnable paint/decals/trims and approved icon manifest |
| M07-A05 | A | Bind UI data fixture/API and confirm equip/save/rejoin across two clients |

Gate: DAT/INV tests pass; player can equip, play, earn, save/rejoin. UI pending full polish allowed but data path robust.

### Phase 8 — Full interface, onboarding and device controls

Dependency: UI/data/effect contracts and match loop.

| Ticket | Owner | Output / acceptance |
|---|---|---|
| M08-A01 | A | Client UI state store, screen routing, HUD, scoreboard, respawn and results |
| M08-A02 | A | Garage, inventory and settings functional wiring, loading/error states |
| M08-A03 | A | Training/tutorial, context input prompts, safe skip/replay |
| M08-A04 | A | Gamepad/touch mappings and camera/options, keyboard/touch focus handling |
| M08-B01 | B | Final UI tokens/icons/layout, responsive art variants, motion style |
| M08-B02 | B | Preview scene/portraits, HUD visual clarity, effects and accessibility variants |
| M08-B03 | B | Visual QA multiple ratios/devices, readable controls/icons |
| M08-A05 | A | UI/device integration tests, no state leaks or incorrect inventories |

Gate: a fresh player can learn and finish a match using supported devices; readable UI and loadout/reward transitions without errors.

### Phase 9 — Final arena, art, VFX/audio and polish

Dependency: approved graybox, stable physics and effect APIs. B leads; A handles integration/performance.

| Ticket | Owner | Output / acceptance |
|---|---|---|
| M09-B01 | B | Replace graybox with final modular art while preserving collision/routes |
| M09-B02 | B | Lighting, props, environmental details, spawn signage and team readability |
| M09-B03 | B | Complete VFX templates, LOD/quality variants, original/authorized sound set |
| M09-B04 | B | Final mech/weapon pose corrections and cockpit cosmetics, source/package metadata |
| M09-A01 | A | Effect pooling, dedup, distance/quality culling, audio mix/settings |
| M09-A02 | A | Arena collision revalidation, package manifest and runtime loads, streaming tests |
| M09-A03 | A | Performance profile and optimization of actual scene versus fixture |
| M09-B05 | B | Device quality QA, visual before/after evidence, asset approval |
| M09-A04 | A | Integration review and tagged candidate |

Gate: final art integrated; actual collision behavior retained; assets accessible from both accounts; no unapproved placeholders, severe clipping, unreadable effects or performance regression.

### Phase 10 — Hardening, balancing, closed beta

Dependency: feature complete integrated game.

| Ticket | Owner | Output / acceptance |
|---|---|---|
| M10-A01 | A | Network/remote adversarial validation, state lifecycle, data budget/failure tests |
| M10-A02 | A | 6-player test and 8-player stress, latency, 20-round or 30min soak |
| M10-A03 | A | Fix P0/P1, regression tests, tune based on recorded match outcomes |
| M10-B01 | B | Closed beta visual QA and level readability/route feedback |
| M10-B02 | B | Fix model, collision, mobile art/VFX issues and final accessibility polish |
| M10-B03 | B | Prepare approved marketing thumbnail/icon/screenshots using original project art |
| M10-A04 | A | Fresh profile release walkthrough, package/code pinning, rollback drill |
| M10-A05 | A | Release candidate checklist and Stable sync for human signoff |

Gate: no unresolved P0/P1; all launch-critical tests executed, performance and data persistence acceptable; humans approve fit and feel. If tests need more than two players, arrange trusted playtesters through normal Roblox permissions; agents must not fabricate player counts. Record actual limitations.

### Phase 11 — Release and operations

Dependency: stable candidate, human approval and current Roblox publish requirements.

| Ticket | Owner | Output / acceptance |
|---|---|---|
| M11-A01 | A | Verify group/experience settings, device support, private test data isolation, package versions |
| M11-B01 | B | Final store-facing creative assets and accessibility/visual accuracy review |
| M11-A02 | A | Verify current platform content and publishing requirements, complete accurate maturity questionnaire with owner |
| M11-A03 | A | Prepare version/rollback backup, private Stable smoke test, review changes |
| M11-A04 | A | Owner-approved production publication; verify join/round after release |
| M11-B02 | B | Live visual/device smoke check and feedback |
| M11-A05 | A | Monitor aggregate errors, performance and known issues; hotfix PR/release notes |
| M11-A06 | A | Retrospective and prioritized post-release backlog |

Gate: owner explicitly approves publication; verify actual production version and ability to roll back; no debug endpoints/fixtures/production data pollution. A coordinates release; neither agent publishes a public experience without authorization. If a later patch breaks the game, rollback compatible code and asset package snapshot, preserve profile migration compatibility and communicate known issue.

## 16. Practical release operations and risk register

### 16.1 Environments

Use four conceptual stages (can be fewer actual places initially if safe): personal User places, shared Dev, isolated Stable, production. Asset place holds reusable source packages. Only Dev/test experience enables Studio API access if needed. Stable pinned to code commit, approved manifest and package/place version. Production deploy only by designated owner after checklist. Use named, separate namespaces for test profile adapter. Never change published package version during live release without integration review; configure auto-update deliberately. Record version combination and rollback steps in release notes. Publishing a place does not necessarily update external asset permissions; test with normal non-owner account authorized for gameplay.

### 16.2 Release checklist

- [ ] Exact main commit, CI results, Stable place version and asset manifest recorded.
- [ ] Feature scope matches game description and actual tested capabilities.
- [ ] Full two-device/real-client match loop, six-player target QA, data save/rejoin and rollback drill.
- [ ] No P0/P1, inaccessible core asset, broken tutorial, invalid item equip or unsafe network ownership issue.
- [ ] No debug remotes, fixture spawner, test-only UI or credentials in release.
- [ ] Approved original/authorized models/icons/audio; verify access by normal player.
- [ ] Current Roblox content/publishing requirements checked; owner submits accurate game questionnaire and correct settings.
- [ ] Input device support verified, camera shake toggle, readable icons, intentionally non-graphic mech combat.
- [ ] Team agrees on game name, description, thumbnail and target audience, no false claims.
- [ ] Backup prior stable/prod revision and compatible asset versions; migration strategy ready.
- [ ] Owner explicitly authorizes live publish; post-publish smoke test and incident contact.
- [ ] No automatic production publish from a PR or test CI.

### 16.3 Risks

| Risk | Severity | Early signal | Mitigation / owner |
|---|---|---|---|
| Physics unstable | Critical | idle falls, joint drift, extreme velocities | M02 primitive proof, simplify joints, tune caps/axes/mass (A) |
| Multiplayer physics exploit/jitter | Critical | divergent state or fling | M03 authority spike early, server validation, fallback and reduce scope (A) |
| Final art mismatches rig | High | mounts crooked, collider clip | freeze scaled RigV1, import validator, staged B review |
| Reference assets inaccessible | High | tool/repo/private package failure | authorized clone and permission audit, placeholders, do not invent (A/B) |
| Rojo overwrites art | High | unmanaged sentinel gone | narrow mapping and test, package ownership ADR (A) |
| Both agents edit same files | High | merge conflicts/duplicated systems | owner mapping, feature PR, handoff/contract review |
| Low-end agent produces plausible fake API | High | nonexistent tools/methods, untested output | official docs, smoke tests, small tasks, evidence, no fictional statuses |
| Profile loss | Critical | failed load overwritten | isolated dev, robust profile library/migrations/retry tests (A) |
| Map too tight | High | snags, camera walls, spawn trap | actual-rig graybox tests (B/A) |
| Mobile performance | High | frame drops from physics/particles | test fixtures then final art; cull, simplify, optimize (A/B) |
| Art source too large | Medium | Git pushes rejected/LFS pointer | version policy in Phase 0, retrieval test (B) |
| Asset ownership mismatch | High | package loads only for owner | group role/permission test, manifest approved (A/B) |
| Scope creep | High | phases never finish | fixed v1, backlog defer, playable gates |
| Over-automated art | Medium | generic or inconsistent quality | B art judgment, curated references, manual important assets |
| CI mistaken for runtime QA | High | builds pass but physics breaks | mandatory Studio/actual clients evidence |
| Release accidentally public early | High | unintended cloud change | private environments and explicit production approval |

### 16.4 When agent cannot do a task

Agent must provide a reproducible human-action checklist with exact expected outcome and current blocker. Example: "Roblox Studio MCP read/playtest verified, but current client lacks package publish action. B: open the assigned Asset place, select approved Striker prefab, publish/update package using own authorized account, record package ID/version, then agent will re-inspect manifest and Dev place." Do not give untested button paths as certainty; link current official documentation when applicable. Continue independent safe work, such as validators, mock fallback assets or tests, while waiting. No blanket "manual" handwave if available supported tool can automate. Human judgment required for balance feel, visual quality and release decision.

## 17. Task execution templates and agent prompt pack

### 17.1 Per-ticket prompt

```text
TASK: [ID] [title]
Role: [A/B]
Base: latest integrated main
Read: AGENTS.md, current PROJECT_STATE, BOARD, CONTRACTS, relevant handoffs,
      audited reference paths and specific docs.
Goal: [one concrete behavior]
Dependencies: [merged tickets + actual contract/package versions]
Scope files/place paths: [specific]
Non-goals: [out-of-scope systems]
Implement: inspect existing patterns, prefer approved reuse, make minimal compatible changes.
Verify: run relevant checks and real Studio test scenario; capture actual evidence.
Handoff: commit using type(scope): verb [ID], update unique handoff, push feature branch,
         provide PR and status/blocker. Do not claim tests or publishing you did not perform.
```

### 17.2 Example A task (physics)

```text
M02-A02 — Stabilize primitive rig torso.
Read frozen RigV1 and previous M02-A01 handoff. Inspect actual fixture joint paths.
Implement one finite torque upright/yaw controller with grounded support observer,
config variables and dev diagnostics. Do not implement weapons, final visuals,
new locomotion framework or client ownership yet. Avoid forcing body CFrames.
Run lint/type/build; in Studio perform five 60-second idle tests on flat floor,
apply small controlled in-game bump and observe bounded response. Record actual drift,
tilt, behavior and error logs. If instability occurs, inspect mass/axes/collision before raising torque.
Commit/handoff with config values and B's relevant rig feedback.
```

### 17.3 Example B task (asset)

```text
M03-B01 — Striker shell candidate.
Read RigV1, asset contract and A's latest physical fixture handoff. Fetch integrated main
without discarding local art. Import/inspect reference physical proportions in Blender/Studio.
Author original modular shell pieces around each moving body; maintain required pivots,
pilot clearance, weapon mount and foot footprint. Export using calibration preset, import
only to assigned art-owned Studio location. No changes to A's physics scripts or joint names.
Verify sample standing, full stride, fallen, recovery and weapon aim; record visuals and
actual asset package revision/access. Update manifest, source version and handoff on feature branch.
If fit requires new joint geometry, propose contract ADR and wait for joint review before changing it.
```

### 17.4 Example integration task

```text
Integrate B's approved asset PR [actual PR] with A's compatible physics PR [actual PR].
Read both handoffs and contract/manifest versions. Confirm matching base and actual
package accessibility. Merge reviewed changes to integration branch or main as agreed;
pull exact revisions, connect Rojo to Dev, update approved package copy, run RigV1/asset
validator, spawn both primitive and final rigs, compare motion, falls/recovery, weapon mounts,
and performance. Test two clients. Record exact code/asset combination in PROJECT_STATE.
If integration fails, keep working baseline/tag, file issue with repro, revert or fix in
scoped branch. Never silently change package version in Stable/Prod.
```

### 17.5 Example reference-reuse task

```text
In the authorized read-only Throw-Food-for-Anime checkout, locate the verified inventory,
UI icons/templates, theme, service/profile/network helper and agent instruction paths.
Record commit and ownership. Choose one reuse candidate (e.g. item tile component).
Read its dependencies and expected data model, copy only approved files/assets into
new project on feature branch, adapt to Mech ItemDef and stable keys, remove old gameplay
assumptions from adapted code, preserve license notices, run existing equivalent checks and
new fixture tests. Do not import the entire previous game's systems or publish its assets.
Update the audit matrix with exact source path, target path, changed behavior and verification.
```

### 17.6 Minimal AGENTS.md content generated in Phase 0

```md
# Agent instructions
This is a two-developer Roblox mech PvP project. Read the master plan, PROJECT_STATE,
BOARD, CONTRACTS and relevant handoffs before working. Declare role A or B and one ticket.
Git owns managed code; Studio packages own selected art. Do not write Rojo-managed
scripts through Studio MCP. Use the correct development place; protect reference and
production. Do not change shared contracts without reviewed ADR. Keep feature branches
small, validate all client input server-side, use approved references/assets, and never
claim unrun checks.
Use repository bootstrap/doctor/check/build scripts and actual Studio playtests.
Before PR: review diff, run checks, record evidence/limits in unique handoff,
commit using type(scope): verb [TASK-ID], push feature branch and request review.
Read current state after fetch; respect local uncommitted changes. Never force-push main.
```

Add repository-specific commands/paths once actual reference audit and toolchain complete; keep short enough that low-capability agents read it. CLAUDE.md and Antigravity rules reference the same source and current milestone; do not duplicate stale instructions. Create a new session per focused ticket when context is long, with exact file references and acceptance. Board status values: BACKLOG, BLOCKED, READY, IN_PROGRESS, REVIEW, MERGED, VERIFIED; only VERIFIED unblocks tasks needing real integration. Distinguish completed individual work from integrated release.

## 18. First week sequence (ordering, not time promise)

1. A: execute M00-A01–A05; get reference access, audit real files, create new private repository, baseline source and docs, verify Rojo/Wally/MCP.
2. B: clone and run M00-B01–B03 on own account; establish Blender and package access; A reviews and finalizes Phase 0.
3. A: start RigV1 contract and primitive fixture; B: prior UI/icon audit, silhouette/scale and mock visual, map sketch. Jointly review mounts and dimensions.
4. A: active ragdoll stand/movement; B: graybox test kit and low-detail shell. Both review actual gameplay feel, not screenshots alone.
5. A: two-player physics/network spike before full game; B: modular shell on frozen rig and map blockout, then assets as contracts become stable.
6. A: first weapon and blast, simple score/respawn; B: weapon mounts and first VFX. Integrate playable vertical slice and adjust.
7. Only after vertical slice, divide remaining roadmap in parallel using board. A's early merge decisions unblock B; B's art manifests unblock A's integration. Avoid overloading both agents with every phase simultaneously.

## 19. Official technical reference index

Agents should open current documentation and match versions during implementation. This plan consulted official Roblox documentation for these design decisions; reference-project conventions still require authorized inspection. Links are provided for implementation research, not to claim any specific local feature was tested.

- Previous project (user supplied): https://github.com/manikkDev/Throw-Food-for-Anime.git
- Roblox Studio MCP: https://create.roblox.com/docs/studio/mcp
- Roblox AI workflows: https://create.roblox.com/docs/ai/accelerated-workflows
- Roblox Rojo overview: https://create.roblox.com/docs/projects/rojo
- Partially managed Rojo: https://create.roblox.com/docs/projects/rojo/partially-managed
- Rojo Syncback: https://create.roblox.com/docs/projects/rojo/syncback
- Rojo documentation: https://rojo.space/docs/v7/
- Wally project: https://github.com/UpliftGames/wally
- Roblox physics: https://create.roblox.com/docs/physics
- Movers: https://create.roblox.com/docs/physics/mover-constraints
- AlignOrientation: https://create.roblox.com/docs/physics/constraints/align-orientation
- VectorForce: https://create.roblox.com/docs/physics/constraints/vector-force
- Network ownership: https://create.roblox.com/docs/physics/network-ownership
- Ownership security: https://create.roblox.com/docs/scripting/security/network-ownership
- Server authority: https://create.roblox.com/docs/projects/server-authority
- Security tactics: https://create.roblox.com/docs/scripting/security/security-tactics
- Developer onboarding, input, replication, streaming: https://create.roblox.com/docs/onboarding/developers
- Data stores: https://create.roblox.com/docs/cloud-services/data-stores
- For Blender MCP, Claude Code, Antigravity, GitHub and source storage: inspect actual installed versions and use official/vendor-supported setup docs discovered by the implementing agent. Do not guess command paths or server names.

## 20. Final requirements for the implementing agent

This document defines a buildable direction, not a guarantee of automatic implementation. Your responsibility is to use the connected tools correctly, preserve the team's existing investment, make progress in measurable stages, and keep the other developer informed through the repo. A lower-capability coding model should never be asked to infer the entire game at once. Give it explicit data schemas, asset contracts, references, tested scaffolds and a narrow ticket. If code, art, engine or network constraints contradict a proposed design, make the smallest verified change, document the decision and involve the other owner as necessary.

**First action:** For A, execute Phase 0 only. For B, clone the new repository provided by A and execute the teammate onboarding gate only. Work on individual ready tasks after the gate. Do not prematurely publish a public game.

**Release success:** The complete player loop described in Section 2 and the release gate in Sections 15–16 work in the actual integrated Roblox experience, with original/authorized content, safe fair multiplayer, measured device performance, reproducible development onboarding, and a reviewed rollback path. Mark what was actually validated; do not call an unfinished scaffolding a finished game.

