--!strict
-- M01: proves the fixture follows RigV1 at startup, and stands an anchored copy in the test place.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Packages.Knit)
local Shared = ReplicatedStorage.Shared
local buildPrimitive = require(Shared.Rig.buildPrimitive)
local validateModel = require(Shared.Rig.validateModel)

local PREVIEW_AT = Vector3.new(0, 0, -20)

local RigService = Knit.CreateService({ Name = "RigService" })

function RigService:KnitInit()
	local model = buildPrimitive(PREVIEW_AT)
	local errors = validateModel(model)
	assert(#errors == 0, `primitive rig breaks RigV1: {table.concat(errors, "; ")}`)

	-- Only test.project.json has this folder: a real place never gets the preview.
	local testPlace = workspace:FindFirstChild("TestFixture")
	if not testPlace then
		model:Destroy()
		return
	end
	-- No joints yet, so the blocks are anchored or they would fall apart.
	for _, item in model:GetDescendants() do
		if item:IsA("BasePart") then
			item.Anchored = true
		end
	end
	model.Parent = testPlace
end

return RigService
