---
name: godot-3d-asset-pipeline
description: Model original Blender props, evaluate licensed 3D assets, and prepare optimized GLBs, collision wrappers and graphical previews for The Last Shift in Godot.
---

Read [the asset workflow](../../../docs/ASSET_PIPELINE.md) and the relevant entries in [asset licenses](../../../docs/ASSET_LICENSES.md). Run tools from the repository root.

1. Prefer editable original models for story-specific silhouettes and moving parts. For common fixtures, evaluate scale, visual fit, download cost and redistribution rights before acquiring an authorized model. Record author, source, license, attribution and edits. Keep originals under `art_source/`.
2. Run Blender in a factory-startup background process with its bundled Python and a nonzero Python error exit code. Check the installed export operator’s RNA before changing options. Stage revisions under a fresh output root so artists can review existing sources.
3. Model in metres. Place origins on the mounting plane or floor and keep moving pivots explicit. Apply rotation and scale, check normals and UVs, and spend triangles on close-up silhouettes. Check the camera-facing side after Y-up conversion.
4. Prefer glTF-compatible Principled materials. Use sRGB color and linear data maps. Bake unsupported shading, check roughness and metallic channels, start at 1K where suitable and reuse shared textures. Inspect the exported GLB’s actual triangle, mesh and material counts.
5. Keep runtime models under `assets/models/`. Use local prop scenes for simple collision and gameplay hooks. Test floor or wall contact, scale, camera clearance and first-hit blocking in the existing showcase.
6. Reimport from a clean cache and run both the showcase and the original test room. Inspect actual Godot views at player height with neutral light and the flashlight. Measure real graphical frame intervals and GPU timings where available. Report warnings, unverified creator checks and remaining limitations.
