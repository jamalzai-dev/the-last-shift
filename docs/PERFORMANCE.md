# Performance baseline

## Milestone E · Fresh comparison

D and E each reached 60.04 FPS in the same 2,080-frame sweep. Loaded rendering memory rose from 699.98 to 706.79 MiB. Graphical route means were 60.03 FPS for both. Worst frames were 49.50 and 56.34 ms. These are separate from release timings and include different route lengths. Preserve the glyph warmup. E also submits the actual Journal once behind the loading still. The Windows release diagnostic averaged 59.87 FPS over 10,530 measured frames, p95 17.25 ms and maximum 60.06 ms. Fresh and restored first Journal intervals reached 17.47 and 27.01 ms in the follow-up. Four home/restore samples showed no node or rendering-memory growth. [Detailed timings, diagnostics and caveats](RELEASE_CANDIDATE.md).

## Milestone D · F6 Iris Xe measurements

At 1280 × 720, Mobile D3D12, fresh C and D 2,080-frame sweeps both averaged 60.04 FPS. The loaded rendering snapshot changed from 691.77 to 699.98 MiB. The full D run averaged 60.02 FPS, p95 17.20 ms, p99 17.76 ms and maximum 43.15 ms. The highest frame exceeded the budget despite stable averages. See [per-state and route measurements](HIDING_AND_SURVIVAL.md) and [logs](../reviews/northline_survival/verification.txt).

## Milestone C · Iris Xe

