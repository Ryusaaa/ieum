# Laporan Audit R0 — Redesign Ieum

Status dokumen: `In Progress` (menunggu keputusan pengguna pada **Checkpoint R0**).
Tanggal audit: 2026-12-17 | Commit yang diaudit: `82d97a0` (`v0.2.3+5`).

---

## 0. Keamanan `assets/components-book-reference/` & Ketersediaan Skill

- **`.gitignore`:** Baris 1 sudah memuat `assets/components-book-reference/`.
- **`git ls-files assets/components-book-reference`:** Kosong (`0` file terlacak).
- **`git log --all -- assets/components-book-reference`:** Kosong (belum pernah masuk riwayat Git).
- **`app/pubspec.yaml`:** Folder buku **tidak terdaftar** di `flutter.assets` (tidak ikut masuk APK).
- **Ukuran aktual folder lokal:** 15 file, total **487,03 MiB** — terdiri dari 9 file `.pdf` (**372,13 MiB**, diabaikan sepenuhnya dan tidak dibaca) serta 6 file `.md` (**114,90 MiB**).
- **Skill yang terpasang (Bagian 4):** Pemeriksaan `.agents/skills/` (tidak ada) dan `~/.gemini/config/skills/` (hanya `neon*` serta skill bawaan Antigravity) menunjukkan skill pihak ketiga di tabel Bagian 4 (`mobile-design-review`, `reviewing-interface-quality`, `mobile-design-system`, `design-taste-frontend`, `hallmark`, `caveman-commit`, dll.) tidak terpasang. Sesuai aturan Bagian 4, tidak ada skill baru yang dipasang tanpa izin dan spesifikasi Bagian 5–8 diikuti langsung.

---

## 1. Verifikasi Ringkasan Proyek, Struktur, & CI

- **Versi aktual di `app/pubspec.yaml`:** `0.2.3+5` (catatan: tabel di `README.md` baris 11 masih tertulis `v0.2.0` dan jumlah model 3D masih tertulis `18`, padahal aktual sudah `v0.2.3` dengan `20` model `.glb`).
- **CI (`.github/workflows/ci.yml`):** Menjalankan `flutter pub get`, `dart format --output=none --set-exit-if-changed lib test`, `flutter analyze --no-fatal-infos`, `flutter test --coverage`, dan `flutter build apk --debug` pada push/PR ke `main` (catatan: belum berjalan otomatis pada push ke branch fitur `feat/*` sebelum PR dibuka, dan masih memakai `actions/setup-java@v4`).
- **Release (`.github/workflows/release.yml`):** Terpicu pada push tag `v*` dan menerbitkan APK ke GitHub Releases publik — tidak boleh ada tag baru tanpa izin pengguna.

---

## 2. Audit Visual, Token, & Kontras WCAG 2.1

### 2.1 Sumber Token Ganda (Belum Satu Sumber)
Saat ini warna didefinisikan terpisah di tiga tempat tanpa sinkronisasi otomatis:
1. `assets/design_tokens.json` (9 warna, status `Proposed`).
2. `app/lib/core/theme/ieum_tokens.dart` (`IeumColors`, 17 konstanta warna, tanpa `ThemeExtension` dan tanpa tema gelap).
3. `source_assets/voxel_engine/palette.py` (`BrandColors`, ditulis manual di Python).

### 2.2 Literal Visual di Widget (`app/lib/`)
- **`Color(0x...)`:** 17 kemunculan — seluruhnya sudah terpusat di `core/theme/ieum_tokens.dart` (`0` literal hex di widget fitur).
- **`Colors.transparent`:** 6 kemunculan langsung di widget (`ieum_sheet.dart:18`, `auth_screen.dart:234-235`, `profile_screen.dart:194-195`, `celebration_dialog.dart:94`).
- **Radius literal:** 3 kemunculan (`block_progress.dart:129` memakai `4`, `break_into_blocks_overlay.dart:128` memakai `3`).
- **Padding / spasi literal & ekspresi aritmetika (`IeumSpace.s + 2`, `44`, `46`, `54`):** tersebar di `ieum_bottom_nav.dart:184`, `dashboard_screen.dart:186`, `topik_screen.dart:369,418,589`, `settings_screen.dart:373`, `tutor_screen.dart:756`, `dashboard_voxel_showcase.dart:335,388,417`, `voxel_3d_stage.dart:293,341,374`.
- **`fontSize` literal:** 9 kemunculan (`fontSize: 10`, `11`, `34`, `116` di `ieum_bottom_nav.dart`, `dashboard_voxel_showcase.dart`, `voxel_3d_stage.dart`, `flashcard_screen.dart`, `hangul_screen.dart`).
- **`BoxShadow` manual:** 11 kemunculan tersebar langsung di widget dengan offset bervariasi (`Offset(0, 4)`, `Offset(0, 5)`).
- **`.withValues(alpha: ...)`:** 31 kemunculan opasitas manual di widget.
- **Gradien, `BackdropFilter`, & Emoji Unicode di kode:** `0` kemunculan.

