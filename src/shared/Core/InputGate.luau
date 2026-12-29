--!strict
-- Everything the server decides about one mech's client input: rate, shape, epoch, order, age. Pure.

local InputGate = {}

export type Intent = {
	moveX: number,
	moveZ: number,
	aimYaw: number,
	aimPitch: number,
	aim: boolean,
	brace: boolean,
}

type Bucket = { tokens: number, at: number }

export type Gate = {
	net: any,
	epoch: number,
	inputBucket: Bucket,
	actionBucket: Bucket,
	inputSeq: number,
	actionSeq: number,
	intent: Intent?,
	intentAt: number,
}

local MAX_SEQ = 2 ^ 31
local DEAD_STATES = { DEPLOYING = true, DISABLED = true }

-- no movement, but the mech keeps facing where it last did
local function neutral(last: Intent?): Intent
	return {
		moveX = 0,
		moveZ = 0,
		aimYaw = if last then last.aimYaw else 0,
		aimPitch = if last then last.aimPitch else 0,
		aim = false,
		brace = false,
	}
end

-- nan fails every comparison, so it is out of every range
local function within(value: any, low: number, high: number): boolean
	return type(value) == "number" and value >= low and value <= high
end

local function sequence(value: any): boolean
	return within(value, 1, MAX_SEQ) and value % 1 == 0
end

local function flag(value: any): boolean
	return type(value) == "boolean"
end

local function aimYaw(value: any): boolean
	return within(value, -math.pi, math.pi)
end

local function aimPitch(value: any): boolean
	return within(value, -math.pi / 2, math.pi / 2)
end

local function move(value: any): boolean
	return within(value, -1, 1)
end

local INPUT = {
	epoch = sequence,
	seq = sequence,
	moveX = move,
	moveZ = move,
	aimYaw = aimYaw,
	aimPitch = aimPitch,
	aim = flag,
	brace = flag,
}
local ACTION = {
	epoch = sequence,
	seq = sequence,
	action = function(value: any): boolean
		return type(value) == "string"
	end,
	aimYaw = aimYaw,
	aimPitch = aimPitch,
}

-- Exactly the schema's keys, each valid. Stops at the first unknown key, so a huge table costs little.
local function matches(payload: any, schema: { [string]: (any) -> boolean }): boolean
	if type(payload) ~= "table" then
		return false
	end
	for key in payload do
		if not schema[key] then
			return false
		end
	end
	for key, check in schema do
		if not check(payload[key]) then
			return false
		end
	end
	return true
end

local function take(bucket: Bucket, limit: { rate: number, burst: number }, now: number): boolean
	bucket.tokens = math.min(limit.burst, bucket.tokens + (now - bucket.at) * limit.rate)
	bucket.at = now
	if bucket.tokens < 1 then
		return false
	end
	bucket.tokens -= 1
	return true
end

function InputGate.new(net: any, epoch: number, now: number): Gate
	return {
		net = net,
		epoch = epoch,
		inputBucket = { tokens = net.input.burst, at = now },
		actionBucket = { tokens = net.action.burst, at = now },
		inputSeq = 0,
		actionSeq = 0,
		intent = nil,
		intentAt = 0,
	}
end

--- Returns false and why when the intent is dropped.
function InputGate.input(gate: Gate, payload: any, now: number): (boolean, string?)
	if not take(gate.inputBucket, gate.net.input, now) then
		return false, "rate"
	end
	if not matches(payload, INPUT) then
		return false, "shape"
	end
	if payload.epoch ~= gate.epoch then
		return false, "epoch"
	end
	if payload.seq <= gate.inputSeq then
		return false, "order"
	end
	gate.inputSeq = payload.seq
	gate.intentAt = now
	local length = math.max(1, math.sqrt(payload.moveX ^ 2 + payload.moveZ ^ 2))
	gate.intent = {
		moveX = payload.moveX / length,
		moveZ = payload.moveZ / length,
		aimYaw = payload.aimYaw,
		aimPitch = payload.aimPitch,
		aim = payload.aim,
		brace = payload.brace,
	}
	return true, nil
end

--- What the simulation should act on right now.
function InputGate.current(gate: Gate, state: string, now: number): Intent
	local intent = gate.intent
	if not intent or DEAD_STATES[state] or now - gate.intentAt > gate.net.staleSeconds then
		return neutral(intent)
	end
	return intent
end

--- Returns false and why when the request is dropped. Cooldowns and ammo are the caller's job.
function InputGate.action(gate: Gate, payload: any, state: string, now: number): (boolean, string?)
	if not take(gate.actionBucket, gate.net.action, now) then
		return false, "rate"
	end
	if not matches(payload, ACTION) then
		return false, "shape"
	end
	if payload.epoch ~= gate.epoch then
		return false, "epoch"
	end
	if payload.seq <= gate.actionSeq then
		return false, "order"
	end
	gate.actionSeq = payload.seq
	local allowed = gate.net.actions[payload.action]
	if not (allowed and allowed[state]) then
		return false, "state"
	end
	return true, nil
end

return InputGate
