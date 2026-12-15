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
