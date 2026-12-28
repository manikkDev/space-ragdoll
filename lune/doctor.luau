-- `lune run doctor`: reports the workstation. It never passes what only a human can check.
local fs = require("@lune/fs")
local process = require("@lune/process")

local failed = false

local function run(program: string, args: { string }): (boolean, string)
	local ok, result = pcall(process.exec, program, args)
	if not ok then
		return false, "not found"
	end
	local out = (result.stdout .. result.stderr):gsub("%s+$", "")
	return result.ok, out
end

local function report(name: string, ok: boolean, detail: string)
	failed = failed or not ok
	print(`{if ok then "ok  " else "FAIL"} {name}: {detail}`)
end

local ok, out = run("git", { "rev-parse", "--short", "HEAD" })
report("git commit", ok, out)
ok, out = run("git", { "remote", "get-url", "origin" })
report("origin", ok, out)
ok, out = run("git", { "branch", "--show-current" })
report("branch", ok, out)
ok, out = run("git", { "lfs", "version" })
report("git lfs", ok, out)

for tool, version in fs.readFile("rokit.toml"):gmatch('([%w-]+) = "[%w-]+/[%w-]+@([%d%.]+)"') do
	ok, out = run(tool, { "--version" })
	report(tool, ok and out:find(version, 1, true) ~= nil, `want {version}, got {out}`)
end

local lock = if fs.isFile("wally.lock") then fs.readFile("wally.lock") else ""
for package in fs.readFile("wally.toml"):gmatch('= "([%w-]+/[%w-]+)@') do
	report(`lock {package}`, lock:find(package, 1, true) ~= nil, "listed in wally.lock")
end
report("Packages/", fs.isDir("Packages"), "created by `wally install`")
ok, out = run("lune", { "run", "validate-assets" })
report("asset manifest", ok, out)
ok, out = run("rojo", { "build", "test.project.json", "-o", "build/doctor.rbxlx" })
report("rojo build", ok, out)

print([[
MANUAL (not checked here; record results in docs/qa):
  - Studio open on YOUR dev/sandbox place, Rojo plugin connected to `rojo serve`
  - Studio MCP lists that place and a play test prints the two BUILD lines
  - Developer B: Blender MCP smoke test, asset/package access]])
process.exit(if failed then 1 else 0)
