# Prompt Lanjutan Aset: Sprite Avatar per Layer dan Ekspresi

Simpan di `docs/_context/IEUM_SPRITE_NEXT_PROMPT.md`. Tempel bagian "PROMPT" ke agent **aset** (bukan agent teknis). Bisa berjalan paralel dengan agent teknis karena menyentuh folder berbeda.

---

## PROMPT

Lanjutkan fase aset Ieum (이음). Baca `AGENTS.md`, `docs/DESIGN_DECISIONS.md`, `docs/VOXEL_STYLE_GUIDE.md`, `docs/AVATAR_SYSTEM.md`, `docs/ASSET_SPECIFICATION.md`, `docs/ASSET_PIPELINE.md`, `docs/ASSET_INVENTORY.md`, dan `docs/tech/ASSET_REQUESTS.md` bila sudah ada. Ikuti semua aturan di `AGENTS.md`, termasuk standar kode (tanpa komentar, modular, tanpa angka ajaib, tes) dan `docs/GIT_AND_TESTING_RULES.md` (branch `assets/<topik>`, commit kecil, push, tes hijau).

### Latar belakang

Avatar saat ini hanya komposit utuh: base, 3 preset, dan tutor dengan 2 ekspresi (happy, neutral). Editor avatar di Flutter belum bisa merakit rambut, pakaian, dan aksesori karena tidak ada sprite per layer. Karakter tutor juga belum punya lima ekspresi yang direncanakan.

### Tujuan

Buat sprite per layer yang bisa ditumpuk di klien tanpa merender ulang, sesuai `AVATAR_SYSTEM.md`. Cakupan tetap kecil dan terbukti.

Cakupan:

- Layer badan (base) tanpa rambut, pakaian, dan aksesori.
- 4 rambut, 4 pakaian, 4 aksesori.
- 5 ekspresi avatar: netral, senang, berpikir, terkejut, bangga.
- 5 ekspresi tutor Ieum dengan gaya yang sama (happy dan neutral yang ada dirender ulang bila perlu agar konsisten).
- Opsional bila murah: varian warna rambut dan pakaian lewat palet, bukan berkas baru. Rekomendasikan salah satu: pewarnaan di klien (satu sprite grayscale/mask + warna) atau berkas per warna. Jelaskan dampak ukuran dan kualitas, lalu minta keputusan pengguna sebelum mengerjakan.

### Aturan teknis

- Semua layer memakai kanvas 512×512, kamera 3/4 depan yang sama (yaw 18°, pitch 14°), skala voxel, dan titik pivot yang sama dengan base. Sprite harus **registrasi sempurna**: menumpuk tanpa offset.
- Tetapkan dan dokumentasikan urutan z (badan, pakaian, wajah/ekspresi, rambut, aksesori) dan area occlusion (mis. rambut menutup dahi, topi menutup rambut).
- Tulis aturan kompatibilitas antarbagian sebagai data (mis. JSON), bukan di logika klien: bagian mana yang tidak boleh dikombinasikan dan alasannya.
- Tes otomatis wajib:
  - Semua layer berukuran sama dan memiliki alpha benar tanpa halo tepi.
  - Komposit layer base + bagian preset harus sama dengan sprite preset yang ada (selisih piksel di bawah ambang yang kamu tetapkan dan laporkan).
  - Seluruh kombinasi yang dinyatakan kompatibel dirender sekali ke contact sheet dan **dilihat sendiri** sebelum melapor (tidak ada tembus, tidak ada celah).
- Ekspor WebP transparan untuk runtime (kualitas dan metode seperti ekspor sebelumnya) dan PNG master. Laporkan total ukuran dan ukuran per berkas. Bandingkan dengan target di `ASSET_SPECIFICATION.md`; jika melebihi, jelaskan dan usulkan solusi.
- Nama berkas snake_case sesuai contoh, mis. `avatar_hair_short_01.webp`, `avatar_outfit_casual_01.webp`, `avatar_accessory_glasses_01.webp`, `avatar_expression_proud.webp`, `tutor_expression_thinking.webp`.
- Simpan sumber yang dapat diedit di `source_assets/`. Perbarui `assets/manifest.json` hanya untuk berkas yang benar-benar ada dan lolos validasi.
- Perbarui `docs/AVATAR_SYSTEM.md` (dari kerangka menjadi spesifikasi nyata berisi daftar bagian, urutan z, kompatibilitas, skema konfigurasi), `docs/ASSET_INVENTORY.md`, `docs/ASSET_PIPELINE.md`, dan `docs/DESIGN_DECISIONS.md`.
- Skema konfigurasi avatar harus tetap berbentuk ID bagian + warna, versi skema bernomor, dan dicatat sebagai kontrak yang dibaca agent teknis. Jangan mengubahnya diam-diam setelah dipublikasikan; bila perlu, naikkan versi dan catat.

### Hal yang tidak dikerjakan

- Jangan menyentuh `app/` dan `backend/`.
- Jangan menambah bagian di luar cakupan di atas, dan jangan membuat aset baru untuk dunia belajar kecuali ada permintaan di `docs/tech/ASSET_REQUESTS.md`.
- Jangan menandai apa pun `Approved`. Tunggu persetujuan pengguna.
- Jangan menyatakan sesuatu dibuat atau diuji bila belum.

### Checkpoint

Berhenti di **Checkpoint C2**. Berikan contact sheet: semua layer, semua kombinasi preset, lima ekspresi avatar dan tutor, dan pratinjau pada ukuran kecil. Laporkan: apa yang dibuat, hasil tes, ukuran file, kegagalan jujur, keputusan yang perlu diambil pengguna (terutama pewarnaan), dan yang belum diperiksa.

---

## Akhir prompt
