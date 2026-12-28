--!strict
-- Client entry point. Boot only; logic lives in Controllers (added from M01-A01).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Packages.Knit)

Knit.Start()
	:andThen(function()
		print("[SpaceRagdoll] Client started - BUILD phase0-1")
	end)
	:catch(warn)
