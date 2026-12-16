# Asset Pipeline

Status dokumen: Approved (seluruh tahap A–E telah dijalankan dan diuji).

## Arsitektur generator

- `source_assets/voxel_engine/`: mesin render ortografik generik (`color.py`, `scene.py`, `camera.py`, `render_settings.py`, `rasterizer.py`, `shadow.py`, `scene_render.py`).
- `source_assets/brand/icon/`: definisi palet, glyph `이`, konsep & varian proporsi, fit zona aman (`312 px` pada `1024 px`), lapisan adaptive icon, ekspor final & Play Store `512×512`.
- `source_assets/brand/wordmark/`: generator wordmark `이음` berbasis Do Hyeon (`OFL-1.1`).
- `source_assets/characters/`: sistem avatar 16 voxel, bagian modular, ekspresi 1/2 unit, validasi kompatibilitas berbasis data (`avatar_parts_schema.json`), renderer per layer bermasker (`layers.py`, `render_masked_voxels`), preset, dan tutor Ieum.
- `source_assets/render_stage_c2_layers.py`: merender 18 sprite per layer avatar, 5 ekspresi tutor Ieum, dan 3 contact sheet Checkpoint C2.
- `source_assets/world/`: 3 tile Hangul (`8×8`), 5 objek belajar & progres, 4 objek TOPIK (isometrik `yaw 45°`, `pitch 32°`), serta mockup 8 layar.
- `source_assets/export_stage_e.py`: ekspor launcher Android 5 kepadatan (`mdpi`–`xxxhdpi`), konversi WebP runtime (`quality=90, method=6`), pemeriksaan tepi alpha/halo, dan pembuatan `assets/manifest.json` (62 entri).
- `source_assets/tests/`: 49 unit test `pytest` untuk kamera, zona aman, glyph, avatar & komposit layer, dunia belajar, manifest, dan batas ukuran.

Perintah lengkap render, ekspor, lint, dan tes ada di `README.md`.

## Tahap F — Sprite animasi & Model 3D (`flutter_scene` `.glb`)

- `source_assets/voxel_engine/`: modul generator generik (`palette.py`, `scene.py`, `camera.py`, `rasterizer.py`, `glb_export.py`, `glb_animation.py`, `sprite_sheet.py`).
- `source_assets/stage_f_assets/`: definisi rig karakter 16-voxel Stage C2 (`avatar_rig.py`), 7 sprite sheet karakter/tutor (`character_scenes.py`), 5 sprite sheet ikon UI (`icon_scenes.py`), 18 objek/ikon dunia voxel 3D gaya Stage D (`world_3d_scenes.py`, `world_3d_animated.py`), serta orkestrasi (`pipeline.py`).
- `source_assets/render_stage_f_assets.py`: merender sprite sheet (PNG master + WebP transparan), mengekspor 18 `.glb` glTF 2.0 (termasuk 12 model multi-node dengan keyframe `animations` untuk `flutter_scene`), menyalin aset runtime + manifest ke `app/assets/sprites/` dan `app/assets/models_3d/`, dan membuat contact sheet pratinjau.
- `source_assets/tests/test_stage_f_engine.py`: unit test `pytest` untuk proyeksi kamera deterministik, culling sisi antar-voxel untuk mencegah z-fighting, validasi biner glTF `.glb`, dan transparansi sprite sheet.
