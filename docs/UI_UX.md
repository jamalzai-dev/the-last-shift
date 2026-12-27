# UI and controls

The prototype opens directly into first person with the cursor captured. A small center dot becomes brighter over a valid target. The contextual prompt appears near the lower center.

| Input | Expected response |
| --- | --- |
| W / A / S / D | Walk forward, left, backward or right relative to body facing |
| Hold Shift while moving | Sprint until released |
| Mouse | Turn and look up or down |
| E | Activate the targeted object once per press |
| F | Toggle the flashlight once per press |
| Esc or loss of application focus | Release the cursor, stop looking and ease to a halt |
| Left-click in the game | Capture the cursor and resume control |

Releasing the cursor leaves physics running. Walking and sprinting have distinct step rhythms, strafing adds a slight lean, and sprinting widens the FOV. The view settles when movement stops. The player Inspector lets the creator disable camera motion and sprint FOV independently. See the [tuning defaults](ARCHITECTURE.md).

## NORTHLINE After Hours · Task 010.1

- **Tab** brings back the current objective. The upper-left notice shows a chapter, a short task and one direction. A check mark and a separate line confirm completion. It slides 12 px over 0.32 s, holds for eight seconds and fades out over 0.55 s.
- **E** opens the checklist or a delivery slip. **E** or **Esc** closes it. Gameplay input and the reticle are suspended while reading. Closing restores the prior HUD, interaction gate and focused mouse mode. Slips retain June’s clues. Check marks follow progress automatically.
- **E** appears only with an available action. Locked, blocked and moving doors show status. An unpowered switch says “No power”. The 4 px dot, Inspector settings and 150 ms prompt fade remain. Prompts sit at 74% height and the caller caption at 89.5%.

### Shared visual roles

[Theme](../scenes/ui/gameplay_theme.tres) sizes use a 1280 × 720 canvas. Barlow Condensed Bold carries headings (30 px objectives, 35 px documents). Source Sans 3 Regular carries 20 px instructions. Semibold carries 22 px actions, 25 px dialogue and tracked 14 px labels. See the [screen review](../reviews/task010_1/README.md).

Use midnight `#101414` for backing, graphite `#252B2C` for ink, aged ivory `#E8E4D9` for text, muted steel `#9BA5A0` for hardware and restrained red `#AD4239` for attention marks. Keep text above paper wear. Pair color with words or a mark. Reuse the Keycap, Strip and paper styles for future screens. No persistent task list or menu.
