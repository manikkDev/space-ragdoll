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
local seat = require(script.Parent.Parent.Mech.PilotSeat)

local MechService = Knit.CreateService({ Name = "MechService" })

local mechs: { [Model]: MechController.Controller } = {}
local pilots: { [Player]: { mech: Model, release: () -> () } } = {}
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

	-- the only way a player's mech goes away: death, respawn, leaving or a reset, whichever comes first
	local function leave(player: Player)
		local pilot = pilots[player]
		if pilot then
			pilots[player] = nil
			pilot.release()
			pilot.mech:Destroy()
		end
	end

	local function board(player: Player, character: Model, at: Vector3)
		leave(player)
		local humanoid = character:WaitForChild("Humanoid") :: Humanoid
		if not character:IsDescendantOf(workspace) then
			character.AncestryChanged:Wait()
		end
		-- one frame, so Roblox has finished moving the new character to its spawn
		task.wait()
		-- the character may have gone while we waited
		if player.Character ~= character or humanoid.Health <= 0 or pilots[player] then
			return
		end
		InputService:Begin(player)
		local model = self:Spawn(at)
		model.Name = `Mech_{player.UserId}`
		model:SetAttribute("Pilot", player.UserId)
		pilots[player] = { mech = model, release = seat(model, character) }
		humanoid.Died:Once(function()
			if player.Character == character then
				leave(player)
			end
		end)
	end

	local function join(player: Player)
		player.CharacterAdded:Connect(function(character)
			board(player, character, PILOT_SPAWN)
		end)
		player.CharacterRemoving:Connect(function()
			leave(player)
		end)
		if player.Character then
			task.spawn(board, player, player.Character, PILOT_SPAWN)
		end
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
		if not player then
			model:Destroy()
		end
		if player then
			local character = player.Character
			leave(player)
			if character then
				task.spawn(board, player, character, at)
			end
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

	Players.PlayerAdded:Connect(join)
	Players.PlayerRemoving:Connect(leave)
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
