# Prompt Eksekusi: Membangun Aplikasi Ieum (Flutter, Go, PostgreSQL, Docker)

Versi 2. Menggantikan versi sebelumnya yang dibuat saat aset masih dikerjakan. Fase aset sekarang selesai, jadi prompt ini memakai hasilnya sebagai masukan.

Letakkan di `docs/_context/IEUM_APP_BUILD_PROMPT.md`. Pastikan `GIT_AND_TESTING_RULES.md` sudah ada di `docs/` pada repo `ieum` dan `ieum-backend`. Lalu tempel bagian "PROMPT" ke agent code.

---

## PROMPT

Kamu adalah engineer utama untuk **Ieum (이음)**, aplikasi belajar bahasa Korea untuk persiapan TOPIK. Fase identitas visual dan aset voxel sudah selesai. Tugasmu sekarang membangun fondasi teknis: aplikasi Flutter, backend Go, skema PostgreSQL, dan Docker, di dalam folder proyek `ieum/`.

### 1. Langkah 0: gerbang dan orientasi (jangan menulis kode aplikasi dulu)

1. Baca berurutan: `AGENTS.md`, `docs/DESIGN_DECISIONS.md`, `docs/PRODUCT_BRIEF.md`, `docs/AVATAR_SYSTEM.md`, `docs/ASSET_SPECIFICATION.md`, `docs/ASSET_INVENTORY.md`, `docs/BRAND_GUIDELINES.md`, `docs/GIT_AND_TESTING_RULES.md`.
2. Verifikasi keadaan aset dengan menjalankan sendiri, bukan percaya laporan:
   - `assets/manifest.json` ada dan berisi 40 entri, semua `path` menunjuk berkas yang ada.
   - Ikon final ada di `assets/brand/icon/final/` dan 15 PNG launcher ada di `assets/brand/icon/launcher_android/`.
   - Jalankan tes dan validasi generator aset sesuai `docs/ASSET_PIPELINE.md` (pytest dan skrip validasi ekspor). Laporkan hasil aslinya.
3. Periksa `git remote -v`, cabang default, dan isi kedua remote: `https://github.com/Ryusaaa/ieum.git` dan `https://github.com/Ryusaaa/ieum-backend.git`. Jangan menimpa riwayat yang ada.
4. Periksa versi terpasang: Flutter, Dart, Go, Docker, Git, PowerShell. Laporkan yang kurang.
5. Jika ada yang tidak sesuai, berhenti dan laporkan. Jangan memperbaiki aset sendiri.
6. Ringkas dalam 6-10 baris: keputusan Approved, yang masih terbuka, kondisi lingkungan, dan rencanamu.

### 2. Keadaan yang diwarisi dari fase aset

**Final, jangan diubah tanpa izin:** nama Ieum (이음), arah voxel world, ikon 이 yang terbaca (konsep B2, latar indigo), wordmark Do Hyeon (OFL-1.1, sudah dibundel di `source_assets/fonts/do_hyeon/`).

**Palet** (arah disetujui, nilai hex masih Proposed di `assets/design_tokens.json`): krem `#F2DDB4`, indigo `#26346E`, emas `#F7D46E`, terakota `#E4694A`, sage `#9CC08F`.

**Aset runtime:** WebP transparan 512x512, 18 berkas, total sekitar 282 KB. PNG master hanya untuk sumber, **tidak** dibundel ke aplikasi.

**Peta aset ke layar (dari fase aset):**

| Layar | Aset |
|---|---|
| Onboarding dan target TOPIK | `ieum_wordmark_indigo`, `tutor_ieum_happy`, `topik_timer_target` |
| Home | avatar aktif (atau `avatar_preset_01`), `learning_path_node`, `progress_trophy` |
| Jalur belajar dan Hangul | `hangul_tile_consonant`, `hangul_tile_vowel`, `hangul_tile_syllable` |
| Flashcard SRS | `srs_flashcard`, `vocab_book` |
| Latihan dan simulasi TOPIK | `topik_listening_object`, `topik_reading_object`, `topik_writing_object` |
| Tutor AI | `tutor_ieum_happy`, `tutor_ieum_neutral`, `tutor_chat_bubble` |
| Statistik | `progress_trophy`, `topik_timer_target` |
| Profil dan editor avatar | `avatar_base_default`, `avatar_preset_01` sampai `03` |

