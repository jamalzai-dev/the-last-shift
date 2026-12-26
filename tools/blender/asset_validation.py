"""Read back the runtime GLBs with Blender and check metric bounds, normals and UVs."""
import argparse
import json
import math
import struct
import sys
from pathlib import Path

import bpy
from mathutils import Vector

ROOT = Path(__file__).resolve().parents[2]
BUDGETS = {
    "cardboard_box_01": ((0.387, 0.516, 0.3418), 17000),
    "breaker_cabinet": ((0.4, 0.152, 0.6), 5000),
    "steel_frame_shelves_02": ((0.5933, 0.5024, 2.1416), 5000),
}


def validate(path):
    data = path.read_bytes()
    magic, version, total, length, kind = struct.unpack_from("<4sIII4s", data)
    if (magic, version, total, kind) != (b"glTF", 2, len(data), b"JSON"):
        raise ValueError(f"Invalid GLB header in {path}")
    model = json.loads(data[20:20+length])
    if any("uri" in resource for resource in model["images"] + model["buffers"]):
        raise ValueError("Expected self-contained runtime asset")
    bpy.ops.wm.read_factory_settings(use_empty=True)
    result = bpy.ops.import_scene.gltf(filepath=str(path))
    if "FINISHED" not in result:
        raise RuntimeError(f"Failed to import {path}")
    meshes = [o for o in bpy.context.scene.objects if o.type == "MESH"]
    points = []
    triangles = 0
    for obj in meshes:
        mesh = obj.data
        mesh.calc_loop_triangles()
        if mesh.validate(verbose=True) or not mesh.uv_layers or not mesh.materials:
            raise ValueError(f"Invalid mesh, UV or material data on {obj.name}")
        if any(not math.isfinite(v) for uv in mesh.uv_layers.active.data for v in uv.uv):
            raise ValueError(f"Invalid UV on {obj.name}")
        if any(n.vector.length < 0.98 for n in mesh.corner_normals):
            raise ValueError(f"Invalid normal on {obj.name}")
        points.extend(obj.matrix_world @ v.co for v in mesh.vertices)
        triangles += len(mesh.loop_triangles)
        print(obj.name, "origin", tuple(round(v, 5) for v in obj.location))
    low = Vector(map(min, zip(*points)))
    high = Vector(map(max, zip(*points)))
    sizes = [tuple(img.size) for img in bpy.data.images if img.type == "IMAGE"]
    print(path.name, len(data), "bytes", len(meshes), "meshes", triangles, "triangles",
          len(model["materials"]), "materials", sizes, "images")
    print("Blender bounds", low, high, "dimensions", high - low)
    if not sizes or any(min(size) < 1 or max(size) > 2048 for size in sizes):
        raise ValueError("Texture missing or larger than 2K")
    if path.stem in BUDGETS:
        dimensions, maximum = BUDGETS[path.stem]
        if (high - low - Vector(dimensions)).length > 0.003 or triangles > maximum:
            raise ValueError(f"Check bounds or triangle budget for {path.name}")
    for material in model["materials"]:
        pbr = material.get("pbrMetallicRoughness", {})
        print(material["name"], "PBR", sorted(pbr), "normal", "normalTexture" in material)


if __name__ == "__main__":
    if not bpy.app.background or bpy.data.filepath:
        raise RuntimeError("Use a new factory-startup background session")
    parser = argparse.ArgumentParser()
    parser.add_argument("models", nargs="*", type=Path)
    args = parser.parse_args(sys.argv[sys.argv.index("--")+1:] if "--" in sys.argv else [])
    for model_path in args.models or [ROOT / "assets/models" / (name + ".glb") for name in BUDGETS]:
        validate(model_path.resolve())
