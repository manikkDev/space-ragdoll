--!strict
-- Developer readout, test places only. F4 hides or shows it. M02 adds mech state, contacts and joints.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

-- The analyzer types the Knit package as its server half, so the client half needs a cast.
local Knit = require(ReplicatedStorage.Packages.Knit) :: any

local Net = require(ReplicatedStorage.Shared.Net)

local TOGGLE_KEY = Enum.KeyCode.F4
local REFRESH = 0.25 -- seconds

local netLine = "net: no snapshot"

local DebugOverlayController = Knit.CreateController({ Name = "DebugOverlayController" })

local function mechLine(testPlace: Instance): string
	local mech = testPlace:FindFirstChild("PrimitiveMech")
	local bodies = mech and mech:FindFirstChild("Bodies")
	local core = bodies and bodies:FindFirstChild("Core")
	if not (bodies and core and core:IsA("BasePart")) then
		return "mech: none"
	end
	local mass = 0
	for _, part in bodies:GetChildren() do
		if part:IsA("BasePart") then
			mass += part.Mass
		end
	end
	local tilt = math.deg(math.acos(math.clamp(core.CFrame.UpVector.Y, -1, 1)))
	return string.format("mech: mass %.1f  tilt %.0f deg  core y %.2f", mass, tilt, core.Position.Y)
end

local function readout(testPlace: Instance, fps: number): string
	local player = Players.LocalPlayer
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local where = "pilot: none"
	if root and root:IsA("BasePart") then
		local v = root.AssemblyLinearVelocity
		local p = root.Position
		where = string.format(
			"pilot: %.0f, %.0f, %.0f  speed %.1f",
			p.X,
			p.Y,
			p.Z,
			Vector3.new(v.X, 0, v.Z).Magnitude
		)
	end
	local ping = player:GetNetworkPing() * 1000
	return string.format(
		"fps %.0f  ping %.0f ms\n%s\n%s\n%s",
		fps,
		ping,
		where,
		mechLine(testPlace),
		netLine
	)
end

function DebugOverlayController:KnitStart()
	local testPlace = workspace:WaitForChild("TestFixture", 10)
	if not testPlace then
		return
	end

	local gui = Instance.new("ScreenGui")
	gui.Name = "DebugOverlay"
	gui.ResetOnSpawn = false
	local text = Instance.new("TextLabel")
	text.Position = UDim2.new(0, 8, 0.5, 0)
	text.Size = UDim2.fromOffset(330, 76)
	text.BackgroundColor3 = Color3.new(0, 0, 0)
	text.BackgroundTransparency = 0.4
	text.TextColor3 = Color3.new(1, 1, 1)
	text.Font = Enum.Font.Code
	text.TextSize = 14
	text.TextXAlignment = Enum.TextXAlignment.Left
	text.Parent = gui
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

	UserInputService.InputBegan:Connect(function(input, processed)
		if not processed and input.KeyCode == TOGGLE_KEY then
			gui.Enabled = not gui.Enabled
		end
	end)

	-- Snapshots sent before this connects are queued by the engine. Older ones are ignored.
	local epoch, revision = 0, 0
	Net.StateSnapshot.OnClientEvent:Connect(function(snapshot)
		if
			snapshot.epoch < epoch or (snapshot.epoch == epoch and snapshot.revision <= revision)
		then
			return
		end
		epoch, revision = snapshot.epoch, snapshot.revision
		netLine = `net: epoch {epoch}  {snapshot.state}`
	end)

	local frames, elapsed = 0, 0
	RunService.RenderStepped:Connect(function(dt)
		frames += 1
		elapsed += dt
		if elapsed >= REFRESH then
			text.Text = readout(testPlace, frames / elapsed)
			frames, elapsed = 0, 0
		end
	end)
end

return DebugOverlayController
