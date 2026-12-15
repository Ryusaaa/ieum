# Ieum (이음)

Aplikasi belajar bahasa Korea dan persiapan TOPIK dengan gaya **Voxel Living Diorama**.

## Status

| Bagian | Status |
|---|---|
| Identitas visual & aset (`assets/`) | Selesai — ikon B2, wordmark `이음`, avatar voxel per-layer, aset dunia belajar, ikon UI voxel, 6 mockup layar, manifest 71 entri |
| Audio SFX & dokumentasi lisensi | Selesai — 20 berkas WAV placeholder C-mayor pentatonik ([LICENSES.md](assets/audio/LICENSES.md)) |
| Aplikasi Flutter (`app/`) | Redesign Fase 0–7 di branch `feat/ieum-voxel-redesign` (`flutter analyze` bersih, 33 test lulus) |
| Backend Go (`backend/`) | Repo terpisah (`ieum-backend`, lihat [backend/README.md](backend/README.md)) |

## Fitur Aplikasi (`app/`)

- **Auth & Lokalisasi (`ID / EN / KO`):** Layar Masuk/Daftar terhubung ke backend Go dengan mode belajar offline, serta pergantian bahasa menyeluruh.
- **Dashboard & Roadmap Belajar:** Ringkasan statistik (`CountUp` streak, EXP, dan kesiapan TOPIK), **Daily Quest** lokal, dan 4 tahap roadmap pulau voxel dengan `BlockProgress`.
- **Latihan & Voice Over (`ko-KR`):**
  - Studio Hangul (peta konsonan, vokal, suku kata, pelafalan, dan latihan goresan interaktif).
  - Flashcard SRS (SM-2 offline-first, flip & swipe) + mode kuis dengan tombol Voice Over normal/`0.75×` serta skor pelafalan sederhana.
  - Simulasi TOPIK ber-timer dengan *Focus Mode*.
- **AI Tutor (`이음`):** Obrolan bubble & mode suara (`speech_to_text` + TTS) terhubung ke SSE `/v1/tutor/stream` (dengan fallback offline).
- **Profil, Avatar Builder, & Ruang Voxel:** Editor avatar per-layer (`base -> outfit -> expression -> hair -> accessory`) ber-state animasi, pratinjau statistik & sosial, serta **Voxel Room** grid 4×4 lokal.
- **Settings & Aksesibilitas:** Toggle terpisah untuk Efek Suara Tombol, Voice Over & Ngobrol AI, Haptic, Reduce Motion, target TOPIK 1–6, dan logout.

## Menjalankan Aplikasi

```powershell
cd app
flutter pub get
flutter run --dart-define=IEUM_API_URL=http://127.0.0.1:8080
```

Jika menguji backend lokal melalui perangkat Android fisik lewat USB:

```powershell
adb reverse tcp:8080 tcp:8080
```

### Layar Debug Redesign

Dari aplikasi: **Settings** (bagian bawah) -> **Widget Gallery** (`/debug/gallery`) atau **Avatar Debug** (`/debug/avatar`).

## Gerbang Kualitas & Tes

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/check.ps1
```

Atau secara terpisah di folder `app/`:

```powershell
dart format --output=none --set-exit-if-changed lib test
flutter analyze --no-fatal-infos
flutter test
```

## Dokumen Utama

| Berkas | Isi |
|---|---|
| [AGENTS.md](AGENTS.md) | Aturan kerja dan standar kode |
| [docs/DESIGN_DECISIONS.md](docs/DESIGN_DECISIONS.md) | Keputusan desain yang disetujui & terbuka |
| [docs/BRAND_GUIDELINES.md](docs/BRAND_GUIDELINES.md) | Palet, tipografi, ikon, dan wordmark |
| [docs/redesign/00-audit.md](docs/redesign/00-audit.md) | Audit pra-redesign |
| [docs/redesign/PROGRESS.md](docs/redesign/PROGRESS.md) | Pelacakan fase redesign & daftar aset |
| [docs/redesign/proposals/](docs/redesign/proposals/01-streak-freeze.md) | Proposal endpoint & migrasi backend pasca-redesign |
| [docs/redesign/99-release-notes.md](docs/redesign/99-release-notes.md) | Catatan rilis redesign Fase 0–7 |
