# The Last Shift · Task 008

**Night lighting, rain and flashlight optics** · Godot 4.8 Stable on Windows, Mobile / Direct3D 12, Jolt and Intel Iris Xe. F5 starts at the furnished checkout. No new dependencies, purchases, Blender work, gameplay events or audio.

![Rain over NORTHLINE](exterior.png)

## Review boundary

The creator passed **13 of 14** Task 007 checks, reported **60 FPS** and supplied no observations. “No new errors or graphical glitches occur” remains unchecked. Before the visual work, a graphical launch, 13 fresh views and 144 graphical checks including all doors, both switches, targeting and aisle traversal found no reproducible defect or logged warning. The storefront and cooler remained transparent. Local checkpoint **`cff05ca`** above `febda24` includes the furnished working state, its existing E/F serialization and the review record. Creator confirmation remains open. The creator approved the Task 008 visuals. Nothing was pushed.

## Matched views

| Task 007 | Task 008 |
| --- | --- |
| ![Dry forecourt](../task007/exterior.png) | ![Rainy forecourt](exterior.png) |
| ![Old checkout](../task007/checkout.png) | ![Checkout](checkout.png) |
| ![Old aisles](../task007/aisles.png) | ![Fluorescent aisles](aisles.png) |
| ![Old storage](../task007/storage.png) | ![Stockroom](storage.png) |
| ![Old flashlight](../task007/flashlight.png) | ![Projected beam](flashlight.png) |

## Lighting and controls

A warm pool picks out the register and [phone](phone.png). Cooler fluorescent tubes light the merchandise with unequal outputs. Short diffuse fills soften the ends of the runs. A local spill lights the cooler aisle. The tile retains its dry finish with contact shading under fixed furniture. The back rooms have reduced bounce and independent lights. Four panels illuminate the pump lane, with a dim return on the soffit. The exterior lettering and strips stay legible without making all red paint glow.

The environment uses filmic tone mapping, 0.96 exposure, 0.9 saturation, 0.016 ambient energy and 0.27 glow intensity. Depth fog begins at 11.5 m and reaches full strength at 43 m. It softens the roadside and leaves nearby interiors clear. Shadows come from EastFront, the storage spot and the flashlight. Direct lighting remains dynamic for outages. No LightmapGI, SSR, SSAO, volumetric fog or other Forward+ effects.

Use the [station API](../../docs/ARCHITECTURE.md) after ready, for example `station.set_power(&"checkout", false)`. Groups are `main_shop`, `checkout`, `storage`, `utility`, `canopy` and `signage`. The last group includes the porch. Rear groups use the physical switches’ existing API. Fixtures and exterior highlights follow the circuits. No event scheduler runs.

| Station Inspector | Default | Effect |
| --- | --- | --- |
| Rain child · Enabled / Amount | On / 0.8 | Changes visible instances. Zero hides all zones. |
| Reflection Strength | 0.72 | Zero skips the fixture reflection calculation. Ordinary PBR highlights remain. |
| Fixture Shadows | On | Toggles the two fixed shadow maps. Flashlight shadows stay enabled. |
| Glow / Distance Fog | On / On | Independent environment switches. |

## Rain, asphalt and reflections

![Wet surface](reflection.png)

Four deterministic MultiMeshes draw **6,646** visible quads at the default setting. A vertex shader varies phase, fall speed (7.3–11.2 m/s), length (11.5–30.5 cm), drift and brightness. Narrow additive streaks depth-test against geometry, fade near the camera and beyond 9–23 m, and receive approximate porch and canopy glints. No CPU per-drop updates, full-screen overlay or particle collisions.

The front zone starts at Z 5.34 m beyond the fascia. The rear zone begins at 16.61 m. Side strips stop outside X ±6.82 m. Bounds include drift around the 8 m fall and exclude the entire canopy footprint (X ±6.8, Z 10.46–16.54). Fixed zones cover the playable exterior. No simulated roof runoff, moving puddles or splashes.

The forecourt material reuses all three Asphalt001 maps. A low-frequency mask and the canopy footprint control darkening, roughness and how much the normal flattens in pooled water. Metallic stays zero. A trial box-projected, one-time exterior probe gave little visible benefit in the lane. The final shader intersects the reflected view direction with the four panel positions, canopy rim and fascia. Grain and ripples break up those highlights. Power changes take effect immediately. This approximation omits moving objects, lettering detail and occlusion by the pumps. Moving the fixtures requires updating the shader coordinates.

