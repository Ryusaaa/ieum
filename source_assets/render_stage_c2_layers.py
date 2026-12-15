import argparse
from dataclasses import replace
from pathlib import Path

from PIL import Image

from characters.avatar.assembly import is_compatible
from characters.avatar.expressions import EXPRESSION_NAMES
from characters.avatar.parts import ACCESSORY_BUILDERS, HAIR_BUILDERS, OUTFIT_BUILDERS
from characters.avatar.presets import AVATAR_PRESETS, TUTOR_IEUM
from characters.render import (
    CELL_SIZE,
    build_grid_sheet,
    composite_layers,
    render_accessory_layer,
    render_base_layer,
    render_character,
    render_expression_layer,
    render_hair_layer,
    render_outfit_layer,
)

PREVIEW_SIZES = (64, 48)
AVATAR_OUTFITS = [k for k in OUTFIT_BUILDERS if k != "tutor_01"]
AVATAR_ACCESSORIES = [k for k in ACCESSORY_BUILDERS if k != "none"]


def parse_output_dir() -> Path:
    parser = argparse.ArgumentParser(description="Render Stage C2 layered avatar and tutor assets.")
    parser.add_argument("output_dir", nargs="?", default="assets/characters", type=Path)
    return parser.parse_args().output_dir


def save_layer_set(output_dir: Path) -> dict[str, dict[str, Image.Image]]:
    avatar_dir = output_dir / "avatar"
    tutor_dir = output_dir / "tutor"
    for sub in ("base", "hair", "outfit", "accessory", "expression"):
        (avatar_dir / sub).mkdir(parents=True, exist_ok=True)
    tutor_dir.mkdir(parents=True, exist_ok=True)

    base_img = render_base_layer()
    base_img.save(avatar_dir / "base" / "avatar_base_default.png", optimize=True)
    for preset in AVATAR_PRESETS:
        render_character(preset).save(avatar_dir / "base" / f"avatar_{preset.name}.png", optimize=True)

    hairs = {k: render_hair_layer(k) for k in HAIR_BUILDERS}
    for k, img in hairs.items():
        img.save(avatar_dir / "hair" / f"avatar_hair_{k}.png", optimize=True)

    outfits = {k: render_outfit_layer(k) for k in AVATAR_OUTFITS}
    for k, img in outfits.items():
        img.save(avatar_dir / "outfit" / f"avatar_outfit_{k}.png", optimize=True)

    accessories = {k: render_accessory_layer(k) for k in AVATAR_ACCESSORIES}
    for k, img in accessories.items():
        img.save(avatar_dir / "accessory" / f"avatar_accessory_{k}.png", optimize=True)

    expressions = {e: render_expression_layer(e) for e in EXPRESSION_NAMES}
    for e, img in expressions.items():
        img.save(avatar_dir / "expression" / f"avatar_expression_{e}.png", optimize=True)

    tutor_sprites = {
        e: render_character(replace(TUTOR_IEUM, expression=e)) for e in EXPRESSION_NAMES
    }
    for e, img in tutor_sprites.items():
        img.save(tutor_dir / f"tutor_expression_{e}.png", optimize=True)
    tutor_sprites["happy"].save(tutor_dir / "tutor_ieum_happy.png", optimize=True)
    tutor_sprites["neutral"].save(tutor_dir / "tutor_ieum_neutral.png", optimize=True)

    return {
        "base": {"default": base_img},
        "hair": hairs,
        "outfit": outfits,
        "accessory": accessories,
        "expression": expressions,
        "tutor": tutor_sprites,
    }


def make_small_preview(sprite: Image.Image, size: int) -> Image.Image:
    return sprite.resize((size, size), Image.LANCZOS)


