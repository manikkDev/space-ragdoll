--!strict
-- Proves the primitive fixture follows RigV1 at startup.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Packages.Knit)
local Shared = ReplicatedStorage.Shared
local buildPrimitive = require(Shared.Rig.buildPrimitive)
local validateModel = require(Shared.Rig.validateModel)

local RigService = Knit.CreateService({ Name = "RigService" })

function RigService:KnitInit()
	local model = buildPrimitive(Vector3.zero)
	local errors = validateModel(model)
	assert(#errors == 0, `primitive rig breaks RigV1: {table.concat(errors, "; ")}`)

	model:Destroy()
end

return RigService
