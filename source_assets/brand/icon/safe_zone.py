import numpy as np
from PIL import Image

MASTER_SIZE = 1024
SAFE_ZONE_RADIUS = 312
VISIBLE_ALPHA_THRESHOLD = 8
TRANSPARENT = (0, 0, 0, 0)


def opaque_center_and_radius(alpha: np.ndarray) -> tuple[float, float, float]:
    ys, xs = np.nonzero(alpha > VISIBLE_ALPHA_THRESHOLD)
    center_x, center_y = (xs.min() + xs.max()) / 2, (ys.min() + ys.max()) / 2
    radius = float(np.sqrt((xs - center_x) ** 2 + (ys - center_y) ** 2).max())
    return center_x, center_y, radius


def place_scaled(layer: Image.Image, scale: float, center: tuple[float, float]) -> Image.Image:
    scaled_size = round(layer.width * scale)
    scaled = layer.resize((scaled_size, scaled_size), Image.LANCZOS)
    canvas = Image.new("RGBA", (MASTER_SIZE, MASTER_SIZE), TRANSPARENT)
    left = round(MASTER_SIZE / 2 - center[0] * scale)
    top = round(MASTER_SIZE / 2 - center[1] * scale)
    canvas.paste(scaled, (left, top))
    return canvas


def fit_layers_to_safe_zone(
    object_layer: Image.Image, shadow_layer: Image.Image
) -> tuple[Image.Image, Image.Image]:
    alpha = np.array(object_layer.split()[-1])
    center_x, center_y, radius = opaque_center_and_radius(alpha)
    scale = SAFE_ZONE_RADIUS / radius
    center = (center_x, center_y)
    return place_scaled(object_layer, scale, center), place_scaled(shadow_layer, scale, center)
