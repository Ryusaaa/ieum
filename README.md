# Ieum (이음)

Aplikasi belajar bahasa Korea untuk persiapan TOPIK. Proyek pribadi.

## Status

| Bagian | Status |
|---|---|
| Identitas visual (voxel world) | Selesai — Tahap A–E (ikon B2, wordmark, avatar, dunia belajar, manifest) |
| Avatar voxel | Approved — Tahap C & E (PNG master + WebP runtime) |
| Aset dunia belajar | Selesai — Tahap D & E (12 objek isometrik, mockup 8 layar, WebP) |
| Backend, aplikasi Flutter | Belum dimulai (di luar fase ini) |

## Ringkasan produk

Hangul dan tata bahasa, kosakata dengan spaced repetition, jalur belajar dan latihan, statistik kesiapan TOPIK, tutor AI streaming, avatar yang bisa dikustomisasi. Detail: `docs/PRODUCT_BRIEF.md`.

## Teknologi (rencana)

Flutter (mobile), Go (backend), PostgreSQL, Docker. Aplikasi harus tetap ringan.

## Dokumen

| File | Isi |
|---|---|
| `AGENTS.md` | Aturan kerja untuk agent code |
| `docs/PRODUCT_BRIEF.md` | Visi, fitur, batas cakupan |
| `docs/BRAND_GUIDELINES.md` | Nama, palet, tipografi, ikon, wordmark |
| `docs/VOXEL_STYLE_GUIDE.md` | Kamera, unit voxel, cahaya, material |
| `docs/ASSET_SPECIFICATION.md` | Ukuran, format, penamaan, ikon Android |
| `docs/AVATAR_SYSTEM.md` | Rencana sistem avatar |
| `docs/ASSET_INVENTORY.md` | Daftar aset yang benar-benar ada |
| `docs/ASSET_PIPELINE.md` | Alur sumber → render → ekspor |
| `docs/ASSET_LICENSES.md` | Font dan sumber, status lisensi |
| `docs/DESIGN_DECISIONS.md` | Keputusan dan hal terbuka |
| `docs/_context/` | Brief asli dan rencana dokumentasi |

## Struktur

```text
ieum/
├── AGENTS.md
├── README.md
├── pyproject.toml
├── requirements.txt
├── requirements-dev.txt
├── docs/
├── assets/
│   ├── brand/
│   │   ├── icon/
│   │   │   ├── exploration/
│   │   │   └── final/
│   │   └── wordmark/
│   ├── _archive_deprecated/      # taruh aset lama (cincin, manhwa) di sini
│   └── design_tokens.json
└── source_assets/
    ├── voxel_engine/             # mesin render voxel reusable
    ├── brand/
    │   ├── icon/                 # definisi glyph, konsep, preview, ekspor
    │   └── wordmark/             # generator wordmark Do Hyeon
    ├── fonts/do_hyeon/           # font Do Hyeon + OFL.txt
    ├── tests/                    # unit test logika murni
    ├── render_brand_icons.py
    └── render_brand_wordmark.py
```

Folder lain (`characters/`, `world/`, `ui/`) dibuat saat aset pertamanya ada.

## Merender aset brand & menjalankan tes

```powershell
pip install -r requirements.txt
python source_assets/render_brand_icons.py final assets/brand/icon/final
python source_assets/render_brand_icons.py proportions assets/brand/icon/exploration
python source_assets/render_brand_icons.py exploration assets/brand/icon/exploration
python source_assets/render_brand_wordmark.py assets/brand/wordmark
python source_assets/render_stage_c_avatars.py assets/characters
python source_assets/render_stage_d_world.py assets/world
python source_assets/export_stage_e.py
```

Lint dan unit test:

```powershell
pip install -r requirements-dev.txt
python -m ruff check source_assets
python -m pytest -q
```
