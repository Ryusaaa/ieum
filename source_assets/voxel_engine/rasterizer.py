from typing import Dict, List, Tuple

from PIL import Image, ImageDraw

from voxel_engine.camera import CameraConfig, project_point
from voxel_engine.palette import BrandColors, RgbColor, face_shades, shade_rgb
from voxel_engine.scene import GridCoord, VoxelScene

MARGIN_RATIO = 0.08
SUPERSAMPLE = 2
SHADOW_ALPHA = 44
HALF_DEPTH_BIAS = 0.08

FaceDef = Tuple[GridCoord, List[Tuple[float, float, float]], int]

CUBE_FACES: List[FaceDef] = [
    ((0, 1, 0), [(0, 1, 0), (1, 1, 0), (1, 1, 1), (0, 1, 1)], 0),
    ((0, 0, 1), [(0, 0, 1), (1, 0, 1), (1, 1, 1), (0, 1, 1)], 1),
    ((-1, 0, 0), [(0, 0, 0), (0, 0, 1), (0, 1, 1), (0, 1, 0)], 1),
    ((1, 0, 0), [(1, 0, 0), (1, 1, 0), (1, 1, 1), (1, 0, 1)], 2),
    ((0, 0, -1), [(0, 0, 0), (0, 1, 0), (1, 1, 0), (1, 0, 0)], 2),
]


def _append_box_bounds(
    bx: float,
    by: float,
    bz: float,
    step: float,
    camera: CameraConfig,
    xs: List[float],
    ys: List[float],
) -> None:
    for dx in (0.0, step):
        for dy in (0.0, step):
            for dz in (0.0, step):
                px, py, _ = project_point(bx + dx, by + dy, bz + dz, camera)
                xs.append(px)
                ys.append(py)


def _scene_bounds(
    cells: Dict[GridCoord, RgbColor],
    half_cells: Dict[GridCoord, RgbColor],
    camera: CameraConfig,
) -> Tuple[float, float, float, float, int]:
    xs: List[float] = []
    ys: List[float] = []
    min_y = min(y for _, y, _ in cells)
    for x, y, z in cells:
        _append_box_bounds(float(x), float(y), float(z), 1.0, camera, xs, ys)
    for hx, hy, hz in half_cells:
        _append_box_bounds(hx * 0.5, hy * 0.5, hz * 0.5, 0.5, camera, xs, ys)
    return min(xs), max(xs), min(ys), max(ys), min_y


def _append_full_faces(
    cells: Dict[GridCoord, RgbColor],
    camera: CameraConfig,
    faces: List[Tuple[float, List[Tuple[float, float]], RgbColor, RgbColor]],
) -> None:
    for (x, y, z), color in cells.items():
        shades = face_shades(color)
        for (nx, ny, nz), corners, shade_idx in CUBE_FACES:
            if (x + nx, y + ny, z + nz) in cells:
                continue
            pts_2d: List[Tuple[float, float]] = []
            depth_sum = 0.0
            for cx, cy, cz in corners:
                px, py, depth = project_point(x + cx, y + cy, z + cz, camera)
                pts_2d.append((px, py))
                depth_sum += depth
            fill = shades[shade_idx]
            edge = shade_rgb(fill, 0.88)
            faces.append((depth_sum / 4.0, pts_2d, fill, edge))


