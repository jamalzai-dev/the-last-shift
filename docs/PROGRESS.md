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

## Task 002 · Implementation and automated checks

- [x] Verified the renderer, driver, physics and window configuration. Created the local Task 001 checkpoint `c7ac555` with cache and build exclusions checked.
- [x] Added movement-driven head bob, strafe lean and sprint FOV with independent Inspector controls.
- [x] Clean imports and player script startup checks passed on Godot `4.8.stable.official.6b1d9928d`.
- [x] At fixed render steps of 60 and 120 FPS, verified existing input logic, speeds, acceleration, braking, diagonals, pitch, floor contact, spawn and collisions with every wall and obstacle. Tested the five Input Map actions with synthetic key presses and releases.
- [x] Verified walk and sprint camera motion, neutral return on stops and sustained wall contact, zero intensity and enable toggle, independent FOV disable, focus-loss handling and exact neutral over repeated cycles. Used a temporary headless script with simulated mouse mode.
- [x] Updated the horror direction and proposed asset workflow. Added the [performance test procedure](PERFORMANCE.md).
- [x] Ran matched 60-second idle and moving graphical samples on Iris Xe at 1280 × 720. Both builds averaged about 60 FPS with VSync. Recorded frame intervals and CPU/GPU render timings in the [benchmark results](PERFORMANCE.md).

## Desktop acceptance

- [ ] Open the project in the Windows editor and run with F5.
- [ ] Check physical keyboard and mouse input, focus changes and collisions in play.
- [ ] Assess camera comfort, including the motion and FOV controls.
- [ ] Inspect visibility and shadows, and observe visible stutter while playing.

Follow the [playtest steps](../README.md). Record the machine, outcome and any issues before marking these complete.
