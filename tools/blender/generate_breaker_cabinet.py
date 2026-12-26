"""Original wall cabinet. Run in a factory-startup Blender background process."""
import argparse
import math
import sys
from pathlib import Path

import bpy
import numpy as np
from mathutils import Vector

ROOT = Path(__file__).resolve().parents[2]
MM = 0.001


def finish_image(name, values, color_space):
    height, width = values.shape[:2]
    image = bpy.data.images.new(name, width, height, alpha=False)
    image.colorspace_settings.name = color_space
    rgba = np.ones((height, width, 4), dtype=np.float32)
    rgba[:, :, :3] = np.clip(values, 0, 1)
    image.pixels.foreach_set(rgba.ravel())
    image.update()
    image.pack()
    return image


def paint_maps():
    """Seeded enamel texture, registered to the face of the door in millimetres."""
    rng = np.random.default_rng(1407)
    z, x = np.mgrid[-320:320:1024j, -220:220:768j]
    fine = rng.normal(size=x.shape)
    mottling = np.zeros_like(x)
    for period in (5, 16, 43, 110):
        for _ in range(4):
            a, b = rng.uniform(-1, 1, 2)
            mottling += np.sin((a * x + b * z) * 6.28 / period + rng.uniform(0, 6.28))
    # Worn lips, oils around the lock and isolated scuffs in the lower third.
    edge = np.minimum(184 - np.abs(x), 282 - np.abs(z))
    grime = np.exp(-np.abs(edge - 3.5) / 4) * 0.085
    grime += 0.13 * np.exp(-((x - 144)**2 + z**2) / 720)
    grime += 0.08 * np.clip((-z - 205) / 78, 0, 1)
    wear = (np.abs(edge - 2) < 1.3) & (fine + mottling * 0.32 > 1.05)
    for _ in range(62):
        cx, cz = rng.uniform(-180, 180), rng.uniform(-278, 253)
        slope = rng.uniform(-1, 1)
        wear |= (np.abs(x - cx) < rng.uniform(0.6, 4)) & (np.abs(z - cz - slope * (x - cx)) < 0.38) & (fine > -0.3)
    base = np.array([0.52, 0.55, 0.54]) + (0.004 * mottling + 0.009 * fine - grime)[..., None]
    base[wear] = [0.34, 0.29, 0.22]
    rough = np.clip(0.51 + 0.013 * mottling + 0.02 * fine + grime, 0.3, 0.8)
    rough[wear] = 0.72
    packed = np.stack((np.ones_like(x), rough, np.full_like(x, 0.17)), axis=-1)
    return finish_image("Enamel base", base, "sRGB"), finish_image("Enamel ORM", packed, "Non-Color")


def material(name, rgb, metallic=0.0, rough=0.5):
    mat = bpy.data.materials.new(name)
    if bpy.app.version < (5, 0, 0):
        mat.use_nodes = True
    mat.diffuse_color = (*rgb, 1)
    shader = mat.node_tree.nodes.get("Principled BSDF")
    shader.inputs["Base Color"].default_value = (*rgb, 1)
    shader.inputs["Metallic"].default_value = metallic
    shader.inputs["Roughness"].default_value = rough
    return mat


def enamel():
    mat = material("Aged enamel", (0.24, 0.27, 0.26))
    tree = mat.node_tree
    shader = tree.nodes.get("Principled BSDF")
    base, packed = paint_maps()
    for index, image in enumerate((base, packed)):
        tex = tree.nodes.new("ShaderNodeTexImage")
        tex.image = image
        tex.location = (-840, 330 - 350 * index)
        if image == base:
            tree.links.new(tex.outputs["Color"], shader.inputs["Base Color"])
        else:
            channels = tree.nodes.new("ShaderNodeSeparateColor")
            channels.location = (-500, -80)
            tree.links.new(tex.outputs["Color"], channels.inputs[0])
            tree.links.new(channels.outputs["Green"], shader.inputs["Roughness"])
            tree.links.new(channels.outputs["Blue"], shader.inputs["Metallic"])
    return mat


