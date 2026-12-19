# Audit Tahap O0 — Ieum Overhaul

Tanggal: **19 Desember 2026**  
Commit `main` yang diaudit: `ieum` (`4d54fd7`), `ieum-backend` (`f906e17`)

---

## 1. Verifikasi Repositori & Suite Pengujian

| Pemeriksaan | Repo | Hasil Nyata |
|---|---|---|
| `gofmt -l .` | `ieum-backend` | Kosong (0 file tidak terformat) |
| `go vet ./...` | `ieum-backend` | Lulus (exit 0) |
| `golangci-lint run` | `ieum-backend` | **Belum terpasang** di mesin host (`golangci-lint: not installed`) |
| `go test -race ./...` | `ieum-backend` | **Gagal jalan** karena `-race` membutuhkan CGO (`CGO_ENABLED=1`) di Windows |
| `go test ./...` | `ieum-backend` | **Lulus** semua paket ber-test (`auth`, `bookimport`, `domain`, `httpapi`, `migrate`, `repository`, `tutor`) |
| `python -m pytest source_assets/tests/ -v` | `ieum` | 14/14 lulus (diverifikasi di `4d54fd7`) |
| `dart format --output=none --set-exit-if-changed .` | `ieum` | **Lulus** (`122` file, `0` perubahan) |
| `flutter analyze` | `ieum` | **Lulus** (`0` error, `0` warning; info depresiasi `material.dart` Flutter 3.47+) |
| `flutter test` | `ieum` | **Lulus** (`88/88` tes lulus dalam `72s`) |

---

## 2. Peta Alur & Baseline Ketukan (5 Aksi Inti)

Rute GoRouter (`app/lib/routing/app_router.dart`): `/` (Onboarding), `/home`, `/profile`, `/hangul`, `/hangul/reinforcement`, `/grammar`, `/flashcards`, `/topik`, `/tutor`, `/stats`, `/settings`, `/social/feeds`, `/room`, `/library`, `/library/:slug`, ditambah rute debug `/debug/gallery`, `/debug/gallery/detail`, `/debug/avatar`.

| Aksi Inti | Jalur dari Launch (sudah masuk / Mode Offline) | Ketukan |
|---|---|---|
| 1. Lanjut belajar | `/home` → tombol *Lanjut Belajar* → `/flashcards` | **1 ketukan** |
| 2. Buka Flashcard | `/home` → tab *Belajar* di Bottom Nav → `/flashcards` | **1 ketukan** |
| 3. Mulai latihan TOPIK | `/home` → tab *TOPIK* → *Mulai latihan* → *Mulai* | **3 ketukan** |
| 4. Buka Tutor | `/home` → tab *Tutor* → `/tutor` | **1 ketukan** |
| 5. Buka Buku | `/home` → kartu *Pustaka Buku* → `/library` → pilih buku → `/library/:slug` | **2 ketukan** |

*(Dari peluncuran pertama/cold launch di Onboarding, ditambah 1 ketukan "Lanjut Mode Offline" atau alur login).*

---

## 3. Inventaris Komponen, Literal & Gerak (`app/lib/`, 93 file Dart)

Hasil pemindaian langsung pada `app/lib/`:

| Pola yang Dipindai | Jumlah Kemunculan | Catatan |
|---|---|---|
| `Duration(` | **39** | Tersebar di widget/controller/layar |
| `Curves.` | **10** | Belum terpusat di satu berkas kurva token |
| `Color(0x` | **20** | Mayoritas di `core/theme/generated_tokens.dart` & `ieum_tokens.dart`, perlu guard nol literal |
| `showDialog` | **2** | Belum seluruhnya lewat satu komponen dialog bersama |
| `showModalBottomSheet` | **3** | Belum seluruhnya lewat satu komponen sheet bersama |
| `Navigator.push` | **0** | Semua navigasi halaman memakai GoRouter |
| `AnimatedContainer` | **1** | Di `IeumBottomNav` |
| `Opacity(` | **2** | Perlu diganti `FadeTransition` / `AnimatedOpacity` saat O4 |

### Inventaris Gerak & Kepatuhan Pengaturan Sistem
- Pembungkus `MotionScope` sudah ada (`app/lib/core/motion/motion_scope.dart`) dan dipakai oleh `practice_feedback_popup.dart`, `flashcard_screen.dart` (`_shakeController`), dan `topik_screen.dart`.
- `IeumBottomNav` memeriksa `MediaQuery.maybeDisableAnimationsOf(context)`, namun durasi di tempat lain (`Duration(` 39 kemunculan) belum seluruhnya terikat ke `IeumMotionTokens` dan `MotionScope`.

---

## 4. Audit Keadaan UI (Muat / Kosong / Galat / Offline)

- **Sudah lengkap 4 keadaan:** `ContentLibraryScreen` (`/library`) menangani memuat, kosong, galat (termasuk 403 & server mati), dan offline.
- **Perlu diseragamkan di O2–O3:** `DashboardScreen`, `LessonPracticeScreen`, `TopikPracticeScreen`, `TutorScreen`, dan `ProfileScreen` belum memakai komponen kerangka/keadaan kosong-galat-muat bersama yang seragam.

---

## 5. Audit Label Metrik & Soal Buatan (`TopikReadinessEvaluator` & KIIP)

1. **`TopikReadinessEvaluator`:** menampilkan rentang estimasi jika percobaan `< 3` dan bobot lebih besar untuk percobaan terbaru. Namun karena buku sumber (`1500-intermediate`, `kiip_korean_culture_mid1/2`) bukan kumpulan soal ujian TOPIK resmi, label *"Kesiapan TOPIK"* di layar TOPIK & Statistik perlu ditegaskan atau diganti menjadi *"Penguasaan Materi (Estimasi)"* agar tidak disalahartikan sebagai prediksi nilai TOPIK resmi (menunggu keputusan pemilik di Checkpoint O0).
2. **Soal Pilihan Ganda Pola Tata Bahasa KIIP (`TopikContentAdapter._buildGrammarPatternQuestions`):** kunci jawaban deterministik berdasarkan konstruksi (`pattern` asli berpasangan dengan contoh kalimat dari item yang sama, bukan tebakan AI). Namun belum seluruh kartu soal menampilkan badge eksplisit *"Latihan Buku (Bukan Soal Ujian Resmi)"*.

---

## 6. Baseline Ukuran APK & Performa

- `app/build/app/outputs/flutter-apk/app-release.apk` terukur saat ini: **64.899.778 byte (~61,89 MiB)** vs baseline `docs/BASELINE.md` (**64.322.814 byte / 61,34 MiB**, selisih **+0,55 MiB**, masih di bawah batas anggaran +1 MiB).
- **Belum diukur di O0:** cold start & frame jank mode `--profile` pada perangkat fisik (`22021211RG`, Android 14) ditunda untuk diukur sesuai prosedur `ieum-device-test` setelah perbaikan awal disetujui.
