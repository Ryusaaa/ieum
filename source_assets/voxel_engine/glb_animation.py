import json
import math
import struct
from dataclasses import dataclass
from pathlib import Path
from typing import Dict, List, Optional, Tuple

from voxel_engine.glb_export import (
    CHUNK_BIN,
    CHUNK_JSON,
    GLB_MAGIC,
    GLB_VERSION,
    HALF_VOXEL_METERS,
    _collect_greedy_quads,
    _pad4,
)
from voxel_engine.palette import rgb_to_linear_floats
from voxel_engine.scene import VoxelScene

Vec3 = Tuple[float, float, float]
Quat = Tuple[float, float, float, float]


@dataclass(frozen=True)
class GlbPart:
    name: str
    scene: Optional[VoxelScene]
    pivot_half: Vec3
    parent: Optional[str] = None


@dataclass(frozen=True)
class GlbTrack:
    part_name: str
    path: str
    times: Tuple[float, ...]
    values: Tuple[Tuple[float, ...], ...]


@dataclass(frozen=True)
class GlbClip:
    name: str
    tracks: Tuple[GlbTrack, ...]


@dataclass(frozen=True)
class AnimatedGlbSpec:
    name: str
    parts: Tuple[GlbPart, ...]
    clips: Tuple[GlbClip, ...]


def axis_angle_quat(ax: float, ay: float, az: float, deg: float) -> Quat:
    length = math.sqrt(ax * ax + ay * ay + az * az) or 1.0
    half = math.radians(deg) * 0.5
    s = math.sin(half) / length
    return (ax * s, ay * s, az * s, math.cos(half))


def _build_part_mesh(
    scene: VoxelScene,
    pivot_half: Vec3,
    unit_scale: float,
    bin_buf: bytearray,
    buffer_views: List[Dict[str, object]],
    accessors: List[Dict[str, object]],
    mesh_index: int,
) -> tuple[Dict[str, object], int]:
    cells = scene.expand_half_voxels()
    quads = _collect_greedy_quads(cells)
    pos_b, norm_b, col_b, idx_b = bytearray(), bytearray(), bytearray(), bytearray()
    min_p = [float("inf"), float("inf"), float("inf")]
    max_p = [float("-inf"), float("-inf"), float("-inf")]
    px0, py0, pz0 = pivot_half
    vert_n = 0
    for normal, corners, color in quads:
        lin = rgb_to_linear_floats(color)
        base_v = vert_n
        for ox, oy, oz in corners:
            vx = (ox - px0) * unit_scale
            vy = (oy - py0) * unit_scale
            vz = (oz - pz0) * unit_scale
            min_p[0], max_p[0] = min(min_p[0], vx), max(max_p[0], vx)
            min_p[1], max_p[1] = min(min_p[1], vy), max(max_p[1], vy)
            min_p[2], max_p[2] = min(min_p[2], vz), max(max_p[2], vz)
            pos_b += struct.pack("<3f", vx, vy, vz)
            norm_b += struct.pack("<3f", *normal)
            col_b += struct.pack("<4f", *lin)
            vert_n += 1
        idx_b += struct.pack("<6I", base_v, base_v + 1, base_v + 2, base_v, base_v + 2, base_v + 3)

    acc_base = len(accessors)
    for chunk, target, comp_type, acc_type, count in (
        (pos_b, 34962, 5126, "VEC3", vert_n),
        (norm_b, 34962, 5126, "VEC3", vert_n),
        (col_b, 34962, 5126, "VEC4", vert_n),
        (idx_b, 34963, 5125, "SCALAR", len(quads) * 6),
    ):
        offset = len(bin_buf)
        bin_buf += chunk
        bv_idx = len(buffer_views)
        buffer_views.append({"buffer": 0, "byteOffset": offset, "byteLength": len(chunk), "target": target})
        acc: Dict[str, object] = {"bufferView": bv_idx, "componentType": comp_type, "count": count, "type": acc_type}
        if acc_type == "VEC3" and target == 34962 and len(accessors) == acc_base:
            acc["min"] = min_p
            acc["max"] = max_p
        accessors.append(acc)

    mesh = {
        "name": f"mesh_{mesh_index}",
        "primitives": [
            {
                "attributes": {"POSITION": acc_base, "NORMAL": acc_base + 1, "COLOR_0": acc_base + 2},
                "indices": acc_base + 3,
                "material": 0,
            }
        ],
    }
    return mesh, len(quads) * 2


def _append_scalar_accessor(
    values: Tuple[float, ...],
    bin_buf: bytearray,
    buffer_views: List[Dict[str, object]],
    accessors: List[Dict[str, object]],
) -> int:
    offset = len(bin_buf)
    for t in values:
        bin_buf += struct.pack("<f", t)
    bv_idx = len(buffer_views)
    buffer_views.append({"buffer": 0, "byteOffset": offset, "byteLength": len(values) * 4})
    acc_idx = len(accessors)
    accessors.append(
        {
            "bufferView": bv_idx,
            "componentType": 5126,
            "count": len(values),
            "type": "SCALAR",
            "min": [min(values)],
            "max": [max(values)],
        }
    )
    return acc_idx


