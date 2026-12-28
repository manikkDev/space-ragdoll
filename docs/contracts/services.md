# Startup and lifecycle (M01-A01)

- Framework: Knit. Services in `src/server/Services`, controllers in `src/client/Controllers`.
- Startup is explicit: each service or controller has its own `require` line in the boot script.
- `KnitInit`: build your own state only. Call nothing on another service. `KnitStart`: every Init has finished, so
  other services may be used. Knit guarantees no order within either step, so never rely on one.
- A service owns its state; others use its methods and events, never its tables.
- Anything per player, per mech or per round is owned by one `Trove`, destroyed when its owner ends.
- Invalid definitions stop the server at Init (`DefinitionsService`). The client is not told: Knit's client starts even
  when the server failed. A feature that needs a ready server must wait for that server's own signal.
- IDs: `src/shared/Definitions/Ids.luau`. Never rename one. Tunables: `src/shared/Config`. Definitions: one file
  per kind in `src/shared/Definitions`, checked by `src/shared/Core/DefinitionCheck.luau`.
