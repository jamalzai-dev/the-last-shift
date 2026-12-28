# V2.4 · Visitor character production closed

**Creator approval · 20/20 manual tests passed.** The creator accepted the visuals, animations, current three encounters, gameplay integration and performance for the private development build. Visitor V2 is the default antagonist. No further character reconstruction is required. Cost remains $0.

## What changed

[NORTHLINE](../scenes/levels/northline.tscn) is the configured F5 scene. It inherits the original station and uses the same [lighting and model adapter](../scripts/entities/visitor_candidate.gd) as the unchanged [V2 review scene](../scenes/levels/visitor_v2_review.tscn). Open either the review scene or the [V1 fallback](../scenes/levels/gas_station.tscn) and use F6 to run it directly. The fallback remains independent of V2. No project setting needs to be changed to compare the actors.

The adapter now guards against applying the aisle offset twice. The shared actor, director, objectives, lighting effects, journal prewarming, assets and six animation clips are unchanged from the approved build. The station test harness follows the project main scene by default. The Visitor route verifies the actual imported GLB as well as the skeleton, clips and behavior. Explicit **v1** and **v2** arguments select the original and review scenes.

**Accepted design limitation.** The sightings are too predictable and insufficiently frightening. Future work should vary positions and signature poses, use peripheral and partial appearances, stage scares when the player turns around and exploit sudden disappearances. Revisit this with the expanded NORTHLINE layout, revised progression and Encounter Director. Environmental realism, blackout lighting and atmosphere also remain upcoming work. None of these changes or Task 014 were started.

## Automated verification

[Run records](../reviews/visitor_v24/verification.txt) · [Canopy](../reviews/visitor_v24/outside.png) · [Retail aisle](../reviews/visitor_v24/aisle.png) · [Stockroom](../reviews/visitor_v24/close.png) · [Flashlight](../reviews/visitor_v24/beam.png)

The creator's 20 tests are separate from these checks. Automated runs simulated pointer capture, focus and input. Godot 4.8 Stable imported a fresh temporary runtime copy without the legacy raw import folder. This exercised the runtime boundaries while preserving the working project's editor metadata. The workspace also launched graphically with no scene override. The tests used the same main-scene setting as F5. They did not automate the editor keyboard shortcut or create a packaged Windows export.

| Check | Result |
| --- | --- |
| Clean import, player controller parse, headless and graphical default startup | Passed. Both default launch modes ran 120 frames. Graphical startup also passed in the workspace. |
| Scene binding and re-entry | 6 passed across three scenes. V2 retained Z −3.07 m on both entries and V1 retained −2.91 m. |
| Default V2 timed route and independent capture | 71 and 80 passed with WASAPI. Verified gaze, stillness, signal and cue, turn, walk, fades, light dip, flashlight, destination, missed encounters, repeat prevention and restart. |
| Skinned fit | 15 passed. No sampled pose penetrations at the marks. Keep the wider rest-to-pose sweep out of the doorway. |
| Original V1 and separate V2 routes | 60 and 66 passed headlessly. |
| Station and narrative | 167 and 128 passed headlessly. |
| Audio | 84 passed with WASAPI. |
| Graphical Field Journal and maintenance | 182 and 78 passed, including the final objective grid. |
| Graphical UI | 57 checks and 196 glyph pairs at each of 960 × 540, 1280 × 720 and 1920 × 1080. Inspected bright and dark views. |
| Test room and asset showcase | Each launched graphically for 120 frames. |

All runs exited successfully with no logged engine errors or warnings. Counts overlap. The [Iris Xe sample](PERFORMANCE.md#v24--approved-private-default) averaged 60.05 FPS at 1280 × 720 with a 17.08 ms p95 and a 37.42 ms maximum. **Accepted technical debt** includes the residual 36.91 ms first journal opening. Keep prewarming enabled. This short run does not establish sustained frame pacing.

## Private Git checkpoint

**Close Task 013 and promote creator-approved Visitor V2.4** follows Task 012 at `bd02409f2fce51f526964dea7787b222cd50cfd7`. Resolve the checkpoint ID from the repository with `git log -1 --format=%H --fixed-strings --grep="Close Task 013 and promote creator-approved Visitor V2.4" -- docs/VISITOR_V2_CLOSURE.md`.

The [path inventory](VISITOR_V2_CHECKPOINT.tsv) accounts for 199 paths reviewed since Task 012. The final selection reduces the original 195 proposed paths to 98. The 101 local-only files remain on disk. The working copy also retains the separate J and Tab serialization changes in `project.godot`.

| Group | Paths included | Scope |
| --- | ---: | --- |
| Runtime and settings | 20 | Both GLBs, import presets, F5, review and fallback scenes, controllers, UIDs, Task 013 narrative and journal changes. Only the main-scene hunk in project.godot. |
| Original source | 5 | V1 blend, Cesium Man GLB, source notes and license records. |
| Private V2 source | 15 | Godot scan exclusion, canonical raw GLB, four references, six external maps for validation and the refined, corrected and rigged Blender files. |
| Tools | 29 | Blender generators, reconstruction and validation scripts plus Godot station, UI, puzzle, timing, fit and encounter reviews. |
| Evidence | 13 | V1 review guide, doorway comparison and completed journal, four V2.4 gameplay views and six text records covering deformation, reimport and regression results. |
| Documentation | 16 | README, changelog, design, architecture, art, licenses, pipeline, bugs, performance, progress, roadmap, inspection, production, runtime, closure and inventory. |

Local-only files comprise 93 additional PNG reviews, the motion reel, the temporary feasibility study, a redundant GLB archive and extracted source color, and four legacy files under `assets/visitor_v2/raw/`. The canonical GLB includes the original color texture. Generated engine caches, temporary validation directories, Blender backups, exports and builds remain outside Git.

The main-scene change was isolated against the parent version of `project.godot`. A fresh copy of the staged runtime and tools passed Godot import, player script parsing, 120-frame headless and graphical startup, 69 default Visitor checks, 60 fallback checks, 66 V2 review checks and 182 graphical journal checks. These checkpoint tests used the parent J and Tab definitions and no excluded raw imports. The four included Blender files were reopened from that copy. Their material images are packed, including images with historical absolute path metadata. They require no external Blender libraries. Example executable paths in the documentation are workstation-specific.

This is a private local checkpoint. Generated-output and reference redistribution rights remain **unverified**. The model license does not establish permission to distribute these assets. See the [license record](ASSET_LICENSES.md#v24--private-default). No public build or push.
