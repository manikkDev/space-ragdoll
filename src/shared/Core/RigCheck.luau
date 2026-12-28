--!strict
-- Checks a plain-table snapshot of a mech template against the rig contract. Pure.

local RigCheck = {}

local function near(a: { number }, b: { number }, tolerance: number): boolean
	for axis = 1, 3 do
		-- written so that nan fails
		if not (math.abs(a[axis] - b[axis]) <= tolerance) then
			return false
		end
	end
	return true
end

--- Returns every problem found; an empty list means the template follows the contract.
function RigCheck.validate(snapshot: any, rig: any, chassis: any): { string }
	local errors = {}
	local function fail(message: string)
		table.insert(errors, message)
	end

	if snapshot.primaryPart ~= "Core" then
		fail("PrimaryPart must be Core")
	end
	for _, folder in { "Bodies", "Visuals", "Joints" } do
		if not snapshot.folders[folder] then
			fail(`missing folder {folder}`)
		end
	end
	local attributes = snapshot.attributes
	if attributes.RigVersion ~= rig.version or attributes.ContractVersion ~= rig.contract then
		fail(`RigVersion/ContractVersion must be {rig.version}/{rig.contract}`)
	end
	if not chassis[attributes.ChassisId] then
		fail(`unknown ChassisId {attributes.ChassisId}`)
	end
	for _, name in { "AssetKey", "Variant" } do
		if type(attributes[name]) ~= "string" or attributes[name] == "" then
			fail(`attribute {name} is missing`)
		end
	end

	local seen: { [string]: boolean } = {}
	for _, body in snapshot.bodies do
		local def = rig.bodies[body.name]
		if not def then
			fail(`unknown body {body.name}`)
			continue
		end
		if seen[body.name] then
			fail(`body {body.name} appears twice`)
			continue
		end
		seen[body.name] = true
		if not near(body.size, def.size, rig.tolerance) then
			fail(`{body.name}: wrong size`)
		end
		if not near(body.position, def.position, rig.tolerance) then
			fail(`{body.name}: wrong rest position`)
		end
		if not (body.tilt <= rig.tiltTolerance) then
			fail(`{body.name}: not aligned with Core`)
		end
		if body.anchored then
			fail(`{body.name}: must not be anchored`)
		end
		if not body.canCollide or body.massless then
			fail(`{body.name}: must collide and have mass`)
		end
		if not body.tagged then
			fail(`{body.name}: missing tag {rig.colliderTag}`)
		end
	end
	for name in rig.bodies do
		if not seen[name] then
			fail(`missing body {name}`)
		end
	end

	for _, visual in snapshot.visuals do
		if not rig.bodies[visual.body] then
			fail(`visual {visual.name}: attribute Body must name a body`)
		end
		if visual.canCollide or not visual.massless or visual.anchored then
			fail(`visual {visual.name}: must be non-colliding, massless and unanchored`)
		end
	end

	local mounted: { [string]: boolean } = {}
	for _, attachment in snapshot.attachments do
		local def = rig.mounts[attachment.name]
		if not def then
			continue -- extra attachments (weapon welds, effects) are allowed
		end
		if mounted[attachment.name] then
			fail(`mount {attachment.name} appears twice`)
			continue
		end
		mounted[attachment.name] = true
		if attachment.body ~= def.body then
			fail(`mount {attachment.name} belongs on {def.body}`)
		elseif not near(attachment.position, def.position, rig.tolerance) then
			fail(`mount {attachment.name}: wrong position`)
		end
	end
	for name in rig.mounts do
		if not mounted[name] then
			fail(`missing mount {name}`)
		end
	end

	for _, item in snapshot.forbidden do
		fail(`not allowed in a template: {item}`)
	end
	return errors
end

return RigCheck
