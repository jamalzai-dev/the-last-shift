# UI and controls

The prototype opens directly into first person with the cursor captured. There is no HUD, menu, crosshair or interaction prompt.

| Input | Expected response |
| --- | --- |
| W / A / S / D | Walk forward, left, backward or right relative to body facing |
| Hold Shift while moving | Sprint until released |
| Mouse | Turn and look up or down |
| Esc or loss of application focus | Release the cursor, stop looking and ease to a halt |
| Left-click in the game | Capture the cursor and resume control |

Releasing the cursor leaves physics running. Walking and sprinting have distinct step rhythms, strafing adds a slight lean, and sprinting widens the FOV. The view settles when movement stops. The player Inspector lets the creator disable camera motion and sprint FOV independently. See the [tuning defaults](ARCHITECTURE.md).

For future UI, favor a polished, legible presentation at 720p and short prompts where an action is available. Offer camera comfort settings alongside sensitivity and FOV when a settings screen is built.
