# NORTHLINE After Hours · Task 010.1

Godot 4.8 Stable, Mobile / Direct3D 12, Intel Iris Xe. All images are 1280 × 720 game captures. The opening view before the redesign comes from the Task 010 local capture. [UI review](../../tools/ui_review.gd) stages UI states and a locked door for comparison. [Shift review](../../tools/shift_review.gd) tests the full route separately.

| Surface | Task 010 | Task 010.1 |
| --- | --- | --- |
| Opening objective | ![Previous objective](before.png) | ![New objective](opening.png) |
| Checklist | ![Previous sheet](../task010/note.png) | ![Closing checklist](clipboard.png) |
| Telephone | ![Previous dialogue](../task010/call.png) | ![Caller caption](phone.png) |

## Objective and interaction states

| Tab recall | Completed job and next instruction |
| --- | --- |
| ![Recall](current.png) | ![Complete](completed.png) |
| Dark doorway | Unpowered switch |
| ![Dark prompt](dark.png) | ![Switch status](unavailable.png) |
| Checked jobs on a reopened sheet | Longest line with a locked door |
| ![Completed rows](checked.png) | ![Caption clearance](locked.png) |
| Back shelf | Right shelf |
| ![Delivery record](delivery.png) | ![Second delivery record](side.png) |

## Editorial choices

- “Stockroom / Take the top box from the floor stack” becomes **Get the milk** with the separate instruction “Go to the stockroom. Take the top box from the stack on the floor.”
- “Log both seals” becomes **Record deliveries** at the cash register. The delivery slips still confirm the seals and preserve June’s clues.
- “Obstructed” becomes **Something is blocking the door.** The E key disappears while the action is unavailable.

## Reproduce

From the project root, use the executable in [AGENTS.md](../../AGENTS.md). For 960x540 or 1920x1080 substitute the resolution and omit `-- shots`. Use the normal-speed shift route to measure performance.

```powershell
& $godot --path . --resolution 1280x720 --fixed-fps 60 --disable-vsync --script res://tools/ui_review.gd -- shots
& $godot --path . --resolution 1280x720 --script res://tools/shift_review.gd
```

[Creator checklist](../../README.md#review-after-hours--task-0101) · [UI roles](../../docs/UI_UX.md) · [Results](../../docs/PROGRESS.md) · [Performance](../../docs/PERFORMANCE.md)