def place(name, mat, bevel=0, steps=2):
    obj = bpy.context.object
    obj.name = name
    obj.data.name = name
    obj.data.materials.append(mat)
    bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
    if bevel:
        modifier = obj.modifiers.new("Fold radius", "BEVEL")
        modifier.width = bevel * MM
        modifier.segments = steps
        modifier.harden_normals = True
        bpy.ops.object.modifier_apply(modifier=modifier.name)
        weighted = obj.modifiers.new("Face normals", "WEIGHTED_NORMAL")
        weighted.keep_sharp = True
        bpy.ops.object.modifier_apply(modifier=weighted.name)
    if mat == paint:
        uv = obj.data.uv_layers.active or obj.data.uv_layers.new()
        for face in obj.data.polygons:
            axis = max(range(3), key=lambda i: abs(face.normal[i]))
            for loop in face.loop_indices:
                co = obj.data.vertices[obj.data.loops[loop].vertex_index].co + obj.location
                u = co.x if axis != 0 else co.y
                v = co.z if axis != 2 else co.y
                uv.data[loop].uv = (u / 0.44 + 0.5, v / 0.64 + 0.5)
    return obj


# Artist dimensions below are in mm, with depth positive out from the wall.
def box(name, mat, x, depth, z, width, thickness, height, bevel=0, steps=2):
    bpy.ops.mesh.primitive_cube_add(size=1, location=(x * MM, -depth * MM, z * MM))
    bpy.context.object.dimensions = Vector((width, thickness, height)) * MM
    return place(name, mat, bevel, steps)


def cylinder(name, mat, x, depth, z, radius, length, vertical=False, sides=16, bevel=0):
    bpy.ops.mesh.primitive_cylinder_add(
        vertices=sides, radius=radius * MM, depth=length * MM,
        location=(x * MM, -depth * MM, z * MM),
        rotation=(0 if vertical else math.pi / 2, 0, 0))
    return place(name, mat, bevel, 1)


def face_mark(name, mat, depth, points):
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata([(x * MM, -depth * MM, z * MM) for x, z in points], [], [list(range(len(points)))])
    mesh.update()
    if mesh.polygons[0].normal.y > 0:
        mesh.flip_normals()
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(obj)
    obj.data.materials.append(mat)


def group(name, origin):
    # Retain the two useful pivots and consolidate hardware by material at export.
    parts = [o for o in bpy.context.scene.objects if o.type == "MESH" and o.name != "Housing"]
    bpy.ops.object.select_all(action="DESELECT")
    for part in parts:
        part.select_set(True)
    bpy.context.view_layer.objects.active = parts[0]
    bpy.ops.object.join()
    obj = bpy.context.object
    obj.name = name
    obj.data.name = name
    bpy.context.scene.cursor.location = origin
    bpy.ops.object.origin_set(type="ORIGIN_CURSOR")
    obj.select_set(False)


def housing():
    box("Folded shell", paint, 0, 65, 0, 400, 130, 600, 4, 3)
    box("Lip", paint, 0, 130, 0, 398, 6, 598, 2)
    box("Shadow reveal", gasket, 0, 133, 0, 376, 3, 572, 1)
    for z in (-196, 196):
        box("Hinge foot", steel, -185, 136, z, 22, 6, 59, 1, 1)
        cylinder("Hinge pin", steel, -185, 143, z, 4.2, 64, True, 12, 0.5)
        for dz in (-21, 21):
            cylinder("Knuckle", steel, -185, 143, z + dz, 6, 18, True, 12, 0.6)
    for x in (-191, 191):
        for z in (-286, 286):
            cylinder("Captive screw", steel, x, 133.9, z, 4.3, 2.5, sides=12, bevel=0.6)
            box("Driver slot", gasket, x, 135.2, z, 5.5, 0.25, 1.1)
    group("Housing", (0, 0, 0))