def save_layers_sheet(output_dir: Path, layers: dict[str, dict[str, Image.Image]]) -> Path:
    rows = [
        ("Base (1)", [("avatar_base_default", layers["base"]["default"])]),
        ("Rambut (4)", list(layers["hair"].items())),
        ("Pakaian (4)", list(layers["outfit"].items())),
        ("Aksesori (4)", list(layers["accessory"].items())),
        ("Ekspresi (5)", list(layers["expression"].items())),
    ]
    sheet = build_grid_sheet(
        "Ieum - Checkpoint C2: Sprite per Layer Avatar (512x512)",
        "Semua layer memakai kamera 3/4 depan (yaw 18, pitch 14) dan registrasi kanonik identik",
        rows,
    )
    path = output_dir / "avatar" / "avatar_stage_c2_layers_contact_sheet.png"
    sheet.save(path, optimize=True)
    return path


def save_combinations_sheet(output_dir: Path, layers: dict[str, dict[str, Image.Image]]) -> Path:
    base = layers["base"]["default"]
    casual = layers["outfit"]["casual_01"]
    neutral = layers["expression"]["neutral"]
    rows: list[tuple[str, list[tuple[str, Image.Image]]]] = []
    for hair_id, hair_img in layers["hair"].items():
        row_items: list[tuple[str, Image.Image]] = [
            (f"{hair_id} + none", composite_layers([base, casual, neutral, hair_img]))
        ]
        for acc_id, acc_img in layers["accessory"].items():
            if is_compatible(hair_id, acc_id):
                comp = composite_layers([base, casual, neutral, hair_img, acc_img])
                row_items.append((f"{hair_id} + {acc_id}", comp))
        rows.append((f"Kombinasi kompatibel: {hair_id}", row_items))

    preset_row = [
        (
            f"{p.name} (layer)",
            composite_layers(
                [
                    base,
                    layers["outfit"][p.outfit],
                    layers["expression"][p.expression],
                    layers["hair"][p.hair],
                    *(
                        [layers["accessory"][p.accessory]]
                        if p.accessory != "none"
                        else []
                    ),
                ]
            ),
        )
        for p in AVATAR_PRESETS
    ]
    for size in PREVIEW_SIZES:
        preset_row.append((f"preset_01 ({size}px)", make_small_preview(preset_row[0][1], size)))
    rows.append(("Preset dari komposit layer + pratinjau ukuran kecil", preset_row))

    sheet = build_grid_sheet(
        "Ieum - Checkpoint C2: Uji Komposit Seluruh Kombinasi Kompatibel",
        f"Urutan z: base -> outfit -> expression -> hair -> accessory | Kartu {CELL_SIZE}px",
        rows,
    )
    path = output_dir / "avatar" / "avatar_stage_c2_combinations_contact_sheet.png"
    sheet.save(path, optimize=True)
    return path


def save_expressions_sheet(output_dir: Path, layers: dict[str, dict[str, Image.Image]]) -> Path:
    base = layers["base"]["default"]
    casual = layers["outfit"]["casual_01"]
    short = layers["hair"]["short_01"]
    avatar_row = [
        (e, composite_layers([base, casual, layers["expression"][e], short]))
        for e in EXPRESSION_NAMES
    ]
    tutor_row = [(e, layers["tutor"][e]) for e in EXPRESSION_NAMES]
    preview_row = [
        (f"avatar happy {size}px", make_small_preview(avatar_row[1][1], size))
        for size in PREVIEW_SIZES
    ] + [
        (f"tutor thinking {size}px", make_small_preview(tutor_row[2][1], size))
        for size in PREVIEW_SIZES
    ]
    rows = [
        ("5 Ekspresi Avatar (komposit layer)", avatar_row),
        ("5 Ekspresi Tutor Ieum", tutor_row),
        ("Pratinjau Ukuran Kecil (64px & 48px)", preview_row),
    ]
    sheet = build_grid_sheet(
        "Ieum - Checkpoint C2: Ekspresi Avatar & Tutor Ieum",
        "neutral, happy, thinking, surprised, proud + pratinjau ukuran kecil",
        rows,
    )
    path = output_dir / "avatar" / "avatar_stage_c2_expressions_contact_sheet.png"
    sheet.save(path, optimize=True)
    return path


def main() -> None:
    output_dir = parse_output_dir()
    layers = save_layer_set(output_dir)
    print(save_layers_sheet(output_dir, layers))
    print(save_combinations_sheet(output_dir, layers))
    print(save_expressions_sheet(output_dir, layers))


if __name__ == "__main__":
    main()
