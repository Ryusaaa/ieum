from PIL import Image

from brand.icon.safe_zone import MASTER_SIZE, TRANSPARENT
from voxel_engine.color import hex_to_rgb

OPAQUE = 255
MONOCHROME_INK = (255, 255, 255)


def composite_master(
    background: str, shadow_layer: Image.Image, object_layer: Image.Image
) -> Image.Image:
    master = Image.new("RGBA", (MASTER_SIZE, MASTER_SIZE), (*hex_to_rgb(background), OPAQUE))
    master.alpha_composite(shadow_layer)
    master.alpha_composite(object_layer)
    return master


def foreground_layer(shadow_layer: Image.Image, object_layer: Image.Image) -> Image.Image:
    foreground = Image.new("RGBA", (MASTER_SIZE, MASTER_SIZE), TRANSPARENT)
    foreground.alpha_composite(shadow_layer)
    foreground.alpha_composite(object_layer)
    return foreground


def monochrome_layer(object_layer: Image.Image) -> Image.Image:
    layer = Image.new("RGBA", object_layer.size, (*MONOCHROME_INK, 0))
    layer.putalpha(object_layer.split()[-1])
    return layer


def background_layer(background: str) -> Image.Image:
    return Image.new("RGB", (MASTER_SIZE, MASTER_SIZE), hex_to_rgb(background))
