# Asset licenses

## Task 012 · Maintenance

- [Flathead Screwdriver](https://polyhaven.com/a/flathead_screwdriver) by Dylan Detwiller, Poly Haven, [CC0 1.0](https://polyhaven.com/license). Credit retained voluntarily. [Source manifest](../art_source/third_party/flathead_screwdriver/manifest.json) from the [files API](https://api.polyhaven.com/files/flathead_screwdriver). All five files matched published lengths and MD5 checksums. Original geometry and three 1K JPEGs repacked into [GLB](../assets/models/flathead_screwdriver.glb). [Journal render](../assets/textures/screwdriver.png) made locally in Blender.
- [Caveat](https://github.com/google/fonts/tree/main/ofl/caveat), copyright 2014 The Caveat Project Authors. Unmodified variable TTF saved as Caveat.ttf. Retain the [SIL OFL 1.1 notice](../assets/fonts/Caveat-OFL.txt) with the font.
- Original project work at $0 by Codex for The Last Shift. Editable Godot locker, toolbox, bench, tag, vent, dial artwork and note variants use project primitives, typography and paper wear. No third-party locker or toolbox assets. Reused Switch by Mike Koenig and Door Close by Caroline Ford (CC BY 3.0, pitch and volume adjustments), plus Stephan’s public domain Metal Latch. See [audio credits](#task-009-audio-credits).

## Task 011 · Spare key and staff memo

Original project work at $0. [Blender generator](../tools/blender/spare_key.py), [editable source](../art_source/original/spare_key.blend), [runtime GLB](../assets/models/spare_key.glb) and [transparent preview](../assets/textures/spare_key.png) rendered from the reimported model. The memo uses Godot primitives and existing type and paper art. No external model, texture or new license. Keep with the project under its existing terms.

The pickup plays the existing torch_on.wav at higher pitch and reduced volume. Retain Mike Koenig’s **Switch** credit and CC BY 3.0 terms from the [audio credits](#task-009-audio-credits).

## Task 010.2 · Cinematic headings

[Bebas Neue Regular](https://github.com/google/fonts/tree/main/ofl/bebasneue) · Copyright © 2010 by Dharma Type. Unmodified [TTF](../assets/fonts/BebasNeue-Regular.ttf) distributed under [SIL OFL 1.1](../assets/fonts/BebasNeue-OFL.txt) for chapters, objectives and shift updates.

## Task 010.1 · NORTHLINE After Hours

Bundled three unmodified TTFs in [assets/fonts](../assets/fonts/) at $0. Verified each font and both license files against the Git blob IDs from the official repositories. Retain copyright and SIL Open Font License 1.1 texts with distributed copies.

- [Barlow Condensed Bold](https://github.com/jpt/barlow/tree/dc2940e2e04ef4ec96c07e23e0f02aefbddd343b/fonts/ttf) · Copyright 2017 The Barlow Project Authors. [OFL notice](../assets/fonts/Barlow-OFL.txt).
- [Source Sans 3 Regular and Semibold](https://github.com/adobe-fonts/source-sans/tree/6ff242b93a9b863cbe55a27630e0d2d26bcc11de/TTF) · Copyright 2010–2024 Adobe. Reserved font name Source. [OFL notice](../assets/fonts/SourceSans3-LICENSE.md).

The N mark, clip, check marks, stamp, paper wear and HUD linework are original Godot drawings and shader work. No external artwork or generated bitmap dependency.

## Task 009 audio credits

The [31 runtime clips](../assets/audio/) use 15 recordings downloaded from the WAV links on the SoundBible pages below and four original synthesized sounds. Cost $0. The [source manifest](../art_source/third_party/task009.json) records titles, artists, page license labels, URLs and original SHA-256 digests. No source WAVs or unused candidates are included.

**BY** means [Creative Commons Attribution 3.0 Unported](https://creativecommons.org/licenses/by/3.0/) ([license copy](CC-BY-3.0.txt)). Commercial use, adaptation and redistribution are permitted with credit, source, license and change notices. Include these credits and license with distributed builds and the review recording. Keep these assets free of additional legal or technical restrictions. No endorsement is implied. **PD** means SoundBible marks that recording Public Domain. Mixed derivatives that include BY material retain those credits. Original synthesis has no third-party sample requirements.

| Files | Recording, artist and terms | Use and changes | Bytes |
| --- | --- | --- | ---: |
| `rain.ogg` | [Rain Background](https://soundbible.com/2011-Rain-Background.html) · Mike Koenig · BY | Outdoor stereo bed, 30.3 s | 434,496 |
| `interior.ogg` | [Rain Inside House](https://soundbible.com/2065-Rain-Inside-House.html) · Mark DiAngelo · BY | Indoor stereo bed, low pass around 980 Hz, 17 s | 150,830 |
| `roof.ogg` | [Pouring Rain On Cement](https://soundbible.com/431-Pouring-Rain-On-Cement.html) · Mike Koenig · BY | Cement rain revoiced for roof impacts, 18.37 s | 183,821 |
| `wind.ogg` | [Wind Blowing](https://soundbible.com/634-Wind-Blowing.html) · Mike Koenig · BY | Filtered stereo wind, 10.98 s | 114,964 |
| `thunder1.ogg` | [Distant Thunder And Light Rain](https://soundbible.com/886-Distant-Thunder-And-Light-Rain.html) · Mike Koenig · BY | Distant roll, 11 s | 83,496 |
| `thunder2.ogg` | [Distant Thunder](https://soundbible.com/907-Distant-Thunder.html) · Mike Koenig · BY | Alternate roll, 14 s | 103,178 |
| `tile1.wav`, `tile2.wav`, `tile3.wav`, `tile4.wav` | [Hard Shoes](https://soundbible.com/2202-Hard-Shoes.html) · Daniel Simion · BY | Four hallway footfalls | 156,732 |
| `concrete1.wav`, `concrete2.wav`, `concrete3.wav`, `concrete4.wav` | [Footsteps On Cement](https://soundbible.com/2057-Footsteps-On-Cement.html) · Tim Fryer · PD<br>[Hard Shoes](https://soundbible.com/2202-Hard-Shoes.html) · Daniel Simion · BY | Four cement contacts with filtered sole layer | 119,996 |
| `wet1.wav`, `wet2.wav`, `wet3.wav`, `wet4.wav` | [Footsteps On Cement](https://soundbible.com/2057-Footsteps-On-Cement.html) · Tim Fryer · PD<br>[Hard Shoes](https://soundbible.com/2202-Hard-Shoes.html) · Daniel Simion · BY<br>[Water Splash](https://soundbible.com/1460-Water-Splash.html) · Mike Koenig · BY | Four more cement contacts with sole and splash layers | 119,998 |
| `switch.wav`, `torch_on.wav`, `torch_off.wav` | [Switch](https://soundbible.com/761-Switch.html) · Mike Koenig · BY | Wall rocker and two shorter, retuned contacts | 41,948 |
| `locked.wav` | [Metal Latch](https://soundbible.com/1357-Metal-Latch.html) · Stephan · PD | Slowed double latch | 74,072 |
| `open.wav` | [Metal Latch](https://soundbible.com/1357-Metal-Latch.html) · Stephan · PD<br>[Sqeaking Door 2](https://soundbible.com/1871-Sqeaking-Door-2.html) · Sarasprella · BY | Latch release with quiet hinge excerpt | 69,282 |
| `close.wav`, `knocks.wav` | [Door Close](https://soundbible.com/900-Door-Close.html) · Caroline Ford · BY | Closing impact and a separate filtered three-hit knock | 142,634 |
| `ring.ogg` | [Telephone Ring](https://soundbible.com/1411-Telephone-Ring.html) · transitking · BY | One bell burst with decay, high frequencies softened | 37,552 |
| `strides.ogg` | [Footsteps](https://soundbible.com/911-Footsteps.html) · Mike Koenig · BY | Filtered excerpt of four steps | 16,306 |
| `ballast.ogg`, `compressor.ogg`, `transformer.ogg`, `bearing.ogg` | The Last Shift · Codex | Original harmonic synthesis with modulated filtered noise. Three loops and a finite mechanical swell | 238,198 |

Edited locally using Python, NumPy and libsndfile from the installed Blender distribution. Selected excerpts were trimmed, filtered, gain adjusted, soft limited and faded or crossfaded. Where needed they were downmixed, resampled, layered or pitch adjusted. All are 44.1 kHz. Short effects use 16-bit mono PCM WAV. Beds, thunder and longer cues use Vorbis. Rain, interior, wind and thunder are stereo. The seven looping sources have 0.91–2 s equal-power overlaps and Godot loop imports. Total 2,087,503 bytes before Godot import, 1,580,437 bytes across 31 local imported streams. These are file sizes, not memory measurements.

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
| Task 004 audio | Door, switch and flashlight hooks populated in Task 009 above. |
| HUD typography | Bebas Neue, Barlow Condensed and Source Sans 3. See Tasks 010.2 and 010.1 above. |
| `icon.svg` | Existing Godot project icon, left unchanged. Review branding and usage terms or replace it with original artwork before distribution. |

For each future asset, record its file path, creator or generator, source URL, license or generation terms, required credit and modifications. Verify permissions for use and redistribution before importing. Keep a copy of applicable license terms and attribution with the project.
