# Bugs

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
