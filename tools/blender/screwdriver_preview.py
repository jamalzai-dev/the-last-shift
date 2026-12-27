"""Blender background build. Render the verified screwdriver for the journal."""
from pathlib import Path
import sys
import bpy
from mathutils import Vector

root = Path(sys.argv[sys.argv.index("--") + 1])
root.mkdir(parents=True, exist_ok=False)
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
scene.unit_settings.system = "METRIC"


glb = Path("assets/models/flathead_screwdriver.glb").resolve()
bpy.ops.import_scene.gltf(filepath=str(glb))
driver = next(o for o in scene.objects if o.type == "MESH")
assert driver.data.uv_layers and all(v.normal.length > .99 for v in driver.data.vertices)
driver.rotation_mode = "XYZ"
driver.rotation_euler = (0, 1.570796, .33)
bpy.context.view_layer.update()
driver.location -= driver.matrix_world @ Vector((0, 0, .08323))
bpy.ops.object.camera_add(location=(0,-.085,.21))
cam = scene.camera = bpy.context.object
cam.rotation_euler = (-cam.location).to_track_quat("-Z","Y").to_euler()
cam.data.type, cam.data.ortho_scale, cam.data.clip_start = "ORTHO", .32, .001
scene.world = bpy.data.worlds.new("Studio")
scene.world.color = (.42,.39,.34)
for pos, energy in [((-.07,.12,.14), .65), ((.08,-.06,.09), .24)]:
    bpy.ops.object.light_add(type="AREA", location=pos)
    light = bpy.context.object
    light.rotation_euler = (-Vector(pos)).to_track_quat("-Z","Y").to_euler()
    light.data.energy, light.data.size = energy, .09
scene.render.engine = "CYCLES"
scene.cycles.samples = 12
scene.render.film_transparent = True
scene.render.resolution_x, scene.render.resolution_y = 768, 480
scene.render.filepath = str(root/"screwdriver.png")
bpy.ops.render.render(write_still=True)
