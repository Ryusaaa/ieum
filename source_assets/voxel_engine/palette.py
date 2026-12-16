from typing import Tuple

RgbColor = Tuple[int, int, int]


class BrandColors:
    CREAM: RgbColor = (242, 221, 180)
    CREAM_LIGHT: RgbColor = (252, 244, 227)
    SAND: RgbColor = (216, 180, 126)
    WOOD_WARM: RgbColor = (176, 126, 82)
    WOOD_DARK: RgbColor = (128, 86, 52)
    INDIGO_TOP: RgbColor = (76, 94, 168)
    INDIGO_LEFT: RgbColor = (51, 67, 138)
    INDIGO_RIGHT: RgbColor = (34, 47, 102)
    INDIGO_DEEP: RgbColor = (31, 42, 86)
    TERRACOTTA: RgbColor = (201, 74, 56)
    TERRACOTTA_DARK: RgbColor = (160, 56, 40)
    GOLD: RgbColor = (233, 196, 106)
    GOLD_DARK: RgbColor = (196, 152, 52)
    SAGE: RgbColor = (138, 174, 132)
    SAGE_DARK: RgbColor = (96, 134, 92)
    SKIN_WARM: RgbColor = (236, 198, 158)
    HAIR_NAVY: RgbColor = (27, 35, 64)
    HAIR_ESPRESSO: RgbColor = (64, 48, 42)
    SHOE_DARK: RgbColor = (30, 34, 48)
    EYE_INK: RgbColor = (26, 30, 48)
    BLUSH_CORAL: RgbColor = (224, 122, 122)
    INK: RgbColor = (28, 35, 68)
    WHITE: RgbColor = (255, 255, 255)


def clamp_channel(value: float) -> int:
    return max(0, min(255, int(round(value))))


def shade_rgb(color: RgbColor, factor: float) -> RgbColor:
    return (
        clamp_channel(color[0] * factor),
        clamp_channel(color[1] * factor),
        clamp_channel(color[2] * factor),
    )


def face_shades(color: RgbColor) -> tuple[RgbColor, RgbColor, RgbColor]:
    return (
        shade_rgb(color, 1.04),
        shade_rgb(color, 0.88),
        shade_rgb(color, 0.72),
    )


def rgb_to_linear_floats(color: RgbColor) -> tuple[float, float, float, float]:
    return (
        pow(color[0] / 255.0, 2.2),
        pow(color[1] / 255.0, 2.2),
        pow(color[2] / 255.0, 2.2),
        1.0,
    )
