# NORTHLINE  /  Milestone A

**Closed and promoted to F5.** The creator gave positive feedback on the explorable expansion and authorized promotion. No individual manual results were supplied. [Expanded station](../scenes/levels/northline_expanded_review.tscn) · [Original station](../scenes/levels/northline.tscn). This report records the review build. Its F5 and F6 comparison labels refer to the original and expanded layouts at measurement time. The five presentation limitations are accepted for later polish.

Local walkthrough, 31 seconds · [Gameplay gallery](../reviews/northline_expanded/README.md) · [Verification record](../reviews/northline_expanded/verification.txt) · [Licensing](ASSET_LICENSES.md)

![Canopy and entrance](../reviews/northline_expanded/canopy.png)

## Layout and scale

| [Creator plan](../asset_sources/northline/references/01_northline_master_floor_plan.webp) | [Candidate plan](../reviews/northline_expanded/plan.png) |
| --- | --- |
| ![Reference](../asset_sources/northline/references/01_northline_master_floor_plan.webp) | ![Annotated metre plan](../reviews/northline_expanded/plan.png) |

North is −Z. +X runs toward parking. One world unit is one metre. Ground level is Y = 0. The diagram uses measured coordinates with symbols for vehicles and shelving. The bottom inset covers the full walkable highway.

| Area | Approved footprint in metres | F6 clear dimensions or extent in metres |
| --- | --- | --- |
| Food Mart | 12 × 9 | 20 × 14, X −10 to 10, Z −4.5 to 9.5 |
| Stockroom | 5 × 4 | 14.8 × 9.3, X −10 to 4.8, Z −14 to −4.7 |
| Staff | None | 5 × 4.4, X 5 to 10, Z −9.1 to −4.7 |
| Electrical | 3 × 4, internal | 5 × 4.7, X 5 to 10, Z −14 to −9.3 |
| Forecourt | 18 × 15, two pumps | About 24 × 20, four pumps beneath an 18 × 10 canopy |
| Parking | None | 20.8 × 23.9 including circulation and service strip, eight marked bays |
| Crash | None | About 17 × 18 including approaches, bank and runoff |
| Highway | Decorative | 80 × 7 lanes combined, X −40 to 40, Z 30.5 to 37.5, plus shoulders |

The old nominal floors total 410 m² including paving. The new interior totals 463.1 m². The outdoor area inside the perimeter is approximately 2,075 m² before obstacles. The 43 × 20.7 m apron and verge, 80 × 8.6 m highway with shoulders and 20.8 × 23.9 m lot bring the new combined footprint to about 2,538 m². These figures include the areas under fixtures and perimeter rails. They are not net pedestrian area.

The rear wall stays near the approved encounter coordinates. The extra width accommodates six 0.982 m deep runs on 2.3 m centres, about 1.32 m between runs and a roughly 1.56 m cross passage. Staggered end bays break sightlines. Four freestanding 1 × 4.1 m storage rows leave a wide receiving spine. Short wall racks carry the approved delivery boxes. The rear rooms share a 3.2 m ceiling datum with the shop. The approved player still uses a 1.8 m capsule, radius 0.32 m, a 1.65 m eye and a 2 m first-hit ray. The old single door had a 0.92 × 2.062 m leaf.

The floor plan’s approximate exit moved north to the staff wall. This preserves a direct staff-to-lot connection and a solid separation between staff and power. The east lot is longer than the nominal target so it serves both doors, the bicycle, unloading space and passenger clearance. The larger crash verge allows a walkable incline beside the wreck. Flood barricades end the playable highway while the road continues visually.

## Architecture and access

| Plan | Connection | Centre X, Z | Interaction |
| --- | --- | --- | --- |
| A | Forecourt and Food Mart | 0, 9.6 | Paired glazed leaves swing out. E on either operates both. |
| B | Food Mart and receiving | −4, −4.6 | Paired industrial leaves with observation panes, hinges and plates swing north. |
| C | Food Mart and staff | 6.3, −4.6 | Interior employee door swings into staff. |
| D | Staff to parking | 10.1, −6.25 | Push bar, inside-only activation. A player-only collision gate prevents backtracking even before the closer finishes. |
| E | Parking and electrical | 10.1, −11.7 | Steel door swings inward. The lock remains accessible and unlocked. There is no internal passage. |

