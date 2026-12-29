--!strict
-- Physical tuning of the mech bodies and joints (docs/contracts/rig.md has the geometry).

return table.freeze({
	-- density: heavy feet and core keep the centre of mass low
	density = {
		Core = 1,
		UpperArm = 0.7,
		Forearm = 0.7,
		Thigh = 0.9,
		Shin = 0.9,
		Foot = 2,
	},
	friction = 0.4,
	footFriction = 0.3, -- the assisted gait lets a stance foot slide a little
	jointFriction = 15, -- resisting torque, so an unpowered ragdoll settles instead of flailing
})
