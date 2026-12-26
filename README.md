# The Last Shift

A first-person psychological horror game about a rainy overnight shift at an isolated roadside gas station. The current build is a silent movement prototype in a 10 × 8 × 3 m test room.

## Run the prototype

1. Open Godot 4.8 Stable. In Project Manager, choose **Import**, select this folder's `project.godot`, and open the project. If it was already open during file changes, reload the project first.
2. Press **F5** to run the main scene. Focus the game window. The target window size is 1280 × 720. An embedded game may appear scaled.
3. Press **F8** in the editor to stop.

The Windows editor on the development PC is `D:\Softwares\godot\Godot_v4.8-stable_win64.exe`. No plugins are needed.

## Manual playtest for Task 001

| Step | What to check |
| --- | --- |
| 1. Stand still after launch | You face a clear aisle. A counter is on the left, with a low crate and tall cabinet on the right. You stay on the floor without shaking or sinking. |
| 2. Move the mouse | Turn through a full circle. Look up and down to both stops. The camera should stop short of vertical without flipping or rolling. |
| 3. Tap and hold W, A, S and D | Test each direction and then W+A. Movement should ease in and out. Moving diagonally should feel as fast as walking straight. Look up while walking and check that you stay grounded. |
| 4. Hold W in the aisle | Hold Shift to sprint, then release Shift while keeping W held. Speed should return to a walk. |
| 5. Walk and sprint into each wall and each obstacle | Try head-on and angled approaches. You should stop or slide along the surface without passing through it. |
| 6. Press Esc | The cursor should appear. Moving the mouse should leave the view still and walking should ease to a stop. Left-click inside the game to resume. Repeat after switching to another window and back. |
| 7. Inspect the room and performance | Confirm both fixtures are visible, the left light casts a shadow, and obstacle edges are readable. Walk and turn while watching **Debugger → Monitors → FPS**. Record sustained dips below 60 FPS, the actual window size and any errors. |

Record the results in [Progress](docs/PROGRESS.md) and any reproducible issues in [Bugs](docs/BUGS.md). Headless checks do not complete this playtest.

## Project notes

- [Game design](docs/GAME_DESIGN.md) · [Roadmap](docs/ROADMAP.md) · [Changelog](CHANGELOG.md)
- [Architecture and tuning](docs/ARCHITECTURE.md) · [Decisions](docs/DECISIONS.md)
- [Art direction](docs/ART_DIRECTION.md) · [UI and controls](docs/UI_UX.md) · [Asset licenses](docs/ASSET_LICENSES.md)
