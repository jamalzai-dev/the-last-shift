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

## Interaction

`Player/Head/CameraEffects/Camera3D/PlayerInteractor` is a RayCast3D pointing down the camera’s local −Z axis. The player scene connects its `prompt_changed` signal to the sibling of Head, `Player/GameplayHUD`. The player controller continues to own movement and aiming.

- **Collision**. Keep solid world geometry, blocking objects and interactive bodies on physics layer 1. The ray uses mask 1, excludes the player and accepts only the first body hit. This includes walls and disabled props. Areas are ignored.
- **Targeting**. Set **Interaction Distance** on PlayerInteractor, initially 2 m. Automatic ray updates are off because the script calls `force_raycast_update()` once per active physics tick after player movement. Capture, focus, the active camera and **Gameplay Input Enabled** gate targeting.
- **Activation**. The physical E key maps to `interact`. A non-repeating press records the current component. The next physics hit must still resolve to that component within range. The component checks eligibility again and emits `interacted(player)` on success.
- **Presentation**. The HUD receives the current name and action only when they change. Empty text dismisses the prompt. The prop handles its own response independently.

### Reuse on a prop

1. Put a mesh or an instanced GLB under a local prop root. Give it a physics body with a simple collision shape.
2. Add a Node named `Interactable` as a child of the body or a shared prop ancestor. Attach `scripts/interaction/interactable.gd`. The nearest component on the hit branch wins.
3. Set **Display Name**, **Action Text** and **Enabled**. Connect `interacted` to the prop response. For additional conditions, extend `Interactable` and include `super.can_interact(player)` in the eligibility check.

The sample `scenes/props/test_controls.tscn` contains two independent StaticBody3D nodes with components. Their signals call `scripts/props/test_controls.gd`. The room supplies the west light and diffuser references. The button changes an existing material override and cap position. Replace the primitive visuals later while retaining the local collision and signal setup.
