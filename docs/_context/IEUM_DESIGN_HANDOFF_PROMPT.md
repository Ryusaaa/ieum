# Prompt Lanjutan: Ieum Visual Identity dan Voxel Asset System

Salin seluruh prompt di bawah ini ke percakapan baru atau berikan kepada AI/designer yang akan melanjutkan pekerjaan Ieum.

---

## PROMPT

Bertindaklah sebagai **art director, visual designer, dan asset designer** untuk proyek aplikasi mobile pribadi bernama **Ieum (이음)**. Tugas utama saat ini adalah membangun ulang identitas visual dan aset grafis aplikasi. Jangan mulai mengerjakan backend atau fitur Flutter terlebih dahulu.

### 1. Konteks produk

Ieum adalah aplikasi belajar bahasa Korea yang berfokus pada persiapan TOPIK. Produk ini menggabungkan:

- Pembelajaran Hangul dan tata bahasa Korea.
- Kosakata dan spaced repetition seperti Anki.
- Jalur belajar, latihan, dan gamifikasi.
- Statistik belajar personal dan pelacakan kesiapan TOPIK.
- Tutor AI yang dapat diajak berinteraksi secara streaming/real-time.
- Avatar pengguna yang dapat dikustomisasi.

Aplikasi direncanakan menggunakan Flutter untuk mobile, Go untuk backend, PostgreSQL untuk penyimpanan data, dan Docker untuk lingkungan pengembangan/deployment. Aplikasi harus tetap ringan. Proyek ini dibuat sendiri untuk penggunaan pribadi, sehingga aset, sumber desain, dan proses pembuatannya perlu dapat dipelihara sendiri.

### 2. Keputusan brand yang sudah ditetapkan

- Nama aplikasi: **Ieum**.
- Penulisan Hangul: **이음**.
- Fokus: belajar bahasa Korea dan persiapan TOPIK.
- Arah visual terbaru: **voxel world**.
- Ikon aplikasi harus memiliki unsur Hangul yang jelas dan benar-benar terbaca.

Jangan mengubah nama Ieum atau mengganti arah menjadi manhwa.

### 3. Arah desain baru dan hal yang harus ditinggalkan

Desain sebelumnya menggunakan dua cincin yang saling terhubung untuk mewakili dua huruf `ㅇ`, serta avatar manhwa 2D yang dibuat dari banyak layer SVG. Pengguna menilai desain tersebut terlihat aneh dan meminta perubahan ke gaya voxel world.

Karena itu:

- Anggap ikon dua cincin dan avatar manhwa sebagai **versi lama/deprecated**.
- Jangan sekadar mengubah warna, menambahkan kubus, atau menempelkan Hangul ke desain lama.
- Jangan melanjutkan 60-an layer SVG manhwa sebagai fondasi avatar baru.
- Simpan aset lama sebagai arsip bila tersedia; jangan menghapusnya tanpa izin.
- Bangun bahasa visual baru dari awal dengan sistem voxel yang konsisten.

### 4. Art direction: voxel world

Buat gaya **3D voxel art** dengan bentuk kubus dan balok yang disengaja. Hasil akhirnya boleh dirender sebagai aset 2D transparan agar ringan untuk Flutter.

Karakter visual yang diinginkan:

- Bentuk geometris kubik yang rapi dan memiliki volume, bukan pixel art datar.
- Sudut kamera konsisten: orthographic/isometric untuk lingkungan dan objek; karakter avatar menggunakan tampak depan atau 3/4 ringan yang konsisten.
- Ukuran unit voxel, proporsi, arah cahaya, bayangan, dan tingkat detail harus konsisten di semua aset.
- Gunakan pencahayaan sederhana dan terarah, dengan bidang terang, tengah, dan bayangan yang terbaca.
- Siluet objek dan karakter harus jelas meskipun dilihat dalam ukuran kecil.
- Dunia voxel harus terasa hangat, cerdas, modern, dan edukatif; bukan salinan dunia atau aset dari game yang sudah ada.
- Gunakan detail secukupnya. Jangan membuat setiap layar penuh dekorasi kubus.

