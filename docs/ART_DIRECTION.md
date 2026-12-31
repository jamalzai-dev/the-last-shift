# Art direction

## Milestone E · Night shift

Use the rendered station canopy and a dark left gradient behind menu type. Keep the desk, paper and amber rules consistent with the existing work orders. Mixed facings, carton markings and broken aisle lines distinguish the main paths. Revised roof, glass, shoulder and lid profiles are confined to the two E sedans. Keep the silhouette small in the final view. Review [actual game frames](../reviews/final_release_candidate/BASELINE.md) at play distance.

## Milestone D · Sustained movement

Keep the approved V2 silhouette. The hostile walk uses a lower arm line, asymmetric head motion and travel-driven contacts. A steel blue staff shutter and rust receiving shutter use contrasting pull plates and dark viewing slats. Failure fades to ink with ivory lettering and an amber focus frame. [In-engine review](../reviews/northline_survival/README.md). Check near-camera cropping and hand clearance in motion.

## Milestone C · An interrupted routine

Keep Eli Ward recognizable by the bent torso, angled wrists and uneven silhouette. At distance let the arms fall. At a shelf reveal a sliver of face through the gap. Leave a beat of stillness before a close neck movement. Use occlusion, storm contrast or a single local dip to remove him. Keep hands attached to the same skin. No additional monster model, flash overlay, screen shake or shadow light.

Review [door glass](../reviews/northline_horror/glass.png), [the wreck](../reviews/northline_horror/echo.png) and [the close turn](../reviews/northline_horror/turn.png) at player height. The creator decides whether the duration reads as threatening.

## Milestone A · Working station

Use the [capture set](../reviews/northline_expanded/README.md) to judge the separation between cool grocery lights, the warm staff room, dark receiving bays and the rain. White type, petrol blue and a thin vermilion stripe identify the open station. The wreck’s amber pulse belongs to the car alone. Check near-camera packaging, vehicle seams, soil edges and distant conifers during final polish. The creator positively reviewed this layout.

## V2.4 · Approved Visitor

Use the [approved V2 silhouette](VISITOR_V2_RUNTIME.md) in the private build. Preserve the asymmetric raised arms, forward lowered head, exposed face, wet hair and distressed motorist clothing. Let the canopy establish the outline, the aisle show the uneven gait and the stockroom reveal the face. The creator accepted the character. Future variation belongs in staging, pose selection, environment lighting and encounter design.

## Task 013 · Original Visitor fallback

At first it could be someone waiting for the rain to ease. Use the same bowed hood, near-black wet work coat, interrupted ochre tape and hands near the knees in all three views. The hood lining stays dark under the beam. Keep the face unreadable and the origin unexplained.

Frame the first sighting between the white canopy lights and the red window rail. In the shop use the opposing weekly offers as a frame and let the shelves take the walking figure out of view. At the rear, place the hood against the pale wall beside the stockroom sign. One falling pool of light replaces a cut or flash. [Comparison frames](../reviews/task013/README.md).

## Prototype

Use a simple room to judge scale and visibility. The grey floor, pale walls, muted green paint and dark baseboards mark the room boundaries. The low ochre crate breaks up the grey fixtures. Two ceiling lights provide cool and warm pools of light. Only the west light casts shadows. Ambient light keeps corners readable.

## Station · Task 006

Temporary NORTHLINE signs, deep teal enamel, a thin red stripe and numbered pump sites tie the checkout view to the exterior. Cooler shop lighting frames the warmer rear rooms. The silhouette beyond the road is a distance placeholder. Review the [player-height captures](../reviews/task006/README.md) before choosing production fixtures or adding wear.

## Lighting and atmosphere · Task 008

Contrast a cold, rain-dark forecourt with a slightly warmer fluorescent interior. Let practical lighting guide attention. Use wear, damp surfaces and signs of interrupted routines to suggest who was here. Keep routes and useful objects legible in shadow.

The [night pass](../reviews/task008/README.md) concentrates warmth at the till and porch, with cooler fluorescent aisles and a dimmer stockroom. Keep distant trees low contrast. Reserve bright highlights for fixtures, rain and broken reflections.

## Furnishing · Task 007

The mechanical till, desk phone, shift clipboard and printed specials suggest an older independent business. Use the teal fascia and warm price cards to organize the three runs. Keep the checkout view to the pumps. The four repeated pantry packages and simplified pump and phone details are the main close-up limitations. See the [shelf and counter views](../reviews/task007/README.md).

## Production asset workflow

Task 005 establishes a muted painted-metal enclosure with fine edge wear, a small hazard mark, a keyed latch and restrained surface variation. Evaluate new models against the shelf’s real scale and material response in the [showcase](ASSET_PIPELINE.md).

The director approved the flashlight functionality. A future lighting pass should strengthen the central hotspot, soften peripheral spill and improve the way materials respond to the beam.

The creator reported Blender installed. Verified Blender 5.3.1 with `C:\Program Files\Blender Foundation\Blender 5.3\blender.exe --version`. The test controls use Godot primitives. Future production models can use the [local prop setup](ARCHITECTURE.md).

1. Block out reusable wall, door, floor and fixture modules at believable scale. Agree on dimensions and a small set of materials before adding detail.
2. Make original models or select realistically proportioned, licensed pre-built assets. Use Blender when modeling or cleanup is needed, and prefer GLB/glTF for exchange.
3. Check scale, pivots, consistent materials, mesh complexity, texture size and collision shapes in Godot. Reuse modules and verify the result on Iris Xe.
4. Where supported, use AI-generated raster images for suitable textures, decals, signs, packaging or UI. Keep imagery consistent with the realistic setting and check terms before use.
5. Record asset origin, rights and modification details before inclusion. Use free tools and assets with verifiable sources and avoid unauthorized dependencies. Follow the [asset records](ASSET_LICENSES.md).
