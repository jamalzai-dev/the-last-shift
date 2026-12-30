# Hiding and survival · Milestone D

**Closed.** The creator approved D overall for F5. No individual manual results supplied. The following historical record describes the candidate before approval.

 The creator approved C on all 20 manual checks. Local checkpoint `bb5f7aeeeac54b256a64cf32a491a9b0c3396959` follows `99c50bf9045ba5cfc5558c1477625dc11662fd74`. The 66-file selective commit includes 12 representative stills. Extra images, large films and older loose sources stayed local. The staged runtime passed isolated import and startup. C remains F5 with its Inspector comfort flags, 12 events and eight pose variants. The residual journal hitch, occasional long frames, environmental finishing and unverified redistribution rights carry forward.

D inherits C through [northline_survival_review.tscn](../scenes/levels/northline_survival_review.tscn). The F6 comparison remains available. No publication or renderer changes.

[Gameplay gallery](../reviews/northline_survival/README.md) · [Route map](../reviews/northline_survival/routes.svg) · [Verification](../reviews/northline_survival/verification.txt) · [File inventory](../reviews/northline_survival/files.txt)

## First play

1. Open project.godot with Godot 4.8 Stable. Open **scenes/levels/northline_survival_review.tscn** in the FileSystem dock and press **F6**. F8 stops play. Keep Encounters seed at zero. Click to recapture the pointer after Esc or focus loss.
2. Press **F1** during play for Comfort. Use keyboard or mouse, then Esc or Resume shift. The game saves preferences locally when the panel closes.
3. Use WASD and mouse, E to interact, F for light, Tab for the objective and J for the journal. Read the clipboard, restock Dairy, inspect both deliveries and log them. Answer the phone. Space disconnects the call. Follow the existing [investigation](NORTHLINE_PROGRESSION.md) through the outage.
4. Restore electricity, use the screwdriver at the checkout vent and close the handwritten message. Listen for metal and a second set of steps. Hold Shift to run and Ctrl to crouch. Turn corners to break sight. Face a shutter directly and press E to enter. Look through the grille and press E again when the approach is free. A watched entry can give you away.
5. Once the footsteps fade, visit the front glass beside 01 Pantry. Follow the objective back to the stockroom doors for the existing chapter boundary.

## Creator checks

Play once before watching the videos. Record where the threat first felt physical, whether the cues made sense and whether waiting was tense or tedious.

- [ ] Check the checklist, stockroom and phone. Compare the ordinary shift and blackout atmosphere with F5. Verify close apparitions remain harmless.
- [ ] Try the transition with the staff door open and closed. Judge the reaction time, first footfalls and gait.
- [ ] Try the staff route, service lot and shelves. Compare sprint, walking and crouch noise. Exhaust sprint, let it recover and stand beside cover.
- [ ] Enter each shutter twice. Turn, pause and listen inside. Try leaving while blocked. Compare a witnessed entry with one made after a turn. Check face, hands, feet, grilles, door frames and spatial sound.
- [ ] Stay at checkout for capture. Test both buttons with mouse and keyboard across separate runs. Retry twice. Check journal, items, lights, electrical door, inputs and warning time. Restart shift should return to a fresh checklist.
- [ ] Compare motion, stings, captions, volume and flashing. Reopen to check persistence. Test focus loss. Watch for hitches on first journal use and entry into cover.
- [ ] Finish after surviving an outdoor search and a locker search. Check for extra scares, stuck prompts or blocked objectives.

## Encounter and knowledge

[Survival](../scripts/survival/survival.gd) listens for the first WINDOW objective with electricity restored and MESSAGE recorded. Closing the letter is the handoff. It cancels any psychological event, clears effects and suspends the director's scheduling, input and destination ticks. Only the physical controller can capture. The same V2 actor retains 17,800 triangles, 40 joints, up to four weights, PBR textures and clips. The physical capsule is inactive outside this encounter.

The mark must be outside the camera frustum, at least six metres away and pass floor, body, door sweep and collision checks. The recorded mark was (3.18, 0, −2.86), behind the aisle end. The Visitor pauses for 2.3 seconds and approaches the vent. The first five seconds protect the player. Retries add 2.5 seconds. Failure to initialize or find a safe mark returns control to the chapter and logs a warning.

[Hunter](../scripts/survival/hunter.gd) moves between dormant, manifesting, stalking, investigating, pursuing, searching, inspecting, capturing and withdrawing. State entry resets timers and cancels incompatible work. A committed door crossing survives changes in attention. Story panels and released mouse focus gate the simulation. Comfort pauses the tree.

