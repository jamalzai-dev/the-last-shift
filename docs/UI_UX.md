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

## Shift overlay · Task 010

**Tab** recalls the task during gameplay. A top-left chapter label, instruction and brief completion line fade in over 0.28 s, hold seven seconds and fade out over 0.65 s. The warm paper sheet and delivery slips use the gameplay font. **E** or **Esc** closes the page. Reading hides the dot and prompt, releases capture and suspends gameplay controls. On close the previous HUD, interaction gate and focused mouse mode return. A click during reading cannot capture the mouse.

The phone text sits below the interaction prompt on a dark backing. Reading is unavailable during the timed call and power sequence. The last notice can be recalled with Tab. The shift overlay belongs only to the station.

## Gameplay HUD

- `scenes/ui/gameplay_hud.tscn` uses a CanvasLayer with anchored controls. Every Control ignores pointer input. The 4 px dot at 720p has Inspector settings for visibility and idle opacity (55% by default, rising to 95% on focus).
- The prompt sits at 79% of screen height. The uppercase object name uses muted `#A0A5A3` at 13 px. The action uses off-white `#E8E6DF` at 19 px beside a 26 px outlined E keycap. Sizes refer to 1280 × 720.
- A reversible 150 ms fade eases short misses at target edges. Switching directly between targets replaces the text immediately. The HUD processes animation only during fades.
- The shared `scenes/ui/gameplay_theme.tres` temporarily uses installed Segoe UI, then Arial and Godot’s fallback. Future screens can reuse the theme. Update the keycap alongside the binding if input remapping is introduced.
- The door prompt follows its state. **Open door**, **Close door**, **Opening…**, **Closing…**, **Locked** or **Obstructed** appears on the targeted leaf. Electrical switches show **Turn light on** or **Turn light off**. The flashlight communicates its state through the beam.
