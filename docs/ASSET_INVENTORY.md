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
| `src.tests` | Unit test logika murni | `source_assets/tests/` (`test_stage_f_engine.py`) | Diuji dengan `pytest` | In Progress |
| `src.stage_f.engine` | Mesin render & ekspor glTF `.glb` Stage F | `source_assets/voxel_engine/` (`palette.py`, `scene.py`, `camera.py`, `rasterizer.py`, `glb_export.py`, `glb_animation.py`, `sprite_sheet.py`) | Renderer sprite sheet & exporter `.glb` multi-node + animasi glTF 2.0 | In Progress |
| `src.stage_f.assets` | Definisi animasi & dunia 3D Stage F | `source_assets/stage_f_assets/` (`avatar_rig.py`, `character_scenes.py`, `icon_scenes.py`, `world_3d_scenes.py`, `world_3d_animated.py`, `pipeline.py`) | 12 sprite animasi + 18 model `.glb` | In Progress |
| `src.stage_f.cli` | CLI render aset Stage F | `source_assets/render_stage_f_assets.py` | Render sprite sheet, ekspor `.glb`, salin ke `app/assets/` | In Progress |

## Aset animasi sprite & ikon interaktif (Tahap F)

| ID | Nama aset | Format | Frame × Ukuran | File runtime (`app/assets/` + `assets/`) | Status | Digunakan di |
|---|---|---|---|---|---|---|
| `sprite.character.tutor_idle_sheet` | Sprite animasi Tutor Ieum idle (4 frame, 4 fps) | WebP/PNG | 4 × 512×512 (`2048×512`) | `assets/sprites/characters/tutor_idle_sheet.{webp,png}` | In Progress | AI Tutor |
| `sprite.character.tutor_talk_sheet` | Sprite animasi Tutor Ieum bicara (4 frame, 8 fps) | WebP/PNG | 4 × 512×512 (`2048×512`) | `assets/sprites/characters/tutor_talk_sheet.{webp,png}` | In Progress | AI Tutor |
| `sprite.character.tutor_cheer_sheet` | Sprite animasi Tutor Ieum selebrasi (4 frame, 8 fps) | WebP/PNG | 4 × 512×512 (`2048×512`) | `assets/sprites/characters/tutor_cheer_sheet.{webp,png}` | In Progress | Latihan, Tutor |
| `sprite.character.tutor_think_sheet` | Sprite animasi Tutor Ieum berpikir (4 frame, 4 fps) | WebP/PNG | 4 × 512×512 (`2048×512`) | `assets/sprites/characters/tutor_think_sheet.{webp,png}` | In Progress | AI Tutor |
| `sprite.character.avatar_idle_sheet` | Sprite animasi Avatar idle (4 frame, 4 fps) | WebP/PNG | 4 × 512×512 (`2048×512`) | `assets/sprites/characters/avatar_idle_sheet.{webp,png}` | In Progress | Dashboard, Profil |
| `sprite.character.avatar_walk_sheet` | Sprite animasi Avatar jalan (4 frame, 6 fps) | WebP/PNG | 4 × 512×512 (`2048×512`) | `assets/sprites/characters/avatar_walk_sheet.{webp,png}` | In Progress | Roadmap, Dunia Voxel |
| `sprite.character.avatar_cheer_sheet` | Sprite animasi Avatar selebrasi (4 frame, 8 fps) | WebP/PNG | 4 × 512×512 (`2048×512`) | `assets/sprites/characters/avatar_cheer_sheet.{webp,png}` | In Progress | Selesai Latihan |
| `sprite.icon.ui_icon_streak_flame_sheet` | Ikon streak api voxel animasi (4 frame, 6 fps) | WebP/PNG | 4 × 128×128 (`512×128`) | `assets/sprites/icons/ui_icon_streak_flame_sheet.{webp,png}` | In Progress | Dashboard, Streak |
| `sprite.icon.ui_icon_mic_voice_sheet` | Ikon mikrofon suara animasi (4 frame, 6 fps) | WebP/PNG | 4 × 128×128 (`512×128`) | `assets/sprites/icons/ui_icon_mic_voice_sheet.{webp,png}` | In Progress | Latihan Bicara, Tutor |
| `sprite.icon.ui_icon_speaker_sound_sheet` | Ikon speaker TTS animasi (4 frame, 6 fps) | WebP/PNG | 4 × 128×128 (`512×128`) | `assets/sprites/icons/ui_icon_speaker_sound_sheet.{webp,png}` | In Progress | Listening, TTS |
| `sprite.icon.ui_icon_trophy_sparkle_sheet` | Ikon piala kilau animasi (4 frame, 5 fps) | WebP/PNG | 4 × 128×128 (`512×128`) | `assets/sprites/icons/ui_icon_trophy_sparkle_sheet.{webp,png}` | In Progress | Pencapaian, Level Up |
| `sprite.icon.ui_icon_voxel_chest_sheet` | Ikon peti hadiah terbuka (4 frame, 6 fps) | WebP/PNG | 4 × 128×128 (`512×128`) | `assets/sprites/icons/ui_icon_voxel_chest_sheet.{webp,png}` | In Progress | Daily Quest, Hadiah |
| `sprite.manifest_json` | Kontrak frame, FPS, dan ukuran sprite animasi | JSON | — | `assets/sprites/sprite_animation_manifest.json` | In Progress | Runtime Flutter |
| `sprite.contact_sheet` | Contact sheet seluruh sprite & ikon Tahap F | PNG | — | `assets/sprites/stage_f_sprites_contact_sheet.png` | In Progress | Review Tahap F |

