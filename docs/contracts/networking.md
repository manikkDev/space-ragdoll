# NetV1: remotes, input and mech state (M01-A04)

Draft until the joint review in M01-A05. The server owns every decision; a client only asks.
Code: `src/shared/Net` (the only place remotes are declared), `Definitions/NetV1` (limits), `Core/InputGate`
(checks), `Core/MechState`, `Services/InputService`.

## Channels in V1
| Remote | Direction | Payload (exactly these keys) | Limit |
|---|---|---|---|
| InputIntent (unreliable) | C to S | epoch, seq, moveX, moveZ, aimYaw, aimPitch, aim, brace | 30/s, burst 40 |
| ActionRequest | C to S | epoch, seq, action, aimYaw, aimPitch | 10/s, burst 15 |
| StateSnapshot | S to C | version, epoch, revision, state | on every change |

- `epoch`, `seq`: whole numbers from 1. `seq` must rise, counted separately per channel, restarting each epoch.
- `moveX`, `moveZ`: -1 to 1, world x and z. The client turns camera-relative input
  into a world direction before sending. The server caps the length at 1.
- `aimYaw`: -pi to pi, 0 faces -Z, `CFrame.Angles(0, aimYaw, 0)` looks that way. `aimPitch`: -pi/2 to pi/2. Radians. `aim`, `brace`: booleans.
- Stale input keeps the last aim, so an idle mech does not turn back.
- A missing, extra, wrong-type, nan or infinite value drops the whole message. Nobody is kicked.
- Input older than 0.25 s, or in DEPLOYING or DISABLED, reads as neutral. Send at 20 to 30 a second.
- `action`: fire, reload, swap, ability, utility, shove (STANDING or UNBALANCED); recover (FALLEN). Cooldowns and
  ammo are checked by the system that carries the action out, not here.
- The player comes from the connection, never the payload. No client target, hit or damage is accepted.
- A client ignores a snapshot whose (epoch, revision) is not newer than the last one.

## Mech states
DEPLOYING to STANDING; STANDING and UNBALANCED both ways; UNBALANCED to FALLEN; FALLEN to RECOVERING;
RECOVERING to STANDING or back to FALLEN; any of these to DISABLED, which is final until a new epoch.

## Not in V1
LoadoutRequest, QueueRequest, StateDelta, CombatFX, ShotAck, MatchResult, ProfileView (master plan 8.2): added by
their tickets. Client input capture and camera: M02-A03. Server authority vs prediction: ADR NET-001, decided on
measurements in Phase 2/3; if engine InputActions are adopted, InputIntent is replaced, not duplicated.

## Test place
In the test place only, `MechService` gives each player a mech. Dummy mechs are driven by `TestMoveX`, `TestMoveZ`,
`TestYaw` and `TestBrace` attributes set on the server.
