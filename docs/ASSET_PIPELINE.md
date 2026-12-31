# Blender to Godot

## Milestone E · Variants and packaging

Use Blender in background mode with factory startup and `tools/blender/northline_fleet.py -- --finish <fresh-directory>` as the script and arguments. Keep the two `*_final.blend` sources under art_source/original/fleet and use the matching GLBs and Godot import metadata under assets/models/fleet. The approved meshes stay beside them. The front image is an in-game render and the icon is project artwork. Build via [private_windows.ps1](../tools/private_windows.ps1) from PowerShell 7 in the project root. The export script checks the approved F5 entry and sets version and icon in an isolated staging project. Preserve the existing RC1 folder and use a new destination for any later export. See [export and licensing](RELEASE_CANDIDATE.md).

## Milestone D · Floor data and shutters

After changing collision, run Godot 4.8 Stable with `--headless --path . --script res://tools/survival_bake.gd` from the root. This deliberately replaces scenes/levels/northline_floor.res. Validate with tools/survival_routes.gd and test the affected door or aisle. The runtime reads the compressed graph once. The station kit builds both shutters. Gait modifies the sampled skeleton only. Preserve all V2 production sources. [Procedure](HIDING_AND_SURVIVAL.md).

## Milestone A · Offline sources

Use Blender 5.3.1 with a fresh directory. The [fleet generator](../tools/blender/northline_fleet.py) checks GLB export options and writes five separate blend and GLB pairs, with planar UVs and component pivots. Compare the printed triangle counts against the [report](NORTHLINE_EXPANSION.md). Keep reviewed blends in `art_source/original/fleet` and copy runtime GLBs into `assets/models/fleet` with their reviewed Godot presets.

```powershell
$blender = 'C:\Program Files\Blender Foundation\Blender 5.3\blender.exe'
$out = Join-Path $env:TEMP ('Fleet-' + [guid]::NewGuid())
& $blender -b --factory-startup --python-exit-code 1 -P tools/blender/northline_fleet.py -- $out
```

Run [northline_print.py](../tools/northline_print.py) from a staging copy with Python 3.12, Pillow 13 and NumPy 2.6. It writes the 16-product atlas, two-page fictional weather card, contact, soil and finish maps plus a nine-second mono receiver loop. Retain the spatial textures’ mipmaps. The [walkthrough harness](../tools/expanded_walkthrough.gd) uses a fresh output directory after `--` at `--fixed-fps 24`. Encode consecutive north_%04d.jpg frames from zero at 24 fps. No external runtime plug-ins.

## R4 / V2.4 · Approved private character