### 2.3 Kegagalan Kontras WCAG 2.1 pada Palet Saat Ini
Perhitungan luminansi relatif WCAG 2.1 terhadap pasangan warna yang aktif dipakai di UI sekarang:

| Pasangan Warna Saat Ini | Rasio | Status WCAG AA (4,5:1 teks normal / 3,0:1 teks besar) | Lokasi Pemakaian |
|---|---|---|---|
| `cream (#F2DDB4)` di atas `terracotta (#E4694A)` | **2,46 : 1** | **GAGAL (< 3,0:1)** | Tombol aktif/peringatan terakota |
| `paper (#FCF7EC)` di atas `terracotta (#E4694A)` | **3,06 : 1** | **GAGAL teks normal (< 4,5:1)** | Badge Tahap 4 Dashboard (`12px`), tombol Logout, tombol `Kosongkan Ubin` |
| `terracotta (#E4694A)` di atas `paper (#FCF7EC)` | **3,06 : 1** | **GAGAL teks normal (< 4,5:1)** | Label `Siap TOPIK` (`12px`) di kartu Statistik Dashboard |
| `sageDark (#6E9362)` di atas `paper (#FCF7EC)` | **3,27 : 1** | **GAGAL teks normal (< 4,5:1)** | Label `EXP` (`12px`) & `Hadiah diklaim` di Dashboard |
| `cream (#F2DDB4)` di atas `indigoTop (#4C5EA8)` | 4,54 : 1 | Lulus tipis (4,5:1) | Badge Tahap 3 Dashboard |
| `indigoDeep (#26346E)` di atas `gold (#F7D46E)` | 8,12 : 1 | Lulus AA | Tombol CTA utama emas |
| `indigoDeep (#26346E)` di atas `cream (#F2DDB4)` | 8,77 : 1 | Lulus AA | Teks utama di latar krem |

### 2.4 Pola Visual yang Masih Tampak Generik / Terlalu Ramai
- Latar utama `#F2DDB4` sangat jenuh/kuning disertai tiga aksen cerah sekaligus dalam satu layar Dashboard (`gold #F7D46E`, `terracotta #E4694A`, `sage #9CC08F`, `indigoDeep #26346E`), melanggar aturan maksimal satu aksen utama per layar.
- Hampir semua kartu memakai pola `PressableBlock` bersudut sama dan bayangan blok keras yang seragam tanpa hierarki primer vs sekunder.
- Di `topik_screen.dart:571-585`, status jawaban benar/salah setelah submit hanya dibedakan lewat warna latar/border (`sage` vs `terracotta`) tanpa ikon centang/silang eksplisit pada tiap pilihan.

---

## 3. Audit Alur & Penilaian TOPIK Saat Ini vs Spesifikasi 5.1–5.3

File yang diaudit: `app/lib/domain/topik_session.dart`, `app/lib/state/topik_controller.dart`, `app/lib/features/practice/topik_screen.dart`, `app/lib/domain/readiness_calculator.dart`.

