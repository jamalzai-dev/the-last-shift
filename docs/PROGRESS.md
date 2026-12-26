# Progress

`[x]` Completed and verified · `[~]` In progress · `[ ]` Pending · `[!]` Blocked

## Task 001 · Implementation and automated checks

- [x] Verified Godot `4.8.stable.official.6b1d9928d`, Mobile configuration, Jolt and window settings.
- [x] Added project guidance, design notes, playtest steps and Git ignore rules.
- [x] Imported the project, parsed the typed controller and ran the main scene for 120 headless frames. All three commands exited 0 with no reported errors or warnings.
- [x] Checked all five Input Map bindings with synthetic presses and releases.
- [x] Verified spawn, floor contact, eye height, active camera, nine static bodies, ceiling collision and light configuration.
- [x] Tested walking, sprinting, diagonal speed, acceleration, braking, yaw, pitch limits, release/recapture logic and collision with four walls and three obstacles under simulated capture.

The temporary test harness ran outside the project. The dummy display keeps the cursor visible, so the movement tests used an in-memory copy of the controller with simulated mouse mode. The project import, startup and spawn checks used the original files. See [local commands](../AGENTS.md).

## Manual acceptance

- [ ] Open the project in the Windows editor and run with F5.
- [ ] Check physical keyboard and mouse input, comfort, focus changes and collisions in play.
- [ ] Inspect visibility and shadows. Measure frame rate on Iris Xe at 1280 × 720 against the 60 FPS target.

Follow the [playtest steps](../README.md). Record the machine, outcome and any issues before marking these complete.
