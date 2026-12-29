# NORTHLINE · The return slip

**Closed and promoted.** The creator passed all 17 manual tests, accepting the synthetic call, power transitions, vehicle searches, key investigation, restoration, functionality and performance. The three Visitor encounters remain predictable. That feedback belongs to the next milestone.

[Gameplay evidence](../reviews/northline_progression/README.md) · 47-second walkthrough in the local gallery · [Test record](../reviews/northline_progression/verification.txt) · [B file list](../reviews/northline_progression/files.txt)

## Checkpoint and scope

The creator positively reviewed the explorable expanded environment and authorized promotion. No individual manual outcomes were supplied. From `bbf556b8d51959b1425ea0c103b7bd63fb9c7130`, the local A checkpoint is **`7c57fbbd8bd60d35a8fa09dafcdc2325863d5215`**. Its staged runtime passed a fresh checkout and import before commit. At the A checkpoint F5 opened `northline_expanded_review.tscn`. The original `northline.tscn` remains directly playable. See the [A closure record](../reviews/northline_expanded/verification.txt).

Only the main scene changed in the committed project settings. The creator’s J and Tab serialization edits remain unstaged. Existing source files, private references, additional A renders and legacy loose assets remain local. B supersedes A on F5. Nothing was pushed. No new renderer settings, paid content, map expansion, hostile behavior or survival systems.

## First play, without spoilers

1. Open the repository’s **project.godot** in **Godot 4.8 Stable**. Let import finish. In FileSystem double-click **res://scenes/levels/northline_progression_review.tscn**. With that scene active press **F6** (Run Current Scene). Leave the main scene unchanged. F8 stops play. F5 now runs B. To replay A, open northline_expanded_review.tscn with F6.
2. Click to capture the mouse. Use WASD to walk, mouse to look, Shift to run, E to interact, F for the flashlight, Tab to recall the objective, J for the Field Journal and Esc to back out. Aim at the object itself within two metres. Try the first run with sound on and let the call finish.
3. Start with the clipboard beside the phone. Follow the tasks. After the outage, try finding the spare from the station records alone. Note where you hesitate, any prompt hidden by another object, and whether the storm masks a line. Check that the road and the return trip are readable with the beam.
4. After the lights return, continue through the letter and Visitor sequence. Check the journal for skipped or duplicate entries. Stop with F8 and start again with F6. On a second pass, explore early and hang up with Space. Check for clean inventory, a locked door, a fresh ringing phone and just one outage.
5. At 1280 × 720 watch the first journal open, the shutter, dashcam, cut and reset for hitches. Record any reproducible issue with the current task, location and input. The approval decision covers story clarity, audio, darkness, vehicle reach, pacing, performance and compatibility.

## Full route and spoilers

1. **Close the shop.** Read the checklist behind checkout. Take the top milk box from the floor stack left of the stockroom double doors. Fill the empty top shelf on the counter side of aisle 03 Dairy near the rear. Check both stockroom deliveries, one on the back rack near the locker and one on the right rack by the door. Log them at the register. Wait by the counter and answer the ringing handset.
2. **Stay on the line.** The caller can already see NORTHLINE’s lights. The last warning precedes the actual cut. F still works. Leave through STAFF behind checkout and push the side exit bar, or take the main doors. The push bar only works from inside. Walk along the parking wall toward the back to the steel ELECTRICAL door. Trying the handle changes *Investigate the Power Room* to *Find the Power Room Key*.
3. **Find out who has it.** Re-enter through the storefront. Read the white handover on the staff noticeboard by the blue lockers and the register on the desk. Former night attendant Eli Ward was due back tonight with yellow spare ELEC-02. He drives a grey sedan. The return signature is blank.
4. **Search the lot.** At each opening press E, allow the movement to finish, then E again to inspect. Closing the record returns the panel to rest. These are optional leads.

| Vehicle | Where to aim | What it adds |
| --- | --- | --- |
| Employee hatchback | Driver window facing the forecourt, then door pocket | June’s shift swap and a request for a ride |
| Delivery van | Rear cargo shutter | Manifest NL 2048/2049 and the flooded bridge |
| Abandoned sedan | Trunk at the far curb | Travel bag, bus ticket and a paid parking receipt |
| Maintenance pickup | Tool chest in the bed | Work ticket for the seized cabinet and the red toolbox |