Paired hinges are 2.01 m apart. Single leaves have 0.918 × 2.14 m collision. [Portal](../scripts/expanded/portal.gd) uses the original interaction component, sampled obstruction sweep, state machine, sounds and lock API. The closer waits for the player to clear its arc. Back away from an obstructed leaf. Only the candidate player sees the extra collision layer. The emergency exit never disables the front doors.

The root extends the V2 adapter and the original station power controller. [Site](../scripts/expanded/site.gd) places all sections before their children become ready. The three [local section scenes](../scenes/levels/expanded/) retain the checkout and puzzle hierarchies. Shop, Storefront, Retail, Storage, Utility, Staff, Forecourt, Dispensers, Parking, Roadside and Crash hold the physical zones. Player, Shift, Audio, Rain and Encounters remain local to the level. No change to Input Map, renderer, physics, main scene or player movement. The generated geometry appears on play. The editor tree is a partial layout view.

The four task-direction overrides feed both the HUD and Field Journal. The window knock, phone, roof, checkout, refrigerator, storage, cabinet and sighting positions follow the expanded layout. The approved phone dialogue, original outage and restoration sequence, inventory, checklist, lock code, hidden message and preview endpoint remain intact. The receiver and storm add no narrative triggers.

## Art and systems

- **Food Mart.** 28 gondola bays, stock and price strips, original 16-design package atlas, cans, jars, bottles, cartons and bags, two tall chilled cases, low meal case, shelf offers, a rubber runner, coffee dispensers, microwave, receipts, till, clipboard and telephone. The original restock batch lives at Retail/Bay32. Per-bay MultiMeshes keep goods local and noninteractive. New merchandise culls at 12 m.
- **Employee rooms.** Steel rack frames with orange rails, taped cartons, returnable crates, stacked pallets, mop, cleaning supplies, cabinet, locker, tool bench, notices, partially completed inventory, employee card, clock, desk, personal mug and chair. Conduit, distribution boxes and service signs frame the original working breaker.
- **Forecourt and highway.** Reused fuel dispensers, readouts, numbered signs, bollards, islands, canopy braces, curbs, grates, lined bays, racks and bicycle lock, dumpsters, cartons, utility meters, power lines, shoulder posts, drainage strips, conifers and grass. Two curved skid paths lead to broken vegetation, displaced soil, trim debris and the open driver door. The wreck has independent amber pulses at 0.54-second intervals.
- **Materials.** Existing ceramic, concrete and asphalt maps provide the principal PBR detail. New tiled finish and normal maps, soil, floor contact mask, painted metal, steel, printed packaging, tinted glass and separate rubber, cloth and metallic paint finishes provide local variation. World-space ponding and panel reflections use the new canopy and facade coordinates. No live reflection viewport, LightmapGI or volumetric fog.
- **Lighting.** Twelve public ceiling panels, local cooler and checkout fills, warmer office lighting, switched rear fixtures, canopy banks, service lamps and parking lamps use bounded light masks. Fixed shadows remain limited to EastFront and the storage work light. The projected flashlight remains independent. The road lamps, sky fill and crash hazards remain outside station power. The isolated diagnostic switches the existing supply at READ, tests lights, emitters, audio and rain, then restores it without advancing the story. [On](../reviews/northline_expanded/lit.png) · [Off](../reviews/northline_expanded/blackout.png) · [Flashlight](../reviews/northline_expanded/flashlight.png).
- **Weather and sound.** Twelve static rain batches exclude the shop and canopy. Vertex motion, distance fading, ordinary depth fog and a low ambient sky separate near and distant objects. The original weather crossfade now accounts for the east wall as well as the main entrance. The [CRT](../reviews/northline_expanded/crt.png) uses one quad, two original cards, mild curvature, scanlines and retuning interference. The nine-second spatial noise loop alternates storm and detour cards. Receiver hiss is the audio treatment. No speech, music or TV footage was added.

| Supply group | Candidate loads |
| --- | --- |
| main_shop | Public lights, refrigerator strips and spill, entrance sign, coffee and aisle fills |
| checkout | Till lights, office, employee entrance and CRT screen, spill and audio |
| storage | Local switch, receiving lights, diffusers and ambience |
| utility | Local switch, electrical room fixture and cabinet ambience |
| canopy | Fuel lights, pump readouts and number signs, rain and wet highlights |
| signage | Fascia, porch, canopy ribbon, price sign, service and parking lights |