## Aset 3D Voxel World (`flutter_scene` `.glb` — Tahap F)

| ID | Nama aset | Segitiga / Animasi | Ukuran file | File path | Status | Digunakan di |
|---|---|---|---|---|---|---|
| `model3d.voxel_room_floor_tile` | Lantai ruang belajar voxel | 34 / — | 4.2 KB | `assets/models_3d/voxel_room_floor_tile.glb` | In Progress | Ruang Voxel 3D |
| `model3d.voxel_avatar_learner` | Model 3D Avatar pembelajar (7 node, rig Stage C2) | 244 / `idle`, `walk`, `cheer` | 32.2 KB | `assets/models_3d/voxel_avatar_learner.glb` | In Progress | Ruang Voxel 3D |
| `model3d.voxel_tutor_ieum` | Model 3D Tutor Ieum (7 node, rig Stage C2) | 268 / `idle`, `walk`, `cheer`, `talk`, `think` | 36.3 KB | `assets/models_3d/voxel_tutor_ieum.glb` | In Progress | AI Tutor, Ruang Voxel 3D |
| `model3d.voxel_study_desk` | Meja belajar krem hangat & lampu | 94 / — | 9.7 KB | `assets/models_3d/voxel_study_desk.glb` | In Progress | Ruang Voxel 3D |
| `model3d.voxel_vocab_book` | Buku kosakata 3D | 68 / — | 7.3 KB | `assets/models_3d/voxel_vocab_book.glb` | In Progress | Ruang Voxel 3D |
| `model3d.voxel_srs_flashcard` | Kartu SRS 3D (3 node) | 66 / `hover` | 8.4 KB | `assets/models_3d/voxel_srs_flashcard.glb` | In Progress | Ruang Voxel 3D, Flashcard |
| `model3d.voxel_progress_trophy` | Piala progres 3D (4 node) | 100 / `celebrate` | 13.1 KB | `assets/models_3d/voxel_progress_trophy.glb` | In Progress | Pencapaian, Ruang Voxel 3D |
| `model3d.voxel_hangul_tile_block` | Tile Hangul `ㄱ` 3D | 44 / — | 5.1 KB | `assets/models_3d/voxel_hangul_tile_block.glb` | In Progress | Ruang Voxel 3D |
| `model3d.voxel_topik_target` | Target TOPIK 3D (3 node) | 70 / `pulse` | 8.8 KB | `assets/models_3d/voxel_topik_target.glb` | In Progress | Simulasi TOPIK, Ruang Voxel 3D |
| `model3d.voxel_reward_chest` | Peti hadiah 3D berengsel (4 node) | 80 / `open` | 10.9 KB | `assets/models_3d/voxel_reward_chest.glb` | In Progress | Hadiah, Ruang Voxel 3D |
| `model3d.voxel_streak_flame` | Ikon 3D api streak (3 node) | 98 / `pulse` | 11.7 KB | `assets/models_3d/voxel_streak_flame.glb` | In Progress | Dashboard, Ruang Voxel 3D |
| `model3d.voxel_mic_voice` | Ikon 3D mikrofon suara (4 node) | 76 / `pulse` | 10.5 KB | `assets/models_3d/voxel_mic_voice.glb` | In Progress | Latihan Bicara, Tutor |
| `model3d.voxel_speaker_sound` | Ikon 3D speaker TTS (4 node) | 52 / `pulse` | 8.3 KB | `assets/models_3d/voxel_speaker_sound.glb` | In Progress | Listening, TTS |
| `model3d.voxel_learning_path_node` | Node jalur belajar 3D (3 node) | 56 / `hover` | 7.9 KB | `assets/models_3d/voxel_learning_path_node.glb` | In Progress | Roadmap 3D |
| `model3d.voxel_tutor_chat_bubble` | Balon chat Tutor 3D (5 node) | 64 / `typing` | 10.6 KB | `assets/models_3d/voxel_tutor_chat_bubble.glb` | In Progress | AI Tutor |
| `model3d.voxel_topik_listening` | Ikon TOPIK Listening 3D (3 node) | 68 / `pulse` | 8.6 KB | `assets/models_3d/voxel_topik_listening.glb` | In Progress | Simulasi TOPIK |
| `model3d.voxel_topik_reading` | Ikon TOPIK Reading 3D | 70 / — | 7.5 KB | `assets/models_3d/voxel_topik_reading.glb` | In Progress | Simulasi TOPIK |
| `model3d.voxel_topik_writing` | Ikon TOPIK Writing 3D | 52 / — | 5.9 KB | `assets/models_3d/voxel_topik_writing.glb` | In Progress | Simulasi TOPIK |
| `model3d.voxel_stage_backdrop` | Backdrop dinding belajar Hanok 3D | 296 / — | 28.0 KB | `assets/models_3d/voxel_stage_backdrop.glb` | In Progress | Dashboard 3D, Ruang Voxel 3D |
| `model3d.voxel_sky_clouds` | Awan & bintang lentera 3D animasi (4 node) | 64 / `drift` | 10.6 KB | `assets/models_3d/voxel_sky_clouds.glb` | In Progress | Dashboard 3D, Ruang Voxel 3D |
| `world.voxel_stage_bg` | Background langit senja voxel Korea 2D (1024×640) | — | 9.6 KB | `assets/world/backgrounds/voxel_stage_bg.{webp,png}` | In Progress | Dashboard 3D, Ruang Voxel 3D |
| `ui.mockup.app_screenshot` | Mockup tampilan screenshot 4 layar aplikasi Ieum (1344×756) | — | 959 KB | `assets/ui/mockups/ieum_app_screenshot_mockup.png` | Proposed | Dokumentasi, README, Presentasi UI |
| `model3d.manifest_json` | Daftar 20 model `.glb`, node, dan klip animasi | — | — | `assets/models_3d/models_3d_manifest.json` | In Progress | Runtime `flutter_scene` |
| `model3d.contact_sheet` | Contact sheet 20 model voxel 3D | — | — | `assets/models_3d/voxel_3d_assets_contact_sheet.png` | In Progress | Review Tahap F |