| Aspek | Implementasi Sekarang (`v0.2.3`) | Penyimpangan dari Spesifikasi Bagian 5 |
|---|---|---|
| **Pemilihan sesi (5.1)** | Kartu pemilihan Target Level 1–6 (dengan tombol `Terapkan Target & Reset Soal` yang juga me-reset seluruh kartu SRS!) dan 4 kotak bagian langsung tertanam di `ListView` layar TOPIK. Tidak ada pilihan TOPIK I vs II eksplisit, tidak ada pembedaan mode **Latihan** vs **Simulasi**, tidak ada pilihan sumber buku maupun jumlah soal, dan pilihan terakhir tidak disimpan. | Harus berupa panel inline (bottom sheet / expandable panel di layar TOPIK) dengan urutan: TOPIK I/II → Latihan/Simulasi → Bagian → Sumber buku → Jumlah soal → Mulai, serta mengingat konfigurasi terakhir. |
| **Layar sesi (5.2)** | Saat `examStarted == true`, soal tetap dirender di dalam `Scaffold` tab TOPIK: **`AppBar`, `IeumBottomNav` (5 tab bawah), kartu `_buildHeaderBanner` dengan switch `Mode Fokus`, dan tombol `Ganti Fokus Materi` tetap terlihat**. Tidak memakai `SystemUiMode.immersiveSticky`, tidak memakai `PopScope` konfirmasi keluar, dan memunculkan dialog perayaan `showCelebrationMoment` + tambah EXP langsung saat submit. | Sesi wajib **fullscreen murni** tanpa bottom nav/app bar/banner, mode imersif Android (dipulihkan pasti saat keluar), `PopScope` (lanjut / simpan & keluar / akhiri), dan penyimpanan status berkala. |
| **Timer (5.2)** | `TopikSessionState.initialSeconds = 300` (hardcoded **5 menit** untuk semua level & bagian!), dihitung mundur dengan `Timer.periodic(1s)` (`tickSecond()`) yang dimulai sejak `initState` layar TOPIK dan berhenti menghitung saat aplikasi di-background/layar mati. Saat waktu habis (`00:00`), ujian bahkan tidak otomatis disubmit. | Timer wajib memakai **tenggat waktu absolut (`DateTime` deadline)** sesuai durasi resmi format ujian (mis. PBT TOPIK I Reading 60 menit / Listening 40 menit) agar tetap akurat setelah aplikasi kembali dari background. |
| **Bank soal & penilaian (5.3)** | Hanya 16 soal pilihan ganda hardcoded di `TopikCatalog` (12 `sampleQuestions` + 4 `topik2Questions`), termasuk **soal `writing` berbentuk pilihan ganda** (bukan esai/isian, dan ikut muncul untuk Target Level 1–2 padahal TOPIK I tidak memiliki bagian Writing!). `TopikCatalog.scoreAnswers` hanya menghitung jumlah benar (`correct++`), tanpa bobot poin, tanpa pembedaan skala PBT (200/300) vs iBT (400/600), tanpa batas kelulusan Level 1–6, tanpa label **estimasi**, dan tanpa penanganan soal tanpa kunci. | Format ujian harus berupa data berversi (PBT vs iBT), TOPIK I tanpa Writing, mesin penilaian murni `skor(...)` & `level(...)`, label wajib **estimasi**, soal tanpa kunci dikeluarkan, dan Writing dinilai dengan rubrik mandiri / masukan AI (sebagai rentang). |
| **Metrik Kesiapan (`ReadinessCalculator`)** | `(vocabRatio + avgTopikScore) ~/ 2`, dan di `DashboardScreen:88` nilai `avgTopikScore` **di-hardcode `0`** sehingga kesiapan maksimum terkunci di `50%` dan selalu tampil meski pengguna belum pernah mencoba simulasi satu kali pun. | Harus mensyaratkan jumlah percobaan minimum, memberi bobot lebih besar pada percobaan terbaru, menampilkan rentang bila data sedikit, atau diganti menjadi "Penguasaan Materi" selama belum ada soal ujian resmi. |

---

## 4. Audit Konten Buku Referensi (`.md` Saja, Streaming UTF-8)

Seluruh 9 file `.pdf` (`372,13 MiB`, termasuk 3 PDF Sejong Bahasa Indonesia 3A, 3B, 4B) **diabaikan dan tidak dibuka**. Enam file `.md` (`114,90 MiB`) dibaca secara streaming baris demi baris (`UTF-8`):

