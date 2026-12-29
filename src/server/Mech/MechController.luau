--!strict
-- Drives one jointed mech with forces and motors, never by placing parts. MechService calls Step once
-- per physics step.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Balance = require(Shared.Core.Balance)
local Gait = require(Shared.Core.Gait)
local Motion = require(Shared.Core.Motion)
local Tuning = require(Shared.Config.Tuning)
local installJoints = require(Shared.Rig.installJoints)

export type Intent = {
	moveX: number,
	moveZ: number,
	aimYaw: number,
	aimPitch: number,
	aim: boolean,
	brace: boolean,
	recover: boolean?, -- the pilot asked to get up
}

type Swivel = { align: AlignOrientation, target: Attachment, base: CFrame }

export type Controller = {
	model: Model,
	core: BasePart,
	parts: { BasePart },
	mass: number,
	support: VectorForce,
	upright: AlignOrientation,
	swivels: { [string]: Swivel },
	hinges: { [string]: HingeConstraint },
	params: RaycastParams,
	speed: number,
	sturdiness: number,
	balance: Balance.Record,
	lastVelocity: Vector3,
	drive: Vector3,
	impact: number,
	recoverFrom: number,
	headroom: RaycastParams,
	yaw: number,
	ground: number,
	grounded: boolean, -- found walkable ground this step
	phase: number,
	Step: (self: Controller, intent: Intent, dt: number) -> (),
	Destroy: (self: Controller) -> (),
}

local MechController = {}
MechController.__index = MechController

-- the mech faces -Z at yaw 0, like CFrame.Angles(0, yaw, 0)
local function yawOf(cframe: CFrame): number
	local look = cframe.LookVector
	if math.abs(look.X) < 1e-4 and math.abs(look.Z) < 1e-4 then
		return 0
	end
	return math.atan2(-look.X, -look.Z)
end

function MechController.new(
	model: Model,
	ignore: { Instance },
	speed: number,
	sturdiness: number
): Controller
	local joints = installJoints(model)
	local bodies = model:FindFirstChild("Bodies") :: Folder
	local core = bodies:FindFirstChild("Core") :: BasePart

	local parts: { BasePart } = {}
	local mass = 0
	for _, part in bodies:GetChildren() do
		table.insert(parts, part :: BasePart)
		mass += (part :: BasePart).Mass
	end

	local anchor = Instance.new("Attachment")
	anchor.Name = "Controller"
	anchor.Parent = core

	local support = Instance.new("VectorForce")
	support.Name = "Support"
	support.Attachment0 = anchor
	support.RelativeTo = Enum.ActuatorRelativeTo.World
	support.ApplyAtCenterOfMass = true
	support.Force = Vector3.zero
	support.Parent = core

	local upright = Instance.new("AlignOrientation")
	upright.Name = "Upright"
	upright.Mode = Enum.OrientationAlignmentMode.OneAttachment
	upright.Attachment0 = anchor
	upright.MaxTorque = Tuning.uprightTorque
	upright.Responsiveness = Tuning.uprightResponsiveness
	upright.MaxAngularVelocity = Tuning.uprightMaxSpeed
	upright.CFrame = core.CFrame.Rotation
	upright.Parent = core

	local swivels: { [string]: Swivel } = {}
	local hinges: { [string]: HingeConstraint } = {}
	for name, constraint in joints do
		local arm = string.find(name, "Shoulder") ~= nil or string.find(name, "Elbow") ~= nil
		local torque = if arm then Tuning.armTorque else Tuning.legTorque
		if constraint:IsA("HingeConstraint") then
			constraint.ActuatorType = Enum.ActuatorType.Servo
			constraint.AngularSpeed = Tuning.servoSpeed
			constraint.ServoMaxTorque = torque
			constraint.TargetAngle = if string.find(name, "Elbow") then Tuning.restElbow else 0
			hinges[name] = constraint
		else
			local parentAttachment = constraint.Attachment0 :: Attachment
			local target = Instance.new("Attachment")
			target.Name = name .. "Target"
			target.CFrame = parentAttachment.CFrame
			target.Parent = parentAttachment.Parent

			local align = Instance.new("AlignOrientation")
			align.Name = name .. "Motor"
			align.Mode = Enum.OrientationAlignmentMode.TwoAttachment
			align.Attachment0 = constraint.Attachment1
			align.Attachment1 = target
			align.MaxTorque = torque
			align.Responsiveness = Tuning.jointResponsiveness
			align.Parent = constraint.Parent
			swivels[name] = { align = align, target = target, base = parentAttachment.CFrame }
		end
	end

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = ignore
	params.RespectCanCollide = true

	local headroom = RaycastParams.new()
	headroom.FilterType = Enum.RaycastFilterType.Exclude
	headroom.FilterDescendantsInstances = { model }
	headroom.RespectCanCollide = true

	local self = setmetatable({
		model = model,
		core = core,
		parts = parts,
		mass = mass,
		support = support,
		upright = upright,
		swivels = swivels,
		hinges = hinges,
		params = params,
		speed = speed,
		sturdiness = sturdiness,
		balance = Balance.new(),
		lastVelocity = Vector3.zero,
		drive = Vector3.zero,
		impact = 0,
		recoverFrom = Tuning.rideHeight,
		grounded = false,
		headroom = headroom,
		phase = 0,
		yaw = yawOf(core.CFrame),
		ground = core.Position.Y - Tuning.rideHeight,
	}, MechController)
	return (self :: any) :: Controller
