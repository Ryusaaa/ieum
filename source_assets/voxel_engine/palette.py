import json
from pathlib import Path
from typing import Tuple

RgbColor = Tuple[int, int, int]

TOKENS_JSON_PATH = Path(__file__).resolve().parent.parent.parent / "assets" / "design_tokens.json"


def parse_hex_rgb(hex_value: str) -> RgbColor:
    cleaned = hex_value.strip().lstrip("#")
    return (
        int(cleaned[0:2], 16),
        int(cleaned[2:4], 16),
        int(cleaned[4:6], 16),
    )


def load_voxel_material_map(tokens_path: Path = TOKENS_JSON_PATH) -> dict[str, RgbColor]:
    payload = json.loads(tokens_path.read_text(encoding="utf-8"))
    materials = payload["voxel_materials"]
    colors = payload["colors"]
    merged: dict[str, RgbColor] = {}
    for key, value in colors.items():
        merged[str(key)] = parse_hex_rgb(str(value))
    for key, value in materials.items():
        merged[str(key)] = parse_hex_rgb(str(value))
    return merged


_MATERIAL_MAP = load_voxel_material_map()


class BrandColors:
    CREAM: RgbColor = _MATERIAL_MAP["cream"]
    CREAM_LIGHT: RgbColor = _MATERIAL_MAP["cream_light"]
    SAND: RgbColor = _MATERIAL_MAP["sand"]
    WOOD_WARM: RgbColor = _MATERIAL_MAP["wood_warm"]
    WOOD_DARK: RgbColor = _MATERIAL_MAP["wood_dark"]
    INDIGO_TOP: RgbColor = _MATERIAL_MAP["indigo_top"]
    INDIGO_LEFT: RgbColor = _MATERIAL_MAP["indigo_left"]
    INDIGO_RIGHT: RgbColor = _MATERIAL_MAP["indigo_right"]
    INDIGO_DEEP: RgbColor = _MATERIAL_MAP["indigo_deep"]
    TERRACOTTA: RgbColor = _MATERIAL_MAP["terracotta"]
    TERRACOTTA_DARK: RgbColor = _MATERIAL_MAP["terracotta_dark"]
    GOLD: RgbColor = _MATERIAL_MAP["gold"]
    GOLD_DARK: RgbColor = _MATERIAL_MAP["gold_dark"]
    SAGE: RgbColor = _MATERIAL_MAP["sage"]
    SAGE_DARK: RgbColor = _MATERIAL_MAP["sage_dark"]
    SKIN_WARM: RgbColor = _MATERIAL_MAP["skin_warm"]
    HAIR_NAVY: RgbColor = _MATERIAL_MAP["hair_navy"]
    HAIR_ESPRESSO: RgbColor = (64, 48, 42)
    SHOE_DARK: RgbColor = _MATERIAL_MAP["shoe_dark"]
    EYE_INK: RgbColor = _MATERIAL_MAP["eye_ink"]
    BLUSH_CORAL: RgbColor = _MATERIAL_MAP["blush_coral"]
    INK: RgbColor = _MATERIAL_MAP["ink"]
    NIGHT: RgbColor = _MATERIAL_MAP["night"]
    NIGHT_SURFACE: RgbColor = _MATERIAL_MAP["night_surface"]
    WHITE: RgbColor = (246, 242, 232)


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
