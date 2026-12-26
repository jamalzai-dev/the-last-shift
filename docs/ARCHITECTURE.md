# Architecture

## Scene ownership

- `project.godot` sets the startup scene, window and Input Map.
- `scenes/levels/test_room.tscn` holds the environment, shell, obstacles, lights and one player instance. The clear interior spans X ±5 m, Z ±4 m and Y 0–3 m. Each solid uses a static box matching its mesh. Paint, baseboards and fixtures are visual details.
- `scenes/player/player.tscn` contains a CharacterBody3D, its capsule collider and the view hierarchy `Head/CameraEffects/Camera3D`. The root is at foot level. The capsule is 1.8 m tall with a 0.32 m radius. The neutral eye height is 1.65 m.
- `scripts/player/player_controller.gd` handles input, look, gravity, body motion and camera presentation. There are no autoloads or plugins.

The level places the player at (0, 0.02, 2.75) facing −Z. Gravity settles the small gap above the floor. The body turns horizontally and the head pitches within ±85°. Physics runs at the default 60 ticks per second. The controller limits diagonal input, adjusts horizontal velocity using elapsed time and calls `move_and_slide()` once per tick.

After physics resolves collisions, the controller samples grounded displacement. Each render frame uses that speed for bob and strafe lean, and raises FOV toward 79° when sprint input and actual speed above walking coincide. Camera offsets and roll are relative to the rest pose. Mouse look goes directly to the body and Head. The camera update uses scalar and vector math with a single presentation pivot.

## Tuning

Open the player scene and select **Player**. In the Inspector, **Movement** sets walk speed (2.8 m/s), sprint speed (4.5 m/s), acceleration (16 m/s²) and deceleration (20 m/s²). **View** sets mouse sensitivity (0.1° per pixel) and camera FOV (75° at startup). Edit the level's player instance for a room-specific override.

| Camera property | Default |
| --- | --- |
| Camera Motion Enabled / Camera Motion Intensity | On / 1.0 |
| Walk Bob Amplitude / Frequency | 0.016 m / 1.8 Hz |
| Sprint Bob Amplitude / Frequency | 0.028 m / 2.5 Hz |
| Horizontal bob amplitude | 35% of vertical amplitude |
| Strafe Lean Intensity | 0.65° maximum |
| Sprint FOV Increase | 4° |
| Camera Effect Transition Speed | 12 s⁻¹ |

Disable **Camera Motion Enabled** or set **Camera Motion Intensity** to 0 for a neutral offset and roll. Set **Sprint FOV Increase** to 0 to keep the base FOV. The two controls are independent.

The physical W, A, S, D and Shift keys map to `move_forward`, `move_left`, `move_back`, `move_right` and `sprint` in **Project Settings → Input Map**.
