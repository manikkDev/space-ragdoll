local Chassis = require("../src/shared/Definitions/Chassis")
local RigCheck = require("../src/shared/Core/RigCheck")
local RigV1 = require("../src/shared/Definitions/RigV1")

-- A snapshot of a template that follows the contract exactly.
local function good(): any
	local snapshot = {
		primaryPart = "Core",
		attributes = {
			RigVersion = 1,
			ContractVersion = "RigV1",
			ChassisId = "chassis.striker",
			AssetKey = "fixture.mech.primitive",
			Variant = "default",
		},
		folders = { Bodies = true, Visuals = true, Joints = true },
		bodies = {},
		visuals = {
			{
				name = "Cockpit",
				body = "Core",
				canCollide = false,
				massless = true,
				anchored = false,
			},
		},
		attachments = {},
		forbidden = {},
	}
	for name, def in RigV1.bodies do
		table.insert(snapshot.bodies, {
			name = name,
			size = { def.size[1], def.size[2], def.size[3] },
			position = { def.position[1], def.position[2], def.position[3] },
			tilt = 0,
			anchored = false,
			canCollide = true,
			massless = false,
			tagged = true,
		})
	end
	for name, def in RigV1.mounts do
		table.insert(snapshot.attachments, {
			name = name,
			body = def.body,
			position = { def.position[1], def.position[2], def.position[3] },
		})
	end
	return snapshot
end

local function find(list: { any }, name: string): any
	for _, item in list do
		if item.name == name then
			return item
		end
	end
	error(`no {name}`)
end

local function errorsAfter(change: (snapshot: any) -> ()): number
	local snapshot = good()
	change(snapshot)
	return #RigCheck.validate(snapshot, RigV1, Chassis)
end

return {
	["a template that follows the contract passes"] = function()
		local errors = RigCheck.validate(good(), RigV1, Chassis)
		assert(#errors == 0, table.concat(errors, "; "))
	end,
	["a missing, extra or repeated body is rejected"] = function()
		assert(errorsAfter(function(s)
			table.remove(s.bodies, 1)
		end) >= 1)
		assert(errorsAfter(function(s)
			table.insert(s.bodies, table.clone(find(s.bodies, "LFoot")))
		end) == 1)
		assert(errorsAfter(function(s)
			local extra = table.clone(find(s.bodies, "LFoot"))
			extra.name = "Tail"
			table.insert(s.bodies, extra)
		end) == 1)
	end,
	["a body with the wrong size, place, turn or physics flags is rejected"] = function()
		local changes: { (any) -> () } = {
			function(b)
				b.size[2] += 0.2
			end,
			function(b)
				b.position[1] += 0.2
			end,
			function(b)
				b.tilt = 5
			end,
			function(b)
				b.anchored = true
			end,
			function(b)
				b.canCollide = false
			end,
			function(b)
				b.massless = true
			end,
			function(b)
				b.tagged = false
			end,
		}
		for index, change in changes do
			assert(errorsAfter(function(s)
				change(find(s.bodies, "LShin"))
			end) == 1, `change {index} was accepted`)
		end
	end,
	["a colliding, heavy, anchored or unbound visual is rejected"] = function()
		for field, bad in { canCollide = true, massless = false, anchored = true, body = "Tail" } do
			assert(errorsAfter(function(s)
				s.visuals[1][field] = bad
			end) == 1, `{field} was accepted`)
		end
	end,
	["a mount that is missing, misplaced, on the wrong body or repeated is rejected"] = function()
		assert(errorsAfter(function(s)
			table.remove(s.attachments, 1)
		end) == 1)
		assert(errorsAfter(function(s)
			find(s.attachments, "PilotMount").position[2] += 0.3
		end) == 1)
		assert(errorsAfter(function(s)
			find(s.attachments, "WeaponPrimary").body = "LForearm"
		end) == 1)
		assert(errorsAfter(function(s)
			table.insert(s.attachments, table.clone(find(s.attachments, "AimPivot")))
		end) == 1)
	end,
	["wrong metadata, root, folders or stray constraints are rejected"] = function()
		local changes: { (any) -> () } = {
			function(s)
				s.primaryPart = "LFoot"
			end,
			function(s)
				s.attributes.ChassisId = "chassis.tank"
			end,
			function(s)
				s.attributes.ContractVersion = "RigV0"
			end,
			function(s)
				s.attributes.Variant = nil
			end,
			function(s)
				s.folders.Joints = false
			end,
			function(s)
				table.insert(s.forbidden, "HingeConstraint")
			end,
		}
		for index, change in changes do
			assert(errorsAfter(change) == 1, `change {index} was accepted`)
		end
	end,
	["joints sit on both bodies they connect and the size matches the plan"] = function()
		for name, joint in RigV1.joints do
			for _, bodyName in { joint.parent, joint.child } do
				local body = RigV1.bodies[bodyName]
				for axis = 1, 3 do
					-- 0.3 of slack: a shoulder or hip pivot may sit in the gap between two colliders.
					local reach = body.size[axis] / 2 + 0.3
					assert(
						math.abs(joint.pivot[axis] - body.position[axis]) <= reach,
						`{name} is off {bodyName}`
					)
				end
			end
		end
		local width, lowest = 0, math.huge
		for _, body in RigV1.bodies do
			width = math.max(width, 2 * (math.abs(body.position[1]) + body.size[1] / 2))
			lowest = math.min(lowest, body.position[2] - body.size[2] / 2)
		end
		assert(math.abs(width - 4.7) < 0.001, `width {width}`)
		assert(math.abs(lowest) < 0.001, `feet are at {lowest}, not on the ground`)
	end,
}
