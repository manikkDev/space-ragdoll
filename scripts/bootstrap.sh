#!/usr/bin/env sh
# Idempotent: installs the pinned tools and packages, then runs every gate.
set -eu
cd "$(dirname "$0")/.."
command -v git >/dev/null || { echo "Install git first: https://git-scm.com/downloads"; exit 1; }
command -v rokit >/dev/null || { echo "Install Rokit first: https://github.com/rojo-rbx/rokit#installation"; exit 1; }
git lfs version >/dev/null 2>&1 || { echo "Install Git LFS first: https://git-lfs.com"; exit 1; }
git lfs install --local
git lfs pull
rokit install
wally install
git diff --exit-code wally.lock || { echo "wally.lock changed: commit it on purpose or restore it"; exit 1; }
lune run check
echo "Next: scripts/serve.sh, then connect the Rojo plugin in Studio (port 34872)."
