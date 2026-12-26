"""Repack the verified Poly Haven glTF and its three JPEGs without recoding."""
import json
import struct
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
ASSET = sys.argv[sys.argv.index("--") + 1] if "--" in sys.argv else "steel_frame_shelves_02"
if ASSET not in ("steel_frame_shelves_02", "cardboard_box_01"):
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


def main():
    model = json.loads(read_local(ASSET + "_1k.gltf"))
    buffer, = model["buffers"]
    binary = bytearray(read_local(buffer.pop("uri")))
    if len(binary) != buffer["byteLength"]:
        raise ValueError("Source geometry length mismatch")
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
