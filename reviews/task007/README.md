# The Last Shift · Task 007

**Creator review partially complete.** The creator passed 13 of 14 checks at a reported 60 FPS with no observations. The final error and graphics check remains open. See [Progress](../../docs/PROGRESS.md) for the independent follow-up. Task 006 is saved locally as `febda24`.

![Three retail runs and drinks cooler](aisles.png)

## Furnishing

Eight double-sided bays leave four passages 1.17–1.33 m wide. The shorter east run preserves the storefront view. A five-door drinks bank occupies the west wall. The till and phone have stable scene roots. The counter holds receipts, a pencil and shift instructions. Two cartons moved from the floor onto storage shelves. The electrical cabinet, switches, doors, player, flashlight and nighttime lighting remain in service. Two inward-facing dispensers use the existing pads and bollards.

| Asset and creator | Original bytes | Runtime triangles / materials | Maps |
| --- | ---: | ---: | --- |
| [Cash Register 01](https://polyhaven.com/a/CashRegister_01) · Joe Seabuhr | 2,362,607 | 9,927 / 2 | 2K |
| [Long Life Food](https://polyhaven.com/a/long_life_food) · Mia Pecina Zorko | 2,031,907 | 1,216 / 1 | 1K |
| [Gondola shelf](https://kernelcad.com/catalog/retail-store/gondola-shelf/) · kernelCAD | 357,512 | 720 / 1 | Vertex colors |
| [Glass Door Fridge Row](https://tevy.dev/models/glass-door-fridge-row) · tevy | 593,900 | 26,748 / 3 | 1216 × 736 color, 608 × 368 data |
| [Office Desk Phone](https://mint.gg/free-3d-models/office-desk-phone) · Mint | 1,344,776 | 19,174 / 1 | 2K |
| [Modern Fuel Pump](https://mint.gg/free-3d-models/modern-fuel-pump) · Mint | 1,469,728 | 19,486 / 1 | 2K |

**$0, all CC0.** The last four replace blocked Innerscene downloads. Innerscene returned warning files that failed checksum verification. No Innerscene files were used. [Provenance and licenses](../../docs/ASSET_LICENSES.md) · [Dimensions and conversion details](../../docs/ASSET_PIPELINE.md)

## Verification and limits

- Clean import, ten script checks and 120-frame launches of all three levels passed. Headless checks totaled **290** with simulated capture and focus. A separate 50-check graphical suite verified placement, including all eight bays. These totals overlap.
- The available showcase script ran all 19 expected assertions. The prior report listed 20. No missing branch was found and the older count could not be reproduced. [Investigation](../../docs/BUGS.md)
- The final 1280 × 720 uncapped Iris Xe run averaged **81.03–212.66 FPS**. Checkout changed from the historical 100.29 FPS / 7.54 ms median GPU to 84.81 FPS / 9.65 ms. The longest final frame was 15.50 ms. Other runs varied significantly. [Ten views and routes, percentiles and baseline rerun](../../docs/PERFORMANCE.md)
- The four package types repeat across 1,017 items in 29 batches. Merchandise appears when the scene runs. The dispenser has a service face toward the center lane and display panels on both sides. The phone keypad, pump hardware and printed notices are simplified. All new equipment is static.

## Creator checklist

1. Check the register, phone and entrance sightline at spawn. Leave by the rear counter gap. Walk and Shift-sprint through each passage.
2. Inspect prices, can edges, cooler glass, cartons and pump alignment. Use E on the doors and rear switches. Use F in the dark utility room.
3. Walk outside and sprint back. Check collision, comfort and sustained 720p frame pacing. Open the [test room](../../scenes/levels/test_room.tscn) or [showcase](../../scenes/levels/asset_showcase.tscn) with F6.

[Progress and outstanding review](../../docs/PROGRESS.md) · [Next milestone](../../docs/ROADMAP.md)

## Player-camera captures

| Checkout view | Workstation |
| --- | --- |
| ![Checkout](checkout.png) | ![Register and receipts](counter.png) |
| ![Telephone and clipboard](phone.png) | ![Stock close-up](stock.png) |
| ![Cooler](cooler.png) | ![Entrance sightline](rear.png) |
| ![Storage](storage.png) | ![Utility](utility.png) |
| ![Flashlight](flashlight.png) | ![Pump](pump.png) |

![Forecourt looking toward the shop](exterior.png)
