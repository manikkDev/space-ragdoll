# Art source

Editable source goes in `assets/source/<family>/`, previews in `assets/previews/`, licenses in `assets/licenses/`.
`.blend .fbx .glb .psd` (and png/tga/wav under `source/`) are stored with Git LFS: run `git lfs install` once.
If a file looks like a three-line text pointer, run `git lfs pull`.
This repository is public: commit only original work or assets whose license allows redistribution.
Published Roblox assets are not in Git. Record each in `manifest.json` (rules: `src/shared/Core/AssetManifest.luau`)
and make sure the other developer's account may use it. Exporter settings: to be recorded by M01-B02.