Hindari:

- Meniru Minecraft, karakter/game tertentu, atau aset berhak cipta.
- Gaya manhwa, anime 2D, chibi, atau flat illustration sebagai gaya utama.
- Gradien ungu-biru generik, glow berlebihan, efek plastik mengilap, outline acak, tekstur berisik, dan dekorasi yang tidak punya fungsi.
- Tampilan yang seperti hasil generasi AI tanpa sistem desain yang konsisten.

### 5. Konsep ikon aplikasi dan wordmark

Buat **tiga konsep ikon yang benar-benar berbeda** sebelum memilih satu desain final.

Arah awal yang direkomendasikan:

- Jadikan suku kata Hangul **`이`** sebagai kandidat simbol utama ikon. Bentuknya harus mempertahankan struktur huruf Hangul yang benar, bukan sekadar dua bentuk abstrak.
- Bangun glyph tersebut dari blok voxel dengan komposisi yang sederhana dan kuat.
- Tulisan lengkap **`이음`** menjadi wordmark untuk splash screen, halaman tentang aplikasi, atau materi branding; jangan memaksakan tulisan kecil pada ikon launcher.
- Pertimbangkan satu elemen tambahan yang bermakna, misalnya jalur/jembatan voxel yang menyimbolkan proses menghubungkan huruf, kata, dan kemampuan bahasa. Elemen tambahan tidak boleh mengganggu keterbacaan Hangul.

Uji setiap konsep dalam:

1. Kanvas besar untuk menilai bentuk.
2. Ukuran launcher 48 × 48 px.
3. Latar terang dan gelap.
4. Versi monokrom.
5. Mask/crop ikon Android.

Jangan tetapkan palet warna sebelum membandingkan beberapa opsi yang cocok dengan voxel. Palet lama `#26346E`, `#F1F2F7`, dan `#EFC04F` boleh dijadikan salah satu referensi, tetapi **bukan keputusan final**.

### 6. Sistem avatar voxel

Bangun sistem avatar yang dapat dikustomisasi, tetapi mulai dari cakupan kecil yang benar-benar bisa diuji.

Tahap pertama:

- Satu model dasar karakter yang menjadi standar proporsi.
- Tiga preset karakter awal dengan variasi tampilan yang berbeda.
- Empat pilihan rambut.
- Empat pilihan pakaian.
- Empat aksesori.
- Lima ekspresi: netral, senang, berpikir, terkejut, dan bangga.
- Satu karakter tutor Ieum dengan gaya visual yang sama.

Setelah karakter dasar disetujui, baru tambah variasi. Jangan langsung membuat puluhan bagian yang belum terbukti cocok satu sama lain.

Ketentuan teknis:

- Simpan file sumber model 3D yang dapat diedit, misalnya format proyek dari tool yang dipakai (`.blend` atau `.bbmodel`, sesuai workflow).
- Render hasil akhir menjadi PNG/WebP transparan dengan ukuran dan posisi kanvas yang konsisten.
- Bila avatar dirakit dari bagian terpisah, tentukan urutan render, titik pivot, area occlusion, dan aturan kompatibilitas antarbagian.
- Uji kombinasi rambut, wajah, pakaian, dan aksesori. Jangan hanya menampilkan setiap bagian secara terpisah.
- Simpan konfigurasi avatar sebagai ID bagian dan warna/palet, bukan sebagai gambar baru untuk setiap pengguna.
- Untuk runtime Flutter, prioritaskan sprite 2D hasil render daripada menjalankan scene 3D penuh, kecuali ada alasan teknis yang kuat.

### 7. Aset pendukung dunia belajar

