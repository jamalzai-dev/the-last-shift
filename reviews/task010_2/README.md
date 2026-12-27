# Cinematic HUD review

Godot 4.8 Mobile captures at 1280 × 720. The approved interaction prompt retains its backing. Objectives and captions use only glyphs, outlines and shadows.

| Surface | Task 010.1 | Task 010.2 |
| --- | --- | --- |
| Opening | ![Before](../task010_1/opening.png) | ![After](opening.png) |
| Telephone | ![Before](../task010_1/phone.png) | ![After](phone.png) |

[Current](current.png) · [Completed](completed.png) · [Tab recall](recalled.png) · [New task](new.png) · [Bright ceiling](bright.png) · [Blackout](dark.png)

The test stages these combinations to check clearance and contrast without changing the story.

[Fixture](bright_call.png) · [Shop window and merchandise](window_call.png) · [Locked prompt](locked.png) · [Caption in darkness](dark_call.png)

## Creator review

1. Start a fresh shift. Check the opening directions, let them fade and press Tab. Look for the chapter on recall.
2. Open and close the clipboard with E. Check that “Checklist read” appears under the new task and clears on recall.
3. Answer the phone after recording deliveries. Look across the shop and up at the lights while reading. Check the final pause and recall the power objective during blackout.

## Reproduce

Use the executable from [AGENTS.md](../../AGENTS.md). The first command refreshes these screenshots. For layout checks substitute 960x540 or 1920x1080 and omit `-- shots`. Only the second command measures normal-speed performance.

```powershell
& $godot --path . --resolution 1280x720 --fixed-fps 60 --disable-vsync --script res://tools/ui_review.gd -- shots
& $godot --path . --resolution 1280x720 --script res://tools/shift_review.gd
```

## Design references

Used the official [frontend guidance](https://developers.openai.com/blog/designing-delightful-frontends-with-gpt-5-4) and [Game UI Frontend](https://github.com/openai/plugins/blob/main/plugins/game-studio/skills/game-ui-frontend/SKILL.md) for hierarchy and restraint. The official installer used openai/skills revision `30444aed500c00c85294d12074f6e3ee794f808a` because the curated frontend-skill path was missing from main. Created and validated [godot-horror-ui](../../.agents/skills/godot-horror-ui/SKILL.md) with skill-creator. Codex listed both skills as enabled. All runtime UI remains native Godot.

[Results](../../docs/PROGRESS.md) · [Typography](../../docs/UI_UX.md) · [Licenses](../../docs/ASSET_LICENSES.md)
