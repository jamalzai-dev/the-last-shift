# Performance baseline

## Task 005 asset showcase

An automatic Godot 4.8 windowed run used Mobile, Direct3D 12, Iris Xe, 1280 × 720 and VSync. The camera faced the shelf with the cabinet still in view. Each state warmed for roughly one second and ran for eight seconds. Frame intervals came from rendered frames and GPU timings from the viewport.

| Lighting | Average FPS | p95 frame time | Median GPU render time |
| --- | ---: | ---: | ---: |
| Inspection lights on, flashlight off | 60.04 | 17.08 ms | 4.18 ms |
| Inspection lights off, flashlight on | 60.03 | 17.06 ms | 3.19 ms |

Both stationary views reached the display refresh ceiling. The creator passed all 11 showcase checks and reported 60 FPS.

## Repeat the comparison

1. Run on the same Windows 11 machine for both builds. The Task 001 and Task 002 checkpoints are `c7ac555` and `32335b5`. To repeat the original comparison, create separate worktrees from the project directory using new destination folders.

   ```powershell
   & 'C:\Program Files\Git\cmd\git.exe' worktree add --detach '../the-last-shift-task001' c7ac555
   & 'C:\Program Files\Git\cmd\git.exe' worktree add --detach '../the-last-shift-task002' 32335b5
   ```

2. Open only the build under test in Godot 4.8 Stable. Use F5 in a floating game window at 1280 × 720 and confirm that both runs use Mobile, Direct3D 12 and the same VSync, Windows power mode, screen refresh rate and editor settings. Keep other GPU-heavy work closed. Record the active adapter and driver.
3. Let the room warm up for 10 seconds at the spawn. For the next 60 seconds, leave the camera facing the aisle. Use **Debugger → Monitors** to record FPS and inspect frame time for spikes.
4. Walk up the clear central aisle and Shift-sprint backward toward the spawn. Repeat this route without turning, stopping short of the walls. Warm up on the route for 10 seconds, then measure for 60 seconds. Note visible stutters, sustained frame times over 16.7 ms, worst spikes and any differences at the same spot. Use the same route and timing in both builds.
5. Use **Debugger → Visual Profiler** to inspect CPU and GPU rendering timings when available. Enable the same profiler options in both runs. If profiling changes the frame pacing, collect those timings in a separate matched pass. Record which pass used profiling.

| Build and route | FPS | Typical / worst frame time | CPU render | GPU render | Visible stutter |
| --- | --- | --- | --- | --- | --- |
| Task 001 idle | | | | | |
| Task 001 moving | | | | | |
| Task 002 idle | | | | | |
| Task 002 moving | | | | | |

## Scene review

The room uses primitive meshes, shared materials, box collisions and two spotlights with one shadow caster. Task 002 adds one camera pivot and a small math update per render frame. The prototype uses the existing render settings. Compare results against the 60 FPS target at 1280 × 720.

## Task 002 graphical benchmark

Both copies ran on an Intel Core i7-1365U with Intel Iris Xe (driver `32.0.101.7088`) in a real 1280 × 720 window. Both used Godot `4.8.stable.official.6b1d9928d`, Mobile, Direct3D 12 and VSync at approximately 60 Hz. Each sample lasted 60 seconds after a 10-second warm-up. The harness held capture in memory and drove the same aisle route with synthetic input, covering 184.4 m in each moving sample.

| Build and route | Avg. FPS | Frame ms median / p95 / max | Frames >20 ms | CPU render ms median / p95 | GPU render ms median / p95 |
| --- | ---: | ---: | ---: | ---: | ---: |
| Task 001 idle | 60.05 | 16.64 / 17.34 / 24.21 | 5 | 0.24 / 0.43 | 2.29 / 4.24 |
| Task 001 moving | 60.04 | 16.66 / 17.39 / 32.55 | 4 | 0.23 / 0.37 | 2.73 / 4.29 |
| Task 002 idle | 60.05 | 16.66 / 17.35 / 28.42 | 2 | 0.24 / 0.31 | 3.80 / 4.48 |
| Task 002 moving | 60.04 | 16.65 / 17.34 / 24.31 | 1 | 0.23 / 0.31 | 3.80 / 4.46 |

Frame intervals came from real elapsed time between process frames. CPU and GPU timings came from Godot's viewport render measurements. Both builds reached the VSync ceiling in this room. Median GPU timings were higher in the Task 002 run, and one paired run cannot isolate the cause or establish the uncapped frame rate. Visible stutter and comfort remain pending desktop observation.

## Task 004 graphical spot check

Godot 4.8 Stable rendered the dark utility room from its open doorway at 1280 × 720 on Intel Iris Xe with Mobile, Direct3D 12 and VSync. The stationary harness warmed each state for roughly one second and measured eight seconds of real frames.

| Flashlight | Average FPS | p95 frame interval | Median GPU render |
| --- | ---: | ---: | ---: |
| Off | 60.04 | 17.16 ms | 2.44 ms |
| On | 60.04 | 17.11 ms | 3.09 ms |

Both samples reached the refresh ceiling. This is a short, stationary measurement. Walking, door movement and visible stutter still need a creator playtest.
