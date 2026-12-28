--!strict
-- Starting values from master plan 2.3, 7.2 and 9.1. Times are seconds.

export type MatchConfig = {
	minPlayers: number,
	maxPlayers: number,
	intermissionSeconds: number,
	roundSeconds: number,
	overtimeSeconds: number,
	resultsSeconds: number,
	scoreLimit: number,
	respawnSeconds: number,
	spawnProtectionSeconds: number,
}

local MatchConfig: MatchConfig = {
	minPlayers = 2,
	maxPlayers = 6,
	intermissionSeconds = 20,
	roundSeconds = 360,
	overtimeSeconds = 60,
	resultsSeconds = 15,
	scoreLimit = 20,
	respawnSeconds = 4,
	spawnProtectionSeconds = 2,
}

return table.freeze(MatchConfig)