def _append_half_faces(
    cells: Dict[GridCoord, RgbColor],
    half_cells: Dict[GridCoord, RgbColor],
    all_half_cells: Dict[GridCoord, RgbColor],
    camera: CameraConfig,
    faces: List[Tuple[float, List[Tuple[float, float]], RgbColor, RgbColor]],
) -> None:
    for (hx, hy, hz), color in half_cells.items():
        shades = face_shades(color)
        parent = (hx // 2, hy // 2, hz // 2)
        in_parent = parent in cells
        for (nx, ny, nz), corners, shade_idx in CUBE_FACES:
            if (hx + nx, hy + ny, hz + nz) in all_half_cells:
                continue
            pts_2d: List[Tuple[float, float]] = []
            depth_sum = 0.0
            for cx, cy, cz in corners:
                px, py, depth = project_point(
                    (hx + cx) * 0.5,
                    (hy + cy) * 0.5,
                    (hz + cz) * 0.5,
                    camera,
                )
                pts_2d.append((px, py))
                if in_parent:
                    _, _, p_depth = project_point(
                        parent[0] + cx,
                        parent[1] + cy,
                        parent[2] + cz,
                        camera,
                    )
                    depth_sum += p_depth
                else:
                    depth_sum += depth
            bias = 0.02 if in_parent else HALF_DEPTH_BIAS
            fill = shades[shade_idx]
            edge = shade_rgb(fill, 0.94)
            faces.append((depth_sum / 4.0 + bias, pts_2d, fill, edge))


def _collect_visible_faces(
    cells: Dict[GridCoord, RgbColor],
    half_cells: Dict[GridCoord, RgbColor],
    all_half_cells: Dict[GridCoord, RgbColor],
    camera: CameraConfig,
) -> List[Tuple[float, List[Tuple[float, float]], RgbColor, RgbColor]]:
    faces: List[Tuple[float, List[Tuple[float, float]], RgbColor, RgbColor]] = []
    _append_full_faces(cells, camera, faces)
    _append_half_faces(cells, half_cells, all_half_cells, camera, faces)
    faces.sort(key=lambda item: item[0])
    return faces


def render_scene(
    scene: VoxelScene,
    camera: CameraConfig,
    canvas_size: int = 512,
    fixed_bounds: Tuple[float, float, float, float, int] | None = None,
) -> Image.Image:
    cells = scene.expand_voxels()
    if not cells:
        return Image.new("RGBA", (canvas_size, canvas_size), (0, 0, 0, 0))
    half_cells = scene.expand_half_only()
    all_half_cells = scene.expand_half_voxels()

    hi_size = canvas_size * SUPERSAMPLE
    img = Image.new("RGBA", (hi_size, hi_size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    min_x, max_x, min_y, max_y, ground_y = (
        fixed_bounds if fixed_bounds is not None else _scene_bounds(cells, half_cells, camera)
    )
    span = max(max_x - min_x, max_y - min_y, 1.0)
    usable = hi_size * (1.0 - 2.0 * MARGIN_RATIO)
    fit = usable / span
    cx = (min_x + max_x) * 0.5
    cy = (min_y + max_y) * 0.5
    half = hi_size * 0.5

    gx_vals = [x for x, y, _ in cells if y == ground_y] or [x for x, _, _ in cells]
    gz_vals = [z for _, y, z in cells if y == ground_y] or [z for _, _, z in cells]
    s_corners = [
        project_point(min(gx_vals) + 0.1, ground_y, min(gz_vals) + 0.1, camera),
        project_point(max(gx_vals) + 1.2, ground_y, min(gz_vals) + 0.1, camera),
        project_point(max(gx_vals) + 1.2, ground_y, max(gz_vals) + 1.2, camera),
        project_point(min(gx_vals) + 0.1, ground_y, max(gz_vals) + 1.2, camera),
    ]
    shadow_poly = [
        (half + (px - cx) * fit + 6, half + (py - cy) * fit + 8)
        for px, py, _ in s_corners
    ]
    draw.polygon(shadow_poly, fill=(*BrandColors.INK, SHADOW_ALPHA))

    for _, pts, fill, edge in _collect_visible_faces(cells, half_cells, all_half_cells, camera):
        mapped = [(half + (px - cx) * fit, half + (py - cy) * fit) for px, py in pts]
        draw.polygon(mapped, fill=(*fill, 255), outline=(*edge, 255))

    return img.resize((canvas_size, canvas_size), Image.Resampling.LANCZOS)


def compute_shared_bounds(
    scenes: List[VoxelScene],
    camera: CameraConfig,
) -> Tuple[float, float, float, float, int]:
    all_min_x: List[float] = []
    all_max_x: List[float] = []
    all_min_y: List[float] = []
    all_max_y: List[float] = []
    min_ground_y: List[int] = []
    for scene in scenes:
        cells = scene.expand_voxels()
        if not cells:
            continue
        bx0, bx1, by0, by1, gy = _scene_bounds(cells, scene.expand_half_only(), camera)
        all_min_x.append(bx0)
        all_max_x.append(bx1)
        all_min_y.append(by0)
        all_max_y.append(by1)
        min_ground_y.append(gy)
    return (
        min(all_min_x),
        max(all_max_x),
        min(all_min_y),
        max(all_max_y),
        min(min_ground_y),
    )