Buat aset yang benar-benar mendukung fungsi aplikasi, bukan sekadar dekorasi. Prioritaskan:

- Tile atau blok Hangul untuk materi alfabet.
- Buku/kartu kosakata.
- Flashcard dan objek review SRS.
- Objek latihan listening, reading, dan writing.
- Simbol target TOPIK, timer ujian, dan lembar jawaban.
- Objek percakapan untuk area AI tutor.
- Elemen progres belajar yang dapat dipakai ulang.

Buat satu keluarga aset dengan bahasa bentuk, pencahayaan, dan skala yang konsisten. Jangan membuat ilustrasi unik untuk setiap komponen UI bila satu aset reusable sudah cukup.

### 8. Peta penggunaan aset pada layar

Petakan aset ke layar berikut:

1. Onboarding dan pemilihan target TOPIK.
2. Home/dashboard belajar.
3. Jalur belajar dan materi Hangul.
4. Flashcard/SRS.
5. Latihan dan simulasi TOPIK.
6. Percakapan dengan AI tutor.
7. Statistik dan progres.
8. Profile/avatar editor.

Jelaskan aset mana yang wajib, opsional, atau tidak diperlukan di setiap layar. Jangan mendesain UI lengkap terlebih dahulu; fokus pada sistem aset yang akan dipakai UI.

### 9. Format dan struktur file

Prioritaskan format berikut:

- File sumber model/scene yang dapat diedit.
- PNG transparan untuk master render dan kebutuhan yang memerlukan alpha berkualitas tinggi.
- WebP transparan untuk aset runtime yang mendukung format tersebut.
- PNG launcher Android untuk hasil ekspor ikon.
- Sprite sheet untuk ekspresi atau animasi pendek bila lebih efisien.
- SVG hanya untuk elemen UI yang memang sederhana dan cocok sebagai vektor; jangan memaksakan SVG untuk semua voxel render.

Gunakan penamaan konsisten dengan `snake_case`, misalnya:

- `ieum_app_icon_master.png`
- `ieum_launcher_foreground.png`
- `avatar_base_default.webp`
- `avatar_hair_short_01.webp`
- `tutor_expression_thinking.webp`
- `topik_listening_object.webp`

Siapkan manifest aset dengan setidaknya informasi `id`, `category`, `path`, `format`, `width`, `height`, `transparent`, dan `status`.

Struktur folder awal yang disarankan:

```text
assets/
├── brand/
│   ├── icon/
│   ├── wordmark/
│   └── splash/
├── characters/
│   ├── avatar/
│   │   ├── base/
│   │   ├── hair/
│   │   ├── outfits/
│   │   ├── accessories/
│   │   └── expressions/
│   └── tutor/
├── world/
│   ├── hangul/
│   ├── learning_objects/
│   └── topik_objects/
├── ui/
│   └── icons/
└── manifest.json

source_assets/
├── brand/
├── characters/
└── world/
```

### 10. Dokumen Markdown yang harus dibuat

Buat dokumen-dokumen berikut sebagai sumber kebenaran proyek:

1. `README.md` — pengenalan proyek, arah singkat, dan struktur direktori.
2. `docs/PRODUCT_BRIEF.md` — tujuan produk, target pengguna, fokus TOPIK, dan cakupan tahap awal.
3. `docs/BRAND_GUIDELINES.md` — nama Ieum, penulisan Hangul, wordmark, ikon, warna, dan tipografi.
4. `docs/VOXEL_STYLE_GUIDE.md` — aturan kamera, voxel unit, proporsi, pencahayaan, bayangan, material, dan contoh yang harus dihindari.
5. `docs/ASSET_SPECIFICATION.md` — ukuran, format, transparansi, naming convention, batas ukuran, dan export requirements.
6. `docs/AVATAR_SYSTEM.md` — model dasar, daftar bagian, kompatibilitas, ekspresi, preset, dan serialisasi konfigurasi avatar.
7. `docs/ASSET_INVENTORY.md` — daftar aset, path, status, versi, dan layar tempat aset digunakan.
8. `docs/ASSET_PIPELINE.md` — alur pembuatan sumber 3D, rendering, optimasi, validasi, dan ekspor.
9. `docs/DESIGN_DECISIONS.md` — keputusan yang sudah final, keputusan yang masih terbuka, dan alasan perubahan dari versi manhwa ke voxel.

