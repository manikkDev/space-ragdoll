--!strict
-- Starting values from master plan 7.1: design guesses, not measured. Speed is studs per second.

local Ids = require("./Ids")

export type ChassisDef = {
	health: number,
	speed: number,
	stability: number,
	abilityId: string,
	abilityCooldown: number,
}

local Chassis: { [string]: ChassisDef } = {
	[Ids.Chassis.Striker] = {
		health = 120,
		speed = 19,
		stability = 100,
		abilityId = Ids.Ability.PulseDash,
		abilityCooldown = 6,
	},
	[Ids.Chassis.Scout] = {
		health = 95,
		speed = 23,
		stability = 80,
		abilityId = Ids.Ability.EvasiveBurst,
		abilityCooldown = 7,
	},
	[Ids.Chassis.Bastion] = {
		health = 150,
		speed = 15,
		stability = 125,
		abilityId = Ids.Ability.AnchorBrace,
		abilityCooldown = 9,
	},
}

return Chassis
