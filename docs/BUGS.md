# Bugs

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