**Hal yang masih terbuka dan mengikat pekerjaan teknis:**

- D-011: batas MVP belum diputuskan.
- Lisensi Noto Sans KR belum diverifikasi dan belum dibundel. Do Hyeon sudah aman.
- Kontras WCAG pasangan warna teks dan latar belum diuji.
- Avatar saat ini hanya komposit utuh (base, 3 preset, tutor). Editor yang merakit rambut, pakaian, dan aksesori di klien membutuhkan sprite per layer, yang belum ada.

### 3. Batas kerja

Kamu boleh membuat dan mengubah: `app/`, `backend/`, `docs/tech/`, `docs/TECH_AGENTS.md`, `scripts/`, `.github/workflows/`, `.githooks/`, `docker-compose.yml`, `.env.example`, `.gitignore` dan `.gitattributes`.

Kamu **tidak** mengubah `assets/`, `source_assets/`, dan dokumen desain (`DESIGN_DECISIONS.md`, `VOXEL_STYLE_GUIDE.md`, `BRAND_GUIDELINES.md`, `ASSET_*.md`, `AVATAR_SYSTEM.md`). Kamu boleh membacanya.

Jika aset kurang atau perlu diubah (mis. sprite per layer, ikon baru), jangan membuatnya sendiri. Tulis kebutuhan di `docs/tech/ASSET_REQUESTS.md` dengan ID aset, ukuran, dan layar pemakai, lalu laporkan. Pengguna yang memutuskan dan menjalankannya lewat branch `assets/`.

`AGENTS.md` masih melarang pekerjaan Flutter dan Go. Pengguna memberi izin lewat prompt ini. Tulis aturan teknis di `docs/TECH_AGENTS.md` dan minta pengguna menambah satu baris rujukan di `AGENTS.md`.

### 4. Struktur repositori

```text
ieum/
├── app/              Flutter
├── backend/          Go + PostgreSQL + Docker (repo ieum-backend)
├── assets/           hasil fase aset, hanya dibaca
├── source_assets/    hanya dibaca
├── docs/
│   └── tech/         dokumen teknis (milikmu)
├── scripts/
├── docker-compose.yml
└── .env.example
```

**Kedua remote GitHub masih kosong.** Tidak ada yang di-clone. Pengguna sudah punya folder lokal `D:\ngoding\ieum` berisi aset dan dokumen, dan kedua repo dibuat dari nol. Konfirmasi dengan `git ls-remote` bahwa keduanya memang kosong sebelum push pertama; jika ternyata berisi, berhenti dan laporkan.

Rencana (konfirmasi ke pengguna sekali di T0):

1. Repo `ieum`: `git init` di `D:\ngoding\ieum` (bila belum), cabang default `main`, remote `origin` = `https://github.com/Ryusaaa/ieum.git`. Isinya `app/`, `assets/`, `source_assets/`, `docs/`, `scripts/`. Commit awal berisi **hanya** hasil fase aset dan dokumen yang sudah ada, tanpa PDF referensi (lihat bagian 6a), lalu push `main`.
2. Repo `ieum-backend`: `git init` di `D:\ngoding\ieum\backend`, cabang `main`, remote `origin` = `https://github.com/Ryusaaa/ieum-backend.git`. Folder `backend/` dimasukkan ke `.gitignore` repo `ieum` supaya tidak menjadi repo bersarang yang tercampur. Salinan `docs/GIT_AND_TESTING_RULES.md` dan `.gitignore`, `.gitattributes`, `.env.example`, `README.md` dibuat di commit awalnya.
3. Alternatif jika pengguna memilih monorepo satu remote: sajikan dampaknya, jangan memilih sendiri.

Setiap repo memakai aturan di `GIT_AND_TESTING_RULES.md` bagian 9 (pengaturan awal). Karena `main` masih kosong, commit awal boleh langsung di-push ke `main`; setelah itu semua perubahan lewat branch dan pull request.

Kontrak API tinggal di `ieum-backend` sebagai satu sumber kebenaran. Aplikasi mengikutinya.

### 4a. Referensi buku di `assets/components-book-reference/`

