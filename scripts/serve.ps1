Set-Location (Join-Path $PSScriptRoot "..")
rojo serve default.project.json
exit $LASTEXITCODE
