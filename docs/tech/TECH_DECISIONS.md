# Technical Decisions (Ieum)

Status dokumen: Proposed (menunggu pilihan pengguna di Checkpoint T0). Tidak ada butir berstatus `Approved` sebelum disetujui pengguna.

## 1. Keputusan arsitektur & stack (semua `Proposed`)

| ID | Area | Usulan | Alternatif | Alasan | Risiko | Status |
|---|---|---|---|---|---|---|
| T-01 | State management Flutter | `Riverpod` (`flutter_riverpod`) | `Bloc`, `Provider` | Ringan, mudah diuji tanpa `BuildContext`, cocok untuk offline-first & dependency injection | Perlu disiplin struktur provider agar tidak campur aduk | Proposed |
| T-02 | Navigasi Flutter | `go_router` | `Navigator 2.0` manual, `auto_route` | Deklaratif, mendukung deep link & guard auth tanpa codegen berat | Perubahan versi mayor kadang memengaruhi API redirect | Proposed |
| T-03 | Penyimpanan lokal Flutter | SQLite lewat `drift` | `sqflite` manual, `isar`/`hive` | Query relasional type-safe untuk deck, kartu SRS, dan log review offline | Butuh `build_runner` saat skema lokal berubah | Proposed |
| T-04 | Strategi offline & sinkronisasi | Offline-first untuk review SRS; antrean mutasi lokal lalu sinkron ke `/v1/srs/sync` | Online-only, CRDT penuh | Belajar & review Hangul/kosakata tetap jalan tanpa internet; lebih sederhana dari CRDT | Konflik edit dari 2 perangkat (usulan: *last-write-wins* per log review dengan `client_event_id` idempoten) | Proposed |
| T-05 | Router HTTP Go | `chi` (`go-chi/chi/v5`) | `net/http` standar (Go 1.22+), `gin` | Ringan, idiomatik `net/http`, middleware composable tanpa sihir refleksi | Tambah 1 dependensi eksternal kecil | Proposed |
| T-06 | Akses DB Go | `pgx/v5` + `sqlc` | `GORM`, `database/sql` + string mentah | SQL eksplisit, performa tinggi, type-safe saat kompilasi tanpa ORM berat | Perubahan query wajib regenerate `sqlc` | Proposed |
| T-07 | Migrasi DB | `goose` | `golang-migrate` | Mendukung SQL up/down eksplisit, mudah diuji naik-turun dari DB kosong | Disiplin menulis file `down` untuk setiap migrasi | Proposed |
| T-08 | Autentikasi | JWT access token singkat (15 mnt) + refresh token rotasi di DB, password `argon2id` | Session cookie, single-user tanpa login | Siap multi-pengguna & sinkronisasi antarperangkat sejak awal | Kompleksitas rotasi refresh token & logout | Proposed |
| T-09 | Algoritme SRS | `SM-2` di balik antarmuka penjadwal (`Scheduler`) | `FSRS` langsung | Sederhana, deterministik, mudah diuji unit; antarmuka memungkinkan upgrade ke FSRS nanti | Penjadwalan SM-2 kurang adaptif dibanding FSRS untuk jangka panjang | Proposed |
| T-10 | Tutor AI | Antarmuka `TutorProvider` + streaming SSE (`/v1/tutor/stream`), diuji dengan `FakeProvider` | WebSocket, polling | SSE satu arah lebih ringan daripada WebSocket untuk token teks streaming | Harus menangani reconnect/timeout klien di Flutter | Proposed |
| T-11 | Avatar di MVP | Pilih 3 preset (`preset_01`–`03`) + warna palet; simpan JSONB di profil | Rakit per layer (rambut/baju/aksesori terpisah) | Aset fase sebelumnya hanya menyediakan komposit utuh; per layer butuh permintaan aset baru di `ASSET_REQUESTS.md` | Kustomisasi granular tertunda ke pasca-MVP | Proposed |
| T-12 | Kontrak API | OpenAPI di `docs/tech/API_SPEC.md`, prefix `/v1`, satu sumber kebenaran di `ieum-backend` | GraphQL, gRPC | Sederhana, mudah diuji dengan `httptest` dan klien HTTP Dart | Perlu sinkronisasi manual model Dart saat kontrak berubah | Proposed |
| T-13 | Pengujian DB | PostgreSQL asli di Docker (`docker compose` / `testcontainers-go`) | Mock repository, SQLite di tes | Menangkap bug query SQL, indeks, dan migrasi Postgres asli | Tes repository butuh Docker berjalan | Proposed |
| T-14 | Struktur repositori | Dua repo: `ieum` (Flutter + aset + docs) dan `ieum-backend` (Go + Postgres + Docker) | Monorepo satu remote | Mematuhi dua remote kosong yang sudah disiapkan (`ieum.git` dan `ieum-backend.git`) dan isolasi CI Go vs Flutter | Fitur lintas repo perlu nama branch sama & PR saling menaut | Proposed |

## 2. Usulan batas MVP (`D-011`, `Proposed`)

Mengacu pada `docs/PRODUCT_BRIEF.md`:

- **Masuk MVP (v1):**
  1. Akun & profil (register, login, refresh token, target TOPIK) + pilih avatar preset (`preset_01`–`03`).
  2. Modul Hangul (konsonan, vokal, suku kata dasar) + latihan pengenalan.
  3. Kosakata & **SRS offline-first** (`drift` lokal + sinkronisasi backend, SM-2).
  4. Jalur belajar terstruktur (berdasarkan urutan level kurikulum, konten berlisensi jelas / buatan sendiri) + latihan kuis dasar.
  5. Simulasi TOPIK ringan (timer + reading/listening/writing dasar sesuai konten berlisensi yang tersedia).
  6. Tutor AI streaming SSE (di balik antarmuka, diuji dengan fake provider; penyedia nyata dikonfigurasi via `.env`).
  7. Statistik belajar dasar (streak, jumlah review, progres target TOPIK dari data nyata).
- **Ditunda ke pasca-MVP:**
  1. Editor avatar rakit per layer (rambut, pakaian, aksesori terpisah — menunggu aset per layer).
  2. Gamifikasi kompleks (leaderboard, achievement berlapis).
  3. Audio pelafalan berhak cipta / TTS berbayar jika belum ada sumber lisensi terbuka.

## 3. Sumber konten terbuka yang diajukan (detail di `CONTENT_POLICY.md`)

1. **NIKL Korean Learners' Dictionary (`krdict.korean.go.kr`)** — materi teks berlisensi **CC BY-SA 2.0 KR** (wajib atribusi & ShareAlike; multimedia dikecualikan).
2. **Kengdic (`github.com/garfieldnate/kengdic`)** — dataset kamus Korea–Inggris berlisensi ganda **MPL 2.0 / LGPL-2.0+**.
3. **Konten buatan pengguna sendiri** (dek pribadi / impor CSV lokal) — bebas hak cipta pihak ketiga.
