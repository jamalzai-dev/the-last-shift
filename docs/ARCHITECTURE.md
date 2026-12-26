# Architecture

## Scene ownership

- `project.godot` sets the startup scene, window and Input Map.
- `scenes/levels/test_room.tscn` holds the environment, shell, obstacles, lights and one player instance. The clear interior spans X ±5 m, Z ±4 m and Y 0–3 m. Each solid uses a static box matching its mesh. Paint, baseboards and fixtures are visual details.
- `scenes/player/player.tscn` contains a CharacterBody3D, its capsule collider and a Head pivot with a Camera3D child. The root is at foot level. The capsule is 1.8 m tall with a 0.32 m radius. The camera sits 1.65 m above the feet.
- `scripts/player/player_controller.gd` handles input, look, gravity and motion. There are no autoloads or plugins.

The level places the player at (0, 0.02, 2.75) facing −Z. Gravity settles the small gap above the floor. The body turns horizontally and the head pitches within ±85°. Physics runs at the default 60 ticks per second. The controller limits diagonal input, adjusts horizontal velocity using elapsed time and calls `move_and_slide()` once per tick.

## Tuning

Open the player scene and select **Player**. In the Inspector, **Movement** sets walk speed (2.8 m/s), sprint speed (4.5 m/s), acceleration (16 m/s²) and deceleration (20 m/s²). **View** sets mouse sensitivity (0.1° per pixel) and camera FOV (75° at startup). Edit the level's player instance for a room-specific override.

The physical W, A, S, D and Shift keys map to `move_forward`, `move_left`, `move_back`, `move_right` and `sprint` in **Project Settings → Input Map**.
