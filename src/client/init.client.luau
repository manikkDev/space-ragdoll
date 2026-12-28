--!strict
-- Client entry point. Boot only. Lifecycle rules: docs/contracts/services.md.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Packages.Knit)

-- One require per controller goes here, as on the server. The first (input) arrives with M01-A04.
Knit.Start()
	:andThen(function()
		print("[SpaceRagdoll] Client started - BUILD m01-a02")
	end)
	:catch(function(err)
		warn(`[SpaceRagdoll] Client FAILED to start: {err}`)
	end)