| ID ASCII Usulan | Nama File Asli | Ukuran Total | Base64 `data:image` | Isi Teks Nyata & Struktur | Status Pakai |
|---|---|---|---|---|---|
| `vocab_1500_intermediate` | `1500-intermediate.md` | 43,0 KiB (247 baris) | 1 baris (~10 KiB) | **~33 KiB teks Hangul–Inggris valid.** Daftar kosakata menengah dikelompokkan menurut kelas kata (`# 명 사`, `# 동 사`, `# 형 용 사`, `# 부 사`), beberapa pasangan kata per baris. Tanpa soal ujian. | **Siap dipakai** untuk kartu SRS & kuis kosakata (setelah lisensi dikonfirmasi). |
| `vocab_30days_intermediate` | `30-days-intermediate-vocabulary.md` | 46,76 MiB (361 baris) | **181 baris (46,76 MiB — 100%)** | **0 baris teks, 0 karakter Hangul.** Seluruh isi file hanya tag gambar hasil scan halaman `![](data:image/jpeg;base64,...)`. | **Tidak bisa dipakai** sebagai teks tanpa proses OCR terpisah. |
| `vocab_soksok_topik1_40days` | `쏙쏙 한국어 초급 TOPIK I Vocabulary 40 Days.md` | 4,94 MiB (651 baris) | **326 baris (4,94 MiB — 100%)** | **0 baris teks, 0 karakter Hangul.** Seluruh isi file hanya gambar scan halaman `![](data:image/{jpeg,png};base64,...)`. | **Tidak bisa dipakai** sebagai teks tanpa proses OCR terpisah. |
| `grammar_andrew_byon_basic` | `basic-korean-grammar-and-workbook-by-andrew-byon.md` | 392,4 KiB (8.557 baris) | 1 baris (~80 KiB) | Penjelasan tata bahasa Inggris (25 unit), tabel latihan, dan `# KEY TO EXERCISES` (baris 6692), **NAMUN 0 karakter Hangul (`[\uAC00-\uD7A3]`)!** Seluruh huruf Korea hilang/rusak saat konversi PDF→MD (berubah menjadi spasi kosong atau huruf Latin acak `G`, `V`, `O PG`). | **Rusak pada teks Korea (`needs_review` total)**; tidak dapat diekstrak menjadi soal Korea valid tanpa perbaikan sumber. |
| `kiip_korean_culture_int1` | `한국어와 문화 중급1.md` | 36,55 MiB (12.454 baris) | 1.632 baris (36,25 MiB — 99,2%) | **~310 KiB teks Korea UTF-8 valid** (3.718 baris Hangul). Buku resmi **KIIP / 사회통합프로그램 중급 1** (Kementerian Kehakiman Korea / 법무부, reg. `11-1270000-000624-01`). Memuat kosakata, tata bahasa, dialog, bacaan, `432` baris opsi `①–④` / `O-X`, serta lampiran `# 듣기 지문과 정답` (mulai baris 11069). *Catatan kerusakan konversi:* teks dua kolom di lampiran kunci jawaban bercampur antarbaris (dialog menyela daftar jawaban). | **Bisa dipakai parsial** (teks bacaan, kosakata, kalimat contoh; soal hanya yang kuncinya lolos validasi ketat tanpa tebakan). |
| `kiip_korean_culture_int2` | `한국어와 무화 중급2.md` *(typo nama file dari `문화`)* | 26,22 MiB (15.412 baris) | 2.477 baris (25,89 MiB — 98,7%) | **~335 KiB teks Korea UTF-8 valid** (3.847 baris Hangul). Buku resmi **KIIP / 사회통합프로그램 중급 2** (법무부, reg. `11-1270000-000625-01`). Memuat bab menengah, kosakata, tata bahasa, bacaan, `449` baris opsi `①–④`, serta `# 듣기 지문과 정답` (mulai baris 13592). Lampiran dua kolom juga mengalami pencampuran baris serupa. | **Bisa dipakai parsial** dengan filter validasi ketat (`needs_review` untuk kunci yang tercampur kolom). |

### Tiga Contoh Nyata per File `.md`

1. **`1500-intermediate.md`**
   - `L1`: `1 가계부 household ledger 가난 poverty 가뭄 drought 가사 housework 가상 imagine 가입 initiation...`
   - `L3`: `광장 square 교육 education`
   - `L5`: `교재 teaching materials 교통수단 transportation`
2. **`30-days-intermediate-vocabulary.md`**
   - `L1`: `![](data:image/jpeg;base64,/9j/4AAQSkZJRgABAgEAYABgAAD/2wBDAAUDBAQEAwUEB...` *(186.676 karakter, gambar penuh)*
   - `L3`: `![](data:image/jpeg;base64,/9j/4AAQSkZJRgABAgEAYABgAAD/2wBDAAUDBAQEAwUEB...` *(167.072 karakter)*
   - `L5`: `![](data:image/jpeg;base64,/9j/4AAQSkZJRgABAgEAYABgAAD/2wBDAAUDBAQEAwUEB...` *(357.924 karakter)*
3. **`쏙쏙 한국어 초급 TOPIK I Vocabulary 40 Days.md`**
   - `L1`: `![](data:image/jpeg;base64,/9j/4AAQSkZJRgABAgAAAQABAAD/2wBDAAUDBAQEAwUEB...` *(203.692 karakter)*
   - `L3`: `![](data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAx8AAAR1AQAAAADzF0W6AA...` *(8.715 karakter)*
   - `L5`: `![](data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAxAAAAR1AQAAAAACHB43AA...` *(68.879 karakter)*
