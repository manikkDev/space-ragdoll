--!strict
-- Mock state fixture (M01-A04), test places only: every player "pilots" a standing mech that does not
-- exist, so input can be sent and watched before mechs can move. M02 replaces it with the real spawner.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Packages.Knit)

local MockMechService = Knit.CreateService({ Name = "MockMechService" })

function MockMechService:KnitStart()
	if not workspace:FindFirstChild("TestFixture") then
		return
	end
	local InputService = Knit.GetService("InputService")

	local function join(player: Player)
		InputService:Begin(player)
		InputService:SetState(player, "STANDING")
	end
	Players.PlayerAdded:Connect(join)
	for _, player in Players:GetPlayers() do
		join(player)
	end

	-- the server's view, readable as player attributes while testing
	task.spawn(function()
		while true do
			task.wait(0.5)
			for _, player in Players:GetPlayers() do
				local accepted, rejected, lastAction = InputService:Stats(player)
				local parts: { string } = {}
				for why, amount in rejected do
					table.insert(parts, `{why}={amount}`)
				end
				table.sort(parts)
				player:SetAttribute("MockAccepted", accepted)
				player:SetAttribute("MockRejected", table.concat(parts, " "))
				player:SetAttribute("MockLastAction", lastAction)
			end
		end
	end)
end

return MockMechService
