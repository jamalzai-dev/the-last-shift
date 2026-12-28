# R4 / V2.1 · Visitor V2 source asset inspection

**Decision pending creator review.** Keep this model as a candidate for shape and color reference. The source has a recognizable silhouette, separate fingers and 12,084 triangles, already inside the proposed budget. Its current shoulder and hand topology is a poor fit for the intended backward, raised arms. Recommend **retopology for deformation, localized reconstruction and a texture rebake** if the design and rights are approved. Rigging alone is unlikely to hold the silhouette. Decimation would sacrifice detail without solving the joint problems.

**License unverified.** Keep the model and [review images](#inspection-images) internal while provenance is unresolved. No production changes, pose trials or in-game performance claims are part of this inspection.

## Source and preservation

| Item | Verified result |
| --- | --- |
| Supplied file | `assets/visitor_v2/visitor_v2_raw.glb` already present, untracked, 3,891,896 bytes |
| SHA-256 | `1132b9d9be5154dbd43deffec3e79258d798a535f618896dc7854b916455564c` |
| Provenance | Creator reports AI generation on Hugging Face. Space, underlying model, version and output terms unknown. The GLB generator field identifies [trimesh](https://github.com/mikedh/trimesh), the serializer. It cannot establish model identity or permission. [Source record](ASSET_LICENSES.md#r4--v21--visitor-v2-source) |
| Tools | Blender 5.3.1 in background factory sessions, installed Godot `4.8.stable.official.6b1d9928d` version check only |
| Baseline | Local `master` at `bd02409`, six commits ahead of `origin/master`. Tasks 001–012 approved. Task 013 changes remain uncommitted and await playtest approval. |

Matched the original against a copy in `%TEMP%/TLS_V21_Inspection_1132b9/`. Parsed the GLB and imported only that copy in Blender with vertex merging disabled. Calculations used arrays in memory. The source hash matched again after inspection. No mesh edits, applied transforms, saved blend, export, scene edits or gameplay tests. Review PNGs live under the existing `reviews/.gdignore` exclusion.

**Unexpected editor import.** The supplied location is inside the Godot scan path. Only the raw GLB was present there at baseline. While the project editor was open, `visitor_v2_raw.glb.import`, `visitor_v2_raw_0.png`, `visitor_v2_raw_0.png.import` and corresponding Godot cache entries appeared. The extracted PNG equals the embedded buffer view byte for byte. The inspection did not launch a project scan or copy the source into that folder. No references to V2 or its new UIDs were found in the game scenes, scripts or project settings. Left these files in place. Review isolation of the original in a Godot-excluded source directory and disposition of the generated files before staging or exporting.

## Inspection images

All 20 PNGs are local inspection outputs under `reviews/visitor_v2_inspection/`. The checkpoint includes [final game views](VISITOR_V2_CLOSURE.md#automated-verification). The four orthographic views share a 960 × 1344 frame and 1.09 m field height. Blender Cycles CPU, 18 samples, neutral gray world, two broad area lights following the view, Standard color transform, no denoising. The lit views use the imported shader. Clay, wire and unlit views use temporary render overrides. The UV plot draws the original triangle edges with chart boundaries in rust.

| Inspect | Views |
| --- | --- |
| Silhouette and rest pose | Front (`front.png`) · Side (`profile.png`) · Back (`back.png`) · Three-quarter (`three_quarter.png`) |
| Face depth versus painted detail | Lit (`face.png`) · Clay (`face_clay.png`) · Oblique clay (`face_oblique.png`) · Color only (`face_color.png`) |
| Character left, +X | Hand (`hand_positive.png`) · Wire (`hand_positive_wire.png`) |
| Character right, −X | Hand (`hand_negative.png`) · Wire (`hand_negative_wire.png`) |
| Joint topology | Full body (`wireframe.png`) · Shoulder (`shoulder_wire.png`) · Elbow (`elbow_wire.png`) · Hips (`hips_wire.png`) · Knees (`knee_wire.png`) |
| Surface and contact | Feet (`feet.png`) · Unlit base color (`material.png`) · UV layout (`uv.png`) |

## Measured geometry

GLB 2.0, one scene, two nodes. The empty `world` parents one mesh object `geometry_0`. Its single indexed triangle primitive has 36,252 indices, `POSITION` and `TEXCOORD_0`. No modifiers, morph targets, armature, bones, vertex groups, skin, joint indices, weights, actions or animations. Blender evaluated **12,084 triangles**.

The left column below counts the actual imported indices. The right column treats records at exactly identical XYZ coordinates as one point for analysis only. This distinguishes UV splits from physical gaps without welding anything.

| Measurement | Imported | Exact XYZ analysis |
| --- | ---: | ---: |
| Vertices | 9,003 | 6,040 |
| Edges | 20,810 | 18,126 |
| Faces, all triangles | 12,084 | 12,084 |
| Edge-connected parts | 288 | 1 |
| Loose vertices / edges | 0 / 0 | 0 / 0 |
| Boundary edges, one incident face | 5,368 | 0 |
| Edges with two faces | 15,442 | 18,126 |
| Edges with more than two faces | 0 | 0 |
| Vertices with disconnected face fans | 5 | 2 |
| Duplicate triangles / inconsistent paired-edge winding | 0 / 0 | 0 / 0 |

- **Splits.** 2,400 positions have multiple records, accounting for 2,963 extra vertices. All 9,003 position/UV pairs are distinct. The 5,368 one-sided edges correspond to 2,684 UV seam pairs. No open edge remains by position.
- **Two non-manifold points remain.** Separate groups of faces touch at a single vertex near the +X forefoot `(0.110107, −0.051062, −0.487165)` and the +X lower head near the neck `(0.028309, 0.005315, 0.390865)`. Both need local inspection and repair on a future working mesh. Edge counts alone would miss them.
- **Area and intersections.** Total area 0.710866 m² at source scale. No face at or below 10⁻¹² m², smallest 4.49 × 10⁻⁷ m². Blender's BVH found zero intersecting triangle pairs after excluding pairs sharing a position. This static check can miss adjacent folds, coplanar contact and collisions during movement.
- **Normals.** No stored normals or tangents. Blender imported flat faces without custom normals. No invalid face normals. Consistent winding and positive signed volume (0.014419 m³) support an outward surface. Across 240 paired edges the normals differ by over 90°. These are sharp folds to examine, insufficient evidence of flipped faces.
- **Triangle shape.** With quality measured as 4√3 × area divided by the sum of squared side lengths (1 for equilateral), median quality is 0.752. Of 194 triangles below 0.20, 28 fall below 0.10. Thin triangles and irregular directions matter most where the skin folds.

### Distribution and density

These estimates use triangle centroids in Blender metres, including clothes. The mesh has no anatomical groups. For reproducibility, let X be absolute lateral position and Z be height. The arm mask requires X > 0.088, X > 0.104 + 0.22 × (0.25 − Z) and Z < 0.335. The first matching row assigns each triangle once.

| Region | Selection | Triangles | Surface share |
| --- | --- | ---: | ---: |
| Head | Z ≥ 0.365 | 1,285 | 7.14% |
| Hands | Arm mask, Z < 0.075, X > 0.215 | 1,416 | 7.21% |
| Arms | Remaining arm mask | 1,956 | 13.16% |
| Feet | Z < −0.447 | 1,090 | 6.39% |
| Legs | Z < −0.004 | 2,908 | 31.52% |
| Torso | Remainder | 3,429 | 34.58% |

Joint windows below overlap and combine both sides. The median counts each triangle's three edge lengths at original scale. Small edges indicate local density. Their direction around a bend is equally important.

| Window | X range (m) | Z range (m) | Triangles | Median edge (mm) |
| --- | --- | --- | ---: | ---: |
| Neck | < 0.055 | 0.330 to 0.380 | 367 | 11.37 |
| Shoulders | 0.067–0.145 | 0.229 to 0.333 | 675 | 12.49 |
| Elbows | 0.135–0.238 | 0.124 to 0.194 | 843 | 9.07 |
| Wrists | > 0.218 | 0.053 to 0.085 | 181 | 10.57 |
| Fingers | > 0.225 | < 0.005 | 866 | 8.99 |
| Hips | < 0.115 | −0.060 to 0.048 | 1,105 | 12.93 |
| Knees | All | −0.235 to −0.146 | 919 | 10.96 |

## Visual findings

- **Identity.** A thin, recognizable man in a worn open work shirt with a faint sleeve patch, exposed ribs, torn trousers and bare feet. The exposed face and skeletal torso read as a familiar undead figure. The original Visitor's anonymous raincoat silhouette is absent. Decide how much recognizable human detail should survive at the doorway before committing to a rebuild.
- **Head.** Clay views show a modeled brow, nose and shallow recessed eyes. Two frontal depth samples recede about 11 and 9 mm from brow to eye region at source scale. Much of the apparent depth comes from dark pixels. No separate eyeballs, defined eyelid rims, open mouth cavity or articulated jaw are evident. The dark mouth sits on a continuous surface. The hairline has a pointed crest and uneven edges.
- **Hands.** Each hand shows a thumb and four individually formed long digits. Sections at Z = −0.022, −0.030 and −0.040 m each resolve four separate long-finger contours per hand. The roots have webbing, the tips are angular and the knuckles lack regular bending loops. Dark angular depressions mark the wrist and forearm. The −X wrist also shows an abrupt depth change in side-ray samples. These areas have no open edges in the position analysis.
- **Body.** Hair, shirt, trousers and exposed skin belong to one continuous surface. Sleeve and armpit transitions run into the torso. Thin hanging shapes occur at the hem and torn knees. Most toe forms merge, with a stronger big-toe cleft. These are visual judgments from the neutral views. No bending or collision trial was performed.

## Material and UV inspection

| Property | Measured result |
| --- | --- |
| Material | One unnamed glTF material, Blender `Material_0`. Opaque, single-sided. Image color → Principled BSDF base color → Material Output. White color multiplier. |
| Image | One unnamed embedded image, Blender `Image_0`. RGB8 PNG, 2048 × 2048, sRGB, no alpha. PNG through IEND is 3,565,469 bytes. Buffer view 2 is 3,565,472 bytes including padding. No external image dependencies. |
| PBR inputs | Base color only. Roughness scalar 1.0. Metallic factor omitted, effective Blender value 1.0. No normal, roughness, metallic, ambient occlusion or emission maps. |
| UV | One `UVMap`. U spans 0.000439–0.999561, V spans 0.000443–0.999557. Summed UV triangle area covers 58.67% of the tile. |
| Charts | 288 UV islands, including 52 single triangles. 9,104 triangles have positive UV orientation and 2,980 negative. No mixed orientation within an island. Mirroring alone does not imply overlap. |
| Overlap | Zero collapsed UV triangles at 10⁻¹² area tolerance. Zero positive-area overlaps detected among 30,612 candidate pairs after spatial grid and bounding-box filtering. Separating-axis test used 10⁻¹³ projection tolerance and excluded edge-only contact. |
| Distortion | Local tangent-to-UV stretch ratio (largest/smallest singular value) has median 1.023, 95th percentile 1.141, 99th 1.308. Seven triangles exceed 2, two exceed 4. Worst 6.61 near the collar at (0.069, −0.028, 0.328) m. |
| Detail | One triangle occupies less than one texel of area. Projected at 2.13 m height, median density is 873 texels/m, with 5th–95th percentiles of 749–973. Calculated per triangle from the square root of UV area divided by surface area. |

**Seam test.** Sampled both sides of each of the 2,684 seams with bilinear filtering at 25%, 50% and 75% of edge length. Mean absolute RGB differences on a 0–255 sRGB scale had a median of 6.5, 95th percentile of 45.7 and maximum of 129.8. On 456 pairs the difference exceeded 20. Large differences occur near the head, knee and hand. A color boundary can be intentional. This test flags where to look for bleeding and discontinuities under filtering, without establishing how many seams will show in a game.

**Visual evidence.** Eye and mouth darkness, dark folds around the shirt and pronounced rib shading persist with lighting removed. This suggests baked or painted shading. The original lighting process is unknown. Speckled fingers and toes, uneven cheek detail and harsh hairline transitions will be conspicuous under a moving beam. The metallic response is inappropriate for most of these surfaces.

**Feasibility.** A single 2048 × 2048 atlas set is practical. There is already one material, so consolidation should focus on fewer islands, useful texel allocation and gutters for mipmaps. Repaint fixed shadows, keep most surfaces dielectric, author material-specific roughness and bake tangent normals to the final triangulation. Pack compatible linear masks such as AO and roughness where useful. Check seams, grazing highlights and face readability with a moving flashlight before accepting a close shot.

## Scale and deformation assessment

Both imported nodes have zero translation and rotation and unit scale. Blender uses +Z up and the subject faces −Y, corresponding to glTF +Y up and +Z forward. Bounds in Blender run from (−0.312647, −0.102128, −0.499836) to (0.313054, 0.092508, 0.500604) m. The origin is near the hips, about 0.500 m above the lowest sole.

| Neutral dimensions | Width | Depth | Height |
| --- | ---: | ---: | ---: |
| Source | 0.625702 m | 0.194636 m | 1.000439 m |
| Projected at ×2.129064 | 1.332159 m | 0.414393 m | 2.130000 m |

The projected width includes the outstretched arms. A future floor pivot would require accounting for about 1.064 m between the scaled origin and lowest foot. These are calculations only. Measure head height and reach again in the actual hunch.

The loose A-pose, separated legs and visible hands provide reasonable joint landmarks. The wrists already bend, the head leans forward and the shirt blends into the armpits. A lightweight humanoid rig is feasible **after rebuilding the main bending regions**. Current suitability for the specified pose is low.

| Area | Likely failure under movement | Recommended treatment if approved |
| --- | --- | --- |
| Clavicles, shoulders and armpits | Raised, backward arms collapse the underarm or drag the shirt and chest together | Establish elongated arm proportions in the rest mesh. Rebuild sleeve openings, deltoid and scapular flow. Use moving clavicles and test each side separately. |
| Neck and spine | The asymmetric hunch compresses the collar and stretches the upper back. One point contact is close to the head. | Repair the contact. Route loops around the neck, collar and ribcage. Spread the hunch and twist over several spine segments. |
| Elbows and forearms | Irregular triangles bunch in the inside bend and thin the outside silhouette | Add supporting rings around the joint, preserve elbow volume and distribute twist where needed. |
| Wrists and fingers | Uneven webbing, wrist dents and angular tips can pinch or stick together | Rebuild web spaces and knuckle loops, separate thumb motion and use short finger chains where the silhouette needs them. |
| Hips, knees and feet | Trouser folds can bridge the groin, buckle at the knee or expose thin flaps. Foot contact is unproven. | Rebuild hip and knee folds, repair the forefoot contact and verify soles through a stride. |

## Production fit and next decision

1. **Select the source.** Keep the overall proportions and usable color details as reference if approved. A cleanup pass alone leaves irregular joint flow. Global decimation has little value at 12,084 triangles. Retopologize around the intended deformation, reconstruct the problem areas and rebake onto the new UVs. Keep the final triangulated mesh within 12,000–18,000 by taking detail from broad, quiet areas first. Replace the source if rights cannot be established or the visible human face conflicts with the approved direction.
2. **Preserve the runtime contract.** The [current actor](../scripts/entities/visitor.gd) expects `Model/AnimationPlayer` and `Model/Visitor/Skeleton3D/Raincoat`, with materials it can duplicate for the depth-prepass fade. The [existing model](ASSET_PIPELINE.md) has 9,325 triangles, 19 joints, a floor pivot, +Z forward and about 2.046 m height. V2 lacks this hierarchy, skin and clips. A future export or adapter must reproduce the sampled Idle (4 s), Turn (1.25 s ending toward local +X) and in-place Walk (2 s), visibility, fade and floor contact. Check the enlarged silhouette against canopy framing, aisle clearance, doorway, sight lines and disappearance timing. Preserve the original actor until separately validated.
3. **Measure later in the game.** One surface and a modest rig are plausible for Iris Xe. Split vertices, weights, compressed texture residency, shading, overdraw during fades and flashlight coverage also affect cost. Compare against the current actor on the same 1280 × 720 Mobile / Direct3D 12 route, including hidden, close, lit and fading frames. Record frame-time percentiles and spikes against 16.67 ms at 60 FPS. Separate first journal opening from actor costs. No V2 runtime benchmark or animation test was performed.

**Recommended next Codex task after creator review · V2.2.** Establish the exact Hugging Face Space, model revision, applicable output terms and input rights. Confirm permission for modification, commercial game use and redistribution. Resolve source isolation and decide whether to retain the exposed face. If cleared and authorized, use an isolated working copy for one shoulder, upper spine and arm deformation test before committing to a full rebuild. Compare the neutral and extreme poses for armpit collapse, sleeve penetration, neck pinching, elbow volume and fingertip clearance. Stop there for review. No refinement has begun.
