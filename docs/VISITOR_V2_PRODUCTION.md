# Visitor V2 · Private character development

The image filenames in the historical review tables refer to local galleries in `reviews/visitor_v2_correction/` and `reviews/visitor_v2_production/`. The [checkpoint inventory](VISITOR_V2_CHECKPOINT.tsv) lists their paths. See [final gameplay captures](VISITOR_V2_CLOSURE.md#automated-verification) for the approved build.

## R4 / V2.3 · Phase A artistic review

**PASS for candidate use.** The Game Director accepted the Phase A appearance and authorized private rigging and integration. The original corrected study stays separate. See [Phases B and C](VISITOR_V2_RUNTIME.md) for the rig, animation checks, journal profiling, NORTHLINE review and final creator playtest gate. The creator accepted all 20 manual checks at [V2.4 closure](VISITOR_V2_CLOSURE.md). No further character reconstruction is required.

[Corrected Blender file](../asset_sources/visitor_v2/working/visitor_v2_corrected.blend) · Neutral comparison (`comparison_neutral.png`) · Face comparison (`comparison_face.png`) · Signature pose (`signature_three_quarter.png`)

### Review instructions

Open the corrected file in Blender 5.3.1. The A-pose is the independent rest mesh. Use Material Preview. Reveal **V2 | temporary fit rig** in the Outliner, select it and switch Armature Data Properties from **Rest Position** to **Pose Position**. Leave **Preserve Volume** off. Switch back for rest. The 39-bone test rig is inherited from V2.2. There are no animation actions.

All three-panel comparisons read left to right as normalized TRELLIS, V2.2 and V2.3. Each panel was rendered independently at the same camera position, orthographic scale and studio light settings. The original GLB has no skin. Its shoulder panel uses estimated weights solely for a visual comparison. The neutral comparison retains the original material, including its inappropriate metallic response.

| Review | Evidence |
| --- | --- |
| Clothing and proportions | Front (`neutral_front.png`) · Side (`neutral_side.png`) · Back (`neutral_back.png`) · Three-quarter (`neutral_three_quarter.png`) |
| Head | Face (`face.png`) · Clay (`face_clay.png`) · Hair (`hair.png`) · Simulated flashlight (`flashlight.png`) |
| Extremities | Hand (`hand.png`) · Feet (`feet.png`) |
| Shoulder loading | Topology (`shoulder_topology.png`) · V2.2 Preserve Volume versus corrected linear (`comparison_shoulders.png`) · All linear (`comparison_linear.png`) |
| Intermediate motion | 25% (`motion_5.png`) · 50% (`motion_10.png`) · 75% (`motion_15.png`) |
| Signature | Front (`signature_front.png`) · Side (`signature_side.png`) · Three-quarter (`signature_three_quarter.png`) |
| Material | Full body (`material.png`) · UVs (`uv.png`) · Base color, normal, ORM and UV sheet (`maps.png`) |

### Changes and measurements

- Preserved the V2.2 body topology, indexed contour provenance and original loop UVs. Narrowed the ribcage, reshaped sleeve sections and raised the underarm. Shifted some proximal arm influence toward the clavicle and redistributed the back of the neck onto the head. Reduced the test arm's lateral offset from 82 to 26 mm per side and extra forward head translation from 61 to 19 mm. Kept the original rest joint hierarchy.
- Retracted the ear bulge, modeled smaller folds, defined the brow and malar ridge, hollowed the cheeks, recessed the ocular surface behind irregular lids and offset the jaw. Reshaped the mouth outline and retained the cavity. The teeth and nails are shaded details. Added 52 closed tapered hair clumps to the existing scalp and fringe. No transparent cards or simulation.
- Adjusted the collar roll, sleeve folds and cut edges, knee relief, charcoal jacket, denim, wetness and nail beds. The turnaround and store target guided the pose and contrast. Retained TRELLIS-derived color from V2.2 and selectively projected the creator's concept portrait and neutral sheet. Recalculated ambient occlusion and revised roughness and tangent relief. No lost high-resolution anatomy was recovered.
- One material and three packed 2048² RGB maps, [sRGB color](../asset_sources/visitor_v2/textures/v23/v23_color.png), [linear tangent normal](../asset_sources/visitor_v2/textures/v23/v23_normal.png) and [linear ORM](../asset_sources/visitor_v2/textures/v23/v23_orm.png). Metallic is zero. Each embedded map matched its external file on reopen.

| Measurement | V2.2 saved study | V2.3 saved study |
| --- | ---: | ---: |
| Skinning | Preserve Volume | Linear blend |
| Vertices / evaluated triangles | 7,798 / 15,512 | 9,046 / 17,800 |
| Neutral floor to crown | 2.127 m | 2.138 m including hair |
| Signature head height | 1.729 m | 1.740 m including hair, 1.727 m excluding added locks |
| Signature highest hand point including wrist | 1.961 m | 1.944 m |
| Signature silhouette width | 1.362 m | 1.246 m |
| Widest sampled intermediate pose | 2.194 m | 2.144 m at 45% |
| Non-manifold vertices / edges | 0 / 0 | 0 / 0 |
| UV triangle overlaps / collapsed UV triangles | 0 / 0 | 0 / 0 |
| Summed UV area | 55.98% | 57.69% |

**Shoulder and throat audit.** The [sweep log](../reviews/visitor_v2_correction/deformation.txt) tracks the same triangles selected from the V2.2 rest cage. Each row gives skinning method, sample index out of 20, shoulder, elbow, throat and chest area ratios, body and original fringe contact counts, width, original scalp height, hand-region height, overall height and any example contact IDs. Added clumps are measured separately on reopen. These are surface-area ratios. They do not measure volume.

| Fixed V2.2 triangle selection at full load | Shoulder change | Throat change | Body intersection pairs |
| --- | ---: | ---: | ---: |
| V2.2 Preserve Volume | +71.1% | +49.9% | 0 |
| V2.2 linear | +33.3% | +47.9% | 0 |
| V2.3 Preserve Volume, diagnostic only | +48.1% | +23.9% | 2 |
| V2.3 linear, delivered | **+18.8%** | **+22.7%** | **0** |

As an independent check, [reselecting the V2.2 spatial windows on the new cage](../reviews/visitor_v2_correction/validation.txt) includes more sleeve triangles after narrowing. The 486 shoulder triangles within absolute X < 0.328 m and Z > 1.475 m grow **28.0%**. The throat grows 20.2%. Local shoulder triangle area ratios range from 0.35 at the fifth percentile to 4.88 at the 95th. Aggregate improvement coexists with localized compression and stretching. The linear elbow patch still loses 17.8% of area.

The linear sweep detected zero non-adjacent body triangle crossings at all 21 samples. Preserve Volume caused cuff crossings at samples 17–20. Keep it disabled. The complete reopened mesh has 73 closed components with consistent winding. There are 728 body-to-hair and 166 hair-to-hair triangle contacts at both endpoints. These include embedded roots and interleaved locks. The character is not intersection-free. The checks are discrete and do not guarantee continuous clearance.

### Director decision and remaining work

The arms now read separately from the shoulders and the head is less stretched. The face still needs hand sculpting around the ear rims, lids, jaw-to-neck transition and dental ridge for close cinematics. The opaque hair silhouette is broken up, but clumps show angular bends and regular spacing in profile. A manual pass should vary the clumps, resolve strand crossings, refine the sleeve attachment and inspect the pinched elbow. Tighten the knee openings and the painted seam and nail detail. These are visual limitations of the automated study. These observations remain useful for the in-game review.

The original TRELLIS GLB and read-only archive retain SHA-256 `1132b9d9be5154dbd43deffec3e79258d798a535f618896dc7854b916455564c`. The prior Blender file remains `d22f608b048d9f62f95c0e5277fe037f55a0d3f2e20ecf404e4a503a793f64c3`. [Output permissions remain unverified](ASSET_LICENSES.md#r4--v22--visitor-v2-private-development). All references, derivatives and reviews are private. Cost $0.

The [correction tools](../tools/blender/visitor_v23/) reuse named V2.2 helper functions. Run in a fresh external folder. The build writes the blend, maps and diagnostic images there. For packaging, the blend belongs under working and its external maps under textures/v23. The second command verifies the already packaged copy. Blender warns that material node initialization will change in a later version.

```powershell
$blender = 'C:\Program Files\Blender Foundation\Blender 5.3\blender.exe'
$study = Join-Path $env:TEMP ('Visitor23-' + [guid]::NewGuid())
& $blender -b --factory-startup -t 6 --python-exit-code 1 -P tools/blender/visitor_v23/correct.py -- $study compare art both sweep hair paint render
& $blender -b --factory-startup --python-exit-code 1 asset_sources/visitor_v2/working/visitor_v2_corrected.blend -P tools/blender/visitor_v23/check.py
```

---

# R4 / V2.2 · Visitor V2 character study

**CONDITIONAL GO · private review only.** The reconstructed mesh holds the asymmetric pose with separate fingers and a forward-projecting head. The jacket stretches over the shoulders, the neck lengthens under load and the hair still reads as a solid cap from some angles. Correct those areas before production rigging. Creator approval is pending.

[Open the refined Blender study](../asset_sources/visitor_v2/working/visitor_v2_refined.blend) · Compare with the source (`comparison.png`) · Inspect the signature pose (`signature_three_quarter.png`)

## How to inspect

1. Open the refined file in Blender 5.3.1. The character starts in the neutral A-pose at floor level, facing −Y with +Z up. Use Material Preview for the surface maps. Select the mesh and enter Edit Mode to see the actual quad flow. Rendered wireframes also show triangulation.
2. In the Outliner reveal **V2 | temporary fit rig**. Select it and switch Armature Data Properties from **Rest Position** to **Pose Position**. The saved test pose has both arms raised, a twisted trunk, a lowered head and bent fingers. Switch back for neutral. There are no animation keys.
3. Compare the sleeve and elbow with Preserve Volume enabled and disabled on the Armature modifier. Inspect the side view and the shirt opening under direct light. The earlier feasibility file (local only, `asset_sources/visitor_v2/working/feasibility.blend`) contains overlapping test sections. Hide one mesh at a time to inspect the other.

## Inputs and preservation

- The creator approved [V2.1 inspection](VISITOR_V2_ASSET_INSPECTION.md). Tasks 001–012 remain approved. The Task 013 playtest remains separate.
- The supplied [raw GLB](../asset_sources/visitor_v2/raw/visitor_v2_raw.glb) and read-only archive (local only, `asset_sources/visitor_v2/archive/1132b9d9.glb`) are 3,891,896 bytes each. SHA-256 `1132b9d9be5154dbd43deffec3e79258d798a535f618896dc7854b916455564c`. The archive's filesystem read-only flag protects against accidental writes. The recorded digest allows independent verification.
- The pre-existing second copy, extracted PNG and two import records are under `assets/visitor_v2/raw/`. The import metadata still references the previous path. These files were left in place. Resolve this duplication separately before any export. The development files are under the existing `asset_sources/.gdignore` and reviews under `reviews/.gdignore`.
- The [turnaround](../asset_sources/visitor_v2/references/01_original_turnaround.png) guided the opposing elbows, hand silhouettes and uneven stance. The [store target](../asset_sources/visitor_v2/references/02_original_ingame_target.png) guided the dark sockets and direct close view. The [concept sheet](../asset_sources/visitor_v2/references/03_visitor_v2_concept_sheet.png) informed the wet materials and torn trouser leg. The [neutral study](../asset_sources/visitor_v2/references/04_visitor_v2_neutral_a_pose.png) guided rest landmarks and contributed projected color.
- [Licensing](ASSET_LICENSES.md#r4--v22--visitor-v2-private-development) remains unresolved for distribution. The reported TRELLIS model has an MIT license. The Space, revision, generation terms and input rights have yet to be verified. No commercial clearance assumed. Cost $0.

## A · Deformation gate

Used the normalized original and a separate reconstructed upper body, both cropped at the neck, waist and wrists to isolate the load. Adjusted clavicle lift, the sleeve socket and elbow weight transition after the first trials showed pinching. The matched images show the original on the left and reconstruction on the right. Both use a common temporary armature and neutral light. The original uses estimated position weights. The rebuild uses ring-specific weights, so the comparison evaluates the mesh and binding together.

| Gate test | Original intersecting pairs | Rebuilt pairs |
| --- | ---: | ---: |
| Rest (`gate_0.png`) | 0 | 0 |
| Moderate (`gate_1.png`) | 0 | 0 |
| High (`gate_2.png`) | 1 | 0 |
| Extreme raised back (`gate_3.png`) | 5 | 0 |
| Hunch and twist (`gate_4.png`) | 6 | 0 |

**Passed for continued reconstruction.** Blender BVH tests exclude shared vertices and coincident seam positions. The new shoulder held its outline without pulling a notch through the chest. This test did not establish production-quality skinning. The complete pose subsequently increased the hunch from 58° to 67° and changed the arm angles, head offset and stance.

## B–D · Mesh, head and clothes

The working model uses a new connected body cage with proportions fitted to the supplied model and references. The original surface supplies color through nearest-triangle projection. This is a replacement topology built around anatomical sections. The original triangle soup was never decimated or voxel-remeshed. Each digit was reconstructed from a shared web, with separate rings for the knuckles and tips. The original vertex contacts near the ear and toe are absent.

| Metric | V2.1 raw | V2.2 working mesh |
| --- | ---: | ---: |
| Indexed vertices | 9,003 including UV splits | 7,798 before export splitting |
| Edges | 20,810 | 15,758 |
| Faces | 12,084 | 8,002 |
| Evaluated triangles | 12,084 | 15,512 |
| Non-manifold vertex contacts by position | 2 | 0 |
| Open physical edges | 0 | 0 |
| Neutral height | 1.00044 m | 2.127 m |
| Materials / texture maps | 1 / 1 | 1 / 3 |
| UV area occupied | 58.67% | 55.98% |

- The 24-point sleeve socket joins the upper torso to each arm. Graduated elbow, wrist and neck loops distribute the load. The hip bridge separates the leg flow, with paired knee rings and individual toes. The bare lower leg is narrower than the covered leg.
- The exposed face has a shaped brow, asymmetric cheek and nose relief, recessed orbital loops and a closed, recessed mouth cavity with a textured dental ridge. The sockets use reflected light only. Hair uses an irregular dark scalp with 20 tapered locks. The roots intentionally pass into the scalp.
- Folds, a raised jacket facing and collar, a belt, a damaged sleeve edge, worn denim and muddy exposed knees carry the clothing design. The jacket and body remain a shared skin. Fine wear is primarily in the maps. No cloth simulation, loose glass or emissive eyes.

## E · UVs and material

One angle-based unwrap with explicit cuts at the collar, face, sockets, mouth, wrists, palms, toes and sleeve openings. The face received 1.85× linear weighting before packing. The atlas trades some coverage for separation. Tested the final UV triangles for interior overlap with a grid and separating-axis test. Zero overlapping pairs or collapsed UVs detected. Local stretch ratios are 1.045 median, 1.287 at the 95th percentile and 4.112 maximum. The worst local distortion warrants inspection before a close cinematic shot.

| 2048 × 2048 RGB8 PNG | Handling |
| --- | --- |
| [Base color](../asset_sources/visitor_v2/textures/visitor_color.png) | sRGB. Barycentric transfer from TRELLIS, front-facing detail from the neutral study, color balancing, reduced shading contrast, seam and weathering work. Some original lighting remains. |
| [Normal](../asset_sources/visitor_v2/textures/visitor_normal.png) | Non-Color, tangent space, +Y. Estimated from authored surface height, grain, textile weave, rib folds and color detail. It contains no recovered high-resolution anatomy. |
| [ORM](../asset_sources/visitor_v2/textures/visitor_orm.png) | Non-Color. Red stores interpolated ambient occlusion from 40 hemisphere rays per vertex over 0.175 m. Green stores roughness. Blue is zero throughout. The preview shader multiplies partial AO into the color. |

Roughness starts around 0.50 for skin, 0.395 for hair, 0.53 for jacket and 0.74 for denim. Moisture variation, dirt and grain vary the result spatially. The eye centers have lower roughness. Seven passes extend chart colors into their gutters to reduce filtering artifacts. Review both left (`material_left.png`) and right (`material_right.png`) key positions under identical framing.

## F · Motion and review

Reopened the [packaged file](../asset_sources/visitor_v2/working/visitor_v2_refined.blend) in a fresh background process. The [validation log](../reviews/visitor_v2_production/validation.txt) records 7,510 quads and 492 triangles before evaluation. All 21 closed components have positive signed volume and consistent edge winding. The 39 test bones use at most four influences per vertex. The three packed PNGs match their external files byte for byte. The metallic channel is zero.

| Measurement | Rest | Signature with Preserve Volume |
| --- | ---: | ---: |
| Head crown above floor | 2.127 m | 1.729 m |
| Highest point of the whole character | 2.127 m | 1.961 m |
| Maximum shoulder-to-distal-finger distance, either arm | 0.884 m | 0.489 m |
| Highest distal finger vertex | 1.077 m | 1.861 m |
| Minimum distance between sampled vertices on different distal digits | 21.0 mm | 11.6 mm |

The reach is a straight-line distance from the upper-arm pivot. The curled wrist is higher than the distal fingers. The vertex-distance measurement is a clearance indicator. The triangle test below separately checks for crossings.

The packed mesh has 111 UV charts and 1,545 seam pairs. Bilinear RGB differences at paired seam midpoints had medians of 3.22, 2.89 and 2.66 on a 0–255 scale at 2048, 1024 and 512 respectively. The 95th percentiles remained near 39–41. These box-filtered tests include deliberate material boundaries. Some color discontinuities remain visible and runtime compression could expose more.

[The 42-sample record](../reviews/visitor_v2_production/deformation.txt) contains two sweeps of 21 evenly spaced configurations, including the endpoints. True indicates Blender Preserve Volume, false indicates linear blending. Each row lists the step, hair-root contacts, other triangle contacts and their regions, then the shoulder, elbow, throat, chest and finger surface-area ratios to rest and the overall width in metres.

- No non-adjacent body intersections detected in either sweep. The 156 intersecting triangle pairs in every sample are intentional lock roots crossing into the scalp. Static samples do not rule out contact between them. Fingers clear one another in these checks.
- The neutral span is 1.409 m. The largest measured span during the volume-preserving test was **2.194 m** at 45% travel. The final span is 1.362 m. An eventual station placement must allow for the sweep.
- At the extreme, the sampled shoulder area increases by 71.1% with Preserve Volume and 33.3% with linear blending. Elbow area changes by +2.8% and −17.5% respectively. Chest area changes by +2.4% and +0.8%. The neck patch stretches about 50%. These are patch surface areas, not enclosed volumes. The sleeves look inflated under dual-quaternion skinning. A tighter fit reduced strain but clipped under linear skinning, so the saved rig uses the wider fit.
- Hand and shoulder offsets, clavicle lift, individual finger chains, head translation and floor compensation are explicit test controls. This study does not establish that a rotation-only export will match. Some rotations and offsets are deliberately extreme. No production rig or animation library was made.

### Review images

| Inspect | Evidence |
| --- | --- |
| Neutral character | Front (`neutral_front.png`) · Side (`neutral_side.png`) · Back (`neutral_back.png`) · Three-quarter (`neutral_three_quarter.png`) |
| Details | Exposed face (`face.png`) · Hand (`hands.png`) · Feet (`feet.png`) |
| Geometry | Clay (`clay.png`) · Face relief (`face_clay.png`) · Full wire (`wireframe.png`) · Shoulder (`shoulder_wire.png`) · Elbow (`elbow_wire.png`) |
| Texture | Original texture (local derivative `source_color.png`) · UV layout (`uv.png`) · Color, normal, ORM and UV (`maps.png`) · Changing key light (`light_sweep.png`) |
| Motion | 25% (`transition_1.png`) · 50% (`transition_2.png`) · 75% (`transition_3.png`) |
| Signature | Front (`signature_front.png`) · Three-quarter (`signature_three_quarter.png`) · Profile (`signature_side.png`) · Simulated flashlight (`flashlight.png`) |

The comparison places the original on the left with its imported material and the refined study on the right in the same light. Cycles CPU studio renders use a neutral world and broad lights. The simulated handheld spotlight retains fill light. These are Blender reviews. No gameplay, lighting, camera, journal or performance tests were conducted in Godot for this isolated asset.

## Remaining corrections and recommendation

1. In Blender, refine the ear rims, jaw-to-throat transition, eyelids, irregular lips and individual dental shapes. The cavity is real but reads as a round opening in profile. Break up the crown with tapered wet clumps and soften the regular fringe. The current silhouette falls short of the reference at very close range.
2. Rework the stretched jacket underarm and neck. Test scapula translation with separate sleeve support, distributed shoulder twists and an angle-dependent corrective. Check linear skinning first, preserve finger spread and replace test foot offsets with grounded leg controls when production rigging is authorized.
3. Paint out residual projected shading and patchy source color on the back, hands, temples and bare leg. Refine the knee tears, nails, fabric thickness and frayed edges. The jacket and torn knee currently rely heavily on painted detail. No additional glass was added.
4. Keep the original Visitor in the game. Obtain creator review and resolve output permissions separately. No frame-rate claims follow from the mesh budget. In-engine import, collision, real flashlight response, movement and Iris Xe frame timing remain untested.

## Reproduction

Run from the project root with Blender 5.3.1. The [build scripts](../tools/blender/visitor_v2/) use the Blender Python API and bundled NumPy. Use fresh output folders outside the project. Review the gate before continuing. The build writes diagnostic caches into its output folder. Keep only the review images, refined file and three shader maps when packaging. The source color is the PNG embedded in the original GLB, extracted through IEND without the GLB padding.

```powershell
$blender = 'C:\Program Files\Blender Foundation\Blender 5.3\blender.exe'
$study = Join-Path $env:TEMP ('TLS-study-' + [guid]::NewGuid())
$tools = 'tools/blender/visitor_v2'
& $blender -b --factory-startup -t 6 --python-exit-code 1 -P "$tools/build.py" -- gate "$study/gate"
& $blender -b --factory-startup -t 6 --python-exit-code 1 -P "$tools/build.py" -- sweep "$study/test"
& $blender -b --factory-startup -t 6 --python-exit-code 1 -P "$tools/build.py" -- paint "$study/package"
& $blender -b --factory-startup --python-exit-code 1 -P "$tools/sheets.py" -- "$study/package"
& $blender -b --factory-startup --python-exit-code 1 asset_sources/visitor_v2/working/visitor_v2_refined.blend -P "$tools/verify.py"
```

The last command checks the packaged file against the sibling textures directory. The Blender 5.3.1 builds warn about future changes to material and world node initialization. The study uses no Godot imports.
