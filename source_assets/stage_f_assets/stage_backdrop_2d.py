from pathlib import Path
from typing import Tuple

import numpy as np
from PIL import Image, ImageDraw

from voxel_engine.palette import BrandColors

BG_WIDTH = 1024
BG_HEIGHT = 640
PIXEL_STEP = 16
SKY_ZENITH = BrandColors.NIGHT
SKY_MIDDLE = BrandColors.NIGHT_SURFACE
SKY_HORIZON = BrandColors.INDIGO_TOP
SKY_GLOW = BrandColors.GOLD
SILHOUETTE = BrandColors.INDIGO_RIGHT
FAR_RIDGE_FILL = BrandColors.INDIGO_LEFT
FAR_RIDGE_RIM = BrandColors.INDIGO_TOP
NEAR_RIDGE_FILL = BrandColors.INDIGO_RIGHT
NEAR_RIDGE_RIM = BrandColors.INDIGO_LEFT
CLOUD_SHADOW = BrandColors.INDIGO_LEFT


def _build_twilight_sky(width: int, height: int) -> Image.Image:
    y = np.linspace(0.0, 1.0, height, dtype=np.float32)[:, None]
    x = np.linspace(0.0, 1.0, width, dtype=np.float32)[None, :]

    top = np.array(SKY_ZENITH, dtype=np.float32)
    mid = np.array(SKY_MIDDLE, dtype=np.float32)
    low = np.array(SKY_HORIZON, dtype=np.float32)
    warm = np.array(SKY_GLOW, dtype=np.float32)

    t1 = np.clip(y / 0.52, 0.0, 1.0)[..., None]
    t2 = np.clip((y - 0.52) / 0.48, 0.0, 1.0)[..., None]
    sky = np.where(
        y[..., None] < 0.52,
        top * (1.0 - t1) + mid * t1,
        mid * (1.0 - t2) + low * t2,
    )

    glow = np.exp(-(((x - 0.5) / 0.36) ** 2 + ((y - 0.78) / 0.24) ** 2))
    sky = sky * (1.0 - glow[..., None] * 0.42) + warm * (glow[..., None] * 0.42)

    rgba = np.zeros((height, width, 4), dtype=np.uint8)
    rgba[:, :, :3] = np.clip(sky, 0, 255).astype(np.uint8)
    rgba[:, :, 3] = 255
    return Image.fromarray(rgba, mode="RGBA")


def _draw_voxel_ridge(
    draw: ImageDraw.ImageDraw,
    width: int,
    height: int,
    heights_grid: Tuple[int, ...],
    base_y: int,
    fill: Tuple[int, int, int, int],
    rim: Tuple[int, int, int, int],
) -> None:
    cols = len(heights_grid)
    col_w = width // cols + 1
    for idx, h_units in enumerate(heights_grid):
        x0 = idx * col_w
        y0 = base_y - h_units * PIXEL_STEP
        draw.rectangle((x0, y0, x0 + col_w, height), fill=fill)
        draw.rectangle((x0, y0, x0 + col_w, y0 + 5), fill=rim)


def _draw_hanok_horizon_silhouettes(draw: ImageDraw.ImageDraw) -> None:
    roof_dark = (*SILHOUETTE, 235)
    window_gold = (*BrandColors.GOLD, 215)
    draw.rectangle((144, 466, 240, 520), fill=roof_dark)
    draw.rectangle((128, 456, 256, 470), fill=roof_dark)
    draw.rectangle((120, 448, 144, 458), fill=roof_dark)
    draw.rectangle((240, 448, 264, 458), fill=roof_dark)
    draw.rectangle((176, 482, 208, 502), fill=window_gold)

    draw.rectangle((778, 446, 810, 512), fill=roof_dark)
    draw.rectangle((790, 404, 798, 448), fill=roof_dark)
    draw.rectangle((782, 424, 806, 436), fill=roof_dark)
    draw.rectangle((790, 426, 798, 434), fill=window_gold)


def _draw_voxel_clouds(draw: ImageDraw.ImageDraw) -> None:
    clouds = (
        (96, 124, 6, 2),
        (716, 102, 7, 2),
        (418, 162, 5, 1),
        (828, 224, 4, 2),
    )
    top_fill = (*BrandColors.CREAM_LIGHT, 74)
    body_fill = (*BrandColors.CREAM, 52)
    shadow_fill = (*CLOUD_SHADOW, 66)
    for cx, cy, w_u, h_u in clouds:
        w = w_u * PIXEL_STEP
        h = h_u * PIXEL_STEP
        draw.rectangle((cx + PIXEL_STEP, cy - PIXEL_STEP, cx + w - PIXEL_STEP, cy), fill=top_fill)
        draw.rectangle((cx, cy, cx + w, cy + h), fill=body_fill)
        draw.rectangle((cx, cy + h - 8, cx + w, cy + h), fill=shadow_fill)


def _draw_voxel_stars(draw: ImageDraw.ImageDraw) -> None:
    stars = (
        (88, 62, 8, 230),
        (214, 44, 6, 180),
        (344, 88, 6, 160),
        (514, 52, 10, 240),
        (658, 70, 6, 185),
        (806, 54, 8, 220),
        (936, 94, 6, 195),
        (168, 198, 6, 145),
        (892, 172, 6, 160),
    )
    for sx, sy, size, alpha in stars:
        draw.rectangle((sx, sy, sx + size, sy + size), fill=(*BrandColors.GOLD, alpha))
        if size >= 8:
            draw.rectangle(
                (sx - 4, sy + 2, sx + size + 4, sy + size - 2),
                fill=(*BrandColors.CREAM_LIGHT, alpha // 2),
            )


def render_voxel_stage_background(
    png_path: Path,
    webp_path: Path,
) -> Tuple[int, int]:
    img = _build_twilight_sky(BG_WIDTH, BG_HEIGHT)
    overlay = Image.new("RGBA", img.size, (0, 0, 0, 0))
    draw = ImageDraw.Draw(overlay)
    _draw_voxel_stars(draw)
    _draw_voxel_clouds(draw)
    far_ridge = (3, 4, 6, 8, 7, 5, 4, 5, 7, 9, 10, 8, 6, 5, 7, 6, 4, 3, 5, 4)
    near_ridge = (2, 3, 4, 3, 2, 1, 2, 3, 4, 5, 4, 3, 2, 3, 4, 5, 4, 3, 2, 3)
    _draw_voxel_ridge(
        draw,
        BG_WIDTH,
        BG_HEIGHT,
        far_ridge,
        int(BG_HEIGHT * 0.88),
        (*FAR_RIDGE_FILL, 195),
        (*FAR_RIDGE_RIM, 140),
    )
    _draw_hanok_horizon_silhouettes(draw)
    _draw_voxel_ridge(
        draw,
        BG_WIDTH,
        BG_HEIGHT,
        near_ridge,
        int(BG_HEIGHT * 0.96),
        (*NEAR_RIDGE_FILL, 235),
        (*NEAR_RIDGE_RIM, 165),
    )
    img.alpha_composite(overlay)

    png_path.parent.mkdir(parents=True, exist_ok=True)
    webp_path.parent.mkdir(parents=True, exist_ok=True)
    img.save(png_path, format="PNG", optimize=True)
    img.save(webp_path, format="WEBP", quality=92, method=6)
    return png_path.stat().st_size, webp_path.stat().st_size
