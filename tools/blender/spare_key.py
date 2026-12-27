"""Blender background build. Draft in millimetres, export metres, preview offline."""
import json
from pathlib import Path
import struct
import sys
import bpy
from mathutils import Vector

root = Path(sys.argv[sys.argv.index("--") + 1])
root.mkdir(parents=True, exist_ok=False)
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
scene.unit_settings.system = "METRIC"


def metal(name, color, metallic, rough):
    mat = bpy.data.materials.new(name)
    shader = mat.node_tree.nodes.get("Principled BSDF")
    for key, val in [("Base Color", (*color, 1)), ("Metallic", metallic), ("Roughness", rough)]:
        shader.inputs[key].default_value = val
    return mat


def plate(name, profile, height, mat, hole):
    n = len(profile)
    mesh = bpy.data.meshes.new(name)
    verts = [(x, y, z) for z in (0, height) for x, y in profile]
    mesh.from_pydata(verts, [], [list(reversed(range(n))), list(range(n, n*2))] +
                     [(i, (i+1)%n, (i+1)%n+n, i+n) for i in range(n)])
    obj = bpy.data.objects.new(name, mesh)
    scene.collection.objects.link(obj)
    mesh.materials.append(mat)
    bpy.ops.mesh.primitive_cylinder_add(vertices=32, radius=3.2, depth=10, location=(hole, 0, 1))
    bore = bpy.context.object
    bpy.context.view_layer.objects.active = obj
    cut = obj.modifiers.new("Eye", "BOOLEAN")
    cut.operation = "DIFFERENCE"
    cut.object = bore
    bpy.ops.object.modifier_apply(modifier=cut.name)
    bpy.data.objects.remove(bore, do_unlink=True)
    edge = obj.modifiers.new("Rolled edges", "BEVEL")
    edge.width, edge.segments = .32, 2
    bpy.ops.object.modifier_apply(modifier=edge.name)
    return obj


brass = metal("Satin brass", (.86, .52, .16), .68, .32)
red = metal("Oxide red enamel", (.55, .048, .018), .16, .39)
steel = metal("Nickel", (.68, .72, .71), .8, .29)
key = plate("Spare", [(-8,-8),(-4,-12),(8,-12),(15,-6),(18,-6),(18,-4),
    (22,-4),(24,-1),(26,-4),(29,-4),(31,-2),(34,-2),(36,-4),(39,-4),
    (42,-.6),(45,-4),(49,-4),(54,1),(51,5),(18,5),(18,7),(15,7),
    (8,12),(-4,12),(-8,8)], 2.5, brass, -2)
plate("Tag", [(-59,-11),(-56,-14),(-33,-14),(-22,-5),(-22,5),
              (-33,14),(-56,14),(-59,11)], 3, red, -27)
bpy.ops.mesh.primitive_torus_add(major_radius=12.5, minor_radius=.95,
    major_segments=48, minor_segments=10, location=(-14.5,0,3.1))
ring = bpy.context.object
# Arch over both punched ends and dip through the eyes.
for v in ring.data.vertices:
    v.co.z -= 2.1 * (abs(v.co.x)/13.45)**10
ring.data.materials.append(steel)
for x, y, z, w, d, h, mat in [(34,2,2.5,34,1,.45,brass),(-43,0,3,21,1,.55,red),
                               (-43,10,3,22,.75,.45,red),(-43,-10,3,22,.75,.45,red)]:
    bpy.ops.mesh.primitive_cube_add(size=1, location=(x,y,z))
    obj = bpy.context.object
    obj.dimensions = w,d,h
    obj.data.materials.append(mat)
bpy.ops.object.select_all(action="SELECT")
bpy.context.view_layer.objects.active = key
bpy.ops.object.join()
key.scale = (.001,)*3
bpy.ops.object.transform_apply()
bpy.ops.object.mode_set(mode="EDIT")
bpy.ops.mesh.select_all(action="SELECT")
bpy.ops.mesh.normals_make_consistent(inside=False)
bpy.ops.uv.smart_project(island_margin=.004)
bpy.ops.object.mode_set(mode="OBJECT")
assert not key.data.validate() and key.data.uv_layers
bpy.ops.wm.save_as_mainfile(filepath=str(root/"spare_key.blend"))
glb = root/"spare_key.glb"
bpy.ops.export_scene.gltf(filepath=str(glb), export_format="GLB", export_yup=True, export_animations=False)
data = glb.read_bytes()
doc = json.loads(data[20:20+struct.unpack_from("<I", data, 12)[0]])
tris = sum(doc["accessors"][p["indices"]]["count"]//3 for p in doc["meshes"][0]["primitives"])
print("GLB", tris, len(doc["meshes"]), len(doc["materials"]), list(key.dimensions))
assert tris < 5000
bpy.data.objects.remove(key, do_unlink=True)
bpy.ops.import_scene.gltf(filepath=str(glb))
key = next(o for o in scene.objects if o.type == "MESH")
assert key.data.uv_layers and all(v.normal.length > .99 for v in key.data.vertices)
key.rotation_mode = "XYZ"
key.rotation_euler.z = -.38
bpy.ops.object.camera_add(location=(0,-.085,.21))
cam = scene.camera = bpy.context.object
cam.rotation_euler = (-cam.location).to_track_quat("-Z","Y").to_euler()
cam.data.type, cam.data.ortho_scale, cam.data.clip_start = "ORTHO", .124, .001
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
scene.render.filepath = str(root/"spare_key.png")
bpy.ops.render.render(write_still=True)