end

--- Highest walkable ground under Core that the mech can stand on, or nil when there is none in reach.
local function findGround(self: Controller, heading: Vector3): number?
	local position = self.core.Position
	local depth = Tuning.rideHeight + Tuning.reach
	local best: number? = nil
	local speed = (self.core.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude
	-- under the centre and ahead of where the pilot is steering (not where the mech is going, so a mech
	-- stopped by a step still sees it), further the faster it goes
	local lead = 1.5 + speed * 0.12
	local under: number? = nil
	for index, offset in { Vector3.zero, heading * lead * 0.5, heading * lead } do
		local hit = workspace:Raycast(position + offset, Vector3.new(0, -depth, 0), self.params)
		if hit and hit.Normal.Y >= math.cos(math.rad(Tuning.maxSlope)) then
			local height = hit.Position.Y
			if height <= self.ground + Tuning.stepUp and (not best or height > best) then
				best = height
			end
			if index == 1 then
				under = height
			end
		end
	end
	-- a step ahead: ride a little high so the feet clear its edge
	if best and under and best > under + 0.1 then
		best += Tuning.stepClearance
	end
	return best
end

-- pitch and roll are in the parent's frame, which matches the rig frame at rest
local function aim(swivel: Swivel, pitch: number, roll: number)
	swivel.target.CFrame = CFrame.new(swivel.base.Position)
		* CFrame.Angles(math.rad(pitch), 0, math.rad(roll))
		* swivel.base.Rotation
end

--- Sends every motor to its place in the walk.
local function pose(self: Controller, turnRate: number, dt: number)
	local velocity = self.core.AssemblyLinearVelocity * Vector3.new(1, 0, 1)
	local speed = velocity.Magnitude
	-- turning on the spot steps too
	local pace = math.max(speed, math.abs(turnRate) * 2)
	local direction = if speed > 1 then velocity / speed else Vector3.zero
	local yaw = CFrame.Angles(0, self.yaw, 0)
	local forward, right = direction:Dot(yaw.LookVector), direction:Dot(yaw.RightVector)
	self.phase = Gait.advance(self.phase, pace, dt)

	for _, side in { "L", "R" } do
		local leg = Gait.pose(self.phase, pace, forward, right, side, Tuning.restElbow)
		self.hinges[side .. "Knee"].TargetAngle = leg.knee
		self.hinges[side .. "Ankle"].TargetAngle = leg.ankle
		self.hinges[side .. "Elbow"].TargetAngle = leg.elbow
		aim(self.swivels[side .. "Hip"], leg.pitch, leg.roll)
		aim(self.swivels[side .. "Shoulder"], leg.shoulder, 0)
	end
end

--- Stiffens or loosens every joint motor.
local function strength(self: Controller, scale: number)
	for name, hinge in self.hinges do
		local arm = string.find(name, "Elbow") ~= nil
		hinge.ServoMaxTorque = (if arm then Tuning.armTorque else Tuning.legTorque) * scale
	end
	for name, swivel in self.swivels do
		local arm = string.find(name, "Shoulder") ~= nil
		swivel.align.MaxTorque = (if arm then Tuning.armTorque else Tuning.legTorque) * scale
	end
end

--- What the balance rules get to see this step.
local function sense(self: Controller, intent: Intent, ground: number?, dt: number): Balance.Sense
	local core = self.core
	local velocity = core.AssemblyLinearVelocity
	local flat = Vector3.new(1, 0, 1)
	-- anything our own drive did not do is an impact
	local impact = ((velocity - self.lastVelocity) * flat - self.drive * dt).Magnitude
	self.lastVelocity = velocity
	self.impact = impact

	local below = workspace:Raycast(core.Position, Vector3.new(0, -12, 0), self.params)
	local above = workspace:Raycast(core.Position, Vector3.new(0, 4.5, 0), self.headroom)
	local supported = ground ~= nil
		or (below ~= nil and core.Position.Y - below.Position.Y < Tuning.rideHeight + Tuning.reach)
	return {
		tilt = math.deg(math.acos(math.clamp(core.CFrame.UpVector.Y, -1, 1))),
		supported = supported,
		height = if below then core.Position.Y - below.Position.Y else 100,
		impact = impact,
		brace = intent.brace,
		wantRecover = intent.recover == true,
		clear = above == nil,
	}
end

local function hold(self: Controller, ground: number, height: number, ax: number, az: number)
	local force = Motion.support(
		self.mass,
		workspace.Gravity,
		ground + height - self.core.Position.Y,
		self.core.AssemblyLinearVelocity.Y,
		Tuning.stiffness,
		Tuning.damping,
		Tuning.maxSupport
	)
	self.support.Force = Vector3.new(self.mass * ax, force, self.mass * az)
end

function MechController.Step(self: Controller, intent: Intent, dt: number)
	local core = self.core
	local yaw = Motion.turn(self.yaw, intent.aimYaw, math.rad(Tuning.turnRate) * dt)
	local turnRate = ((yaw - self.yaw + math.pi) % (2 * math.pi) - math.pi) / dt

	local steering = Vector3.new(intent.moveX, 0, intent.moveZ)
	local heading = if steering.Magnitude > 0.1 then steering.Unit else Vector3.zero
	local ground = findGround(self, heading)
	self.grounded = ground ~= nil

	local balance = self.balance
	local before = balance.state
	Balance.step(balance, sense(self, intent, ground, dt), self.sturdiness, dt)
	local state = balance.state
	if state ~= before then
		if state == "FALLEN" then
			strength(self, Tuning.fallenStrength)
		elseif state == "RECOVERING" then
			strength(self, 1)
			self.recoverFrom = if ground then core.Position.Y - ground else 1.5
			self.yaw = yawOf(core.CFrame) -- get up facing the way it lies
		elseif before == "RECOVERING" then
			self.upright.Responsiveness = Tuning.uprightResponsiveness
		end
	end

	self.drive = Vector3.zero
	if state == "FALLEN" or state == "DISABLED" then
		self.upright.Enabled = false
		self.support.Force = Vector3.zero
		return
	end

	self.upright.Enabled = true
	if state == "RECOVERING" then
		-- torque and height ramp in, so it pushes itself up instead of snapping upright
		local k = math.clamp(balance.time / Balance.tuning.recoverMin, 0, 1)
		self.upright.MaxTorque = Tuning.uprightTorque * k
		self.upright.Responsiveness = Tuning.recoverResponsiveness
		self.upright.CFrame = CFrame.Angles(0, self.yaw, 0)
		if ground then
			self.ground = ground
			local velocity = core.AssemblyLinearVelocity
			local ax, az = Motion.drive(
				0,
				0,
				velocity.X,
				velocity.Z,
				Tuning.driveGain,
				Tuning.acceleration,
				Tuning.braking
			)
			self.drive = Vector3.new(ax, 0, az)
			hold(
				self,
				ground,
				self.recoverFrom + (Tuning.rideHeight - self.recoverFrom) * k,
				ax,
				az
			)
		else
			self.support.Force = Vector3.zero
		end
		pose(self, 0, dt)
		return
	end

	self.yaw = yaw
	self.upright.CFrame = CFrame.Angles(0, yaw, 0)
	-- a shaken mech has less torque to resist with
	local steadiness = 0.35 + 0.65 * balance.stability / Balance.tuning.stabilityMax
	self.upright.MaxTorque = Tuning.uprightTorque
		* steadiness
		* (if intent.brace then Tuning.braceUpright else 1)

	if ground then
		self.ground = ground
		local velocity = core.AssemblyLinearVelocity
		local walking = (velocity * Vector3.new(1, 0, 1)).Magnitude
		local height = Tuning.rideHeight + Tuning.walkClearance * math.clamp(walking / 6, 0, 1)
		local speed = self.speed * (if state == "UNBALANCED" then Tuning.unbalancedSpeed else 1)
		if state == "DEPLOYING" then
			speed = 0
		end
		local wantX, wantZ = Motion.desired(
			intent.moveX,
			intent.moveZ,
			self.yaw,
			speed,
			Tuning.backSpeed,
			Tuning.strafeSpeed
		)
		local brake = Tuning.braking * (if intent.brace then Tuning.braceBraking else 1)
		local ax, az = Motion.drive(
			wantX,
			wantZ,
			velocity.X,
			velocity.Z,
			Tuning.driveGain,
			Tuning.acceleration,
			brake
		)
		self.drive = Vector3.new(ax, 0, az)
		hold(self, ground, height, ax, az)
	else
		-- airborne: no support, so the mech falls like anything else
		self.support.Force = Vector3.zero
		self.ground = core.Position.Y - Tuning.rideHeight - Tuning.reach
	end

	pose(self, turnRate, dt)
end

function MechController.Destroy(self: Controller)
	self.model:Destroy()
end

return MechController
