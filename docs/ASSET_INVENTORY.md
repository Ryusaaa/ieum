# Asset Inventory

Status dokumen: In Progress. Hanya aset yang benar-benar ada di repositori yang dicatat di tabel ini. Dimensi dibaca langsung dari file.

## Aset brand final (Approved di Checkpoint B)

| ID | Nama aset | Kategori | File path | Format | Ukuran | Transparan | Status | Digunakan di |
|---|---|---|---|---|---|---|---|---|
| `brand.icon.final.master` | Ikon aplikasi master (B2) | Brand | `assets/brand/icon/final/ieum_app_icon_master.png` | PNG | 1024×1024 | tidak | Approved | Master / iOS |
| `brand.icon.final.fg` | Ikon launcher foreground | Brand | `assets/brand/icon/final/ieum_launcher_foreground.png` | PNG | 1024×1024 | ya | Approved | Android adaptive |
| `brand.icon.final.bg` | Ikon launcher background | Brand | `assets/brand/icon/final/ieum_launcher_background.png` | PNG | 1024×1024 | tidak | Approved | Android adaptive |
| `brand.icon.final.mono` | Ikon launcher monochrome | Brand | `assets/brand/icon/final/ieum_launcher_monochrome.png` | PNG | 1024×1024 | ya | Approved | Android themed icon |
| `brand.icon.final.play_store` | Ikon Play Store | Brand | `assets/brand/icon/final/ieum_play_store_512.png` | PNG | 512×512 | tidak | Approved | Play Store |
| `brand.wordmark.indigo` | Wordmark `이음` (indigo untuk latar terang) | Brand | `assets/brand/wordmark/ieum_wordmark_indigo.png` | PNG | 620×338 | ya | Approved | Splash, Tentang |
| `brand.wordmark.cream` | Wordmark `이음` (krem untuk latar gelap) | Brand | `assets/brand/wordmark/ieum_wordmark_cream.png` | PNG | 620×338 | ya | Approved | Splash, Tentang |
| `brand.wordmark.preview` | Preview wordmark `이음` | Brand | `assets/brand/wordmark/ieum_wordmark_preview.png` | PNG | 668×748 | tidak | In Progress | Review |

## Aset karakter & avatar (Tahap C & C2 — Approved di Checkpoint C2)

| ID | Nama aset | Kategori | File path | Format | Ukuran | Transparan | Status | Digunakan di |
|---|---|---|---|---|---|---|---|---|
| `char.avatar.base` | Layer badan dasar avatar (tanpa rambut/pakaian/aksesori) | Characters | `assets/characters/avatar/base/avatar_base_default.{webp,png}` | WebP/PNG | 512×512 | ya | Approved | Avatar editor |
| `char.avatar.preset_01` | Preset karakter 1 (komposit) | Characters | `assets/characters/avatar/base/avatar_preset_01.{webp,png}` | WebP/PNG | 512×512 | ya | Approved | Onboarding, profil |
| `char.avatar.preset_02` | Preset karakter 2 (komposit) | Characters | `assets/characters/avatar/base/avatar_preset_02.{webp,png}` | WebP/PNG | 512×512 | ya | Approved | Onboarding, profil |
| `char.avatar.preset_03` | Preset karakter 3 (komposit) | Characters | `assets/characters/avatar/base/avatar_preset_03.{webp,png}` | WebP/PNG | 512×512 | ya | Approved | Onboarding, profil |
| `char.avatar.hair` | 4 layer rambut (`short_01`, `bob_01`, `bun_01`, `parted_01`) | Characters | `assets/characters/avatar/hair/avatar_hair_<id>.{webp,png}` | WebP/PNG | 512×512 | ya | Approved | Avatar editor |
| `char.avatar.outfit` | 4 layer pakaian (`casual_01`, `hoodie_01`, `cardigan_01`, `hanbok_01`) | Characters | `assets/characters/avatar/outfit/avatar_outfit_<id>.{webp,png}` | WebP/PNG | 512×512 | ya | Approved | Avatar editor |
| `char.avatar.accessory` | 4 layer aksesori (`glasses_01`, `beanie_01`, `headphones_01`, `scarf_01`) | Characters | `assets/characters/avatar/accessory/avatar_accessory_<id>.{webp,png}` | WebP/PNG | 512×512 | ya | Approved | Avatar editor |
| `char.avatar.expression` | 5 layer ekspresi avatar (`neutral`, `happy`, `thinking`, `surprised`, `proud`) | Characters | `assets/characters/avatar/expression/avatar_expression_<id>.{webp,png}` | WebP/PNG | 512×512 | ya | Approved | Avatar editor |
| `char.tutor.expressions` | 5 ekspresi Tutor Ieum (`neutral`, `happy`, `thinking`, `surprised`, `proud`) | Characters | `assets/characters/tutor/tutor_expression_<id>.{webp,png}` | WebP/PNG | 512×512 | ya | Approved | AI tutor |
| `char.tutor.happy` | Tutor Ieum (senang, legacy Stage E) | Characters | `assets/characters/tutor/tutor_ieum_happy.{webp,png}` | WebP/PNG | 512×512 | ya | Approved | AI tutor |
| `char.tutor.neutral` | Tutor Ieum (netral, legacy Stage E) | Characters | `assets/characters/tutor/tutor_ieum_neutral.{webp,png}` | WebP/PNG | 512×512 | ya | Approved | AI tutor |
| `char.avatar.schema_json` | Skema bagian, z-order, dan aturan kompatibilitas (`schema_version: 1`) | Characters | `assets/characters/avatar/avatar_parts_schema.json` | JSON | — | — | Approved | Kontrak avatar |
| `char.avatar.c2_layers_sheet` | Contact sheet semua layer Checkpoint C2 | Characters | `assets/characters/avatar/avatar_stage_c2_layers_contact_sheet.png` | PNG | 1220×1584 | tidak | In Progress | Review Checkpoint C2 |
| `char.avatar.c2_combos_sheet` | Contact sheet 18 kombinasi kompatibel & pratinjau kecil | Characters | `assets/characters/avatar/avatar_stage_c2_combinations_contact_sheet.png` | PNG | 1220×1584 | tidak | In Progress | Review Checkpoint C2 |
| `char.avatar.c2_expr_sheet` | Contact sheet 5 ekspresi avatar & tutor + pratinjau kecil | Characters | `assets/characters/avatar/avatar_stage_c2_expressions_contact_sheet.png` | PNG | 1220×988 | tidak | In Progress | Review Checkpoint C2 |
| `char.avatar.parts_sheet` | Contact sheet bagian avatar (Tahap C awal) | Characters | `assets/characters/avatar/avatar_stage_c_parts_contact_sheet.png` | PNG | 1220×1286 | tidak | In Progress | Review Tahap C |
| `char.avatar.combos_sheet` | Contact sheet preset & tutor (Tahap C awal) | Characters | `assets/characters/avatar/avatar_stage_c_combinations_contact_sheet.png` | PNG | 1220×690 | tidak | In Progress | Review Tahap C |
| `char.avatar.presets_json` | Contoh serialisasi preset & tutor | Characters | `assets/characters/avatar/avatar_presets_preview.json` | JSON | — | — | In Progress | Referensi konfigurasi |

