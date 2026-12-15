import argparse
import json
from dataclasses import replace
from pathlib import Path

from characters.avatar.expressions import EXPRESSION_NAMES
from characters.avatar.parts import ACCESSORY_BUILDERS, HAIR_BUILDERS, OUTFIT_BUILDERS
from characters.avatar.presets import AVATAR_PRESETS, BASE_DEFAULT, TUTOR_IEUM
from characters.render import build_grid_sheet, render_character


def parse_output_dir() -> Path:
    parser = argparse.ArgumentParser(description="Render Stage C avatar and tutor assets.")
    parser.add_argument("output_dir", nargs="?", default="assets/characters", type=Path)
    return parser.parse_args().output_dir


def save_core_sprites(output_dir: Path) -> None:
    base_dir = output_dir / "avatar" / "base"
    tutor_dir = output_dir / "tutor"
    base_dir.mkdir(parents=True, exist_ok=True)
    tutor_dir.mkdir(parents=True, exist_ok=True)
    render_character(BASE_DEFAULT).save(base_dir / "avatar_base_default.png", optimize=True)
    for preset in AVATAR_PRESETS:
        render_character(preset).save(base_dir / f"avatar_{preset.name}.png", optimize=True)
    render_character(TUTOR_IEUM).save(tutor_dir / "tutor_ieum_happy.png", optimize=True)
    tutor_neutral = replace(TUTOR_IEUM, expression="neutral")
    render_character(tutor_neutral).save(tutor_dir / "tutor_ieum_neutral.png", optimize=True)


def save_parts_sheet(output_dir: Path) -> Path:
    rows = [
        (
            "Rambut (4)",
            [(k, render_character(replace(BASE_DEFAULT, hair=k))) for k in HAIR_BUILDERS],
        ),
        (
            "Pakaian (4)",
            [
                (k, render_character(replace(BASE_DEFAULT, outfit=k)))
                for k in OUTFIT_BUILDERS
                if k != "tutor_01"
            ],
        ),
        (
            "Aksesori (4)",
            [
                (k, render_character(replace(BASE_DEFAULT, accessory=k)))
                for k in ACCESSORY_BUILDERS
                if k != "none"
            ],
        ),
        (
            "Ekspresi (5)",
            [(e, render_character(replace(BASE_DEFAULT, expression=e))) for e in EXPRESSION_NAMES],
        ),
    ]
    sheet = build_grid_sheet(
        "Ieum - Tahap C: bagian avatar (model dasar 16 voxel, kamera 3/4 depan)",
        "4 rambut, 4 pakaian, 4 aksesori, dan 5 ekspresi pada skala & baseline konsisten",
        rows,
    )
    path = output_dir / "avatar" / "avatar_stage_c_parts_contact_sheet.png"
    sheet.save(path, optimize=True)
    return path


def save_combinations_sheet(output_dir: Path) -> Path:
    configs = [BASE_DEFAULT, *AVATAR_PRESETS, TUTOR_IEUM]
    rows = [
        (
            "Model dasar, 3 preset, dan tutor Ieum",
            [(cfg.name, render_character(cfg)) for cfg in configs],
        ),
        (
            "Uji ekspresi pada tutor Ieum",
            [(e, render_character(replace(TUTOR_IEUM, expression=e))) for e in EXPRESSION_NAMES],
        ),
    ]
    sheet = build_grid_sheet(
        "Ieum - Tahap C: preset karakter, tutor Ieum, dan uji kombinasi",
        "Semua karakter menggunakan satu sistem proporsi (tinggi 16 voxel) dan satu kamera",
        rows,
    )
    path = output_dir / "avatar" / "avatar_stage_c_combinations_contact_sheet.png"
    sheet.save(path, optimize=True)
    return path


def save_presets_json(output_dir: Path) -> None:
    payload = {
        "base": BASE_DEFAULT.to_dict(),
        "presets": [preset.to_dict() for preset in AVATAR_PRESETS],
        "tutor": TUTOR_IEUM.to_dict(),
    }
    path = output_dir / "avatar" / "avatar_presets_preview.json"
    path.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")


def main() -> None:
    output_dir = parse_output_dir()
    save_core_sprites(output_dir)
    parts_path = save_parts_sheet(output_dir)
    combos_path = save_combinations_sheet(output_dir)
    save_presets_json(output_dir)
    print(parts_path)
    print(combos_path)


if __name__ == "__main__":
    main()