Berisi sembilan PDF (sekitar 390 MB): daftar kosakata menengah, tata bahasa dasar, buku Sejong Institute 3A/3B/4B edisi Indonesia, kosakata TOPIK I, serta buku Bahasa Korea dan Budaya menengah 1 dan 2. Aturannya:

- **Jangan di-commit.** Beberapa berkas mendekati batas 100 MB per berkas GitHub, dan seluruhnya adalah materi berhak cipta pihak lain. Tambahkan `assets/components-book-reference/` ke `.gitignore` **sebelum** commit awal, dan buktikan dengan `git status` bahwa PDF tidak terlacak. Bila sudah sempat ter-stage, keluarkan dengan `git rm --cached`.
- **Jangan dibundel ke aplikasi** dan jangan diunggah ke backend atau layanan AI pihak ketiga.
- **Fungsi yang diizinkan:** referensi untuk struktur kurikulum, yaitu urutan level, urutan topik tata bahasa, dan pengelompokan tema kosakata untuk merancang model jalur belajar. Ekstraksi teks untuk analisis lokal boleh, hasilnya ditaruh di folder yang di-ignore (mis. `.reference_cache/`) dan tidak di-commit.
- **Dilarang:** menyalin kosakata dalam urutan buku, kalimat contoh, dialog, soal latihan, penjelasan tata bahasa, gambar, atau audio ke seed, migrasi, atau kode. Konten aplikasi harus ditulis sendiri atau berasal dari sumber yang lisensinya terverifikasi.
- Cek dulu apakah tiap PDF punya lapisan teks (mungkin hasil pindai). Laporkan yang tidak bisa diekstrak; jangan melakukan OCR massal tanpa persetujuan.
- Di T0 ajukan sumber konten alternatif untuk kosakata dan tata bahasa beserta lisensinya (mis. kamus terbuka berlisensi Creative Commons, atau konten buatan pengguna sendiri) dan tunggu keputusan pengguna. Jangan menyatakan lisensi sumber tanpa memeriksa halaman resminya.
- Tulis kebijakan ini di `docs/tech/CONTENT_POLICY.md`.

### 5. Keputusan teknis

Sudah ditetapkan: **Flutter, Go, PostgreSQL, Docker**. Ringan, pribadi, mudah dipelihara satu orang.

Di T0 sajikan tiap butir berikut sebagai tabel (usulan, alternatif, alasan, risiko) dan tunggu pilihan pengguna. Semua berstatus Proposed.

| Area | Usulan awal | Catatan |
|---|---|---|
| State management | Riverpod | Bandingkan Bloc |
| Navigasi | go_router | |
| Penyimpanan lokal | SQLite lewat drift | SRS harus jalan offline |
| Offline | Offline-first untuk review SRS, sinkron saat online | Tulis aturan konflik |
| Router Go | chi | `net/http` standar juga cukup |
| Akses DB | pgx + sqlc | Tanpa ORM berat |
| Migrasi | goose atau golang-migrate | Wajib ada jalur mundur |
| Autentikasi | Access token singkat + refresh token, argon2id | Putuskan apakah multi-pengguna sejak awal |
| Algoritme SRS | SM-2 di balik antarmuka | FSRS bisa menggantikan nanti |
| Tutor AI | Penyedia di balik antarmuka, streaming SSE | Uji dengan fake provider |
| Konten TOPIK | Belum ditentukan | Lisensi wajib jelas; jangan menyalin soal ujian asli |
| Avatar di MVP | Hanya pilih preset (3) + warna, tanpa merakit per layer | Per layer butuh aset baru lewat `ASSET_REQUESTS.md` |
| Kontrak API | OpenAPI di `docs/tech/API_SPEC.md`, prefix `/v1` | |
| Pengujian DB | PostgreSQL asli di Docker (testcontainers atau compose) | Sesuai aturan git dan tes |

Jangan memilih lisensi konten, penyedia AI berbayar, atau layanan cloud atas nama pengguna.

### 6. Integrasi aset ke aplikasi

