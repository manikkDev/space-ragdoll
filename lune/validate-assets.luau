-- `lune run validate-assets`
local fs = require("@lune/fs")
local process = require("@lune/process")
local serde = require("@lune/serde")
local AssetManifest = require("../src/shared/Core/AssetManifest")

local errors = AssetManifest.validate(serde.decode("json", fs.readFile("assets/manifest.json")))
for _, message in errors do
	print(`manifest: {message}`)
end
print(`manifest: {#errors} error(s)`)
process.exit(if #errors > 0 then 1 else 0)
