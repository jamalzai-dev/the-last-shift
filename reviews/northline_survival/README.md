# NORTHLINE / Survival playtest

**Spoilers for the end of the shift.** For a blind run open [the candidate](../../scenes/levels/northline_survival_review.tscn) in Godot 4.8 Stable and press F6. F5 now launches approved D. Additional media are local only. The [production report](../../docs/HIDING_AND_SURVIVAL.md) includes play instructions, limitations, timing measurements and test commands.

[Route map](routes.svg) · [Test record](verification.txt) · [File list](files.txt)

## Footage

All five videos are Godot Movie Maker recordings of the running scene at 1280 × 720 and 30 fps, encoded locally as H.264 with AAC. Scripted inputs and camera turns make the cases reproducible. These are private review files. The first follows the ordinary objectives using test standpoints at props. The shorter cases stage their starting conditions. They include quiet periods so the search timing is audible. The in-game mix was preserved. The clips measure below the encoder preset's online loudness target. No normalization or score was added.

| Play | What to watch for |
| --- | --- |
| Shift through the letter · 2:07 (letter.mp4) | Duties, call, outage, investigation and repair. The final seconds show the physical handoff. |
| Through the doors · 0:36 (final_chase.mp4) | The Visitor comes through the main entrance. Sprint around the corner, then crouch beside the hatchback. No locker used. |
| Unseen entry · 0:33 (hide.mp4) | Sprint from checkout into Staff, close the shutter, listen to the search and leave after withdrawal. |
| Capture and retry · 0:45 (final_retry.mp4) | Stay near the vent, retry from the failure screen and get away through Staff. The full story test separately verifies the restored inventory. |
| Witnessed entry · 0:07 (seen.mp4) | Contrast the stockroom cabinet inspection with the unseen staff entry. This short diagnostic ends at discovery. |

## Gameplay frames

| Sequence | Captured frames |
| --- | --- |
| Restored shop and warning | Restored shop (restored_shop.png) · Initial view with the aisle blocking sight (manifest.png) · Emergence (stalk.png) · [Arrival](arrival.png) |
| Food Mart and stockroom | [Indoor pursuit](indoor.png) · Receiving doors (stock_door.png) · [Between racks](stock_chase.png) |
| Exterior | Front doors (door.png) · [Outside](outside.png) · Flashlight in rain (rain.png) · Evasion (lot_escape.png) |
| Crouching | Checkout cover (checkout.png) · Vehicle cover (outdoor_cover.png) |
| Enclosed cover | [Staff locker](locker.png) · Staff view (inside_Locker.png) · Receiving cabinet (cabinet.png) · Cabinet view (inside_Cabinet.png) |
| Search | [Nearby steps](search.png) · [Inspection](inspect.png) · Footsteps fade (escape.png) |
| Recovery and options | Capture (capture.png) · [Failure screen](failure.png) · [Checkpoint retry](retry.png) · [Comfort](comfort.png) |

![Visitor emerging by the staff door](arrival.png)

![Search through the staff locker](search.png)

![Comfort settings](comfort.png)

## Reading the map

The pale floor follows the sampled clearance grid. Furniture and cars are schematic. Amber leads through Staff to the one-way exit, turquoise crosses into receiving, and ivory marks the public exit and parking route. Points 1 and 2 accept E. Points 3–8 require ordinary sight-breaking cover. The drawing covers the encounter area, excluding the distant highway and crash bank.

![Eight cover locations and three route choices](routes.svg)
