# UI and controls

The prototype opens directly into first person with the cursor captured. There is no HUD, menu, crosshair or interaction prompt.

| Input | Expected response |
| --- | --- |
| W / A / S / D | Walk forward, left, backward or right relative to body facing |
| Hold Shift while moving | Sprint until released |
| Mouse | Turn and look up or down |
| Esc or loss of application focus | Release the cursor, stop looking and ease to a halt |
| Left-click in the game | Capture the cursor and resume control |

Releasing the cursor leaves physics running. The camera has no head bob, roll or sprint FOV effect. Tune comfort in the [player Inspector](ARCHITECTURE.md). For future UI, favor readable text at 720p and short prompts only where an action is available.