## Fleet and future anchors

The five original Blender 5.3.1 sources have separate paint, glass, rubber, alloy and interior materials. The exported counts below are triangles before Godot’s generated distance LODs. Each GLB has five meshes and twelve materials. Reimport exposed collapsed faces in narrow trim. The generator now limits bevels by adjacent edge length and removes collapsed triangles. All five revised exports passed reimport checks for UVs, vertex and corner normals, component count and ground contact. Simple body and cabin boxes handle player collision. The wreck adds a separate open-door box.

| Local body | Centre X, Z | GLB triangles | Role |
| --- | --- | ---: | --- |
| Parking/Hatch | 15.4, −3 | 13,764 | Employee hatchback |
| Parking/Courier | 25, −6 | 15,172 | Panel delivery van |
| Parking/Saloon | 25, 3 | 13,892 | Abandoned sedan |
| Parking/Pickup | 15.4, 6 | 14,216 | Maintenance truck |
| Crash/Wreck | 23, 22 | 14,776 | Grey sedan, buckled hood and fractured glass |

Each body owns Cargo, Console, DriverSeat and PersonalEffects markers and a Vehicle subtree with DriverDoor, PassengerDoor, Glovebox and Trunk parts. Match imported part names by prefix where Blender retained numeric suffixes. Future animation needs final skin and latch work. The parked flanks share fixed body panels. The compartments cannot be searched in this build. Crash/Wreck adds DashCamera and StaffIdentification. Crash/DrainKey and Crash/Trail mark the possible key and evidence route. Utility/PowerDoor/Hinge/Visuals/Cylinder is the exterior lock location. No dropped key, journal objective or new item exists.

The inert Anchors group holds Blind, AisleEnd, Behind, Refrigeration, Window, Checkout, Screen, Porthole, Warehouse, Desk, Emergency, Electrical, Van, Waste, Highway and Bank. These cover peripheral and behind-player staging, glass and porthole peeks, partial shelf concealment, flashlight reveals and vehicle sightlines. They do not spawn actors or define AI navigation. Active staging still uses only Encounters/Canopy, Aisle and Doorway. The adapter offsets the aisle to Z −3.07 once. The actor seeks Idle before showing. The 2.144 m neutral transition envelope intersects the doorway, so never expose a neutral pose there.

## Performance and verification

Automated on Intel Iris Xe, Godot 4.8 Stable 6b1d9928d, Mobile / Direct3D 12 at native 1280 × 720, default VSync. No screenshots or video readback during timed passes. The comparable [benchmark](../tools/expanded_benchmark.gd) sweeps the camera at standing height. It samples 180 displayed intervals per zone after 25 settling frames, 420 for the road and 20 for each journal opening. It bypasses controller physics for repeatability. The separate route suite walks with collision. The original station lacks the additional outdoor zones.

| Scene and view | FPS | p95 ms | p99 ms | Max ms | Median render CPU / GPU ms | Median draws | Median primitives |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| F5 shop | 60.04 | 17.04 | 17.56 | 17.56 | 0.70 / 3.90 | 229 | 59,514 |
| F6 shop | 60.04 | 17.13 | 19.11 | 19.99 | 2.34 / 10.90 | 210 | 107,993 |
| F5 stock | 60.04 | 17.10 | 17.35 | 17.48 | 0.53 / 2.12 | 115 | 33,722 |
| F6 stock | 60.04 | 17.00 | 17.07 | 17.11 | 1.96 / 7.36 | 121 | 70,133 |
| F6 staff | 60.04 | 17.10 | 17.26 | 17.27 | 2.10 / 7.36 | 111 | 126,385 |
| F6 parking wall | 60.05 | 17.05 | 17.22 | 17.28 | 2.09 / 9.77 | 110 | 84,977 |
| F5 breaker | 60.04 | 16.92 | 17.01 | 17.02 | 0.41 / 7.19 | 49 | 10,626 |
| F6 breaker | 60.06 | 17.05 | 17.27 | 17.30 | 1.75 / 8.44 | 53 | 62,807 |
| F5 forecourt | 60.06 | 16.92 | 17.13 | 17.61 | 0.97 / 9.96 | 423 | 77,783 |
| F6 forecourt | 60.03 | 17.05 | 17.29 | 17.38 | 2.40 / 8.70 | 442 | 221,250 |
| F6 parking | 60.04 | 17.09 | 17.33 | 17.63 | 1.86 / 8.57 | 171 | 160,955 |
| F6 road | 60.04 | 16.99 | 17.16 | 17.55 | 2.08 / 7.14 | 187 | 170,757 |
| F6 crash | 60.04 | 17.07 | 17.38 | 17.45 | 1.89 / 7.70 | 67 | 133,261 |
| F5 beam | 60.03 | 17.01 | 17.11 | 17.15 | 0.44 / 7.30 | 66 | 25,406 |
| F6 beam | 60.05 | 17.00 | 17.12 | 17.20 | 1.71 / 8.52 | 131 | 115,377 |