[Method, comparisons and limitations](HORROR_ENCOUNTER_DIRECTOR.md#performance) · [Frame samples](../reviews/northline_horror/verification.txt). Matching B/C camera sweeps at 1280 × 720 on Mobile / D3D12 averaged 60.04 / 60.06 FPS. Setup was 1,675 / 1,733 ms. Both render-memory snapshots were 691.77 MiB. First J windows peaked at 17.24 / 17.08 ms.

C exploration ran for 190.06 seconds, 60.04 FPS, 17.01 / 17.18 / 28.12 ms p95 / p99 / maximum. Median render CPU / GPU were 0.96 / 9.48 ms. Three staged laps averaged 59.96 FPS. Their first twenty frames with an active actor peaked at 16.93 ms. The turn interval remains the weakest case at 59.10 FPS and 30.64 ms maximum. Capture, setup and desktop acceptance are separate from these measurements.

## Milestone B · Iris Xe review

[Matched sweep and story measurements](NORTHLINE_PROGRESSION.md) · [Per-view data](../reviews/northline_progression/verification.txt). Windows Mobile / D3D12 at 1280 × 720, existing VSync. A and B averaged 59.83 and 60.04 FPS in the same 2,080-frame sweep. Initial setup rose from 1.65 to 1.88 s. The first journal window peaked at 17.35 and 16.92 ms. Render memory snapshots were 698.5 and 691.8 MiB.

B’s full graphical route averaged 59.99 FPS. Frame p95 / p99 / maximum were 17.06 / 17.76 / 33.77 ms. Median render CPU / GPU were 1.00 / 8.52 ms. Occasional missed refreshes remain. Fixed-rate capture and human play are separate from these measurements.

## Milestone A · F6 measurements

See the [side-by-side report](NORTHLINE_EXPANSION.md) and [recorded runs](../reviews/northline_expanded/verification.txt) for the new 720p Mobile / D3D12 comparison. The original timed V2 route measured 60.07 FPS with 17.11 ms p95, 18.88 ms p99 and a 34.66 ms maximum. The final expanded shift ran 5,474 intervals in 91.25 s at 59.99 FPS with 17.10 ms p95, 18.27 ms p99 and a 35.31 ms maximum. Median render CPU and GPU times were 2.52 ms and 10.45 ms. The routes differ in duration and coverage. The expanded station has higher draw and memory costs and occasional missed refreshes. Runs with captures are excluded from timings. No desktop result has been supplied.

## V2.4 · Approved private default

The creator accepted performance after 20/20 manual tests. A separate automated run used the configured F5 scene from a fresh import, Godot 4.8 Stable, Mobile / D3D12, Intel Iris Xe, 1280 × 720, default VSync and WASAPI. The normal-speed route ran without screenshot readback. It measured 1,509 completed-draw intervals in 25.130 s, **60.05 FPS**, p95 **17.08 ms**, p99 **18.08 ms** and maximum **37.42 ms**. Median viewport render times were 1.25 ms CPU and 11.01 ms GPU. These short display-capped samples include missed refreshes.

The initial journal opening at the glass peaked at **36.91 ms**. The route maximum occurred later at the stockroom endpoint. The earlier prewarming correction remains unchanged. Residual first-open latency is accepted technical debt. The exact cause of the original unmarked 137.07 ms interval remains uncertain. See [verification and scope](VISITOR_V2_CLOSURE.md).

## R4 / V2.3 · Private review

Godot 4.8 Stable, Mobile / D3D12 12_0, Intel Iris Xe, 1280 × 720, default VSync, WASAPI. Same [station traversal](../tools/visitor_review.gd), synthetic movement and mouse gates, real collision and completed draws. No screenshots in timing runs. Scene load and subsequent restart tests excluded. V1 and V2 use the same journal change. V2 includes the 16 cm clearance correction and inherited lighting. CPU and GPU times are median viewport render samples. They overlap and exclude some engine work.

| Run | Frames / seconds | FPS | p95 / p99 / max ms | CPU / GPU ms | First J peak ms |
| --- | ---: | ---: | ---: | ---: | ---: |
| V1 | 1,509 / 25.163 | 59.97 | 22.38 / 26.48 / 50.40 | 1.27 / 6.73 | 43.21 |
| V2 | 1,510 / 25.157 | 60.02 | 17.10 / 19.06 / 46.35 | 1.06 / 9.37 | 37.96 |
| V2 repeat | 1,510 / 25.151 | 60.04 | 17.07 / 17.55 / 41.08 | 1.33 / 10.77 | 41.08 |

The first V2 run overlapped other desktop work near the end. Use the separate repeat for comparison. Numbers close to 60 reflect the display cap and timing precision. The higher measured V2 GPU time warrants longer tests. Whole-route variation, including scenes with the actor outside the view, prevents attributing that delta entirely to the skin. These are short samples with missed refreshes.

| Encounter state | V1 FPS / p95 ms | V2 repeat FPS / p95 ms |
| --- | ---: | ---: |
| Canopy active, including approach | 60.03 / 17.11 | 60.03 / 17.05 |
| Aisle | 60.04 / 17.17 | 60.05 / 17.12 |
| Turn | 60.05 / 17.12 | 60.06 / 17.05 |
| Walk including fade | 59.81 / 21.90 | 60.03 / 17.02 |
| Doorway before beam | 60.00 / 25.09 | 60.03 / 17.07 |
| Beam including dip | 59.85 / 24.57 | 60.04 / 17.05 |
| Hidden after dip | 59.78 / 25.37 | 60.03 / 17.13 |

These buckets follow the encounter clock, including time the player faces away. Two single-frame state transitions are included only in the route totals. V2 repeat peaked at 33.36 ms under the beam and 41.08 ms at first journal display. Neither actor casts real-time shadows. Both use the contact sprite, station lights and the existing flashlight.

### First journal open

The initial V1 diagnostic reproduced 112.74 and 51.57 ms frames with the outside clock frozen at 10.25 s. One approach waypoint failed that run, so its longer route is excluded above. The historic unmarked 137.07 ms event cannot be individually attributed.

The [timing probe](../tools/journal_timing.gd) sends J after a completed draw, logs synchronous input cost and the following 18 draw intervals. In separate pre-fix processes the first peak was 75.53 ms with two canvas pipeline compilations, 98.53 ms without paper grain and 136.93 ms with both grain and polygon mark hidden and **zero** canvas compilations. Priming fonts alone with both graphics present reduced the peak to 34.70 ms. The broad alphabet experiment cost 425.54 ms upfront and was discarded.

The retained change prepares the first page's fonts, outlines and common glyphs on a detached canvas item in Journal ready, then frees it. No visible page, fake entry, focus changes or permanent renderer item. A standalone cold startup probe took 52.06 ms in that function. The post-change three-open probe measured peaks of 44.21, 26.11 and 23.22 ms with synchronous input costs of 20.52, 16.66 and 9.48 ms. This supports first-use glyph generation and atlas preparation as a major contributor. Residual page creation, draw and scheduling costs remain. The change trades some scene-load time for a smaller hitch. Other tabs, locales, font scaling and long sessions could still stall. V2 remained opt-in through V2.3. The creator accepted the remaining hitch at V2.4.

## Task 013 · The Visitor

Godot 4.8 Stable, Mobile / Direct3D 12, Intel Iris Xe, 1280 × 720, default VSync. [Graphical route](../tools/visitor_review.gd) at normal speed, WASAPI and no screenshots. Frame intervals are measured between completed draws. GPU and CPU columns give median viewport render times. The route includes scripted walking, stops, turns, flashlight, all three sightings and a return to the window.

| Sample | Frames / seconds | Mean FPS | p95 / p99 / max ms | GPU / CPU ms |
| --- | ---: | ---: | ---: | ---: |
| With journal | 1,495 / 25.097 | 59.57 | 21.29 / 24.50 / 137.07 | 6.24 / 1.24 |
| With journal, repeat | 1,504 / 25.148 | 59.81 | 21.46 / 21.83 / 110.74 | 4.72 / 1.16 |
| Journal deferred | 1,510 / 25.145 | 60.05 | 17.03 / 17.73 / 33.53 | 11.07 / 1.28 |
| Three openings after traversal | 255 / 4.447 | 57.34 | 17.33 / 28.36 / 187.75 | 10.06 / 1.14 |

The initial 137.07 ms frame had no event marker. The repeat logged 110.74 and 48.62 ms while opening the journal at the glass, with the outside clock frozen at 7.75 s. A 35.51 ms frame occurred after the doorway encounter. To isolate the hitch, a temporary harness replaced the two journal sequences with 26 and 8 physics ticks respectively, then measured three openings separately after the director stopped. The traversal had three frames over 30 ms. The first deferred opening produced 187.75 and 69.29 ms frames. Neither later opening exceeded 30 ms. This implicates first display of the journal. The underlying cause and the original frame's exact attribution remain unresolved. The short samples reach roughly 60 FPS on average, with occasional missed refreshes. No sustained 60 FPS guarantee.

## Task 012 · Maintenance

Godot 4.8 Stable, Mobile / Direct3D 12, Iris Xe, 1280 × 720, default VSync. [Puzzle review](../tools/puzzle_review.gd) with measure, no captures. Five seconds per stationary view after settling.

| View | Average FPS | p95 / p99 / max ms | Median GPU / CPU ms | Peak draws |
| --- | ---: | --- | --- | ---: |
| Open locker | 60.04 | 17.06 / 17.20 / 17.64 | 8.57 / 0.86 | 89 |
| Dial | 60.04 | 17.03 / 17.19 / 17.37 | 9.45 / 1.01 | 116 |

These samples cover the new views only. The isolated Task 011 frame below has no established cause. Investigate if reproducible.

## Task 011 · Field Journal

Godot 4.8 Stable, Mobile / Direct3D 12, Intel Iris Xe, 1280 × 720, default VSync and WASAPI. Real-time scripted input, no screenshot capture. [Reproduction commands](../reviews/task011/README.md#reproduce).

| View | Average FPS | p95 / p99 / max ms | Median GPU / CPU ms |
| --- | ---: | ---: | ---: |
| Checkout through preview | 59.92 | 17.04 / 17.42 / 124.86 | — |
| Flashlight on key | 60.04 | 17.08 / 17.31 / 18.59 | 12.77 / 1.09 |
| Journal item page | 60.03 | 17.03 / 17.35 / 18.27 | 12.63 / 1.14 |

The one full graphical route recorded 6,787 frame intervals over 113.265 s after warmup. It preceded the shelf height correction and final UI polish. The last two rows sample the corrected build for five seconds each, with a separate headless traversal running. Median times are viewport render measurements. These short stationary samples cannot rule out hitches during navigation or explain the slowest frame on the route.

## Task 010.1 After Hours

Two full graphical routes with Godot 4.8 Stable, Mobile / Direct3D 12, Iris Xe, 1280 × 720, default VSync and WASAPI. Same warmup and synthetic input as Task 010. Neither measurement includes screenshot capture.

| Run | Frames / seconds | Average FPS | p95 / p99 / max ms |
| --- | ---: | ---: | ---: |
| UI redesign | 6,136 / 102.40 | 59.92 | 17.21 / 19.48 / 152.28 |
| Final, including Tab during the call | 6,148 / 102.43 | 60.02 | 17.20 / 18.30 / 37.46 |

Both reached the preview and restarted. Averages reached the target, with occasional slow frames. The source of the first spike is unknown. These tests do not establish sustained comfort or isolate UI cost.

## Task 010 night shift

Godot 4.8 Stable on Windows, Iris Xe, Mobile / Direct3D 12, 1280 × 720 and WASAPI. [Shift review](../tools/shift_review.gd) measures post-draw intervals after 70 physics ticks of warmup. The route uses synthetic controls, walks between props, exercises a second ring and waits through the actual dialogue and power sequence. The fast path leaves almost no time for reading or discovery. Player duration and tension remain unmeasured.

| Run | Frames / seconds | Average FPS | p95 / p99 / max ms |
| --- | ---: | ---: | ---: |
| Uncapped, including two five-second samples | 26,727 / 112.50 | 237.56 | 8.71 / 14.62 / 99.02 |
| Default VSync, first pass | 5,799 / 105.12 | 55.17 | 30.98 / 46.11 / 158.07 |
| Default VSync, isolated repeat | 6,149 / 102.42 | 60.04 | 17.10 / 17.58 / 34.54 |

One utility waypoint assertion failed on the first VSync pass. Switch, cabinet, restoration, endpoint and restart still passed. The repeat passed all checks with the original tolerances. The uncapped cabinet view with flashlight averaged 341.80 FPS (1.36 ms median GPU). Looking into the restored shop averaged 150.92 FPS (5.03 ms). Peaks on Horror were −38.65 dB at the knock, −19.33 dB at the phone and −26.36 dB during footsteps in that run. These are bus measurements. The quiet knock needs a listening check against rain. Background load and power state were uncontrolled. Stable 60 FPS is unconfirmed.

Run from PowerShell with the Godot path in [AGENTS.md](../AGENTS.md). Use separate launches for captures and timings.

```powershell
& $godot --path . --resolution 1280x720 --script res://tools/shift_review.gd
& $godot --path . --resolution 1280x720 --script res://tools/shift_review.gd -- measure
& $godot --path . --resolution 1280x720 --script res://tools/shift_review.gd -- shots
```

## Task 009 spatial audio

Paired fresh runs on the same Windows PC with Godot 4.8 Stable, Mobile / Direct3D 12, Iris Xe, native 1280 × 720, VSync off. The station harness used the same 65-tick static warmup, five-second samples and 4.8-second return sprint. Task 008 baseline was measured before audio edits at `801ea1e`. Both runs reached the expected walk and sprint endpoints. These short runs differ from the historical Task 008 figures. Power, clocks and background load were uncontrolled. The higher second-run averages do not establish a speedup. No sustained 60 FPS guarantee or isolated audio CPU measurement.

| View | 008 FPS | 009 FPS | 009 p95 / p99 / max ms | 009 median render CPU / GPU ms |
| --- | ---: | ---: | ---: | ---: |
| checkout | 249.78 | 255.69 | 4.18 / 4.35 / 4.73 | 0.83 / 3.44 |
| aisles | 261.63 | 267.9 | 3.94 / 4.33 / 5.68 | 0.75 / 3.26 |
| stock | 263.63 | 264.18 | 4.01 / 4.31 / 4.83 | 0.77 / 3.27 |
| cooler | 318.63 | 327.54 | 3.29 / 3.58 / 6.73 | 0.53 / 2.56 |
| storage | 468.54 | 491.18 | 2.23 / 2.37 / 2.74 | 0.26 / 1.61 |
| flashlight | 495.67 | 542.52 | 2.04 / 2.21 / 2.94 | 0.26 / 1.45 |
| exterior | 385.59 | 407.83 | 2.93 / 3.58 / 5.58 | 0.63 / 1.98 |
| windows | 409.51 | 438.42 | 2.57 / 3.22 / 7.11 | 0.41 / 1.84 |
| walk | 407.38 | 420.96 | 4.08 / 4.29 / 11.19 | 0.35 / 1.64 |
| sprint | 331.4 | 345.92 | 3.85 / 4.07 / 4.47 | 0.64 / 2.31 |

### Audio validation

[Audio review](../tools/audio_review.gd) uses simulated focus and mouse capture with actual Godot mixing. Run at normal speed with a real driver. After the ordinary route the harness explicitly auditions each reserved cue in isolation. The [review WAV](../reviews/task009/northline.wav) contains only the route. The optional record argument writes to the specified path.

```powershell
& $godot --path . --script res://tools/audio_review.gd
$env:NORTHLINE_SAMPLE = Join-Path $env:TEMP 'northline-review.wav'
& $godot --headless --audio-driver WASAPI --path . --script res://tools/audio_review.gd -- record
```

The graphical test measured peak dBFS of −11.42 Master, −15.72 Ambience, −36.60 Environment, −13.76 Footsteps, −14.26 Interactions and −16.95 Horror. Voice, Music and UI stayed idle. At 60 physics ticks/s the steady walking intervals were 33–34 ticks and sprint intervals 24 ticks. Seven decoded loop boundaries had smaller adjacent-sample differences than the 99.99th percentile within each clip. This does not establish inaudible seams.

The Master recording spans 653,312 stereo frames (13.61 s, 48 kHz, PCM16). It includes the flashlight, tile walk, door release, outdoor rain, approach to the canopy and return sprint. Peak −11.42 dBFS. Only the first 25 ms and last 130 ms were faded for the review file. The review directory is excluded from import. See [audio credits](ASSET_LICENSES.md#task-009-audio-credits).

## Task 008 rainy station

See the [consolidated benchmarks and effect samples](../reviews/task008/README.md#performance) for ten matching views and routes, both Task 007 baselines, frame percentiles, draw counts and memory. Iris Xe on Mobile / D3D12 at native 1280 × 720 with VSync off averaged 87.38–248.78 FPS across the short samples. Sustained checkout recorded 101.85 FPS and 15.83 ms p99 with a 25.80 ms maximum. The 65-second traversal completed eight turns at 231.65 FPS and 7.66 ms p99. Background load and power state varied.

Run the [harness](../tools/station_review.gd) from the project root after import with [the Godot path](../AGENTS.md). The final command replaces Task 008 review images. For historical captures use the corresponding checkpoint.

```powershell
& $godot --headless --path . --fixed-fps 60 --script res://tools/station_review.gd
& $godot --path . --script res://tools/station_review.gd
& $godot --path . --script res://tools/station_review.gd -- placement
& $godot --path . --script res://tools/station_review.gd -- measure
& $godot --path . --script res://tools/station_review.gd -- effects
& $godot --path . --script res://tools/station_review.gd -- sustained
& $godot --path . --script res://tools/station_review.gd -- capture
```

## Task 007 furnished station

Godot 4.8 Stable, Windows, Iris Xe, Mobile / D3D12. The [review script](../tools/station_review.gd) checked 1280 × 720 per sample, confirmed VSync mode 0 and recorded real post-draw intervals. Viewport CPU and GPU times measure rendering. Same warm-up and duration as Task 006 below. Movement endpoints confirmed a 13.78 m walk and 21.08 m sprint through the entrance.

| View or route | Task 006 original FPS | Task 007 FPS | Median CPU / GPU ms | Frame p95 / p99 / max ms |
| --- | ---: | ---: | ---: | ---: |
| Checkout | 100.29 | 84.81 | 1.33 / 9.65 | 13.54 / 14.64 / 15.50 |
| Aisles | — | 88.40 | 1.34 / 9.46 | 12.65 / 13.31 / 13.78 |
| Stock close-up | — | 81.03 | 1.23 / 10.77 | 13.83 / 14.26 / 14.38 |
| Cooler | — | 120.39 | 0.92 / 6.56 | 9.46 / 9.81 / 10.17 |
| Storage | 127.17 | 185.29 | 0.53 / 3.81 | 6.69 / 7.05 / 7.58 |
| Dark utility with beam | 165.33 | 212.66 | 0.52 / 3.08 | 5.97 / 6.39 / 7.82 |
| Forecourt | 157.46 | 152.34 | 1.47 / 4.72 | 7.79 / 8.35 / 8.79 |
| Through glass | 107.44 | 137.38 | 0.89 / 5.40 | 8.50 / 9.05 / 9.46 |
| Walk out | 139.67 | 152.30 | 0.81 / 4.80 | 12.36 / 13.63 / 13.87 |
| Sprint in | 129.99 | 117.99 | 1.37 / 6.75 | 12.06 / 13.11 / 13.67 |

Checkout GPU median rose from the recorded 7.54 to 9.65 ms. The final run stayed under 16.67 ms, with the least margin at checkout and near merchandise. Initial full-detail checkout measured 12.02 ms GPU and an aisle frame reached 21.55 ms. Reduced tin geometry before the final run. A preliminary movement sample failed to travel and is excluded. Simulating focus loss consistently in the harness fixed both routes.

Timing varied substantially. A repeat of the archived Task 006 build immediately before the final run averaged 234.38 FPS at checkout (2.04 ms GPU), 399.94 in storage, 448.67 with the beam, 239.46 outside, 315.04 walking and 253.41 sprinting. Its longest frame was 35.60 ms in storage. A separate optimized Task 007 pass reached 210.53 FPS at checkout and had a 16.72 ms exterior spike. Power state and background load were uncontrolled. These short samples cannot isolate the exact furnishing cost or guarantee sustained performance.

Use checkpoint `cff05ca` to run the commands below for Task 007. Also run `& $godot --path . --script res://tools/station_review.gd -- placement` to verify real MultiMesh transforms. Use the Task 006 checkpoint for the original capture set.

## Task 006 station

Godot 4.8 Stable, Windows, Intel Iris Xe, Mobile / Direct3D 12, real 1280 × 720 window. The [review script](../tools/station_review.gd) disabled VSync for this process and confirmed mode 0. It timed post-draw frame intervals and measured viewport CPU and GPU render time. Each view warmed for 65 physics ticks and sampled five seconds. Walking followed a 70-tick door opening. Sprinting sampled 4.8 seconds to stay inside the route.

| View or route | Avg FPS | Frame p95 / max ms | Median CPU / GPU render ms |
| --- | ---: | ---: | ---: |
| Checkout | 100.29 | 11.42 / 12.24 | 1.02 / 7.54 |
| Toward entrance | 122.81 | 9.61 / 11.48 | 0.96 / 5.93 |
| Through glass | 107.44 | 10.56 / 12.32 | 0.84 / 7.08 |
| Rear doors | 118.31 | 9.70 / 10.98 | 0.97 / 6.31 |
| Storage | 127.17 | 9.51 / 12.44 | 0.55 / 5.61 |
| Utility lit | 156.10 | 7.79 / 8.57 | 0.56 / 4.39 |
| Utility dark with flashlight | 165.33 | 7.47 / 8.52 | 0.56 / 4.08 |
| Exterior toward shop | 157.46 | 7.84 / 9.94 | 1.19 / 4.37 |
| Walk out, 13.78 m | 139.67 | 9.69 / 10.52 | 0.67 / 5.78 |
| Sprint in, 21.08 m | 129.99 | 10.83 / 13.62 | 0.76 / 6.12 |

The final samples stayed under 16.67 ms. A preliminary pass before correcting asphalt scale saw isolated maxima of 30.29 ms at checkout and 26.42 ms outside. Their cause is unknown. The samples establish short-run headroom. Longer play, physical controls and stutter perception still need creator review. The two utility views differ in distance and lighting, so their difference cannot isolate flashlight cost.

From the project root with [the Godot path](../AGENTS.md) set, run the following commands. The last one replaces the local review PNGs.

```powershell
& $godot --headless --path . --script res://tools/station_review.gd
& $godot --path . --script res://tools/station_review.gd -- measure
& $godot --path . --script res://tools/station_review.gd -- capture
```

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
