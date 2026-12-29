--!strict
-- The pilot's end: sends what the player wants and follows the mech with the camera. Movement comes from
-- the Humanoid's MoveDirection, so keyboard, gamepad and the touch thumbstick all work and are already
-- camera relative. The server decides everything that happens.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Knit = require(ReplicatedStorage.Packages.Knit) :: any
local Net = require(ReplicatedStorage.Shared.Net)

local SEND_EVERY = 1 / 30
local CAMERA_FOLLOW = 14 -- 1/s; smooths the ragdoll's jolts out of the view
local CAMERA_DISTANCE = 16

local PilotController = Knit.CreateController({ Name = "PilotController" })

local player = Players.LocalPlayer

local function bool(context: InputContext, name: string, keys: { Enum.KeyCode }): InputAction
	local action = Instance.new("InputAction")
	action.Name = name
	action.Type = Enum.InputActionType.Bool
	for _, key in keys do
		local binding = Instance.new("InputBinding")
		binding.KeyCode = key
		binding.Parent = action
	end
	action.Parent = context
	return action
end

local function ownMech(): Model?
	local mechs = workspace:FindFirstChild("Mechs")
	for _, model in if mechs then mechs:GetChildren() else {} do
		if model:IsA("Model") and model:GetAttribute("Pilot") == player.UserId then
			return model
		end
	end
	return nil
end

function PilotController:KnitStart()
	local context = Instance.new("InputContext")
	context.Name = "Pilot"
	-- PlayerGui is wiped on respawn; PlayerScripts is not
	context.Parent = player:WaitForChild("PlayerScripts")
	local brace = bool(context, "Brace", { Enum.KeyCode.LeftShift, Enum.KeyCode.ButtonL3 })

	local epoch, sequence, actionSequence = 0, 0, 0
	Net.StateSnapshot.OnClientEvent:Connect(function(snapshot)
		if snapshot.epoch > epoch then
			epoch, sequence, actionSequence = snapshot.epoch, 0, 0
		end
	end)

	local function aimAngles(): (number, number)
		local look = workspace.CurrentCamera.CFrame.LookVector
		return math.atan2(-look.X, -look.Z), math.asin(math.clamp(look.Y, -1, 1))
	end

	-- jump (space, A button, touch jump button) gets a fallen mech up
	UserInputService.JumpRequest:Connect(function()
		local mech = ownMech()
		if mech and mech:GetAttribute("State") == "FALLEN" then
			actionSequence += 1
			local yaw, pitch = aimAngles()
			Net.ActionRequest:FireServer({
				epoch = epoch,
				seq = actionSequence,
				action = "recover",
				aimYaw = yaw,
				aimPitch = pitch,
			})
		end
	end)

	local anchor = Instance.new("Part")
	anchor.Name = "CameraAnchor"
	anchor.Size = Vector3.one
	anchor.Transparency = 1
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.CanTouch = false

	local following: Model? = nil
	local sinceSend = 0
	RunService.PreRender:Connect(function(dt)
		local camera = workspace.CurrentCamera
		local mech = ownMech()
		local core = mech and mech.PrimaryPart
		local target = core and core:FindFirstChild("CameraTarget")
		if not (camera and mech and target and target:IsA("Attachment")) then
			if following then
				following = nil
				anchor.Parent = nil
				player.CameraMinZoomDistance = 0.5
				local character = player.Character
				local humanoid = character and character:FindFirstChildWhichIsA("Humanoid")
				if camera and humanoid then
					camera.CameraSubject = humanoid
				end
			end
			return
		end
		if following ~= mech then
			following = mech
			anchor.Position = target.WorldPosition
			anchor.Parent = workspace
			player.CameraMinZoomDistance = CAMERA_DISTANCE
		end
		anchor.Position =
			anchor.Position:Lerp(target.WorldPosition, 1 - math.exp(-CAMERA_FOLLOW * dt))
		camera.CameraType = Enum.CameraType.Custom
		if camera.CameraSubject ~= anchor then
			camera.CameraSubject = anchor
		end

		sinceSend += dt
		if sinceSend < SEND_EVERY or epoch == 0 then
			return
		end
		sinceSend %= SEND_EVERY
		local humanoid = player.Character and player.Character:FindFirstChildWhichIsA("Humanoid")
		local move = if humanoid then humanoid.MoveDirection else Vector3.zero
		local yaw, pitch = aimAngles()
		sequence += 1
		Net.InputIntent:FireServer({
			epoch = epoch,
			seq = sequence,
			moveX = math.clamp(move.X, -1, 1),
			moveZ = math.clamp(move.Z, -1, 1),
			aimYaw = yaw,
			aimPitch = pitch,
			aim = false,
			brace = brace:GetState() == true,
		})
	end)
end

return PilotController
