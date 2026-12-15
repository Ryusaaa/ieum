# Ieum — Rencana Dokumentasi Markdown

Dokumen ini menentukan file Markdown yang perlu ada agar desain visual, aset, dan implementasinya tetap konsisten. Tujuannya bukan memperbanyak dokumentasi, tetapi mencegah arah desain berubah-ubah dan mencegah aset dibuat tanpa spesifikasi.

## 1. Struktur direktori yang disarankan

```text
ieum/
├── README.md
├── docs/
│   ├── PRODUCT_BRIEF.md
│   ├── BRAND_GUIDELINES.md
│   ├── VOXEL_STYLE_GUIDE.md
│   ├── ASSET_SPECIFICATION.md
│   ├── AVATAR_SYSTEM.md
│   ├── ASSET_INVENTORY.md
│   ├── ASSET_PIPELINE.md
│   ├── DESIGN_DECISIONS.md
│   ├── SCREEN_ASSET_MAP.md          # tahap UI/UX
│   └── ANIMATION_GUIDELINES.md      # tahap animasi
├── assets/
│   ├── brand/
│   ├── characters/
│   ├── world/
│   ├── ui/
│   └── manifest.json
└── source_assets/
    ├── brand/
    ├── characters/
    └── world/
```

## 2. Dokumen wajib untuk tahap desain aset

| Prioritas | File | Isi yang wajib dicatat | Kapan dibuat |
|---|---|---|---|
| P0 | `README.md` | Deskripsi Ieum, tujuan proyek, ringkasan stack, tautan dokumen, struktur folder | Sekarang |
| P0 | `docs/PRODUCT_BRIEF.md` | Visi produk, fokus TOPIK, fitur inti, pengguna sasaran, batas MVP | Sekarang |
| P0 | `docs/BRAND_GUIDELINES.md` | Nama Ieum/이음, penulisan Hangul, wordmark, konsep ikon, palet, tipografi | Setelah art direction dipilih; kerangka dibuat sekarang |
| P0 | `docs/VOXEL_STYLE_GUIDE.md` | Perspektif kamera, unit voxel, proporsi, pencahayaan, bayangan, warna, material, larangan visual | Sebelum produksi aset |
| P0 | `docs/ASSET_SPECIFICATION.md` | Dimensi, format, transparansi, naming convention, batas ukuran, ekspor Android | Sebelum produksi aset |
| P0 | `docs/AVATAR_SYSTEM.md` | Model dasar, bagian yang bisa diganti, urutan render, ekspresi, preset, aturan kompatibilitas | Sebelum produksi avatar |
| P0 | `docs/ASSET_INVENTORY.md` | ID aset, nama file, kategori, path, versi, status, layar penggunaan | Dimulai saat aset pertama dibuat |
| P1 | `docs/ASSET_PIPELINE.md` | Tool sumber 3D, langkah modeling, rendering, optimasi, pemeriksaan, ekspor | Saat workflow aset dipilih |
| P0 | `docs/DESIGN_DECISIONS.md` | Keputusan final, usulan, hal terbuka, dan riwayat perubahan desain | Sekarang dan diperbarui terus |

**Arti status dokumen/aset:**

- `Proposed`: masih berupa usulan.
- `In Progress`: sedang dikerjakan.
- `Approved`: sudah diperiksa dan disetujui.
- `Deprecated`: tidak lagi digunakan, tetapi boleh disimpan sebagai arsip.

## 3. Dokumen untuk tahap UI/UX berikutnya

| File | Kegunaan | Mulai dibuat |
|---|---|---|
| `docs/SCREEN_ASSET_MAP.md` | Memetakan aset ke onboarding, home, Hangul, SRS, TOPIK, AI tutor, statistik, dan avatar editor | Setelah aset inti tersedia |
| `docs/ANIMATION_GUIDELINES.md` | Aturan gerakan karakter voxel, transisi, feedback, durasi, dan penghematan performa | Setelah karakter dan gaya UI disetujui |

Jangan membuat dokumen tambahan hanya untuk memecah satu topik kecil. Tambahkan file baru jika memang ada spesifikasi yang perlu dipelihara secara terpisah.

## 4. Apa isi tiap dokumen?

### `README.md`
- Apa itu Ieum.
- Tujuan aplikasi dan status pengembangan.
- Teknologi utama: Flutter, Go, PostgreSQL, Docker.
- Tautan ke dokumen desain dan struktur repositori.
- Cara menjalankan proyek setelah implementasi dimulai.

### `docs/PRODUCT_BRIEF.md`
- Visi dan masalah yang ingin diselesaikan.
- Fokus pembelajaran Korea dan persiapan TOPIK.
- Fitur inti: Hangul, kosakata, SRS, latihan ujian, statistik, AI tutor.
- Fitur yang masuk MVP dan yang ditunda.
- Prinsip: ringan, personal, offline-friendly, dan tidak meniru Duolingo/Anki secara mentah.

### `docs/BRAND_GUIDELINES.md`
- Nama produk: Ieum.
- Bentuk Hangul: 이음.
- Aturan pemakaian ikon, simbol Hangul, dan wordmark.
- Palet utama dan palet pendukung setelah disetujui.
- Tipografi Latin dan Korea.
- Contoh penggunaan yang benar dan salah.

