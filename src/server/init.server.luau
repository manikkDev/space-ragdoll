--!strict
-- Server entry point. Boot only; logic lives in Services (added from M01-A01).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Packages.Knit)

Knit.Start()
	:andThen(function()
		-- BUILD STAMP: if this line is not in Output on Play, Studio is not running the code on disk.
		print("[SpaceRagdoll] Server started - BUILD phase0-1")
	end)
	:catch(warn)
