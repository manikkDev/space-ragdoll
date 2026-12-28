local DefinitionCheck = require("../src/shared/Core/DefinitionCheck")
local Chassis = require("../src/shared/Definitions/Chassis")
local Ids = require("../src/shared/Definitions/Ids")
local MatchConfig = require("../src/shared/Config/MatchConfig")

local function copy(value: any): any
	if type(value) ~= "table" then
		return value
	end
	local out = {}
	for k, v in value do
		out[k] = copy(v)
	end
	return out
end

local function errorsAfter(change: (ids: any, chassis: any, match: any) -> ()): number
	local ids, chassis, match = copy(Ids), copy(Chassis), copy(MatchConfig)
	change(ids, chassis, match)
	return #DefinitionCheck.validate(ids, chassis, match)
end

return {
	["the shipped definitions are valid"] = function()
		local errors = DefinitionCheck.validate(Ids, Chassis, MatchConfig)
		assert(#errors == 0, table.concat(errors, "; "))
	end,
	["a repeated id is rejected"] = function()
		assert(errorsAfter(function(ids)
			ids.Weapon.Scatter = ids.Weapon.Pulse
		end) == 1)
	end,
	["a chassis keyed by an unknown id is rejected"] = function()
		assert(errorsAfter(function(_, chassis)
			chassis["chassis.tank"] = copy(chassis["chassis.striker"])
		end) == 1)
	end,
	["an unknown ability is rejected"] = function()
		assert(errorsAfter(function(_, chassis)
			chassis["chassis.scout"].abilityId = "ability.fly"
		end) == 1)
	end,
	["zero, negative, nan and infinite numbers are rejected"] = function()
		for _, bad in { 0, -1, 0 / 0, math.huge } do
			assert(errorsAfter(function(_, chassis)
				chassis["chassis.bastion"].health = bad
			end) == 1, `health {bad} was accepted`)
		end
		assert(errorsAfter(function(_, _, match)
			match.roundSeconds = 0
		end) == 1)
	end,
	["more players to start than the match holds is rejected"] = function()
		assert(errorsAfter(function(_, _, match)
			match.minPlayers = match.maxPlayers + 1
		end) == 1)
	end,
}
