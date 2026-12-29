--!strict
-- When a mech staggers, falls and gets up (master plan 6.5). Pure: the controller measures, this decides.

local MechState = require("./MechState")

local Balance = {}

export type Sense = {
	tilt: number, -- degrees from upright
	supported: boolean,
	height: number, -- Core above whatever is under it
	impact: number, -- unexplained change of Core velocity this step, studs/s
	brace: boolean,
	wantRecover: boolean,
	clear: boolean, -- room to stand up
}

export type Record = {
	state: string,
	stability: number,
	time: number, -- seconds in this state
	leaning: number,
	toppling: number,
	low: number,
	calm: number,
	sinceHit: number,
	sinceRecovered: number,
	failures: number,
	reset: boolean, -- gave up: the owner should respawn the mech
}

local TUNING = {
	deploy = 0.5,
	unbalancedTilt = 24,
	unbalancedAfter = 0.18,
	fallenTilt = 55,
	fallenAfter = 0.35,
	lowHeight = 2.2,
	recoveredTilt = 15,
	recoveredHeight = 4,
	calmAfter = 0.3,
	stabilityMax = 100,
	shaky = 35, -- below this the mech is unbalanced even if upright
	impactFree = 14, -- impacts up to this cost nothing
	impactCost = 2.2, -- stability per stud/s above it
	braceCost = 0.5,
	regenDelay = 0.8,
	regenRate = 20,
	minFallen = 0.6,
	autoRecover = 2.5,
	recoverCooldown = 3,
	recoverMin = 1.2,
	recoverMax = 2.5,
	recoveredStability = 60,
	maxFailures = 3,
}
Balance.tuning = table.freeze(TUNING)

function Balance.new(): Record
	return {
		state = "DEPLOYING",
		stability = TUNING.stabilityMax,
		time = 0,
		leaning = 0,
		toppling = 0,
		low = 0,
		calm = 0,
		sinceHit = 100,
		sinceRecovered = 100,
		failures = 0,
		reset = false,
	}
end

local function go(record: Record, state: string)
	if not MechState.canMove(record.state, state) then
		return
	end
	record.state = state
	record.time, record.leaning, record.toppling, record.low, record.calm = 0, 0, 0, 0, 0
end

local function since(held: number, condition: boolean, dt: number): number
	return if condition then held + dt else 0
end

--- `sturdiness` is the chassis stability (100 is normal).
function Balance.step(record: Record, sense: Sense, sturdiness: number, dt: number)
	local t = TUNING
	record.time += dt
	record.sinceHit += dt
	record.sinceRecovered += dt

	local hit = sense.impact > t.impactFree
	if hit then
		local cost = (sense.impact - t.impactFree) * t.impactCost * (100 / sturdiness)
		record.stability =
			math.max(0, record.stability - cost * (if sense.brace then t.braceCost else 1))
		record.sinceHit = 0
	elseif record.sinceHit > t.regenDelay and sense.supported and record.state ~= "FALLEN" then
		record.stability = math.min(t.stabilityMax, record.stability + t.regenRate * dt)
	end

	record.leaning = since(record.leaning, sense.tilt > t.unbalancedTilt, dt)
	record.toppling = since(record.toppling, sense.tilt > t.fallenTilt, dt)
	record.low = since(record.low, sense.height < t.lowHeight, dt)

	local state = record.state
	if state == "DEPLOYING" then
		if record.time >= t.deploy then
			go(record, "STANDING")
		end
	elseif state == "STANDING" then
		if record.leaning >= t.unbalancedAfter or record.stability < t.shaky then
			go(record, "UNBALANCED")
		end
	elseif state == "UNBALANCED" then
		local steady = sense.tilt < t.recoveredTilt
			and sense.supported
			and record.stability >= t.shaky
		record.calm = since(record.calm, steady, dt)
		if
			record.stability <= 0
			or record.toppling >= t.fallenAfter
			or record.low >= t.fallenAfter
		then
			go(record, "FALLEN")
		elseif record.calm >= t.calmAfter then
			go(record, "STANDING")
		end
	elseif state == "FALLEN" then
		local rested = record.time >= t.minFallen and record.sinceRecovered >= t.recoverCooldown
		if
			rested
			and sense.clear
			and sense.supported
			and (sense.wantRecover or record.time >= t.autoRecover)
		then
			go(record, "RECOVERING")
		elseif record.time >= t.autoRecover * t.maxFailures then
			record.reset = true -- stuck somewhere it can never get up from
		end
	elseif state == "RECOVERING" then
		local up = sense.tilt < t.recoveredTilt and sense.height > t.recoveredHeight
		if hit or record.time >= t.recoverMax then
			record.failures += 1
			record.reset = record.failures >= t.maxFailures
			go(record, "FALLEN")
		elseif record.time >= t.recoverMin and up then
			record.failures = 0
			record.sinceRecovered = 0
			record.stability = t.recoveredStability
			go(record, "STANDING")
		end
	end
end

function Balance.disable(record: Record)
	go(record, "DISABLED")
end

return Balance
