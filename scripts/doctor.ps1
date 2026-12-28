Set-Location (Join-Path $PSScriptRoot "..")
lune run doctor
exit $LASTEXITCODE