## Belum dibuat (jangan dianggap ada)

Ekspor launcher Android per kepadatan layar (`mdpi`–`xxxhdpi`); aset Hangul, flashcard, TOPIK, listening; `assets/manifest.json`.

## Deprecated (arsip, belum ada di paket ini)

Ikon dua cincin dan avatar manhwa 2D lama: taruh di `assets/_archive_deprecated/` dan catat di sini dengan status `Deprecated`.

## Ikon Menu & Aplikasi 2D Voxel Art (Tahap R3 — `D-013`)

| ID | Nama aset | Format | Ukuran | File path (`app/assets/` + `assets/`) | Status | Digunakan di |
|---|---|---|---|---|---|---|
| `ui.icon.nav_home` | Ikon menu Beranda / Hanok | WebP/PNG | 128×128 | `assets/ui/icons/ui_icon_nav_home.{webp,png}` | Proposed | Bottom Navigation |
| `ui.icon.nav_study` | Ikon menu Belajar / Flashcard | WebP/PNG | 128×128 | `assets/ui/icons/ui_icon_nav_study.{webp,png}` | Proposed | Bottom Navigation |
| `ui.icon.nav_topik` | Ikon menu TOPIK | WebP/PNG | 128×128 | `assets/ui/icons/ui_icon_nav_topik.{webp,png}` | Proposed | Bottom Navigation |
| `ui.icon.nav_tutor` | Ikon menu AI Tutor | WebP/PNG | 128×128 | `assets/ui/icons/ui_icon_nav_tutor.{webp,png}` | Proposed | Bottom Navigation |
| `ui.icon.nav_profile` | Ikon menu Profil | WebP/PNG | 128×128 | `assets/ui/icons/ui_icon_nav_profile.{webp,png}` | Proposed | Bottom Navigation |
| `ui.icon.menu_library` | Ikon menu Pustaka Buku | WebP/PNG | 128×128 | `assets/ui/icons/ui_icon_menu_library.{webp,png}` | Proposed | Dashboard |
| `ui.icon.menu_hangul` | Ikon menu Studio Hangul | WebP/PNG | 128×128 | `assets/ui/icons/ui_icon_menu_hangul.{webp,png}` | Proposed | Dashboard / Menu |
| `ui.icon.menu_grammar` | Ikon menu Tata Bahasa | WebP/PNG | 128×128 | `assets/ui/icons/ui_icon_menu_grammar.{webp,png}` | Proposed | Dashboard / Menu |
| `ui.icon.menu_room` | Ikon menu Ruang Voxel | WebP/PNG | 128×128 | `assets/ui/icons/ui_icon_menu_room.{webp,png}` | Proposed | Dashboard / Menu |
| `ui.icon.menu_translate` | Ikon menu Terjemahan Real-time | WebP/PNG | 128×128 | `assets/ui/icons/ui_icon_menu_translate.{webp,png}` | Proposed | Buku / Menu |
| `ui.icon.r3_contact_sheet` | Contact sheet 10 ikon 2D voxel art R3 | PNG | — | `assets/ui/icons/r3_menu_icons_contact_sheet.png` | Proposed | Review Tahap R3 |
