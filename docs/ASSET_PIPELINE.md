# Blender to Godot

## Source and runtime boundaries

- Use an original model for a distinctive silhouette or a future moving part. For a common fixture, verify the creator, official source, file sizes, license and redistribution terms before downloading. Record each asset in [Asset licenses](ASSET_LICENSES.md).
- Keep editable sources in `art_source/original/` and verified downloads in `art_source/third_party/`. The `.gdignore` files in `art_source/` and `tools/` exclude source files and automation from Godot’s resource scan. Exclude these paths from any future custom export filters that package raw files.
- Use `assets/models/` for runtime GLBs and their tracked `.import` settings. Godot 4.8’s embedded image handling mode 2 keeps the textures compressed inside the imported resource. Put reusable Godot materials in `assets/materials/` and reserve `assets/textures/` for shared external maps.
- Use metric Blender geometry, unit scale, Z up and front toward −Y on the cabinet. Export Y up to Godot, where the cabinet faces +Z. The main scene remains the gameplay test room.

## Model review

| Asset | Source / runtime bytes | Width × height × depth | Triangles | Meshes / materials | Maps |
| --- | ---: | --- | ---: | ---: | --- |
| Breaker cabinet | 1,966,107 / 2,076,948 | 0.400 × 0.600 × 0.1515 m | 3,706 | 2 / 4 | 768 × 1024 base color and packed metallic/roughness |
| Steel Frame Shelves 02 | 540,263 / 539,428 | 0.5933 × 2.1416 × 0.5024 m | 4,348 | 1 / 1 | 1024² diffuse, OpenGL normal and ARM |

- The cabinet’s back center is at the wall. Its separate `CabinetDoor` pivot is at the left hinge. A box 0.4 × 0.6 × 0.152 m encloses the static prop. Revisit collision when the door becomes movable. The enamel uses embedded color and roughness variation. The exporter reports a shared sampler warning for packed channels. Both use the same image settings, and Godot loaded both channels. A second build matched the first within 0.00000006 m in vertex position, with identical image bytes.
- The shelf retains its source orientation with Y up, horizontal width along X and open faces along Z. The wrapper raises the floor-centered model 1.07 mm to place its feet at floor level. One 0.594 × 2.142 × 0.503 m box blocks the whole rack, including the spaces between shelves. The supplied glTF binds the ARM map to metallic and roughness. Its red AO channel has no separate occlusion binding.
- Both models fit this review’s 5,000-triangle budget per prop. Budget repeated props against measured scene cost.

## Reproduce and inspect

1. Run the [Blender commands](../tools/blender/README.md). Use a new staging directory to review generated revisions. Check the editable source, then read the exported GLB back into Blender. Include clean normals, valid UVs and only exportable PBR inputs.
2. Import the project in Godot 4.8 Stable. Keep model instances under their local StaticBody3D wrappers in `scenes/props/`. Use the wrapper for placement, simplified collision and any future interaction components. Changes inside imported nodes may be lost on reimport.
3. Open [asset_showcase.tscn](../scenes/levels/asset_showcase.tscn) and press **F6**. Walk toward the cabinet on the left and around the rack on the right. Inspect the seam, hardware, wood grain, metal reflections, collision and floor contact. Aim at the wall switch left of the cabinet and press **E** to toggle both inspection lights. Press **F** to compare flashlight response. Use **F8** to stop and **F5** to run the gameplay test room.
4. Measure graphical frame intervals and viewport GPU time in matched views. Record the hardware, resolution, sample length and lighting in [Performance](PERFORMANCE.md). Keep creator acceptance in [Progress](PROGRESS.md).

## Codex skill

Use `$godot-3d-asset-pipeline` for asset work in this repository. The [skill](../.agents/skills/godot-3d-asset-pipeline/SKILL.md) is enabled at repository scope according to Codex CLI 0.179.0-alpha.5.1. If an existing session has a stale skills menu, reopen the project or restart Codex. The installed skill-creator validator passed using a local YAML parser adapter because its Python environment lacked PyYAML. Codex discovery was checked separately with `skills/list`.
