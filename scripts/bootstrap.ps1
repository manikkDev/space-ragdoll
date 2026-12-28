# Idempotent: installs the pinned tools and packages, then runs every gate.
$ErrorActionPreference = "Stop"
Set-Location (Join-Path $PSScriptRoot "..")
if (-not (Get-Command git -ErrorAction SilentlyContinue)) { throw "Install git first: https://git-scm.com/downloads" }
if (-not (Get-Command rokit -ErrorAction SilentlyContinue)) { throw "Install Rokit first: https://github.com/rojo-rbx/rokit#installation" }
git lfs version | Out-Null
if ($LASTEXITCODE -ne 0) { throw "Install Git LFS first: https://git-lfs.com" }
foreach ($step in @({ git lfs install --local }, { git lfs pull }, { rokit install }, { wally install }, { git diff --exit-code wally.lock }, { lune run check })) {
    & $step
    if ($LASTEXITCODE -ne 0) { throw "bootstrap failed at: $step" }
}
Write-Host "Next: scripts\serve.ps1, then connect the Rojo plugin in Studio (port 34872)."