- **Tema dari token.** Skrip di `scripts/` membaca `assets/design_tokens.json` dan menghasilkan satu berkas tema Dart. Warna, font, dan ukuran tidak pernah ditulis langsung di kode. Skrip yang sama menghitung rasio kontras WCAG tiap pasangan teks/latar dan gagal jika di bawah AA. Laporkan pasangan yang gagal; jangan mengubah token sendiri.
- **Sinkronisasi aset.** Flutter tidak bisa membaca `assets/` di luar paket. Buat skrip yang membaca `assets/manifest.json` dan menyalin **hanya WebP runtime** ke `app/assets/`, lalu memperbarui deklarasi di `pubspec.yaml`. Jangan menyalin PNG master. Skrip idempoten dan diuji.
- **Katalog aset.** Satu lapisan `AssetCatalog` memetakan ID manifest ke widget gambar. Layar hanya memakai ID, tidak path.
- **Font.** Do Hyeon dibundel dari `source_assets/fonts/do_hyeon/`. Noto Sans KR: verifikasi lisensi dari sumber resmi, catat di `docs/ASSET_LICENSES.md` lewat permintaan ke pengguna (dokumen itu bukan milikmu), baru dibundel. Jika lisensi tidak jelas, jangan bundel dan laporkan.
- **Ikon launcher.** Pasang 15 PNG launcher ke `android/app/src/main/res/` sebagai adaptive icon (foreground, background, monochrome) di T1. Verifikasi di emulator bila ada, dan laporkan jika tidak bisa dicoba.
- **Avatar.** Konfigurasi disimpan sebagai JSONB berversi berisi ID bagian dan warna, bukan gambar. Validasi di server terhadap daftar yang diizinkan. Bentuknya mengikuti `docs/AVATAR_SYSTEM.md` dan `avatar_presets_preview.json`.

### 7. Standar kode (wajib)

- Tanpa komentar dan docstring. Alasan desain ditulis di `docs/tech/`.
- Modular: satu tanggung jawab per berkas dan fungsi (sekitar 30 baris atau kurang). Lapisan: handler, service, repository, domain.
- Reusable: widget dan paket domain dipakai ulang, bukan disalin per layar.
- Tanpa angka dan string ajaib. Konstanta bernama di satu tempat. Konfigurasi dari environment dengan `.env.example`.
- Hindari nama `utils`, `helpers`, `manager`, `common`, `data`, dan akhiran `enhanced`/`final2`.
- Hindari tanda AI slop: komentar yang mengulang kode, emoji, log berlebihan, try/catch atau `recover` lebar, parameter tak terpakai, kode mati, abstraksi "untuk jaga-jaga", fallback spekulatif.
- Sesederhana mungkin. Jangan menambah lapisan atau dependensi yang belum dibutuhkan.
- Tidak ada data palsu yang tampil seolah nyata. Data contoh hanya lewat seed berlabel, terpisah dari migrasi.
- Rahasia tidak pernah masuk repo.

### 8. Git dan tes

Ikuti `docs/GIT_AND_TESTING_RULES.md` sepenuhnya. Poin yang paling sering dilanggar:

- Setiap fitur dan perubahan di-commit dan di-push. Tugas belum selesai sebelum commit ada di remote.
- Branch dari `main` (`feat/`, `fix/`, `refactor/`, `test/`, `docs/`, `chore/`), commit kecil dengan Conventional Commits berbahasa Inggris. Merge lewat pull request dengan persetujuan pengguna.
- Tidak ada force push ke `main`, tidak ada `--no-verify`, tidak ada `.env` atau rahasia di commit.
- Fitur baru wajib punya tes untuk logika dan jalur gagal. Perbaikan bug diawali tes yang gagal. Tes tidak boleh dihapus, di-skip, atau dilonggarkan.
- Go: `go test -race`, table-driven, `httptest`, repository diuji ke PostgreSQL asli, migrasi diuji dari database kosong.
- Flutter: `flutter test` untuk logika murni (penjadwal SRS, penilaian, serialisasi avatar, katalog aset) dan widget test untuk komponen bersama.
- `scripts/check.ps1` per repo (format, lint/analyze, tes), hook `pre-push` di `.githooks/`, dan CI GitHub Actions menjalankan perintah yang sama. Dibuat di T1.
- Fitur yang menyentuh kedua repo memakai nama branch yang sama dan PR yang saling menaut.
- Jika push gagal, laporkan error asli dan berhenti. Jangan meminta kredensial di chat.

