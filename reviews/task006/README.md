# The Last Shift · Task 006 review

**Playable in Godot 4.8 Stable with F6.** Open [gas_station.tscn](../../scenes/levels/gas_station.tscn). F5 still launches the test room. The creator approved Task 005 at 60 FPS with all 11 checks passed. Its local checkpoint already existed at `c2db97a`. Task 006 is in the working tree. No push or history changes.

## Walkthrough

The player starts behind a 1.065 m checkout counter. Exit behind the long leg toward the two rear doors. Use WASD, Shift and mouse look. Aim from about 1 m and press E to operate a door or wall switch. Step clear if the door reports Obstructed. Use F in the dark electrical room. Walk out through EXIT, circle the pump sites and sprint back. See the [creator checklist](../../README.md).

| Station section | Size in metres | What to inspect |
| --- | --- | --- |
| Shop and Storefront | 12 × 9 × 3.2 | Checkout clearance, window collision and entrance sightline |
| Storage | 5 × 4 × 3 | Six racks, four cartons, warm work light |
| Utility | 3 × 4 × 3 | Breaker cabinet, independent lighting and flashlight response |
| Forecourt and Roadside | 18 × 15 playable | Concrete apron, asphalt, canopy, two raised islands and perimeter limits |

These six modules sit beside Player and WorldEnvironment. The existing controller, camera effects, first-hit ray, HUD, switches, flashlight and door sweep remain in use. Station doors add individual prompts, stops and kick plates. [Scene organization and layers](../../docs/ARCHITECTURE.md)

## Assets and decisions

All requested files were present. Reused and verified **44,487,842 source bytes** for $0. No blocked assets or substitutions. [Poly Haven](https://polyhaven.com/license) and [ambientCG](https://docs.ambientcg.com/license/) supply these assets under CC0 1.0.

| Asset | Source bytes | Game resource |
| --- | ---: | --- |
| [Floor Tiles 08](https://polyhaven.com/a/floor_tiles_08) · Rob Tuytel | 4,162,404 | 1.5 m tile repeat |
| [Concrete 010](https://ambientcg.com/view?id=Concrete010) · ambientCG | 21,778,377 | 2 m repeat |
| [Asphalt 001](https://ambientcg.com/view?id=Asphalt001) · ambientCG | 16,378,624 | 2 × 1.44 m repeat |
| [Cardboard Box 01](https://polyhaven.com/a/cardboard_box_01) · Rahul Chaudhary | 2,168,437 | 2,167,560-byte GLB |

The shared surfaces use color, +Y normal and roughness JPEGs with mipmaps. The ambientCG scales are estimates. The box measures 0.387 × 0.342 × 0.516 m with one mesh, 16,952 triangles, one material, three 1K maps and a box collider. Blender 5.3.1 validated the GLB. Only the shop and storage have fixed shadow casters. The player beam keeps its original shadows and tuning.

## Verification

**235 headless assertions passed** in a clean copy, including 81 station checks. The remaining 154 cover movement, camera, interaction, environmental systems and showcase props. The available showcase harness logged 19 passes, one fewer than the historical report. No assertion failed. Both imports, nine script checks and all three scene launches passed without reported errors or warnings. The harness simulated focus and mouse capture.

**Uncapped Mobile / Direct3D 12 on Iris Xe, 1280 × 720.** Checkout averaged 100.29 FPS with 7.54 ms median GPU time. The window view averaged 107.44 FPS, storage 127.17, the dark flashlight view 165.33 and the exterior 157.46. Walking out averaged 139.67 and sprinting back 129.99. The final maximum interval was 13.62 ms. Two earlier views showed isolated intervals above 26 ms. See [all ten samples, CPU and GPU times and reproduction commands](../../docs/PERFORMANCE.md).

**Pending creator review.** Brief automated runs cannot establish comfort or sustained frame pacing. NORTHLINE is temporary. The road is scenery with an invisible limit. The treeline, door visuals, signs and counter are provisional. No retail fixtures, pump models, rain, sound or story events were added. [Progress checklist](../../docs/PROGRESS.md) · [Known limitations](../../docs/BUGS.md)

## Files

- [Level](../../scenes/levels/gas_station.tscn), [six sections](../../scenes/levels/station/), [carton](../../scenes/props/cardboard_box.tscn), [station door](../../scenes/props/station_door.tscn) and [optional door name](../../scripts/props/interactive_door.gd).
- [Source files](../../art_source/third_party/), [manifest](../../art_source/third_party/task006.json), [materials](../../assets/materials/), [runtime maps](../../assets/textures/), [models](../../assets/models/) and import metadata. See [licenses](../../docs/ASSET_LICENSES.md) and [asset workflow](../../docs/ASSET_PIPELINE.md).
- [Blender packer and validation](../../tools/blender/), [station review script](../../tools/station_review.gd), [README](../../README.md), [changelog](../../CHANGELOG.md), [design](../../docs/GAME_DESIGN.md), [direction](../../docs/ART_DIRECTION.md), [decisions](../../docs/DECISIONS.md), [roadmap](../../docs/ROADMAP.md) and linked technical notes. The pre-existing E and F key serialization diff in project.godot was left intact.

## Godot captures

These 1280 × 720 PNGs use the player camera. The review directory is excluded from the Godot resource scan.

![Forecourt looking toward the station](exterior.png)
![Shop from checkout](checkout.png)
![Main entrance](entrance.png)
![Rear doors and counter opening](rear.png)
![Storage](storage.png)
![Utility with lights on](utility.png)
![Dark utility with flashlight](flashlight.png)
