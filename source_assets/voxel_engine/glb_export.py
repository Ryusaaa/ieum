import json
import struct
from collections import defaultdict
from pathlib import Path
from typing import Dict, List, Set, Tuple

from voxel_engine.palette import RgbColor, rgb_to_linear_floats
from voxel_engine.scene import GridCoord, VoxelScene

GLB_MAGIC = 0x46546C67
GLB_VERSION = 2
CHUNK_JSON = 0x4E4F534A
CHUNK_BIN = 0x004E4942
HALF_VOXEL_METERS = 0.0625

Point3 = Tuple[float, float, float]
AxisCorners = List[Point3]


def _pad4(data: bytes, fill: bytes) -> bytes:
    rem = len(data) % 4
    if rem == 0:
        return data
    return data + (fill * (4 - rem))


def _quad_corners(
    dir_idx: int,
    s: int,
    u0: int,
    v0: int,
    w: int,
    h: int,
) -> Tuple[Point3, AxisCorners]:
    u1, v1 = u0 + w, v0 + h
    if dir_idx == 0:
        return (1.0, 0.0, 0.0), [
            (s + 1, v0, u1),
            (s + 1, v0, u0),
            (s + 1, v1, u0),
            (s + 1, v1, u1),
        ]
    if dir_idx == 1:
        return (-1.0, 0.0, 0.0), [
            (s, v0, u0),
            (s, v0, u1),
            (s, v1, u1),
            (s, v1, u0),
        ]
    if dir_idx == 2:
        return (0.0, 1.0, 0.0), [
            (u0, s + 1, v1),
            (u1, s + 1, v1),
            (u1, s + 1, v0),
            (u0, s + 1, v0),
        ]
    if dir_idx == 3:
        return (0.0, -1.0, 0.0), [
            (u0, s, v0),
            (u1, s, v0),
            (u1, s, v1),
            (u0, s, v1),
        ]
    if dir_idx == 4:
        return (0.0, 0.0, 1.0), [
            (u0, v0, s + 1),
            (u1, v0, s + 1),
            (u1, v1, s + 1),
            (u0, v1, s + 1),
        ]
    return (0.0, 0.0, -1.0), [
        (u1, v0, s),
        (u0, v0, s),
        (u0, v1, s),
        (u1, v1, s),
    ]


def _slice_key(dir_idx: int, x: int, y: int, z: int) -> Tuple[int, int, int]:
    if dir_idx in (0, 1):
        return x, z, y
    if dir_idx in (2, 3):
        return y, x, z
    return z, x, y


def _merge_rects(points: Set[Tuple[int, int]]) -> List[Tuple[int, int, int, int]]:
    rects: List[Tuple[int, int, int, int]] = []
    remaining = set(points)
    for u0, v0 in sorted(points):
        if (u0, v0) not in remaining:
            continue
        w = 1
        while (u0 + w, v0) in remaining:
            w += 1
        h = 1
        while all((u0 + du, v0 + h) in remaining for du in range(w)):
            h += 1
        for du in range(w):
            for dv in range(h):
                remaining.remove((u0 + du, v0 + dv))
        rects.append((u0, v0, w, h))
    return rects


def _collect_greedy_quads(
    cells: Dict[GridCoord, RgbColor],
) -> List[Tuple[Point3, AxisCorners, RgbColor]]:
    normals: List[GridCoord] = [
        (1, 0, 0),
        (-1, 0, 0),
        (0, 1, 0),
        (0, -1, 0),
        (0, 0, 1),
        (0, 0, -1),
    ]
    quads: List[Tuple[Point3, AxisCorners, RgbColor]] = []
    for dir_idx, (nx, ny, nz) in enumerate(normals):
        buckets: Dict[Tuple[int, RgbColor], Set[Tuple[int, int]]] = defaultdict(set)
        for (x, y, z), color in cells.items():
            if (x + nx, y + ny, z + nz) in cells:
                continue
            s, u, v = _slice_key(dir_idx, x, y, z)
            buckets[(s, color)].add((u, v))
        for (s, color), pts in buckets.items():
            for u0, v0, w, h in _merge_rects(pts):
                normal, corners = _quad_corners(dir_idx, s, u0, v0, w, h)
                quads.append((normal, corners, color))
    return quads