- Roughly ten samples per second test the head and two lower heights. A 120° cone, 19 m range, close peripheral checks and the director's glazing and viewport checks determine visibility. A directed flashlight can extend range to 24 m. Stockroom light, exterior exposure, crouch and visible sample count affect recognition. Full indoor exposure typically takes about 0.6 s. A glimpse decays.
- Real footfalls emit 14 m sprint, 5.6 m walk and 1.65 m crouch events. Doors and cargo reach 12 m and the shutter latch 5.2 m before attenuation. Obstructions and indoor transitions shorten range. Accepted sounds carry a category, four-second lifetime and 0.38–1.1 m position error. No microphone or UI noise tracking. Enemy door actions bypass the player's interaction signal.
- The Visitor stalks at 1.58 m/s, investigates at 2.28 and pursues at 4.04 against a 4.5 sprint. No adaptive speed bonus. Loss of sight stops target updates immediately. After about 0.65 s it investigates the remembered point or newer sound. Variable 16–24 second searches use goals within 5.5 m, pauses and occasional inspections. New evidence can restart the search. Failed approaches get a temporary exclusion.
- A seen entry requires actual visibility and accumulated attention during movement. Only that knowledge authorizes opening a shutter on the occupant. Sound may attract a visit, pause and rattle without discovery. Ordinary evasion can also succeed. Withdrawal walks away and checks the frustum or nine occlusion rays after 2.1 seconds. Rays start beyond the grille when occupied. Watching can prolong departure. On release the director gets 110 seconds of quiet and resumes the original window and stockroom checks.

## Movement and navigation

The [floor bake](../tools/survival_bake.gd) samples the installed runtime geometry outside gameplay. On a 0.4 m grid it checks floor height, normals, clearance with a 0.415 m radius, 1.94 m tall cylinder and swept edges including diagonal corner clearance. The compressed resource has 16,276 floor samples. The graph adds ten door endpoints once. It covers shop, service rooms, parking, forecourt and walkable road. It excludes slopes, the upper bank, elevated surfaces, solid props and unwalkable margins. A player on the bank may escape pursuit. Rebuild after moving structural collision or furniture.

Godot's [AStar3D](https://docs.godotengine.org/en/stable/classes/class_astar3d.html) supports directed edges and path weights. The [navigation link documentation](https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_using_navigationlinks.html) separates connectivity from physically moving through a link. Here [routes.gd](../scripts/survival/routes.gd) handles that split directly. The graph disconnects locked edges, penalizes shut leaves and allows the emergency exit only outwards. At a threshold the Visitor requests opening, waits for both leaves where paired and physically crosses. Existing door sweeps include the hostile body. It never unlocks ELECTRICAL. The exit interlock remains player-specific.

A 0.355 m radius, 1.87 m capsule uses CharacterBody3D, acceleration and capped yaw. Path updates for moving targets are limited to about every 0.62 seconds and 0.86 m of change. The final step still collides. Three stalled attempts trigger recovery. We placed a solid barrier in an aisle, confirmed the stop, removed it and reached the goal. Vehicle hulls constrain routes. Moving cargo lids have no separate moving route graph. Tight turns can still brush hands and the procedural stride has no foot IK.

The player keeps the approved controller and named actions. Ctrl lowers the capsule from 1.8 to 1.05 m and the eye from 1.65 to 0.88 m. A clearance query gates standing. Crouching moves at 1.42 m/s and drops footstep level by 10 dB. The ten-second sprint reserve starts refilling after 1.2 s at 18.5% per second. Exhaustion permits walking at 2.8 m/s and re-enables sprint at 37%. Breath and brief text signal recovery.

| Map | Position X, Z in metres | Use |
| --- | --- | --- |
| 1 | 5.63, −8.52 | Enter staff locker from the south |
| 2 | −9.46, −6.03 | Enter receiving cabinet from the east |
| 3 | 8.8, 0.35 | Crouch behind the till |
| 4 | −5.85, 3.65 | Break sight between Pantry and Grocery |
| 5 | −3.1, −9.2 | Turn behind receiving racks |
| 6 | 12.25, −2 | Use the bins along the service wall |
| 7 | 15.6, −5.45 | Stay low north of the hatchback |
| 8 | 15.6, 4.5 | Break sight behind the pickup bed |

Only 1 and 2 are enclosed. The other positions illustrate cover from particular directions. The first-hit E ray, local angle, range, standing clearance and a swept capsule validate entry. A 1.38 s sequence lifts the shutter, eases the player inside, turns toward the grille, closes and limits yaw and pitch. The light goes out inside and restores on exit. Exit checks include the Visitor. A blocked approach keeps the player inside until clear. The shutters use original procedural geometry and the station kit.

