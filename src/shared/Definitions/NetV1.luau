--!strict
-- NetV1 data (docs/contracts/networking.md). Rates are per player: `rate` a second, `burst` saved up.

return table.freeze({
	version = 1,
	input = { rate = 30, burst = 40 },
	action = { rate = 10, burst = 15 },
	staleSeconds = 0.25,
	-- which mech states allow each action
	actions = {
		fire = { STANDING = true, UNBALANCED = true },
		reload = { STANDING = true, UNBALANCED = true },
		swap = { STANDING = true, UNBALANCED = true },
		ability = { STANDING = true, UNBALANCED = true },
		utility = { STANDING = true, UNBALANCED = true },
		shove = { STANDING = true, UNBALANCED = true },
		recover = { FALLEN = true },
	},
})
