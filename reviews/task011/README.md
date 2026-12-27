# Field Journal · Task 011

Godot 4.8 Stable, Mobile / Direct3D 12, Intel Iris Xe. Actual 1280 × 720 game frames. The focused fixture stages later discoveries, walks the UI with synthetic input and uses the player camera. The separate shift test traverses the sequence in order.

| Stockroom in room light | Flashlight |
| --- | --- |
| ![Key on the rack](shelf.png) | ![Key under the beam](key.png) |
| [Memo beside the breaker](wall.png) | [Read the memo](memo.png) |
| ![Pickup](pickup.png) | ![Before any events](empty.png) |

| Field Journal | |
| --- | --- |
| ![Objectives](objectives.png) | ![Items](items.png) |
| ![Documents](documents.png) | ![Clues](clues.png) |

## Reproduce

Use $godot from [AGENTS.md](../../AGENTS.md). The first command updates this folder at 720p. At 960x540 and 1920x1080 it writes to user://. Omit the shots argument for checks only. The last two commands use normal speed without capture.

```powershell
& $godot --path . --resolution 1280x720 --fixed-fps 60 --disable-vsync --script res://tools/journal_review.gd -- shots
& $godot --path . --resolution 1280x720 --fixed-fps 60 --disable-vsync --script res://tools/ui_review.gd
& $godot --path . --resolution 1280x720 --script res://tools/journal_review.gd -- measure
& $godot --path . --resolution 1280x720 --script res://tools/shift_review.gd
```

[Playtest](../../README.md#playtest-task-011--field-journal) · [Progress](../../docs/PROGRESS.md) · [Timings](../../docs/PERFORMANCE.md) · [Known issues](../../docs/BUGS.md)
