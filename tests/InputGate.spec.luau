local InputGate = require("../src/shared/Core/InputGate")
local MechState = require("../src/shared/Core/MechState")
local NetV1 = require("../src/shared/Definitions/NetV1")

local function intent(seq: number, changes: { [string]: any }?): any
	local payload: any = {
		epoch = 3,
		seq = seq,
		moveX = 0,
		moveZ = -1,
		aimYaw = 0.5,
		aimPitch = 0,
		aim = false,
		brace = false,
	}
	for key, value in changes or {} do
		payload[key] = value
	end
	return payload
end

local function action(seq: number, id: string): any
	return { epoch = 3, seq = seq, action = id, aimYaw = 0, aimPitch = 0 }
end

local function input(payload: any, now: number?): (boolean, string?)
	return InputGate.input(InputGate.new(NetV1, 3, 0), payload, now or 0)
end

return {
	["a well formed intent is accepted and read back"] = function()
		local gate = InputGate.new(NetV1, 3, 0)
		assert(InputGate.input(gate, intent(1), 1))
		assert(InputGate.current(gate, "STANDING", 1.2).moveZ == -1)
	end,
	["stale input and dead states read as neutral"] = function()
		local gate = InputGate.new(NetV1, 3, 0)
		assert(InputGate.input(gate, intent(1, { brace = true }), 1))
		for _, read in { { "STANDING", 1.3 }, { "DISABLED", 1.1 }, { "DEPLOYING", 1.1 } } do
			local out = InputGate.current(gate, read[1], read[2])
			assert(out.moveX == 0 and out.moveZ == 0 and not out.brace, read[1])
			assert(out.aimYaw == 0.5, "facing is kept")
		end
	end,
	["a diagonal cannot move faster than straight"] = function()
		local gate = InputGate.new(NetV1, 3, 0)
		assert(InputGate.input(gate, intent(1, { moveX = 1, moveZ = 1 }), 0))
		local out = InputGate.current(gate, "STANDING", 0)
		assert(math.abs(math.sqrt(out.moveX ^ 2 + out.moveZ ^ 2) - 1) < 1e-9)
	end,
	["malformed payloads are rejected"] = function()
		local bad: { any } = {
			1,
			"x",
			{},
			intent(1, { moveX = 1.01 }),
			intent(1, { moveZ = 0 / 0 }),
			intent(1, { aimYaw = math.huge }),
			intent(1, { aimPitch = 2 }),
			intent(1, { aim = 1 }),
			intent(1.5),
			intent(0),
			intent(1, { damage = 99 }),
		}
		for index, payload in bad do
			assert(not input(payload), `payload {index} was accepted`)
		end
		assert(not input(nil))
	end,
	["another life's epoch, a replay and an older sequence are rejected"] = function()
		assert(not input(intent(1, { epoch = 2 })))
		local gate = InputGate.new(NetV1, 3, 0)
		assert(InputGate.input(gate, intent(5), 0))
		assert(not InputGate.input(gate, intent(5), 0))
		assert(not InputGate.input(gate, intent(4), 0))
		assert(InputGate.input(gate, intent(6), 0))
	end,
	["a flood is cut off and recovers"] = function()
		local gate = InputGate.new(NetV1, 3, 0)
		local accepted = 0
		for seq = 1, 500 do
			if InputGate.input(gate, intent(seq), 0) then
				accepted += 1
			end
		end
		assert(accepted == NetV1.input.burst, `accepted {accepted}`)
		assert(InputGate.input(gate, intent(501), 1))
	end,
	["actions obey the mech state, the known list and their own sequence"] = function()
		local gate = InputGate.new(NetV1, 3, 0)
		assert(InputGate.action(gate, action(1, "fire"), "STANDING", 0))
		assert(not InputGate.action(gate, action(1, "fire"), "STANDING", 0))
		assert(not InputGate.action(gate, action(2, "fire"), "FALLEN", 0))
		assert(InputGate.action(gate, action(3, "recover"), "FALLEN", 0))
		assert(not InputGate.action(gate, action(4, "recover"), "STANDING", 0))
		assert(not InputGate.action(gate, action(5, "win"), "STANDING", 0))
		for _, state in { "DEPLOYING", "RECOVERING", "DISABLED" } do
			assert(not InputGate.action(gate, action(6, "fire"), state, 0), state)
		end
	end,
	["mech states only move along the planned edges"] = function()
		assert(MechState.canMove("DEPLOYING", "STANDING"))
		assert(MechState.canMove("UNBALANCED", "FALLEN"))
		assert(MechState.canMove("RECOVERING", "FALLEN"))
		assert(not MechState.canMove("STANDING", "FALLEN"))
		assert(not MechState.canMove("FALLEN", "STANDING"))
		assert(not MechState.canMove("DISABLED", "STANDING"))
		for _, state in { "DEPLOYING", "STANDING", "UNBALANCED", "FALLEN", "RECOVERING" } do
			assert(MechState.canMove(state, "DISABLED"), state)
		end
		assert(not MechState.canMove("FLYING", "STANDING"))
	end,
}
