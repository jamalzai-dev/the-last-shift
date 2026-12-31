# The Last Shift · Private Windows release candidate 1

**Creator-approved first complete playable baseline · v1.0.0-rc1.** The creator finished the entire standalone game and approved its technical foundation. The earlier engineering verdict was a conditional pass. That record and its limitations remain below. No individual manual results were supplied. See the [creator’s assessment](CREATIVE_REVIEW.md).

The annotated local tag `v1.0.0-rc1` resolves to the Milestone F preservation commit. Use `git rev-parse "v1.0.0-rc1^{commit}"` for the full hash. The tag annotation and the local sidecar `builds/windows/v1.0.0-rc1.txt` associate the commit with this package and its manifest. The executable predates the source checkpoint. The original package was retained as built.

[Replay checklist](#creator-playtest) · [Evidence and spoilers](../reviews/final_release_candidate/BASELINE.md) · [Test ledger](../reviews/final_release_candidate/verification.txt) · [File inventory](../reviews/final_release_candidate/files.txt)

## Creator playtest

1. Leave `builds/windows/release_candidate/` together. Launch **The Last Shift.exe** directly. Alternatively, use Godot 4.8 Stable, open the project and press F5 for `scenes/levels/northline_final_review.tscn`. Use F6 on `northline_survival_review.tscn` for D. The two E entries share the same save. An existing late checkpoint was present during final QA. **Try Continue first.** Copy the whole local data folder elsewhere before New game if you want to retain an existing campaign. No edits to the save are necessary.
2. In Settings choose Picture → Windowed, 1280 × 720, VSync on, Full lighting and 100% scale for comparison. Verify that controls, subtitles, steady flashes, quieter scares and reduced motion suit you. Immediately after Continue, press physical J to open and close the Journal and Tab to recall the task. Check mouse and keyboard focus, arrows and Enter, and Esc to back out. Check persisted settings after exiting and reopening.
3. Confirm New game when ready to replace the checkpoint. Use the mouse and WASD, Shift to sprint, Ctrl to crouch, E to use, F for light, J for Journal, Tab to recall the task, Esc to close or pause and F1 for Comfort. Read the clipboard at checkout. Get the milk carton from the stockroom, restock dairy, inspect the two deliveries and log them at the register. Let the phone call finish once. Try Space to hang up on another run.
4. During the outage, test the exterior ELECTRICAL handle on the parking side. Read Staff records, inspect vehicles and follow the skid marks to the grey sedan. Look for ID, dashcam, tracks and the yellow ELEC-02 key near the drain. Quit to desktop and Continue. Check pickups, evidence, local switches, door lock and flashlight.
5. Unlock ELECTRICAL. Read the breaker memo. Check above the right delivery for the brass key, then open locker 7. Check the yellow pump tag. The toolbox solution is **027**. Take the screwdriver, unscrew the breaker cabinet and reset it. Wait for the footsteps. Use the screwdriver at the checkout vent and read the letter.
6. Allow a capture once, retry and check inventory and warning time. Break line of sight and listen. Try the Staff shutter after turning a corner. Face it and press E to enter, wait for withdrawal, then E to leave. A witnessed entry is unsafe. Check changes in movement speed, turning, hands near door frames, grille visibility and sound direction. Try pause and resume outside the capture transition. Exit and Continue after escape.
7. Visit the front glass by Pantry, walk back between Pantry and Grocery to the stockroom, then answer the checkout phone. Close the return slip. Walk past the pumps to the yellow highway lines. Turn back toward the canopy if you want to see the last appearance. Let the voice and fade finish. Verify credits → Main menu → Continue. Try facing away on replay. Confirm a fresh shift only after checking replay.
8. Report your verdict, route, display settings, clarity of cues, any hitch or collision and the nearest objective for each issue. Judge tension, narrative impact, comfort and voice balance at your normal playback level. This is a repeatable checklist, with no individual creator outcomes inferred from overall approval.

## Baseline and boundaries

The approved C checkpoint was bb5f7aeeeac54b256a64cf32a491a9b0c3396959. The creator approved D overall, with no itemized D results supplied. The local checkpoint **deabe7a80aa94128c0140b57e55fe57d066628d5** promotes northline_survival_review.tscn. Its staged runtime passed isolated import, controller parsing, 120-frame headless and graphical starts, 29 navigation checks and the 2,080-frame sweep. The C and earlier fallbacks, both Visitors and original Blender files remain. Git 2.55, Blender 5.3.1 and Godot 4.8.stable.official.6b1d9928d were verified locally.

The existing J and Tab serialization in project.godot was excluded from the D commit. The 210 previously excluded files and 19 additional loose D review outputs were left in place. Milestone F includes only the main scene change in project.godot. The existing J and Tab differences remain in the working tree. Build outputs and redundant captures remain outside Git. No remote push or distribution.

## Story and presentation

The ordinary duties, caller, disconnected line, blackout, staff files, cars, accident, maintenance puzzle, handwritten warning and hostile incident remain intact. Survival unlocks the Pantry and stockroom return. A second ring leads to a return slip stamped **23:59:58**, the dashcam time. Lee recognizes their own handwriting describing former employee Eli Ward’s wreck, the key at the drain and the call. The phone is already ringing again. The player abandons the shift.

At the highway the Visitor appears beneath the canopy. The approved take repeats “I can see the lights. I’m almost there.” Look remains free. Neither line of sight nor turning around gates completion. After nine seconds the scene hands off to credits, then the menu. Keeping the departure save makes a missed sighting replayable. No second chase, new map or alternate antagonist was added.

## Visuals, movement and navigation

- Mixed adjacent product facings within existing shelf profiles, marked receiving cartons, added broken aisle paint and a clearance sign. Existing batching, room dimensions, shelving, switches, CRT, refrigeration, weather and interaction anchors remain.
- Smoothed shoulders, roof and trunk sections, revised glass, cabin and trim on two sedans. The new saloon and wreck have 15,872 and 17,054 triangles respectively, each with five meshes and twelve materials. Added compartment struts, trim, labels and service details. The other vehicles retain their main silhouettes. Rendered views cover the store, staff and stock areas, rain, parking, wreck, blackout, torch and restoration.
- The gait now blends stride length, support phase, lean and reaching. Reduced arm excursion helps on tight turns. Existing speed, stamina, acceleration, crouch clearance and footstep detection remain. The upper bank is still outside the graph. Staying above the approach for three seconds leads to a local investigation, search and withdrawal. In the staged bank case withdrawal began at 25.72 s and the actor became dormant at 27.83 s. This avoids a repeated unreachable target. It can still give a player a refuge.
- The final world inherits the approved station. Most visual and behavior changes check for Finale. Shared changes include appended narrative IDs, Journal spacing, common blackout code and a dormant look-only flag. D keeps its prior ending.

## Interface and audio

An in-game canopy still and rain keep the start screen independent of the station. Front owns focus, loading and pause. The station is pausable. The parent remains interactive. Restart, replacement and abandonment prompt first. Active capture, seating, loading and final transition limit pause changes. The failure screen retains its own retry. The single F1 page uses the same preferences as Settings. Focus loss pauses normal controlled play. Checkpoint notifications use the existing HUD.

Window sizes are 960 × 540, 1280 × 720 and 1920 × 1080. Fullscreen uses the desktop. Lighting switches glow and fixture shadows. Scale choices are 75%, 85% and 100%. Physical movement letters and sensitivity are adjustable. Action keys remain fixed. UI follows viewport stretch without an independent text scale. Comfort can suppress captions, soften horror cues, steady hazard lights and reduce camera motion including sprint FOV.

Rain, wind, thunder, powered loops, refrigeration, CRT, relay, telephone, dashcam, steps, doors, breathing, pursuit and capture reuse the existing assets and positional mix. The Weather control groups Ambience and Environment. Effects covers movement, interactions, horror and UI. Dialogue controls Voice. Master applies globally. There is no music layer. Weather ducks by up to 5.5 dB during voice playback. The menu rain stops before world entry and the end fades the master by up to 42 dB before returning to menu levels. The return call reuses the opening and the departure samples the same approved take from 4.4 s. Audio assertions cover sources, power and transitions. They cannot certify perceived loudness, every overlap or absence of clipping. No replacement voice or music was generated.

## Persistence

The current user directory is `%APPDATA%\Godot\app_userdata\The Last Shift\`. Settings are in after_hours.cfg, with the older comfort values used as a fallback. One campaign lives in night.shift. The data-only version 1 JSON includes objective, inventory flags, document, clue and completed-task IDs, important locks, opened doors and cargo, light and circuit state, survival flag and encounter history. Power is explicit even when the player remembers the combination and restores electricity before opening locker 7. Earlier v1 saves infer power from progress.

Each write validates the schema, bounds, uniqueness and state relationships, flushes a temporary file, verifies a SHA-256 line and reads the result back before rotating an intact primary into .bak. A lone intact .tmp is protected before reuse. Continue prefers a valid primary, then backup, then temporary recovery, with damage feedback. This detects accidental damage. It does not authenticate a save or guarantee survival of storage failure.

Only authored milestones and stable evidence changes persist. At the beginning, Continue can return to the clipboard until duties are recorded. Calls, panel animation, exact position, live AI, random generator state and open UI are not serialized. Recovery rebuilds inventory and locks without replaying pickups and uses authored floor positions by the desk or electrical room. A pre-survival Continue restarts the warning. Retry uses D’s in-memory recovery. The escape save suppresses another attack. New game replaces the active slot after confirmation. Progress after the last checkpoint can be lost. QA uses distinct test files in user data.

## Performance and Journal

Windows 11, Intel Iris Xe, Godot Mobile, Direct3D 12, 1280 × 720. No resolution or quality reduction for the timed comparison. Values are individual runs. Capture, accelerated tests and the menu are excluded from gameplay averages.

| Run | Frames | FPS | p95 ms | p99 ms | Worst ms | Median render CPU / GPU ms | Peak rendering MiB |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Historical D reference | — | 60.02 | 17.20 | 17.76 | 43.15 | 2.33 / 7.20 | 742.41 |
| Fresh D story | 10,206 | 60.03 | 17.02 | 17.32 | 49.50 | 2.29 / 10.94 | 742.41 |
| E graphical story | 10,897 | 60.03 | 17.04 | 17.47 | 56.34 | 2.15 / 10.96 | 749.23 |
| Windows release diagnostic | 10,530 | 59.87 | 17.25 | 19.91 | 60.06 | 2.68 / 9.94 | 759.89 |

The E story includes departure. Windows diagnostics use the same executable with a separate test PCK and include two failures and retries. That meter spans duties through closing the final slip. The test continued through credits after the meter stopped. It uses scripted standpoints and real interaction and movement paths between selected points. This measures exported gameplay. It is not a continuous manual playthrough or a frame trace of the unmodified PCK. The release static memory monitor returned zero and is not usable. Iris Xe shares memory, so these are engine rendering counters.

- Matched D/E 2,080-frame sweeps both averaged 60.04 FPS. Loaded rendering memory was 699.98 / 706.79 MiB. Setup was 2,598 / 3,089 ms and restart 1,452 / 1,562 ms. The latter two regressed in these runs. Full story static memory was 220.65 / 223.07 MiB.
- Navigation initialization was 36.26 / 35.36 ms. The active AI measurements were 1,233,538 / 1,117,676 μs over 2,206 ticks each, about 0.56 / 0.51 ms per tick. D’s historical estimates were 58.91 ms and 0.48 ms.
- In the passing Windows diagnostic the outage had a 22.48 ms p99 and the indoor pursuit segment 17.61 ms. The maximum was 60.06 ms. The first unsuccessful diagnostic had a 913.21 ms outlier while other verification work ran. Its clock check ran before disconnection. Extending the test’s wait for the actual objective allowed the next run to observe the natural cut after the last caption. The outlier did not recur in that passing run. No single cause is established.
- Four cycles of home → restore settled at 286.39 / 718.08 MiB, 19 / 2,026 tree nodes and zero reported orphan nodes on every sample. Warm restores took 2.23–2.51 s. No monotonic growth appeared in these four samples. This is a limited stability check, not an overnight soak.

**First-open investigation.** A diagnostic measured two new canvas pipelines on first open and zero on the next two, with worst frame intervals of 24.75, 38.65 and 20.25 ms. The slow second sample rules out treating pipeline count as the sole cause. The original detached glyph preparation remains. The new front end submits a populated Journal layout behind the opaque loading screen for one rendered frame with gameplay paused. In the matching world-only sweeps first/repeat maxima were 21.78 / 17.20 ms in D and 17.00 / 16.93 ms in E. Those sweeps bypass the front end.

| Front-end sample | Ready ms | First / repeat synchronous open ms | First / repeat worst interval ms |
| --- | ---: | ---: | ---: |
| Prior restored departure before added warmup | — | 7.29 / 7.13 | 24.66 / 16.90 |
| Fresh game, final follow-up | 3,173 | 4.48 / 6.14 | 17.47 / 20.45 |
| Restored departure, final follow-up | 3,557 | 16.07 / 18.00 | 27.01 / 29.26 |
| Restored departure during other work | 3,718 | 18.45 / 16.45 | 33.01 / 30.24 |

These front-end probes call the real open function, measuring synchronous work and the worst of 18 post-draw intervals. Ready starts at world load and includes the warmup. Earlier timing included 85 extra frames, so there is no controlled estimate of the warmup’s incremental cost. The populated late page still hitches. No measured claim of elimination or isolated shader, layout or disk cause is justified.

## Verification and exceptions

The following results describe E before promotion. [Milestone F checks](../reviews/final_release_candidate/BASELINE.md#verification-at-preservation) cover the approved F5 baseline in isolation. The creator’s assessment is recorded separately from automated or desktop testing.

[Detailed ledger with timings](../reviews/final_release_candidate/verification.txt) · [Gameplay captures](../reviews/final_release_candidate/BASELINE.md)

| Coverage | Result |
| --- | --- |
| Import and fallback | Clean import, player and final script parses, F5 and F6 headless starts, test room, utility room and asset showcase. Normal-speed station 167, shift 142, audio 84 and Visitor 71 checks. |
| Progression | Expanded route 87, progression edges 74, maintenance 78 and graphical Journal 182. Includes early key, caller and blackout, evidence, puzzle, power, door states and fresh instances. |
| Psychological encounters | 95 checks across turn, shelf, window, beam, cars, highway, glass, echo, companion, broadcast, presence and second. Logic variants 119, edges 77. Different route histories were observed. A given run can miss optional events. |
| Physical threat | Perception 28, witnessed entry 13, stockroom 9, chase 12, repeated capture 31 and bank 8 checks. The real-time E story passed 399. Short investigation passed 201 including the ending facing away. |
| Persistence | New game, overwrite cancellation, pause, restart and preferences exercised. Eleven separate processes each passed nine checks at PROBE, BRING, FIND, CODE, TOOL, OPEN, MESSAGE, WINDOW, RETURN, CALLBACK and LEAVE. Seven recovery cases include bad version, inconsistent ownership, backup, interrupted temporary and damaged saves. Early-code repair and reload passed 12 and 10 checks. |
| Interface | Menu 31, base UI 50 and progression/slip 47 checks per supported size. Additional 1600 × 900 and 1600 × 720 menu runs passed 31 each. Includes preference application, display options, hazard behavior, focus and fit. Check actual desktop scaling manually. |
| Capture | The later screenshot run recorded 420 passes and one failed combined canopy/voice check. The test teleported from checkout to the highway before the 3.5 s callback timer had expired. The two takes share the voice player. The test now allows four seconds before relocation and asserts that the receiver is quiet, the highway audio is playing, the caption and actor are visible and credits fire. Focused callback-to-credits checks passed 19 each toward and away. The full capture suite was not rerun after the test-only change. |
| Release diagnostic | 365 checks passed including New game, pause, normal shift, telephone, blackout, records, lights, psychological encounters, two pursuits and retries, hiding, recovery, ending, credits and menu. A second process passed 11 including persistence and a new shift after credits. No errors or warnings in either final diagnostic log. |
| Ordinary package | The first clean export opened Settings and New game and later completed Continue and exit. The **final rebuilt copy** launched by its own EXE with its production PCK in a clean temporary directory. Continue restored “Abandon the shift” at checkout. Esc paused, mouse Resume worked, F1 opened Comfort, Alt+F4 requested confirmation and Confirm closed the window. Save, backup and settings hashes were identical before and after. No new game was started over the existing personal save. |

**Desktop input qualification.** The desktop automation did not visibly trigger J or Tab. A separate Godot window with the same input map observed logical J and Tab but the same incorrect physical code 4194313 for both, while the gameplay gate was open. With correctly formed physical events 74 and 4194306 the Journal and objective worked. The release diagnostic also passed these actions. Check both on a physical keyboard immediately after Continue. Do not change the preserved project input serialization on the basis of injected events alone.

Accelerated runs exposed Jolt job pressure, timing failures and some Dummy-audio teardown diagnostics. Normal-speed replacement runs are identified in the ledger. An early forced frame-limit shutdown also reported retained resources. Normal exit now stops the rain, releases the world and lets audio drain. Clean interactive exit and the repeated samples above are the relevant checks. Abrupt termination remains outside that guarantee.

## Reproducing focused checks

Run from the project root in PowerShell 7 with the same 4.8 stable editor. Use separate processes and keep the game window in front for desktop checks. The story populates the independent QA fixtures. The following commands use QA saves. The normal executable uses the personal slot.

```powershell
$godot = 'D:\Softwares\godot\Godot_v4.8-stable_win64_console.exe'
& $godot --headless --path . --import
& $godot --headless --path . --script res://scripts/player/player_controller.gd --check-only
& $godot --headless --path . --quit-after 120
& $godot --path . --script res://tools/final_review.gd -- story measure
& $godot --path . --script res://tools/final_review.gd -- ending_only
& $godot --path . --script res://tools/final_review.gd -- ending_only short
& $godot --headless --path . --script res://tools/final_menu.gd -- safe
& $godot --path . --script res://tools/final_menu.gd -- LEAVE repeat
```

For a future diagnostic export only, copy a completed private staging tree into a separate ignored directory. Generate probe.gd there with `python tools/release_probe.py <path-to-probe.gd>`. Attach it to a Node in probe.tscn and set only that copy's main scene to res://probe.tscn. Export its release pack using the same preset into an isolated folder beside a copy of the EXE. Launch the copy with `-- story twice`, then `-- continue shots`. Inspect the logs for RELEASE true, failure counts, DSTAT totals and teardown messages. Never replace the ordinary PCK with this pack.

## Windows release and integrity

The previous template and preset blockers are resolved locally. The exact standard Windows x86-64 release files were extracted using HTTPS ranges from the [official 4.8 stable release](https://github.com/godotengine/godot-builds/releases/tag/4.8-stable) and checked against the ZIP directory CRCs, version file and embedded engine revision `6b1d9928daae3867beddb1110a99468b4b09cf34`. The entire archive was not downloaded or hashed. No paid tools or engine migration. For another machine use the matching standard export templates from the [4.8 archive](https://godotengine.org/download/archive/4.8-stable/). See Godot’s [Windows export](https://docs.godotengine.org/en/4.8/tutorials/export/exporting_for_windows.html), [project export](https://docs.godotengine.org/en/4.8/tutorials/export/exporting_projects.html) and [command line](https://docs.godotengine.org/en/4.8/tutorials/editor/command_line_tutorial.html) references.

Use PowerShell 7 from the root for any future authorized rebuild. Run `./tools/private_windows.ps1`. It checks the editor version and stages the runtime separately under ignored build/. It checks the approved E entry and sets the N icon and version 1.0.0-rc1 in staging. It runs headless import and `--export-release "Private Windows"`, adds notices, writes hashes and verifies them. An existing package gets a separate timestamped sibling. The main scene now matches F5. Keep the original package intact. No rebuild was performed for Milestone F.

The preset produces an unsigned Windows x64 GUI executable with separate PCK and PE product/file version 1.0.0.1. Windows may identify an unknown publisher. No extra runtime DLLs were needed on the tested Windows 11 installation. No clean OS installation test was performed. The release import, export and notices logs contain no engine warnings or errors. The packing log lists 456 entries. Checks found no raw Visitor source, Blender files, test controls, diagnostic entry, tools, reviews, movies or local workspace path. The compiled package contains runtime assets and shared fallback dependencies. The actual EXE was identical to the diagnostic EXE. All 148 staged GD, TSCN, GLB and TRES files matched the corresponding workspace and diagnostic sources. The test PCK and its driver are separate.

**Original preserved package** · `builds/windows/release_candidate/` · 14 files · 198,037,009 bytes (188.86 MiB). Keep all files together. The initial package is retained in ignored build/e_review/first_windows_rc for comparison only.

| File | Bytes |
| --- | ---: |
| The Last Shift.exe | 104,423,424 |
| The Last Shift.pck | 93,441,392 |
| Readme.txt | 1,394 |
| SHA256SUMS.txt | 1,148 |
| Notices/Barlow-OFL.txt | 4,377 |
| Notices/BebasNeue-OFL.txt | 4,337 |
| Notices/Caveat-OFL.txt | 4,385 |
| Notices/CC-BY-3.0.txt | 19,467 |
| Notices/CC-BY-4.0.txt | 18,656 |
| Notices/CesiumMan.md | 1,146 |
| Notices/CesiumMark.txt | 619 |
| Notices/Credits.md | 25,116 |
| Notices/Godot.txt | 87,062 |
| Notices/SourceSans3-LICENSE.md | 4,486 |

All 13 entries in SHA256SUMS.txt passed in both the release directory and the independent copy. The manifest itself matched across the two folders. Hashes are in the [ledger](../reviews/final_release_candidate/verification.txt). Verify again if files are moved or changed.

## Open issues and acceptance

| Severity | Assessment |
| --- | --- |
| Critical or high | No known crash, missing runtime dependency, unrecoverable progression fault or unavoidable capture in the tested paths. This does not cover every possible play order or computer. |
| Medium | Late Journal hitches and intermittent long frames, including an isolated large outlier in the failed diagnostic. Perceived frame pacing, physical J/Tab input, cover fairness, dark cue visibility and full-session sound balance require creator judgment. |
| Minor | Procedural foot drift, occasional hand clearance, simplified facial and hair detail, approximate cargo and collision shapes, static final pose, narrow grille view and the upper-bank refuge. Movement-only remapping, fixed action keys, no independent UI scale and one campaign are deliberate limits. |
| Release restriction | **Private, personal, non-commercial use only.** Visitor V2 generated-output and reference redistribution rights remain unverified. Unsigned executable. No external publication, sharing or distribution clearance. |

The budget remains **$0**. The [asset register](ASSET_LICENSES.md) and packaged notices retain original work, the approved OpenAI Sound telephone performance, credited recordings, fonts, engine and component notices, Cesium attribution and license texts. The review MP4 uses the captured game mix without normalization. It measures −21.15 LUFS and −4.91 dBTP. The encoding preset’s online loudness check flagged that level. No online delivery was requested. The local file preserves the captured dynamics.

**Current status** · Approved for private baseline preservation. The creator reported completion of the standalone journey. Physical J and Tab behavior has no separate creator confirmation. Future work begins with [creative review](CREATIVE_REVIEW.md). No redesign, external review, remote operation or distribution was performed.
