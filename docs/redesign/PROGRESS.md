# Progres Redesign Ieum (이음)

Branch: `feat/ieum-voxel-redesign`

## Status Fase

- [x] **Fase 0 — Audit** (`docs/redesign/00-audit.md`)
- [x] **Fase 1 — Fondasi Design System & Motion**
- [x] **Fase 2 — Audio & Haptic (`FeedbackService`)**
- [ ] **Fase 3 — Avatar & Tutor Voxel Beranimasi**
- [ ] **Fase 4 — Redesign 6 Layar & L10n (`ID/EN/KO`)**
- [ ] **Fase 5 — Momen Besar (`BreakIntoBlocks`, Level/Streak/Chest)**
- [ ] **Fase 6 — Fitur P1 Client & Proposal API Backend**
- [ ] **Fase 7 — Polish, Profiling & Release Notes**

## Keputusan & Asumsi Kerja

- Seluruh kode Dart ditulis tanpa komentar dan docstring sesuai aturan `AGENTS.md` / `TECH_AGENTS.md`.
- Domain `sm2_scheduler.dart` dan `readiness_calculator.dart`, folder `backend/`, serta migrasi DB `goose` tidak diubah.
- Avatar & Tutor memakai arsitektur state machine (§5.2) berbasis komposit multi-layer sprite WebP (`base -> outfit -> expression -> hair -> accessory`) sesuai `D-012` + `CustomPainter` efek gerak/partikel agar ringan (< 12 MB).
- Audio SFX dibangun sebagai generator/aset WAV C-mayor pentatonik yang dapat diganti langsung oleh aset studio final tanpa mengubah kode pemanggil.

## Aset yang Harus Disiapkan User

1. **Rive state machine (`.riv`) opsional** bila ingin mengganti animasi multi-layer sprite saat ini ke bone/mesh Rive (`app/assets/avatar/rive/`).
2. **Final studio SFX WAV** (`assets/audio/sfx/*.wav`) untuk menggantikan WAV placeholder sintesis saat ini (pertahankan nama file identik).
3. **Font `Noto Sans KR`** (`.ttf`/`.otf`) setelah verifikasi lisensi SIL OFL dicatat resmi, lalu daftarkan di `app/pubspec.yaml`.
4. **Ikon UI `ui_icon_settings_gear`** versi kontras lebih tinggi untuk latar krem terang (saat ini dimitigasi dengan badge kontras pada UI).

## TODO Berikutnya

1. Masuk Fase 3: bangun `VoxelAvatar`, `VoxelTutor`, state machine §5.2 (`idle`, `wave`, `cheer`, `celebrate`, `think`, `sadSoft`, `talk`, `listen`, `sleep`, `tryOn`), avatar builder per-layer, dan layar debug pemicu state.
