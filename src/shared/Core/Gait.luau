--!strict
-- Assisted walk: joint targets for a point in the step cycle. Degrees. Positive hip pitch and shoulder
-- move the limb forward, positive roll moves a foot to the right, knees bend negative. Pure.
-- shortcut: feet are posed, not placed by raycast; add placement if sliding reads badly in play tests.

local Gait = {}

export type Leg = {
	pitch: number,
	roll: number,
	knee: number,
	ankle: number,
	shoulder: number,
	elbow: number,
}

local CYCLE_LENGTH = 7 -- studs travelled in one left+right cycle
local MAX_CADENCE = 2.8 -- cycles a second
local FULL_AT = 8 -- studs/s where the stride reaches full size
local STRIDE = 32
local KNEE = 55
local LIFT = 15
local ARM = 20

--- How far the cycle advances in `dt` at `speed`, in radians.
function Gait.advance(phase: number, speed: number, dt: number): number
	if speed < 0.5 then
		return 0
	end
	return (phase + math.min(speed / CYCLE_LENGTH, MAX_CADENCE) * 2 * math.pi * dt) % (2 * math.pi)
end

--- `forward` and `right` are the travel direction in the mech's frame (length up to 1; both 0 marches on
--- the spot). `side` is "L" or "R"; the right leg runs half a cycle behind.
function Gait.pose(
	phase: number,
	speed: number,
	forward: number,
	right: number,
	side: string,
	restElbow: number
): Leg
	local amount = math.clamp(speed / FULL_AT, 0, 1)
	local p = if side == "R" then phase + math.pi else phase
	local swing = math.sin(p) * STRIDE * amount
	local lift = math.max(0, math.cos(p)) * amount -- the foot is off the ground while it travels forward
	local pitch = swing * forward + lift * LIFT
	local knee = -lift * KNEE
	return {
		pitch = pitch,
		roll = swing * right * 0.5,
		knee = knee,
		ankle = math.clamp(-(pitch + knee), -30, 30),
		shoulder = -swing * forward * 0.6,
		elbow = restElbow + amount * ARM,
	}
end

return Gait
