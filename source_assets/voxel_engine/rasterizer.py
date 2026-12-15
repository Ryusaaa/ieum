from collections.abc import Iterator

from PIL import Image, ImageDraw

from voxel_engine.camera import OrthographicCamera
from voxel_engine.color import darken, hex_to_rgb
from voxel_engine.render_settings import RenderSettings
from voxel_engine.scene import Material, Palette, Voxel, VoxelScene

CUBE_FACES: dict[Voxel, list[Voxel]] = {
    (1, 0, 0): [(1, 0, 0), (1, 1, 0), (1, 1, 1), (1, 0, 1)],
    (-1, 0, 0): [(0, 0, 0), (0, 1, 0), (0, 1, 1), (0, 0, 1)],
    (0, 1, 0): [(0, 1, 0), (1, 1, 0), (1, 1, 1), (0, 1, 1)],
    (0, -1, 0): [(0, 0, 0), (1, 0, 0), (1, 0, 1), (0, 0, 1)],
    (0, 0, 1): [(0, 0, 1), (1, 0, 1), (1, 1, 1), (0, 1, 1)],
}
BACKFACE_TOLERANCE = 1e-6
LEFT_FACE_LIMIT = 0.001
TRANSPARENT = (0, 0, 0, 0)
OPAQUE = 255


def painter_order(
    scene: VoxelScene, camera: OrthographicCamera, voxel_scale: float = 1.0
) -> list[Voxel]:
    half = 0.5 * voxel_scale
    return sorted(
        scene,
        key=lambda v: (
            -camera.project(
                (v[0] * voxel_scale + half, v[1] * voxel_scale + half, v[2] * voxel_scale + half)
            )[2]
        ),
    )


def exposed_faces(
    scene: VoxelScene, voxel: Voxel, camera: OrthographicCamera
) -> Iterator[tuple[Voxel, list[Voxel]]]:
    x, y, z = voxel
    for normal, corners in CUBE_FACES.items():
        if (x + normal[0], y + normal[1], z + normal[2]) in scene:
            continue
        if camera.faces_viewer(normal, BACKFACE_TOLERANCE):
            yield normal, corners


def face_tone(material: Material, normal: Voxel, camera: OrthographicCamera) -> str:
    if normal[2] > 0:
        return material.top
    rotated_x, _, _ = camera.rotate_normal(normal)
    return material.left if rotated_x <= LEFT_FACE_LIMIT else material.right


def edge_width(camera: OrthographicCamera, settings: RenderSettings) -> int:
    return max(settings.min_edge_width, int(camera.scale * settings.edge_width_ratio))


def corner_position(voxel: Voxel, corner: Voxel, scale: float = 1.0) -> tuple[float, float, float]:
    return (
        (voxel[0] + corner[0]) * scale,
        (voxel[1] + corner[1]) * scale,
        (voxel[2] + corner[2]) * scale,
    )


def draw_voxel_faces(
    draw: ImageDraw.ImageDraw,
    scene: VoxelScene,
    voxel: Voxel,
    camera: OrthographicCamera,
    voxel_scale: float,
    width: int,
    fill: tuple[int, int, int, int],
    outline: tuple[int, int, int, int],
) -> None:
    for _, corners in exposed_faces(scene, voxel, camera):
        polygon = [camera.to_pixel(corner_position(voxel, c, voxel_scale)) for c in corners]
        draw.polygon(polygon, fill=fill, outline=outline, width=width)


def render_voxels(
    scene: VoxelScene,
    palette: Palette,
    camera: OrthographicCamera,
    settings: RenderSettings,
    voxel_scale: float = 1.0,
) -> Image.Image:
    image = Image.new("RGBA", (settings.canvas_size, settings.canvas_size), TRANSPARENT)
    draw = ImageDraw.Draw(image)
    width = max(1, int(edge_width(camera, settings) * voxel_scale))
    for voxel in painter_order(scene, camera, voxel_scale):
        material = palette[scene[voxel]]
        for normal, corners in exposed_faces(scene, voxel, camera):
            rgb = hex_to_rgb(face_tone(material, normal, camera))
            outline = darken(rgb, settings.edge_darkening)
            polygon = [camera.to_pixel(corner_position(voxel, c, voxel_scale)) for c in corners]
            draw.polygon(polygon, fill=(*rgb, OPAQUE), outline=(*outline, OPAQUE), width=width)
    return image


def render_masked_voxels(
    scene: VoxelScene,
    occluder: VoxelScene,
    palette: Palette,
    camera: OrthographicCamera,
    settings: RenderSettings,
    voxel_scale: float = 1.0,
) -> Image.Image:
    combined: VoxelScene = {**occluder, **scene}
    image = Image.new("RGBA", (settings.canvas_size, settings.canvas_size), TRANSPARENT)
    draw = ImageDraw.Draw(image)
    width = max(1, int(edge_width(camera, settings) * voxel_scale))
    for voxel in painter_order(combined, camera, voxel_scale):
        if voxel not in scene:
            draw_voxel_faces(
                draw, combined, voxel, camera, voxel_scale, width, TRANSPARENT, TRANSPARENT
            )
            continue
        material = palette[scene[voxel]]
        for normal, corners in exposed_faces(combined, voxel, camera):
            rgb = hex_to_rgb(face_tone(material, normal, camera))
            outline = darken(rgb, settings.edge_darkening)
            polygon = [camera.to_pixel(corner_position(voxel, c, voxel_scale)) for c in corners]
            draw.polygon(polygon, fill=(*rgb, OPAQUE), outline=(*outline, OPAQUE), width=width)
    return image
