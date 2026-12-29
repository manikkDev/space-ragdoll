--!strict
-- Builds the physics test range in test places (those with Workspace.TestFixture, test.project.json only).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Packages.Knit)
local buildRange = require(script.Parent.Parent.Testbed.buildRange)

local RangeService = Knit.CreateService({ Name = "RangeService" })

function RangeService:KnitInit()
	local testPlace = workspace:FindFirstChild("TestFixture")
	if testPlace then
		buildRange(testPlace)
	end
end

return RangeService