5. **Follow the road.** Look for braking marks on the highway across from the lot. Follow them off the road toward the amber hazards on the embankment. Inspect the inactive NORTHLINE credential 031 by the driver’s door, the wallet at the sill and the dashcam by the front pillar. The wallet’s photo description places Eli at the shop. A torn yellow loop and the sound of the same caller tie the crash to the missing key. Follow the muddy boot prints toward the storm drain. Take the yellow key on the grate (world X 18.17, Z 20.79).
6. **Return to the Power Room.** The prompt changes to *Unlock with ELEC-02*. Use E at the exterior door (X 10.1, Z −11.7). The cylinder turns and the door opens. Read the memo by the breaker. B requires the screwdriver **before** the reset. Opening the room alone leaves supply off.
7. **Service the cabinet.** Return via the front. Collect the separate red-tag locker key above the right delivery. Open stockroom locker 7 and read the maintenance note. Check the yellow service tag on the inward face of the left pump nearest the building. At the red toolbox by the locker, combine the two tag digits and the locker number. Type **027** and press Enter. H gives hints. Take the screwdriver. Return to ELECTRICAL. Use E to unscrew the cabinet and E again to reset.
8. **Finish the shift.** Follow the footsteps back to checkout. Use the screwdriver on the vent and read the letter inside. Look through the front glass by aisle 01 Pantry, between 01 and 02. Turn toward the rear and walk back toward the stockroom through the aisle. The existing window, aisle and close Visitor V2 beats lead to the current endpoint. Check J for the completed history.

## How it works

The [review scene](../scenes/levels/northline_progression_review.tscn) inherits A. The optional Investigation sibling binds to Shift. Shift retains one task machine, timer, inventory, journal, input gates and encounter handoff. Investigation owns the call, outage and recovery guards, evidence presentation and door handle. Field builds local targets at A’s anchors. Compartment handles moving parts. Records supplies copy and Inspection draws the credential and recorder. No new autoload, duplicate station or continuous discovery scan.

* **Telephone.** The spatial ring leads to the handset. The receiver plays through Voice. Timed captions run independently of playback. The [22-second call](../assets/audio/investigation/night_call.wav) reads “Hello? … NORTHLINE? I can see the lights. I’m almost there. Please… don’t let them go out.” Breathing and a distant metal strike interrupt him. “When it gets dark… Don’t turn around.” The final line starts at 19.38 s. The cut follows at 22 s, or immediately on hang-up. Only a player who reached the warning logs it. Muted, unavailable or disabled voice cannot stall the shift.
* **Supply.** A relay transient accompanies the disconnect. The existing station controller cuts main shop, checkout, stockroom, utility, canopy and signage circuits including dependent fixtures, CRT and powered loops. Local material overrides also remove emissive displays on four imported dispensers and the telephone. Manual switch states survive the outage. Roadside illumination, sky, battery hazards, flashlight and weather remain independent. Rain and wet response continue. Restore returns the stored groups, sounds and original materials once. The storm continues under the returning electrical hum.
* **Access.** The door starts locked. Trying it early never starts the hunt. Only an outage plus inventory ownership permits unlocking. Repeated attempts cannot add duplicate tasks. Taking ELEC-02 early retires its world target immediately, preserves routine work and skips redundant objectives when the call ends. Finding it after the cut can bypass the lock probe. No optional record is required. The key remains in Items. A wrong code, a locked room or a missing tool cannot confer restoration. After repair the normal door remains usable.
* **Search.** New layer 4 targets join the existing first-hit player ray. Vehicle body collision stays fixed. Window glass, shutter, trunk and chest move within their vehicle footprints without sweeping physics bodies through the player. Latches give positional feedback. Close inspection releases input and stops any recording. The small key has a forgiving target on the grate. Stockroom and outdoor keys have distinct IDs and previews.
* **Journal.** History records tasks actually left, including the three investigation stages when visited. The normal path has 20 objectives. Three items and sixteen document slots fit the shared journal. Staff papers, vehicle finds, prints, ID and the recorder can be reopened. The [6.58-second recording](../assets/audio/investigation/road_echo.wav) reuses the caller’s words amid rain and impact noise. Its display uses a PCM waveform and transcript. Reopen it in Documents to replay. Both longer clips load on demand and release on close or disconnect. The existing pause and encounter input rules remain in force.
* **Assets.** Original game writing, procedural props, local DSP, a Godot-rendered key preview and a synthetic male catalog voice. The creator approved the performance. See [asset provenance and private-use limits](ASSET_LICENSES.md). No additional spend. The review film uses an edited mix of the game tracks over actual scripted gameplay captures.


## Performance on Iris Xe

Godot 4.8 Stable 6b1d9928d, Windows, Mobile / Direct3D 12, 1280 × 720, existing VSync. Graphical runs without frame capture. These single samples include desktop scheduling. Small differences do not establish a speedup.

