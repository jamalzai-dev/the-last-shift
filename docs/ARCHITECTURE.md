# Architecture

## Milestone E · Entry and recovery

The approved F5 entry and the private Windows RC1 share the same scene and user data. F6 on northline_survival_review.tscn still runs the earlier D shift.

`northline_final_review.tscn` owns menu, weather, focus, transition and preferences. Its controller loads one pausable `northline_shift.tscn` inheriting the D station. Finale connects after station readiness, saves at objective changes, handles the callback and emits completion. The parent releases the world on deferred completion. D retains its comfort overlay. E reuses its failure view and routes settings through Front.

Campaign validates a versioned dictionary before writing and again before replacement. Restore reconstructs pickups, locks, supply and evidence without replaying pickup effects. The power flag handles solving 027 from memory. Final objectives and the optional sighting are independent. See [checkpoint semantics and tests](RELEASE_CANDIDATE.md).

## Milestone D · Physical encounter

The survival scene inherits the approved director scene. Survival listens to Shift.objective_changed, holds exclusive use of Encounters/Visitor during WINDOW, then hands route checks back after withdrawal. Hunter owns knowledge, Motor owns the colliding body, Routes reads the baked floor, Gait samples the existing skeleton and Hiding controls the two shutters. Checkpoint restores the solved live shift. Overlay owns pause, preferences and failure controls. Player motion stays in player_controller.gd. [Timing and dependencies](HIDING_AND_SURVIVAL.md).

## Milestone C · One actor and one scheduler

The [F5 scene](../scenes/levels/northline_horror_review.tscn) inherits B and overrides only Encounters. Its subclass retains the original camera, actor and goal rectangles, bypasses the legacy ready callback and replaces physics processing. Shift remains the sole owner of story transitions.

[Director](../scripts/horror/director.gd) owns active state. Library supplies rules. Pacing owns a seeded generator, history and movement gate. Sight checks solids, glazing, pose envelopes and beam. Poses samples the existing 40-joint rig. Effects owns one Horror emitter and temporary local overrides. No additional character, render target or global manager. [Runtime details](HORROR_ENCOUNTER_DIRECTOR.md).

## Milestone B · Optional investigation

[Progression review](../scenes/levels/northline_progression_review.tscn) inherits the expanded A scene. Shift detects the Investigation sibling, delegates call and access events, and keeps one task timer, inventory, document collection, input gate and encounter handoff. The candidate records visited objectives so out-of-order discovery never awards unseen steps. The approved scenes use the original branch.

[Investigation](../scripts/progression/investigation.gd) owns local outage and restoration guards, door wiring, display overrides and on-demand audio. Field installs ray-only layer 4 targets on A’s anchors. Compartment animates openings independently of solid vehicle bodies. Inspection and Records share the note modal. No persistent state, global singleton or duplicate map. [Technical notes](NORTHLINE_PROGRESSION.md).

## Milestone A · Candidate ownership

The [F5 scene](../scenes/levels/northline_expanded_review.tscn) owns the original V2 adapter through [site.gd](../scripts/expanded/site.gd). The adapter installs the model once. Section builders populate the local scene before child readiness. The controller retains six supply groups and the original switches. Optional shift directions, knock location, east-wall exposure, rain rectangles and shader uniforms default to the approved geometry. No autoload or project setting was added. [Room, interaction and marker contracts](NORTHLINE_EXPANSION.md).

## V2.4 · Private station entry points

[F5 NORTHLINE](../scenes/levels/northline.tscn) and the [separate V2 review](../scenes/levels/visitor_v2_review.tscn) inherit the [base station](../scenes/levels/gas_station.tscn) independently. Both use the [same adapter](../scripts/entities/visitor_candidate.gd) derived from station lighting. It substitutes the Model child before the actor binds and moves the local Aisle marker from Z −2.91 to −3.07 m for wrist clearance. The cue follows the same mark. Re-entering the tree with V2 installed leaves that offset alone.