Use the [rebuild and verification commands](VISITOR_V2_RUNTIME.md#reproduction) with the unchanged Phase A checkpoint. Keep its linear skinning, neutral rest pose and 2K maps. The new 40-joint GLB uses named skin bindings, 24 Hz animation import, embedded textures mode 2, no generated LOD and explicit constant tracks to reset previous clip transforms. Keep the A-pose out of gameplay. F5 and the inherited review scene both use the approved model. F6 on the base station checks V1. See the [checkpoint inventory](VISITOR_V2_CLOSURE.md) for source, review and cache boundaries. The earlier duplicate raw import under `assets/visitor_v2/raw/` is outside the checkpoint. Editor scans can rewrite its metadata. Preserve those sources and check status before and after imports.

## Task 013 · The Visitor

Run Blender 5.3.1 with a new output path. The [generator](../tools/blender/visitor.py) reads the licensed rest mesh and joint hierarchy, rebuilds the skin in metres, authors the coat, bakes two 512² maps, solves leg poses, checks the export options and verifies the GLB on reimport.

```powershell
$blender = 'C:\Program Files\Blender Foundation\Blender 5.3\blender.exe'
$revision = Join-Path $env:TEMP ('Visitor-' + [guid]::NewGuid())
& $blender -b --factory-startup --python-exit-code 1 -P tools/blender/visitor.py -- $revision
```

Review before copying the blend to art_source/original and GLB to assets/models. Keep the tracked import preset with embedded textures mode 2, named skin and full silhouette at distance. One mesh, 9,325 triangles, five materials, 19 joints, 1,070,160 runtime source bytes. Bounds about 0.713 × 2.046 × 0.506 m in Godot, soles at zero, front +Z. Idle runs 4 s, Turn 1.25 s and Walk 2 s. The coat uses sRGB oilskin color and linear roughness. Check [neutral and station frames](../reviews/task013/README.md) and the [license](ASSET_LICENSES.md).

## Task 012 · Maintenance

The [locker](../scenes/props/staff_locker.tscn) has a 0.52 × 1.87 m facade, 0.50 m case depth and a 102° swept leaf. The [toolbox](../scenes/props/toolbox.tscn) has a 0.54 × 0.33 m footprint on a 0.942 m high bench. Its separate lid turns 90°. Reused BoxMesh resources, enamel, metal and box collision keep pivots editable. The 0.325 m yellow tag and 0.53 m vent have larger aim targets. All use the existing room light masks.

Run `python tools/blender/pack_shelf.py -- flathead_screwdriver` from the root. One mesh, 2,300 triangles, one material with diffuse, OpenGL normal and packed roughness/metallic, 1,881,980 bytes. Dimensions are 261.3 × 30.0 mm laid flat. The wrapper places the shaft centre 15.5 mm above the liner cloth. The target is 470 × 170 × 290 mm. For the transparent preview run Blender in factory background mode with `--python-exit-code 1 -P tools/blender/screwdriver_preview.py -- <fresh-directory>`. It checks UVs and normals on reimport. [Review](../reviews/task012/README.md).

## Task 011 · Tagged brass key

Run Blender 5.3.1 with the [existing setup](../tools/blender/README.md) and a fresh output directory.

```powershell
$revision = Join-Path $env:TEMP ('Key review ' + [guid]::NewGuid())
& $blender -b --factory-startup --python-exit-code 1 -P tools/blender/spare_key.py -- $revision
```

The generator exports one UV-mapped mesh, 2,706 triangles, three Principled materials and no texture maps. It checks reimported normals and UVs and renders a 768 × 480 preview offline. Bounds in Godot are 112.88 × 4.00 × 28 mm with the origin on the supporting plane. The stockroom shelf surface measured 1.14657 m. The wrapper sits at 1.1467 m and extends a 27 × 19 × 14 cm target just beyond the rack's solid face.

## Task 008 procedural maps

The [offline generator](../tools/night_maps.gd) runs with `& $godot --headless --path . --script res://tools/night_maps.gd`. Run in a staging copy to compare revised maps. Regenerate the floor contact mask if shelf or counter footprints change. The shop tile uses this mask on world triplanar UV2. The original 2K JPEGs remain unchanged. The forecourt override samples Asphalt001 on world X/Z at the original scale. No Blender pass is required.

## Task 007 asset preparation

The [source record](ASSET_LICENSES.md) lists sizes and creators. Measurements are local width × height × depth in metres after placement scaling. Counts exclude wrapper details. The triangle counts cover one complete instance at full runtime detail.

| Model | Dimensions | Triangles / materials | Preparation |
| --- | --- | ---: | --- |
| Register | 0.600 × 0.621 × 0.441 | 9,927 / 2 | Closed the separate drawer, packed both 2K PBR sets, centered on the till mat. |
| Food | Carton height 0.238, cans 0.119 and 0.148, tin 0.027 | 1,216 / 1 | Kept separate package meshes with shared 1K color, normal and ARM maps. |
| Gondola | 1.300 × 1.800 × 0.982 | 720 / 1 | Removed built-in block stock, merged frame parts and converted millimetres to Y-up metres. Uses muted vertex colors and a rough metal finish without UV maps. |
| Cooler | 3.750 × 2.100 × 1.014 | 26,748 / 3 | Decoded Meshopt geometry, expanded quantized attributes and transcoded KTX2 to PNG. Color is 1216 × 736, data maps 608 × 368. Replaced transmission with single-sided alpha glass and reduced LED emission. |
| Phone | 0.256 × 0.168 × 0.218 | 19,174 / 1 | Original 2K PBR GLB at 0.135 scale with rubber base. |
| Dispenser | 1.248 × 1.898 × 0.555 | 19,486 / 1 | Original 2K PBR GLB on each island. Static readouts on both faces, with the modeled service side toward the driving lane. |

The local [packer](../tools/blender/pack_shelf.py) accepts `-- CashRegister_01` and `-- long_life_food`. Reviewed [stock index data](../art_source/original/stock_indices.json) keeps the original UVs, normals and positions. Meshoptimizer 1.1.1 reduced the three tin meshes using UV weights 0.12, relative error limit 0.013 and a 240-triangle target. The four meshes now use 116, 490, 370 and 240 triangles. Locally cached Meshoptimizer and Three.js 0.187.0 Basis transcoder were used offline for conversion only. No runtime dependency or Blender re-export is needed.

## Station acquisition and materials

1. Check existing sources first. For common assets, verify the official item, creator and redistribution terms. Use the project User-Agent `The Last Shift/0.006 (Godot project; asset verification)` with Poly Haven's info and files endpoints. Select the exact variants from the official manifests. Use ambientCG's assets API with downloads included. Save only missing files under `art_source/third_party/<id>/`. Keep [provenance](../art_source/third_party/task006.json) with the originals.
2. All eight Poly Haven files matched published sizes and MD5 values. Both 2K-JPG ZIPs matched ambientCG's published sizes. Its API provided no digest. Local SHA-256 values identify the checked copies. Validate member paths, expanded size and CRC before reading only the intended JPEGs. Compare the runtime copies byte for byte. Leave other package contents inside the archive.
3. Use [ceramic tile](../assets/materials/ceramic_tile.tres), [concrete](../assets/materials/concrete.tres) and [asphalt](../assets/materials/asphalt.tres) as shared StandardMaterial3D resources. Albedo is sRGB. Normals use linear OpenGL +Y without inversion. Linear roughness uses red directly. Use VRAM compression, mipmaps, anisotropic filtering and world triplanar mapping. Tile repeats every 1.5 m per source metadata. Concrete repeats every 2 m. The 2048 × 1475 asphalt repeats at 2 × 1.44 m to preserve aspect. Both ambientCG scales are estimates. The other maps are 2048².
4. Repack the verified carton using [the existing packer](../tools/blender/README.md). Its binary mesh URL mentions 4K but all three embedded JPEGs are 1024². Preserve supplied color, OpenGL normal and packed roughness/metallic bindings. The [wrapper](../scenes/props/cardboard_box.tscn) recenters the Y-up geometry and raises it 6.8 mm for floor contact. Its single collision box is 0.387 × 0.342 × 0.516 m. Four instances share the mesh and Godot-generated LODs. Recheck cost before stocking large quantities.

## Source and runtime boundaries

- Use an original model for a distinctive silhouette or a future moving part. For a common fixture, verify the creator, official source, file sizes, license and redistribution terms before downloading. Record each asset in [Asset licenses](ASSET_LICENSES.md).
- Keep editable sources in `art_source/original/` and verified downloads in `art_source/third_party/`. The `.gdignore` files in `art_source/` and `tools/` exclude source files and automation from Godot’s resource scan. Exclude these paths from any future custom export filters that package raw files.
- Use `assets/models/` for runtime GLBs and their tracked `.import` settings. Godot 4.8’s embedded image handling mode 2 keeps the textures compressed inside the imported resource. Put reusable Godot materials in `assets/materials/` and reserve `assets/textures/` for shared external maps.
- Use metric Blender geometry, unit scale, Z up and front toward −Y on the cabinet. Export Y up to Godot, where the cabinet faces +Z. The gas station is the main scene.

## Model review

| Asset | Source / runtime bytes | Width × height × depth | Triangles | Meshes / materials | Maps |
| --- | ---: | --- | ---: | ---: | --- |
| Breaker cabinet | 1,966,107 / 2,076,948 | 0.400 × 0.600 × 0.1515 m | 3,706 | 2 / 4 | 768 × 1024 base color and packed metallic/roughness |
| Steel Frame Shelves 02 | 540,263 / 539,428 | 0.5933 × 2.1416 × 0.5024 m | 4,348 | 1 / 1 | 1024² diffuse, OpenGL normal and ARM |
| Cardboard Box 01 | 2,168,437 / 2,167,560 | 0.3870 × 0.3418 × 0.5159 m | 16,952 | 1 / 1 | 1024² diffuse, OpenGL normal and ARM |

- The cabinet’s back center is at the wall. Its separate `CabinetDoor` pivot is at the left hinge. A box 0.4 × 0.6 × 0.152 m encloses the static prop. Revisit collision when the door becomes movable. The enamel uses embedded color and roughness variation. The exporter reports a shared sampler warning for packed channels. Both use the same image settings, and Godot loaded both channels. A second build matched the first within 0.00000006 m in vertex position, with identical image bytes.
- The shelf retains its source orientation with Y up, horizontal width along X and open faces along Z. The wrapper raises the floor-centered model 1.07 mm to place its feet at floor level. One 0.594 × 2.142 × 0.503 m box blocks the whole rack, including the spaces between shelves. The supplied glTF binds the ARM map to metallic and roughness. Its red AO channel has no separate occlusion binding.
- The cabinet and shelf fit the original 5,000-triangle review budget. The carton uses a separate 17,000-triangle validation limit. Its local imported scene measured 3,501,571 bytes.

## Reproduce and inspect

1. Run the [Blender commands](../tools/blender/README.md). Use a new staging directory to review generated revisions. Check the editable source, then read the exported GLB back into Blender. Include clean normals, valid UVs and only exportable PBR inputs.
2. Import the project in Godot 4.8 Stable. Keep model instances under their local StaticBody3D wrappers in `scenes/props/`. Use the wrapper for placement, simplified collision and any future interaction components. Changes inside imported nodes may be lost on reimport.
3. Open [asset_showcase.tscn](../scenes/levels/asset_showcase.tscn) and press **F6**. Walk toward the cabinet on the left and around the rack on the right. Inspect the seam, hardware, wood grain, metal reflections, collision and floor contact. Aim at the wall switch left of the cabinet and press **E** to toggle both inspection lights. Press **F** to compare flashlight response. Use **F8** to stop and **F5** to run the station.
4. Measure graphical frame intervals and viewport GPU time in matched views. Record the hardware, resolution, sample length and lighting in [Performance](PERFORMANCE.md). Keep creator acceptance in [Progress](PROGRESS.md).

## Codex skill

Use `$godot-3d-asset-pipeline` for asset work in this repository. The [skill](../.agents/skills/godot-3d-asset-pipeline/SKILL.md) is enabled at repository scope according to Codex CLI 0.179.0-alpha.5.1. If an existing session has a stale skills menu, reopen the project or restart Codex. The installed skill-creator validator passed using a local YAML parser adapter because its Python environment lacked PyYAML. Codex discovery was checked separately with `skills/list`.
