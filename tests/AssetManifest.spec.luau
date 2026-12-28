local AssetManifest = require("../src/shared/Core/AssetManifest")

local function asset(extra: { [string]: any }): { [string]: any }
	local base: { [string]: any } = {
		key = "mech.x",
		kind = "RobloxPackage",
		status = "placeholder",
		owner = "B",
		fallbackKey = "fixture.mech",
	}
	for k, v in extra do
		base[k] = v
	end
	return base
end

local function errorsFor(...: { [string]: any }): number
	return #AssetManifest.validate({ schemaVersion = 1, assets = { ... } })
end

return {
	["a placeholder with a fallback is valid"] = function()
		assert(errorsFor(asset({})) == 0)
	end,
	["duplicate keys are rejected"] = function()
		assert(errorsFor(asset({}), asset({})) == 1)
	end,
	["approved without id and package version is rejected"] = function()
		assert(errorsFor(asset({ status = "approved" })) == 2)
	end,
	["garbage is rejected, not thrown"] = function()
		assert(#AssetManifest.validate(nil) == 1)
		assert(#AssetManifest.validate({ schemaVersion = 1, assets = { 5 } }) == 1)
	end,
}
