Set-Location (Join-Path $PSScriptRoot "..")
New-Item -ItemType Directory -Force build | Out-Null
rojo build test.project.json -o build/SpaceRagdollSandbox.rbxlx
exit $LASTEXITCODE
