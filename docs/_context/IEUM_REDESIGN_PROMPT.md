# Prompt Eksekusi: Redesign Ieum (Antigravity)

Status dokumen: Proposed. Letakkan di `docs/_context/IEUM_REDESIGN_PROMPT.md` pada repo `ieum`, lalu tempel bagian PROMPT ke Antigravity.

Gambaran proyek di bagian 1 berasal dari ringkasan pengguna (v0.2.3, commit `82d97a0`), bukan dari pembacaan kode. Agent wajib memverifikasinya di repositori sebelum mengandalkannya.

---

## PROMPT

Bertindaklah sebagai **senior Flutter engineer dan mobile UI/UX designer** untuk **Ieum (이음)**. Aplikasinya sudah berjalan. Tugasmu **redesign dan perbaikan**, bukan membangun dari nol. Kerjakan bertahap dengan checkpoint. Jangan mengubah backend kecuali bagian 5.5 mengharuskannya.

### 1. Konteks

- Ieum: aplikasi mobile belajar bahasa Korea, dari Hangul sampai persiapan TOPIK I-II. Repo: `Ryusaaa/ieum` (Flutter + aset) dan `Ryusaaa/ieum-backend` (Go + PostgreSQL). Lisensi MIT.
- Flutter dengan Riverpod 2, GoRouter, dan `flutter_scene` untuk model 3D `.glb`. Sistem aset voxel dibuat prosedural lewat mesin Python di `source_assets/voxel_engine/` dan `source_assets/stage_f_assets/`.
- Fitur berjalan: autentikasi + mode offline, dashboard dengan panggung 3D, Ruang Voxel 3D, studio Hangul, kosakata SRS (SM-2), simulasi TOPIK, tutor AI streaming, builder avatar, feeds.
- Lingkungan pengguna: Windows + PowerShell, Antigravity sebagai agent. Semua perintah harus berjalan di PowerShell.
- Buku referensi latihan ada di `assets/components-book-reference/` (lokal: `D:\ngoding\ieum\assets\components-book-reference\`). **Pakai hanya file `.md`.** Abaikan semua `.pdf`, termasuk tiga PDF Sejong (3A, 3B, 4B) yang belum punya versi Markdown. Rinciannya di bagian 5.4.

### 2. Tujuan redesign

1. **Palet lebih redup.** Palet sekarang terlalu cerah dan tampak seperti keluaran AI.
2. **Pemilihan latihan TOPIK tidak pindah halaman.** Pengguna memilih langsung di layar TOPIK saat ingin berlatih.
3. **Latihan dan simulasi TOPIK fullscreen.** Tidak ada UI lain yang terlihat selama sesi.
4. **Penilaian lebih akurat.**
5. **Konten latihan dari buku yang sudah dikonversi ke Markdown**, di `assets/components-book-reference/` (hanya file `.md`).
6. **Aset gabungan 3D voxel dan sprite 2D voxel.**
7. **UI ringan namun interaktif dan menarik; UX jelas.**

### 3. Aturan kerja (wajib)

**Kode**
- Tanpa komentar dan tanpa docstring. Alasan desain ditulis di `docs/`.
- Modular, reusable, satu tanggung jawab per kelas dan fungsi. Organisasi per fitur.
- Tanpa angka ajaib: warna, spasi, radius, durasi, dan ukuran dari token, bukan literal di widget.
- Penamaan jelas; hindari `utils`, `helpers`, `manager`, `common`, `data`.
- Tanpa tanda AI slop di kode: komentar yang mengulang kode, log berlebihan, error ditelan, kode mati, abstraksi "untuk jaga-jaga", dependensi baru tanpa kebutuhan.
- Menambah dependensi baru: tanya dulu, sebut alasan, ukuran, dan lisensinya.

**Git dan tes** (ikuti `docs/GIT_AND_TESTING_RULES.md` bila ada)
- Setiap fitur dan perubahan: branch (`feat/`, `fix/`, `refactor/`, `assets/`), commit Conventional Commits, tes, push.
- Setiap fitur dan perbaikan bug punya unit test. Bug diawali tes yang gagal. Dilarang menghapus atau melonggarkan tes agar lulus.
- Sebelum push jalankan: `dart format --set-exit-if-changed .`, `flutter analyze`, `flutter test`. Laporkan hasil nyata.
- **Jangan push tag versi tanpa izin.** Tag memicu `release.yml` dan menerbitkan APK ke GitHub Releases yang publik.
- Perubahan yang menyentuh dua repo memakai nama branch yang sama dan PR yang saling menaut.

**Kejujuran**
- Jangan menyatakan sesuatu dibuat, diuji, atau lebih cepat tanpa menjalankannya. Laporkan juga kegagalan.
- Penilaian visual (apakah palet "tidak terlihat AI") adalah keputusan pengguna di checkpoint, bukan klaim agent.
- Status dokumen dan keputusan: `Proposed`, `In Progress`, `Approved`, `Deprecated`. Tandai `Approved` hanya setelah pengguna menyetujui.
- Satu checkpoint pada satu waktu. Berhenti dan tunggu.

### 4. Skill yang dipakai

Skill di Antigravity dipicu agent lewat kecocokan `description`, atau dipanggil dengan menyebut namanya. Lokasi: proyek `.agents/skills/`, global `~/.gemini/config/skills/`. Mulai dengan menjalankan `What skills are available?` dan cocokkan dengan daftar di bawah. Skill yang tidak terpasang diabaikan; jangan memasang skill baru tanpa izin.

Skill ini ditulis untuk web, React Native/Expo, dan Apple. Tidak ada yang khusus Flutter. Pakai **metodologinya**, tetapi semua keluaran harus berupa kode Flutter.

| Tahap | Pakai langsung | Catatan |
|---|---|---|
| R0 audit | `mobile-design-review`, `reviewing-interface-quality` | Rubrik dan skor; abaikan butir khusus React Native |
| R1 palet | `mobile-design-system`, `building-accessible-interfaces` | Hasilnya token + `ThemeExtension` Flutter, bukan file theme React Native |
| R2 TOPIK | `designing-user-experience`, `mobile-nav-plan`, `mobile-redesign-screen` | Alur, state loading/kosong/error, teks tombol, sheet vs route |
| R4 poles | `mobile-redesign-app` (hanya dalam batas tahap ini), `reviewing-interface-quality` | Review sebelum tiap checkpoint |
| Semua | `design-taste-frontend`, `hallmark` | Hanya sebagai acuan menilai "tampak AI"; jangan hasilkan kode web |
| Commit | `caveman-commit` | Format Conventional Commits padat. Jangan pakai mode caveman untuk laporan keputusan |

Hanya konsep (tanpa mengikuti kodenya): `designing-frontend-interfaces`, `expo-animation` (spring vs timing, haptic), `expo-mascot`, `hig-foundations` (hanya bila iOS nanti).

Lewati: semua `expo-*` lain, `eas-*`, `hig-*` lainnya, `applying-themes`, `clone-website`, `dimensional-drawing*`, `opencode`, `report`, `snippets`, `cavecrew`, `caveman-compress`, `caveman-stats`, `caveman-help`.

`find-skills`: boleh dipakai untuk mencari skill Flutter, Material 3, atau pengujian Dart, tetapi **tanya pengguna sebelum memasang**; skill pihak ketiga berisi instruksi yang akan kamu ikuti.

Yang tidak punya skill, jadi ikuti bagian 5 sampai 8 langsung: Flutter, `flutter_scene`, Riverpod/GoRouter, konten dan penilaian TOPIK.

### 5. Tahap dan checkpoint

#### R0 — Audit (tanpa mengubah kode aplikasi)

0. **Pengaman dulu (satu-satunya perubahan yang diizinkan di R0):** periksa `git status` dan `git ls-files assets/components-book-reference`. Folder itu sekitar 487 MiB (PDF 372 MiB, MD 115 MiB). Bila belum diabaikan, tambahkan `assets/components-book-reference/` ke `.gitignore` dan commit **hanya** `.gitignore` sebelum commit apa pun. Jangan memakai `git add .` atau `git add -A` sebelum ini beres. Bila folder sudah pernah terlacak, laporkan dan jangan menulis ulang riwayat tanpa izin.
1. Baca `README`, `docs/`, `pubspec.yaml`, struktur `app/`, dan `ci.yml`. Verifikasi ringkasan di bagian 1.
2. **Baseline terukur** (mode profile, perangkat nyata kelas menengah atau rendah bila ada; bila tidak, katakan): ukuran APK rilis, waktu mulai dingin, frame time layar dashboard (ada 3D) dan layar TOPIK. Simpan di `docs/BASELINE.md`. Semua klaim performa berikutnya dibandingkan dengan ini.
3. **Audit visual** dengan skill di tabel: daftar warna, radius, bayangan, gradien, dan font yang ditulis langsung di widget (literal). Tandai pola yang tampak generik.
4. **Audit TOPIK**: peta alur layar dan state, seluruh kode yang menghitung skor, level, dan kesiapan. Tulis aturan yang sekarang dipakai, dan di mana menyimpang dari bagian 5.3.
5. **Audit konten** (hanya `.md` di `assets/components-book-reference/`): untuk tiap file, jenis isi sebenarnya (kosakata, tata bahasa, teks bacaan, atau soal ujian), struktur, dan tiga contoh. Periksa apakah ada gambar base64 (`data:image`) yang menggembungkan file. Periksa juga apakah folder itu terdaftar di `pubspec.yaml` (artinya ikut masuk APK).
6. **Audit aset 3D**: apakah `.glb` dimuat lewat konversi saat build (`dart run flutter_scene:init`, menghasilkan `.fsceneb`) atau `Node.fromGlbAsset` saat runtime; versi `flutter_scene` yang dipakai dan apakah dikunci.
7. Ajukan pertanyaan ini kepada pengguna dan tunggu jawaban:
   - Format ujian default yang disimulasikan: kertas (PBT) atau iBT (bagian 5.3)?
   - Lisensi tiap buku sumber (bagian 5.4).
   - Cara menangani Simulasi penuh, karena buku yang ada bukan kumpulan soal ujian (bagian 5.4).
   - Audio listening: dari mana (TTS dari transkrip, rekaman, atau ditunda)?
   - Apakah mode gelap dipertahankan?

**Checkpoint R0:** `docs/BASELINE.md`, temuan audit, dan jawaban pertanyaan.

#### R1 — Palet dan token

1. Jadikan token **satu sumber**: file token (usulan `assets/design_tokens.json`) dibaca mesin aset Python dan menghasilkan konstanta Dart. Tes memastikan keduanya sama.
2. Terapkan palet usulan di bawah. Ganti semua literal warna, radius, dan spasi di widget dengan token. Buat `ThemeExtension`.
3. Terbitkan ulang **semua** aset (sprite dan `.glb`) dari mesin Python dengan palet baru. Bandingkan ukuran file sebelum dan sesudah. Aset lama diarsipkan di `assets/_archive_deprecated/`, bukan dihapus.
4. Tes kontras otomatis untuk pasangan teks/latar yang dipakai (batas 4,5:1 teks normal, 3:1 teks besar dan komponen UI).
5. Tulis `docs/DESIGN_SYSTEM.md`: token, aturan pemakaian aksen, dan daftar hal yang dihindari (bagian 8).

**Palet usulan (Proposed; nilai kontras dihitung, bukan perkiraan):**

| Token | Hex | Dipakai untuk |
|---|---|---|
| `paper` | `#E6DCC6` | Latar utama |
| `surface` | `#EFE8D6` | Kartu dan panel |
| `sand` | `#C8B38C` | Garis, permukaan sekunder |
| `ink` | `#2B3552` | Teks utama, tombol gelap |
| `ink_soft` | `#4D5775` | Teks sekunder |
| `ochre` | `#C7A25A` | Sorotan kecil, badge (bukan teks di atas `paper`) |
| `clay` | `#8F4A33` | Aksi utama (CTA), salah/peringatan |
| `moss` | `#94A890` | Benar, progres |
| `night` | `#1F2535` | Latar mode gelap |
| `night_surface` | `#2A3248` | Kartu mode gelap |

Kontras: `ink` di `paper` 8,89; `ink_soft` di `paper` 5,25; `paper` di `clay` 4,83; `ink` di `ochre` 5,04; `ink` di `moss` 4,77; `paper` di `night` 11,22. Palet lama gagal di satu pasangan penting: krem di atas terakota hanya 2,46.

Aturan pakai: satu aksen utama per layar (`clay`), sisanya netral. Benar/salah tidak boleh hanya dibedakan warna; tambahkan ikon atau teks. Palet ini usulan: pengguna menilai tampilannya di checkpoint dan boleh meminta penyesuaian.

**Checkpoint R1:** tangkapan layar sebelum/sesudah (dashboard, TOPIK, flashcard, avatar), laporan ukuran aset, tes kontras hijau, dan penilaian pengguna.

#### R2 — TOPIK: pemilihan inline, sesi fullscreen, penilaian, konten

Detail di bagian 5. Urutan: (a) mesin penilaian murni + tes, (b) pipeline konten, (c) pemilihan inline, (d) sesi fullscreen, (e) layar hasil.

**Checkpoint R2:** satu simulasi penuh dari memilih sampai hasil di perangkat atau emulator, tes penilaian hijau, laporan validasi konten.

#### R3 — Aset gabungan 3D + 2D

Detail di bagian 6.

**Checkpoint R3:** contact sheet aset, tabel pemakaian 3D vs 2D per layar, ukuran APK dibanding baseline.

#### R4 — Poles interaksi dan performa

Detail di bagian 7. Review dengan `reviewing-interface-quality` sebelum checkpoint.

**Checkpoint R4:** perbandingan terhadap `docs/BASELINE.md`, daftar yang belum diperiksa.

---

### 5. Spesifikasi TOPIK

#### 5.1 Pemilihan inline (tanpa pindah halaman)

- Di layar TOPIK, tombol "Mulai latihan" membuka **panel pemilihan di tempat** (bottom sheet atau panel yang mengembang di dalam layar yang sama), bukan route baru.
- Isi panel, urut: jenis ujian (TOPIK I / II), mode (**Latihan** per bagian atau **Simulasi** penuh), bagian (듣기 / 읽기 / 쓰기), sumber buku, jumlah soal (hanya mode latihan), tombol "Mulai".
- Pilihan terakhir diingat dan diisi otomatis. Satu ketukan untuk mengulang sesi sebelumnya.
- Perbedaan mode ditampilkan jelas di panel: **Latihan** = boleh jeda, umpan balik langsung opsional, timer opsional. **Simulasi** = timer sesuai format ujian, tanpa umpan balik sampai selesai.
- Panel harus rapi di teks besar 1,6× dan layar kecil; ada tes widget.

#### 5.2 Sesi fullscreen

- Saat "Mulai" ditekan, sesi mengambil alih seluruh layar: tanpa bottom navigation, app bar, avatar, atau panggung 3D. Implementasi (rute di luar shell GoRouter atau lapisan di atas shell) diputuskan di rencana R2 dan dijelaskan alasannya.
- Mode imersif Android (`SystemUiMode.immersiveSticky`), dipulihkan pasti saat sesi berakhir atau layar dibuang (tangani juga keluar paksa).
- Chrome minimal: bilah tipis berisi nomor soal, timer, dan tombol navigator soal (grid soal di sheet). Tanpa notifikasi streak, konfeti, atau animasi dekoratif selama sesi.
- Tombol kembali dan gestur kembali ditangani (`PopScope`) dengan dialog konfirmasi: lanjut, simpan lalu keluar, atau akhiri.
- Timer simulasi memakai **tenggat berbasis waktu** (bukan menghitung tick), jadi benar setelah aplikasi di latar belakang atau layar mati.
- Status sesi (jawaban, sisa waktu, posisi) disimpan berkala agar bisa dilanjutkan bila proses dimatikan sistem.
- Layar tetap menyala selama sesi. Bila perlu paket baru untuk itu, tanya dulu.
- Tes: timer setelah jeda dan resume, konfirmasi keluar, pemulihan sesi, dan pemulihan UI sistem.

#### 5.3 Penilaian

Penilaian tidak boleh menyamakan dua skema ujian yang berbeda. Format ujian adalah **data berversi**, bukan angka di dalam kode.

Fakta berikut sudah diperiksa terhadap sumbernya (lihat Lampiran). Konfirmasi lagi ke sumber resmi (topik.go.kr) sebelum dijadikan data final, dan catat tanggal pemeriksaannya.

**Kertas (PBT):**

| | TOPIK I (200) | TOPIK II (300) |
|---|---|---|
| Listening | 30 soal, 40 menit, 100 poin | 50 soal, 60 menit, 100 poin |
| Reading | 40 soal, 60 menit, 100 poin | 50 soal, 70 menit, 100 poin |
| Writing | tidak ada | 4 soal, 50 menit, 100 poin |
| Batas level | L1 ≥ 80, L2 ≥ 140 | L3 ≥ 120, L4 ≥ 150, L5 ≥ 190, L6 ≥ 230 |

**iBT** (dari panduan kandidat HKEAA, Sep 2025; skala berbeda):

| | TOPIK I (400) | TOPIK II (600) |
|---|---|---|
| Listening | 26 soal, 30 menit | 30 soal, 35 menit |
| Reading | 26 soal, 40 menit | 30 soal, 40 menit |
| Writing | tidak ada | 3 soal, 50 menit |
| Batas level | L1 121-235, L2 236-400 | L3 191-290, L4 291-360, L5 361-430, L6 431-600 |

Belum terverifikasi: poin per soal. Poin tiap soal berbeda-beda dan jangan dikarang. Ambil dari tabel skor atau kunci jawaban di sumber buku. Bila tidak ada, pakai pembagian rata (100 ÷ jumlah soal) dan **beri label "estimasi"**.

Aturan mesin penilaian:
- Fungsi murni dan deterministik: `skor(format, bagian, jawaban, kunciJawaban)` dan `level(format, total)`. Tanpa akses jaringan atau jam global.
- Soal tanpa kunci jawaban **dikeluarkan dan ditandai**, tidak dihitung diam-diam. Jawaban kosong = 0 poin, tanpa pengurangan.
- Level hanya dihitung bila semua bagian format itu terisi. Bila tidak, tampilkan skor per bagian saja.
- Hasil selalu berlabel **estimasi**, bukan skor resmi.
- **Writing tidak bisa dinilai mesin secara akurat.** Pilihan yang diajukan di rencana R2 (pengguna memutuskan): (a) penilaian mandiri dengan rubrik, (b) masukan dari tutor AI dengan keterangan bahwa itu bukan skor resmi, atau (c) keduanya. Estimasi level dengan writing yang dinilai sendiri ditampilkan sebagai **rentang**.
- Metrik "kesiapan TOPIK": minimal jumlah percobaan sebelum tampil, bobot lebih besar pada percobaan terbaru, tampil sebagai rentang bila data sedikit.
- Tes golden dengan hasil yang dihitung tangan: semua benar, semua kosong, tepat di batas level (79/80, 139/140, 119/120, 149/150, 189/190, 229/230), soal tanpa kunci, bagian tidak lengkap, dan perpindahan format.
- Layar hasil: skor per bagian, waktu per soal, jawaban salah beserta penjelasan, dan kirim jawaban salah ke antrean SRS bila memungkinkan.

#### 5.4 Pipeline konten dari buku (Markdown)

**Sumber dan aturan baca**
- Folder: `assets/components-book-reference/`. **Hanya `.md`.** Jangan membaca, mengonversi, atau memproses `.pdf`. Tiga PDF Sejong (3A, 3B, 4B versi Indonesia) tidak punya versi Markdown, jadi tidak dipakai.
- Jangan mengganti nama atau mengubah file asli. Beri tiap buku ID ASCII di manifest sumber (mis. `kosakata_1500_menengah`) yang dipetakan ke nama file asli. Nama berkas berisi Hangul dan spasi, dan `한국어와 무화 중급2` kemungkinan salah ketik dari `문화`.
- Windows PowerShell: baca dengan `-LiteralPath` dan `-Encoding utf8`; di Dart dan Python tentukan UTF-8 secara eksplisit.
- File besar (sampai sekitar 47 MiB): baca **streaming per baris atau per bab**. Jangan memuat seluruhnya ke memori dan jangan membuka utuh ke konteksmu. Bila berisi gambar base64, buang saat parsing.

**Isi yang tercatat.** Hanya dugaan dari nama dan ukuran; verifikasi di R0 dan jangan menyimpulkan isi dari nama saja.

| File | Ukuran | Dugaan isi | Dugaan pemakaian |
|---|---|---|---|
| `1500-intermediate.md` | 43 KB | Daftar kosakata menengah | Kartu SRS |
| `30-days-intermediate-vocabulary.md` | 47 MiB | Kosakata menengah 30 hari | Kartu SRS (ukuran tidak wajar untuk teks; periksa gambar base64) |
| `basic-korean-grammar-and-workbook-by-andrew-byon.md` | 392 KB | Tata bahasa dan latihan | Studio Tata Bahasa |
| `쏙쏙 한국어 초급 TOPIK I Vocabulary 40 Days.md` | 4,9 MiB | Kosakata TOPIK I, 40 hari | Kartu SRS tingkat TOPIK I |
| `한국어와 문화 중급1.md` | 37 MiB | Buku teks menengah | Teks bacaan, kosakata, tata bahasa per bab |
| `한국어와 무화 중급2.md` | 26 MiB | Buku teks menengah | Sama |

**Konsekuensi untuk TOPIK (pengguna memutuskan di R0).** Dari nama berkas, tidak ada kumpulan soal ujian TOPIK di daftar ini. Itu mengubah rencana:
- Yang bisa dibuat dengan kunci yang terbukti benar: kuis kosakata (arti atau bacaan; pengecoh diambil dari kata lain di tingkat yang sama, kunci benar menurut konstruksi), latihan tata bahasa bila workbook memuat kunci, dan soal membaca bila buku teks memuat pertanyaan beserta jawabannya.
- Itu **latihan**, bukan soal ujian resmi. Jangan diberi label "TOPIK" resmi maupun pemetaan skor resmi.
- **Simulasi penuh dengan skor dan level resmi (bagian 5.3) tidak bisa dibuat jujur dari buku-buku ini.** Pilihan: (a) pengguna menambahkan soal ujian lama resmi dalam format Markdown; (b) Simulasi dinonaktifkan sampai ada; (c) "Simulasi format" dengan soal dari buku, tanpa pemetaan level, berlabel jelas. Jangan membuat soal dan kunci dengan LLM lalu menyajikannya sebagai ujian.
- Selama belum ada soal ujian, metrik "kesiapan TOPIK" tidak mengukur kesiapan ujian. Usulkan namanya diganti (mis. "penguasaan materi") atau disembunyikan.

**Parser**
- Hasilkan kartu dan soal terstruktur: `id`, `buku`, `bab`, `tipe` (`kartu_kosakata`, `soal_pilihan`, `soal_tata_bahasa`, `teks_bacaan`), `teks`, `pilihan`, `kunci`, `penjelasan`, `status`.
- **Jangan menebak kunci jawaban.** Item yang kunci, pilihan, atau teksnya tidak lolos validasi diberi `needs_review` dan tidak dipakai di sesi sampai diperbaiki.
- Hasil konversi PDF sering merusak tabel, urutan pilihan, dan spasi Hangul. Validasi otomatis: jumlah pilihan, kunci ada di antara pilihan, normalisasi Unicode NFC, duplikat. Buat laporan per buku.
- Simpan dalam format ringkas, dimuat per buku saat dibutuhkan, agar aplikasi tetap ringan.
- Tes parser dengan potongan Markdown asli yang kecil, termasuk kasus rusak.

**Hak cipta dan distribusi (penting).** Repo ini publik berlisensi MIT, dan APK rilis diterbitkan ke GitHub Releases. Lisensi tiap buku belum diketahui.
- Folder buku berisi sekitar 487 MiB, dan empat PDF-nya di atas 50 MiB (GitHub memperingatkan di atas 50 MiB dan menolak file di atas 100 MiB). Folder yang terdaftar di `pubspec.yaml` ikut masuk APK.
- Jangan menambah buku atau bank soal turunannya ke git atau `pubspec.yaml` sebelum pengguna menyatakan lisensinya per buku.
- Usulan bawaan: folder tetap di `.gitignore`, dan konten dimuat sebagai **konten impor lokal** di perangkat pengguna. Konten yang dibundel hanya yang berlisensi jelas atau buatan sendiri.

#### 5.5 Dampak ke backend

Backend menyimpan riwayat skor simulasi. Bila bentuk skor berubah (format, skor per bagian, versi aturan penilaian), tambahkan kolom `scoring_version` dan migrasi goose yang kompatibel mundur, supaya data lama dan aplikasi versi lama tidak rusak. Rencanakan di R2 dan minta persetujuan sebelum menyentuh `ieum-backend`.

### 6. Aset gabungan 3D voxel dan sprite 2D

**Pembagian tugas (diperbarui 19 Des 2026)**
- **Aset 3D (`.glb` / `flutter_scene`)**: **HANYA** untuk **Avatar** dan **Voxel Room** (panggung avatar/ruang belajar voxel).
- **Aset 2D Voxel Art (Sprite / PNG / WebP)**: untuk **seluruh ikon menu, ikon aplikasi, dan elemen UI sejenis** — termasuk ikon navigasi bawah, ikon kartu fitur dashboard, ikon pustaka buku, badge level 1–6, ikon bagian 듣기/읽기/쓰기, ikon streak/piala/peti, ilustrasi kuis, dan hasil ujian.
- **Tidak ada 3D** di ikon menu, kartu daftar, sesi TOPIK, flashcard, atau halaman pengaturan.
- Satu `Scene` aktif pada satu waktu. Hentikan render saat layar tidak terlihat atau tertutup rute lain, dan buang saat keluar.
- **Poster lalu 3D**: tiap adegan 3D punya gambar poster 2D dari model yang sama. Poster tampil seketika, lalu pindah halus ke 3D setelah siap. Poster juga jadi cadangan bila Flutter GPU gagal diinisialisasi.

**Produksi**
- Semua aset dirender dari mesin Python yang sama, dengan palet token baru, sehingga sprite dan `.glb` cocok. Perluas mesin; jangan membuat jalur terpisah. Mesin tetap lolos pytest.
- Ukuran sprite sesuai ukuran tampil (kali 2 untuk densitas), bukan selalu 512 px. Sprite sheet animasi dijeda saat di luar layar dan dimatikan bila pengguna memilih kurangi gerak.
- Daftar aset baru yang dibutuhkan alur TOPIK (usulan): ikon tiga bagian, badge level, ilustrasi hasil, ikon timer dan tandai soal. Setiap aset dicatat di inventaris dengan layar tempat dipakai.

**Catatan `flutter_scene`** (dari halaman paket, diperiksa Okt 2026; periksa lagi versinya)
- Pra-1.0, rilis minor bisa berisi perubahan yang memutus kompatibilitas: **kunci versi persis** di `pubspec.yaml`.
- Konversi `.glb` ke `.fsceneb` saat build (`dart run flutter_scene:init`) jauh lebih murah daripada `Node.fromGlbAsset` yang mengurai glTF setiap kali dimuat. Bila aplikasi masih memakai yang kedua untuk aset bawaan, usulkan migrasi dan ukur dampaknya.
- Flutter GPU harus diaktifkan per platform (Android: `AndroidManifest.xml`). Uji di perangkat Android nyata kelas rendah dan laporkan hasilnya.

### 7. UI ringan, interaktif, dan UX

- Respons sentuh: umpan balik tekan (skala kecil + haptic ringan), transisi pendek (sekitar 150-250 ms), kerangka (skeleton) alih-alih spinner, UI optimistis untuk aksi lokal.
- Interaksi dari aset: jawaban benar memicu satu putaran animasi sprite singkat (di luar sesi ujian), peti dan piala hanya di layar hasil atau dashboard.
- Hormati `MediaQuery.disableAnimations`. Teks besar 1,6× tetap tanpa overflow (tes yang ada dipertahankan).
- Hindari yang berat: `BackdropFilter`/blur, bayangan besar, gradien lebar, opasitas bertumpuk pada area luas. Itu juga ciri tampilan generik.
- `const` di mana mungkin, `ListView.builder`, `RepaintBoundary` di sekitar animasi, `cacheWidth`/`cacheHeight` pada gambar, `select` di Riverpod agar tidak membangun ulang berlebihan.
- Ukur di mode profile dan bandingkan dengan `docs/BASELINE.md`. Target numerik ditetapkan bersama pengguna setelah R0; jangan menyebut angka yang tidak diukur. Aturan dasar: tidak boleh lebih buruk dari baseline tanpa alasan tertulis.

### 8. Hindari tampilan "AI"

Gaya Ieum adalah **tanah liat voxel matte**. Kepribadiannya datang dari aset, bukan dari efek UI.

- Tanpa gradien jenuh (apalagi ungu-biru), glow, dan neon.
- Tanpa emoji sebagai ikon; pakai sprite voxel atau ikon konsisten.
- Tanpa tumpukan kartu identik dengan radius dan bayangan yang sama di mana-mana. Pakai satu-dua nilai radius dan hierarki yang jelas.
- Maksimal satu aksen utama per layar; sisanya netral.
- Tanpa konfeti dan animasi perayaan di tengah tugas; simpan untuk momen penting.
- Teks antarmuka singkat dan netral; hindari nada ceria berlebihan.
- Tipografi: Do Hyeon untuk judul dan wordmark, Noto Sans KR untuk UI; skala ukuran kecil dan tetap.

### 9. Kriteria penerimaan

Belum selesai bila:
- Ada warna, radius, atau spasi literal di widget (bukan token).
- Pasangan teks/latar gagal batas kontras.
- Pemilihan latihan TOPIK masih memakai halaman terpisah, atau sesi masih menampilkan UI lain.
- Mesin penilaian tidak punya tes golden, memakai angka format di dalam kode, atau menyajikan estimasi sebagai skor resmi.
- Soal tanpa kunci atau berstatus `needs_review` muncul di sesi.
- File di `components-book-reference/` (`.md` maupun `.pdf`) masuk git, `pubspec.yaml`, atau APK tanpa persetujuan, atau ada `.pdf` yang diproses.
- Soal atau kartu dari buku diberi label atau dinilai seolah soal ujian TOPIK resmi.
- Ada lebih dari satu `Scene` 3D aktif, atau 3D muncul di sesi TOPIK.
- Klaim performa atau ukuran tanpa pengukuran terhadap baseline.
- Tes tidak dijalankan atau gagal; perubahan belum di-push; tag didorong tanpa izin.

### 10. Format laporan tiap checkpoint

Singkat: apa yang berubah, hasil tes dan perintah yang dijalankan (nyata, termasuk kegagalan), angka ukuran dan performa dibanding baseline, branch dan hash commit, yang belum diperiksa, dan keputusan yang perlu pengguna ambil.

**Mulailah dari R0. Jangan mengubah kode aplikasi sebelum Checkpoint R0.**

---

## Lampiran: fakta yang diperiksa dan sumbernya

- Skill Antigravity: folder proyek `<project-root>/.agents/skills/`, global `~/.gemini/config/skills/` (CLI: `~/.gemini/antigravity-cli/skills/`); `description` wajib, `name` opsional; dipicu agent lewat kecocokan deskripsi atau dipanggil dengan nama. Halaman itu tidak menjelaskan lokasi rules atau workflow, dan tidak menyebut `AGENTS.md`. [Codelab Antigravity Skills](https://codelabs.developers.google.com/getting-started-with-antigravity-skills)
- Struktur TOPIK kertas: [KAIST](https://lang.kaist.ac.kr/pages/view/lang_03_02?lang=en) (jumlah soal, waktu, batas level) dan [Migii](https://migii.net/en/blog/topik-scoring) (total 200/300, batas level). Keduanya sumber sekunder; waktu bagian di Migii tidak resmi.
- Struktur dan skala iBT: [Panduan kandidat HKEAA, Sep 2025](https://www.hkeaa.edu.hk/DocLibrary/ipe/TOPIK/TOPIK-ibt-Guideline-for-Candidates-HK-Sep-2025.pdf). Dokumen itu tidak memuat poin per bagian maupun rubrik writing.
- `flutter_scene`: [pub.dev](https://pub.dev/packages/flutter_scene) (halaman tersimpan per 26 Okt 2026, mungkin sudah berubah).
