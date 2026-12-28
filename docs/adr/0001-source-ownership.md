# ADR 0001: Source ownership
Date 2026-12-28. Owner A. Status: accepted (B to confirm in M00-B03).

Partially managed Rojo. Git/Rojo owns Luau, config, contracts, tests and the sandbox fixture. Studio packages own
authored art under `ReplicatedStorage.Content` and `ServerStorage.ServerContent`, both
`$ignoreUnknownInstances`. Workspace and Lighting are not in the dev project, so Rojo does not manage them.
Verified: sentinel folders in both survived a live edit and a server restart with reconnect.
Alternative rejected for now: fully managed art (round trip unproven). No Syncback.
