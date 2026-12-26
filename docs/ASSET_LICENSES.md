# Asset licenses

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
