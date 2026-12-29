local Balance = require("../src/shared/Core/Balance")

local function sense(changes: { [string]: any }?): any
	local s: any = {
		tilt = 0,
		supported = true,
		height = 4.7,
		impact = 0,
		brace = false,
		wantRecover = false,
		clear = true,
	}
	for key, value in changes or {} do
		s[key] = value
	end
	return s
end

local function run(record: any, seconds: number, changes: { [string]: any }?)
	for _ = 1, math.floor(seconds * 60 + 0.5) do
		Balance.step(record, sense(changes), 100, 1 / 60)
	end
end

local function standing(): any
	local record = Balance.new()
	run(record, 0.6)
	assert(record.state == "STANDING")
	return record
end

local function fallen(): any
	local record = standing()
	Balance.step(record, sense({ impact = 200 }), 100, 1 / 60)
	run(record, 0.1, { tilt = 80, height = 1.5 })
	assert(record.state == "FALLEN", record.state)
	return record
end

return {
	["a short tilt on a slope does not count as losing balance"] = function()
		local record = standing()
		run(record, 0.1, { tilt = 30 })
		run(record, 1)
		assert(record.state == "STANDING")
	end,
	["a small hit staggers without a fall and stability comes back"] = function()
		local record = standing()
		Balance.step(record, sense({ impact = 40 }), 100, 1 / 60)
		assert(record.stability > 0 and record.stability < 100 and record.state ~= "FALLEN")
		run(record, 6)
		assert(record.stability == 100 and record.state == "STANDING")
	end,
	["a heavy hit falls, and bracing halves what it costs"] = function()
		fallen()
		local braced, open = standing(), standing()
		Balance.step(braced, sense({ impact = 34, brace = true }), 100, 1 / 60)
		Balance.step(open, sense({ impact = 34 }), 100, 1 / 60)
		assert(math.abs((100 - braced.stability) * 2 - (100 - open.stability)) < 1e-9)
	end,
	["a long hard tilt falls even without a hit"] = function()
		local record = standing()
		run(record, 1, { tilt = 70 })
		assert(record.state == "FALLEN")
	end,
	["getting up waits a moment, takes over a second, and ends standing"] = function()
		local record = fallen()
		run(record, 0.3, { tilt = 80, height = 1.5, wantRecover = true })
		assert(record.state == "FALLEN")
		run(record, 0.3, { tilt = 80, height = 1.5, wantRecover = true })
		assert(record.state == "RECOVERING")
		run(record, 1)
		assert(record.state == "RECOVERING")
		run(record, 0.3)
		assert(record.state == "STANDING" and record.stability >= 60)
	end,
	["it gets up by itself, but never without room"] = function()
		local record = fallen()
		run(record, 3, { tilt = 80, height = 1.5, clear = false })
		assert(record.state == "FALLEN")
		run(record, 0.1, { tilt = 80, height = 1.5 })
		assert(record.state == "RECOVERING")
	end,
	["three failed tries ask for a reset instead of looping"] = function()
		local record = fallen()
		for _ = 1, 3 do
			assert(not record.reset)
			run(record, 2.6, { tilt = 80, height = 1.5 })
			run(record, 2.6, { tilt = 80, height = 1.5 })
		end
		assert(record.reset)
	end,
	["a disabled mech stays disabled"] = function()
		local record = standing()
		Balance.disable(record)
		run(record, 10)
		assert(record.state == "DISABLED")
	end,
}
