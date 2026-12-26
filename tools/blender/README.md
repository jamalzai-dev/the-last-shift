# Blender tools

Use PowerShell from the project root. Blender 5.3.1 supplies Python 3.13 and NumPy. The scripts run with factory settings in fresh background sessions. Paths with spaces are supported.

```powershell
$blender = 'C:\Program Files\Blender Foundation\Blender 5.3\blender.exe'
$revision = Join-Path $env:TEMP ('Cabinet review ' + [guid]::NewGuid())
& $blender -b --factory-startup --python-exit-code 1 -P tools/blender/generate_breaker_cabinet.py -- --output-root $revision
& $blender -b --factory-startup --python-exit-code 1 -P tools/blender/asset_validation.py -- (Join-Path $revision 'assets/models/breaker_cabinet.glb')
& $blender -b --factory-startup --python-exit-code 1 -P tools/blender/pack_shelf.py
& $blender -b --factory-startup --python-exit-code 1 -P tools/blender/pack_shelf.py -- cardboard_box_01
& $blender -b --factory-startup --python-exit-code 1 -P tools/blender/asset_validation.py
```

- The cabinet generator uses millimetres for fabrication details and stores metres in Blender. The default output root is the project. It refuses existing source or runtime files. Use a fresh review folder for every revision. Compare both staged files before deliberately promoting them. Preserve hand edits separately.
- The packer defaults to the shelf. Pass `-- cardboard_box_01` for the carton. It packs the verified 1K files into a single GLB and refuses to replace a different file.
- The validator reads all three shipped GLBs by default or specific GLB paths after `--`. It checks mesh data, normals, UVs, embedded resources, image dimensions and model-specific metric and triangle budgets. A failed command exits nonzero. Review warnings and run the [Godot checks](../../docs/ASSET_PIPELINE.md) after material changes.
- Query the installed exporter before using a new option with `& $blender -b --factory-startup --python-exit-code 1 --python-expr "import bpy; print(list(bpy.ops.export_scene.gltf.get_rna_type().properties.keys()))"`.
