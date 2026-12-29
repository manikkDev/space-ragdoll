--!strict
-- Owns every live mech. Test places only until the match loop exists (Phase 5).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Knit = require(ReplicatedStorage.Packages.Knit)
local Shared = ReplicatedStorage.Shared
local buildPrimitive = require(Shared.Rig.buildPrimitive)
local installJoints = require(Shared.Rig.installJoints)

local MechService = Knit.CreateService({ Name = "MechService" })

local function spawnMech(ground: Vector3, parent: Instance): Model
	local model = buildPrimitive(ground)
	installJoints(model)
	model.Parent = parent
	-- the server simulates the whole mechanism; a client never owns a limb
	for _, part in (model:FindFirstChild("Bodies") :: Folder):GetChildren() do
		(part :: BasePart):SetNetworkOwner(nil)
	end
	return model
end

function MechService:KnitStart()
	local testPlace = workspace:FindFirstChild("TestFixture")
	if not testPlace then
		return
	end

	-- Studio probes drive tests through this; clients cannot see ServerStorage.
	local test = Instance.new("BindableFunction")
	test.Name = "MechTest"
	test.OnInvoke = function(command: string, at: Vector3?): any
		if command == "ragdoll" then
			return spawnMech(at or Vector3.new(14, 3, -14), testPlace)
		end
		error(`unknown MechTest command {command}`)
	end
	test.Parent = ServerStorage

	spawnMech(Vector3.new(14, 3, -14), testPlace).Name = "Ragdoll"
end

return MechService
