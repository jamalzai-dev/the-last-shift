# The Visitor · Task 013 · Original fallback

The checkpoint retains the original doorway and journal images. Other filenames refer to local captures in this directory. These are unedited 1280 × 720 Godot frames from the player camera. For a first playthrough, use the [creator route](../../README.md#playtest-task-013--the-visitor) before opening the images.

| View | What to compare |
| --- | --- |
| Outside (`outside.png`) · Second look (`gone.png`) | A motionless coat between the lit pumps. The same view is empty after turning away. |
| Aisle (`aisle.png`) · Turn (`turn.png`) · Walk (`walk.png`) | The hood moves first. Grocery conceals the exit as the player watches from the glass. |
| [Too close](close.png) · Beam (`beam.png`) · Light dip (`dip.png`) · Recovery (`empty.png`) | The hood stays dark. The beam remains on as the pool of light falls and returns. |
| [Journal](journal.png) | All 17 completed tasks fit above the footer after the return. |
| Model (`model.png`) · Gait (`gait.png`) | A separate asset showcase inspection of the imported rig in room light and with the flashlight. The station disables its dynamic shadow. |

## Automated review

The [visitor route](../../tools/visitor_review.gd) with the v1 argument loads the original fallback, opens the two doors and stages the post-maintenance objective at checkout. It walks the actual player through the station with scripted aim, then checks missed sightings, repeats and recreation. OS focus and pointer capture are simulated. The [puzzle review](../../tools/puzzle_review.gd) independently checks the handoff from the letter, the endpoint, journal fit and an early solution. The [shift review](../../tools/shift_review.gd) covers the earlier narrative through key collection. These are complementary runs. The creator later approved the [V2.4 build](../../docs/VISITOR_V2_CLOSURE.md).

Use PowerShell at the project root. The example writes to a fresh directory. Keep image writes out of the timed sample.

```powershell
$godot = 'D:\Softwares\godot\Godot_v4.8-stable_win64_console.exe'
& $godot --headless --path . --import
& $godot --path . --resolution 1280x720 --script res://tools/visitor_review.gd -- v1 measure
$out = New-Item -ItemType Directory -Path (Join-Path $env:TEMP ([guid]::NewGuid().ToString()))
& $godot --path . --resolution 1280x720 --script res://tools/visitor_review.gd -- v1 shots out $out.FullName
& $godot --path . --resolution 1280x720 --fixed-fps 60 --script res://tools/puzzle_review.gd -- v1
& $godot --headless --audio-driver WASAPI --path . --script res://tools/visitor_review.gd -- v1
```

Use WASAPI to check natural cue completion. The dummy driver needs an explicit stop before the repeat probe. See [timings](../../docs/PERFORMANCE.md), [test history](../../docs/BUGS.md), [credits](../../docs/ASSET_LICENSES.md) and [Blender workflow](../../docs/ASSET_PIPELINE.md).
