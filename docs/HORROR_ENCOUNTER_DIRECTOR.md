# NORTHLINE · Horror Encounter Director

**Closed.** The creator passed 20/20 manual tests and approved C for F5. B remains a separate F6 scene. Historical instructions and measurements below describe the review build. The original videos and supplementary stills remain in the private local gallery.

Unforced shift (shift.mp4) · [Gameplay gallery](../reviews/northline_horror/README.md) · Showcase (showcase.mp4) · [Verification record](../reviews/northline_horror/verification.txt) · [Change inventory](../reviews/northline_horror/files.txt)

## First play

1. Open the repository’s **project.godot** with **Godot 4.8 Stable**. Let the import finish. Open **res://scenes/levels/northline_horror_review.tscn** in FileSystem and press **F6**. F8 stops play. F5 now launches C. Geometry is assembled on play.
2. Keep the Encounters node’s **Run Seed** at 0 for a fresh draw. For a gentler run enable **Reduced Flashing** and **Quiet Stings** under Comfort before F6. These are review-scene Inspector settings. Use your usual safe listening level. No jump cue needs a volume change.
3. Click to capture, WASD to walk, Shift to run, mouse to look, E to interact, F for the beam, Tab to recall, J for the journal and Esc to close. Space hangs up. Let the entire call play on a first run.
4. Read the clipboard, stock Dairy and log deliveries. Answer the phone. Try the exterior electrical room. Search STAFF and the lot. Follow the road evidence to the missing spare. Unlock the room, recover the tool, reset power and read the paper behind checkout. Check the front glass by Pantry and return to the double stockroom doors. Neither objective requires seeing Eli. [B route and puzzle spoilers](NORTHLINE_PROGRESSION.md).
5. Play once before watching the showcase. On a second run vary the vehicle order, leave the flashlight off at times, ignore a sound and try returning early with the key. For a repeatable investigation enter a positive seed such as 92 and retrace the same timing and movement. The seed controls the director’s draws. Movement, input timing and frame rate can change the outcome.
6. Note when you recognized the figure, which cue you ignored, whether a glimpse lasted too long, how the quiet periods felt and whether any input, caption or clue became hard to use. Also check the first J open, station cutoff, return trip, reset and close appearance for hitches. F8 then F6 starts a new chapter.

## Local checkpoint

The creator reported **17/17 B acceptance checks passed**, including the synthetic telephone performance, blackout, environmental and vehicle investigation, key discovery, power restoration, functionality and performance. The specific creative criticism concerned the predictability and exposure of the existing Visitor. B was promoted on top of A (`7c57fbbd8bd60d35a8fa09dafcdc2325863d5215`) in local commit **`99c50bf9045ba5cfc5558c1477625dc11662fd74`**, *Complete Milestone B and promote approved NORTHLINE progression*.

A fresh checkout of the staged runtime was imported and launched headlessly and graphically. The checkpoint contains the approved resources, scripts, source tools, metadata, records, tests and eleven selected stills. Additional captures, large films, local intermediates and private continuation data stay on disk. Only the main scene changed in the committed project settings. J and Tab serialization stays unstaged. No push. C remains in the working tree. The earlier [A scene](../scenes/levels/northline_expanded_review.tscn), [original station](../scenes/levels/northline.tscn) and [V1 fallback](../scenes/levels/gas_station.tscn) still have direct entry points.

## How a sighting happens

The [C scene](../scenes/levels/northline_horror_review.tscn) inherits B and replaces the script on its existing Encounters node. The [director](../scripts/horror/director.gd) derives from the original controller to reuse the actor, camera, clock fields and destination geometry. Its own ready callback omits the old objective connection. It replaces the old physics loop. One instance of the approved non-solid actor owns the coat, contact and manually sampled animation. No navigation, physical attack, player repositioning or camera movement runs in the director.