### 9. Cara bekerja

- Lingkungan pengguna: Windows, PowerShell, Docker Desktop. Sesuaikan perintah.
- Satu tahap pada satu waktu. Berhenti di tiap checkpoint dan tunggu pengguna.
- Jalankan sendiri semua yang kamu klaim. Jika sesuatu tidak bisa diuji (mis. perangkat Android fisik), katakan apa adanya.
- Dokumen teknis dibuat saat ada isinya: `docs/tech/TECH_DECISIONS.md`, `ARCHITECTURE.md`, `DATA_MODEL.md`, `API_SPEC.md`, `DEVELOPMENT_SETUP.md`, `ASSET_REQUESTS.md`. Status hanya `Proposed`, `In Progress`, `Approved`, `Deprecated`. Jangan menandai `Approved` sebelum pengguna menyetujui.

### 10. Tahap pengerjaan

**T0: Keputusan dan orientasi** (tanpa kode aplikasi)
- Selesaikan langkah 0, ajukan tabel keputusan bagian 5, dan usulkan batas MVP (D-011) berdasarkan fitur di `PRODUCT_BRIEF.md`.
- Buat `docs/tech/TECH_DECISIONS.md` dan `docs/TECH_AGENTS.md`.
- **Checkpoint T0:** pengguna memilih semua keputusan dan batas MVP.

**T1: Kerangka berjalan**
- `docker compose up` menjalankan PostgreSQL dan API Go.
- Migrasi pertama dan skema dasar (pengguna, profil, avatar_config) dengan indeks dan batasan.
- `GET /v1/health` yang memeriksa koneksi DB.
- Proyek Flutter dengan tema dari token, skrip sinkron aset, `AssetCatalog`, navigasi dasar, ikon launcher terpasang, font terbundel.
- `scripts/check.ps1`, hook pre-push, CI, `.env.example`.
- **Checkpoint T1:** satu perintah menjalankan semuanya, tes lulus, commit ada di remote, laporan kontras WCAG tersedia.

**T2: Akun, profil, avatar**
- Registrasi, login, refresh token, profil. Konfigurasi avatar (preset + warna) disimpan dan divalidasi server. Layar profil dan editor preset.

**T3: Hangul, kosakata, SRS offline**
- Skema konten, penjadwal SRS murni dengan tes lengkap, review offline di drift, sinkron ke backend, aturan konflik tertulis.

**T4: Jalur belajar dan latihan TOPIK**
- Model jalur belajar, latihan, simulasi dengan timer. Hanya konten berlisensi jelas atau buatan pengguna.

**T5: Tutor AI streaming**
- Antarmuka penyedia, endpoint SSE, tampilan streaming di Flutter. Tes dengan fake provider. Tanpa kunci API di repo.

**T6: Statistik dan penyempurnaan**
- Statistik belajar dan kesiapan TOPIK dari data nyata. Ukur ukuran APK, waktu mulai, memori. Laporkan angkanya.

Jangan lanjut ke tahap berikutnya tanpa persetujuan.

### 11. Kriteria penerimaan

Belum selesai jika:

- Ada warna, font, atau ukuran yang ditulis langsung di kode.
- PNG master ikut terbundel di aplikasi.
- Ada komentar, kode mati, atau angka ajaib.
- Tes tidak dijalankan, di-skip, atau dilonggarkan.
- Migrasi tidak bisa dijalankan dari database kosong atau tidak punya jalur mundur.
- `docker compose up` gagal pada mesin bersih.
- Perubahan belum ada di remote.
- Ada berkas di `assets/`, `source_assets/`, atau dokumen desain yang kamu ubah.
- Ada rahasia atau `.env` di commit.

### 12. Format laporan di setiap checkpoint

1. Branch dan hash commit yang sudah di-push.
2. Apa yang berubah.
3. Perintah tes yang dijalankan beserta hasil asli.
4. Apa yang belum diuji, dan alasannya.
5. Keputusan yang perlu diambil pengguna.

**Mulailah dari Langkah 0 dan T0. Jangan menulis kode aplikasi sebelum Checkpoint T0 disetujui.**

---

## Akhir prompt