## Capture, recovery and presentation

Capture requires pursuit with fresh detection or confirmed inspection with the shutter raised, a forward target within 1.12 m, a clear solid ray, no protection and over 0.29 seconds of valid contact. The near pose leans and tilts, an impact sounds and the view fades down. The failure screen takes about 1.15 seconds. One guarded selection retries or reloads the current scene. There is no existing main menu.

The checkpoint lives in the running shift. It snapshots chapter, objective, finished objectives, clues, papers, inventory, flashlight, switches, seven door leaves including locks, motion and exit state, and four vehicle panels. Retry restores these in place and resets camera stance, velocity, endurance, shelter, effects and perception at (8.83, 0.005, 0.35). The completed installation and retired pickups remain in that scene. Inventory restores by assignment without acquisition signals. The director stays suspended through retry. No disk save or rewinding of weather, animation clocks or optional random history.

[Gait](../scripts/survival/gait.gd) layers lower-body swing, knee lift, counter-swing, scanning, reaching and contact lean over Observation. Steps follow distance travelled. Reused concrete and wet contacts, lowered bracket warning, inhale, joint, impact, latch and original doors use existing buses. Rain and normal station sound continue. No new score. F1 controls reduced flashing, quieter accents, reduced camera bob, lean and sprint FOV, an entry veil, dialogue subtitles and game volume. Only these options save to `user://northline_comfort.cfg`. No system volume changes. Reduced flashing covers director effects. Existing environmental pulses such as the wreck lamps remain.

## Review boundary

Actual renderer footage uses scripted input and staged positions for repeatable tests. Fear, fairness, motion comfort and other hardware need human review. Inspect near-camera cropping, dark grilles, locker readability, sharp turns, doorway hesitation, occasional long frames and the quiet wait after losing sight. The face, hair and fabric retain existing limitations. No Windows executable was built. This project lacks export_presets.cfg and installed 4.8.stable template locations lacked windows_release_x86_64.exe. No download or distribution was attempted. Keep existing private-use and source restrictions.

## Performance and optimization

Measurements used the installed Godot 4.8 Stable runner on Intel Iris Xe at 1280 × 720, Mobile D3D12 and the existing display settings. Movie capture, forced frame rates and screenshot runs are excluded from the timing table. Durations are milliseconds. The two render columns show medians from the viewport, not total simulation time. Samples are frames. Each segment is from one run, with the alternate experiments identified below.

| Segment | Frames | FPS | p95 | p99 | Max | Render CPU | Render GPU |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| C historical reference | — | 60.04 | 17.01 | 17.18 | 28.12 | — | 9.48 |
| C fresh unforced route | 11,406 | 60.01 | 17.14 | 17.61 | 54.37 | 2.13 | 5.77 |
| D full shift including retry | 10,204 | 60.02 | 17.20 | 17.76 | 43.15 | 2.33 | 7.20 |
| Powered shift | 2,269 | 59.98 | 17.17 | 20.21 | 30.44 | 2.63 | 11.31 |
| Blackout and repair | 4,877 | 60.04 | 17.21 | 17.61 | 37.55 | 2.01 | 5.64 |
| Earlier visible apparitions | 88 | 60.05 | 17.01 | 17.34 | 17.34 | 3.73 | 12.11 |
| Manifesting | 205 | 60.03 | 17.15 | 17.41 | 17.80 | 2.42 | 5.39 |
| Stalking indoors | 296 | 60.04 | 17.21 | 17.48 | 17.67 | 2.30 | 4.46 |
| Food Mart pursuit | 48 | 60.04 | 17.09 | 17.36 | 17.36 | 2.23 | 7.05 |
| Stockroom door crossing, separate | 78 | 60.04 | 17.13 | 17.71 | 17.71 | 2.28 | 8.60 |
| Stockroom pursuit, separate | 62 | 60.06 | 17.04 | 18.34 | 18.34 | 1.66 | 8.23 |
| Exterior pursuit, separate | 130 | 60.03 | 17.05 | 17.20 | 17.59 | 4.17 | 12.27 |
| Enclosed hiding | 1,515 | 60.04 | 17.23 | 17.64 | 26.28 | 2.72 | 5.06 |
| Open search, exterior run | 1,252 | 60.04 | 17.16 | 17.48 | 39.51 | 3.50 | 12.31 |
| Witnessed inspection, separate | 169 | 60.04 | 17.30 | 17.92 | 18.05 | 2.75 | 13.17 |
| Capture | 69 | 60.00 | 17.36 | 17.76 | 17.76 | 2.01 | 8.47 |
| Failure screen | 83 | 60.03 | 17.23 | 17.38 | 17.38 | 1.99 | 7.37 |
| First 1.2 s of retry | 71 | 60.07 | 17.21 | 17.62 | 17.62 | 2.06 | 2.58 |
| Escape and chapter return | 683 | 59.95 | 17.16 | 18.21 | 43.15 | 2.65 | 8.06 |

