# The Last Shift

## First complete playable baseline · v1.0.0-rc1

The creator completed the standalone game and approved it as the starting point for creative review. The budget remains $0. Keep the game and its evidence private.

- **Godot 4.8 Stable** · Open project.godot and press **F5** for the [complete game](scenes/levels/northline_final_review.tscn). Use F8 to stop.
- **Windows x64** · Launch `builds/windows/release_candidate/The Last Shift.exe` with all companion files in place. The original package is local and excluded from Git.
- **Progress** · Both entries share one campaign and preferences. Use Continue to keep an existing shift. Confirming New game replaces it. Esc pauses, F1 opens Comfort, J opens the Journal and Tab recalls your task.
- **Development history** · Run an earlier scene directly with **F6**. The following milestone sections describe their original checkpoints. Earlier references to F5 are historical.

[Creative review brief](docs/CREATIVE_REVIEW.md) · [Release and controls](docs/RELEASE_CANDIDATE.md) · [Baseline evidence](reviews/final_release_candidate/BASELINE.md) · [Use restrictions](docs/ASSET_LICENSES.md)

## Milestone D · Survival fallback

Open [northline_survival_review.tscn](scenes/levels/northline_survival_review.tscn) in Godot 4.8 Stable and press **F6**. C remains available by F6 in northline_horror_review.tscn. Follow the normal shift through power restoration, then read and close the paper behind the checkout vent. Hold Shift to sprint, Ctrl to crouch and press E at a shutter to enter or leave. F1 opens Comfort. Lose the Visitor, return to the Pantry window and follow the objective to the stockroom doors. F8 stops play.

[Playtest and engineering report](docs/HIDING_AND_SURVIVAL.md) · [Spoilers, video and route map](reviews/northline_survival/README.md)

## Milestone C · Horror fallback

The creator passed 20/20 manual tests. Open [the approved horror shift](scenes/levels/northline_horror_review.tscn) and press **F6**. F8 stops play. Follow the same duties, key investigation and restoration. After the letter visit the front glass by Pantry, then the stockroom doors. The story can finish without a sighting. Leave the seed at zero for the first run.

Under Encounters, Comfort offers Reduced Flashing and Quiet Stings. No gameplay key changes. [Director, controls and results](docs/HORROR_ENCOUNTER_DIRECTOR.md) · [Spoiler gallery](reviews/northline_horror/README.md)

## Milestone B · Approved fallback

Open [the B scene](scenes/levels/northline_progression_review.tscn) and press **F6**. F8 stops play. The creator passed 17/17 manual checks. Read the clipboard at checkout. Follow the duties, listen through the call and try the exterior ELECTRICAL handle. E interacts, F toggles light, Tab recalls the task and J opens the journal. Space hangs up.

[Playtest and spoilers](docs/NORTHLINE_PROGRESSION.md) · [Gameplay evidence](reviews/northline_progression/README.md)

## Milestone A · Fallback

**F6** runs [expanded NORTHLINE](scenes/levels/northline_expanded_review.tscn) in Godot 4.8 Stable. Runtime batches appear on play. **F8** stops it. Use **F6** with [the earlier station](scenes/levels/northline.tscn) to replay the smaller layout. [Route and results](docs/NORTHLINE_EXPANSION.md) · [Gallery](reviews/northline_expanded/README.md)

Start behind checkout. Follow the clipboard. After the call use F and exit through STAFF or the main doors. Electrical is outside, north along the parking wall. Return through the main doors. The push bar only works from inside. Tab recalls directions. Earlier sections below describe the builds at their respective checkpoints.

## V2.4 · Private development build

**Visitor V2 is the default.** The creator passed all 20 manual checks and approved the character, motion, encounters, integration and performance. Character production is closed. The current sightings are predictable and need more variation in future encounter design. First opening the Field Journal can still cause a short hitch.