## Aset dunia belajar (Tahap D & E — master PNG & runtime WebP `512×512`)

| ID | Nama aset | Kategori | File path (WebP runtime / PNG master) | Status | Layar utama |
|---|---|---|---|---|---|
| `world.hangul.consonant` | Tile konsonan (`ㄱ`) | World | `assets/world/hangul/hangul_tile_consonant.{webp,png}` | Approved | Jalur & Hangul |
| `world.hangul.vowel` | Tile vokal (`ㅏ`) | World | `assets/world/hangul/hangul_tile_vowel.{webp,png}` | Approved | Jalur & Hangul |
| `world.hangul.syllable` | Tile suku kata (`가`) | World | `assets/world/hangul/hangul_tile_syllable.{webp,png}` | Approved | Jalur & Hangul |
| `world.learning.vocab_book` | Buku kosakata | World | `assets/world/learning_objects/vocab_book.{webp,png}` | Approved | Flashcard / SRS |
| `world.learning.srs_flashcard` | Kartu flashcard SRS | World | `assets/world/learning_objects/srs_flashcard.{webp,png}` | Approved | Flashcard / SRS |
| `world.learning.path_node` | Node jalur belajar | World | `assets/world/learning_objects/learning_path_node.{webp,png}` | Approved | Home / Dashboard |
| `world.learning.progress_trophy` | Piala progres | World | `assets/world/learning_objects/progress_trophy.{webp,png}` | Approved | Home, Statistik |
| `world.learning.tutor_bubble` | Balon percakapan AI tutor | World | `assets/world/learning_objects/tutor_chat_bubble.{webp,png}` | Approved | AI Tutor |
| `world.topik.listening` | Objek TOPIK Listening | World | `assets/world/topik_objects/topik_listening_object.{webp,png}` | Approved | Simulasi TOPIK |
| `world.topik.reading` | Objek TOPIK Reading | World | `assets/world/topik_objects/topik_reading_object.{webp,png}` | Approved | Simulasi TOPIK |
| `world.topik.writing` | Objek TOPIK Writing | World | `assets/world/topik_objects/topik_writing_object.{webp,png}` | Approved | Simulasi TOPIK |
| `world.topik.timer_target` | Timer & target TOPIK | World | `assets/world/topik_objects/topik_timer_target.{webp,png}` | Approved | Onboarding, Statistik |
| `world.sheet.objects` | Contact sheet dunia belajar | World | `assets/world/world_stage_d_objects_contact_sheet.png` | In Progress | Review Tahap D |
| `world.sheet.screen_map` | Mockup peta 8 layar | World | `assets/world/world_stage_d_screen_map_mockup.png` | In Progress | Review Tahap D |