def door():
    box("Folded door", paint, 0, 139.5, 0, 368, 11, 564, 3, 3)
    for z in (-196, 196):
        cylinder("Moving hinge", steel, -185, 143, z, 6, 22, True, 12, 0.6)
        box("Hinge strap", steel, -174, 145, z, 19, 2, 21, 0.8, 1)
    # Quarter-turn cam lock with an inset slot and a protective black collar.
    cylinder("Collar", gasket, 144, 146, 0, 17, 4, sides=28, bevel=1)
    cylinder("Lock bezel", steel, 144, 148.6, 0, 14, 3, sides=32, bevel=1)
    cylinder("Barrel inset", gasket, 144, 150.2, 0, 9.6, 0.6, sides=24)
    cylinder("Barrel", steel, 144, 150.6, 0, 8.2, 1.2, sides=24, bevel=0.3)
    box("Keyway", gasket, 144, 151.3, 0, 3, 0.4, 11)
    # Pressed vent lips with a narrow dark return along each lower edge.
    for row in range(5):
        z = -191 - 12 * row
        box("Vent return", gasket, 0, 145.4, z - 2, 144, 1.2, 4, 0.5, 1)
        box("Pressed louvre", paint, 0, 146.3, z, 148, 4.6, 6, 2, 2)
    for scale, mat, depth in [(1.0, yellow, 145.2), (0.93, gasket, 145.4), (0.80, yellow, 145.6)]:
        face_mark("Electrical hazard", mat, depth,
                  [(x * scale, 140 + y * scale) for x, y in [(-49,-29),(49,-29),(0,56)]])
    face_mark("Bolt", gasket, 145.8, [(1,166), (12,166), (1,145), (12,147), (-8,123),
                                         (-4,134), (-13,131), (-2,140), (-10,138)])
    box("Asset tag", steel, -109, 145.45, -108, 91, 0.8, 38, 0.3, 1)
    box("Tag field", gasket, -109, 146, -108, 85, 0.4, 32)
    for i, width in enumerate([46, 31, 38, 28]):
        box("Tag etch", steel, -146 + width / 2, 146.3, -98 - 6*i, width, 0.3, 2 if i else 3)
    for i, width in enumerate([2, 1, 3, 1, 2, 1, 2]):
        box("Serial", steel, -92 + i*3.1, 146.3, -108, width, 0.3, 17)
    group("CabinetDoor", (-0.185, -0.143, 0))


def main():
    global paint, gasket, steel, yellow
    parser = argparse.ArgumentParser()
    parser.add_argument("--output-root", type=Path, default=ROOT)
    args = parser.parse_args(sys.argv[sys.argv.index("--")+1:] if "--" in sys.argv else [])
    source = args.output_root.resolve() / "art_source/original/breaker_cabinet.blend"
    glb = args.output_root.resolve() / "assets/models/breaker_cabinet.glb"
    if not bpy.app.background or bpy.data.filepath:
        raise RuntimeError("Start with --background --factory-startup and no open file")
    if source.exists() or glb.exists():
        raise FileExistsError("Existing asset protected. Pass -- --output-root <new directory> for a revision.")
    for path in (source, glb):
        path.parent.mkdir(parents=True, exist_ok=True)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.scene.unit_settings.system = "METRIC"
    paint = enamel()
    gasket = material("Charcoal rubber", (0.014, 0.018, 0.019), 0.05, 0.72)
    steel = material("Satin nickel", (0.47, 0.48, 0.46), 0.68, 0.34)
    yellow = material("Safety ink", (0.9, 0.50, 0.045), 0.0, 0.61)
    housing()
    door()
    bpy.context.scene.cursor.location = (0, 0, 0)
    bpy.ops.wm.save_as_mainfile(filepath=str(source), compress=True)
    result = bpy.ops.export_scene.gltf(filepath=str(glb), export_format="GLB",
        export_yup=True, export_texcoords=True, export_normals=True,
        export_materials="EXPORT", export_animations=False, export_cameras=False, export_lights=False)
    if "FINISHED" not in result or not source.is_file() or not glb.is_file():
        raise RuntimeError("Cabinet export incomplete")
    print("Saved", source, glb)


if __name__ == "__main__":
    main()
