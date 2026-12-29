--!nonstrict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local buildPrimitive = require(Shared.Rig.buildPrimitive)
local MechController = require(ReplicatedStorage.Mech.MechController)
local seat = require(ReplicatedStorage.Mech.PilotSeat)

local function context(player)
	local input = Instance.new("InputContext")
	input.Name = "Pilot"
	local action = Instance.new("InputAction")
	action.Name = "Move"
	action.Type = Enum.InputActionType.Direction2D
	action.Parent = input
	local binding = Instance.new("InputBinding")
	binding.Up = Enum.KeyCode.W
	binding.Down = Enum.KeyCode.S
	binding.Left = Enum.KeyCode.A
	binding.Right = Enum.KeyCode.D
	binding.Parent = action
	input.Parent = player
end

local function board(player, character)
	local model = buildPrimitive(Vector3.new(0, 0, -10))
	MechController.new(model, {}, 19, 100) -- only for the constraints it installs; never stepped
	model.Name = "Mech_" .. player.UserId
	model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	model.Parent = workspace
	character:WaitForChild("HumanoidRootPart")
	task.wait()
	seat(model, character)
end

local function join(player)
	context(player)
	player.CharacterAdded:Connect(function(character)
		board(player, character)
	end)
	if player.Character then
		task.spawn(board, player, player.Character)
	end
end

Players.PlayerAdded:Connect(join)
for _, player in Players:GetPlayers() do
	join(player)
end

require(ReplicatedStorage.Sim).start()