| Through the shop window | Pump lane |
| --- | --- |
| ![Rain through glass](windows.png) | ![Station from the lane](station.png) |
| ![Drinks glass](cooler.png) | ![Pump](pump.png) |
| ![Counter](counter.png) | ![Stock](stock.png) |
| ![Rear sightline](rear.png) | ![Phone and clipboard](phone.png) |

## Flashlight

One shadowed SpotLight3D retains its 14 m range, camera transform, F input gate and `set_power(on)`. A 256² radial grayscale projector gives a bright center, soft shoulder and slight edge variation. Inspector settings are 35° half-angle, energy 4.5, range attenuation 1.03 and angular attenuation 0.68. The same scene is used in all three levels.

| Utility light on | Utility off |
| --- | --- |
| ![Utility lit](utility.png) | ![Off](dark.png) |
| ![Beam from same position](beam.png) | ![Textures in storage](texture.png) |

## Performance

A real 1280 × 720 window, scale 1.0, VSync disabled (mode 0), Intel Iris Xe and Godot `4.8.stable.official.6b1d9928d`. Post-draw wall intervals and viewport render times. Each short view warmed for 65 physics ticks and ran five seconds. Walk used 70 ticks for the door. Sprint ran 4.8 seconds. Both routes crossed the entrance. GPU values are medians in ms.

| View | 007 reported FPS / GPU | 007 fresh FPS / GPU | 008 FPS / GPU | 008 frame p95 / p99 / max ms | Peak draws |
| --- | ---: | ---: | ---: | ---: | ---: |
| Checkout | 84.81 / 9.65 | 209.00 / 3.19 | 87.38 / 9.74 | 12.84 / 13.44 / 13.69 | 293 |
| Aisles | 88.40 / 9.46 | 218.35 / 3.10 | 109.63 / 8.27 | 10.94 / 11.28 / 11.49 | 273 |
| Merchandise | 81.03 / 10.77 | 203.16 / 3.63 | 121.87 / 6.57 | 9.26 / 9.57 / 9.99 | 235 |
| Cooler | 120.39 / 6.56 | 264.68 / 2.51 | 151.35 / 5.11 | 7.65 / 7.92 / 8.31 | 134 |
| Storage | 185.29 / 3.81 | 326.90 / 1.83 | 214.05 / 3.37 | 5.80 / 6.12 / 7.13 | 21 |
| Utility beam | 212.66 / 3.08 | 305.75 / 1.96 | 198.66 / 3.44 | 6.17 / 6.63 / 8.64 | 18 |
| Forecourt | 152.34 / 4.72 | 206.72 / 3.04 | 163.67 / 3.97 | 8.45 / 9.91 / 10.81 | 409 |
| Windows | 137.38 / 5.40 | 220.35 / 3.19 | 206.54 / 3.22 | 6.44 / 7.39 / 9.23 | 148 |
| Walk | 152.30 / 4.80 | 239.53 / 2.84 | 248.78 / 2.37 | 5.70 / 6.54 / 7.95 | 311 |
| Sprint | 117.99 / 6.75 | 193.50 / 3.86 | 209.79 / 3.33 | 6.59 / 7.65 / 8.60 | 404 |
| Checkout 30 s | — | — | 101.85 / 7.55 | 14.51 / 15.83 / 25.80 | 293 |
| Merchandise 30 s | — | — | 202.08 / 3.55 | 6.29 / 7.18 / 10.57 | 235 |
| Walk 65 s, eight turns | — | — | 231.65 / 2.64 | 6.63 / 7.66 / 11.37 | 469 |

All default p99 values stayed under 16.67 ms. Checkout had the least margin and a 25.80 ms outlier. Clock speeds, power and background load were uncontrolled. The two 007 runs differ substantially. Most 008 stationary views were slower than the fresh baseline, and the long stock run was much faster than the short one. These measurements support the 60 FPS target without establishing a guaranteed minimum or a causal improvement.

### Effect samples

Three seconds per state after 55 warm-up ticks. Pairs use the same view. The deltas are approximate and small differences can be noise.

| View and change | Before → after FPS | Before → after GPU ms | Δ ms |
| --- | ---: | ---: | ---: |
| Forecourt dry → wet, no rain or fixture reflections | 116.33 → 123.64 | 6.82 → 6.31 | −0.51 |
| Add fixture reflections | 123.64 → 124.12 | 6.31 → 6.32 | +0.01 |
| Add rain | 124.12 → 121.84 | 6.32 → 6.45 | +0.13 |
| Stock, remove glow | 95.81 → 99.78 | 8.56 → 8.15 | −0.41 |
| Then remove fixed shadows | 99.78 → 102.13 | 8.15 → 7.98 | −0.17 |
| Dark utility → bare shadowed light | 221.74 → 193.73 | 3.00 → 3.61 | +0.61 |
| Add projector | 193.73 → 174.98 | 3.61 → 4.10 | +0.49 |
| Checkout, restore shop and till circuits | 183.67 → 196.59 | 3.55 → 3.69 | +0.14 |

