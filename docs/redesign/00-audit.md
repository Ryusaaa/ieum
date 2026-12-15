# Audit Redesign Ieum — Fase 0

Tanggal: 2026-12-15  
Branch: `feat/ieum-voxel-redesign`

## 1. Inventaris Saat Ini (`app/lib/`)

| Layer | File | Status & Catatan |
|---|---|---|
| Entry & Theme | `main.dart`, `theme/ieum_tokens.dart`, `theme/ieum_theme.dart` | Menggunakan `IeumColors`, `IeumTypography`, `IeumSpacing` dari `BRAND_GUIDELINES.md`. Belum ada `IeumRadius`, shadow blok, `MotionScope`, maupun `IeumMotion`. |
| Routing | `routing/app_router.dart` | `go_router` dengan 8 rute datar (`onboarding`, `home`, `profile`, `hangul`, `flashcards`, `topik`, `tutor`, `stats`) memakai transisi default tanpa swipe-back interaktif atau bottom-nav shell. |
| Layar (8 file) | `onboarding_screen.dart`, `home_screen.dart`, `hangul_screen.dart`, `flashcard_screen.dart`, `topik_screen.dart`, `tutor_screen.dart`, `profile_screen.dart`, `stats_screen.dart` | Tata letak dasar Material standar (`Card`, `ListTile`, `FilledButton`, `InkWell`). Belum ada auth login/register di UI, roadmap pulau voxel, Voice Over, audio tombol, avatar interaktif ber-state, maupun Settings. |
| State (`Riverpod`) | `state/session_controller.dart`, `state/srs_controller.dart`, `state/tutor_controller.dart` | State masih lokal in-memory (`ProfileController`, `SrsController`, `TutorController` dengan `FakeTutorClient`). Belum terhubung ke endpoint backend Go (`/v1/auth/*`, `/v1/profile`, `/v1/srs/sync`, `/v1/tutor/stream`). |
| Domain (Terkunci) | `domain/sm2_scheduler.dart`, `domain/readiness_calculator.dart` | **Terkunci** (aturan keras: tidak boleh diubah). Teruji unit. |
| Domain lain | `domain/hangul_catalog.dart`, `domain/topik_session.dart`, `models/profile_models.dart`, `assets/asset_catalog.dart` | `AssetCatalog` sudah memuat 50+ path WebP (termasuk `ui.icon.*` dan layer rambut/baju/aksesori baru). `app/pubspec.yaml` belum mencantumkan `- assets/ui/icons/`. |

## 2. Inventaris Aset & Mockup

- **Mockup UI/UX target (6 layar + sheet):** `assets/ui/mockups/ui_mockup_{auth_login,dashboard_roadmap,lesson_voice,tutor_chat,profile_avatar,settings}.png`.
- **Ukuran aset runtime di `app/assets/`:** 50 file, total **1.402.236 byte (~1,34 MB)** — jauh di bawah anggaran 12 MB awal.
- **Kekurangan aset untuk Fase 1–5:**
  - `assets/ui/icons/` belum terdaftar di `app/pubspec.yaml`.
  - File audio SFX (`assets/audio/sfx/*.wav`) & `assets/audio/LICENSES.md` belum ada (perlu synthesizer/WAV placeholder + pencatatan lisensi).
  - File `.riv` Rive avatar/tutor belum ada (fallback resmi §5.1 memakai komposit multi-layer sprite WebP + animasi transform/partikel `CustomPainter` agar ringan dan mengikuti `D-012`).
  - Font `Noto Sans KR` belum dibundel file `.ttf`/`.otf` di `app/assets/fonts/` karena status verifikasi lisensi di `BRAND_GUIDELINES.md` masih terbuka; `DoHyeon-Regular.ttf` (SIL OFL-1.1) sudah dibundel.

## 3. Gap vs Skill & 6 Mockup