4. **`basic-korean-grammar-and-workbook-by-andrew-byon.md`**
   - `L183`: `However, there are vowel symbols that cannot be combined together. For instance,  does not combine with  or , whereas  does not combine...` *(simbol Hangul hilang)*
   - `L484`: `Example:  (the Korean language)  (studies)  (Susan)` *(kata Korea hilang)*
   - `L7847`: `_Exercise 24.1_ 1 G G . “(I) will (intend to) see a Korean movie.”` *(kunci jawaban Hangul berubah menjadi `G G`)*
5. **`한국어와 문화 중급1.md`**
   - `L780`: `|  | ① 에릭 씨는 가족이 많은 것을 좋아하지만 메이 씨는 싫어합니다. ( ) |  |`
   - `L788`: `1. 가: 에미 씨는 한국말을 잘하시잖아요. 나: 잘하기는요. 이제 겨우 물건을 살 정도예요.`
   - `L11085`: `1. (1) 오늘이 당신 생일이잖아요.` *(di lampiran `# 정답`, bercampur baris dengan transkrip dialog `메이`/`에릭`)*
6. **`한국어와 무화 중급2.md`**
   - `L2695–2699`: `1. 신랑, 신부에 대한 것으로 맞는 것을 고르세요. / ① 두 사람은 1년 전에 처음 만나서 연애를 하게 되었다. / ② 신부는 신랑과 결혼하기 위해 유학 가는 것을 포기했다.`
   - `L13602–13606`: `문 법 명사 (이)야말로 / 1. (1) 한글이야말로 / (2) 할아버지야말로 (3) 제주도야말로`
   - `L13610`: `2. (1) 부모님이야말로 가장 고마운 사람이라고 생각해요.`

**Kesimpulan Konten:** Tidak ada satu pun berkas kumpulan soal ujian TOPIK resmi di dalam `assets/components-book-reference/`, dua buku kosakata murni berisi gambar base64 tanpa teks, satu buku tata bahasa kehilangan seluruh karakter Hangul, dan hanya tiga berkas (`1500-intermediate.md`, `한국어와 문화 중급1.md`, `한국어와 무화 중급2.md`) yang memiliki teks Hangul yang dapat diekstrak.

---

## 5. Audit Aset 3D & `flutter_scene`

1. **Versi & penguncian (`app/pubspec.yaml` vs `pubspec.lock`):**
   - Tertulis `flutter_scene: ^0.24.6` (terselesaikan ke `0.24.6` di `pubspec.lock`). **Belum dikunci persis** (`0.24.6` tanpa caret `^`), berisiko terputus kompatibilitas pada rilis minor pra-1.0.
2. **Build-time `.fsceneb` vs Runtime `Node.fromGlbBytes`:**
   - `app/hook/build.dart` sudah menjalankan `buildScenes(...)` dan menghasilkan 20 file `.fsceneb` di `app/flutter_scene_generated/`.
   - **Namun**, `DashboardVoxelShowcase` dan `Voxel3DStage` memanggil `SceneModel(AssetCatalog.resolve('model3d.voxel_...'))` yang menggunakan `AssetModelSource` bawaan `flutter_scene` → memanggil **`Node.fromGlbBytes` pada runtime** (mengurai ulang JSON & buffer glTF di perangkat setiap kali cache kosong) alih-alih memuat `.fsceneb` hasil prakonversi. Akibatnya pula `.glb` dan `.fsceneb` sama-sama terbundel di APK.
3. **Siklus hidup & jumlah `Scene` aktif:**
   - Saat pengguna menekan tombol `Buka Ruang` di Dashboard (`context.push(IeumRoutes.voxelRoom)`), `DashboardVoxelShowcase` tetap terpasang di bawah tumpukan navigasi dengan `autoTick: true` sementara `Voxel3DStage` membuka `Scene` kedua — sehingga **2 `Scene` 3D aktif bersamaan**. Belum ada penghentian ticker otomatis saat rute tertutup halaman lain (`RouteAware` / `TickerMode`), dan belum ada mekanisme **poster 2D instan → transisi halus ke 3D** (saat ini fallback berupa baris widget `VoxelAvatar` + `VoxelTutor`).
4. **Konfigurasi Flutter GPU Android:**
   - Sudah aktif di `app/android/app/src/main/AndroidManifest.xml` (`io.flutter.embedding.android.EnableFlutterGPU = true`).
