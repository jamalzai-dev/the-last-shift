---
name: godot-horror-ui
description: Design, edit and visually test native Godot 4 horror game UI in The Last Shift. Use for HUD text, captions, documents, inventory, codex, puzzle interfaces, menus or settings.
---

# Godot horror UI

Read AGENTS.md, docs/UI_UX.md and the relevant scene and input gates. Identify what the player must understand first. Keep edits within the requested surface.

- Build with CanvasLayer, anchored Controls and scenes/ui/gameplay_theme.tres. Use the existing 1280 × 720 logical canvas. Keep copy localizable and independent of state IDs.
- Give each view one dominant action or heading. Use Bebas Neue for cinematic hierarchy, Source Sans 3 for reading and the approved Barlow treatment on printed forms. Prefer brief verbs and natural line breaks.
- Leave the world visible. Objectives and captions are text only. Use warm ivory, fine glyph shadows and spacing. Reserve keycaps for real actions. Keep essential information independent of color and audio.
- Fade briefly on state changes. Cancel stale transitions. Avoid flicker and camera motion. Allow recall for temporary instructions. Keep captions clear of prompts and the reticle.
- In interactive screens, preserve keyboard navigation, visible focus, a clear way back and the prior mouse and gameplay gates. Keep item selection, descriptions and actions distinct.
- Capture actual Godot frames in bright and dark views at 960 × 540, 1280 × 720 and 1920 × 1080. Inspect long text, repeated input, contrast, glyphs, overlap, focus return and resize behavior. Run relevant tools/ui_review.gd and tools/shift_review.gd checks. Report simulated checks separately from creator playtests.
