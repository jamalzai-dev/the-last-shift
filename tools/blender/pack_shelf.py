"""Pack reviewed Poly Haven glTFs and their JPEGs without recoding."""
import base64
import json
import struct
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
ASSET = sys.argv[sys.argv.index("--") + 1] if "--" in sys.argv else "steel_frame_shelves_02"
if ASSET not in ("steel_frame_shelves_02", "cardboard_box_01", "CashRegister_01", "long_life_food", "flathead_screwdriver"):
    raise ValueError("Expected a reviewed Poly Haven model")
SOURCE = ROOT / "art_source/third_party" / ASSET
TARGET = ROOT / "assets/models" / (ASSET + ".glb")


def read_local(uri):
    path = (SOURCE / uri).resolve()
    if not path.is_relative_to(SOURCE.resolve()):
        raise ValueError(f"Unexpected external glTF reference {uri}")
    return path.read_bytes()


def chunk(kind, data, padding):
    data += padding * (-len(data) % 4)
    return struct.pack("<I4s", len(data), kind) + data


def pack_stock(model, source):
    """Reuse the reviewed shelf LOD indices with the vendor's original vertex attributes."""
    indices = json.loads((ROOT / "art_source/original/stock_indices.json").read_text())
    binary = bytearray()
    for node in model["nodes"]:
        primitive, = model["meshes"][node["mesh"]]["primitives"]
        for key in [*primitive["attributes"].values(), primitive["indices"]]:
            accessor = model["accessors"][key]
            view = model["bufferViews"][accessor["bufferView"]]
            start = view["byteOffset"]
            data = source[start:start + view["byteLength"]]
            if key == primitive["indices"] and node["name"] in indices:
                data = base64.b64decode(indices[node["name"]], validate=True)
                vertices = model["accessors"][primitive["attributes"]["POSITION"]]["count"]
                if len(data) % 6 or max(i for i, in struct.iter_unpack("<H", data)) >= vertices:
                    raise ValueError("Invalid shelf LOD")
                accessor["count"] = len(data) // 2
            binary.extend(bytes(-len(binary) % 4))
            view.update(byteOffset=len(binary), byteLength=len(data))
            binary.extend(data)
    return binary


def main():
    resolution = "2k" if ASSET == "CashRegister_01" else "1k"
    model = json.loads(read_local(f"{ASSET}_{resolution}.gltf"))
    if ASSET == "CashRegister_01":
        drawer, = [node for node in model["nodes"] if node["name"].endswith("_drawer")]
        drawer["translation"] = [0, 0, 0]
    buffer, = model["buffers"]
    binary = bytearray(read_local(buffer.pop("uri")))
    if len(binary) != buffer["byteLength"]:
        raise ValueError("Source geometry length mismatch")
    if ASSET == "long_life_food":
        binary = pack_stock(model, binary)
    for image in model["images"]:
        data = read_local(image.pop("uri"))
        if not data.startswith(b"\xff\xd8") or image["mimeType"] != "image/jpeg":
            raise ValueError("Expected an original JPEG")
        binary.extend(bytes(-len(binary) % 4))
        image["bufferView"] = len(model["bufferViews"])
        model["bufferViews"].append({"buffer": 0, "byteOffset": len(binary), "byteLength": len(data)})
        binary.extend(data)
    buffer["byteLength"] = len(binary)
    payload = chunk(b"JSON", json.dumps(model).encode(), b" ") + chunk(b"BIN\0", binary, b"\0")
    output = struct.pack("<4sII", b"glTF", 2, len(payload) + 12) + payload
    TARGET.parent.mkdir(exist_ok=True, parents=True)
    if TARGET.exists() and TARGET.read_bytes() != output:
        raise FileExistsError(f"Review existing asset before replacing {TARGET}")
    if not TARGET.exists():
        with TARGET.open("xb") as file:
            file.write(output)
    print(TARGET, len(output), "bytes")


if __name__ == "__main__":
    main()
