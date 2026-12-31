# Changelog

## Milestone F · Baseline preservation

- Recorded overall creator approval after completion of the standalone game. Promoted E to F5, kept earlier scenes available by F6 and preserved the original Windows package at version 1.0.0-rc1.
- Recorded [feedback for creative review](docs/CREATIVE_REVIEW.md). The Visitor, narrative, difficulty, guidance and campaign remain unchanged.

## Milestone E · Creator-approved first complete game

- Added a separate start screen, pause flow, independent preferences, checkpoint recovery, final call, highway departure and credits.
- Revised merchandise, receiving, cars, storage compartments and Visitor movement. Added a finite search at the crash bank, steady hazards for reduced flashing, dialogue ducking and a loading-time Journal warmup.
- Added Windows release staging, notices, verification, save and menu tests and a [creator handoff](docs/RELEASE_CANDIDATE.md). Clean-folder launch and Continue passed on the rebuilt EXE. Added [capture evidence](reviews/final_release_candidate/BASELINE.md) and isolated callback-to-credits checks. Physical J and Tab verification remains with the creator.

## Milestone D · Approved for private development

- Checkpointed approved C locally at bb5f7aeeeac54b256a64cf32a491a9b0c3396959. Kept C as F5.
- Added a separate F6 survival encounter after the restored letter, five navigable door connections, physical sight and hearing, low movement, sprint recovery, two shutter hides, capture, retry and F1 comfort settings.
- Verified a complete automated route through failure and recovery. [Report](docs/HIDING_AND_SURVIVAL.md). Creator approved D overall. Promoted survival to F5 and retained C for F6.

## Unreleased · Milestone C closure

- Promoted creator-approved B (17/17) in local commit 99c50bf. The creator subsequently passed 20/20 C tests and approved C for F5.
- Added an inherited F6 scene with twelve encounter definitions, movement and story gates, single-actor presentation, spatial effects and two comfort settings.
- Reused V2’s rig and adapted existing clips. Added mesh, placement, gameplay, capture and timing tools. [Review report](docs/HORROR_ENCOUNTER_DIRECTOR.md).

## Unreleased · Milestone B closed

- Built an [inherited F6 shift](docs/NORTHLINE_PROGRESSION.md) on local A checkpoint 7c57fbb. Added the captioned call, one-shot outage, restricted electrical access, staff records, four vehicle searches, crash evidence and ELEC-02.
- Adapted the existing toolbox and screwdriver sequence to gate restoration. Added journal history, ID and replayable dashcam audio. Retained the existing Visitor V2 endpoint.
- Captured 52 Godot stills and a short cut. Verified the route, alternatives, regressions and Iris Xe performance. Creator passed 17/17 manual checks and approved promotion to F5.

## Unreleased · Milestone A closure

- Added the [private expanded station](docs/NORTHLINE_EXPANSION.md) with six split aisles, four storage rows, employee room, one-way exit, outside breaker, four pumps, eight parking bays, five original vehicles, highway and crash bank.
- Extended the existing circuit, audio, rain and wet-surface bindings. Retained the approved phone call, blackout, maintenance and three Visitor V2 sightings. Added candidate-only direction overrides, traversal tests, measurements and a [review gallery](reviews/northline_expanded/README.md).
- Promoted the expansion to F5 after positive creator feedback. Retained the smaller V2.4 layout, V1 and separate review scenes. Pinned legacy tests to their authored station.

## Unreleased · V2.4 · Visitor production closed

- Recorded 20/20 manual passes. Promoted Visitor V2 to the private F5 build, retained the original F6 fallback and separate V2 review scene, and made the automated route check the configured main scene and loaded model.
- Retained the Field Journal prewarming change. First-open latency remains technical debt. The creator accepted the existing encounters and flagged their predictability and limited fear response for later design work.
- Documented [regressions and the local private checkpoint](docs/VISITOR_V2_CLOSURE.md). No new scares, environment changes or Task 014 work.

## Unreleased · R4 / V2.3 Phases B and C

- Recorded Phase A candidate approval. Added the [rigged Visitor, six clips and private review scene](docs/VISITOR_V2_RUNTIME.md). Adjusted only the candidate aisle position for shelf clearance. F5 keeps the original Visitor.
- Prepared Field Journal glyphs during loading. Added timing, clearance and comparison checks, first-person views and a silent animation preview. Creator playtesting and release rights remain pending.

## Unreleased · R4 / V2.3 Phase A

