#!/usr/bin/env sh
set -eu
cd "$(dirname "$0")/.."
mkdir -p build
exec rojo build test.project.json -o build/SpaceRagdollSandbox.rbxlx
