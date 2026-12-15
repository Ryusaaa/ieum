import numpy as np
from PIL import Image, ImageDraw

from brand.icon.safe_zone import (
    MASTER_SIZE,
    SAFE_ZONE_RADIUS,
    VISIBLE_ALPHA_THRESHOLD,
    fit_layers_to_safe_zone,
    opaque_center_and_radius,
)

WORK_CANVAS = 800


def opaque_box_layer(left: int, top: int, right: int, bottom: int) -> Image.Image:
    layer = Image.new("RGBA", (WORK_CANVAS, WORK_CANVAS), (0, 0, 0, 0))
    ImageDraw.Draw(layer).rectangle((left, top, right, bottom), fill=(255, 255, 255, 255))
    return layer


def test_opaque_center_and_radius_of_square() -> None:
    alpha = np.zeros((20, 20), dtype=np.uint8)
    alpha[5:11, 5:11] = 255
    center_x, center_y, radius = opaque_center_and_radius(alpha)
    assert (center_x, center_y) == (7.5, 7.5)
    assert radius == np.hypot(2.5, 2.5)


def test_fit_keeps_object_inside_safe_zone_and_centered() -> None:
    layer = opaque_box_layer(100, 300, 500, 700)
    fitted, _ = fit_layers_to_safe_zone(layer, layer.copy())
    alpha = np.array(fitted.split()[-1])
    center_x, center_y, radius = opaque_center_and_radius(alpha)
    assert fitted.size == (MASTER_SIZE, MASTER_SIZE)
    assert radius <= SAFE_ZONE_RADIUS + 2
    assert radius >= SAFE_ZONE_RADIUS - 4
    assert abs(center_x - MASTER_SIZE / 2) <= 2
    assert abs(center_y - MASTER_SIZE / 2) <= 2


def test_faint_pixels_are_ignored_when_fitting() -> None:
    alpha = np.zeros((10, 10), dtype=np.uint8)
    alpha[4:6, 4:6] = 255
    alpha[0, 0] = VISIBLE_ALPHA_THRESHOLD
    _, _, radius = opaque_center_and_radius(alpha)
    assert radius == np.hypot(0.5, 0.5)