1. [Library](../scripts/horror/library.gd) describes each event’s ID, phases, candidate marks, weight, intensity, distance interval, allowed poses, hold, timeout, ending, cue, sight requirement and repetition policy. Candidate sites and the player’s current zone both matter.
2. [Pacing](../scripts/horror/pacing.gd) checks the actual Shift and Investigation, movement, recent visits, time, history, current torch state, vehicle activity and the protected input gates. It keeps one local random stream. A zero seed randomizes. Weighted draws without replacement order eligible events. One opportunity can reject up to six marks before choosing silence. Four rotating samples every 0.32 s record recently seen empty spots for second looks.
3. A choice moves from quiet to scheduled. [Sight](../scripts/horror/sight.gd) validates the pose envelope, support, sightlines and camera exclusion. A rejection never shows the model. Armed and present occur in the same physics tick. The performance begins outside the viewport. Sound-only events skip the body.
4. Upper-body samples accumulate recognition across physics ticks. Sight loss has a short tolerance. A fast close turn with central exposure can register on the first tick. Detection starts a new reveal clock. Looking away, timeout, player movement, a modal or a narrative gate can end the event. After the hold, the actor cuts, fades, withdraws or disappears during a local dip.
5. Finishing resets the approved actor and its contact, restores temporary lighting and receiver state, and charges cooldown. Only a recognized short sting may finish its natural tail. A protected sequence stops it. The source, history and clocks belong to this scene. No asynchronous spawn timer survives restart.

### Story pacing

| Situation | Policy |
| --- | --- |
| Routine | Opening quiet of 24 s. At most one distant watcher or ambiguous sound. High probability of silence. |
| Wait, answer, receiver, outage | No competing event on the line. The first investigation interval has at least 11 s of storm. |
| Investigation | Edges, glass, beam and vehicle gaps. Echo eligibility follows a crash record or actual possession of the spare. No record is compulsory. |
| Returning | Close events gain weight. The companion needs the return task. The latch, cabinet, reset and protected UI retain priority. |
| Restored supply | Footsteps and restoration feedback are protected. Six seconds of relief on transition to open exploration. A working CRT can carry a single fragment. |
| End | Front window and stockroom destinations advance Shift even when the actor remained hidden throughout. No further events after the preview limit. |

Default limits are eight apparition attempts, two major events and five sound events, including the broadcast. A missed major also spends its budget. Ordinary spacing is 13–26 s with a longer post-major interval, an 85 s major lockout and shorter recovery after an unheard or unseen minor beat. There must be at least 2.4 m of new travel for another draw. Idle time alone cannot keep producing events. The last two marks and event types are avoided, with separate per-event cooldowns. The director can leave whole stretches silent. Five to eight sightings is a creative target for longer runs, never a quota. Current short scripted routes can yield substantially fewer recognized sightings.

### Migration

| Earlier beat in Task 013, A and B | C behavior |
| --- | --- |
| Canopy apparition on the letter | Removed the automatic appearance. Independent window watcher has near and far marks. The forecourt remains a destination. |
| Bearing cue, center aisle hold, turn and walk | No mandatory cue on crossing the rectangle. Shelf, vehicle and second-look events share the actor. The broken gait is available for short crossings. |
| Fixed doorway appearance and bank of lights dipping | Closed observation pane and optional close events replace the staging. A local single-lamp response can accompany a second look. The stockroom destination always finishes the story. |

The original three beats remain in their approved scenes. No changes to the B objective copy were necessary. It already asks the clerk to check locations.

## Library and review cues

| Event ID | Experience | Reveal / timeout in seconds |
| --- | --- | --- |
| turn | A hunched presence outside the rear view. Optional inhale, neck snap or frozen stance. Impact only on recognition. | 0.31 / 9 |
| shelf | Face, arm or shoulder near a shelf edge. Upper body pulls back over planted feet. | 0.51 / 8 |
| window | Close or distant watcher beyond the storefront panes in rain. | 1.05 / 10 |
| beam | The light must reach an exposed upper-body sample in the outage. An unlit look expires quietly. | 0.49 / 10 |
| cars | Hand beyond a roofline or a short broken step near cover. Recent compartment use increases weight once control returns. | 0.64 / 9 |
| highway | Lowered arms and a distant silhouette in fog. No recognition sting. | 1.32 / 12 |
| glass | Partial face or hand through a closed stockroom port. Opening either leaf clears him. | 0.65 / 10 |
| echo | The driver’s last words and tracks inform a short observation or a step toward NORTHLINE. | 0.69 / 10 |
| companion | Rare returning-key variant with wet steps near the service wall or on approach. | 0.34 / 8 |
| broadcast | A local receiver disturbance and “I can see the lights.” Normal programming keeps its clock. | 2.95 total |
| presence | One spatial disturbance with no actor. No guaranteed follow-up. | 1.85 total |
| second | Requires recent clear sight of an empty place and a subsequent look away. Can vanish during a local dip. | 0.60 / 9 |

