#!/usr/bin/env sh
set -eu
cd "$(dirname "$0")/.."
exec rojo serve default.project.json
