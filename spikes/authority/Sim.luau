--!nonstrict
-- M03-A01 spike, not game code: a cut-down mech step run by BindToSimulation on server and client, to see
-- whether Server Authority can predict a jointed mech. No balance state, gates or cleanup.

local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Tuning = require(Shared.Config.Tuning)
local Gait = require(Shared.Core.Gait)
local Motion = require(Shared.Core.Motion)

local Sim = {}
local MASS = 19.7

local function step(dt)
	for _, player in Players:GetPlayers() do
		local mech = workspace:FindFirstChild("Mech_" .. player.UserId)
		local context = player:FindFirstChild("Pilot")
		local bodies = mech and mech:FindFirstChild("Bodies")
		local core = bodies and bodies:FindFirstChild("Core")
		if not (context and core) then
			continue
		end
		if RunService:IsClient() and RunService:GetPredictionStatus(core) == Enum.PredictionStatus.None then
			continue
		end
		-- switches for isolating what mispredicts
		local off = workspace:GetAttribute("Off") or ""
		if string.find(off, "all") then
			continue
		end
		local move = context.Move:GetState()
		local velocity = core.AssemblyLinearVelocity
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { mech, player.Character }
		params.RespectCanCollide = true
		local hit = workspace:Raycast(core.Position, Vector3.new(0, -7, 0), params)
		local support = core:FindFirstChild("Support")
		if not (hit and support) then
			continue
		end
		local speed = (velocity * Vector3.new(1, 0, 1)).Magnitude
		local ax, az = Motion.drive(
			move.X * 19,
			-move.Y * 19,
			velocity.X,
			velocity.Z,
			Tuning.driveGain,
			Tuning.acceleration,
			Tuning.braking
		)
		local height = Tuning.rideHeight + Tuning.walkClearance * math.clamp(speed / 6, 0, 1)
		local lift = Motion.support(
			MASS,
			workspace.Gravity,
			hit.Position.Y + height - core.Position.Y,
			velocity.Y,
			Tuning.stiffness,
			Tuning.damping,
			Tuning.maxSupport
		)
		if not string.find(off, "force") then
			support.Force = Vector3.new(MASS * ax, lift, MASS * az)
		end

		local phase = Gait.advance(core:GetAttribute("Phase") or 0, speed, dt)
		if not string.find(off, "attr") then
			core:SetAttribute("Phase", phase)
		end
		if string.find(off, "gait") then
			continue
		end
		for _, side in { "L", "R" } do
			local leg = Gait.pose(phase, speed, -move.Y, move.X, side, Tuning.restElbow)
			local joints = mech.Joints
			for _, hinge in joints:GetDescendants() do
				if hinge:IsA("HingeConstraint") then
					if hinge.Name == side .. "Knee" then
						hinge.TargetAngle = leg.knee
					elseif hinge.Name == side .. "Ankle" then
						hinge.TargetAngle = leg.ankle
					end
				end
			end
		end
	end
end

function Sim.start()
	RunService:BindToSimulation(step)
end

return Sim
