# Asset licenses

## Task 008 lighting and weather

Original project work by Codex for The Last Shift, generated locally at $0. [night_maps.gd](../tools/night_maps.gd) writes three linear grayscale PNGs in `assets/textures/`. The 256² reflector uses a radial falloff, the 512² ponding map uses Godot FastNoiseLite and the 512 × 384 shop contact mask uses furniture footprints. The two spatial shaders in `assets/materials/station/` and rain quads are original. No new third-party files or credit requirements. The wet material reads the unchanged CC0 Asphalt 001 set listed below.

## Task 007 furnishings

All six assets are [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/). Their publishers permit commercial game use, modification and redistribution without required credit. The [file manifest](../art_source/third_party/task007.json) records the selected official URLs, sizes and hashes. No purchase, training or AI generation was involved in preparing these files.

| Source and creator | Original format | Source bytes | Runtime GLB under `assets/models/` | GLB bytes |
| --- | --- | ---: | --- | ---: |
| [Cash Register 01](https://polyhaven.com/a/CashRegister_01) · Joe Seabuhr | glTF + bin + 6 JPEGs | 2,362,607 | CashRegister_01 | 2,360,660 |
| [Long Life Food](https://polyhaven.com/a/long_life_food) · Mia Pecina Zorko | glTF + bin + 3 JPEGs | 2,031,907 | long_life_food | 2,008,444 |
| [Gondola shelf](https://kernelcad.com/catalog/retail-store/gondola-shelf/) · kernelCAD | GLB | 357,512 | gondola | 80,912 |
| [Glass Door Fridge Row](https://tevy.dev/models/glass-door-fridge-row) · tevy | LOD0 GLB | 593,900 | drinks_fridge | 1,899,688 |
| [Office Desk Phone](https://mint.gg/free-3d-models/office-desk-phone) · Mint | GLB | 1,344,776 | office-desk-phone | 1,344,776 |
| [Modern Fuel Pump](https://mint.gg/free-3d-models/modern-fuel-pump) · Mint | GLB | 1,469,728 | modern-fuel-pump | 1,469,728 |

The [Poly Haven license](https://polyhaven.com/license) covers the first two. The other publishers state CC0 on each listing. All 13 Poly Haven files matched official sizes and MD5 values. The tevy SHA-256 and kernelCAD download path hash matched. Mint provided rounded sizes, so its SHA-256 values are local records. The unchanged Mint GLBs serve as their own originals. Other originals live under `art_source/third_party/` by ID or publisher. See [preparation notes](ASSET_PIPELINE.md).

**Unavailable downloads.** Innerscene lists [telephone](https://www.innerscene.com/tools/library/3d-parts/corded-landline-telephone-2ee93bae), [cooler](https://www.innerscene.com/tools/library/3d-parts/double-glass-door-beverage-cooler-d8290fa0), [gondola](https://www.innerscene.com/tools/library/3d-parts/aisle-retail-gondola-a38545f7) and [pump](https://www.innerscene.com/tools/library/3d-parts/fuel-dispenser-multi-product-4-nozzles-each-side-30d1405a) as original CC0 GLBs under its [library terms](https://www.innerscene.com/tools/library/terms). Downloads returned bulk-download warning models with mismatched sizes and hashes. No Innerscene model was retained. The placards, paper props, NORTHLINE lettering and display panels are original station details.

## Task 006 station

All four third-party assets use [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/). [Poly Haven](https://polyhaven.com/license) and [ambientCG](https://docs.ambientcg.com/license/) permit modification, commercial use and redistribution including raw assets. These credits are voluntary. The ambientCG pages credit the collection, operated by [Lennart Demes](https://docs.ambientcg.com/legal/), without separate artist bylines.

| Official asset | Credit | Source bytes | Runtime files and bytes |
| --- | --- | ---: | --- |
| [Floor Tiles 08](https://polyhaven.com/a/floor_tiles_08) | Rob Tuytel | 4,162,404 | `assets/textures/floor_tiles_08/` · 4,162,404 |
| [Concrete 010](https://ambientcg.com/view?id=Concrete010) | ambientCG | 21,778,377 | `assets/textures/Concrete010/` · 11,231,634 |
| [Asphalt 001](https://ambientcg.com/view?id=Asphalt001) | ambientCG | 16,378,624 | `assets/textures/Asphalt001/` · 8,947,288 |
| [Cardboard Box 01](https://polyhaven.com/a/cardboard_box_01) | Rahul Chaudhary | 2,168,437 | `assets/models/cardboard_box_01.glb` · 2,167,560 |

The [source manifest](../art_source/third_party/task006.json) lists exact URLs, identifiers, sizes and checksums. Original files live beside it in the corresponding ID folders. The nine runtime JPEGs match their source bytes. The carton was repacked losslessly. Runtime sizes here exclude Godot's generated cache. All source files were present and verified locally. No substitutes or purchases.

The station architecture, NORTHLINE placeholder lettering, lighting, prop wrappers and `assets/models/roadside_silhouette.res` are original project work using Godot primitives, Label3D and a static 2,450-triangle silhouette. No external font or vegetation package is bundled.

## Task 005 models

- **Breaker cabinet**. Original project model and enamel maps authored for The Last Shift by Codex using the repository’s [Blender generator](../tools/blender/generate_breaker_cabinet.py). Editable source in `art_source/original/breaker_cabinet.blend`. Runtime file in `assets/models/breaker_cabinet.glb`. All geometry, markings and materials were constructed locally.
- **Steel Frame Shelves 02** by James Ray Cock. [Poly Haven asset](https://polyhaven.com/a/steel_frame_shelves_02) · [license terms](https://polyhaven.com/license) · [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/) · [official file manifest](https://api.polyhaven.com/files/steel_frame_shelves_02). Use, modification and redistribution are permitted. Attribution is optional. Retain this voluntary credit in the project records.
- The official 1K glTF, binary mesh and three JPEGs in `art_source/third_party/steel_frame_shelves_02/` matched the manifest’s file sizes and MD5 digests at acquisition. The shared mesh buffer uses a URL containing `8k`. All three downloaded textures are 1024². Repacked as `assets/models/steel_frame_shelves_02.glb` with the original geometry, UVs, materials and JPEG data. The Godot wrapper adds placement and collision.

## Earlier assets

| Asset | Source and status |
| --- | --- |
| Test room meshes, materials and light fixtures | Created for this project using Godot primitives. No external asset files. |
| Task 003 switch and button | Temporary original Godot box and cylinder meshes with shared materials. Replace with realistic models during production. |
| Task 004 door, frame, room and storage | Temporary original Godot primitives. Replace visual parts with realistic models while retaining the pivot, clearance, layers and colliders. |
| Task 004 audio | Empty audio hooks. Original or licensed sound production is pending. |
| HUD typography | Uses locally installed Segoe UI or Arial via SystemFont, with Godot fallback. No font files redistributed. |
| `icon.svg` | Existing Godot project icon, left unchanged. Review branding and usage terms or replace it with original artwork before distribution. |

For each future asset, record its file path, creator or generator, source URL, license or generation terms, required credit and modifications. Verify permissions for use and redistribution before importing. Keep a copy of applicable license terms and attribution with the project.
