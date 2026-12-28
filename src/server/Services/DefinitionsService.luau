--!strict
-- Refuses to start the server on invalid content definitions.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Packages.Knit)
local Shared = ReplicatedStorage.Shared
local DefinitionCheck = require(Shared.Core.DefinitionCheck)
local Chassis = require(Shared.Definitions.Chassis)
local Ids = require(Shared.Definitions.Ids)
local MatchConfig = require(Shared.Config.MatchConfig)

local DefinitionsService = Knit.CreateService({ Name = "DefinitionsService" })

function DefinitionsService:KnitInit()
	local errors = DefinitionCheck.validate(Ids, Chassis, MatchConfig)
	assert(#errors == 0, `invalid definitions: {table.concat(errors, "; ")}`)
end

return DefinitionsService