## Ekspor launcher Android & Manifest (Tahap E)

- `assets/brand/icon/launcher_android/{mdpi,hdpi,xhdpi,xxhdpi,xxxhdpi}/ieum_launcher_{foreground,background,monochrome}.png` (15 file: `108`, `162`, `216`, `324`, `432` px) — Approved.
- `assets/manifest.json` — manifest resmi berisi 40 entri aset final & runtime (Brand, Android launcher, Avatar WebP, World WebP) — Approved.

## Aset brand (eksplorasi)

| ID | Nama aset | Kategori | File path | Format | Ukuran | Transparan | Status | Digunakan di |
|---|---|---|---|---|---|---|---|---|
| `brand.icon.explore.a.master` | Ikon konsep A, master | Brand | `assets/brand/icon/exploration/ieum_icon_concept_a_master.png` | PNG | 1024×1024 | tidak | In Progress | Eksplorasi |
| `brand.icon.explore.a.fg` | Konsep A, foreground | Brand | `assets/brand/icon/exploration/ieum_icon_concept_a_foreground.png` | PNG | 1024×1024 | ya | In Progress | Eksplorasi |
| `brand.icon.explore.a.bg` | Konsep A, background | Brand | `assets/brand/icon/exploration/ieum_icon_concept_a_background.png` | PNG | 1024×1024 | tidak | In Progress | Eksplorasi |
| `brand.icon.explore.b.master` | Konsep B (acuan), master | Brand | `assets/brand/icon/exploration/ieum_icon_concept_b_master.png` | PNG | 1024×1024 | tidak | In Progress | Eksplorasi |
| `brand.icon.explore.b.fg` | Konsep B (acuan), foreground | Brand | `assets/brand/icon/exploration/ieum_icon_concept_b_foreground.png` | PNG | 1024×1024 | ya | In Progress | Eksplorasi |
| `brand.icon.explore.b.bg` | Konsep B (acuan), background | Brand | `assets/brand/icon/exploration/ieum_icon_concept_b_background.png` | PNG | 1024×1024 | tidak | In Progress | Eksplorasi |
| `brand.icon.explore.b.mono` | Konsep B (acuan), monochrome | Brand | `assets/brand/icon/exploration/ieum_icon_concept_b_monochrome.png` | PNG | 1024×1024 | ya | In Progress | Eksplorasi |
| `brand.icon.explore.b1.master` | Konsep B1 (batang 10, jarak 2), master | Brand | `assets/brand/icon/exploration/ieum_icon_concept_b1_master.png` | PNG | 1024×1024 | tidak | In Progress | Eksplorasi |
| `brand.icon.explore.b1.fg` | Konsep B1, foreground | Brand | `assets/brand/icon/exploration/ieum_icon_concept_b1_foreground.png` | PNG | 1024×1024 | ya | In Progress | Eksplorasi |
| `brand.icon.explore.b1.bg` | Konsep B1, background | Brand | `assets/brand/icon/exploration/ieum_icon_concept_b1_background.png` | PNG | 1024×1024 | tidak | In Progress | Eksplorasi |
| `brand.icon.explore.b1.mono` | Konsep B1, monochrome | Brand | `assets/brand/icon/exploration/ieum_icon_concept_b1_monochrome.png` | PNG | 1024×1024 | ya | In Progress | Eksplorasi |
| `brand.icon.explore.b2.master` | Konsep B2 (batang 11, jarak 2), master | Brand | `assets/brand/icon/exploration/ieum_icon_concept_b2_master.png` | PNG | 1024×1024 | tidak | In Progress | Eksplorasi |
| `brand.icon.explore.b2.fg` | Konsep B2, foreground | Brand | `assets/brand/icon/exploration/ieum_icon_concept_b2_foreground.png` | PNG | 1024×1024 | ya | In Progress | Eksplorasi |
| `brand.icon.explore.b2.bg` | Konsep B2, background | Brand | `assets/brand/icon/exploration/ieum_icon_concept_b2_background.png` | PNG | 1024×1024 | tidak | In Progress | Eksplorasi |
| `brand.icon.explore.b2.mono` | Konsep B2, monochrome | Brand | `assets/brand/icon/exploration/ieum_icon_concept_b2_monochrome.png` | PNG | 1024×1024 | ya | In Progress | Eksplorasi |
| `brand.icon.explore.b3.master` | Konsep B3 (batang 10, jarak 3), master | Brand | `assets/brand/icon/exploration/ieum_icon_concept_b3_master.png` | PNG | 1024×1024 | tidak | In Progress | Eksplorasi |
| `brand.icon.explore.b3.fg` | Konsep B3, foreground | Brand | `assets/brand/icon/exploration/ieum_icon_concept_b3_foreground.png` | PNG | 1024×1024 | ya | In Progress | Eksplorasi |
| `brand.icon.explore.b3.bg` | Konsep B3, background | Brand | `assets/brand/icon/exploration/ieum_icon_concept_b3_background.png` | PNG | 1024×1024 | tidak | In Progress | Eksplorasi |
| `brand.icon.explore.b3.mono` | Konsep B3, monochrome | Brand | `assets/brand/icon/exploration/ieum_icon_concept_b3_monochrome.png` | PNG | 1024×1024 | ya | In Progress | Eksplorasi |
| `brand.icon.explore.c.master` | Konsep C, master | Brand | `assets/brand/icon/exploration/ieum_icon_concept_c_master.png` | PNG | 1024×1024 | tidak | In Progress | Eksplorasi |
| `brand.icon.explore.c.fg` | Konsep C, foreground | Brand | `assets/brand/icon/exploration/ieum_icon_concept_c_foreground.png` | PNG | 1024×1024 | ya | In Progress | Eksplorasi |
| `brand.icon.explore.c.bg` | Konsep C, background | Brand | `assets/brand/icon/exploration/ieum_icon_concept_c_background.png` | PNG | 1024×1024 | tidak | In Progress | Eksplorasi |
| `brand.icon.explore.sheet` | Contact sheet eksplorasi awal Tahap B | Brand | `assets/brand/icon/exploration/ieum_icon_stageB_contact_sheet.png` | PNG | 1310×1160 | tidak | In Progress | Review |
| `brand.icon.explore.proportions_sheet` | Contact sheet varian proporsi Konsep B | Brand | `assets/brand/icon/exploration/ieum_icon_stage_b_proportions_contact_sheet.png` | PNG | 1460×1510 | tidak | In Progress | Review |

