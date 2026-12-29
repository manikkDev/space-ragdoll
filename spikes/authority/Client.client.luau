--!nonstrict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local rollbacks, samples = 0, {}

RunService.Rollback:Connect(function()
	rollbacks += 1
	workspace:SetAttribute("Rollbacks", rollbacks)
end)

require(ReplicatedStorage.Sim).start()

local mech = workspace:WaitForChild("Mech_" .. player.UserId)
local core = mech:WaitForChild("Bodies"):WaitForChild("Core")
RunService:SetPredictionMode(mech, Enum.PredictionMode.On)
RunService:SetPredictionMode(core, Enum.PredictionMode.On)

-- same probe as the server-owned baseline: key down to 0.15 studs of horizontal movement
UserInputService.InputBegan:Connect(function(input)
	if input.KeyCode ~= Enum.KeyCode.W and input.KeyCode ~= Enum.KeyCode.S then
		return
	end
	local from, start = core.Position, os.clock()
	task.spawn(function()
		repeat
			RunService.RenderStepped:Wait()
		until ((core.Position - from) * Vector3.new(1, 0, 1)).Magnitude > 0.15 or os.clock() - start > 3
		table.insert(samples, math.floor((os.clock() - start) * 1000))
		workspace:SetAttribute("Lat", table.concat(samples, ","))
	end)
end)
