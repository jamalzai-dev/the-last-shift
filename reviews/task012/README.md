# Task 012 · Maintenance

[Creator playtest](../../README.md#playtest-task-012--maintenance) · [Implementation](../../docs/ARCHITECTURE.md) · [Licenses](../../docs/ASSET_LICENSES.md) · [Frame times](../../docs/PERFORMANCE.md)

These are 1280 × 720 Godot frames from the station on Iris Xe. Spoilers follow.

| Staff locker | Inside |
| --- | --- |
| ![Use spare key](locker.png) | ![Open locker](inside.png) |
| ![June’s instructions](rule.png) | ![West pump service tag](tag.png) |
| ![Red maintenance toolbox](toolbox.png) | ![Dial and selection](lock.png) |
| ![Retry](wrong.png) | ![Open lid and screwdriver](driver.png) |
| ![With flashlight](beam.png) | ![Behind checkout](cover.png) |
| ![Exposed paper](revealed.png) | ![Handwriting](letter.png) |
| ![Both items](items.png) | ![Clues](evidence.png) |
| ![Document review](papers.png) | ![Preview](complete.png) |

## Reproduce

Use the executable in [AGENTS.md](../../AGENTS.md) from the project root. The graphical puzzle fixture stages player positions and simulates focus, capture and inputs. It uses real scene collision, timers, ray hits, HUD and journal. The separate shift run walks from spawn through the key handoff. Neither replaces physical desktop checks.

```powershell
& $godot --headless --path . --audio-driver WASAPI --script res://tools/shift_review.gd
& $godot --headless --path . --audio-driver WASAPI --script res://tools/puzzle_review.gd
& $godot --path . --resolution 1280x720 --fixed-fps 60 --disable-vsync --script res://tools/puzzle_review.gd -- shots
& $godot --path . --resolution 1280x720 --script res://tools/puzzle_review.gd -- measure
```

The shots argument updates this directory at 720p and writes to user:// at 960 × 540 and 1920 × 1080. Omit it for checks alone. Measure runs the same puzzle at normal speed with two five-second stationary samples.
