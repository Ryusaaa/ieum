from typing import Literal

import numpy as np
from PIL import Image, ImageDraw

ADAPTIVE_CANVAS_DP = 108
VISIBLE_AREA_DP = 72
MASK_SUPERSAMPLING = 4
SQUIRCLE_EXPONENT = 4.0
MASK_ON = 255
TRANSPARENT = (0, 0, 0, 0)

MaskShape = Literal["circle", "squircle"]
RGBA = tuple[int, int, int, int]


def visible_area(layer: Image.Image) -> Image.Image:
    visible_size = round(layer.width * VISIBLE_AREA_DP / ADAPTIVE_CANVAS_DP)
    offset = (layer.width - visible_size) // 2
    return layer.crop((offset, offset, offset + visible_size, offset + visible_size))


def squircle_mask(size: int) -> Image.Image:
    supersampled = size * MASK_SUPERSAMPLING
    yy, xx = np.mgrid[0:supersampled, 0:supersampled]
    u = (xx + 0.5) / supersampled * 2 - 1
    v = (yy + 0.5) / supersampled * 2 - 1
    inside = np.abs(u) ** SQUIRCLE_EXPONENT + np.abs(v) ** SQUIRCLE_EXPONENT <= 1.0
    mask = Image.fromarray(inside.astype(np.uint8) * MASK_ON)
    return mask.resize((size, size), Image.LANCZOS)


def circle_mask(size: int) -> Image.Image:
    supersampled = size * MASK_SUPERSAMPLING
    mask = Image.new("L", (supersampled, supersampled), 0)
    ImageDraw.Draw(mask).ellipse((0, 0, supersampled - 1, supersampled - 1), fill=MASK_ON)
    return mask.resize((size, size), Image.LANCZOS)


MASK_BUILDERS = {"circle": circle_mask, "squircle": squircle_mask}


def masked_preview(master: Image.Image, size: int, shape: MaskShape) -> Image.Image:
    visible = visible_area(master).resize((size, size), Image.LANCZOS)
    preview = Image.new("RGBA", (size, size), TRANSPARENT)
    preview.paste(visible, (0, 0), MASK_BUILDERS[shape](size))
    return preview


def monochrome_preview(object_layer: Image.Image, size: int, ink: RGBA, paper: RGBA) -> Image.Image:
    visible = visible_area(object_layer).resize((size, size), Image.LANCZOS)
    preview = Image.new("RGBA", (size, size), paper)
    preview.paste(Image.new("RGBA", (size, size), ink), (0, 0), visible.split()[-1])
    return preview
