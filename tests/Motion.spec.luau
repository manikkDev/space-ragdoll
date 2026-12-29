local Motion = require("../src/shared/Core/Motion")

return {
	["at rest height the support carries exactly the weight"] = function()
		assert(Motion.support(10, 100, 0, 0, 160, 24, 2) == 1000)
	end,
	["support never pulls down and never launches"] = function()
		assert(Motion.support(10, 100, -50, 0, 160, 24, 2) == 0)
		assert(Motion.support(10, 100, 50, 0, 160, 24, 2) == 2000)
	end,
	["rising fast takes force away"] = function()
		assert(Motion.support(10, 100, 0, 2, 160, 24, 2) == 520)
	end,
	["a turn goes the short way across the back and is rate limited"] = function()
		local out = Motion.turn(math.rad(170), math.rad(-170), math.rad(5))
		assert(math.abs(out - math.rad(175)) < 1e-9)
		assert(math.abs(Motion.turn(0, 1, 0.25) - 0.25) < 1e-9)
		assert(math.abs(Motion.turn(0, -0.1, 0.25) + 0.1) < 1e-9)
	end,
	["driving is capped, and braking is stronger than speeding up"] = function()
		local ax = Motion.drive(19, 0, 0, 0, 8, 36, 52)
		assert(ax == 36)
		local bx = Motion.drive(0, 0, 19, 0, 8, 36, 52)
		assert(bx == -52)
		local cx, cz = Motion.drive(1, 1, 1, 1, 8, 36, 52)
		assert(cx == 0 and cz == 0)
	end,
	["forward is full speed, backwards and sideways are slower, at any facing"] = function()
		local function near(x: number, z: number, wantX: number, wantZ: number)
			assert(math.abs(x - wantX) < 1e-9 and math.abs(z - wantZ) < 1e-9, `got {x}, {z}`)
		end
		local x, z = Motion.desired(0, -1, 0, 20, 0.7, 0.85)
		near(x, z, 0, -20)
		x, z = Motion.desired(0, 1, 0, 20, 0.7, 0.85)
		near(x, z, 0, 14)
		x, z = Motion.desired(1, 0, 0, 20, 0.7, 0.85)
		near(x, z, 17, 0)
		x, z = Motion.desired(-1, 0, math.pi / 2, 20, 0.7, 0.85)
		near(x, z, -20, 0)
	end,
}
