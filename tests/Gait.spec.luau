local Gait = require("../src/shared/Core/Gait")

return {
	["standing still is the rest pose"] = function()
		local leg = Gait.pose(1.3, 0, 0, 0, "L", 12)
		assert(
			leg.pitch == 0
				and leg.roll == 0
				and leg.knee == 0
				and leg.ankle == 0
				and leg.elbow == 12
		)
		assert(Gait.advance(2, 0, 0.1) == 0)
	end,
	["the legs take turns: one lifts while the other stands"] = function()
		for step = 0, 15 do
			local phase = step * math.pi / 8
			local left = Gait.pose(phase, 19, 1, 0, "L", 0)
			local right = Gait.pose(phase, 19, 1, 0, "R", 0)
			assert(left.knee == 0 or right.knee == 0, `both lifted at {phase}`)
			assert(math.abs(left.shoulder + right.shoulder) < 1e-9)
		end
	end,
	["every target stays inside its joint limit"] = function()
		for step = 0, 63 do
			local leg = Gait.pose(step / 10, 40, 1, 1, "L", 12)
			assert(math.abs(leg.pitch) <= 60 and math.abs(leg.roll) <= 60)
			assert(leg.knee <= 0 and leg.knee >= -120)
			assert(math.abs(leg.ankle) <= 30)
			assert(leg.elbow >= 0 and leg.elbow <= 130)
		end
	end,
	["cadence grows with speed and is capped"] = function()
		assert(Gait.advance(0, 7, 0.5) - math.pi < 1e-9)
		assert(Gait.advance(0, 200, 0.1) == Gait.advance(0, 100, 0.1))
	end,
}