The base station remains directly playable with V1 through F6 and has no dependency on V2. The V2 entry points preload the approved GLB. A missing V2 file requires launching the base scene directly. Both versions use the same controller, story, lighting circuits and encounter clock. [Character verification](VISITOR_V2_RUNTIME.md).

## Task 013 · Optional sightings

[Encounters](../scenes/levels/station/encounters.tscn) is a sibling of Shift in the station. Its [director](../scripts/narrative/encounters.gd) wakes on the first WINDOW objective after Maintenance. A window visit and an approach to the stockroom call Shift.reach in order. The second objective follows 2.2 seconds after arrival or sooner on departure. The journal counts these two linear steps separately from discoveries. Revisiting a paper cannot reset the route.

The director checks two Inspector rectangles in station X/Z and samples three local markers. A gaze cone and first-hit ray distinguish the panes from opaque storefront shapes. The outside silhouette clears a frustum plane before removal. Proximity fades cover direct approaches. Idle, turn, walk and the final light dip share a physics clock gated by the existing interactor. Only the presentation depends on gaze. The finite bearing sound uses Audio/Cue once at the aisle. It can finish while reading.

One [Visitor scene](../scenes/entities/visitor.tscn) owns the GLB and [controller](../scripts/entities/visitor.gd). It places the rig, samples clips manually, carries the quarter turn into local movement at 0.52 m/s and stops playback while hidden. No physics body or E target. The contact sprite uses a small radial gradient. Local light layers are 16 outside and 4 inside. Transitions use private material copies. The dip scales six light energies and a private copy of the rear tube surface, restoring them without changing switch state, supply, flashlight or camera. The director sleeps again after both the route and performance finish. Recreation discards all run state.

## Task 012 · Locks and item use

- Put [ItemLock](../scripts/interaction/item_lock.gd) on the existing Interactable node. Set required_item, use_text, missing_text and optionally consume. Bind the shift inventory and player. The lock watches inventory changes, checks the actor and ownership again on use, emits unlocked once and delegates later interactions to the host. Both station items are reusable.
- [CombinationLock](../scripts/interaction/combination_lock.gd) accepts exactly three digits as a string. Its interacted signal requests the [wheel control](../scripts/ui/combination.gd). Successful submission disables the target and emits unlocked. The lid and collider rotate together before the existing pickup becomes active.
- [Maintenance](../scripts/narrative/maintenance.gd) is a child of Shift. It connects the locker to the existing door sweep, gates the note on full opening and turns the loose cover about its last screw. The first unfinished search objective follows real discoveries after the footsteps. Correct guesses satisfy the code objective while leaving unseen evidence absent. The shift still owns dialogue timing, modal capture and paper review. Recreation resets all state.

## Task 011 · Discovery and journal

Each [Shift](../scripts/narrative/shift.gd) owns a [KeyInventory](../scripts/inventory/key_inventory.gd) RefCounted. The typed dictionary maps StringName IDs to shared [KeyItem](../scripts/inventory/key_item.gd) definitions. Ownership is instance state. Use owns(id), acquire(item), items() and remove(id). Successful insertion emits acquired(item), then changed. Removal emits changed. Empty IDs and duplicates are rejected. No global inventory, capacity or persistence.

The [pickup](../scripts/inventory/item_pickup.gd) binds a specific actor and inventory. The existing ray validates the same first hit at press and physics time. Acquisition retires matching targets synchronously, hides their models and defers collider changes. The local player for the contact sound stays alive. [Spare key scene](../scenes/props/spare_key.tscn) and [definition](../assets/items/spare_key.tres).

The [journal](../scenes/ui/journal.tscn) reads current instructions from Shift, completed milestones from the linear step and objective list, items from inventory and document and clue IDs from this scene. Only a world reading advances tasks on close. Journal review calls the same paper renderer with a document ID and returns focus to its source button. Dialogue, power and successful cue starts record discoveries. Tab, a new task or a modal cancels any pending notice animation including the preview callback. Scene teardown discards all state.

## After Hours UI · Task 010.2