def _build_mesh_buffers(
    cells: Dict[GridCoord, RgbColor],
    unit_scale: float,
) -> tuple[bytes, bytes, bytes, bytes, int, int, List[float], List[float]]:
    xs = [x for x, _, _ in cells]
    ys = [y for _, y, _ in cells]
    zs = [z for _, _, z in cells]
    cx = (min(xs) + max(xs) + 1) * 0.5
    base_y = float(min(ys))
    cz = (min(zs) + max(zs) + 1) * 0.5

    pos_buf = bytearray()
    norm_buf = bytearray()
    col_buf = bytearray()
    idx_buf = bytearray()
    min_pos = [float("inf"), float("inf"), float("inf")]
    max_pos = [float("-inf"), float("-inf"), float("-inf")]
    vert_count = 0
    idx_count = 0

    for normal, corners, color in _collect_greedy_quads(cells):
        lin = rgb_to_linear_floats(color)
        base_v = vert_count
        for ox, oy, oz in corners:
            px = (ox - cx) * unit_scale
            py = (oy - base_y) * unit_scale
            pz = (oz - cz) * unit_scale
            min_pos[0] = min(min_pos[0], px)
            min_pos[1] = min(min_pos[1], py)
            min_pos[2] = min(min_pos[2], pz)
            max_pos[0] = max(max_pos[0], px)
            max_pos[1] = max(max_pos[1], py)
            max_pos[2] = max(max_pos[2], pz)
            pos_buf += struct.pack("<3f", px, py, pz)
            norm_buf += struct.pack("<3f", *normal)
            col_buf += struct.pack("<4f", *lin)
            vert_count += 1
        idx_buf += struct.pack(
            "<6I",
            base_v,
            base_v + 1,
            base_v + 2,
            base_v,
            base_v + 2,
            base_v + 3,
        )
        idx_count += 6

    return (
        bytes(pos_buf),
        bytes(norm_buf),
        bytes(col_buf),
        bytes(idx_buf),
        vert_count,
        idx_count,
        min_pos,
        max_pos,
    )


def export_scene_to_glb(
    scene: VoxelScene,
    output_path: Path,
    unit_scale: float = HALF_VOXEL_METERS,
) -> int:
    cells = scene.expand_half_voxels()
    if not cells:
        raise ValueError(f"Empty VoxelScene: {scene.name}")

    pos_b, norm_b, col_b, idx_b, vert_n, idx_n, min_p, max_p = _build_mesh_buffers(
        cells,
        unit_scale,
    )
    off_pos = 0
    off_norm = len(pos_b)
    off_col = off_norm + len(norm_b)
    off_idx = off_col + len(col_b)
    bin_chunk = _pad4(pos_b + norm_b + col_b + idx_b, b"\x00")

    gltf = {
        "asset": {"version": "2.0", "generator": "ieum-voxel-engine"},
        "scene": 0,
        "scenes": [{"nodes": [0]}],
        "nodes": [{"name": scene.name, "mesh": 0}],
        "materials": [
            {
                "name": "voxel_matte_clay",
                "doubleSided": False,
                "pbrMetallicRoughness": {
                    "baseColorFactor": [1.0, 1.0, 1.0, 1.0],
                    "metallicFactor": 0.0,
                    "roughnessFactor": 0.85,
                },
            }
        ],
        "meshes": [
            {
                "name": scene.name,
                "primitives": [
                    {
                        "attributes": {"POSITION": 0, "NORMAL": 1, "COLOR_0": 2},
                        "indices": 3,
                        "material": 0,
                    }
                ],
            }
        ],
        "buffers": [{"byteLength": len(bin_chunk)}],
        "bufferViews": [
            {"buffer": 0, "byteOffset": off_pos, "byteLength": len(pos_b), "target": 34962},
            {"buffer": 0, "byteOffset": off_norm, "byteLength": len(norm_b), "target": 34962},
            {"buffer": 0, "byteOffset": off_col, "byteLength": len(col_b), "target": 34962},
            {"buffer": 0, "byteOffset": off_idx, "byteLength": len(idx_b), "target": 34963},
        ],
        "accessors": [
            {
                "bufferView": 0,
                "componentType": 5126,
                "count": vert_n,
                "type": "VEC3",
                "min": min_p,
                "max": max_p,
            },
            {"bufferView": 1, "componentType": 5126, "count": vert_n, "type": "VEC3"},
            {"bufferView": 2, "componentType": 5126, "count": vert_n, "type": "VEC4"},
            {"bufferView": 3, "componentType": 5125, "count": idx_n, "type": "SCALAR"},
        ],
    }

    json_chunk = _pad4(json.dumps(gltf, separators=(",", ":")).encode("utf-8"), b" ")
    total_len = 12 + 8 + len(json_chunk) + 8 + len(bin_chunk)

    output_path.parent.mkdir(parents=True, exist_ok=True)
    with output_path.open("wb") as handle:
        handle.write(struct.pack("<3I", GLB_MAGIC, GLB_VERSION, total_len))
        handle.write(struct.pack("<2I", len(json_chunk), CHUNK_JSON))
        handle.write(json_chunk)
        handle.write(struct.pack("<2I", len(bin_chunk), CHUNK_BIN))
        handle.write(bin_chunk)
    return idx_n // 3


def validate_glb(path: Path) -> Dict[str, object]:
    raw = path.read_bytes()
    magic, version, total_len = struct.unpack("<3I", raw[:12])
    if magic != GLB_MAGIC or version != GLB_VERSION or total_len != len(raw):
        raise ValueError(f"Invalid GLB header in {path}")
    json_len, json_type = struct.unpack("<2I", raw[12:20])
    if json_type != CHUNK_JSON:
        raise ValueError("Missing JSON chunk")
    doc = json.loads(raw[20 : 20 + json_len].decode("utf-8"))
    bin_offset = 20 + json_len
    bin_len, bin_type = struct.unpack("<2I", raw[bin_offset : bin_offset + 8])
    if bin_type != CHUNK_BIN or bin_len != doc["buffers"][0]["byteLength"]:
        raise ValueError("Invalid BIN chunk length")
    return doc
