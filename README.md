# The Last Shift

A first-person psychological horror game about a rainy overnight shift at an isolated roadside gas station. The current prototype tests movement, camera comfort and two interactive wall controls in a 10 × 8 × 3 m room.

## Run the prototype

1. Open Godot 4.8 Stable. In Project Manager, choose **Import**, select this folder's `project.godot`, and open the project. If it was already open during file changes, reload the project first.
2. Press **F5** to run the main scene. Focus the game window. The target window size is 1280 × 720. An embedded game may appear scaled.
3. Press **F8** in the editor to stop.

The Windows editor on the development PC is `D:\Softwares\godot\Godot_v4.8-stable_win64.exe`. No plugins are needed.

## Manual playtest for Task 003

1. Press **F5**. From spawn, walk straight between the counter and crate until you are about 1.5 m from the far wall. Aim the dot slightly down at the left switch.
2. Look for **ELECTRICAL SWITCH** above **E  Toggle light**. Hold **E** for two seconds. The rocker, green indicator and left ceiling light should change once. The right light stays on. Release E and press again to restore the light.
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
