--!strict
-- Client entry point. Boot only. Lifecycle rules: docs/contracts/services.md.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Packages.Knit)

-- One require per controller, as on the server.
require(script:WaitForChild("Controllers"):WaitForChild("DebugOverlayController"))
require(script.Controllers:WaitForChild("PilotController"))

Knit.Start()
	:andThen(function()
		print("[SpaceRagdoll] Client started - BUILD m02-a06")
	end)
	:catch(function(err)
		warn(`[SpaceRagdoll] Client FAILED to start: {err}`)
	end)