[Gameplay theme](../scenes/ui/gameplay_theme.tres) supplies the fonts, Northline color tokens, keycaps, text roles and dark backing. [Shift HUD](../scripts/ui/shift_hud.gd) fills native Label nodes in transparent layout containers. The notice stacks sentences and optional chapter and completion lines. The caller caption measures each line with its themed font and wraps at 710 logical pixels. Neither surface draws backing art. [Paper](../scripts/ui/paper.gd) draws the clipboard, print and slip marks. [Wear](../scenes/ui/paper_wear.gdshader) shades only the page area under the type. All controls scale through the existing 1280 × 720 canvas.

Step IDs select title and instruction pairs. Rereading the sheet derives check marks from existing milestones. A new notice cancels the previous tween. Tab recalls the current step and a late recall clears when the caller goes quiet. The dialogue timer remains independent of the UI.

## Shift progression · Task 010

The station instances [Shift](../scenes/levels/station/shift.tscn) after the player, props and audio. Its [controller](../scripts/narrative/shift.gd) binds local Interactables to existing bodies. One chapter and one step select valid targets. The two carton seals can be read in either order and disable individually on close. The clipboard remains readable during routine tasks. The same ray and first-hit rules apply. Thin extra targeting shapes reach just beyond the solid rack colliders. Only the last row of the milk batch changes its visible instance count.

One scene-owned, one-shot timer schedules the ring, four line/pause pairs, blackout, footsteps and preview notice. The [text and timings](../scripts/narrative/shift_text.gd) use line indices suitable for future Voice clips. The [shift HUD](../scenes/ui/shift_hud.tscn) shares the gameplay theme. Static labels use scene translation and dynamic strings use tr(). No autoload or persistent progress. Scene removal releases timers, UI, tweens and cue players.

The station snapshots all six circuits including current rear switch positions. While supply is cut, local switch components are disabled and station power-on requests are ignored. The existing cabinet door turns on its imported pivot. The cabinet body remains the target for both presses. A reused switch with collision disabled provides the visible rocker and click. Reset restores the snapshot through set_power(), including fixture materials, rain highlights, reflections and audio observers.

## Gas station · Tasks 006–008

[GasStation](../scenes/levels/gas_station.tscn) is the base of the [F5 station](../scenes/levels/northline.tscn). It owns WorldEnvironment, one Player and local [section scenes](../scenes/levels/station/). All sections use station coordinates in metres. The tile surface is Y = 0. The front faces +Z. The player starts at (4.83, 0.02, −1.65) behind checkout.

| Section | Interior or footprint | Contents |
| --- | --- | --- |
| Shop | 12 × 9 × 3.2 m | Shell with 0.2 m walls, rear doors at X ±3.3, Checkout with 1.065 m worktop and Lighting |
| Storefront | Z = 4.6 m | Two glazed spans, central exit, fascia and porch |
| Storage | 5 × 4 × 3 m | Six shelf wrappers, four cartons and switch |
| Utility | 3 × 4 × 3 m | Switch and cabinet centered 1.51 m above floor |
| Forecourt | 18 × 15 m | Paving includes the 1.9 m apron, Canopy has two raised 1.18 × 3.65 m pump sites, Boundary closes the sides and road edge |
| Roadside | Beyond the playable area | Road, ground, poles and one static treeline mesh |
| Retail | Three runs of 3, 3 and 2 bays | Four clear passages from west to east measure 1.21, 1.17, 1.19 and 1.33 m. The shortened east run keeps the view to EXIT open. |
| Workstation | Y = 1.075 m on the mats | Stable paths `Workstation/Register` and `Workstation/Telephone` are static bodies. The clipboard has a thin targeting body. |
| Dispensers | X ±3.53, Y 0.196, Z 14.135 m | WestPump and EastPump face the center lane. The station assigns dispenser meshes to the exterior render layer. |