| Matched camera sweep | A checkpoint | B candidate |
| --- | ---: | ---: |
| 2,080 measured frames, FPS | 59.83 | 60.04 |
| Load and setup, ms | 1,648.8 | 1,884.0 |
| Rebuild after release, ms | 1,080.6 | 1,061.3 |
| Static / rendering memory snapshot, MiB | 189.4 / 698.5 | 190.9 / 691.8 |
| First J, worst of 20 frames, ms | 17.35 | 16.92 |
| Second J, worst of 20 frames, ms | 17.49 | 17.04 |
| Longest frame across sweeps, ms | 24.99 | 21.41 |
| Road median draws / primitives | 187 / 170,757 | 225 / 172,593 |
| Wreck median draws / primitives | 67 / 133,261 | 91 / 133,859 |

The same powered views cover shop, journal, stock, staff, service wall, cabinet, rainy forecourt, parking, road, wreck and beam. Each moving view uses 25 settling frames and 180 samples except the 420-frame highway. The [record](../reviews/northline_progression/verification.txt) includes each view’s p95, p99, maximum and median viewport CPU/GPU times. B adds visible props and draw calls at the wreck and costs about 235 ms more on initial setup. Memory is a post-start snapshot before evidence playback, not a peak.

| Scripted shift | FPS | p95 ms | p99 ms | Max ms | Median render CPU / GPU ms |
| --- | ---: | ---: | ---: | ---: | ---: |
| Historical A | 59.99 | 17.10 | 18.27 | 35.31 | — / 10.45 |
| Closure A, 5,481 frames | 60.03 | 17.23 | 17.57 | 37.44 | 1.01 / 7.24 |
| B, 8,395 frames | 59.99 | 17.06 | 17.76 | 33.77 | 1.00 / 8.52 |

The story routes have different lengths and content. A’s closure run overlapped a headless retest. Use the controlled sweeps for comparisons. B ran for 139.93 s. The separate per-task timer observed up to 31.62 ms while listening, 27.79 ms on the initial outage objective, 33.82 ms during the hunt, 19.24 ms viewing records, 26.85 ms in J and 18.15 ms on restoration. Voice bus peak was −6.59 dB. Timer callbacks differ slightly. These windows include all work in each state and do not isolate decoding. Averages reach target with occasional missed refreshes. Recheck transition spikes on the creator’s desktop before approval.

## Verification and reproduction

* **B only.** The normal graphical route passed 356 checks. The separate capture run passed 408 including saved images. The 73-check variant covers early pickup, duplicate prevention, bypassing optional clues and the probe, hang-up, silent fallback and fresh scene state. It stages selected tasks for re-entry, including the live call. Normal play exercises the actual sequence, wrong combination, cut and recovery, reads, door operations and visitor finish. Each of three B UI sizes passed 52 checks including replay, controls and journal focus. Glyph coverage checked 263 characters.
* **Compatibility.** Expanded A route 87 and shift 139. Original station 167, narrative 142, maintenance 78, journal 182, audio 84, encounter suite 71, V1 62, V2 68, original UI 48 per size. Clean runtime reconstruction passed import, controller parse and startup for F5, B, earlier stations, test room, asset showcase and V2 review. Both development scenes also launched directly in graphical Godot. No Windows export was tested.
* **Limits.** Automated checks simulate focus, input, walking segments and first-hit interactions from staged positions. They do not measure blind navigation or human reaction. Accelerated development runs exposed Jolt pressure and shutdown warnings. Normal-speed repeats and the final clean graphical run were clear. Earlier failed development runs are excluded from pass counts. The review gallery comes from separate fixed-rate capture, never from the timed runs.

From the repository root in PowerShell, run each separately.

```powershell
$godot = 'D:\Softwares\godot\Godot_v4.8-stable_win64_console.exe'
& $godot --headless --path . --import
& $godot --headless --path . --script res://scripts/player/player_controller.gd --check-only
& $godot --headless --path . --quit-after 120
& $godot --path . --script res://tools/expanded_benchmark.gd
& $godot --path . --script res://tools/expanded_benchmark.gd -- progression
& $godot --path . --script res://tools/progression_review.gd -- measure
& $godot --headless --path . --audio-driver WASAPI --max-fps 120 --script res://tools/progression_review.gd -- edges
foreach ($size in '960x540','1280x720','1920x1080') {
    & $godot --path . --resolution $size --fixed-fps 60 --script res://tools/progression_ui.gd
}
```

## Remaining work and decision

A retains repeated merchandise, angular vehicles, simple vegetation, approximate wet reflections and incomplete editor previews for runtime geometry. Vehicle searches use simplified panels and fixed interaction shapes. The wallet photo is described in text. The dashcam is a short audio record with a transcript. No full cinematic or simulated traffic. Progress lasts for this scene instance. The creator accepted the call and the playtest performance.

The original report and inventory document B at review time. The local gallery retains the full capture set. The checkpoint includes representative stills and verification evidence.
