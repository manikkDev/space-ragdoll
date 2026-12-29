--!strict
-- Rig factory (M02-A01): turns a RigV1 model in its rest pose into a jointed ragdoll. Joints start
-- unpowered; MechController powers them. Returns constraints by joint name.

local Shared = script.Parent.Parent
local RigPhysics = require(Shared.Config.RigPhysics)
local RigV1 = require(Shared.Definitions.RigV1)

local function vector(v: { number }): Vector3
	return Vector3.new(v[1], v[2], v[3])
end

local function kind(bodyName: string): string
	return bodyName == "Core" and bodyName or string.sub(bodyName, 2)
end

local function installJoints(model: Model): { [string]: Constraint }
	local bodies = model:FindFirstChild("Bodies") :: Folder
	local folder = model:FindFirstChild("Joints") :: Folder
	assert(#folder:GetChildren() == 0, "rig already has joints")
	local core = bodies:FindFirstChild("Core") :: BasePart

	for _, part in bodies:GetChildren() do
		assert(part:IsA("BasePart"), "Bodies holds only parts")
		local foot = kind(part.Name) == "Foot"
		part.CustomPhysicalProperties = PhysicalProperties.new(
			(RigPhysics.density :: { [string]: number })[kind(part.Name)],
			if foot then RigPhysics.footFriction else RigPhysics.friction,
			0, -- no bounce
			if foot then 10 else 1,
			1
		)
	end

	local function noCollide(a: BasePart, b: BasePart)
		local constraint = Instance.new("NoCollisionConstraint")
		constraint.Name = `{a.Name}-{b.Name}`
		constraint.Part0 = a
		constraint.Part1 = b
		constraint.Parent = folder
	end

	local joints: { [string]: Constraint } = {}
	for name, def in RigV1.joints do
		local parent = bodies:FindFirstChild(def.parent) :: BasePart
		local child = bodies:FindFirstChild(def.child) :: BasePart
		-- in the rig's rest frame every body is aligned with Core, so local axes are rig axes
		local axis = vector(def.axis)
		local second = if axis.X == 0 then Vector3.xAxis else Vector3.yAxis
		local offset: Vector3 = vector(def.pivot) - vector(RigV1.bodies.Core.position)
		local pivot: Vector3 = core.CFrame:PointToWorldSpace(offset)
		local x: Vector3 = core.CFrame:VectorToWorldSpace(axis)
		local y: Vector3 = core.CFrame:VectorToWorldSpace(second)
		local world = CFrame.fromMatrix(pivot, x, y)

		local a0 = Instance.new("Attachment")
		a0.Name = name .. "0"
		a0.CFrame = parent.CFrame:ToObjectSpace(world)
		a0.Parent = parent
		local a1 = Instance.new("Attachment")
		a1.Name = name .. "1"
		a1.CFrame = child.CFrame:ToObjectSpace(world)
		a1.Parent = child

		local joint: Constraint
		if def.kind == "Hinge" then
			local hinge = Instance.new("HingeConstraint")
			hinge.LimitsEnabled = true
			hinge.LowerAngle = def.lower
			hinge.UpperAngle = def.upper
			joint = hinge
		else
			local socket = Instance.new("BallSocketConstraint")
			socket.LimitsEnabled = true
			socket.UpperAngle = def.swing :: number
			socket.TwistLimitsEnabled = true
			socket.TwistLowerAngle = def.lower
			socket.TwistUpperAngle = def.upper
			socket.MaxFrictionTorque = RigPhysics.jointFriction
			joint = socket
		end
		joint.Name = name
		joint.Attachment0 = a0
		joint.Attachment1 = a1
		joint.Parent = folder
		joints[name] = joint
	end

	-- A limb never collides with itself or the torso. Left and right still collide, and other mechs do.
	for _, side in { "L", "R" } do
		for _, chain in { { "UpperArm", "Forearm" }, { "Thigh", "Shin", "Foot" } } do
			local parts: { BasePart } = { core }
			for _, bodyName in chain do
				table.insert(parts, bodies:FindFirstChild(side .. bodyName) :: BasePart)
			end
			for i = 1, #parts do
				for j = i + 1, #parts do
					noCollide(parts[i], parts[j])
				end
			end
		end
	end
	return joints
end

return installJoints