## Sumber & modul generator

| ID | Nama | File path | Keterangan | Status |
|---|---|---|---|---|
| `src.voxel_engine` | Mesin render voxel reusable | `source_assets/voxel_engine/` (`color.py`, `scene.py`, `camera.py`, `render_settings.py`, `rasterizer.py`, `shadow.py`, `scene_render.py`) | Mesin ortografik terpisah dari definisi aset | In Progress |
| `src.brand.icon` | Modul definisi & ekspor ikon | `source_assets/brand/icon/` (`palette.py`, `glyph_i.py`, `concepts.py`, `safe_zone.py`, `adaptive_layers.py`, `launcher_preview.py`, `icon_render.py`, `export.py`, `sheet_cells.py`, `contact_sheet.py`, `render_sets.py`) | Scene glyph, varian proporsi, uji 48 px & mask | In Progress |
| `src.brand.icon.cli` | CLI render ikon | `source_assets/render_brand_icons.py` | Titik masuk `exploration` / `proportions` | In Progress |
| `src.brand.wordmark` | Modul & CLI wordmark | `source_assets/brand/wordmark/render.py`, `source_assets/render_brand_wordmark.py` | Render wordmark `이음` dengan Do Hyeon | In Progress |
| `src.brand.fonts.do_hyeon` | Font & lisensi Do Hyeon | `source_assets/fonts/do_hyeon/` (`DoHyeon-Regular.ttf`, `OFL.txt`, `METADATA.pb`) | SIL OFL-1.1 | In Progress |
| `src.characters.avatar` | Sistem avatar & tutor Tahap C | `source_assets/characters/` (`avatar/palette.py`, `avatar/base.py`, `avatar/parts.py`, `avatar/expressions.py`, `avatar/assembly.py`, `avatar/presets.py`, `render.py`) | Menggunakan `voxel_engine` yang sama | In Progress |
| `src.characters.cli` | CLI render Tahap C | `source_assets/render_stage_c_avatars.py` | Render sprite & contact sheet Tahap C | In Progress |
| `src.tests` | Unit test logika murni | `source_assets/tests/` (`test_camera.py`, `test_safe_zone.py`, `test_glyph_i.py`, `test_avatar.py`) | Diuji dengan `pytest` | In Progress |

## Belum dibuat (jangan dianggap ada)

Ekspor launcher Android per kepadatan layar (`mdpi`–`xxxhdpi`); aset Hangul, flashcard, TOPIK, listening; `assets/manifest.json`.

## Deprecated (arsip, belum ada di paket ini)

Ikon dua cincin dan avatar manhwa 2D lama: taruh di `assets/_archive_deprecated/` dan catat di sini dengan status `Deprecated`.
