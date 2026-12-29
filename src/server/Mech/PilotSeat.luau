--!strict
-- Puts a player's avatar inside a mech: hidden, weightless and untouchable, so it cannot change how the
-- mech moves or be hit on its own. Returns the release function; releasing twice is harmless.

local PhysicsService = game:GetService("PhysicsService")

local GROUP = "Pilot"
PhysicsService:RegisterCollisionGroup(GROUP)
for _, other in PhysicsService:GetRegisteredCollisionGroups() do
	PhysicsService:CollisionGroupSetCollidable(GROUP, other.name, false)
end

local function tame(instance: Instance)
	if instance:IsA("BasePart") then
		-- the group holds even when the Humanoid switches CanCollide back on
		instance.CollisionGroup = GROUP
		instance.CanCollide = false
		instance.CanTouch = false
		instance.CanQuery = false
		instance.Massless = true
		instance.Transparency = 1
	elseif instance:IsA("Decal") then
		instance.Transparency = 1
	elseif instance:IsA("ParticleEmitter") or instance:IsA("Trail") or instance:IsA("Beam") then
		instance.Enabled = false
	end
end

local function seat(mech: Model, character: Model): () -> ()
	local core = (mech :: any).Bodies.Core :: BasePart
	local mount = core:FindFirstChild("PilotMount") :: Attachment
	local humanoid = character:WaitForChild("Humanoid") :: Humanoid
	local root = character:WaitForChild("HumanoidRootPart") :: BasePart

	for _, descendant in character:GetDescendants() do
		tame(descendant)
	end
	-- accessories and clothing meshes can arrive after the character does
	local added = character.DescendantAdded:Connect(tame)

	humanoid.PlatformStand = true
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None

	root.CFrame = mount.WorldCFrame
	local weld = Instance.new("WeldConstraint")
	weld.Name = "PilotWeld"
	weld.Part0 = core
	weld.Part1 = root
	weld.Parent = core
	-- the joined assembly is the mech's: the server keeps simulating it
	core.RootPriority = 10
	core:SetNetworkOwner(nil)

	local released = false
	return function()
		if released then
			return
		end
		released = true
		added:Disconnect()
		weld:Destroy()
	end
end

return seat
