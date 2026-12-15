# Release Notes Redesign Ieum (Fase 0–7)

Tanggal: 2026-12-15  
Branch: `feat/ieum-voxel-redesign`

## 1. Ringkasan Eksekusi

Seluruh fase redesign `ieum-voxel-motion-redesign` dari Fase 0 sampai Fase 7 telah selesai dikerjakan di atas arsitektur Flutter (`flutter_riverpod`, `go_router`) tanpa menyentuh `sm2_scheduler.dart`, `readiness_calculator.dart`, folder `backend/`, maupun skema migrasi `goose`.

## 2. Arsitektur Baru

- **Design System & Motion (`app/lib/core/`):**
  - Token warna, radius, jarak, tipografi (`BRAND_GUIDELINES.md` + `IeumRadius`), serta konstanta spring/durasi (`IeumMotion`).
  - `MotionScope` membaca `MediaQuery.disableAnimations` maupun toggle pengguna di Settings.
  - Primitive reusable: `PressableBlock`, `VoxelButton`, `StaggerIn`, `IeumPageRoute` (parallax + swipe-back interaktif tepi kiri), `IeumSheet` (spring detents + rubber-band), `BlockProgress`, `CountUp`, `IeumBottomNav`, `BreakIntoBlocksOverlay`.
- **Feedback Audio & Voice (`app/lib/core/feedback/`):**
  - `AudioFeedbackService` dengan pool `AudioPlayer` preloaded untuk 20 SFX WAV C mayor pentatonik (`assets/audio/sfx/`, `assets/audio/LICENSES.md`), variasi pitch 3-step saat tap, haptic berpasangan, ducking otomatis saat Voice Over/AI berbicara, dan pemulihan saat aplikasi pause.
  - `TtsVoiceOverService` (`ko-KR` normal & `0.75x`) dan `SttSpeechCaptureService`.
- **Avatar & Tutor Beranimasi (`app/lib/features/avatar/`):**
  - `VoxelAvatar` (multi-layer `base -> outfit -> expression -> hair -> accessory`) dan `VoxelTutor` berbagi mesin gerak `VoxelCharacterStage` untuk seluruh 10 state (`idle`, `wave`, `cheer`, `celebrate`, `think`, `sadSoft`, `talk`, `listen`, `sleep`, `tryOn`) beserta lip-sync `amplitude`, drag-rotate, dan `VoxelAvatarBuilder` per-layer.
- **Layar & Lokalisasi (`app/lib/features/` & `app/lib/core/l10n/`):**
  - 6 layar mockup (`Auth`, `Dashboard & Roadmap`, `Latihan & Voice Over` / `Hangul Studio` / `TOPIK Focus Mode`, `Tutor AI Voice + Bubble`, `Profil + Builder + Statistik + Sosial`, `Settings`) + `VoxelRoomScreen` + `DailyQuestController` + `PronunciationScorer` seluruhnya terlokalisasi (`ID / EN / KO`).

## 3. Verifikasi & Anggaran Aset

- **Ukuran aset bundel runtime (`app/assets/`):** 70 berkas = **1.916.878 byte (~1,83 MB)** (< batas 12 MB §4.3), disertai `precacheImage` pada layar Dashboard.
- **Linter & Analisis (`flutter analyze`):** exit code `0` (0 error, 0 warning; hanya info bawaan transisi `package:flutter/material.dart` Flutter 3.50.3).
- **Automated Tests (`flutter test`):** **33/33 lulus** mencakup logika murni (`Sm2Scheduler`, `ReadinessCalculator`, `PronunciationScorer`, `VoxelPoseCalculator`, `DailyQuestController`), audio pool/ducking, state avatar/tutor, alur 6 layar + Settings, momen perayaan, serta uji font `1.6x` & system `disableAnimations`.
- **Catatan verifikasi manual yang belum dijalankan di perangkat keras:** profiling frame chart Flutter DevTools 60/120 fps di perangkat fisik (`22021211RG`), pemutaran audio/mic/TTS native langsung di perangkat Android fisik, dan penangkapan video demo.

## 4. Layar Debug & Verifikasi Cepat

- **Widget Gallery:** navigasi dari Settings -> `Widget Gallery`, atau rute `/debug/gallery`.
- **Avatar & Tutor Debug:** navigasi dari Settings -> `Avatar Debug`, atau rute `/debug/avatar`.

## 5. Proposal Backend & Aset Pengguna

- **Proposal API + Migrasi (`docs/redesign/proposals/`):**
  1. `01-streak-freeze.md`
  2. `02-friends-feeds-nudge.md`
  3. `03-tutor-sse-meta-and-avatar-layers.md`
- **Daftar aset untuk dilengkapi/diperbarui user:** lihat `docs/redesign/PROGRESS.md`.
