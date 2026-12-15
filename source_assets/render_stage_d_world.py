import argparse
from pathlib import Path

from world.hangul import HANGUL_OBJECTS
from world.learning_objects import LEARNING_OBJECTS
from world.render import build_screen_mockup, build_world_contact_sheet, render_world_object
from world.topik_objects import TOPIK_OBJECTS


def parse_output_dir() -> Path:
    parser = argparse.ArgumentParser(description="Render Stage D learning world assets.")
    parser.add_argument("output_dir", nargs="?", default="assets/world", type=Path)
    return parser.parse_args().output_dir


def main() -> None:
    output_dir = parse_output_dir()
    output_dir.mkdir(parents=True, exist_ok=True)
    groups_spec = [
        ("Tile Hangul (3)", HANGUL_OBJECTS),
        ("Objek Belajar & Progres (5)", LEARNING_OBJECTS),
        ("Objek TOPIK (4)", TOPIK_OBJECTS),
    ]
    rendered_groups = []
    for title, items in groups_spec:
        group_sprites = []
        for item in items:
            category_dir = output_dir / item.category
            category_dir.mkdir(parents=True, exist_ok=True)
            sprite = render_world_object(item)
            sprite.save(category_dir / f"{item.key}.png", optimize=True)
            group_sprites.append((item.title, sprite))
        rendered_groups.append((title, group_sprites))
    sheet = build_world_contact_sheet(rendered_groups)
    sheet_path = output_dir / "world_stage_d_objects_contact_sheet.png"
    sheet.save(sheet_path, optimize=True)
    screens = [
        (
            "1. Onboarding & Target",
            "Wordmark + Tutor + Target TOPIK",
            [
                Path("assets/brand/wordmark/ieum_wordmark_indigo.png"),
                Path("assets/characters/tutor/tutor_ieum_happy.png"),
                output_dir / "topik_objects/topik_timer_target.png",
            ],
        ),
        (
            "2. Home / Dashboard",
            "Avatar + Jalur + Progres",
            [
                Path("assets/characters/avatar/base/avatar_preset_01.png"),
                output_dir / "learning_objects/learning_path_node.png",
                output_dir / "learning_objects/progress_trophy.png",
            ],
        ),
        (
            "3. Jalur & Hangul",
            "Konsonan, Vokal, Suku Kata",
            [
                output_dir / "hangul/hangul_tile_consonant.png",
                output_dir / "hangul/hangul_tile_vowel.png",
                output_dir / "hangul/hangul_tile_syllable.png",
            ],
        ),
        (
            "4. Flashcard / SRS",
            "Kartu SRS + Buku Kosakata",
            [
                output_dir / "learning_objects/srs_flashcard.png",
                output_dir / "learning_objects/vocab_book.png",
            ],
        ),
        (
            "5. Simulasi TOPIK",
            "Listening, Reading, Writing",
            [
                output_dir / "topik_objects/topik_listening_object.png",
                output_dir / "topik_objects/topik_reading_object.png",
                output_dir / "topik_objects/topik_writing_object.png",
            ],
        ),
        (
            "6. Percakapan AI Tutor",
            "Tutor Ieum + Balon Chat",
            [
                Path("assets/characters/tutor/tutor_ieum_happy.png"),
                output_dir / "learning_objects/tutor_chat_bubble.png",
            ],
        ),
        (
            "7. Statistik & Progres",
            "Piala + Target TOPIK",
            [
                output_dir / "learning_objects/progress_trophy.png",
                output_dir / "topik_objects/topik_timer_target.png",
            ],
        ),
        (
            "8. Profil & Avatar",
            "Model Dasar + 3 Preset",
            [
                Path("assets/characters/avatar/base/avatar_base_default.png"),
                Path("assets/characters/avatar/base/avatar_preset_02.png"),
                Path("assets/characters/avatar/base/avatar_preset_03.png"),
            ],
        ),
    ]
    mockup_path = output_dir / "world_stage_d_screen_map_mockup.png"
    build_screen_mockup(screens).save(mockup_path, optimize=True)
    print(sheet_path)
    print(mockup_path)


if __name__ == "__main__":
    main()
