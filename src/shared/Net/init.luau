--!strict
-- The one place remotes are declared (docs/contracts/networking.md). The server creates them on first
-- require; a client waits for them and errors after a timeout instead of hanging.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local FOLDER = "NetV1"
local TIMEOUT = 10

local folder: Instance
if RunService:IsServer() then
	folder = Instance.new("Folder")
	folder.Name = FOLDER
	folder.Parent = ReplicatedStorage
else
	folder = assert(
		ReplicatedStorage:WaitForChild(FOLDER, TIMEOUT),
		"no NetV1 folder: did the server start?"
	)
end

local function remote(name: string, className: string): Instance
	if RunService:IsServer() then
		local made = Instance.new(className)
		made.Name = name
		made.Parent = folder
		return made
	end
	return assert(folder:WaitForChild(name, TIMEOUT), `missing remote {name}`)
end

return table.freeze({
	-- client to server, latest state only, may be lost
	InputIntent = remote("InputIntent", "UnreliableRemoteEvent") :: UnreliableRemoteEvent,
	-- client to server, one per button press
	ActionRequest = remote("ActionRequest", "RemoteEvent") :: RemoteEvent,
	-- server to client
	StateSnapshot = remote("StateSnapshot", "RemoteEvent") :: RemoteEvent,
})
