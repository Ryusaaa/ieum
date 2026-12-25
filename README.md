# Ieum (이음)

**Ieum (`이음`)** adalah aplikasi pembelajaran bahasa Korea dan persiapan **TOPIK** dengan gaya visual **Voxel Living Diorama**, menggabungkan pendekatan belajar terstruktur (Hangul Studio, Tata Bahasa, SM-2 Flashcard SRS, Pustaka Buku Offline, Simulasi TOPIK) dengan **AI Tutor Real-Time** (Agnes AI via SSE + Guardrails + Sandbox Personalisasi), **Sosial WebSocket**, serta dukungan **Voice Over & Speech-to-Text (`ko-KR`)**.

![Ieum App Preview](assets/ui/mockups/ieum_app_screenshot_mockup.png)

---

## Ringkasan Rilis & Status

| Komponen | Lokasi | Versi / Branch | Status |
|---|---|---|---|
| Aplikasi Flutter | `app/` | `main` (`v0.3.3+9`) | Aktif — Tema Light/Dark WCAG `≥4,5:1`, 2D Voxel Icons & 3D `flutter_scene` |
| Backend Go API | `backend/` | [`ieum-backend`](https://github.com/Ryusaaa/ieum-backend) | Repo terpisah — Go 1.22+, PostgreSQL / pgx, Goose `00001`–`00008`, WebSocket |
| Sistem Aset 2D, 3D & Audio | `assets/`, `source_assets/` | `main` | Brand B2, Avatar 5-layer, 10 Ikon R3, 12 Sprite Sheet `.webp`, 20 Model `.glb`, 20 SFX |
| Dokumentasi Teknis & Desain | `docs/` | `main` | Panduan brand, voxel, `flutter_scene`, kebijakan konten, kredit buku, deploy live |

---

## Cara Mencoba (Reviewer / Demo)

- **Unduh APK Rilis Langsung:** [GitHub Releases (APK Android Terbaru)](https://github.com/Ryusaaa/ieum/releases/latest) — sudah terhubung ke backend live ([Status Health](https://ieum-backend-production.up.railway.app/v1/health)).
- **Langsung Coba Tanpa Login:** Buka aplikasi lalu ketuk **Lanjut Mode Offline** pada layar masuk — seluruh fitur belajar inti (Hangul Studio, Flashcard & Kuis SRS, Tata Bahasa, Simulasi TOPIK, AI Tutor lokal, Avatar Builder, Ruang Voxel 3D, Profil, dan Pengaturan Light/Dark) langsung berjalan di perangkat.
- **Mode Online & Real-Time:** Daftar/masuk akun pada APK rilis untuk mencoba **AI Tutor Live (SSE)**, **Teman & Feeds Real-Time (`/v1/social/ws`)**, sinkronisasi SRS, dan **Pustaka Buku**. Panduan deploy mandiri tersedia di [docs/DEPLOY_BACKEND_LIVE.md](docs/DEPLOY_BACKEND_LIVE.md).

---

## Arsitektur Direktori Frontend

```text
ieum/
├── app/                          # Aplikasi Flutter (Android / multiplatform)
│   ├── lib/
│   │   ├── assets/               # AssetCatalog resolver runtime
│   │   ├── core/
│   │   │   ├── feedback/         # FeedbackService, AudioPlayers pool, KoreanSpeechNormalizer, TTS/STT
│   │   │   ├── l10n/             # Lokalisasi penuh ID / EN / KO (IeumL10n)
│   │   │   ├── motion/           # MotionScope & kurva animasi (Reduce Motion aktif langsung)
│   │   │   ├── network/          # HttpIeumApiClient (Auth, Profile, SRS, TOPIK, Tutor SSE, Social)
│   │   │   ├── routing/          # IeumPageRoute & transisi halaman
│   │   │   ├── theme/            # Token warna, spasi, radius, tipografi (IeumColors, IeumSpace)
│   │   │   └── widgets/          # PressableBlock, VoxelButton, IeumBottomNav, BlockProgress, CountUp
│   │   ├── domain/               # HangulCatalog (60), GrammarCatalog (8), TopikCatalog (16), SM-2, Readiness
│   │   ├── features/             # Auth, Avatar, Dashboard, Hangul, Reinforcement, Grammar, Flashcard, TOPIK, Tutor, Profile, Social, Room, Settings, Debug
│   │   ├── models/               # UserProfile, AvatarConfig, ProfileStats, PreferredLanguage
│   │   ├── routing/              # Konfigurasi GoRouter (IeumRoutes)
│   │   └── state/                # Riverpod Notifier controllers (session, srs, topik, tutor)
│   └── test/                     # Unit & widget test suite (flutter test)
├── assets/                       # Master & runtime aset brand, karakter, ikon, dunia belajar, SFX, manifest
├── source_assets/                # Sumber font lisensi & generator aset voxel
├── docs/                         # Spesifikasi produk, desain, voxel guide, AGENTS_FLUTTER_SCENE, AI handoff
└── scripts/check.ps1             # Gerbang kualitas otomatis (format, analyze, test)
```

---

## Fitur Lengkap Aplikasi

1. **Autentikasi, Profil (`@username`), & Mode Offline**
   - Masuk / Daftar akun ke backend Go (`/v1/auth/login`, `/v1/auth/register`) atau masuk langsung melalui **Lanjut Mode Offline**.
   - Lokalisasi penuh 3 bahasa (**Indonesia / English / 한국어**) di seluruh antarmuka.
   - Tampilan `@username` di kartu hero Profil dan tab Sosial agar mudah dicari dan ditambahkan oleh teman.

2. **Dashboard & Roadmap Belajar**
   - Statistik real-time (`CountUp`) untuk streak harian, EXP, jumlah kosakata dikuasai, dan skor kesiapan TOPIK.
   - **Misi Harian (Daily Quests)** lokal dengan hadiah peti voxel bonus EXP.
   - 4 tahap roadmap pulau voxel: Hangul Dasar, Kosakata & SRS, Tata Bahasa, dan Simulasi TOPIK.

3. **Studio Hangul & Halaman Penguatan Semua Huruf**
   - **60 entri Hangul** lengkap: 19 konsonan (dasar + ganda), 21 vokal (dasar + majemuk), dan 20 suku kata/batchim beserta kata contoh dan audio `ko-KR`.
   - **Papan Tulis Goresan Interaktif:** Menangkap pointer langsung tanpa terpotong scroll `ListView`, dilengkapi garis bantu dan evaluasi goresan (`+25%` penguasaan per huruf).
   - **Halaman Penguatan Semua Huruf (`/hangul/reinforcement`):** Latihan penguatan interaktif memprioritaskan huruf terlemah, filter per kategori, serta **bar persentase (`0%–100%`)** di setiap huruf Hangul.

4. **Tata Bahasa (`/grammar`) & Flashcard SRS (`/flashcards`)**
   - **8 unit Tata Bahasa inti** (`은/는`, `이/가`, `을/를`, `에/에서`, `-아/어요`, `-았/었어요`, `-(으)ㄹ 거예요`, `-고 싶다`) dengan audio contoh kalimat dan cek pemahaman singkat.
   - **24 kartu kosakata SRS SM-2 offline-first:** Mode Flip/Swipe Flashcard dan Mode Kuis dengan pengecoh dinamis sesuai bahasa antarmuka (`ID / EN / KO`), tombol audio `1.0×` & `0.75×`, serta uji pelafalan via mikrofon.

5. **Simulasi Ujian TOPIK (`/topik`)**
   - Pilihan penguatan materi sebelum ujian: **Semua / Reading (읽기) / Listening (듣기) / Writing (쓰기)**.
   - Mode **Ujian Fokus 1 Soal per Halaman** dengan progress bar per soal, navigasi `Sebelumnya / Soal Berikutnya / Lompat Nomor`, timer hitung mundur, dan pembahasan setiap jawaban.
   - Pemilihan **Target TOPIK (`1–6`)** dengan tombol **Terapkan Target & Reset Soal** serta animasi loading saat me-reset seluruh soal dan kartu latihan.

6. **AI Tutor Real-Time (`이음`) & Sandbox Personalisasi**
   - Tampilan chatbot dengan kartu sambutan 2×2, streaming SSE (`/v1/tutor/stream`), guardrails topik ketat (Bahasa Korea/TOPIK, budaya Korea, persona Tutor Ieum, info aplikasi & solo developer), *stream sanitizer* `<think>`, serta fallback `SmartOfflineTutorClient`.
   - Kartu umpan balik otomatis (`Umpan Balik Tutor`), pemutaran suara Korea `1.0×` / `0.75×`, serta evaluasi pelafalan per suku kata (`Cek Ucap`).
   - **Sandbox Personalisasi AI Tutor:** Atur fokus keahlian, gaya mengajar (`gentle` / `structured` / `exam_coach`), instruksi khusus, reset chat, dan `Backend Sandbox Preview` (`/v1/tutor/sandbox`).

7. **Sosial Real-Time: Feeds & Tambah Teman (`/social/feeds`)**
   - Tambah teman berdasarkan `@username`, *Friend Circle* horizontal, composer dengan tag (`Catatan / Streak / Target`), tombol semangati (`Cheer`), dan pembaruan real-time via WebSocket (`/v1/social/ws`).

8. **Pustaka Buku Offline (`/library`) & Tema Light/Dark (`/settings`)**
   - Unduhan buku terstruktur NDJSON dengan pembaruan diferensial `since_version`, `ETag`, terjemahan AI real-time, serta pemisahan `meaning_id` / `meaning_en` (kredit sumber di [docs/BOOK_CREDITS.md](docs/BOOK_CREDITS.md)).
   - Tema **Light & Dark** (WCAG `>= 4,5:1`) dengan perpindahan instan tanpa lag, serta kartu **Profil "Kartu Pelajar 이음"** yang khas.

9. **Ruang Voxel 3D (`flutter_scene`) & Pengaturan (`/settings`)**
   - Panggung interaktif 3D real-time menggunakan engine `flutter_scene` + **Flutter GPU** (`EnableFlutterGPU` pada Android) dengan **20 model `.glb`** (dibatasi khusus pada Avatar & Voxel Room sesuai keputusan `D-013`) serta **10 ikon menu 2D Voxel Art**.
   - **12 Sprite Sheet Animasi (`.webp`):** `SpriteSheetPlayer` dan `AnimatedVoxelIcon` menghidupkan Tutor Ieum, Avatar, ikon streak api, mikrofon suara, speaker TTS, piala progres, dan peti hadiah di Dashboard, Latihan, AI Tutor, dan Dialog Selebrasi.
   - **Reduce Motion aktif otomatis** sesuai kebutuhan aksesibilitas; Settings mengelola tema, audio tombol, Voice Over, haptic, bahasa (`ID/EN/KO`), target TOPIK, dan Reset Soal.

---

## Persiapan & Menjalankan Aplikasi

### Prasyarat
- Flutter SDK `>= 3.47` (`3.50.3` terverifikasi) & Dart `>= 3.4`
- Java JDK 17 (`JAVA_HOME`) & Android SDK (`ANDROID_HOME`, `ndk;28.2.13676358`, `cmake;3.22.1`) untuk build Android

### Menjalankan Secara Lokal

```powershell
cd app
flutter pub get
flutter run --dart-define=IEUM_API_URL=http://127.0.0.1:8080
```

Jika menjalankan aplikasi di perangkat Android fisik via USB dan ingin terhubung ke backend Go lokal di port `8080`:

```powershell
adb reverse tcp:8080 tcp:8080
flutter run -d <device_id> --dart-define=IEUM_API_URL=http://127.0.0.1:8080
```

### Build APK (Debug & Release)

```powershell
cd app
flutter build apk --debug
flutter build apk --release
```

Hasil APK tersimpan di `app/build/app/outputs/flutter-apk/app-release.apk`.

---

## Gerbang Kualitas & Pengujian

Jalankan skrip verifikasi penuh sebelum commit/push:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/check.ps1
```

Atau jalankan langkah individual di dalam `app/`:

```powershell
dart format --output=none --set-exit-if-changed lib test
flutter analyze --no-fatal-infos
flutter test
```

Pipeline CI di [`.github/workflows/ci.yml`](.github/workflows/ci.yml) menjalankan seluruh pemeriksaan di atas dan memverifikasi build APK debug pada setiap push dan pull request ke `main`. Workflow rilis otomatis di [`.github/workflows/release.yml`](.github/workflows/release.yml) mem-build `app-release.apk` dan melampirkan biner APK (`ieum-<tag>-android-release.apk`) ke GitHub Releases pada setiap push tag `v*`.

---

## Lisensi & Hak Cipta

Hak Cipta © 2026 **Ryusaaa**.

- **Kode sumber aplikasi & generator aset:** Dirilis di bawah lisensi **MIT** — lihat [`LICENSE`](LICENSE).
- **Font display `Do Hyeon`:** Dirilis oleh Woowahan Brothers di bawah **SIL Open Font License 1.1 (`OFL-1.1`)**, salinan lisensi tersedia di `source_assets/fonts/do_hyeon/OFL.txt`.
- **Aset voxel 2D, sprite animasi, & model 3D `.glb`:** Karya orisinal proyek Ieum (rincian di [docs/ASSET_LICENSES.md](docs/ASSET_LICENSES.md)).

---

## Daftar Rute Utama Aplikasi

| Rute | Layar | Keterangan |
|---|---|---|
| `/` | `AuthScreen` | Masuk, Daftar, Bahasa Aplikasi, & Mode Offline |
| `/home` | `DashboardScreen` | Statistik, Misi Harian, & 4 Pulau Roadmap |
| `/hangul` | `HangulStudioScreen` | Papan tulis goresan & 60 huruf Hangul + % bar |
| `/hangul/reinforcement` | `HangulReinforcementScreen` | Drill penguatan seluruh huruf Hangul |
| `/grammar` | `GrammarStudioScreen` | 8 pola tata bahasa TOPIK + kuis mini |
| `/flashcards` | `FlashcardScreen` | 24 kartu SRS SM-2, kuis, Voice Over, & cek ucap |
| `/topik` | `TopikPracticeScreen` | Pemilihan fokus skill & ujian TOPIK 1 soal/halaman |
| `/tutor` | `TutorChatScreen` | Chat SSE AI Tutor, feedback, & Sandbox Personalisasi |
| `/profile` | `ProfileScreen` | `@username`, Avatar Builder, Statistik, & Sosial |
| `/social/feeds` | `SocialFeedsScreen` | Tambah teman `@username` & timeline feed belajar |
| `/room` | `VoxelRoomScreen` | Ruang Voxel 3D (`flutter_scene`), klip animasi, & grid 4×4 |
| `/settings` | `SettingsScreen` | Audio/Haptic, Bahasa, Target TOPIK + Terapkan, Logout |

---

## Dokumentasi Terkait

| Berkas | Isi |
|---|---|
| [AGENTS.md](AGENTS.md) | Aturan kerja & standar kode aset/aplikasi |
| [docs/GIT_AND_TESTING_RULES.md](docs/GIT_AND_TESTING_RULES.md) | Aturan branch, commit, push, dan pengujian |
| [docs/DESIGN_DECISIONS.md](docs/DESIGN_DECISIONS.md) | Keputusan desain yang disetujui & terbuka |
| [docs/BRAND_GUIDELINES.md](docs/BRAND_GUIDELINES.md) | Palet warna, tipografi, ikon, dan wordmark |
| [docs/VOXEL_STYLE_GUIDE.md](docs/VOXEL_STYLE_GUIDE.md) | Standar kamera ortografik, skala voxel, & material |
| [docs/ASSET_SPECIFICATION.md](docs/ASSET_SPECIFICATION.md) | Format, ukuran, penamaan, dan batas ukuran file aset |
| [docs/AGENTS_FLUTTER_SCENE.md](docs/AGENTS_FLUTTER_SCENE.md) | Panduan engine 3D realtime `flutter_scene` |
| [docs/tech/TECH_DECISIONS.md](docs/tech/TECH_DECISIONS.md) | Arsitektur teknis Flutter, Go, dan PostgreSQL |
| [docs/tech/CONTENT_POLICY.md](docs/tech/CONTENT_POLICY.md) | Kebijakan materi belajar orisinal & referensi |
| [backend/README.md](backend/README.md) | Setup manual Go backend, PostgreSQL, & endpoint API |
