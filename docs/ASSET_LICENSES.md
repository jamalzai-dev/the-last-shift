# Asset licenses

## Milestone E · Private candidate

No new third-party game content or spending. The menu photograph is the project's rendered canopy view. The N icon, return slip, station detailing, revised sedans and movement adjustments are project work. The telephone fragments use the same approved OpenAI Sound performance. No new music. Godot 4.8 stable Windows x64 uses the official Godot release template, see Notices/Godot.txt in the package for the MIT license and engine component notices. The development budget remains $0. Keep this candidate and all review media private and non-commercial. Visitor V2 generated-output and source reference rights remain unverified.

## Milestone D · Private review

No paid or external asset additions. The station kit shutter geometry, sampled collision resource, route diagram, scripts and review outputs were produced for this project. The existing V2 rig, station surfaces, Bebas Neue and Source Sans 3 files, concrete and wet footsteps, ward bracket, inhale, joint and impact clips, vehicle hatch latch, door and station recordings retain their source entries and restrictions. Videos contain the existing in-game mix and may include the approved generated phone voice. No new music. Keep the private, personal, non-commercial restriction. Generated output and reference redistribution rights remain unverified. No distribution clearance is implied.

## Milestone C · Private review only

Cost **$0**. No new external recordings, music, models, texture packs or licensing grants. The generated-output and reference rights restrictions on Visitor V2 also apply to the new poses, captures and films.

| Files | Origin | Treatment |
| --- | --- | --- |
| assets/audio/ward/inhale.wav, joint.wav, treads.wav, bracket.wav, hiss.wav, line.wav and impact.wav | Original local procedural sound design in [ward_foley.py](../tools/ward_foley.py) | Python and NumPy generate filtered noise, impulses and damped metal resonances at 24 kHz mono. No third-party samples. |
| assets/audio/ward/carrier.wav | Excerpt from B’s approved private synthetic night_call.wav | The lights line at 4.37 s with receiver noise, 2.95 s total. Same restrictions as B. No new voice or impersonation. |
| scripts/horror/poses.gd | Authored skeletal offsets over the private V2 runtime actions | Existing rigged Blender file, skin, GLB and textures unchanged. |
| reviews/northline_horror | Actual Godot camera, station effects and V2 performance | Private review only. No public redistribution clearance. |

Rebuild audio into a **new** directory using Python 3.12 with NumPy and the existing B WAV, for example `python tools/ward_foley.py build/ward_rebuild`.

## Milestone B · Private review only

Additional spend **$0**. Keep project and review media private. Existing generated-output, reference and Visitor V2 redistribution restrictions continue. No public distribution clearance is asserted.

| Files | Origin and treatment | Use |
| --- | --- | --- |
| [night_call.wav](../assets/audio/investigation/night_call.wav), [road_echo.wav](../assets/audio/investigation/road_echo.wav) | OpenAI Sound, catalog male voice, project dialogue from the creator’s brief. No identifiable voice imitation. Mono 24 kHz conversion, telephone band 320–3,450 Hz, noise, breathing and impact treatment. Shorter edit of the same take for the recorder. | Creator-approved synthetic performance for private use. Dry source and continuation data stay in ignored local build storage. Revisit rights before release. |
| relay.wav, hatch_latch.wav, paper_turn.wav, tumbler.wav under assets/audio/investigation | Original local synthesis in [northline_audio.py](../tools/northline_audio.py) with Python and NumPy. No external samples. | Project-created effects. |
| Electrical key, tags, papers, props, vehicle internals, credential and waveform | Original project geometry, text and native Godot controls over A assets. [Inventory preview](../assets/textures/electrical_key.png) rendered with [progression_key.gd](../tools/progression_key.gd). Fictional badge. | Same private project restrictions as the underlying assets. |
| [Review stills and cut](../reviews/northline_progression/README.md) | Godot player camera, edited game sound and FFmpeg encode. Existing weather, fonts, model and Visitor terms unchanged. | Internal creator review only. |

## Milestone A · Private environment

Cost **$0**. No new third-party assets. The creator supplied the [layout reference](../asset_sources/northline/references/01_northline_master_floor_plan.webp) locally. No external URL, authorship grant or redistribution permission was supplied for it. It guides layout only and stays outside the Godot scan.

| Work | Creator and source | Terms and changes |
| --- | --- | --- |
| Hatch, courier, saloon, pickup and wreck | Codex for this project, [original Blender generator](../tools/blender/northline_fleet.py) | Local original geometry, UVs, Principled finishes and separate parts. No external attribution obligation or third-party license added. |
| Store signs, groceries, bulletin, contact masks, wear, soil and receiver hiss | Codex, [offline generator](../tools/northline_print.py) and [builders](../scripts/expanded/) | Fictional original artwork and noise synthesis. Existing Barlow Condensed Bold under the [OFL notice](../assets/fonts/Barlow-OFL.txt). No broadcast recording or music. |
| Rooms, service fixtures, vegetation, cartography and wet-surface adaptation | Codex, [candidate](../scenes/levels/northline_expanded_review.tscn) | Original project additions. Reuses the existing CC0 materials, food, checkout, cooler, shelving and fuel assets credited below, including their existing adaptations. |

