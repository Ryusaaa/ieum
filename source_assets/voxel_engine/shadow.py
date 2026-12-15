import math

from PIL import Image, ImageDraw, ImageFilter

from voxel_engine.camera import OrthographicCamera
from voxel_engine.render_settings import ShadowSettings
from voxel_engine.scene import VoxelScene

FLOOR_SQUARE = ((0, 0), (1, 0), (1, 1), (0, 1))
TRANSPARENT_ALPHA = 0
SHADOW_MASK_FILL = 255


def column_heights(scene: VoxelScene, floor_z: int) -> dict[tuple[int, int], int]:
    heights: dict[tuple[int, int], int] = {}
    for x, y, z in scene:
        heights[(x, y)] = max(heights.get((x, y), 0), z + 1 - floor_z)
    return heights


def world_shadow_direction(
    camera: OrthographicCamera, settings: ShadowSettings
) -> tuple[float, float]:
    cos_yaw, sin_yaw = math.cos(camera.yaw), math.sin(camera.yaw)
    screen_x, screen_y = settings.screen_direction
    return screen_x * cos_yaw + screen_y * sin_yaw, -screen_x * sin_yaw + screen_y * cos_yaw


def draw_shadow_mask(
    scene: VoxelScene, camera: OrthographicCamera, settings: ShadowSettings
) -> Image.Image:
    mask = Image.new("L", (camera.canvas_size, camera.canvas_size), TRANSPARENT_ALPHA)
    draw = ImageDraw.Draw(mask)
    direction_x, direction_y = world_shadow_direction(camera, settings)
    floor_z = camera.floor_z
    for (x, y), height in column_heights(scene, floor_z).items():
        length = settings.length_per_height * height
        for step in range(settings.sample_steps + 1):
            distance = length * step / settings.sample_steps
            offset_x, offset_y = direction_x * distance, direction_y * distance
            polygon = [
                camera.to_pixel((x + a + offset_x, y + b + offset_y, floor_z))
                for a, b in FLOOR_SQUARE
            ]
            draw.polygon(polygon, fill=SHADOW_MASK_FILL)
    return mask


def render_cast_shadow(
    scene: VoxelScene, camera: OrthographicCamera, settings: ShadowSettings
) -> Image.Image:
    mask = draw_shadow_mask(scene, camera, settings)
    mask = mask.filter(ImageFilter.GaussianBlur(camera.scale * settings.blur_ratio))
    mask = mask.point(lambda value: int(value * settings.opacity))
    shadow = Image.new("RGBA", mask.size, (*settings.rgb, TRANSPARENT_ALPHA))
    shadow.putalpha(mask)
    return shadow
