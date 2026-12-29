--!strict
-- Server entry point. Boot only. Lifecycle rules: docs/contracts/services.md.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Packages.Knit)

-- One require per service: a service not listed here does not run.
require(script.Services.DefinitionsService)
require(script.Services.RigService)
require(script.Services.RangeService)
require(script.Services.InputService)
require(script.Services.MockMechService)

Knit.Start()
	:andThen(function()
		-- BUILD STAMP: if this line is not in Output on Play, Studio is not running the code on disk.
		print("[SpaceRagdoll] Server started - BUILD m01-a04")
	end)
	:catch(function(err)
		warn(`[SpaceRagdoll] Server FAILED to start: {err}`)
	end)
