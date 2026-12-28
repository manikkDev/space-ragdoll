--!strict
-- The primitive fixture (fixture.mech.primitive): plain blocks that follow RigV1 exactly. No joints yet:
-- the rig factory adds them in M02-A01.

local CollectionService = game:GetService("CollectionService")

local Shared = script.Parent.Parent
local Ids = require(Shared.Definitions.Ids)
local RigV1 = require(Shared.Definitions.RigV1)

local function vector(v: { number }): Vector3
	return Vector3.new(v[1], v[2], v[3])
end

local function block(name: string, size: Vector3, position: Vector3, parent: Instance): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Position = position
	part.Color = Color3.fromRGB(120, 130, 145)
	part.Material = Enum.Material.SmoothPlastic
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = parent
	return part
end

--- `ground` is where the point between the feet goes. The mech faces -Z.
local function buildPrimitive(ground: Vector3): Model
	local model = Instance.new("Model")
	model.Name = "PrimitiveMech"
	model:SetAttribute("RigVersion", RigV1.version)
	model:SetAttribute("ContractVersion", RigV1.contract)
	model:SetAttribute("ChassisId", Ids.Chassis.Striker)
	model:SetAttribute("AssetKey", "fixture.mech.primitive")
	model:SetAttribute("Variant", "default")

	local folders: { [string]: Folder } = {}
	for _, name in { "Bodies", "Visuals", "Joints" } do
		local folder = Instance.new("Folder")
		folder.Name = name
		folder.Parent = model
		folders[name] = folder
	end

	local parts: { [string]: Part } = {}
	for name, def in RigV1.bodies do
		local part = block(name, vector(def.size), ground + vector(def.position), folders.Bodies)
		CollectionService:AddTag(part, RigV1.colliderTag)
		parts[name] = part
	end
	model.PrimaryPart = parts.Core

	for name, def in RigV1.mounts do
		local attachment = Instance.new("Attachment")
		attachment.Name = name
		attachment.Position = vector(def.position) - vector(RigV1.bodies[def.body].position)
		attachment.Parent = parts[def.body]
	end

	-- Cockpit shell on top of Core: it brings the height to 8 and shows which way is forward.
	local cockpit = block(
		"Cockpit",
		Vector3.new(1.6, 2.1, 1.4),
		ground + Vector3.new(0, 6.95, 0),
		folders.Visuals
	)
	local visor = block(
		"Visor",
		Vector3.new(1.2, 0.4, 0.1),
		ground + Vector3.new(0, 7.3, -0.75),
		folders.Visuals
	)
	visor.Color = Color3.fromRGB(255, 170, 40)
	for _, visual in { cockpit, visor } do
		visual:SetAttribute("Body", "Core")
		visual.CanCollide = false
		visual.CanTouch = false
		visual.CanQuery = false
		visual.Massless = true
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = parts.Core
		weld.Part1 = visual
		weld.Parent = visual
	end

	return model
end

return buildPrimitive
