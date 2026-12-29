--!strict
-- Receives client input and keeps one InputGate per piloted mech. Nothing here moves anything: the mech
-- controller (M02) reads Current(). Whoever spawns a mech calls Begin, SetState and End.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Packages.Knit)
local Shared = ReplicatedStorage.Shared
local InputGate = require(Shared.Core.InputGate)
local MechState = require(Shared.Core.MechState)
local Net = require(Shared.Net)
local NetV1 = require(Shared.Definitions.NetV1)

type Record = {
	gate: InputGate.Gate,
	state: string,
	revision: number,
	accepted: number,
	rejected: { [string]: number },
	asked: { [string]: number }, -- action -> when it was accepted
}

local records: { [Player]: Record } = {}
local lastEpoch: { [Player]: number } = {}

local InputService = Knit.CreateService({ Name = "InputService" })

local function count(record: Record, ok: boolean, why: string?)
	if ok then
		record.accepted += 1
	elseif why then
		record.rejected[why] = (record.rejected[why] or 0) + 1
	end
end

local function publish(player: Player, record: Record)
	record.revision += 1
	Net.StateSnapshot:FireClient(player, {
		version = NetV1.version,
		epoch = record.gate.epoch,
		revision = record.revision,
		state = record.state,
	})
end

--- A new mech for this player: new epoch, so input for the old one is dead. Returns the epoch.
function InputService:Begin(player: Player): number
	local epoch = (lastEpoch[player] or 0) + 1
	lastEpoch[player] = epoch
	local record: Record = {
		gate = InputGate.new(NetV1, epoch, os.clock()),
		state = "DEPLOYING",
		revision = 0,
		accepted = 0,
		rejected = {},
		asked = {},
	}
	records[player] = record
	publish(player, record)
	return epoch
end

function InputService:SetState(player: Player, state: string): boolean
	local record = records[player]
	if not record or not MechState.canMove(record.state, state) then
		return false
	end
	record.state = state
	publish(player, record)
	return true
end

function InputService:Current(player: Player): InputGate.Intent?
	local record = records[player]
	return record and InputGate.current(record.gate, record.state, os.clock())
end

--- True once for each accepted request of `action`, if it is recent.
function InputService:Take(player: Player, action: string): boolean
	local record = records[player]
	local at = record and record.asked[action]
	if not (record and at) then
		return false
	end
	record.asked[action] = nil
	return os.clock() - at < 0.5
end

--- Counts for diagnostics.
function InputService:Stats(player: Player): (number, { [string]: number })
	local record = records[player]
	if not record then
		return 0, {}
	end
	return record.accepted, record.rejected
end

function InputService:End(player: Player)
	records[player] = nil
end

function InputService:KnitStart()
	Net.InputIntent.OnServerEvent:Connect(function(player: Player, payload: unknown)
		local record = records[player]
		if record then
			count(record, InputGate.input(record.gate, payload, os.clock()))
		end
	end)
	Net.ActionRequest.OnServerEvent:Connect(function(player: Player, payload: any)
		local record = records[player]
		if not record then
			return
		end
		local ok, why = InputGate.action(record.gate, payload, record.state, os.clock())
		count(record, ok, why)
		if ok then
			record.asked[payload.action] = os.clock()
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		records[player] = nil
		lastEpoch[player] = nil
	end)
end

return InputService