| Measurement | Approved F5 | Expanded F6 |
| --- | ---: | ---: |
| Scene load, instantiation and harness setup | 1,832 ms | 2,203 ms |
| Repeat setup after release | 1,255 ms | 1,485 ms |
| Godot static / rendering memory after startup | 160.2 / 508.2 MiB | 189.4 / 698.5 MiB |
| First / second journal peak in controlled sweep | 22.72 / 17.04 ms | 23.86 / 17.03 ms |

These are Godot memory counters on an integrated GPU. Do not sum them or treat them as peak process working set. Setup includes the simulated input bindings. Journal peaks are short input-window maxima. The existing prewarm remains intact. The approved historical 36.91 ms first opening and 60.05 FPS route are retained separately in [Performance](PERFORMANCE.md).

### Timing interpretation

The new F5 [Visitor route](../tools/visitor_review.gd) ran 1,510 frames in 25.14 s at 60.07 FPS, p95 17.11 ms, p99 18.88 ms, maximum 34.66 ms, median render CPU 0.87 ms and GPU 10.39 ms. Its journal segment peaked at 28.07 ms. A longer F6 shift includes the call, waiting, interaction, journal and all three sightings, so these narrative samples cover different workloads.

The **final F6 shift** ran 5,474 frames in 91.25 s at **59.99 FPS** with p95 17.10 ms, p99 18.27 ms, maximum 35.31 ms and median render CPU / GPU 2.52 / 10.45 ms. The longest interval was at checkout during the waiting phase. The in-story journal window peaked at 18.38 ms. The separate final camera sweeps covered 2,080 intervals in 34.64 s.

Before the final texture import adjustment, a 5,480-frame F6 shift took 91.27 s at 60.04 FPS with 17.07 / 17.72 / 42.18 ms p95 / p99 / maximum. Two successive F6 sweeps measured 4,160 intervals over 69.29 s. The highest median GPU time was 11.42 ms in the rain, and the worst interval was 39.21 ms on the road. A subsequent pass with compressed finish and package maps and mipmaps measured 60.04 FPS, p95 17.10 ms, p99 17.49 ms and a 36.35 ms maximum on the shift. The tables use the final build with the corrected vehicle bevels.

The forecourt is the heaviest view by submitted geometry. Large GPU headroom in some views does not establish frame-perfect pacing. The 16.67 ms target is occasionally exceeded, especially at camera changes, first display of UI and new scenery. Some interactions are tested by jumping between standing points. Do not attribute these spikes to a specific driver or subsystem without a trace.

### Optimization choices