The two rear events choose a floor position roughly 1.35–1.78 m behind the player with a small azimuth offset. They reject a sprint, a nearby obstruction, a player intersection and any overlap with the camera frustum. A signal can be ignored. The signature reveal lasts about 0.32 s at 60 Hz. The sting begins on recognition and never plays for an expired unseen event.

## Geometry and character

The director reuses the expanded station’s markers and adds or refines local positions. The footprint covers aisles, shelf corners, refrigeration, checkout, front windows, storage and its two observation ports, staff desk, emergency exit, pumps, service wall, dumpsters, cars, highway and embankment. Screen is a sound reference. A marker alone is never permission to place a body.

- Oriented boxes cover measured V2 skin extrema including retreat, the snap and 0.7 s of gait with 0.52 m/s travel. The first 29 mm above floor are reserved for sole contact. Four ground rays reject elevation changes and slopes. Physics layers 1, 2 and 4 include solid scenery, exit barriers and search shapes. Conservative swing radii protect moving door leaves. The player capsule and motion toward the body are checked separately. A rejection costs a candidate.
- All eight corners must clear one frustum plane. Recognition then uses camera frustum and viewport projection plus world rays to ten skeletal samples across the head, neck, torso, shoulders, wrists and legs. A blocked leg and an exposed hand are distinct. The storefront test admits named glass shapes only. Local hit heights and widths distinguish the double doors’ observation apertures from opaque metal. A second ray continues past an accepted pane.
- Beam recognition also checks the real SpotLight3D state, energy, inner cone, effective distance and an independent unobstructed light-to-character ray. Other encounters ignore it. Geometry and exposure use physical proxies. The game does not read back GPU pixels.
- [Pose driver](../scripts/horror/poses.gd) samples the approved Observation, HeadSnap and Walk actions. It adapts arms, lumbar, chest, neck and head in skeleton space. Signature, lowered observer, hunch, tilted head, opposite corner and hand biases, crossing and snap share the same 40 joints, linear weights, 17,800 triangles, material and maps. Checked the source rig in Blender 5.3.1 and measured the live skin with [ward_fit](../tools/ward_fit.gd). The measured sole minima stayed within 1.4 mm of floor height. No new imported clips or source edits. The model never passes through its wide rest stance on a visible frame.
- The old actor’s depth-prepass material copies handle short fades. Withdrawal tilts the upper body without moving the feet. A clear loss of sight can end a crossing before its maximum duration. The dip acts on one nearby powered shop light, then restores its energy. No new shadow light or capture viewport.

