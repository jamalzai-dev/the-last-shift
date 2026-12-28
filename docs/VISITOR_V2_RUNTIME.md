# Visitor V2 · Approved private runtime

**V2.4 approved and closed.** The creator passed 20/20 manual checks and accepted appearance, animation, integration, the existing encounters and performance. [NORTHLINE](../scenes/levels/northline.tscn) launches V2 with F5. The base station remains the original V1 fallback. First-open journal latency and predictable scares are documented in the [closure report](VISITOR_V2_CLOSURE.md). [Output and reference rights](ASSET_LICENSES.md#v24--private-default) remain unverified. Private use only, $0.

The asset and validation notes below record V2.3 production. The approved character data, clips, three encounters and separate review scene were preserved through promotion.

[Creator instructions](../README.md#playtest-task-013--the-visitor) · [Playtest scene](../scenes/levels/visitor_v2_review.tscn) · [Rigged Blender file](../asset_sources/visitor_v2/working/visitor_v2_rigged.blend) · [Runtime GLB](../assets/models/visitor_v2.glb) · Silent motion preview (local only, `reviews/visitor_v2_runtime/animation.mp4`)

## What to review

Linked gameplay images come from the V2.4 default station. Unlinked filenames and the motion preview refer to the local V2.3 gallery under `reviews/visitor_v2_runtime/`. The [reproduction steps](#reproduction) regenerate those views.

| View | Actual Godot captures |
| --- | --- |
| Rain through the storefront | [Canopy](../reviews/visitor_v24/outside.png) · After looking away (`gone.png`) |
| Between Pantry and Grocery | [Hold](../reviews/visitor_v24/aisle.png) · Turn (`turn.png`) · Departure (`walk.png`) |
| Stockroom | [Close](../reviews/visitor_v24/close.png) · [Flashlight](../reviews/visitor_v24/beam.png) · Dip (`dip.png`) · Recovered (`empty.png`) |

The rain and dark background reduce contrast at the pumps. The aisle gives a clearer read of the hand heights and broken stance. Check that the figure reads as the same person before the face comes into view. At the stockroom the beam strongly brightens the face and exposed chest. Check the hair edges for shimmer and the hands against the door trim. Camera height, lamps, weather and beam come from NORTHLINE. No new art pass. Hair contacts, angular clumps, local shoulder strain and facial limits from Phase A still apply.

The separate motion reel samples all clips in Godot at 12 fps, 960 × 540, 135 frames, 11.25 seconds. It stages the figure closer to the camera down the aisle. The preview holds Observation for 2 s, Idle for 4 s, HeadSnap and Twitch for 1 s each, then Turn and Walk. The live encounter keeps the existing cues, timing and fades. It never triggers the two accent clips. The reel does not measure engine FPS.

## Rig and handoff

The production copy retains the neutral rest mesh, 39 existing bones, original weights and raised asymmetric pose. A floor root now parents the pelvis chain. Lumbar, chest, clavicles, neck, head, upper and lower arms, palms, two joints per digit, thighs, shins and feet use normal linear skinning. Four influences maximum. Preserve Volume remains disabled. Scale is one metre per unit, Blender forward −Y, Godot forward +Z. The rigged file opens at Idle frame zero. Select Visitor in the Action Editor to review individual actions at 24 fps. Scrub only the frame range of each action.

| Clip | Frames inclusive | Use |
| --- | --- | --- |
| Idle | 0–96 | Held start, small delayed breath, return to stillness |
| Observation | 0–48 | Locked pose, equivalent to the controller holding Idle at zero |
| Turn | 0–30 | Two weight transfers, head leads the 90° yaw, local +X finish |
| Walk | 0–48 | Four uneven steps in place, 1.04 m of actor travel per loop |
| HeadSnap | 0–24 | Delayed neck pivot, short hold and return |
| Twitch | 0–24 | Uneven shoulder and wrist impulse with a small recoil |

The [baker](../tools/blender/visitor_v23/motion.py) solves the knees against planted foot targets. It converts world poses to local quaternions, preserves quaternion signs and keys joint offsets. The controller owns translation at 0.52 m/s and takes over the final quarter-turn at 1.25 s. Walk starts at the rotated Turn endpoint. The clip endpoints and Walk loop were checked against the signature pose. The unchanged actor can interrupt Idle mid-breath, so review that subtle transition manually. No IK solver runs in Godot.

| Measurement | Result |
| --- | --- |
| Geometry | 9,046 Blender vertices, 11,383 imported vertices after splits, 17,800 triangles, one mesh, one surface, one skin |
| PBR | Three 2048² PNGs identical to Phase A, sRGB color, tangent normal, linear occlusion / roughness / metallic with zero metal. AO connects separately on export. Godot imports a StandardMaterial3D with all maps. |
| GLB | 13,066,352 bytes, 40 joints, six clips, 24 Hz, named skin, no generated LOD. Retains constant pose tracks to prevent leakage between manually sampled clips. |
| Pose fidelity | Reopened production frame zero versus approved study below 0.000001 m maximum vertex difference. Reimport versus baked source below 0.0000022 m over every keyed frame. |
| Feet and contacts | Reimport support drift below 0.0011 mm at 24 Hz after compensating controller travel. No nonadjacent body triangle crossings in alternate-frame BVH checks. Hair shells excluded. |
| Godot sampling | Width up to 1.285 m, radius 1.131 m about the existing gaze-cull center at 1 m, inside 1.2 m. Lowest vertex between −1.41 and +1.41 mm of floor height. |

[Independent verification](../tools/blender/visitor_v23/verify_motion.py) resets Blender, reads the GLB, checks geometry, weights, normals and durations and samples all six imported actions. Blender's combined ORM sampler warning was checked against the exported channels and identical PNG payloads. Blender creates a helper Icosphere on import. The GLB itself contains only Raincoat. The preview encoder reports strip duration deprecations for Blender 6.0. Tested with 5.3.1.

## Station and tests

[Candidate adapter](../scripts/entities/visitor_candidate.gd) inherits station lighting and replaces only the visual in the inherited scene before the controller binds. Both paths remain Model/AnimationPlayer and Model/Visitor/Skeleton3D/Raincoat. Existing layer 16 outside, layer 4 inside, disabled actor shadows and GI, contact sprite, alpha fade, manual sampling, pause and disappear logic remain in force. No new solid body. No edits to the main station, V1 controller, production encounters, story, input map or renderer settings during this continuation.

[Fit check](../tools/visitor_fit.gd) tested a 2.144 m wide, 2.13 m tall, 0.9 m deep conservative transition box. The doorway intersects the shell, header and trim. Never display the rest-to-signature sweep there. All placements seek Idle before showing. The actual static poses and sampled aisle motion were checked against 114 enabled static collision boxes. The original aisle mark produced a contact at Bay21. Moving only the candidate mark and its associated cue from Z −2.91 to −3.07 cleared the shelf. No remaining sampled vertex penetrations deeper than 2 mm. This checks static boxes and sampled vertices, not continuous triangle collision or every decorative prop.

- Normal-speed graphical V1 and V2 routes passed on Iris Xe with WASAPI. Verified sighting order, returning gaze, journal pause, bearing cue, actor visibility and fade, turn and travel, flashlight, lamp recovery, destination, no replays, all missed and restart during a turn. V2 repeat mixed the Horror bus at −34.65 dB peak. [Performance and journal investigation](PERFORMANCE.md#r4--v23--private-review).
- The headless shift suite passed 128 checks per station, including the phone, blackout, restored power and reset. The graphical candidate journal and puzzle suites passed 182 and 78 checks. All 17 completed objectives fit. The graphical UI suite passed 45 checks per resolution at 960 × 540, 1280 × 720 and 1920 × 1080. Separate bright and dark journal views passed at all three sizes. Automated controls simulate OS focus and capture.
- The initial inherited scene omitted the station lighting base script. Discarded those results, restored inheritance and reran the candidate. One accelerated screenshot run outran WASAPI and failed the two cue completion assertions. Normal-speed verification passed. Accelerated Dummy journal and puzzle runs passed assertions but logged outstanding resources at shutdown. The WASAPI runs exited cleanly.
- The first import logged a missing file while recalculating cache hashes. The old raw import sidecars still point to the prior source location. Two subsequent import checks, controller parsing and 120 headless startup frames ran cleanly. The editor rewrote those two old sidecars on scan. Their original bytes were restored and verified against the pre-work hashes. Future scans may rewrite them again. No old import or source was deleted or moved.
- At the V2.3 gate, selection was pending. V2.4 closed character production without changing the map, scares or progression.

[Selected verification logs](../reviews/visitor_v2_runtime/verification.txt) include the V2 timing runs (finalMeasure and repeat), V1 reference, 74-check real-time capture, 13-check clearance run, journal and puzzle suites, shift, UI and standalone 120-frame graphical startup. The regular, plain and no_mark probes precede the glyph change. The target and startup probes follow it.

## File inventory for this continuation

- Added the rigged blend under `asset_sources/visitor_v2/working`, `assets/models/visitor_v2.glb` and its import preset. Added `motion.py`, `verify_motion.py` and `preview.py` under `tools/blender/visitor_v23`.
- Added `scenes/levels/visitor_v2_review.tscn`, `scripts/entities/visitor_candidate.gd` and its UID. Changed only `scripts/ui/journal.gd` in existing gameplay code.
- Extended `tools/station_review.gd` and `tools/visitor_review.gd`. Added `tools/visitor_fit.gd` and `tools/journal_timing.gd`. The checkpoint keeps verification text under `reviews/visitor_v2_runtime`. Nine PNGs and one MP4 remain local.
- Added this report. Updated README, CHANGELOG and the architecture, asset license, asset pipeline, bugs, performance, progress and V2 production records. Compared the 574 starting files against a pre-work SHA-256 inventory. No files removed. V1 assets, raw and archived sources, Phase A, V2.2, prior images and production scene hashes match.

## Reproduction

Run from the repository root in PowerShell. Generate a fresh staging directory and leave previous source files alone. The export uses the checkpoint's embedded textures. They remain packed in the production copy, which also records this workstation's external texture paths.

```powershell
$b = 'C:\Program Files\Blender Foundation\Blender 5.3\blender.exe'
$g = 'D:\Softwares\godot\Godot_v4.8-stable_win64_console.exe'
$t = 'tools/blender/visitor_v23'
$d = Join-Path $env:TEMP ('visitor-' + [guid]::NewGuid())
& $b -b --factory-startup asset_sources/visitor_v2/working/visitor_v2_corrected.blend --python-exit-code 1 -P "$t/motion.py" -- $d
& $b -b --factory-startup "$d/visitor_v2_rigged.blend" --python-exit-code 1 -P "$t/verify_motion.py" -- "$d/visitor_v2.glb"
& $g --path . --script res://tools/visitor_fit.gd
& $g --path . --script res://tools/visitor_review.gd -- measure
& $g --path . --script res://tools/visitor_review.gd -- v1 measure
& $g --path . --script res://tools/visitor_review.gd -- v2 measure
& $g --path . --script res://tools/journal_timing.gd
& $g --path . --script res://tools/journal_timing.gd -- startup
& $g --path . --script res://tools/journal_review.gd -- v2
& $g --path . --script res://tools/puzzle_review.gd -- v2
& $g --headless --path . --fixed-fps 60 --script res://tools/shift_review.gd -- v2
$frames = New-Item -ItemType Directory "$d/frames"
& $g --path . --resolution 960x540 --fixed-fps 60 --script res://tools/visitor_fit.gd -- preview $frames.FullName
& $b -b --factory-startup --python-exit-code 1 -P "$t/preview.py" -- $frames.FullName "$d/motion.mp4"
```

The unqualified route now tests F5. Pass **v1** for the fallback or **v2** for the preserved review scene. Use **shots out** followed by a fresh, existing directory to keep captures separate from previous reviews. Use normal speed for WASAPI. The tools directory is excluded from editor scanning and tests run directly by script path.

## SHA-256 checkpoints

| Asset | Digest |
| --- | --- |
| Original GLB | `1132b9d9be5154dbd43deffec3e79258d798a535f618896dc7854b916455564c` |
| Phase A corrected blend | `1cd663f2a14037fbe086e85f57f4123d608c69bf1ed93600c445407bea3ae0cb` |
| Production blend | `805554612f87022221edf3106a41d76ff0ae5e5b4f1ad92017ff49c7832cd18a` |
| Embedded GLB | `ec06007e6ad6a25b42e6f7fc9a6315a67f5f3e486c3afc380af50020def174e6` |