Jangan mengisi dokumen dengan klaim yang belum diuji. Tandai setiap hal sebagai `Proposed`, `In Progress`, `Approved`, atau `Deprecated`.

### 11. Tahap pengerjaan dan checkpoint

Kerjakan berurutan. Jangan melompati checkpoint.

**Tahap A — Art direction**
- Tampilkan 2–3 moodboard/arah voxel yang berbeda.
- Ajukan palet warna dan tipografi sebagai opsi.
- Tetapkan aturan bentuk, kamera, pencahayaan, dan tingkat detail.
- Catat keputusan di Markdown.

**Checkpoint A:** pengguna dapat memilih arah visual sebelum produksi massal.

**Tahap B — Ikon dan wordmark**
- Buat tiga eksplorasi ikon Hangul.
- Bandingkan keterbacaan pada 48 px.
- Pilih satu, lalu siapkan master dan ekspor launcher.

**Checkpoint B:** ikon final harus jelas terbaca sebagai elemen Hangul dan tidak terlihat seperti dua cincin abstrak.

**Tahap C — Avatar dasar**
- Buat satu karakter voxel dasar.
- Buat tiga preset dan satu tutor.
- Uji lima ekspresi serta kombinasi awal pakaian/rambut/aksesori.

**Checkpoint C:** semua bagian harus terlihat berasal dari satu dunia dan satu sistem proporsi.

**Tahap D — Aset belajar**
- Buat objek Hangul, flashcard, TOPIK, listening, dan tutor.
- Tunjukkan penggunaan aset pada mockup layar sederhana.

**Tahap E — Optimasi dan dokumentasi**
- Ekspor WebP/PNG sesuai kebutuhan.
- Periksa ukuran file, transparansi, tepi gambar, konsistensi skala, dan keterbacaan.
- Lengkapi manifest dan dokumen Markdown.

### 12. Kriteria penerimaan

Aset belum dianggap selesai jika:

- Huruf Hangul salah bentuk atau tidak terbaca.
- Ikon gagal dikenali pada 48 × 48 px.
- Sudut kamera, pencahayaan, atau skala voxel berbeda tanpa alasan.
- Karakter tidak konsisten ketika bagian-bagiannya digabungkan.
- File sumber yang dapat diedit tidak disertakan.
- PNG/WebP memiliki background yang tidak sengaja, halo, artefak, atau crop yang salah.
- Aset terlalu berat untuk penggunaan mobile tanpa alasan yang jelas.
- Tidak ada manifest atau dokumentasi penggunaan.

### 13. Cara bekerja

- Berikan hasil nyata berupa preview/contact sheet dan file aset, bukan hanya deskripsi konsep.
- Kerjakan satu checkpoint pada satu waktu dan jangan menganggap konsep sudah disetujui sebelum diperiksa.
- Jangan mengarang bahwa file sudah dibuat atau diuji jika belum.
- Jangan mengubah keputusan produk yang telah ditetapkan tanpa menjelaskan dampaknya.
- Jika ada keputusan visual yang belum jelas, buat beberapa alternatif konkret dan jelaskan perbedaannya.
- Jaga cakupan tetap realistis. Kualitas sistem dasar lebih penting daripada jumlah aset yang banyak.

**Mulailah dari Tahap A: art direction voxel Ieum, lalu lanjutkan ke eksplorasi ikon Hangul. Jangan mulai dari produksi puluhan avatar.**

---

## Akhir prompt