1. **Motion & Primitive:** Belum ada `MotionScope`, `PressableBlock`, `VoxelButton`, `StaggerIn`, `IeumPageRoute`, `IeumSheet`, `BlockProgress`, `CountUp`.
2. **Feedback Audio & Haptic:** Belum ada `FeedbackService` (preload, pool, ducking, SFX + haptic berpasangan, toggle terpisah di Settings).
3. **Avatar & Tutor Ber-state:** `ProfileScreen` baru memilih 3 preset statis; `TutorScreen` baru bertukar 2 gambar statis. Belum ada state machine §5.2 (`idle`, `wave`, `cheer`, `celebrate`, `think`, `sad_soft`, `talk`, `listen`, `sleep`, `try_on`) maupun builder per-layer (`base -> outfit -> expression -> hair -> accessory`).
4. **Layar vs Mockup:**
   - **Auth:** Saat ini hanya `OnboardingScreen` statis; belum ada Login/Register + pilihan bahasa awal ID/EN/KO.
   - **Dashboard & Roadmap:** Saat ini `HomeScreen` datar dengan 4 ikon kecil; mockup memakai kartu sambutan indigo, 2 kartu statistik (`CountUp` streak/EXP & kesiapan TOPIK), roadmap 4 pulau voxel dengan jalur blok, dan bottom nav voxel 5 tab.
   - **Latihan & Voice Over:** `HangulScreen` belum punya kuis/tracing; `FlashcardScreen` belum punya flip 3D/swipe, tombol Voice Over `ko-KR`, maupun lembaran feedback benar/salah; `TopikScreen` belum punya mode fokus.
   - **Tutor AI:** Belum ada Voice mode (mic STT + TTS per kalimat + amplitudo bibir), quick-reply chips stagger, maupun retry saat offline/putus.
   - **Profil:** Belum ada tab `Avatar | Statistik | Teman & Feeds`, builder per-layer, dan pratinjau aktivitas sosial.
   - **Settings:** Layar belum ada.
5. **Lokalisasi (l10n):** Teks masih hard-coded bahasa Indonesia; belum ada sistem l10n dinamis `ID / EN / KO`.

## 4. Konflik Repo vs Skill & Resolusi

| Topik | Skill | Repo (`BRAND_GUIDELINES.md` / `AGENTS.md`) | Keputusan |
|---|---|---|---|
| Warna & Font | Default §2 (`IeumColors` 7 warna, `Noto Sans KR`) | `BRAND_GUIDELINES.md` punya `indigoTop`, `indigoLeft`, `indigoRight`, `indigoDeep` + `Do Hyeon` terbundel (`Noto Sans KR` belum terbundel) | **Repo menang:** pertahankan semua token `BRAND_GUIDELINES.md`, tambah `IeumRadius` dan surface/shadow turunan harmonis. |
| Komentar & Docstring | Contoh kode punya komentar singkat (`// latar utama hangat`) | `AGENTS.md` / `TECH_AGENTS.md`: **tanpa komentar dan tanpa docstring** di seluruh kode | **Repo menang:** seluruh kode Dart baru/ubah ditulis tanpa komentar dan docstring. |
| Avatar Engine | `rive` sebagai opsi utama, fallback multi-layer `CustomPainter` | `D-012` sudah menghasilkan sprite WebP per-layer `512x512` (`base -> outfit -> expression -> hair -> accessory`) | Gunakan mesin state + komposit multi-layer sprite WebP (`VoxelAvatar` / `VoxelTutor`) + placeholder catatan `.riv` di `PROGRESS.md`. |
| Fitur Backend P1 | Daily quest, streak freeze, friends/feeds, `event: meta` tutor | Backend Go + DB `goose` dikunci pada redesign ini | Fitur P1 yang butuh backend tidak diimplementasikan; ditulis sebagai proposal API + migrasi di `docs/redesign/proposals/`. |

## 5. Dependency & Rencana Paket (Dicek di `pub.dev`)

- Paket saat ini: `flutter_riverpod: ^2.6.1`, `go_router: ^14.6.2`, `flutter_lints: ^5.0.0`.
- Paket target yang diverifikasi di `pub.dev`:
  - `flutter_animate: ^4.5.2` (deklaratif stagger/entrance jika diperlukan)
  - `audioplayers: ^6.1.0` (pool SFX pendek & kontrol volume/ducking lintas Android/Windows)
  - `flutter_tts: ^3.8.5` (Voice Over `ko-KR` dengan rate normal / 0.75x)
  - `speech_to_text: ^7.3.0` (input suara mode ngobrol AI & skor pelafalan sederhana)
  - `shared_preferences: ^2.5.5` (persistensi toggle audio/voice over, bahasa lokal, sesi, daily quest & Voxel Room lokal)
- Catatan risiko: pastikan abstraksi service audio/TTS/STT memakai interface agar `flutter test` di host Windows berjalan deterministik tanpa dependensi plugin platform native.

## 6. Hasil Baseline Awal

- `flutter analyze`: exit code `0` (0 error, 0 warning; 16 `info` bawaan Flutter 3.50.3 terkait transisi `package:flutter/material.dart`).
- `flutter test`: **13/13 lulus** (`app_smoke_test`, `asset_catalog_test`, `profile_models_test`, `readiness_calculator_test`, `sm2_scheduler_test`, `srs_hangul_test`, `stats_screen_test`, `topik_session_test`, `tutor_screen_test`).
