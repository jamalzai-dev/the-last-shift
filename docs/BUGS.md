# Bugs

## Task 012 · Maintenance

- Creator confirmed physical Tab and all 16 Task 011 checks. Keep the isolated 124.86 ms frame below open for recurrence only.
- The old pump ray now hits the service plate first. Kept that ray for the tag and checked the pump body 0.5 m higher. Both passed. A correct early code also now appears under Completed before any pickup.
- The sixth clue initially crossed the footer. Tightened spacing on long lists and checked rendered bounds at three sizes. Both items now fit together. Close flashlight views can wash out paper and the shaft. E opens the full reading view independently of illumination.
- Initial scene parsing, typed input and stale extracted texture UID errors were resolved. The GLB uses embedded mode 2. Repeat and fresh imports passed. OS focus and capture remain simulated in the puzzle suite. Check physical controls during [creator review](../README.md#playtest-task-012--maintenance).

## Task 011 · Discovery and focus

- **Tab** was unchecked in the creator review. No defect reproduced with synthetic physical key events at spawn, after a real fade, objective changes, checklist and memo closure, the call, blackout, focus loss and click recapture. Echoes did not restart the fade. Fresh presses replaced it. The existing gameplay gate requires focus and capture. A journal uses Tab for navigation. Creator follow-up is recorded above.
- The first key target worked while the mesh was inside the shelf. Moved it onto the actual board and added a mesh-surface check. The key is small and the beam can wash out the brass at close range. Look for the red tag. Check discovery distance in person.
- An accelerated headless fixture reported two objects and one resource in use at shutdown. The normal-speed WASAPI fixture passed cleanly. Allow playback to retire before teardown. A test counting every TextureRect after adding scrolling was too broad. It now checks the actual visible item texture.
- The full route contained one 124.86 ms frame. Its cause is unknown. [Measurements](PERFORMANCE.md).

## Task 010.1 · UI and reliability

- A caption could retain a previous wrapped height and overlap the prompt. The centered container now fits the active line. Tightened overlapping form and notice label bounds and tested the longest line against a locked door.
- A late Tab recall could outlast the call. The silent transition now dismisses it. A disabled electrical switch reports No power without letting E bypass the blackout.
- The first size test compared logical canvas units with output pixels. The corrected test checks the rendered image size. Both graphical routes reached the preview and restarted. No reproducible progression blocker. Physical cursor return and the creator’s unchecked final reliability item remain open.

## Task 010 · Narrative review

- The solid rack colliders hid the delivery cartons from E. Shallow targeting shapes now reach past the rack faces. Checked both with the camera ray. Corrected clipboard line spacing after 720p inspection.
- Accelerated Dummy playback could hold the knock voice through the first ring. The controller explicitly stops it when the call starts. The initial scripted walk also caught the checkout corner and picked up desktop mouse motion. The test now walks through the rear gap and isolates scripted aim. Production look remains enabled outside reading.
- The accelerated station regression passed its assertions but reported outstanding playback at shutdown. Verbose output identified wet1.wav and open.wav. The known accelerated Jolt job warning also appeared during development. Normal-speed WASAPI station and audio retests exited cleanly.
- In one VSync run the utility waypoint check failed before a successful switch and breaker test. The repeat stopped grounded 1.23 cm from the target, within the unchanged 10 cm threshold. The first miss and intermittent stalls remain unexplained.
- The cabinet uses its existing stationary collision box. The small swinging door is visual. Check close-up clipping, cue audibility and the slowest frames in [Performance](PERFORMANCE.md) on desktop.

## Task 009 · Audio review

- The silent Dummy driver retained active Ogg playback references at forced shutdown. The station skips continuous audio and the weather timer on Dummy. Use WASAPI for sound checks. Older accelerated harnesses that quit with one-shots in flight also reported outstanding resources. Releasing the scene before quitting and allowing the mixer to finish cleared the showcase test. See [Godot issue 76745](https://github.com/godotengine/godot/issues/76745). One accelerated movement run repeated the Jolt job-limit warning. Normal-speed Windows audio retests finished cleanly.
- The recorded master and individual signals passed automated checks. Creator listening passed. No microphone or speaker-path recording. There is no detailed wall occlusion. The phone is a recorded ring, with no verified handset model. The roof, wet steps and knocks are designed layers or edits. Electrical hums are synthesized.

## Task 008 · Night review

- The creator confirmed the final Task 007 graphics check. Startup, graphical traversal and inspection of fresh captures including both types of glass found no reproducible defect before checkpoint `cff05ca`.
- A temporary test cleared the active SpotLight3D projector without retaining the texture. Godot reported `Parameter "t" is null` in `texture_remove_from_decal_atlas` once per scene despite exit 0. Retaining a Texture2D reference through the swap and restoring it produced a clean three-scene run with identical restored images. The tracked effect benchmark already holds this reference. Gameplay only toggles visibility.
- A 25.80 ms maximum occurred in the sustained checkout run. The full Task 008 desktop review subsequently passed.

## Furnishing review · Task 007

- The dummy renderer returned identity transforms for every MultiMesh instance, causing eight false placement failures. Check counts headlessly and use the graphical `placement` pass to inspect actual transforms. All eight bays passed on D3D12.
- The first automated walk and sprint lost simulated capture. The station harness now isolates OS focus notifications in memory. Both routes reached their endpoints. The separate controller regression still tests focus loss. No production input code changed.
- The Task 005 showcase script emits 19 passes. Setup and spawn account for 3, shelf 6, cabinet 7 and switch/flashlight 3. The one conditional normal-map check applies to the shelf because the cabinet uses color and metallic/roughness only. All expected branches ran. No earlier tracked script or 20-pass log was found to substantiate a removal, rename, consolidation or skip. The historical total remains unconfirmed. No assertion was added to change it.

## Station review · Task 006

Closed leaves initially showed slivers of the next room. Added station-specific stops and inspected the rear view again. Direct contact can pause the conservative swing check even when opening away from the player. Backing off resumes the action. Tested all three doors in both directions. Watch for confusing feedback in the desktop playtest. The forecourt has a collision limit at the road without a physical roadblock.

## Intermittent mouse look

The creator reports that camera movement now works on both the laptop touchpad and touchscreen. The earlier intermittent issue is no longer reproducible. The root cause remains unconfirmed.

## Jolt job warning during automated tests

Some accelerated Task 003 headless movement runs reported that Jolt exceeded its job capacity. All assertions passed. The creator reported no corresponding problem during the normal Task 003 playtest.

Task 004’s normal-speed headless checks completed without the Jolt job-capacity warning. Keep the existing physics settings and record the scene, activity and frequency if it recurs.

When reporting an issue, include the Godot version, renderer, hardware, steps to reproduce, expected and actual behavior, and any debugger output. Record the fix and retest result before closing it.
