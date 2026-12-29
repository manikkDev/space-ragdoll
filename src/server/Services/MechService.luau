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
	local chassis = Chassis[model:GetAttribute("ChassisId") :: string]
	local controller = MechController.new(model, { folder }, chassis.speed, chassis.stability)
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
		recover = model:GetAttribute("TestRecover") == true,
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

	local function pilotOf(model: Model): Player?
		local userId = model:GetAttribute("Pilot")
		return if type(userId) == "number" then Players:GetPlayerByUserId(userId) else nil
	end

	local function join(player: Player, at: Vector3?)
		InputService:Begin(player)
		local model = self:Spawn(at or PILOT_SPAWN)
		model.Name = `Mech_{player.UserId}`
		model:SetAttribute("Pilot", player.UserId)
		pilots[player] = model
	end

	-- a mech that cannot get up, or has left the world, is rebuilt where it last stood
	local safe: { [Model]: Vector3 } = {}
	local function reset(model: Model)
		local at = safe[model] or PILOT_SPAWN
		local player = pilotOf(model)
		local name = model.Name
		safe[model] = nil
		local y = mechs[model].core.Position.Y
		local failures = mechs[model].balance.failures
		warn(
			`[MechService] reset {name} to {at} (core y {math.floor(y)}, failed get-ups {failures})`
		)
		model:Destroy()
		if player then
			join(player, at)
		else
			self:Spawn(at).Name = name
		end
	end

	RunService.PreSimulation:Connect(function(dt)
		local step = math.min(dt, 1 / 30)
		local broken: { Model } = {}
		for model, controller in mechs do
			local player = pilotOf(model)
			local intent: MechController.Intent = testIntent(model)
			if player then
				local input = InputService:Current(player)
				if input then
					intent = table.clone(input) :: any
					intent.recover = InputService:Take(player, "recover")
				end
			end
			controller:Step(intent, step)

			local balance = controller.balance
			if model:GetAttribute("State") ~= balance.state then
				model:SetAttribute("State", balance.state)
				if player then
					InputService:SetState(player, balance.state)
				end
			end
			model:SetAttribute("Stability", math.floor(balance.stability))
			local core = controller.core
			if
				balance.state == "STANDING"
				and controller.grounded
				and core.AssemblyLinearVelocity.Y > -1
			then
				safe[model] = Vector3.new(core.Position.X, controller.ground, core.Position.Z)
			end
			if balance.reset or core.Position.Y < -50 then
				table.insert(broken, model)
			end
		end
		for _, model in broken do
			reset(model)
		end
	end)

	Players.PlayerAdded:Connect(function(player)
		join(player)
	end)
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