- Recorded acceptance of V2.2's technical foundation and the request for artistic correction. Added a [private corrected study](docs/VISITOR_V2_PRODUCTION.md), revised shoulder and neck binding, facial contours, wet hair, clothing, 2K maps and matched comparisons. Visual approval remains pending. The playable Visitor is unchanged.

## Unreleased · R4 / V2.2

- Recorded Game Director approval of V2.1. Added a private [Visitor V2 Blender study](docs/VISITOR_V2_PRODUCTION.md), matched deformation comparisons, 2K color, normal and ORM maps, temporary pose checks and review images. Creator review and targeted corrections remain pending. No changes to the in-game Visitor.

## Unreleased · R4 / V2.1

- Inspected the supplied Visitor V2 source in Blender and recorded [technical findings and 20 review images](docs/VISITOR_V2_ASSET_INSPECTION.md). Licensing remains unverified. The existing Visitor and encounters are unchanged.

## Unreleased · Task 013

- Recorded creator approval and saved Task 012 locally at `bd02409` above `e317c93`.
- Added [The Visitor](reviews/task013/README.md), a reusable skinned figure with an oilskin coat and three animations. [Cesium Man attribution and changes](docs/ASSET_LICENSES.md). Cost $0.
- Extended Lights Out after maintenance through the front window and back to the stockroom. Three optional sightings share one actor, a spatial cue and a local light transition. Existing movement, input, collision and renderer settings remain in place.
- Added a graphical encounter route, extended puzzle coverage through the new endpoint and checked the HUD in bright and dark views. [Creator instructions](README.md#playtest-task-013--the-visitor).
- Fit all 17 objectives above the journal footer. [Iris Xe traversal](docs/PERFORMANCE.md#task-013--the-visitor) averaged 60.05 FPS with the journal deferred. First opening can still hitch.

## Task 012

- Creator approved all 16 checks. Puzzle enjoyment 7/10, moderate difficulty.

- Recorded full creator approval of 010.2 and 011, including physical Tab. Checkpointed 011 locally at `e317c93`.
- Added reusable inventory locks, a three-wheel toolbox, two environmental clues, optional hints, a reusable screwdriver and a hidden letter. Moved the preview past the search. Journal entries follow discoveries in any order.
- Added [captures and puzzle checks](reviews/task012/README.md). Corrected the full clue page and verified both 720p views at 60.04 FPS. [New credits](docs/ASSET_LICENSES.md).

## Task 011

- Recorded the 010.2 creator review and checkpointed it locally at 8b7bb12 with skill metadata in aed602f. Physical Tab was confirmed in the follow-up.
- Added scene-local key items, reusable pickup, the original brass key and a printed staff memo. Extended Lights Out through discovery and retained the development preview.
- Added the four-section Field Journal with J, mouse and keyboard navigation, document review and event-based clues. Retained the cinematic notice style for pickups.
- Added [captures and focused regression checks](reviews/task011/README.md). Verified the shelf contact after correcting a buried prop. The graphical route averaged 59.92 FPS on Iris Xe.

## Task 010.2

- Checkpointed 010.1 locally at 4186d06. Creator confirmed gameplay reliability and approximately 60 FPS. UI scored 8/10 with 13/14 checks passed.
- Removed objective and telephone panels, trim, objective icons, boxed Tab hint and slide motion. Added Bebas Neue headings, plain completion text and centered caller subtitles. [Visual review](reviews/task010_2/README.md) approved with 8/9 checks and 9/10 UI. Tab recall was later confirmed.
- Added a repository skill for native Godot UI and expanded graphical regression coverage.

## Task 010.1

- Checkpointed Task 010 at bf3ff15. Partial creator approval, 13/16 at 60 FPS and 6/10 horror intensity. The final gameplay reliability check was open at that point.
- Redesigned objectives, checklist, delivery slips, key prompts and caller captions. Bundled Barlow Condensed and Source Sans 3. Renamed chapters I and III Closing Time and Lights Out.
- Clarified directions and door or power status. Fixed stale Tab feedback at the end of the call. Added [before and after captures](reviews/task010_1/README.md) and UI checks.
- Final graphical route passed 126 checks at 60.02 FPS on Iris Xe. [Both measurements](docs/PERFORMANCE.md#task-0101-after-hours) include occasional slow frames.

## Unreleased · Task 010

- Saved approved Task 009 locally at `c2484c0`. Confirmed full creator acceptance of Tasks 007–009.
- Added the closing sheet, restocking, delivery records, checkout call, timed subtitles, blackout and cabinet reset. Tab recalls the objective. The preview stops after one unresolved disturbance.
- Reused station circuits, spatial cues, products and switch parts. Added the [route test](tools/shift_review.gd) and [creator checklist](README.md#playtest-the-night-shift--task-010).
- The 720p graphical route passed at 60.04 FPS on repeat. The first run averaged 55.17 FPS and missed one waypoint. See [performance](docs/PERFORMANCE.md#task-010-night-shift).

## Unreleased · Task 009

- Preserved Task 008 locally at `c1963a7` with visual approval documented in `801ea1e`. Full acceptance subsequently confirmed.
- Added nine buses, crossfaded rain, wind, distant thunder, canopy patter, powered fixture audio, surface footsteps and interaction sounds. Four positional cues are available for future use. No horror events run.
- Added [credits](docs/ASSET_LICENSES.md#task-009-audio-credits), [audio checks and benchmarks](docs/PERFORMANCE.md#task-009-spatial-audio), a [stereo recording](reviews/task009/northline.wav) and [listening steps](README.md#listen-to-northline--task-009). Creator passed all 14 checks at 60 FPS with no reported issues.

## Unreleased · Task 008

- Saved the reviewed Task 007 working state as `cff05ca`. Creator approved all 14 checks including graphics.
- Added six lighting circuits, cooler and checkout lighting, soft floor contact shading, depth fog, glow, exterior rain and wet Asphalt001 reflections. Added configurable quality controls and a projected 14 m flashlight shared by all three levels.
- Extended automated and graphical checks. Recorded [18 captures, performance comparisons, validation and playtest instructions](reviews/task008/README.md). The creator approved the visuals. All manual checks subsequently approved.

## Unreleased · Task 007

- Recorded creator approval of Task 006 and local checkpoint `febda24`. F5 now runs the gas station. The test room and showcase remain available with F6.
- Furnished the shop, workstation, stockroom and forecourt with six CC0 models. Added reusable collision wrappers, static merchandise batches and fictional signage.
- Expanded the [station checks](tools/station_review.gd), documented the showcase count and captured the [furnishing review](reviews/task007/README.md).

## Unreleased · Task 006

- Verified the Task 005 creator pass and local checkpoint `c2db97a`.
- Added an F6 nighttime station with checkout, two switched rear rooms, three named doors, storefront glazing and a bounded forecourt. F5 remains the test room.
- Integrated three CC0 PBR sets and a CC0 carton. Extended model validation and recorded the [source manifest](art_source/third_party/task006.json).
- Added repeatable station checks, uncapped Iris Xe measurements and [review captures](reviews/task006/README.md).

## Unreleased · Task 005

- Added Blender automation, validation, a local Codex skill and an asset showcase for F6.
- Added the original breaker cabinet and James Ray Cock’s CC0 Steel Frame Shelves 02 with local collision wrappers.
- Recorded Task 004 creator approval and checkpoint `bbe9606`.

## Unreleased · Task 004

- Added the camera-mounted F flashlight and an adjoining utility room for darkness and shadow checks.
- Added a reusable hinged door with a swept obstruction check, lock support and contextual prompts.
- Extracted the electrical switch into a reusable prop and connected both room circuits.
- Prepared optional audio hooks, kept the test button and saved the creator-approved Task 003 checkpoint.

## Unreleased · Task 003

- Added a reusable interaction component and a 2 m camera ray with first-hit blocking, focus checks and single-press E activation.
- Added a center dot and fading contextual prompt with a shared theme.
- Added temporary wall controls for the west ceiling light and a two-state indicator.
- Recorded creator playtesting of Tasks 001 and 002 at 60 FPS and verified the installed Blender version.

## Unreleased · Task 002

- Added subtle grounded head bob, strafe lean and a smooth sprint FOV transition to the player.
- Added Inspector controls for camera comfort and independently disabling sprint FOV.
- Saved the Task 001 checkpoint locally and documented regression testing, graphical benchmarking and the proposed horror and asset workflow.

## Unreleased · Task 001

- Added a reusable first-person player with adjustable walking, sprinting, mouse sensitivity and field of view.
- Set the enclosed test room as the startup scene. Added three obstacles, static collisions, ambient light and two ceiling fixtures.
- Configured movement keys and a 1280 × 720 viewport. Preserved Mobile, Direct3D 12 and Jolt.
- Expanded Git ignore rules and documented the design, implementation and manual checks.

See [Progress](docs/PROGRESS.md) for verification status.
