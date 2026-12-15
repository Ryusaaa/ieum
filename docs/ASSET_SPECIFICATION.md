# Asset Specification

Status dokumen: Proposed. Angka Android perlu diverifikasi terhadap dokumentasi Android dan paket launcher icon yang dipakai Flutter sebelum ekspor final.

## Format

| Kebutuhan | Format | Catatan |
|---|---|---|
| Master render | PNG transparan | Kualitas alpha tinggi |
| Aset runtime | WebP transparan | Setelah pengujian ukuran dan kualitas |
| Ikon launcher | PNG | foreground, background, monochrome |
| Ekspresi / animasi pendek | Sprite sheet | Bila lebih efisien |
| UI sederhana | SVG | Bukan untuk render voxel |
| Sumber | File proyek editable | `.py` generator saat ini; `.blend` / `.bbmodel` bila memakai tool 3D |

## Ukuran

| Aset | Ukuran | Status |
|---|---|---|
| Master ikon | 1024×1024 | Proposed (dipakai di eksplorasi) |
| Layer adaptive icon | Kanvas 108dp; area tampil 72dp; zona aman lingkaran 66dp | Proposed |
| Ikon Play Store | 512×512 | Proposed |
| Karakter / objek | Kanvas persegi konsisten, ditetapkan di Tahap C | Open |

Generator ikon memuat objek dalam lingkaran radius 312 px pada kanvas 1024 (66/108 × 1024 / 2) dan menguji dengan crop tengah 72/108.

## Android adaptive icon

- `*_foreground.png`: transparan, objek di dalam zona aman.
- `*_background.png`: warna solid.
- `*_monochrome.png`: siluet satu warna untuk ikon bertema. Belum dibuat.

## Penamaan

`snake_case`, awalan menurut kategori, contoh: `ieum_icon_concept_b_master.png`, `avatar_base_default.webp`, `tutor_expression_thinking.webp`, `topik_listening_object.webp`.

## Kriteria penerimaan (dari brief)

Gagal bila: Hangul salah bentuk atau tidak terbaca; tidak dikenali pada 48 px; kamera, cahaya, atau skala tidak konsisten; tidak ada sumber editable; background tidak sengaja, halo, atau crop salah; terlalu berat untuk mobile; tanpa manifest atau dokumentasi.

## Batas ukuran file

Diuji di Tahap E:
- Aset runtime WebP (`512×512` transparan): maksimal **35 KB** per file (aktual rata-rata ~15,7 KB; total 18 file = 282,4 KB).
- Master PNG (`1024×1024`): maksimal **160 KB** per file (aktual ikon master 86,5 KB; foreground 101,6 KB).
