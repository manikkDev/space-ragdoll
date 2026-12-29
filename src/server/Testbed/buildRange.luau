--!strict
-- Physics test range (M01-A03), for test places only. Sizes come from master plan 6.2 and bracket each
-- limit, so a controller can be seen passing below it and failing above it. Spawn is at the origin and
-- the preview mech at z = -20. Floor top is y = 0 and spans 64 studs each way.

local CollectionService = game:GetService("CollectionService")

local RAMP_ANGLES = { 10, 16, 22, 30 } -- degrees; 22 is the steepest walkable target
local RAMP_LENGTH = 24
local STEP_HEIGHTS = { 0.45, 0.55, 0.7, 1 }
local DOOR = { width = 7, height = 11 }
local CORRIDOR_WIDTHS = { 12, 16 }
local OVERHEAD = 12
local TARGET_DISTANCES = { 20, 40, 60 }

local STRUCTURE = Color3.fromRGB(105, 115, 130)
local ACCENT = Color3.fromRGB(255, 170, 40)

local function block(parent: Instance, name: string, size: Vector3, cframe: CFrame): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = cframe
	part.Anchored = true
	part.Color = STRUCTURE
	part.TopSurface = Enum.SurfaceType.Smooth
	part.Parent = parent
	return part
end

local function label(part: BasePart, text: string)
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(120, 24)
	gui.StudsOffsetWorldSpace = Vector3.new(0, part.Size.Y / 2 + 2, 0)
	gui.MaxDistance = 90
	local textLabel = Instance.new("TextLabel")
	textLabel.Size = UDim2.fromScale(1, 1)
	textLabel.BackgroundTransparency = 1
	textLabel.TextColor3 = Color3.new(1, 1, 1)
	textLabel.TextStrokeTransparency = 0
	textLabel.TextScaled = true
	textLabel.Text = text
	textLabel.Parent = gui
	gui.Parent = part
end

local function buildRange(parent: Instance): Folder
	local range = Instance.new("Folder")
	range.Name = "Range"

	-- Ramps rise toward +X from x = 20, each with a landing on top.
	for index, angle in RAMP_ANGLES do
		local z = -56 + index * 14
		local rise = RAMP_LENGTH * math.sin(math.rad(angle))
		local run = RAMP_LENGTH * math.cos(math.rad(angle))
		local ramp = block(
			range,
			`Ramp{angle}`,
			Vector3.new(RAMP_LENGTH, 1, 10),
			CFrame.new(20, 0, z)
				* CFrame.Angles(0, 0, math.rad(angle))
				* CFrame.new(RAMP_LENGTH / 2, -0.5, 0)
		)
		label(ramp, `{angle} deg`)
		block(range, `Landing{angle}`, Vector3.new(8, 1, 10), CFrame.new(24 + run, rise - 0.5, z))
	end

	-- Three-step stairs going toward -X from x = -20.
	for index, height in STEP_HEIGHTS do
		local z = -56 + index * 14
		for step = 1, 3 do
			local part = block(
				range,
				`Step{index}_{step}`,
				Vector3.new(4, height * step, 10),
				CFrame.new(-22 - (step - 1) * 4, height * step / 2, z)
			)
			if step == 3 then
				label(part, `step {height}`)
			end
		end
	end

	-- Doorway with the minimum clear size, north of the preview mech.
	for _, x in { -(DOOR.width / 2 + 1), DOOR.width / 2 + 1 } do
		block(
			range,
			"DoorPost",
			Vector3.new(2, DOOR.height, 2),
			CFrame.new(x, DOOR.height / 2, -52)
		)
	end
	local lintel = block(
		range,
		"DoorLintel",
		Vector3.new(DOOR.width + 4, 2, 2),
		CFrame.new(0, DOOR.height + 1, -52)
	)
	label(lintel, `door {DOOR.width} x {DOOR.height}`)

	-- Low beam: the lowest safe overhead.
	local beam = block(range, "Overhead", Vector3.new(14, 1, 2), CFrame.new(0, OVERHEAD + 0.5, -36))
	label(beam, `overhead {OVERHEAD}`)
	for _, x in { -7.5, 7.5 } do
		block(
			range,
			"OverheadPost",
			Vector3.new(1, OVERHEAD + 1, 2),
			CFrame.new(x, (OVERHEAD + 1) / 2, -36)
		)
	end

	-- Corridors south of spawn, running along Z.
	local left = -6
	for _, width in CORRIDOR_WIDTHS do
		for _, x in { left - 0.5, left + width + 0.5 } do
			local wall =
				block(range, `Corridor{width}Wall`, Vector3.new(1, 8, 28), CFrame.new(x, 4, 42))
			if x > left then
				label(wall, `corridor {width}`)
			end
		end
		left += width + 4
	end

	-- Static targets at known distances from spawn.
	for _, distance in TARGET_DISTANCES do
		local target =
			block(range, `Target{distance}`, Vector3.new(3, 6, 1), CFrame.new(-36, 3, distance))
		target.Color = ACCENT
		CollectionService:AddTag(target, "TestTarget")
		label(target, `{distance} studs`)
	end

	-- Loose crates to bump into.
	for index = 1, 3 do
		local crate =
			block(range, `Crate{index}`, Vector3.new(3, 3, 3), CFrame.new(-10 - index * 4, 1.5, 16))
		crate.Color = ACCENT
		crate.Anchored = false
	end

	range.Parent = parent
	return range
end

return buildRange