The directly comparable 2,080-frame camera sweeps both averaged 60.04 FPS. C and D setup took 3.81 and 3.56 s respectively, with scene re-entry at 2.17 and 2.03 s. Static memory rose from 191.59 to 206.82 MiB, rendering from 691.77 to 699.98 MiB. Full D peaked at 742.41 MiB of rendering memory with a 220.28 MiB end-of-run static reading. The first journal sample peaked at 27.93 ms on C and 21.19 ms on D. The prewarm remains in place. Historical signature turn stress was 59.10 FPS. Full routes have different event histories and durations, so the render-time difference cannot be assigned solely to AI.

D's route reached ready in 4.10 s including harness setup. Graph creation took 58.91 ms once. Over 2,206 active ticks, AI including motion and navigation averaged 0.476 ms and peaked at 3.87 ms. Eight path queries cost 4.83 ms together. The outdoor run averaged 0.763 ms per active tick with 12.79 ms across 13 plans. There is no graph rebuild during play. Sensing is throttled, sound is event-driven and the same actor, clips and speakers are reused. The camera sweep's rain peak rose from 17.70 to 34.76 ms, while pursuit p99 stayed under 19 ms. The worst full-run frame fell after withdrawal. The trace does not isolate its cause. No resolution or quality cuts were made.

First-use upper bounds include the whole segment. A separate short run peaked at 29.14 ms during manifestation and the unseen enclosure run reached 30.61 ms inside. That run's return to exploration peaked at 37.93 ms and briefly averaged 59.61 FPS as other checks began. The full shift measured 1,147.7 ms from capture to failure UI and 66.9 ms across an injected four-tick Enter press through retry. This last figure includes input delivery. The data support near-60 averages, with outliers above the 16.67 ms frame budget.

## Verification and developer launch

Run in PowerShell at the project root. The isolated SceneTree harness simulates focus, mouse capture and scripted input. It positions the player at selected props and uses real movement and first-hit actions between checks. Only the story case takes the full investigation path. Individual cases arrange a known initial state. There are no debug hotkeys in F6.

```powershell
$godot = 'D:\Softwares\godot\Godot_v4.8-stable_win64_console.exe'
& $godot --path . --script res://tools/survival_review.gd -- story measure
& $godot --path . --script res://tools/expanded_benchmark.gd -- survival
& $godot --headless --audio-driver WASAPI --max-fps 120 --path . --script res://tools/survival_routes.gd
foreach ($case in 'sense','cover','hide','seen','stock','chase','twice','restart','detail') {
    & $godot --path . --script res://tools/survival_review.gd -- $case
}
```

Use one case per process. Add `measure` after a case to collect timings or `shots` to regenerate its named review images. The latter overwrites matching outputs. Avoid using movie or fixed-FPS timing for performance claims. The offline bake command is in [the asset pipeline](ASSET_PIPELINE.md).

**D checks.** The full graphical run passed 360 assertions through failure, restored key and power state, escape and chapter limit. The navigation run passed 29. Perception, protected states, invalid positioning, blocked exits, stamina and reacquisition passed 28. Two failures and retries passed 31, and full restart passed 12. Graphical checks covered sustained pursuit, outdoor evasion, reached and locked doors, both enclosures, seen entry and unseen search. Comfort effect, gain, headroom, pause, focus and quiet capture checks passed at 960 × 540, 1280 × 720 and 1920 × 1080. User preference writes were disabled in automation.

**C and fallbacks.** Isolated regression runs covered the original station, expanded route and shift, inventory, puzzle, journal, spatial audio, earlier Visitor assets, full progression and the director's library. UI suites passed at all three sizes. The working tree also passed 119 director logic checks, 77 director edge checks and 74 progression edge checks, including early key paths. F5 and F6 graphical launches passed. See the [selected test record](../reviews/northline_survival/verification.txt) for counts and earlier failures.

**Next decision.** Complete the creator checks above. Log a location and the last action for any unfair capture, loss of control or slow frame. Keep C as the default until the creator decides on D.
