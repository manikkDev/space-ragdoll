# ADR 0004 (NET-001): move the mech to Roblox Server Authority
Date 2026-12-29. Owner A. Status: **proposed**. Accepted or dropped at M03-A05, on the gates below.

## Measured
Studio, one client, A's Mac, Rojo 7.7.1. Time from pressing W or S to the mech core moving 0.15 studs on that
client; four presses per row. Latency is `settings().Network` delay, split evenly between both directions
(reset to 0 afterwards).

| Added round trip | Today: server-owned, input sent by remote | Spike: Server Authority |
|---|---|---|
| 0 ms | 281-315 ms (mean 294) | 82-99 ms (mean 91) |
| 100 ms | 383-414 ms (mean 398) | not measured |
| 200 ms | 482-498 ms (mean 494) | 82-99 ms (mean 91) |

- The client predicts the whole jointed mech (`GetPredictionStatus` = `Predicted`), with the pilot welded in,
  and it stays upright.
- Rollbacks: one run rolled back about 26 times a second while standing still (392 to 1159 in total), with or
  without the pilot welded. Two later runs of the same simulation had 1 and 2 rollbacks in total, then 0 to 1
  a second while walking. **Cause unknown.** Rollback size was not measured.

## Decision
1. Target Server Authority with prediction. About 0.3 to 0.5 s from key to movement is too slow for a fighting
   game, and the spike stays near 0.1 s with the server still in charge.
2. Keep today's server-owned path until the gates pass. Then replace it; do not keep both.
3. Client network ownership of the mech stays ruled out (plan 8.1).

## Gates before "accepted"
- Balance, fall and get-up run inside `BindToSimulation`, with all state in attributes (today it is Luau fields).
- Two real clients: bumping each other stays playable, and the rollback rate is recorded.
- The 26-a-second run is explained, or does not recur across repeated runs with jitter and loss.
- Playtest on the owner's Windows PC.

## What moving costs
- The simulation (MechController, Core, the intent reading) moves to ReplicatedStorage, so clients can read it.
- `InputIntent` and `ActionRequest` become InputActions under each Player: a change to `docs/contracts/networking.md`,
  to be made with its own ADR.
- Place settings: AuthorityMode=Server with its five prerequisites (the spike's project file sets them).

## Not covered by the spike
Balance states, arm and hip motors, gait on the hips, recovery, a second player, gamepad, touch, loss, jitter.

## Reproduce
`rojo build spikes/authority/authority.project.json -o build/AuthoritySpike.rbxlx`, open it, press Play.
`workspace` attribute `Lat` lists the latencies, `Rollbacks` the count; set `Off` on the server to `force`,
`gait`, `attr` or `all` to switch parts of the simulation off.