def _append_vec_accessor(
    values: Tuple[Tuple[float, ...], ...],
    acc_type: str,
    bin_buf: bytearray,
    buffer_views: List[Dict[str, object]],
    accessors: List[Dict[str, object]],
) -> int:
    offset = len(bin_buf)
    width = 4 if acc_type == "VEC4" else 3
    fmt = "<4f" if width == 4 else "<3f"
    for item in values:
        bin_buf += struct.pack(fmt, *item)
    bv_idx = len(buffer_views)
    buffer_views.append({"buffer": 0, "byteOffset": offset, "byteLength": len(values) * width * 4})
    acc_idx = len(accessors)
    accessors.append({"bufferView": bv_idx, "componentType": 5126, "count": len(values), "type": acc_type})
    return acc_idx


def part_local_translation(
    parts: Tuple[GlbPart, ...],
    part_name: str,
    unit_scale: float = HALF_VOXEL_METERS,
) -> Vec3:
    part_map = {part.name: part for part in parts}
    part = part_map[part_name]
    if part.parent is None:
        return (0.0, 0.0, 0.0)
    px, py, pz = part.pivot_half
    p_px, p_py, p_pz = part_map[part.parent].pivot_half
    return (
        (px - p_px) * unit_scale,
        (py - p_py) * unit_scale,
        (pz - p_pz) * unit_scale,
    )


def _build_nodes(
    parts: Tuple[GlbPart, ...],
    unit_scale: float,
    bin_buf: bytearray,
    buffer_views: List[Dict[str, object]],
    accessors: List[Dict[str, object]],
) -> tuple[List[Dict[str, object]], List[Dict[str, object]], Dict[str, int], int, int]:
    idx_map = {part.name: idx for idx, part in enumerate(parts)}
    nodes: List[Dict[str, object]] = []
    meshes: List[Dict[str, object]] = []
    total_tris = 0
    root_idx = 0

    for idx, part in enumerate(parts):
        node: Dict[str, object] = {"name": part.name}
        if part.parent is None:
            root_idx = idx
        tx, ty, tz = part_local_translation(parts, part.name, unit_scale)
        node["translation"] = [tx, ty, tz]
        if part.scene is not None and part.scene.boxes:
            mesh, tris = _build_part_mesh(
                part.scene,
                part.pivot_half,
                unit_scale,
                bin_buf,
                buffer_views,
                accessors,
                len(meshes),
            )
            node["mesh"] = len(meshes)
            meshes.append(mesh)
            total_tris += tris
        nodes.append(node)

    for idx, part in enumerate(parts):
        if part.parent is not None:
            parent_node = nodes[idx_map[part.parent]]
            children = parent_node.setdefault("children", [])
            if isinstance(children, list):
                children.append(idx)

    return nodes, meshes, idx_map, root_idx, total_tris


def _build_animations(
    clips: Tuple[GlbClip, ...],
    idx_map: Dict[str, int],
    bin_buf: bytearray,
    buffer_views: List[Dict[str, object]],
    accessors: List[Dict[str, object]],
) -> List[Dict[str, object]]:
    animations: List[Dict[str, object]] = []
    for clip in clips:
        samplers: List[Dict[str, object]] = []
        channels: List[Dict[str, object]] = []
        for track in clip.tracks:
            in_acc = _append_scalar_accessor(track.times, bin_buf, buffer_views, accessors)
            acc_type = "VEC4" if track.path == "rotation" else "VEC3"
            out_acc = _append_vec_accessor(track.values, acc_type, bin_buf, buffer_views, accessors)
            sampler_idx = len(samplers)
            samplers.append({"input": in_acc, "interpolation": "LINEAR", "output": out_acc})
            channels.append({"sampler": sampler_idx, "target": {"node": idx_map[track.part_name], "path": track.path}})
        animations.append({"name": clip.name, "samplers": samplers, "channels": channels})
    return animations


def export_animated_glb(
    spec: AnimatedGlbSpec,
    output_path: Path,
    unit_scale: float = HALF_VOXEL_METERS,
) -> tuple[int, List[str]]:
    bin_buf = bytearray()
    buffer_views: List[Dict[str, object]] = []
    accessors: List[Dict[str, object]] = []

    nodes, meshes, idx_map, root_idx, total_tris = _build_nodes(
        spec.parts,
        unit_scale,
        bin_buf,
        buffer_views,
        accessors,
    )
    animations = _build_animations(spec.clips, idx_map, bin_buf, buffer_views, accessors)
    padded_bin = _pad4(bytes(bin_buf), b"\x00")

    gltf: Dict[str, object] = {
        "asset": {"version": "2.0", "generator": "ieum-voxel-engine"},
        "scene": 0,
        "scenes": [{"nodes": [root_idx]}],
        "nodes": nodes,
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
        "meshes": meshes,
        "animations": animations,
        "buffers": [{"byteLength": len(padded_bin)}],
        "bufferViews": buffer_views,
        "accessors": accessors,
    }

    json_chunk = _pad4(json.dumps(gltf, separators=(",", ":")).encode("utf-8"), b" ")
    total_len = 12 + 8 + len(json_chunk) + 8 + len(padded_bin)

    output_path.parent.mkdir(parents=True, exist_ok=True)
    with output_path.open("wb") as handle:
        handle.write(struct.pack("<3I", GLB_MAGIC, GLB_VERSION, total_len))
        handle.write(struct.pack("<2I", len(json_chunk), CHUNK_JSON))
        handle.write(json_chunk)
        handle.write(struct.pack("<2I", len(padded_bin), CHUNK_BIN))
        handle.write(padded_bin)
    return total_tris, [clip.name for clip in spec.clips]
