import json
from pathlib import Path

import numpy as np
import pytest
from PIL import Image

from characters.avatar.expressions import EXPRESSION_NAMES
from characters.avatar.layers import LAYER_ORDER
from characters.avatar.parts import (
    ACCESSORY_BUILDERS,
    HAIR_BUILDERS,
    INCOMPATIBLE_PARTS,
    OUTFIT_BUILDERS,
)
from characters.avatar.presets import BASE_DEFAULT
from characters.render import CHARACTER_EXPORT_SIZE, composite_layers, render_character
from export_stage_e import MAX_RUNTIME_WEBP_BYTES, has_clean_alpha_edges

ROOT = Path(".")
AVATAR_DIR = ROOT / "assets/characters/avatar"
TUTOR_DIR = ROOT / "assets/characters/tutor"
SCHEMA_PATH = AVATAR_DIR / "avatar_parts_schema.json"
MAX_COMPOSITE_MAE = 1.5


def expected_layer_paths() -> list[Path]:
    hairs = [AVATAR_DIR / "hair" / f"avatar_hair_{k}.png" for k in HAIR_BUILDERS]
    outfits = [
        AVATAR_DIR / "outfit" / f"avatar_outfit_{k}.png" for k in OUTFIT_BUILDERS if k != "tutor_01"
    ]
    accessories = [
        AVATAR_DIR / "accessory" / f"avatar_accessory_{k}.png"
        for k in ACCESSORY_BUILDERS
        if k != "none"
    ]
    expressions = [
        AVATAR_DIR / "expression" / f"avatar_expression_{e}.png" for e in EXPRESSION_NAMES
    ]
    tutors = [TUTOR_DIR / f"tutor_expression_{e}.png" for e in EXPRESSION_NAMES]
    return [
        AVATAR_DIR / "base/avatar_base_default.png",
        *hairs,
        *outfits,
        *accessories,
        *expressions,
        *tutors,
    ]


def test_schema_matches_python_registry() -> None:
    payload = json.loads(SCHEMA_PATH.read_text(encoding="utf-8"))
    assert payload["schema_version"] == 1
    assert payload["canvas_size"] == CHARACTER_EXPORT_SIZE
    assert tuple(payload["z_order"]) == LAYER_ORDER
    parts = payload["parts"]
    assert set(parts["hair"]) == set(HAIR_BUILDERS)
    assert set(parts["outfit"]) == {k for k in OUTFIT_BUILDERS if k != "tutor_01"}
    assert set(parts["accessory"]) == set(ACCESSORY_BUILDERS)
    assert tuple(parts["expression"]) == EXPRESSION_NAMES
    assert tuple(parts["tutor_expressions"]) == EXPRESSION_NAMES
    rules = {
        (r["part_a"], r["part_b"]) for r in payload["compatibility_rules"]["incompatible_pairs"]
    }
    assert rules == INCOMPATIBLE_PARTS


@pytest.mark.parametrize("png_path", expected_layer_paths())
def test_layer_png_and_webp_dimensions_alpha_and_budget(png_path: Path) -> None:
    assert png_path.exists(), f"Missing layer PNG: {png_path}"
    png_img = Image.open(png_path)
    assert png_img.size == (CHARACTER_EXPORT_SIZE, CHARACTER_EXPORT_SIZE)
    assert "A" in png_img.getbands()
    assert has_clean_alpha_edges(png_path)

    webp_path = png_path.with_suffix(".webp")
    assert webp_path.exists(), f"Missing layer WebP: {webp_path}"
    webp_img = Image.open(webp_path)
    assert webp_img.size == (CHARACTER_EXPORT_SIZE, CHARACTER_EXPORT_SIZE)
    assert webp_path.stat().st_size <= MAX_RUNTIME_WEBP_BYTES
    assert has_clean_alpha_edges(webp_path)


def test_composited_layers_match_full_render() -> None:
    base = Image.open(AVATAR_DIR / "base/avatar_base_default.png").convert("RGBA")
    cases = [
        (
            Image.open(AVATAR_DIR / "base/avatar_preset_01.png").convert("RGBA"),
            [
                base,
                Image.open(AVATAR_DIR / "outfit/avatar_outfit_hoodie_01.png").convert("RGBA"),
                Image.open(AVATAR_DIR / "expression/avatar_expression_happy.png").convert("RGBA"),
                Image.open(AVATAR_DIR / "hair/avatar_hair_parted_01.png").convert("RGBA"),
                Image.open(AVATAR_DIR / "accessory/avatar_accessory_headphones_01.png").convert(
                    "RGBA"
                ),
            ],
        ),
        (
            render_character(BASE_DEFAULT).convert("RGBA"),
            [
                base,
                Image.open(AVATAR_DIR / "outfit/avatar_outfit_casual_01.png").convert("RGBA"),
                Image.open(AVATAR_DIR / "expression/avatar_expression_neutral.png").convert("RGBA"),
                Image.open(AVATAR_DIR / "hair/avatar_hair_short_01.png").convert("RGBA"),
            ],
        ),
    ]
    for reference, layers in cases:
        composited = composite_layers(layers)
        diff = np.abs(
            np.asarray(reference, dtype=np.int16) - np.asarray(composited, dtype=np.int16)
        )
        mae = float(np.mean(diff))
        assert mae <= MAX_COMPOSITE_MAE, f"Composite MAE too high: {mae:.4f}"