| Launch in Godot 4.8 | Scene | Visitor |
| --- | --- | --- |
| **F6** | [NORTHLINE](scenes/levels/northline.tscn) | Approved V2 |
| **F6** with the review scene open | [V2 review](scenes/levels/visitor_v2_review.tscn) | Same V2 for visual checks |
| **F6** with the base station open | [Gas station](scenes/levels/gas_station.tscn) | Original V1 fallback |

From the project root run `& 'D:\Softwares\godot\Godot_v4.8-stable_win64_console.exe' --path .` in PowerShell for the default build. No scene argument or model flag is needed.

[In-game views](docs/VISITOR_V2_CLOSURE.md#automated-verification) · [Production and verification](docs/VISITOR_V2_RUNTIME.md) · [Private checkpoint](docs/VISITOR_V2_CLOSURE.md). Keep the build private. Generated-output and reference redistribution rights remain unverified.

## Playtest Task 013 · The Visitor

Start **F5** in Godot 4.8 Stable, Mobile / Direct3D 12 at 1280 × 720. Focus the game, keep normal sound levels and leave the flashlight off for the first pass. Complete [maintenance](#playtest-task-012--maintenance) through the vent letter. Try the next two objectives without checking the images first. Press **Tab** if you lose the thread.

<details>
<summary>Creator route and acceptance checks · spoilers</summary>

1. During the earlier pump tag trip and the blackout, check for an empty station. The figure should first be possible after closing the hidden letter and completing the earlier shift jobs.
2. Leave the till via the rear passage. Follow the counter side of Dairy to the front. Turn toward **01 Pantry**, then stand about a metre back from the glass between Pantry and the entrance. Face out between the pumps. Look slightly toward pump **01**. Give the view a second. Check the lowered head and raised, uneven arms against the rain.
3. Keep looking as the objective changes. The figure stays still. Turn a full quarter turn to face along the windows, then look back. Check that the space is empty. No forced camera movement or input lock should occur.
4. Listen for a low mechanical swell behind you. Face down the gap between **01 Pantry** and **02 Grocery** from the window. Wait about five seconds. Check the hand heights, subtle idle, head-led turn, planted feet and slow exit behind Grocery. Watch above the shelf for a hard cut.
5. Walk down that gap. At the back end of Pantry, stop and turn left toward **STOCKROOM**. Check the near figure just left of the frame. Stay there through a single smooth light dip. The room should recover with the figure gone. Repeat with **F** already on and check that the beam stays on.
6. Approach the stockroom threshold. Check **End of preview**, free movement, the door, both rear switches, **Tab** and **J**. Review the letter, return to the front and walk back again. Nothing should replay or roll back.
7. On another pass, open **J**, close it, release the pointer with **Esc**, switch focus and click back in. The scene should wait for gameplay input to resume. Stop with **F8** during a sighting and restart with **F5**. Expect a fresh checklist, restored lighting, no figure, no leftover cue and empty inventory.
8. Try looking at the floor, walking to the window, waiting three seconds, then sprinting by a different aisle to the stockroom. The two locations alone must finish the preview. Check that the figure never obstructs movement or E.

Report which sightings you noticed without guidance, any visible pop or clipping, tension out of 10, cue direction, physical input reliability and FPS or stalls. [V2 captures and checks](docs/VISITOR_V2_RUNTIME.md) · [Original V1 captures](reviews/task013/README.md).

</details>

## Playtest Task 012 · Maintenance

Open Godot 4.8 Stable, press **F5** at 1280 × 720 and focus the game. Use **E** within 2 m. Try the puzzle unaided first. **Tab** recalls the objective and **J** opens the Field Journal. The lock offers optional **H** hints. [Actual game frames and checks](reviews/task012/README.md) contain spoilers.

<details>
<summary>Creator route and acceptance checks · spoilers</summary>

1. At spawn, face the wall behind checkout and try the vent. Check the screwdriver prompt. Follow [the original route](#playtest-the-night-shift--task-010) through the restored lights and footsteps. Try the green locker before taking the key. Check the missing-key feedback.
2. Read the optional memo beside the breaker. In the stockroom, take the red-tagged key above the right delivery box. Use it on locker **7** on the back wall. Stand close, then step back to clear the swing. Close and reopen it. The key stays in Items.
3. Read the maintenance note inside. Leave through the shop entrance, walk between the pumps and inspect the yellow **SERVICE 02** plate on the left pump as you approach from the shop. Check both clues and the ordering note in **J**.
4. Return to the red toolbox beside the locker. Open with **E**. Test **W**, **F**, **J**, mouse look and Alt+Tab. The game should ignore gameplay input while the dial is open. Try **H** repeatedly, **Esc** and mouse Back. Check capture, recapturing with left-click after focus loss if needed.
5. Reopen. Use Left/Right to select and Up/Down to turn, or click the upper/lower wheel and try scrolling. Submit a wrong code with **Enter**. Retry with **027**, preserving the zero. Click **Unlock**. Check the lid swing and take the screwdriver with **E**. Repeated presses must give only one tool.
6. Face the loose wall vent behind the till. Press **E** to use the screwdriver, then **E** on the exposed paper. Close with **Esc**. Check the forecourt objective, free movement, Tab, both items, completed objectives and paper review in **J**.
7. **F8**, then **F5**. Check empty journal, closed locks, covered message and original shift. Try typing the correct digits before finding any clues, taking the tool early and finishing the shift. Check for invented entries, duplicated cues or stuck input.
8. Report legibility at 960 × 540 and 1920 × 1080, hint use, discovery time, physical controls, tension, FPS and any repeated stalls.

</details>

## Playtest Task 011 · Field Journal

Reload Godot 4.8 Stable, press **F5** at 1280 × 720 and focus the window. [Review screenshots](reviews/task011/README.md).

1. **Tab** recalls the current objective. Try at spawn, after nine seconds, after changing tasks and after closing paper. Hold it and tap twice. Check again during the call, in darkness and after **Alt+Tab**, refocus and left-click. Report which step, focus state and keyboard failed if any.
2. Open **J** before touching the checklist. Browse Objectives, Items, Documents and Clues by mouse or keyboard. Try **W**, **F**, **E**, mouse look and focus loss. Check for empty pages, still controls and continuing rain. **J**, **Esc** or Close journal returns to play.
3. Follow the [shift route](#playtest-the-night-shift--task-010). Open discovered papers from Documents. **E** or **Esc** returns to the same entry. Check the marks and both slips. Watch for clues appearing only after the associated event. The journal is unavailable during critical dialogue and transitions.
4. After the footsteps, read the staff memo beside the breaker with **E**. Check the right stockroom rack above the delivery box. Compare room light and **F**. Collect the tagged key with **E**. Check the notice, locker objective, item detail and completed objective. On another run take it early and skip the memo.
5. Use **F8** then **F5** to confirm a clean restart. Check readability at 960 × 540 and 1920 × 1080. Report physical Tab separately, any missed interactions, confusion, FPS and pauses.

## Review After Hours · Task 010.1

Reload in Godot 4.8 Stable. Use **F5** at 1280 × 720. Try the first run without opening the route below. [Compare screens](reviews/task010_1/README.md).

1. Let the opening task fade and press **Tab** twice. Check that only one instruction appears and you know where to start.
2. Open the clipboard with **E**. Check all four jobs. Try movement, look, clicking, **F** and Alt+Tab while reading. Close with **Esc**, then repeat with **E**. Verify that the cursor, prompts and movement return normally.
3. Restock the milk. Reopen the checklist and check the first two ticks. Read the deliveries in either order. Use **Tab** after the first to find the remaining box. Follow the register instruction.
4. Answer the phone. Check all four lines against bright lights and dark shelves. Aim at a door to check prompt clearance. Press **Tab** during the last line. The listening task should clear during the silence.
5. Check the **F** hint and the **No power** message in darkness. Restore power, test the switches and recall the spare key objective with **Tab**.
6. Check readability at 1920 × 1080 and 960 × 540. Report confusing directions, clipping, FPS and stalls.
7. **Reliability** — repeat the route with early and repeated E presses. Stop with **F8** during a call and restart with **F5**. Check for skipped jobs, stuck controls, duplicate cues or errors. Record this separately from the UI review.

## Playtest the night shift · Task 010

Reload in Godot 4.8 Stable. Press **F5** at 1280 × 720 with sound. Time a first playthrough before consulting the route below. **Tab** recalls the current task. Use **E** within 2 m. Check legibility, comfort, frame pacing and whether the station gives enough direction. For the earlier free exploration and listening checks, leave the clipboard untouched.

<details>
<summary>Creator route and expected results · spoilers</summary>

1. Start behind checkout. Try the phone early. Look down at the clipboard beside it and press **E**. Try walking, moving the mouse, clicking and pressing **F**. The sheet should stay still. Close with **E** or **Esc**. Reopen, switch away and back, then close. Check mouse capture and **Tab** after the notice fades.
2. Leave through the rear counter gap. Open **STOCKROOM** with **E**. Take the top carton from the floor stack on the left. Go to **03 DAIRY** near the till. Face the gap on the checkout side beside the milk offer. Press **E** and watch the milk appear. Repeat E and check that nothing duplicates.
3. Go back to the stockroom. Read the delivery slips on the back and right shelves in either order. Close each with **E** or **Esc**. Check **Tab** after one. Listen for a single sequence of knocks from the shopfront after both. Leave the stockroom light off to test restoration.
4. Return behind checkout. Use **E** on the register. Let the phone ring twice, approach and press **E**. It should stop immediately. Try E again. Check the four lines, pauses and readability while looking around. There is no voice track.
5. After the last line, wait eight seconds. Check the shop, cooler, signs, wet reflections, canopy and hums. Rain and wind should continue. Use **F** and go through **ELECTRICAL** beside checkout. Test the wall switch. It cannot restore power.
6. Open the cabinet under HIGH VOLTAGE with **E**. Press again during motion, then once the reset prompt appears. Check the door closes, power and hums return and the stockroom stays off. Test the wall switches again. Listen for a single set of footsteps, then follow the spare key objective before checking the locker objective and **Tab**. Free movement continues.
7. Stop with **F8**, then **F5** again. Check the original lights, carton, shelf gap, closed cabinet and clipboard objective. Repeat once during a call to check cleanup. Report elapsed time, FPS or stalls, physical controls, sound direction, tension, dialogue pacing and any glitches.

</details>

## Listen to NORTHLINE · Task 009

[13.6-second stereo gameplay sample](reviews/task009/northline.wav) · [Sound credits and terms](docs/ASSET_LICENSES.md#task-009-audio-credits) · [Measurements](docs/PERFORMANCE.md#task-009-spatial-audio)

1. Reload the project after import. Use **F5** at a comfortable volume, preferably with headphones. Stand still, then turn near the cooler and checkout. Listen for direction, distance and fatigue. No footsteps should play at rest.
2. Walk the tile aisle, hold **Shift** to sprint, then push straight against a closed door. Listen for faster steps, then silence from the shoes. Use **E** to open. Enter each rear room and compare concrete with tile.
3. Toggle both wall switches with **E**. Each local hum should follow its own power while rain continues. Tap **F** on and off. Check for a single click each time. Stand in a closing door’s path and step clear. The impact belongs at the frame.
4. Walk through EXIT slowly, pause near the threshold and sprint out under the canopy. Compare rain, roof patter and wet footfalls. Return inside and listen for a smooth transition. Stay for two minutes to check loop seams and distant thunder.
5. Report any abrupt cuts, repeated sounds, harsh frequencies, missing cues or stalls at 1280 × 720. The phone and horror cues stay silent until the relevant shift tasks.

## Playtest the rainy station · Task 008

Press **F5** in Godot 4.8 Stable to run [northline.tscn](scenes/levels/northline.tscn). Open the [test room](scenes/levels/test_room.tscn) or [asset showcase](scenes/levels/asset_showcase.tscn) and press **F6** for development checks. See the [night review and comparison](reviews/task008/README.md).

1. Check the register, phone, receipts, shift sheet and view of the pumps from checkout. Leave through the rear counter gap. Walk and Shift-sprint down all four passages, including beside the cooler. Inspect glass, stock, price cards and shelf contact. Watch the rain through the windows and check the warmer light over the till.
2. Aim at each rear door from about 1 m away. Verify the name and **E** prompt. Push against the closed door, step back, open it and walk through. Try closing while in its path. Check **Something is blocking the door.** and step clear to resume.
3. Look back at the wall beside each doorway. Press **E** on the switch. Only that room and its fixture should change. Use **F** to inspect the shelves, cartons and electrical cabinet in darkness. Check the beam at arm’s length and across the room, including shadow edges. Restore both lights.
4. Open the door under EXIT. Walk to the canopy and sprint back. Walk around a pump and look back at the fascia reflections. Rain should fall beyond the canopy edges and stop at the shop roof. Test windows, wheel stops, pump islands, guardrails and the road limit. Check for snags, floating props, visible seams, light leaks and prompts through walls.
5. Check FPS at 1280 × 720 inside, outside and with the beam on. Try Esc and left-click to recapture. Stop with **F8**. Record comfort, stalls and issues in [Progress](docs/PROGRESS.md) and [Bugs](docs/BUGS.md).

## Run the prototype

1. Open Godot 4.8 Stable. In Project Manager, choose **Import**, select this folder's `project.godot`, and open the project. If it was already open during file changes, reload the project first.
2. Press **F5** to run the main scene. Focus the game window. The target window size is 1280 × 720. An embedded game may appear scaled.
3. Press **F8** in the editor to stop.

The Windows editor on the development PC is `D:\Softwares\godot\Godot_v4.8-stable_win64.exe`. No plugins are needed.

## Asset showcase · Task 005

Open `scenes/levels/asset_showcase.tscn` and press **F6**. Inspect the cabinet and storage shelf with the existing player. Press **E** on the switch left of the cabinet to toggle the inspection lights. Use **F** for flashlight views. See [Asset pipeline](docs/ASSET_PIPELINE.md) for dimensions, commands and checks.

## Manual playtest for Task 004

1. Open the test room and press **F6**. The flashlight starts off. Tap **F** to turn it on, hold it for two seconds and confirm it stays on. Release and tap again. Try **Esc** and **Alt+Tab** while using F or E. Refocus and left-click to recapture the cursor.
2. Walk toward the far wall. The utility door is left of the old wall controls. At about 1.5 m, aim at the leaf and check **Open door**. Back past 2 m and try E. Walk into the closed door to check collision, then open it and walk through. Aim at the open leaf to see **Close door**.
3. Stand just inside and near the center of the doorway. Aim at the open leaf to your side and press **E**. It should advance toward you, pause at **Something is blocking the door.**, and finish when you move clear. Tap E during the swing to check that the animation stays consistent.
4. Inside, turn back toward the doorway. Aim at the switch beside it and press **E**. The room light and indicator should go off while the main room stays lit. Use **F** to inspect the rear wall, floor and props. Check shadows and aim near a closed door or wall seam to check for visible light leakage. Use the switch again to restore the light.
5. Stop with **F8**. Open `scenes/levels/test_room.tscn`, select **UtilityDoor**, and enable **Starts Locked** in the Inspector. Run again and verify **The door is locked.** at the door, including after E. Stop and restore the checkbox.
6. Retest the original switch and button, sprint, mouse look and HUD. Watch the editor FPS monitor while walking through the doorway with the flashlight on. Record feel, shadow quality and performance in [Progress](docs/PROGRESS.md).

## Task 003 regression checks

1. Run the test room with **F6**. From spawn, walk straight between the counter and crate until you are about 1.5 m from the far wall. Aim the dot slightly down at the left switch.
2. Look for **ELECTRICAL SWITCH** above **E  Turn light off**. Hold **E** for two seconds. The rocker, green indicator and left ceiling light should change once. The right light stays on. Release E and press again to restore the light.
3. Aim at the red button to the right. Check **TEST BUTTON** above **E  Press button**. Press E twice, releasing between presses. The indicator should go from amber to green and back, and the cap should move.
4. Aim between the controls and step back beyond 2 m. At each point check the prompt fades away and E has no effect. Move closer and sweep the dot between the controls to check for stale text or flicker.
5. Aim at a control, press **Esc**, then E. Left-click to resume. Repeat after switching away with **Alt+Tab** and back. Check that E works only with the game focused and the cursor captured.
6. Try looking around with the touchpad and touchscreen. Check HUD readability at 1280 × 720, 1920 × 1080 and a narrower window. Watch FPS and frame pacing while moving and toggling the light. Stop with **F8**.

Record results in [Progress](docs/PROGRESS.md) and any reproducible issues in [Bugs](docs/BUGS.md).

## Movement regression checks

| Step | What to check |
| --- | --- |
| 1. Stand still after launch | You face a clear aisle. A counter is on the left, with a low crate and tall cabinet on the right. You stay on the floor without shaking or sinking. |
| 2. Move the mouse while idle | Turn through a full circle. Look up and down to both stops. The camera should stop short of vertical without flipping. |
| 3. Walk, strafe and stop | Test W, A, S and D, then W+A. Check braking, the slight left/right lean, and equal straight and diagonal speed. Look up while walking and check that you stay grounded. Release the keys and watch the camera settle. |
| 4. Hold W in the aisle | Press and release Shift while holding W. Check that the quicker step rhythm and slight FOV increase ease in and out. Hold Shift while stationary to confirm the FOV stays at base. |
| 5. Test walls and obstacles | Walk and sprint into each surface head-on and at an angle. You should stop or slide without passing through it. Keep pressing into a wall head-on and confirm the camera settles. |
| 6. Test capture and focus | Press Esc while moving, move the mouse, then left-click in the game. Confirm movement brakes, look pauses and recapture resumes control. Repeat by using Alt+Tab to leave and return, then click back into the game. |
| 7. Test comfort controls | Stop with F8. In the player Inspector set **Camera Motion Intensity** to 0, run again and check that bob and lean are gone while sprint FOV still works. Try **Camera Motion Enabled** off, then restore motion and set **Sprint FOV Increase** to 0 to check independent FOV control. Restore the defaults listed in the architecture notes. |
| 8. Inspect lighting and measure performance | Confirm the left fixture casts a shadow and obstacle edges are readable. Follow the performance procedure below. |

Record physical control, comfort, lighting and stutter observations in [Progress](docs/PROGRESS.md) and any reproducible issues in [Bugs](docs/BUGS.md). See the [Inspector defaults](docs/ARCHITECTURE.md) and [performance procedure](docs/PERFORMANCE.md).

## Project notes

- [Game design](docs/GAME_DESIGN.md) · [Roadmap](docs/ROADMAP.md) · [Changelog](CHANGELOG.md)
- [Architecture and tuning](docs/ARCHITECTURE.md) · [Decisions](docs/DECISIONS.md)
- [Art direction](docs/ART_DIRECTION.md) · [UI and controls](docs/UI_UX.md) · [Asset licenses](docs/ASSET_LICENSES.md)
