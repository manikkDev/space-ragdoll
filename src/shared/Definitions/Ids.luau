--!strict
-- Stable content IDs (master plan 5.6). Saves and remotes carry these: never rename one, migrate instead.

return table.freeze({
	Chassis = table.freeze({
		Striker = "chassis.striker",
		Scout = "chassis.scout",
		Bastion = "chassis.bastion",
	}),
	Ability = table.freeze({
		PulseDash = "ability.pulse_dash",
		EvasiveBurst = "ability.evasive_burst",
		AnchorBrace = "ability.anchor_brace",
	}),
	Weapon = table.freeze({
		Pulse = "weapon.pulse",
		Scatter = "weapon.scatter",
		Charge = "weapon.charge",
		Sidearm = "weapon.sidearm",
	}),
	Utility = table.freeze({ BlastCharge = "utility.blast_charge" }),
	Action = table.freeze({ Shove = "action.shove" }),
})
