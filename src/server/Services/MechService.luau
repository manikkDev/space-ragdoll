--!strict
-- Owns every live mech and steps them from one physics connection. Test places only until the match
-- loop exists (Phase 5).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local Knit = require(ReplicatedStorage.Packages.Knit)
local Shared = ReplicatedStorage.Shared
local Chassis = require(Shared.Definitions.Chassis)
local buildPrimitive = require(Shared.Rig.buildPrimitive)
local MechController = require(script.Parent.Parent.Mech.MechController)

local MechService = Knit.CreateService({ Name = "MechService" })

local mechs: { [Model]: MechController.Controller } = {}
local pilots: { [Player]: Model } = {}
local folder: Folder

local PILOT_SPAWN = Vector3.new(0, 0, -10)

function MechService:Spawn(ground: Vector3): Model
	local model = buildPrimitive(ground)
	local controller = MechController.new(
		model,
		{ folder },
		Chassis[model:GetAttribute("ChassisId") :: string].speed
	)
	model.Parent = folder
	-- the server simulates the whole mechanism; a client never owns a limb
	for _, part in controller.parts do
		part:SetNetworkOwner(nil)
	end
	mechs[model] = controller
	model.Destroying:Connect(function()
		mechs[model] = nil
	end)
	return model
end

-- Dummies have no pilot: a Studio probe drives them with these attributes.
local function testIntent(model: Model): MechController.Intent
	local function number(name: string): number
		local value = model:GetAttribute(name)
		return if type(value) == "number" then value else 0
	end
	return {
		moveX = number("TestMoveX"),
		moveZ = number("TestMoveZ"),
		aimYaw = number("TestYaw"),
		aimPitch = 0,
		aim = false,
		brace = model:GetAttribute("TestBrace") == true,
	}
end

function MechService:KnitStart()
	local testPlace = workspace:FindFirstChild("TestFixture")
	if not testPlace then
		return
	end
	folder = Instance.new("Folder")
	folder.Name = "Mechs"
	folder.Parent = workspace

	local InputService = Knit.GetService("InputService")
	RunService.PreSimulation:Connect(function(dt)
		local step = math.min(dt, 1 / 30)
		for model, controller in mechs do
			local userId = model:GetAttribute("Pilot")
			local player = if type(userId) == "number"
				then Players:GetPlayerByUserId(userId)
				else nil
			controller:Step((player and InputService:Current(player)) or testIntent(model), step)
		end
	end)

	local function join(player: Player)
		InputService:Begin(player)
		local model = self:Spawn(PILOT_SPAWN)
		model.Name = `Mech_{player.UserId}`
		model:SetAttribute("Pilot", player.UserId)
		pilots[player] = model
		InputService:SetState(player, "STANDING")
	end
	Players.PlayerAdded:Connect(join)
	Players.PlayerRemoving:Connect(function(player)
		local model = pilots[player]
		if model then
			pilots[player] = nil
			model:Destroy()
		end
	end)
	for _, player in Players:GetPlayers() do
		join(player)
	end

	-- Studio probes drive tests through this; clients cannot see ServerStorage.
	local test = Instance.new("BindableFunction")
	test.Name = "MechTest"
	test.OnInvoke = function(command: string, at: Vector3?): any
		if command == "dummy" then
			return self:Spawn(at or Vector3.new(14, 0, -14))
		end
		error(`unknown MechTest command {command}`)
	end
	test.Parent = ServerStorage
end

return MechService