[Gondolas](../scenes/props/gondola.tscn) have one collider each. [Stock placement](../scripts/props/stock_shelves.gd) reads four shared package meshes on startup, uses an Inspector layout number and emits 29 MultiMesh batches across eight bays. Stock appears at run time. Price text culls at 3.5 m. Packages have no individual scripts, shadows, physics or interaction. The cooler uses five front glass panes, emissive strips and a local spill light.

The two rear rooms open independently off the shop. [StationDoor](../scenes/props/station_door.tscn) inherits the interactive door, fits the threshold to the wall and adds stops and a kick plate. An optional display name identifies the leaf in the existing HUD. The door probe and movement code are unchanged. Static boxes handle contact and block the interaction ray on layer 1.

## Station lighting and weather

[Station lighting](../scripts/props/station_lighting.gd) assigns imported meshes to their section at startup. Render layers 2–7 separate utility, shop, storage, exterior fixtures, asphalt and rain. Collision layers stay unchanged. The shop uses four spots and five short fills. The canopy has four spots and one bounce. Only EastFront and the storage work light cast fixed shadows. The camera light covers all rooms.

Call `station.set_power(&"main_shop", false)` after ready. The six local groups are `main_shop` (also cooler and EXIT), `checkout`, `storage`, `utility`, `canopy` and `signage` (both fasciae and porch). The two rear groups delegate to the existing ElectricalSwitch. Other groups update lights, diffuser materials and lettering together. Exterior changes also gate the rain highlights and [wet material](../assets/materials/station/wet.gdshader) independently. Update its metre coordinates when moving the fascia or panels. The road keeps the original asphalt.

The GasStation Inspector exposes reflection strength, fixture shadows, glow and distance fog. The [Rain](../scripts/props/station_rain.gd) child exposes enabled and amount. These setters work at runtime. Review the [zone bounds, performance and limits](../reviews/task008/README.md) before moving a roof or extending the map.

## Station audio · Task 009

The station owns one [Audio scene](../scenes/levels/station/audio.tscn) and [controller](../scripts/props/station_audio.gd). The shared player and prop scenes own their own action sounds. No autoload, plug-in, new input action or camera change. [Bus layout](../default_bus_layout.tres) sends all eight categories directly to Master.

| Bus | dB | Purpose |
| --- | ---: | --- |
| Master | 0 | Hard limiter at −1 dB |
| Ambience | −3 | Inside and outside stereo beds, wind, roof and distant thunder |
| Environment | −4 | Three ceiling fixtures, cooler and cabinet |
| Footsteps | −3 | Local player |
| Interactions | −3 | Positional doors and switches, local flashlight |
| Horror | −6 | One explicitly requested spatial cue |
| Voice | 0 | Reserved |
| Music | −6 | Reserved |
| UI | −4 | Reserved |

- **Weather** uses two independent rain recordings with a power crossfade around the entrance, narrowed by the hinge angle and lateral distance. The indoor bed is low-pass filtered offline. The overhead roof source rolls off over 11 m. Wind is subdued inside. The Inspector controls gains, transition duration (0.42 s) and thunder interval (47–115 s). Thunder alternates two recordings. Rain.enabled gates rain and thunder independently of particle amount and power. No room simulation or live reverb.
- **Power** follows EastFront visibility for shop buzz and cooler, EastBack for checkout and each rear switch’s power_changed signal for the stockroom light and utility transformer. Power restoration restarts loops at independent offsets. Canopy patter is weather. Signage and canopy lights have no electrical voices. Spatial sources use metre-scale distance limits. Move them with fixtures when editing the layout.
- **Player** uses [Footsteps](../scripts/player/footsteps.gd) after the controller’s grounded collision response. The component borrows walking and sprinting bob rates even when camera effects are disabled. One short ray per step selects the concrete or wet physics group, defaulting to tile. Four samples per surface exclude the previous choice, with ±3.2% pitch and ±1 dB variation. The paving group covers the apron. First-person footsteps and flashlight clicks are non-positional.
- **Controls** on GasStation/Audio include `set_level(bus, db, seconds)` for immediate or faded −80 to 0 dB gain and `set_muted(bus, muted)`. Bus settings are global for the session. A new fade supersedes the previous one on the same bus. Local players, timer and tweens belong to the scene. Nine continuous voices at full power plus occasional thunder. Each action player is monophonic.
- **Spatial cues** use `play_cue(id, world_position)` with `ring`, `knocks`, `strides` or `bearing`. For the ring pass Workstation/Telephone.global_position. Calls return false for unknown IDs or a busy voice. Use `stop_cue()` to interrupt. Shift uses the ring, knocks and strides. The bearing cue stays unused.

