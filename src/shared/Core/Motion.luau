--!strict
-- The controller's arithmetic. Pure: plain numbers in and out.

local Motion = {}

local TAU = 2 * math.pi

--- Upward force holding the body at its ride height. `short` is how far below it the body is.
--- Never pulls down, so it cannot glue the mech to the floor, and is capped so it cannot launch it.
function Motion.support(
	mass: number,
	gravity: number,
	short: number,
	riseSpeed: number,
	stiffness: number,
	damping: number,
	maxFactor: number
): number
	local force = mass * (gravity + stiffness * short - damping * riseSpeed)
	return math.clamp(force, 0, mass * gravity * maxFactor)
end

--- The yaw after turning from `current` toward `target` the short way, by at most `maxStep` radians.
function Motion.turn(current: number, target: number, maxStep: number): number
	local delta = (target - current + math.pi) % TAU - math.pi
	return (current + math.clamp(delta, -maxStep, maxStep) + math.pi) % TAU - math.pi
end

--- Horizontal acceleration that closes on the wanted velocity: stronger braking than speeding up.
function Motion.drive(
	wantX: number,
	wantZ: number,
	haveX: number,
	haveZ: number,
	gain: number,
	accel: number,
	brake: number
): (number, number)
	local ax, az = (wantX - haveX) * gain, (wantZ - haveZ) * gain
	local faster = wantX * wantX + wantZ * wantZ > haveX * haveX + haveZ * haveZ
	local limit = if faster then accel else brake
	local length = math.sqrt(ax * ax + az * az)
	if length > limit then
		ax, az = ax * limit / length, az * limit / length
	end
	return ax, az
end

--- Wanted horizontal velocity. `moveX, moveZ` is a world direction of length up to 1; going backwards or
--- sideways relative to where the mech faces (`yaw`) is slower.
function Motion.desired(
	moveX: number,
	moveZ: number,
	yaw: number,
	speed: number,
	back: number,
	strafe: number
): (number, number)
	local fx, fz = -math.sin(yaw), -math.cos(yaw)
	local rx, rz = -fz, fx
	local forward = moveX * fx + moveZ * fz
	local right = (moveX * rx + moveZ * rz) * strafe
	if forward < 0 then
		forward *= back
	end
	return (fx * forward + rx * right) * speed, (fz * forward + rz * right) * speed
end

return Motion