- Local section batches, shared package silhouettes, a 1K grocery atlas and fixed static collisions avoid per-item scripts or rigid bodies. Vehicles retain imported LODs and cull at 49 m. Procedural vegetation uses a single opaque mesh plus batched trunks. Pavement is divided by light region.
- On an intermediate build, wall occluders reduced service-wall median draws from 292 to 103 and GPU time from 11.07 to 6.59 ms. Render CPU rose from 1.34 to 1.73 ms. The beam sample cost more with occlusion, and parking still spiked. These were short development runs under variable host load. Kept wall occluders for the enclosed rooms and parking wall. The Inspector toggle affects this viewport while the candidate is loaded. No global configuration change.
- [Godot 4.8 MultiMesh guidance](https://docs.godotengine.org/en/4.8/tutorials/performance/using_multimesh.html) informed the local batches. See also [3D optimization](https://docs.godotengine.org/en/4.8/tutorials/performance/optimizing_3d_performance.html) and [LightmapGI](https://docs.godotengine.org/en/4.8/tutorials/3d/global_illumination/using_lightmap_gi.html). The installed engine exercised the actual APIs.

### Automated checks

| Scope | Result |
| --- | --- |
| Clean runtime copy | Import, 35 script parses and six 120-frame headless starts passed. Included F5, V1, independent V2, test room, asset showcase and expanded station. Excluded the legacy raw V2 source folder and the existing cache. |
| Approved regressions | Station 167, audio 84, shift 142, V1 62 and V2 review 68 passed with headless WASAPI. Graphical puzzle 78, journal 182 and UI 45 at each of 960 × 540, 1280 × 720 and 1920 × 1080 for the UI suite. Puzzle and journal ran at 720p. |
| Candidate route | 86 checks in the clean run. Includes sweep clearance, Staff Area exit, blocked reverse, exterior E, front return, double leaves, walls, shelf and car contacts, road and climbing and descending the bank. |
| Candidate story | 138 clean headless checks, including power cut before progression, 17 journal tasks, puzzle evidence, sights and restart. Repeated headless at two additional requested window sizes. Only graphical resolution tests establish UI sizing. The 720p graphical capture pass logged 144 checks. |
| Visitor | Actual skinned vertices sampled at the three marks, four poses at nine times each and 81 turn/departure samples. Maximum width 1.285 m, sole range −1.41 to +1.41 mm. No detected vertex penetration into tested collision boxes. Full neutral envelope does not fit the doorway. |
| Creator desktop | Pending. Focus, mouse capture, aiming and key events were simulated. The normal engine starts do not simulate pressing F6 in the editor or verify a packaged Windows export. |

Counts overlap. The [route](../tools/expanded_route.gd) walks connected paths and resets position for individual wall probes. The [shift](../tools/expanded_shift.gd) targets real colliders from staged positions and walks the final sighting path. The [fit check](../tools/expanded_fit.gd) samples geometry separately. Automated audio checks establish playback and state, not listening quality.

### Reproduction

Run from the project root in PowerShell. The final two timing runs must be separate from capture and import jobs.

```powershell
$g = 'D:\Softwares\godot\Godot_v4.8-stable_win64_console.exe'
& $g --version
& $g --headless --path . --import
& $g --headless --path . --script res://scripts/player/player_controller.gd --check-only
& $g --headless --path . --quit-after 120
& $g --headless --path . --fixed-fps 60 --script res://tools/expanded_route.gd
& $g --headless --path . --fixed-fps 60 --script res://tools/expanded_shift.gd
& $g --path . --script res://tools/expanded_fit.gd
& $g --path . --script res://tools/expanded_views.gd
& $g --path . --script res://tools/expanded_shift.gd -- shots out res://reviews/northline_expanded
& $g --path . --script res://tools/expanded_benchmark.gd -- base
& $g --path . --script res://tools/expanded_benchmark.gd -- long
& $g --path . --script res://tools/expanded_shift.gd -- measure
```


## Remaining review risks

- **Presentation.** Stock repeats across the six runs. Rear storage, tree silhouettes and the transition from the sloped bank to the shoulder have simpler forms than the checkout. Inspect the wreck close up, especially glass sorting, fixed panel seams, angular trim and tire contact. The damage is hand-shaped and static. Reflections approximate the light panels. The CRT has two repeating bulletins and noise, with no voiced programme.
- **Interaction.** The vehicles use simplified boxes and the bank uses a limited collision surface. Check the open driver door, push bar and paired leaves from oblique angles at walking and sprint speed. Verify a wall or narrow fixture cannot conceal a usable target. The clip samples only cover the authored sighting positions. No pathfinding or pursuit exists.
- **Production.** The layout builders run on level entry. Changes to the shared station nodes must also be checked against the three local section scenes. The smaller approved station remains the reference for regression testing. A stable 60 FPS on every refresh, long-session behavior and a packaged build are unverified. The environment stills show the corrected fleet. The walkthrough and story stills were recorded before the final texture import and trim cleanup. Judge movement, sound balance, readability and tone in play.

## Assets, files and preservation

All additions cost **$0**. The new geometry, procedurally authored surface maps, print artwork and noise loop are original project work. Reused assets and the supplied plan are identified in [Asset licenses](ASSET_LICENSES.md). The private-use restriction for the existing Visitor V2 still applies. Keep this candidate and review media private.

The [file inventory](../reviews/northline_expanded/files.txt) separates additions and modifications. New runtime sources comprise the review scene and three sections, seven expanded scripts, fleet GLBs, six textures, receiver audio, bulletin shader and Godot metadata. Editable sources live in [art_source/original/fleet](../art_source/original/fleet/). [Reproduction notes](ASSET_PIPELINE.md) cover the two generators. Six Godot tools and [review media](../reviews/northline_expanded/) accompany the build. Shared edits are limited to shift directions and knock placement, rain, station sound, rain and wet shaders, and project records.

HEAD remained `bbf556b8d51959b1425ea0c103b7bd63fb9c7130`. The original 101 excluded files and the supplied floor plan matched their initial SHA-256 hashes. The existing J and Tab serialization changes in `project.godot` matched the pre-work hash. The approved station, character sources, V1 fallback, V2 review and journal prewarming code remain untouched. No index changes, commits, pushes, history changes or cleanup. New files are untracked. Working logs, staging exports and the separate import copy are in ignored local build storage.

## Creator playtest

1. Open [project.godot](../project.godot) in Godot 4.8 Stable. Let import finish. Double-click `res://scenes/levels/northline_expanded_review.tscn` in FileSystem. Press **F6** to run that scene. Leave the project main scene alone. Use a 1280 × 720 game viewport for the hardware comparison.
2. Click to capture the mouse. Use WASD and mouse, hold Shift to sprint, E to interact, F for the flashlight, Tab for the objective and J for the Field Journal. Esc dismisses a panel or frees the mouse. Click to recapture. Check the first journal opening, close it, then reopen it. Check focus loss and return.
3. While the lights are on, read the CRT, inspect the cold cases, walk both ends of all six aisles and weave through all four storage rows. Try standing in a door swing. Leave the Staff Area through the push bar and try re-entering immediately and after the door closes. Return through the front. Confirm no door from storage or staff enters electrical.
4. Walk around the hatch, van, sedan, truck, bike and dumpsters. Cross the painted bays, inspect the canopy from the road, walk to both highway barriers and follow the skid marks to the crash. Walk up and down the bank. Check the hazards, glare, fog, wet reflections, tree line, rain under cover and changes in sound across doorways. No vehicle inventory or outdoor key is expected.
5. At checkout read the clipboard. Open STOCKROOM and take the top box from the floor stack just inside on the left. Restock the top shelf under MILK on the east side of 03 Dairy near the rear. Check the back delivery by the locker and the right wall delivery near the doors. Record both at the register. Wait for the ring, answer and let the call finish.
6. During the existing outage use F. Go through STAFF and the push bar or leave through the front. Follow the parking wall north to ELECTRICAL. Enter with E. Open the cabinet and use E again on the breaker. Check restoration and read the memo next to the cabinet. Come back through the glass front doors.
7. Find the spare key above the right-hand delivery. Open locker 7 and read its note. Inspect the yellow service tag on the inward face of the left pump nearest the building. Return to the toolbox by the locker. Enter the three digits and press Enter. Take the screwdriver. Open the loose vent under the checkout TV and interact again to read the letter. **Puzzle spoiler** — the combination is 027.
8. At the front glass, line up between 01 Pantry and 02 Grocery, look outside, then turn back when prompted. Watch the turn and departure. Walk up the aisle and angle toward the double stockroom doors. Check the close sighting with the flashlight. Approach the doors and confirm the preview endpoint and 17 journal tasks.
9. Use **F8** to stop and **F6** to verify a clean start. Stop again. **F5** now launches the expanded station. Use F6 with northline.tscn for the smaller station. Compare frame pacing on the same machine, especially entering the rain, looking across parking, toggling the flashlight and opening the journal. Record the area, direction, action, visible defect and profiler spike for each issue.

**Next work.** Separate Milestone B candidate for the revised outage and key custody. Further encounter design and survival remain deferred.
