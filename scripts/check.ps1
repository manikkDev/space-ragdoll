Set-Location (Join-Path $PSScriptRoot "..")
lune run check
exit $LASTEXITCODE
