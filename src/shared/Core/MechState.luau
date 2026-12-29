--!strict
-- Mech state machine (master plan 5.3). Pure.

local MechState = {}

local EDGES: { [string]: { [string]: boolean } } = {
	DEPLOYING = { STANDING = true, DISABLED = true },
	STANDING = { UNBALANCED = true, DISABLED = true },
	UNBALANCED = { STANDING = true, FALLEN = true, DISABLED = true },
	FALLEN = { RECOVERING = true, DISABLED = true },
	RECOVERING = { STANDING = true, FALLEN = true, DISABLED = true },
	DISABLED = {},
}

function MechState.canMove(from: string, to: string): boolean
	return EDGES[from] ~= nil and EDGES[from][to] == true
end

return MechState