The circuit pair measures switching the whole interior group and till during the sustained run. It cannot isolate the lighting redesign from Task 007. The dry comparison uses the original triplanar material. No separate probe cost was measured. The bare beam and store-off diagnostics had isolated 27.40 and 27.44 ms maxima.

Rain added four draws (401 → 405) in the angled view. The wet shader uses four base texture reads and two extra ripple reads when reflections are enabled. Windows retain alpha glass. Narrow streaks have no depth writes, shadow passes or full-screen quads. Layer masks separate the four shop spots and five fills from exterior lighting and rear fixtures. The six exterior spots plus flashlight can reach the paving. No light dropout was observed.

Godot reported 375.5–375.9 MiB video memory. A Windows GPU Process Memory sample for the measurement process showed 475.7 MiB shared and zero dedicated. These are different counters and the OS sample is a snapshot. See [commands](../../docs/PERFORMANCE.md) to reproduce.

## Validation and limits

- [x] Imported the project and a fresh cache. All 13 GDScript checks passed. The default launch and all three 120-frame scene starts were clean. The graphical default startup also passed.
- [x] **320 headless checks** passed in the fresh copy. Station 166, movement and camera 70, interaction 30, environment 35, showcase 19. The station suite used a fixed 60 FPS. These checks include F press, echo, focus and capture gates, scripted power and the original player controls.
- [x] **178 graphical traversal checks** and **84 placement and lighting checks** passed. Coverage overlaps. The tests exercised three doors, obstructions, both switches, six circuits, emissive state, optional effects, rain bounds and all eight merchandise bays. Input was synthetic with simulated focus and capture.
- [x] Reviewed all 18 player-camera captures. Two additional stationary window frames changed with rain enabled and were identical with it disabled. With all circuits off, the shop and canopy went dark. No reproducible rain penetration, glass failure or new gameplay rendering error was found.
- [x] Compared projected and bare beams on D3D12 in the station, test room and showcase. An initial temporary comparison logged three atlas errors while clearing the projector. Retaining the texture during the swap resolved them. The corrected run was clean and the restored captures matched the original projected PNGs byte for byte in all three scenes. [Diagnostic details](../../docs/BUGS.md)
- [ ] Detailed creator playtest pending. These results cannot establish physical input reliability, perceived rain motion or comfort. The distant tree silhouettes remain stylized, shadow detail is limited on unlit pump backs and short frame spikes remain possible.

[Project checklist](../../docs/PROGRESS.md) · [Technical configuration](../../docs/ARCHITECTURE.md)

## Files and provenance

- Added [station lighting](../../scripts/props/station_lighting.gd), [rain batches](../../scripts/props/station_rain.gd), [rain](../../assets/materials/station/rain.gdshader) and [wet asphalt](../../assets/materials/station/wet.gdshader) shaders, their UIDs and the [map generator](../../tools/night_maps.gd). Three original PNGs and imports are documented in [Asset licenses](../../docs/ASSET_LICENSES.md). Existing models and licensed texture files are unchanged.
- Updated [gas_station.tscn](../../scenes/levels/gas_station.tscn), shop, storage, utility, storefront and forecourt sections, [flashlight.tscn](../../scenes/player/flashlight.tscn), tile, red, petrol, tube and warm materials, and the [review harness](../../tools/station_review.gd). Preserved the player scripts, input, project settings, collision shapes and 1,017 products in 29 batches.
- Added the 18 captures here. Updated README, changelog, progress, roadmap, bugs, architecture, decisions, game and art direction, asset pipeline, license and performance notes.

## Creator playtest

1. **F5** at 1280 × 720. Check the telephone, till, labels and glass. Walk the aisles and watch rain through the windows.
2. Use **E** on both rear doors and switches. Check each diffuser. Tap and hold **F**, release, then tap again. Inspect close textures, the cabinet, shelf shadows and the door seam. Check focus loss and recapture.
3. Walk under the canopy, circle a pump and look back at the shop. Watch for rain crossing cover, distracting glints or stalls. Sprint back. Record frame pacing, comfort and any graphics errors in [Progress](../../docs/PROGRESS.md). Use **F6** for either development scene.
