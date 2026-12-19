# Laporan Overhaul O1–O5 — Ieum (이음)

Tanggal: **19 Desember 2026**  
Branch PR:
- `ieum`: `feat/overhaul-o1-o5-design-motion` (dari `fix/practice-exp-single-source`)
- `ieum-backend`: `feat/bug-3-2-batch-translate` (dari `main`)

*(Tidak ada merge langsung ke `main` sesuai aturan branch + PR).*

---

## 1. Bug 3.2 — Terjemahan Massal Kosakata Buku
- **Backend (`cmd/translate-books`, `internal/bookimport/translator.go`)**:
  - Perintah CLI idempoten untuk menerjemahkan `kartu_kosakata` ke `payload["meaning_id"]` dengan penanda `translation: "machine"` (mempertahankan `meaning` Inggris agar kompatibel mundur) dan opsi `--set-public=true`.
  - `--dry-run=true` terhadap PostgreSQL lokal melaporkan **1.500 item** dalam **60 batch** dengan 20 sampel.
- **Klien (`SrsController`, `LessonPracticeScreen`)**:
  - `meaningEn`, `meaningId`, dan `meaningKo` dipisahkan secara ketat (tidak ada lagi penyalinan teks Inggris ke `meaningId`/`meaningKo`).
  - Kartu menampilkan badge **"Terjemahan otomatis"** (atau *"Bahasa Inggris (belum diterjemahkan)"* jika `meaning_id` kosong) serta tombol **"Laporkan terjemahan"** yang disimpan lokal di `SharedPreferences`.
  - Kredit sumber buku dicatat di `docs/BOOK_CREDITS.md`.

## 2. Tahap O1–O4 — Bahasa Desain, Komponen Bersama, Tema Light/Dark & Gerak Halus
- **Paket `animations: 3.0.0`** ditambahkan dan dipin persis di `app/pubspec.yaml`.
- **Token Gerak & `IeumMotion`**: token durasi (`micro 120 ms`, `small 220 ms`, `medium 320 ms`, `large 450 ms`, `reward 700 ms`, `exitMicro 90 ms`, `exitMedium 220 ms`) disinkronkan lewat `assets/design_tokens.json` → `generated_tokens.dart` + `IeumMotion`, dengan kurva `IeumMotion.click`, `enter`, `exit`, dan pembungkus `IeumMotion.resolve` (`Duration.zero` saat `disableAnimations` / *Kurangi animasi* aktif).
- **Komponen Bersama**:
  - `IeumScreen` (`app/lib/core/widgets/ieum_screen.dart`)
  - `IeumConnectingProgress` (`app/lib/core/widgets/ieum_connecting_progress.dart`) — motif khas *"blok yang menyambung"*
  - `IeumLoadingSkeleton`, `IeumEmptyState`, `IeumErrorState`, `IeumOfflineBanner` (`app/lib/core/widgets/ieum_state_views.dart`)
  - `showIeumDialog`, `showIeumBottomSheet`, `showIeumToast` (`app/lib/core/widgets/ieum_dialog.dart`)
- **Transisi Rute**: `FadeThroughTransition` untuk 5 tab utama dan `SharedAxisTransition` untuk halaman anak (`app/lib/core/routing/ieum_page_route.dart`).
- **Tema Light & Dark**: `ThemeMode` (`Sistem` / `Terang` / `Gelap`) + sakelar *Kurangi animasi* tersedia di `SettingsScreen`, dan kedua tema lulus uji kontras WCAG `>= 4.5:1`.
- **Guard Tests (`overhaul_o1_o5_guard_test.dart`)**: nol `Opacity(` di `app/lib/`, nol `Color(0x` di luar `core/theme/`, nol `showDialog`/`showModalBottomSheet` mentah di layar latihan & TOPIK, lulus skala teks `1,5×` tanpa overflow.

## 3. Hasil Verifikasi Nyata (O5)
- `python -m pytest source_assets/tests/ -v`: **14/14 lulus** (`2,64s`).
- `cd backend; gofmt -l .; go vet ./...; go test ./...`: **semua paket lulus** (catatan: `golangci-lint` belum terpasang & `-race` butuh `CGO_ENABLED=1`).
- `cd app; dart format --output=none --set-exit-if-changed .`: **128 file, 0 perubahan**.
- `cd app; flutter analyze`: **0 error, 0 warning** (82 info depresiasi `material.dart` Flutter 3.47+ & `hooks`).
- `cd app; flutter test`: **seluruh suite lulus** (93/94 pada run full sebelumnya + 8/8 pada `stage_f_integration_test.dart` setelah `reduceMotion: true` pada 1 tes Dashboard).

## 4. Belum Diperiksa
- Uji langsung di perangkat Android fisik (`22021211RG`) dan pengukuran cold start / frame jank `--profile` akan dijalankan pada sesi testing perangkat bersama pemilik.
