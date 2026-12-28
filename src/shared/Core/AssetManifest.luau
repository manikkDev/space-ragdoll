--!strict
-- Rules for assets/manifest.json (master plan 12.4). Pure: takes the decoded table.

local AssetManifest = {}

local STATUSES = { placeholder = true, review = true, approved = true, deprecated = true }
local OWNERS = { A = true, B = true }

local function text(value: any): boolean
	return type(value) == "string" and value ~= ""
end

--- Returns every problem found; an empty list means the manifest is valid.
function AssetManifest.validate(manifest: any): { string }
	if type(manifest) ~= "table" then
		return { "manifest is not a table" }
	end
	local errors = {}
	if manifest.schemaVersion ~= 1 then
		table.insert(errors, "schemaVersion must be 1")
	end
	if type(manifest.assets) ~= "table" then
		table.insert(errors, "assets must be a list")
		return errors
	end
	local seen: { [string]: boolean } = {}
	for index, asset in manifest.assets do
		if type(asset) ~= "table" or not text(asset.key) then
			table.insert(errors, `asset #{index} has no key`)
			continue
		end
		local key = asset.key
		local function fail(problem: string)
			table.insert(errors, `{key}: {problem}`)
		end
		if seen[key] then
			fail("duplicate key")
		end
		seen[key] = true
		if not text(asset.kind) then
			fail("missing kind")
		end
		if not STATUSES[asset.status] then
			fail("status must be placeholder, review, approved or deprecated")
		end
		if not OWNERS[asset.owner] then
			fail("owner must be A or B")
		end
		if asset.status == "placeholder" and not text(asset.fallbackKey) then
			fail("a placeholder needs a fallbackKey")
		end
		if asset.status == "approved" then
			if type(asset.robloxAssetId) ~= "number" then
				fail("an approved asset needs a robloxAssetId")
			end
			if asset.kind == "RobloxPackage" and type(asset.packageVersion) ~= "number" then
				fail("an approved package needs a packageVersion")
			end
		end
	end
	return errors
end

return AssetManifest