### `docs/VOXEL_STYLE_GUIDE.md`
- Definisi gaya voxel Ieum.
- Sudut kamera untuk karakter, objek, dan lingkungan.
- Unit/grid voxel dan tingkat detail.
- Proporsi karakter dan objek.
- Arah cahaya, warna sisi kubus, bayangan, material.
- Aturan background transparan dan outline.
- Larangan meniru aset game tertentu atau mencampur gaya manhwa/flat.

### `docs/ASSET_SPECIFICATION.md`
- Ukuran master dan ukuran runtime.
- Kapan memakai PNG, WebP, SVG, atau sprite sheet.
- Aturan alpha/transparansi.
- Aturan penamaan file dan ID aset.
- Spesifikasi Android adaptive icon: foreground, background, monochrome.
- Target ukuran file dan cara mengukur dampaknya pada ukuran aplikasi.

### `docs/AVATAR_SYSTEM.md`
- Model voxel dasar dan titik pivot.
- Opsi rambut, pakaian, aksesori, dan ekspresi.
- Kamera, kanvas, skala, dan posisi karakter.
- Aturan bagian yang kompatibel dan area yang saling menutupi.
- Preset karakter dan karakter tutor.
- Format konfigurasi avatar yang disimpan pengguna, misalnya ID bagian dan warna.

### `docs/ASSET_INVENTORY.md`
Gunakan tabel seperti berikut:

| ID | Nama aset | Kategori | File path | Format | Status | Digunakan di |
|---|---|---|---|---|---|---|
| `brand.icon.primary` | Ikon Ieum utama | Brand | `assets/brand/icon/...` | PNG | Proposed | Launcher |
| `avatar.base.default` | Avatar dasar | Character | `assets/characters/avatar/base/...` | WebP | Proposed | Profile |

### `docs/ASSET_PIPELINE.md`
- Software/tool yang dipilih untuk membuat model.
- Lokasi file sumber yang dapat diedit.
- Pengaturan kamera dan pencahayaan standar.
- Prosedur render dan ekspor.
- Optimasi ukuran dan pemeriksaan visual.
- Cara mengulang proses agar aset berikutnya konsisten.

### `docs/DESIGN_DECISIONS.md`
Catat keputusan berikut sejak awal:

| ID | Keputusan | Status | Alasan/catatan |
|---|---|---|---|
| D-001 | Nama produk adalah Ieum (이음) | Approved | Nama sudah dipilih pengguna |
| D-002 | Arah visual baru menggunakan voxel world | Approved | Menggantikan gaya manhwa sebelumnya |
| D-003 | Ikon harus mengandung Hangul yang terbaca | Approved | Permintaan eksplisit pengguna |
| D-004 | Simbol utama ikon menggunakan huruf `이` | Proposed | Rekomendasi awal; perlu uji beberapa konsep |
| D-005 | Palet final | Proposed | Palet lama belum dianggap final |
| D-006 | Avatar runtime menggunakan render 2D dari sumber voxel | Proposed | Perlu uji kualitas dan ukuran file |

Simpan ikon cincin dan avatar manhwa lama sebagai `Deprecated`, bukan menghapusnya tanpa sengaja.

## 5. File non-Markdown yang tetap dibutuhkan

Markdown menjelaskan sistem untuk manusia. Aplikasi memerlukan file data terstruktur untuk memuat aset.

Buat `assets/manifest.json` setelah skema aset disetujui. Minimal setiap entri menyimpan:

- `id`
- `category`
- `path`
- `format`
- `width`
- `height`
- `transparent`
- `status`

Jangan menulis manifest final sebelum nama file dan struktur folder benar-benar ada.

## 6. Urutan pengerjaan paling efisien

1. Buat kerangka `README.md`, `PRODUCT_BRIEF.md`, dan `DESIGN_DECISIONS.md`.
2. Tentukan art direction dan isi `VOXEL_STYLE_GUIDE.md`.
3. Eksplorasi ikon Hangul; setelah dipilih, finalisasi `BRAND_GUIDELINES.md`.
4. Tetapkan ukuran/format melalui `ASSET_SPECIFICATION.md`.
5. Buat satu avatar voxel dasar dan uji pipeline; dokumentasikan di `AVATAR_SYSTEM.md` dan `ASSET_PIPELINE.md`.
6. Catat aset yang benar-benar sudah dibuat di `ASSET_INVENTORY.md`.
7. Setelah aset inti disetujui, baru buat `SCREEN_ASSET_MAP.md` dan `ANIMATION_GUIDELINES.md`.

## 7. Batasan agar dokumentasi tidak menjadi pekerjaan semu

Jangan menghabiskan waktu menulis semua dokumen sampai sempurna sebelum menghasilkan aset. Buat kerangka P0, lengkapi aturan visual minimum, lalu validasi lewat ikon dan satu avatar nyata. Perbarui dokumentasi berdasarkan hasil pengujian, bukan berdasarkan asumsi.
