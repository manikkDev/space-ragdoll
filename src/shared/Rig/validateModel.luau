--!strict
-- Reads a mech template Model and checks it. From Studio's command bar:
--   print(require(game.ReplicatedStorage.Shared.Rig.validateModel)(game.Selection:Get()[1]))

local CollectionService = game:GetService("CollectionService")

local Shared = script.Parent.Parent
local Chassis = require(Shared.Definitions.Chassis)
local RigCheck = require(Shared.Core.RigCheck)
local RigV1 = require(Shared.Definitions.RigV1)

local function xyz(v: Vector3): { number }
	return { v.X, v.Y, v.Z }
end

local function validateModel(model: Model): { string }
	local bodiesFolder = model:FindFirstChild("Bodies")
	local visualsFolder = model:FindFirstChild("Visuals")
	local core = bodiesFolder and bodiesFolder:FindFirstChild("Core")
	if not (core and core:IsA("BasePart")) then
		return { "Bodies.Core is missing" }
	end
	-- The rig frame: Core's frame, moved so that Core sits at its contract position.
	local rest = RigV1.bodies.Core.position
	local frame = core.CFrame * CFrame.new(-rest[1], -rest[2], -rest[3])

	local bodies, visuals, attachments, forbidden = {}, {}, {}, {}
	for _, item in model:GetDescendants() do
		if item:IsA("LuaSourceContainer") or item:IsA("Constraint") or item:IsA("Motor6D") then
			table.insert(forbidden, `{item.ClassName} {item.Name}`)
		elseif item:IsA("Attachment") then
			local parent = item.Parent
			if parent and parent:IsA("BasePart") then
				table.insert(attachments, {
					name = item.Name,
					body = parent.Name,
					position = xyz(frame:PointToObjectSpace(item.WorldPosition)),
				})
			end
		elseif item:IsA("BasePart") then
			if item.Parent == bodiesFolder then
				local relative = frame:ToObjectSpace(item.CFrame)
				local _, angle = relative:ToAxisAngle()
				table.insert(bodies, {
					name = item.Name,
					size = xyz(item.Size),
					position = xyz(relative.Position),
					tilt = math.deg(angle),
					anchored = item.Anchored,
					canCollide = item.CanCollide,
					massless = item.Massless,
					tagged = CollectionService:HasTag(item, RigV1.colliderTag),
				})
			elseif visualsFolder and item:IsDescendantOf(visualsFolder) then
				table.insert(visuals, {
					name = item.Name,
					body = item:GetAttribute("Body"),
					anchored = item.Anchored,
					canCollide = item.CanCollide,
					massless = item.Massless,
				})
			else
				table.insert(forbidden, `part {item.Name} outside Bodies and Visuals`)
			end
		end
	end

	return RigCheck.validate({
		primaryPart = model.PrimaryPart and model.PrimaryPart.Name,
		attributes = model:GetAttributes(),
		folders = {
			Bodies = bodiesFolder ~= nil,
			Visuals = visualsFolder ~= nil,
			Joints = model:FindFirstChild("Joints") ~= nil,
		},
		bodies = bodies,
		visuals = visuals,
		attachments = attachments,
		forbidden = forbidden,
	}, RigV1, Chassis)
end

return validateModel
