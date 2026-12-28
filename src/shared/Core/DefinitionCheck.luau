--!strict
-- Startup rules for the content definitions (master plan 5.2). Pure.

local DefinitionCheck = {}

local function positive(value: any): boolean
	return type(value) == "number" and value > 0 and value < math.huge
end

--- Returns every problem found; an empty list means the definitions are valid.
function DefinitionCheck.validate(ids: any, chassis: any, match: any): { string }
	local errors = {}
	local known: { [string]: { [string]: boolean } } = {}
	local seen: { [string]: boolean } = {}
	for group, entries in ids do
		known[group] = {}
		for _, id in entries do
			if seen[id] then
				table.insert(errors, `duplicate id {id}`)
			end
			seen[id] = true
			known[group][id] = true
		end
	end
	for id, def in chassis do
		if not known.Chassis[id] then
			table.insert(errors, `unknown chassis id {id}`)
		end
		if not known.Ability[def.abilityId] then
			table.insert(errors, `{id}: unknown ability {def.abilityId}`)
		end
		for _, field in { "health", "speed", "stability", "abilityCooldown" } do
			if not positive(def[field]) then
				table.insert(errors, `{id}: {field} must be a positive number`)
			end
		end
	end
	for field, value in match do
		if not positive(value) then
			table.insert(errors, `match: {field} must be a positive number`)
		end
	end
	if positive(match.minPlayers) and positive(match.maxPlayers) then
		if match.minPlayers > match.maxPlayers then
			table.insert(errors, "match: minPlayers is above maxPlayers")
		end
	end
	return errors
end

return DefinitionCheck
