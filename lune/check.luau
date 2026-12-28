-- `lune run check`: every gate that runs without Studio. Same list locally and in CI.
local fs = require("@lune/fs")
local net = require("@lune/net")
local process = require("@lune/process")

local TYPES = "build/globalTypes-1.71.0.d.luau"
local TYPES_URL =
	"https://raw.githubusercontent.com/JohnnyMorganz/luau-lsp/1.71.0/scripts/globalTypes.d.luau"

if not fs.isDir("build") then
	fs.writeDir("build")
end
if not fs.isFile(TYPES) then
	local response = net.request(TYPES_URL)
	assert(response.ok, `could not download Roblox type definitions: {response.statusCode}`)
	fs.writeFile(TYPES, response.body)
end

local gates = {
	{ "build", "rojo", { "build", "test.project.json", "-o", "build/SpaceRagdollSandbox.rbxlx" } },
	{ "build (dev tree)", "rojo", { "build", "default.project.json", "-o", "build/dev.rbxlx" } },
	{ "sourcemap", "rojo", { "sourcemap", "default.project.json", "-o", "sourcemap.json" } },
	{ "tests", "lune", { "run", "test" } },
	{ "assets", "lune", { "run", "validate-assets" } },
	{ "lint", "selene", { "src" } },
	{ "format", "stylua", { "--check", "src", "lune", "tests" } },
	{
		"types",
		"luau-lsp",
		{
			"analyze",
			"--sourcemap=sourcemap.json",
			`--definitions={TYPES}`,
			"--ignore=Packages/**",
			"src",
		},
	},
}

for _, gate in gates do
	local result = process.exec(gate[2] :: string, gate[3] :: { string })
	if not result.ok then
		print(`FAIL {gate[1]}\n{result.stdout}{result.stderr}`)
		process.exit(1)
	end
	print(`ok   {gate[1]}`)
end
print("all gates green (no Roblox physics or runtime was exercised: play test in Studio)")
