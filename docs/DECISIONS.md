# Decisions

## Milestone E · Private release

During E review, D remained on F5. After standalone completion and approval, F promoted E to F5. The annotated local tag `v1.0.0-rc1` identifies the source baseline. Keep the original package outside Git, with its checksums in the [ledger](../reviews/final_release_candidate/verification.txt). Preserve one recoverable campaign with a final replay point, separate preferences and safe authored spawns. Preserve the approved caller. Do not require the player to turn around. Keep hostile navigation on measured ground and allow withdrawal when the player stays above the bank. Package only for local personal testing. [Rationale and measurements](RELEASE_CANDIDATE.md).

## Task 012

Keep the existing phone, blackout and footsteps as the only scripted disturbances on this route. Let a player solve the lock by observation or memory. No clue flags, penalties or consumable keys gate the code. The shift still requires the locker and the message before the preview. Rereading papers never changes an earlier shift task.

## Task 011

Keep the key in the room from the start. Taking it early leaves the approved narrative intact and satisfies the later search automatically. The optional memo becomes readable after the footsteps, even if the player already has the key. Show the preview only once the encounter and pickup requirements are both met. Use one shared notice area to prevent competing text.

Inventory ownership lasts for a single station instance. The four journal pages read existing story and inventory state. Paper review must never confirm a delivery twice. Keep the world running and withhold journal access during critical scripted beats.

## Task 010.2

The creator approved the print design and interaction prompts but found the objective display too much like a dashboard. Keep the world visible behind objectives and phone dialogue. Establish hierarchy through type, spacing and a fixed fade. Keep the original dialogue clock and use glyph shadows for contrast. Review new UI against actual bright and dark scenes using the [native UI skill](../.agents/skills/godot-horror-ui/SKILL.md).

## Task 009

Use individually credited [SoundBible downloads](ASSET_LICENSES.md#task-009-audio-credits) that permit redistribution in a source checkout. The [Mixkit SFX license](https://mixkit.co/license/modal/sfxFree/) allows game use but excludes distribution with source files. No restricted packs, new dependencies or paid downloads. Filter and crossfade recordings offline. Use the open entrance and player location for the indoor mix, with no per-frame acoustic rays. Keep horror playback opt-in.

## Task 008

A trial one-time exterior probe contributed little from the pump lane. Approximate the fixed luminous surfaces directly in the asphalt shader so turning off a circuit removes its reflection immediately. Keep dynamic direct light for switchable rooms. Static contact occlusion works without a level-wide UV unwrap or baked power state. The [review](../reviews/task008/README.md) records the trade-offs.

## Task 007

Creator approval of the Task 006 station permits the F5 switch. Keep both test scenes on F6. Honor the Innerscene download restriction and use four verified CC0 alternatives. Keep one five-door refrigerated bank to suit the west wall. Use reduced shelf meshes with shared textures and original scale for the till. The phone and pump use their original GLBs directly. [Asset records](ASSET_LICENSES.md)

## Task 006

Reuse the verified Task 005 checkpoint `c2db97a`. Source ordinary surfaces and props from licensed collections first. Retain editable Godot modules for architecture and reserve custom modeling for unmet needs. Keep the rear rooms separate so each can go dark independently. The road is scenery and the play limit sits at the asphalt edge. Keep F5 on the test room until creator approval. NORTHLINE is working signage.

## Task 005

Use original Blender geometry for the breaker cabinet so the future door has an independent pivot. Use Poly Haven’s licensed 1K glTF for the shelf. Repack the original buffers and JPEGs losslessly. Keep sources outside the Godot scan and commit GLB import settings. Layer simplified collision and future game logic in local prop scenes. A separate showcase runs with F6. See [Asset pipeline](ASSET_PIPELINE.md).

| Topic | Task 001 choice and reason |
| --- | --- |
| Target | Windows 11 x64, Intel Core i7-1365U, Intel Iris Xe integrated graphics and 32 GB or more RAM. These are the creator's target specifications. |
| Engine | Godot 4.8 Stable with typed GDScript and the existing Jolt Physics configuration. Keep default gravity (9.8 m/s²) and the 60 Hz physics tick. |
| Rendering | Keep Mobile with Direct3D 12 on Windows. Begin windowed at 1280 × 720. Aim for a stable 60 FPS where practical. Test Compatibility if Mobile has issues on the target device. |
| Scaling | Measure first. If GPU time is high, compare shadow cost and lower 3D resolution before increasing scene detail. No quality menu in this prototype. |
| Structure | Run the test room directly. Keep materials and primitive geometry local to the scene. Add shared assets and folders when needed. |
| Controls | Hold Shift to sprint. Esc releases the cursor and left-click recaptures it. Suspend movement input while the cursor is free. |
| Budget | $0. Use built-in features and original or appropriately licensed assets. |

No creator decision blocks Task 001. Review the proposed visual direction and later milestones before station production.

## Task 002

Keep camera bob and lean on a presentation pivot. Let the player disable that motion independently of sprint FOV. Retain the room lighting and project graphics settings for a matched before-and-after comparison. The local Task 001 checkpoint is `c7ac555`. See the [benchmark procedure](PERFORMANCE.md).

## Task 004

The creator-approved Task 003 checkpoint is `7833ca8`. Use a single shadowed camera spotlight and scope the utility room’s ambient response locally. Keep the ceiling light in the utility room unshadowed and restricted to its surfaces. Check the moving door’s swept envelope before committing each motion step. A blocked door resumes when the sweep clears, and a lock can engage only when shut.