API cross-checks used the installed 4.8 engine and the official [Camera3D](https://docs.godotengine.org/en/stable/classes/class_camera3d.html), [PhysicsDirectSpaceState3D](https://docs.godotengine.org/en/stable/classes/class_physicsdirectspacestate3d.html) and [Skeleton3D](https://docs.godotengine.org/en/stable/classes/class_skeleton3d.html) references.

## Sound and comfort

[Effects](../scripts/horror/effects.gd) owns one spatial Horror source, with distance falloff, source-height differences and outdoor gain adjustment under the existing weather mix. The sting combines a damped impact, detuned bracket vibration, breath and electrical noise. The false-presence pool includes ragged air, joint ticks, two uneven steps, metal, hiss and a failing line. The broadcast reuses 2.95 s of the approved receiver take. A temporary copy of the existing receiver material changes its phase while the regular screen and audio clock continue. The familiar subtitle area supplies the words.

Quiet Stings lowers the transient from −5 to −15 dB. Reduced Flashing leaves the lamp steady and limits breakup on the CRT. The director leaves user volume settings unchanged. The atmospheric and dialogue code now distinguishes silent headless execution from Movie Maker’s offline mix. No change to the approved WAV or normal live playback. [Sources and restrictions](ASSET_LICENSES.md).

## Developer review

From the project root, with Godot 4.8 Stable. Each command starts a separate process. The test harness temporarily simulates focus, capture, camera turns and input in its own scene instance. Nothing installs a cheat binding in gameplay.

```powershell
$g = 'D:\Softwares\godot\Godot_v4.8-stable_win64_console.exe'
& $g --headless --path . --import
& $g --path . --script res://tools/ward_review.gd
& $g --path . --script res://tools/ward_review.gd -- only=turn seed=31 pose=snap
& $g --path . --script res://tools/ward_review.gd -- only=window anchor=Entry pose=tilt
& $g --path . --script res://tools/ward_review.gd -- route seed=31
& $g --path . --script res://tools/ward_review.gd -- route explore seed=92 measure
& $g --path . --script res://tools/ward_review.gd -- measure long
& $g --path . --script res://tools/expanded_benchmark.gd -- progression
& $g --path . --script res://tools/expanded_benchmark.gd -- horror
& $g --path . --fixed-fps 60 --script res://tools/ward_fit.gd
& $g --headless --path . --script res://tools/ward_marks.gd
foreach ($mode in 'tests','edges') {
    & $g --headless --path . --audio-driver WASAPI --max-fps 120 --script res://tools/ward_review.gd -- $mode
}
```

- The no-argument [showcase](../tools/ward_review.gd) deliberately arms each case from its preset viewing point. Use **only=** with an ID from the library. **anchor=** replaces the target, retaining the observer’s position. The camera, clearance and exposure gates can reject the override. **pose=** accepts signature, observer, hunch, tilt, peek, hand, cross or snap. Use the matching type and site for meaningful comparisons. The placement sweep reports clear yaw counts and example eye positions. It is a search aid.
- **route** runs a complete shift with scheduling enabled. **explore** adds a look around after selected inspections and a longer walk back to ELECTRICAL. Neither branch consults the actor to decide where to look. **measure** collects intervals after drawing. **long** runs the twelve-case stress pass three times. **tests** and **edges** run the alternate-path checks. **shots** writes to the existing review directory and replaces captures of the same name. Use a working copy when retaining older evidence.
- For live F6 diagnostics, enable **Encounters → Developer → Diagnostics**. Inspect the Godot output for WARD lines. The rolling in-memory log keeps 100 transitions with clock, task, zone, state, event, site, pose, recognition latency, reveal time, remaining cooldown and reason. A negative recognition latency means no validated exposure. History retains twelve charged attempts. Diagnostics default off.

## Performance

Godot 4.8 Stable 6b1d9928d, Mobile / Direct3D 12, Intel Iris Xe, Windows, 1280 × 720 with existing VSync. The production renderer, lighting quality, beam shadows, journal prewarm and project settings are preserved. The more expensive pose bake is for the offline fitting test. Timings exclude movie capture and image readback. These are single local samples.

| Run | FPS | p95 ms | p99 ms | Max ms | Median viewport CPU / GPU ms |
| --- | ---: | ---: | ---: | ---: | ---: |
| Historical B | 59.99 | 17.06 | 17.76 | 33.77 | — / 8.52 |
| Fresh B full story, 8,394 frames | 60.02 | 16.97 | 17.44 | 40.53 | 0.97 / 10.01 |
| C exploration, 11,411 frames | 60.04 | 17.01 | 17.18 | 28.12 | 0.96 / 9.48 |
| C three showcase laps, 6,297 frames | 59.96 | 17.01 | 18.79 | 30.64 | 0.96 / 10.45 |

Use the powered camera sweep below for matching content. B and C narrative runs differ in route, duration and timing. The showcase forces successive events to stress repeated use. A small difference between runs is not evidence of a general speedup.

| Matched sweep, 2,080 frames | Fresh B | C |
| --- | ---: | ---: |
| Average FPS | 60.04 | 60.06 |
| Worst frame, ms | 19.22 | 18.00 |
| Setup, ms | 1,675.1 | 1,733.2 |
| Restart, ms | 1,127.2 | 1,031.7 |
| Static memory snapshot, MiB | 191.29 | 191.95 |
| Rendering memory snapshot, MiB | 691.77 | 691.77 |
| First J worst of 20 frames, ms | 17.24 | 17.08 |

The same V2 actor and animation resources stay loaded. New effects are small preloaded streams. Initial setup rose by 58 ms in the matched sample. Historical B setup was 1.88 s. The first 20 actor-present frames in the stress test peaked at 16.93 ms. Subsequent work did show occasional missed refreshes, particularly during turn-around testing. The hardware target is met on average. It is not a locked frame budget.

| Selected C windows | Frames | FPS | p95 ms | p99 ms | Max ms |
| --- | ---: | ---: | ---: | ---: | ---: |
| Powered interior | 404 | 60.04 | 17.07 | 17.32 | 20.97 |
| Outage interior | 1,015 | 60.04 | 17.02 | 17.16 | 28.12 |
| Outage exterior | 4,296 | 60.04 | 17.01 | 17.22 | 24.04 |
| Key return outside | 1,972 | 60.04 | 17.01 | 17.16 | 22.89 |
| Stress test with actor shown, including off camera | 2,504 | 59.92 | 17.02 | 19.41 | 30.64 |
| Turn window | 377 | 59.10 | 19.61 | 21.62 | 30.64 |
| Beam window | 507 | 60.03 | 17.05 | 17.18 | 27.65 |
| Companion window | 390 | 60.04 | 17.03 | 17.12 | 17.21 |

## Verification and interpretation

[Selected runs, samples and outcomes](../reviews/northline_horror/verification.txt). The timings and results are automated developer measurements. The creator subsequently passed C 20/20.

- The real-time exploratory route completed all 359 checks in 190.06 s. Seed 92 scheduled beam, turn, false presence, beam and window. The first beam was left behind, the turn was recognized, the paper interrupted the sound, the return beam was recognized and the window was missed. One major event. No forced sighting was required.
- The earlier short fixed-rate seed 31 run passed 354 checks without recognizing a sighting. The longer seed 92 headless run recognized a crash crossing and a second look. The fixed-input selection test repeated seed 31 twice with an identical history, then produced a different sequence for 92. Reproducing actual play also requires matching time steps and traversal.
- The controlled showcase passed 132 checks including saved stills. Three back-to-back laps passed 252. Tests include real camera exclusion, opaque shelf and vehicle rays, aperture and sill discrimination, cap and pose rejection, open doors, first visible frame, brief hold, expiry, loss of focus, interruption, idle silence, limits, cue cleanup, restoration and fresh instances. The alternative route covers early key acquisition, omitted evidence, silent dialogue, hang-up, duplicate prevention, re-entry and restart at selected states.
- B’s isolated graphical route passed 357 checks and its alternative path passed 74. A’s expanded route and narrative passed 87 and 139. Original station 167, puzzle 78, journal 60, audio 84, original shift 142, earlier encounter controller 71, V1 62 and V2 68. Original UI 48 and B UI 46 per resolution at 960 × 540, 1280 × 720 and 1920 × 1080. B’s earlier 52-count UI run additionally checked file writes.
- Development corrected an initial anchor-type mismatch, removed unsafe showcase positions and corrected a movement-away test whose endpoint remained within range. Uncapped headless rehearsals also exposed Jolt worker pressure. Use the capped WASAPI commands for logic checks. No Windows export or individual C manual tests are claimed.

### Clean-copy and capture checks

The independent final project copy passed fresh import, controller parse, 120-frame headless and graphical starts for F5 and F6, a 357-check B replay, 118 director checks and 76 C alternative-route checks. The eight-pose fit test passed 12 assertions. Each TV caption run passed 25 assertions and produced native 960 × 540, 1280 × 720 and 1920 × 1080 images. All changed runtime and tool bytes matched the copy.

Godot Movie Maker recorded both videos separately. The exploratory recording passed 351 checks including its saved frames. The offline audio driver skips hardware-only assertions. Both videos retain game levels. The encoder reported that the mix is quieter than its online publishing preset, as intended for this private review. The showcase measured −28.7 LUFS with −12.6 dBTP and the shift measured −24.5 LUFS with −6.1 dBTP. No loudness boost. Inspected the encoded frame sheets and the separate reveal images.

## Creative assessment and limits

The stockroom ports and parked car roofline give the strongest partial views in the captured cases. The companion reads clearly at arm’s length under the moving beam. The highway figure is intentionally easy to miss, as is the hand at the shelf. A quick route can be very quiet. The original merchandise repetition, angular cars, approximate wet response and V2 hair and shoulder limitations remain. Shock timing, acoustic balance and whether a long quiet run feels empty require human review.

Clearance uses conservative sampled boxes and authored colliders. Thin decorative meshes without physical proxies, animated fingers and exact pixel coverage are approximations. The stockroom case depends on closing both doors after the duties. A parked vehicle can conceal an actor completely. Reflections are not used as sight sensors. Spatial attenuation and the station’s existing mix approximate acoustics. Comfort switches are scene properties, not persistent menu preferences. The normal run uses scripted traversal with some staged starts, so it cannot prove blind playability.

**Closure.** Retain the approved psychological design. Known limits include a residual Field Journal hitch, frame spikes, Inspector-only comfort options, environmental polish and unverified redistribution rights. No Windows export was tested for C.
