--!strict
-- Controller tuning (master plan 6.5). Studs, seconds, degrees. Starting values until humans play it.

return table.freeze({
	-- support: a spring that holds Core at its rest height above the ground it can reach
	rideHeight = 4.7, -- Core centre above ground at rest (RigV1)
	stiffness = 160,
	damping = 24,
	maxSupport = 2.2, -- times the mech's weight
	reach = 1.6, -- ground further than rideHeight + this below Core gives no support
	stepUp = 0.75, -- higher ground than this above the current ground is a wall
	stepClearance = 0.25,
	walkClearance = 0.3, -- extra height at walking speed so a swinging toe does not dig in
	maxSlope = 30, -- degrees; steeper ground does not support

	-- horizontal drive, only with ground under the mech
	backSpeed = 0.7, -- fraction of the chassis speed
	strafeSpeed = 0.85,
	driveGain = 8, -- 1/s
	acceleration = 36,
	braking = 52,
	braceBraking = 1.5, -- times braking while braced

	-- upright torso: a torque limit is what lets a hard hit tip the mech
	uprightTorque = 22000,
	uprightResponsiveness = 28,
	uprightMaxSpeed = 12, -- rad/s
	turnRate = 150, -- deg/s

	braceUpright = 1.4, -- times upright torque while braced
	unbalancedSpeed = 0.7,
	recoverResponsiveness = 12,

	-- joint motors
	legTorque = 9000,
	armTorque = 2000,
	jointResponsiveness = 40,
	servoSpeed = 14, -- rad/s
	restElbow = 12,
	fallenStrength = 0.08, -- fraction of motor torque left while down
})