No private sources were sent out. The inherited audio credits, V1 attribution and unverified V2 generated-output and reference rights still apply. Keep the game, sources, screenshots and video private.

## V2.4 · Private default

Creator approval covers the current private development build. F5 now depends on the derived Visitor V2 model. Generated-output and reference redistribution rights remain **unverified**. Keep the project, runtime builds and reviews private. Retain V1 attribution and license materials with the fallback. No new third-party assets, costs or license grants in V2.4.

## R4 / V2.3 · Private rig and runtime

The [rigged blend](../asset_sources/visitor_v2/working/visitor_v2_rigged.blend), [GLB](../assets/models/visitor_v2.glb), screenshots and silent preview inherit the private restrictions below. New root, animation keys, tests and scene adapter were authored locally for this project. No external motion capture, audio or new source art. Cost $0. Generator licensing remains distinct from the **unverified generated-output and reference rights**. Exclude the source, review scene, model, derived data and reviews from public builds or distribution pending clearance. The default scene alone does not exclude files from an all-resources export.

## R4 / V2.3 · Private artistic correction

The [Phase A study](VISITOR_V2_PRODUCTION.md#r4--v23--phase-a-artistic-review) uses the same creator-supplied TRELLIS source and four references recorded below. In addition to the previous transfer, the corrected maps use projected detail from the supplied concept portrait and neutral A-pose. No new external assets. Generated-output, reference and distribution permissions remain unverified. Keep the corrected Blender file, textures and review images private. Cost $0.

## R4 / V2.2 · Visitor V2 private development

**Underlying model.** The creator reports [microsoft/TRELLIS-image-large](https://huggingface.co/microsoft/TRELLIS-image-large). Its model card lists MIT. Microsoft's [TRELLIS repository](https://github.com/microsoft/TRELLIS) publishes the [MIT license](https://github.com/microsoft/TRELLIS/blob/main/LICENSE), copyright Microsoft Corporation. Retain the applicable license and copyright notices with any covered software. No generator software or model weights were added to the project.

**Generated character and references · output rights UNVERIFIED.** The exact Space, model revision, service terms at generation time and input clearances remain unknown. The model license alone does not establish rights in this output. Creator authorization covers isolated private development only. Keep the supplied GLB, reference art, texture transfers, Blender files and review images private and out of releases. Verify input and output rights before distribution or commercial use. Cost $0.

The [production study](VISITOR_V2_PRODUCTION.md) uses the creator's `asset_sources/visitor_v2/raw/visitor_v2_raw.glb` with the V2.1 hash below. The read-only archive is `asset_sources/visitor_v2/archive/1132b9d9.glb`. The four creator-supplied PNGs under `references/` guide the form, pose and surface. The neutral A-pose also supplies projected color detail. The study rebuilds the mesh and UVs, transfers color and adds authored surface properties. Existing V1 credits remain separate.

## R4 / V2.1 · Visitor V2 source

**UNVERIFIED · internal inspection only.** The creator supplied `assets/visitor_v2/visitor_v2_raw.glb` (3,891,896 bytes, SHA-256 `1132b9d9be5154dbd43deffec3e79258d798a535f618896dc7854b916455564c`) as an AI-generated output from a Hugging Face-hosted generator. The exact Space, model revision, input rights and terms governing outputs have not been supplied. The serializer field does not resolve provenance. No production, modification or redistribution rights assumed. Keep the source, extracted image and review renders out of releases pending verification. The existing Visitor's license applies only to its own source and adaptation. [Inspection and preservation notes](VISITOR_V2_ASSET_INSPECTION.md).

## Task 013 · The Visitor

**Attribution to retain with distribution** — The Visitor adapts [Cesium Man](https://github.com/KhronosGroup/glTF-Sample-Assets/tree/main/Models/CesiumMan), © 2017 Cesium, under [Creative Commons Attribution 4.0 International](https://creativecommons.org/licenses/by/4.0/). Modified for The Last Shift by Codex. Changed proportions, adapted the limb mesh, skeleton and skin, replaced the torso and original surface with a hooded slicker, gloves, boots and new materials, and replaced the original animation with idle, walk and turn. No endorsement implied. Cost $0.

The [original GLB](../art_source/third_party/cesium_man/CesiumMan.glb) came from the [Khronos repository](https://raw.githubusercontent.com/KhronosGroup/glTF-Sample-Assets/main/Models/CesiumMan/glTF-Binary/CesiumMan.glb), 438,044 bytes, SHA-256 `b7001eaeea8254bd44773bcd247e78696d94169388fbb2a1800fc69434e777d9`. Retain the [source notice](../art_source/third_party/cesium_man/README.md), [license](../art_source/third_party/cesium_man/CC-BY-4.0.txt) and [separate mark notice](../art_source/third_party/cesium_man/mark.txt). The original includes a Cesium mark © 2015 Cesium. No separate trademark rights are granted. The mark and original texture are absent from the editable adaptation and runtime file. Keep the original outside game exports.

[Blender source](../art_source/original/visitor.blend) · [generator](../tools/blender/visitor.py) · [runtime GLB](../assets/models/visitor.glb). The contact gradient and surface maps are original project work. The aisle uses the existing project recording `bearing.ogg` unchanged, described under [Task 009](#task-009-audio-credits).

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
