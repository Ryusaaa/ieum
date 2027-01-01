# Ieum (이음)

**Ieum (`이음`)** adalah aplikasi pembelajaran bahasa Korea dan persiapan **TOPIK** dengan gaya visual **Voxel Living Diorama**, menggabungkan pendekatan belajar terstruktur (Hangul Studio 4-Stage, Mesin Belajar Terpadu "Sesi Hari Ini", Tata Bahasa 4-Checkpoint, Flashcard SM-2 SRS, Jalur Belajar Voxel 5 Pulau, Pustaka Buku Offline, Simulasi TOPIK) dengan **AI Tutor Real-Time (`이음`)** (SSE + mode Ngobrol suara), **Sosial WebSocket**, serta **Rig Avatar 2D Flutter Murni 60Hz**.

![Ieum v0.4.2 App Preview](docs/images/ieum_app_preview_v042.jpg)

---

## Ringkasan Rilis & Status (`v0.4.2+11`)

| Komponen | Lokasi | Versi / Branch | Status |
|---|---|---|---|
| Aplikasi Flutter | `app/` | `main` (`v0.4.2+11`) | Aktif — **204/204 tes lulus**, 7 tema WCAG `≥ 4,5:1`, Rig Avatar 2D 60Hz (Flutter murni), release signing + Google Sign-In |
| Backend Go API | [`Ryusaaa/ieum-backend`](https://github.com/Ryusaaa/ieum-backend) | `main` (`v0.4.2`) | Repo terpisah — Go 1.22+, PostgreSQL/`pgx`, Goose `00001`–`00011`, Google OAuth RS256, Tutor Turns SSE, Book Import, WebSocket |
| Sistem Aset 2D, Sprite & Voxel | `assets/`, `source_assets/`, `app/assets/` | `main` | Brand B2, Voxel Scene `scene.json`, Sprite Sheet `.webp` terkalibrasi (2–12 FPS), konten tata bahasa JSON, 20 SFX |
| Dokumentasi Teknis & Desain | `docs/` | `main` | `TECH_DECISIONS.md`, `GRAMMAR_CONTENT_REVIEW.md`, `ASSET_REQUESTS.md`, `CONTENT_POLICY.md`, `DEPLOY_BACKEND_LIVE.md` |

---

## Progres Pengembangan v0.4.0 – v0.4.2 (Fase 1–7)

1. **Fase 1 — Persistensi Progres Offline-First Per Akun:**
   - `ProgressStore` menyimpan state SRS kosakata, EXP, streak harian (`StudyStreakState` berbasis tanggal lokal), riwayat Hangul, progres tata bahasa, riwayat TOPIK, dan catatan aktivitas harian (`DailyActivityRecord`) ke `SharedPreferences` per akun (`local` maupun hash akun login).
   - `DailyExpLedger` mencegah duplikasi klaim EXP untuk item yang sama di hari yang sama.
2. **Fase 2 — Kalibrasi Motion & Refresh Rate 120Hz:**
   - Memisahkan laju frame sprite diskrit (`2–12 FPS` di `V04SpriteManifest` tanpa alpha cross-fade *ghosting*) dari gerak spasial `60Hz`.
   - Dukungan mode layar refresh tertinggi pada resolusi yang sama di `MainActivity.kt` Android (hingga 120Hz).
   - 7 tema warna (`light`, `dark`, `sky`, `sakura`, `matcha`, `lavender`, `hanji`) yang lolos uji kontras WCAG 2.1 `≥ 4,5:1`.
3. **Fase 3 — Tutor AI Minimalis (`Chat` & `Ngobrol`):**
   - Antarmuka Tutor dipecah ke widget modular di `app/lib/features/tutor/widgets/` (`tutor_header`, `tutor_message_list`, `tutor_message`, `tutor_composer`, `tutor_typing_bubble`, `tutor_empty_state`, `tutor_voice_stage`, `tutor_settings_sheet`).
   - Streaming SSE (`/v1/tutor/turns` & `/v1/tutor/stream`), mode suara real-time dengan `SignalOrb`, kuota harian (`/v1/tutor/quota`), persistensi riwayat chat per akun, serta pemetaan pesan error ramah pengguna.
4. **Fase 4 — Hangul Studio 4-Stage & Evaluator Goresan Nyata:**
   - `HangulStrokeEvaluator` menilai tulisan menggunakan template vektor per jamo dengan 3 metrik terukur (**Cakupan 40%**, **Presisi 35%**, **Jumlah & Arah Goresan 25%**; lulus jika total `≥ 70%`, cakupan `≥ 60%`, presisi `≥ 60%`).
   - `HangulSyllableFamilyGenerator` menghasilkan variasi suku kata dinamis berbasis huruf utama yang dipilih.
   - Alur 4-Checkpoint per huruf (CP 1 panduan penuh → CP 2 variasi 3 suku kata → CP 3 verifikasi audio → CP 4 tulis mandiri dengan tombol **Hint** opsional).
5. **Fase 5 — Mesin Belajar Terpadu ("Sesi Hari Ini") & Tata Bahasa Terstruktur:**
   - `LearningEngine` (`/today`) menyatukan review kosakata, Hangul, dan tata bahasa dalam satu sesi harian (maks. 20 review jatuh tempo berselang-seling, maks. 5 item lemah, penundaan materi baru jika tunggakan > 30, ringkasan akhir).
   - Konten tata bahasa kategori **Partikel Inti** (`app/assets/learning/grammar_v1.json`, 7 pola, 28 contoh 3 bahasa, 28 soal) dengan alur 4-Checkpoint (`GrammarCheckpointController`) dan penjadwalan ulang **SM-2** (`lulus` setelah CP 4, baru menjadi `dikuasai` setelah review `≥ 80%` minimal 1 hari kemudian).
6. **Fase 6 — Jalur Belajar Voxel 5 Pulau:**
   - Beranda menampilkan peta 5 pulau (`Hangul`, `Partikel`, `Konjugasi`, `Ekspresi`, `Penghubung`) dengan progres penguasaan nyata dari mesin belajar.
   - Kunci lunak: pulau berikutnya terbuka otomatis setelah pulau sebelumnya dikuasai, atau lewat **Tes Penempatan 10 soal** (lulus `≥ 80%`).
   - Hadiah furnitur ruang voxel idempoten terbuka saat kelompok materi berstatus `dikuasai`.
7. **Fase 6B — Hub Profil, Kosmetik, Statistik, Teman & Mode Ruang:**
   - `UserProfileScreen` diringkas menjadi hub 5 menu menuju halaman terpisah: **Edit Kosmetik Avatar** (`AvatarCosmeticsScreen` dengan pratinjau animasi tetap di atas dan grid lazy 3 kolom), **Statistik Belajar** (`StudyStatsScreen` rentang `7 Hari` / `30 Hari` / `Semua`, heatmap aktivitas, penguasaan per skill, item lemah, jadwal review, dan riwayat TOPIK), **Teman & Feed** (`SocialFeedsScreen` 3 tab: `Feed`, `Daftar Teman`, `Papan Mingguan` + `AddFriendScreen`), **Ruang Voxel Saya** (`VoxelRoomScreen` mode `Atur`, `Inventori`, `Misi`), dan **Pengaturan Aplikasi**.
8. **Fase 7 — Rig Avatar 2D Flutter Murni 60Hz (Opsi A):**
   - Implementasi tanpa dependensi `flame`: `VoxelScene.composeAvatarParts` memisahkan bagian tubuh (`leftLeg`, `rightLeg`, `torsoOutfit`, `leftArm`, `rightArm`, `headFace`, `eyesBlink`, `hairAccessory`), digerakkan pada 60Hz oleh `AvatarRigPoseSolver` (napas torso, ayunan lengan berlawanan, *follow-through* kepala ~100ms, kedipan mata prosedural), `AvatarRigSpring`, dan `VoxelParticleLayer`.
9. **Autentikasi Google & Rilis Produksi (`v0.4.2`):**
   - Integrasi `google_sign_in ^7.2.0` (`GOOGLE_SERVER_CLIENT_ID`), penautan akun (`409 link_required`), interceptor refresh token *single-flight* `401`, serta release signing Android otomatis via GitHub Actions.

---

## Cara Mencoba (Reviewer / Pengguna)

- **Unduh APK Rilis Terbaru (`v0.4.2`):** [GitHub Releases (APK Android Terbaru)](https://github.com/Ryusaaa/ieum/releases/latest) — sudah terhubung ke backend produksi ([Health Check](https://ieum-backend-production.up.railway.app/v1/health)).
- **Langsung Coba Tanpa Login:** Ketuk **Lanjut Mode Offline** pada layar masuk — seluruh fitur belajar inti (Sesi Hari Ini, Hangul Studio + Hint CP 4, Tata Bahasa, Flashcard SM-2, Simulasi TOPIK, AI Tutor lokal, Avatar Builder, Statistik, Ruang Voxel, dan 7 Tema) langsung berjalan offline.
- **Mode Online & Real-Time:** Masuk dengan Email/Password atau **Lanjutkan dengan Google** untuk sinkronisasi AI Tutor SSE, Teman & Feed WebSocket (`/v1/social/ws`), dan Pustaka Buku (`/v1/content/books` & `/v1/content/imports`). Panduan deploy backend mandiri ada di [docs/DEPLOY_BACKEND_LIVE.md](docs/DEPLOY_BACKEND_LIVE.md).

---

## Arsitektur Direktori Frontend

```text
ieum/
├── app/                          # Aplikasi Flutter (Android / multiplatform)
│   ├── assets/
│   │   ├── learning/             # Konten kurikulum JSON (grammar_v1.json)
│   │   ├── sprites/v0_4/         # Sprite sheet animasi .webp terkalibrasi
│   │   └── voxel/                # Definisi model & pose voxel (scene.json)
│   ├── lib/
│   │   ├── assets/               # AssetCatalog & V04SpriteManifest
│   │   ├── core/
│   │   │   ├── feedback/         # FeedbackService, AudioPlayers, TTS/STT
│   │   │   ├── l10n/             # Lokalisasi penuh ID / EN / KO (IeumL10n)
│   │   │   ├── motion/           # Token durasi & kurva IeumMotion
│   │   │   ├── network/          # HttpIeumApiClient & SingleFlightTokenRefresher
│   │   │   ├── routing/          # IeumPageRoute & transisi 220–260ms
│   │   │   ├── theme/            # Token 7 tema WCAG >= 4.5:1 (IeumThemeTokens)
│   │   │   └── widgets/          # PressableBlock, VoxelButton, IeumBottomNav, BlockProgress, CountUp
│   │   ├── domain/               # HangulStrokeEvaluator, LearningEngine, LearningPathEngine, StatisticsCalculator, SM-2, TopikScoringEngine
│   │   ├── features/             # auth, avatar, content, dashboard, practice, profile, quests, rewards, room, settings, social, tutor, voxel
│   │   ├── models/               # UserProfile, AvatarConfig, ProfileStats, PreferredLanguage
│   │   ├── routing/              # Konfigurasi GoRouter (IeumRoutes)
│   │   └── state/                # ProgressStore, SessionController, SrsController, TopikController, TutorController
│   └── test/                     # 204 unit, guard, & widget tests (flutter test)
├── assets/                       # Master aset brand, ikon, karakter, SFX
├── source_assets/                # Sumber font & generator aset voxel
├── docs/                         # Dokumentasi teknis, desain, kebijakan konten, & screenshot
└── scripts/check.ps1             # Gerbang kualitas otomatis (format, analyze, test)
```

---

## Daftar Rute Utama Aplikasi

| Rute | Layar | Keterangan |
|---|---|---|
| `/` | `AuthScreen` | Masuk, Daftar, Google Sign-In, Bahasa, & Mode Offline |
| `/home` | `DashboardScreen` | Tombol Sesi Hari Ini, Peta 5 Pulau Voxel, Misi Harian, Tautan Cepat |
| `/today` | `TodaySessionScreen` | Sesi belajar terpadu harian (`LearningEngine`) |
| `/hangul` | `HangulStudioScreen` | Papan tulis goresan 4-Checkpoint, variasi suku kata, & Hint CP 4 |
| `/hangul/reinforcement` | `HangulReinforcementScreen` | Review penguatan huruf Hangul |
| `/grammar` | `GrammarStudioScreen` | Checkpoint Studio 4 tahap + unit tata bahasa & buku |
| `/flashcards` | `FlashcardScreen` | 24+ kartu SRS SM-2, kuis, Voice Over, & uji pelafalan |
| `/topik` | `TopikPracticeScreen` | Pemilihan fokus skill & ujian TOPIK fokus fullscreen |
| `/tutor` | `TutorChatScreen` | Chat SSE & mode Ngobrol suara AI Tutor |
| `/profile` | `UserProfileScreen` | Kartu Pelajar 이음 & hub 5 menu |
| `/profile/cosmetics` | `AvatarCosmeticsScreen` | Editor kosmetik avatar (pratinjau tetap + grid 3 kolom) |
| `/stats` | `StudyStatsScreen` | Statistik `7d`/`30d`/`Semua`, heatmap, item lemah, riwayat TOPIK |
| `/social/feeds` | `SocialFeedsScreen` | Tab Feed, Daftar Teman, & Papan Mingguan (WebSocket live) |
| `/social/add` | `AddFriendScreen` | Cari `@username`, permintaan masuk & keluar |
| `/library` | `ContentLibraryScreen` | Pustaka buku offline & impor dokumen pribadi |
| `/room` | `VoxelRoomScreen` | Ruang voxel 4×4 dengan mode `Atur`, `Inventori`, & `Misi` |
| `/settings` | `SettingsScreen` | Tema (7 tema), audio/haptic, bahasa, target TOPIK, logout |

---

## Persiapan, Build & Gerbang Kualitas

### Prasyarat
- Flutter SDK `>= 3.47` (`3.50.3` terverifikasi) & Dart `>= 3.4`
- Java JDK 17 (`JAVA_HOME`) & Android SDK

### Menjalankan Secara Lokal

```powershell
cd app
flutter pub get
flutter run --dart-define=IEUM_API_URL=http://127.0.0.1:8080
```

Jika menguji ke backend lokal melalui USB Android:

```powershell
adb reverse tcp:8080 tcp:8080
flutter run -d <device_id> --dart-define=IEUM_API_URL=http://127.0.0.1:8080 --dart-define=GOOGLE_SERVER_CLIENT_ID=<WEB_CLIENT_ID>
```

### Build APK Release Produksi

```powershell
cd app
flutter build apk --release --dart-define=IEUM_API_URL=https://ieum-backend-production.up.railway.app --dart-define=GOOGLE_SERVER_CLIENT_ID=<WEB_CLIENT_ID>
```

### Gerbang Kualitas (`204/204` Tes Lulus)

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/check.ps1
```

Pipeline CI di [`.github/workflows/ci.yml`](.github/workflows/ci.yml) menjalankan format, analyze, seluruh test suite, dan build APK debug pada setiap push/PR ke `main`. Workflow rilis di [`.github/workflows/release.yml`](.github/workflows/release.yml) men-decode keystore rilis dari GitHub Secrets (`ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`, `GOOGLE_SERVER_CLIENT_ID`) dan menerbitkan `ieum-<tag>-android-release.apk` di GitHub Releases pada setiap tag `v*`.

---

## Dokumentasi Terkait

| Berkas | Isi |
|---|---|
| [docs/tech/TECH_DECISIONS.md](docs/tech/TECH_DECISIONS.md) | Keputusan arsitektur & teknis Fase 1–7 (`v0.4.1`) |
| [docs/tech/GRAMMAR_CONTENT_REVIEW.md](docs/tech/GRAMMAR_CONTENT_REVIEW.md) | Daftar kalimat & soal tata bahasa (`Proposed`) untuk tinjauan manusia |
| [docs/tech/ASSET_REQUESTS.md](docs/tech/ASSET_REQUESTS.md) | Daftar permintaan aset opsional (sprite pulau ke-5) |
| [docs/tech/CONTENT_POLICY.md](docs/tech/CONTENT_POLICY.md) | Kebijakan materi belajar orisinal & lisensi terbuka |
| [docs/GIT_AND_TESTING_RULES.md](docs/GIT_AND_TESTING_RULES.md) | Aturan branch, commit, push, dan pengujian |
| [docs/DEPLOY_BACKEND_LIVE.md](docs/DEPLOY_BACKEND_LIVE.md) | Panduan deployment backend produksi |
| [LICENSE](LICENSE) | Lisensi MIT (kode aplikasi) & catatan lisensi aset/font |