## Production asset review

`scenes/levels/asset_showcase.tscn` instances the existing player and electrical switch alongside `scenes/props/breaker_cabinet.tscn` and `scenes/props/storage_shelf.tscn`. Each wrapper owns a static collision box and an imported GLB child. The wall switch controls the neutral key and fill lights. The [asset pipeline](ASSET_PIPELINE.md) documents source isolation, placement and safe reimport.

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
- **Presentation**. The HUD receives name, action and key visibility when they change. A disabled component may supply unavailable_text for the first hit without becoming a usable target. Door states use show_key to suppress the keycap while locked, blocked or moving. Empty text dismisses the prompt. The prop handles its own response independently.

### Reuse on a prop

1. Put a mesh or an instanced GLB under a local prop root. Give it a physics body with a simple collision shape.
2. Add a Node named `Interactable` as a child of the body or a shared prop ancestor. Attach `scripts/interaction/interactable.gd`. The nearest component on the hit branch wins.
3. Set **Display Name**, **Action Text** and **Enabled**. Connect `interacted` to the prop response. For additional conditions, extend `Interactable` and include `super.can_interact(player)` in the eligibility check.

## Flashlight, door and utilities

- **Flashlight**. `Player/Head/CameraEffects/Camera3D/Flashlight` instances `scenes/player/flashlight.tscn`. F uses the same gameplay input gate as E. The SpotLight3D defaults to a 14 m range, 35° half-angle, energy 4.5, [grayscale projector](../assets/textures/reflector.png), range attenuation 1.03, angle attenuation 0.68, and warm-white RGB (1.00, 0.96, 0.89). Shadows are enabled. Tune these in the light Inspector. `set_power(on)` changes visibility, which removes it from lighting when off. The light starts off and sits 6 cm right and down with its direction parallel to the camera.
- **Door**. `scenes/props/interactive_door.tscn` contains a static frame and an AnimatableBody3D hinge. Its box collider, visual subtree and Interactable share the hinge. Closed, opening, open and closing states drive the contextual prompt. Each physics update probes conservative boxes along the angular sweep on layer 1 before applying one transform to the hinge. It pauses in place when blocked and resumes after clearance. This includes the player and solid props. Physics moves the door after the player’s tick.
- **Door API**. `open_door()` and `close_door()` return whether a swing started. `lock()` requires a closed door, and `unlock()` releases the lock. Configure **Starts Locked**, angle, direction and duration on the instance. The signals are `state_changed`, `lock_changed` and `obstruction_changed`. Keep the leaf collider aligned with its hinge and check clearance on the selected swing side when placing or scaling a frame. Use unscaled instances and resize the collider for new leaves.
- **Electrical switch**. `scenes/props/electrical_switch.tscn` uses the same Interactable for both rooms. Set **Lights**, optional **Diffusers** and **Starts On**. `set_power(on)` applies a consistent state and `power_changed(on)` reports transitions. A switched diffuser restores its original material override when power returns. The main room’s test button retains its own cap and indicator response.
- **Lighting zones**. The utility room uses render layer 2 and ambient-disabled interior materials, with its own light scoped to layer 2. The hall lights exclude layer 2. The flashlight covers both. Collision and interaction continue using physics layer 1. The threshold joins the two floors under the leaf.
- **Audio and replacement**. The flashlight uses distinct on and off clips only after startup. E triggers the switch player. Door audio follows opening, actual closure and locked attempts. A blocked close waits for clearance before the impact. Replace the primitive visual meshes with licensed or original models and retain the hinge, collision and interaction nodes.
