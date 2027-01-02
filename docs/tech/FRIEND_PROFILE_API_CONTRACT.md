# Kontrak API: Detail Profil Teman (`/v1/social/friends/{username}`)

Status dokumen: `Approved` (disetujui pengguna; mencakup optimasi data & cache ringan agar aplikasi tetap hemat memori dan penyimpanan).

## 1. Header & Status

- **Baseline repositori:** `ieum` `main` (`ed7aca9`), `ieum-backend` `main` (`44089c7`).
- **Rujukan desain & skema:**
  - `docs/tech/TECH_DECISIONS.md` (`T-12` Kontrak API, `T-14` dua repositori)
  - `ieum-backend/docs/API_SPEC.md` (tetap menjadi sumber kebenaran kontrak backend sesuai `T-12` dan akan disinkronkan setelah dokumen ini disetujui pengguna)
  - `ieum-backend/migrations/00001_init_users_profiles.sql` (`users`, `profiles`)
  - `ieum-backend/migrations/00002_profile_stats_language_social.sql` (`profile_stats`, `friendships`, `feed_posts`)
  - `ieum-backend/migrations/00007_tutor_sandbox_and_social.sql` (`profiles.username`, `idx_profiles_username`)
- **Pemetaan kriteria penerimaan Tugas 10:**
  1. **Username, target, streak, EXP, statistik:** respons memuat `username`, `display_name`, `target_topik_level`, `avatar_config`, `friends_since`, dan objek `stats` (`level`, `exp`, `streak_days`, `longest_streak_days`, `total_cards`, `mastered_cards`, `topik_attempts`, `avg_topik_score`, `readiness_percent`).
  2. **Hanya teman diterima:** endpoint hanya mengembalikan `200 OK` bila terdapat baris `friendships` berstatus `accepted` antara pengguna pemanggil dan target; relasi `pending`, `blocked`, orang asing, diri sendiri, atau username tak dikenal ditolak.
  3. **Tanpa email:** respons maupun kueri SQL tidak pernah menyentuh tabel `users` dan tidak pernah mengembalikan `email` atau kredensial/PII sensitif lainnya.

## 2. Kontrak Endpoint & Request

- **Rute:** `GET /v1/social/friends/{username}` (di dalam grup `RequireAuth` Bearer JWT pada `internal/httpapi/router.go`).
- **Parameter path `{username}`:**
  - Dinormalisasi dengan trim spasi, menghapus maksimal satu awalan `@`, lalu lowercase.
  - Divalidasi ketat dengan regex `^[a-z0-9_]{1,64}$`. Format kosong atau tidak sesuai pola mengembalikan `400 Bad Request` (`{"error":"invalid username"}`).
- **Header:**
  - Permintaan: `Authorization: Bearer <access_token>`, `Accept-Encoding: gzip`, serta opsional `If-None-Match` (untuk hemat bandwidth via `304 Not Modified`).
  - Respons: `Content-Type: application/json; charset=utf-8`, `ETag`, `Cache-Control: private, no-cache`, `Vary: Accept-Encoding, Authorization`, serta `Content-Encoding: gzip` bila didukung klien. Evaluasi `If-None-Match` selalu dilakukan **setelah** pemeriksaan `401`, `429`, `400`, dan `403`.
- **Batas laju (rate limit):** `60` permintaan/menit per `user_id` (memakai pola token bucket seperti `/v1/content/*`), mengembalikan `429 Too Many Requests` + header `Retry-After: 1` jika terlampaui untuk mencegah scraping/probing.

## 3. Skema Respons (`200 OK`) & Batas Privasi (`Tanpa Email`)

```json
{
  "username": "minji_kr",
  "display_name": "Minji Kim",
  "target_topik_level": 3,
  "avatar_config": {
    "base": "default",
    "preset": "preset_01",
    "palette": {
      "background": "#26346E",
      "accent": "#F7D46E"
    }
  },
  "friends_since": "2027-01-01T12:00:00Z",
  "stats": {
    "level": 4,
    "exp": 1250,
    "streak_days": 9,
    "longest_streak_days": 14,
    "total_cards": 120,
    "mastered_cards": 84,
    "topik_attempts": 5,
    "avg_topik_score": 78,
    "readiness_percent": 74
  }
}
```

### Pemetaan field ke tabel PostgreSQL yang sudah ada

| Field JSON | Sumber Tabel / Perhitungan |
|---|---|
| `username`, `display_name`, `target_topik_level`, `avatar_config` | `profiles` |
| `friends_since` | `friendships.updated_at` (saat `status = 'accepted'`) |
| `stats.level`, `stats.exp`, `stats.streak_days`, `stats.longest_streak_days` | `profile_stats` |
| `stats.total_cards`, `stats.mastered_cards` | Agregasi `srs_cards` (`repetitions >= 2`) |
| `stats.topik_attempts`, `stats.avg_topik_score` | Agregasi `topik_attempts` |
| `stats.readiness_percent` | `domain.ComputeReadinessPercent(mastered_cards, total_cards, avg_topik_score)` |

### Data yang DILARANG keras muncul pada respons maupun kueri

- `email` — kueri SQL **tidak pernah** melakukan `JOIN users`.
- `password_hash`, `auth_identities` / `provider_subject`, `refresh_tokens`.
- `user_id` — tidak diperlukan di layar detail teman; `username` adalah pengenal sosial yang dipakai UI.
- Buku `private` Pustaka, riwayat chat Tutor, pengaturan sandbox, serta daftar teman milik teman tersebut.

## 4. Aturan Otorisasi & Anti-Enumerasi (`Hanya Teman Diterima`)

Urutan evaluasi keamanan ketat:

1. `401 Unauthorized` — JWT tidak ada, tidak valid, atau kedaluwarsa.
2. `429 Too Many Requests` — melebihi rate limit per `user_id` (`Retry-After: 1`).
3. `400 Bad Request` — format `{username}` tidak sesuai `^[a-z0-9_]{1,64}$`.
4. `403 Forbidden` — `{"error":"forbidden: accepted friendship required"}` bila tidak ditemukan relasi `friendships.status = 'accepted'` dua arah (`requester_id = viewer` atau `addressee_id = viewer`).
5. `200 OK` — mengembalikan detail profil + statistik teman.

### Matriks keputusan otorisasi

| Kondisi Relasi | Status HTTP | Alasan |
|---|---|---|
| Teman diterima (`status = 'accepted'`, requester atau addressee) | `200 OK` | Pertemanan sah dan aktif |
| Permintaan masuk (`status = 'pending'`, target -> viewer) | `403 Forbidden` | Belum diterima |
| Permintaan keluar (`status = 'pending'`, viewer -> target) | `403 Forbidden` | Belum diterima |
| Diblokir (`status = 'blocked'`) | `403 Forbidden` | Diblokir |
| Orang asing tanpa baris `friendships` | `403 Forbidden` | Bukan teman |
| Diri sendiri atau username tidak ditemukan | `403 Forbidden` | Mencegah enumerasi username |

- **Catatan trade-off (`unified 403` vs `404` + `403`):** kontrak ini mengusulkan `403 Forbidden` seragam agar pemanggil tidak dapat membedakan antara username yang tidak ada dan akun nyata yang belum menjadi teman (anti-enumerasi). Alternatif membedakan `404` untuk username tidak ada dicatat di Bagian 9 untuk diputuskan pengguna.

## 5. Rancangan Kueri SQL & Performa (Tanpa Migrasi Baru)

Tidak diperlukan migrasi database baru karena tabel `friendships`, `profiles`, `profile_stats`, `srs_cards`, `topik_attempts`, serta indeks `idx_profiles_username`, `idx_friendships_addressee_status`, dan `idx_friendships_requester_status` sudah tersedia.

1. **Kueri 1 — Otorisasi + Profil + `profile_stats` (tanpa `JOIN users`):**

```sql
SELECT p.user_id,
       COALESCE(p.username, '') AS username,
       p.display_name,
       p.target_topik_level,
       p.avatar_config,
       ps.level,
       ps.exp,
       ps.streak_days,
       ps.longest_streak_days,
       f.updated_at AS friends_since
FROM friendships f
JOIN profiles p
  ON p.user_id = CASE WHEN f.requester_id = $1 THEN f.addressee_id ELSE f.requester_id END
JOIN profile_stats ps ON ps.user_id = p.user_id
WHERE (f.requester_id = $1 OR f.addressee_id = $1)
  AND f.status = 'accepted'
  AND LOWER(p.username) = $2
LIMIT 1
```

- Jika `pgx.ErrNoRows`, kembalikan `repository.ErrFriendAccessDenied` → HTTP `403 Forbidden` tanpa menjalankan kueri statistik berikutnya.

2. **Kueri 2 & 3 (hanya setelah lulus otorisasi):**
   - Agregasi `srs_cards` (`total_cards`, `mastered_cards` dengan `repetitions >= 2`) untuk `p.user_id`.
   - Agregasi `topik_attempts` (`topik_attempts`, `avg_topik_score`) untuk `p.user_id`, lalu hitung `readiness_percent` memakai `domain.ComputeReadinessPercent`.
- **Catatan status SRS v0.4.1 (`TECH_DECISIONS.md` §4):** bila teman belum pernah melakukan sinkronisasi `/v1/srs/sync` atau mengirim hasil simulasi TOPIK ke backend, nilai `total_cards`, `mastered_cards`, dan `topik_attempts` di server bernilai `0` (data nyata DB, **tanpa data palsu**).

## 6. Ringkasan Integrasi Klien Flutter & Perilaku Offline

- **Titik masuk UI (`SocialFeedsScreen`):**
  - Mengetuk kartu teman yang sudah berstatus `accepted` pada tab **Teman** atau baris teman pada tab **Papan Mingguan** membuka layar detail profil teman (`FriendProfileScreen`, rute `/social/friends/:username`).
  - Kartu permintaan `pending` (masuk/keluar) dan baris akun sendiri tidak membuka layar detail teman maupun memanggil endpoint detail.
- **Konten `FriendProfileScreen`:**
  - Avatar Voxel (`avatar_config`), `display_name`, `@username`, lencana target `TOPIK <target_topik_level>`, dan tanggal berteman (`friends_since`).
  - Ringkasan progres: Level, EXP, Streak saat ini, Streak terpanjang.
  - Statistik belajar: Total Kartu, Kartu Dikuasai, Percobaan TOPIK, Rata-rata Skor TOPIK, Kesiapan TOPIK (%).
  - **Tanpa kolom email sama sekali.**
- **Penanganan offline & error (tanpa data palsu):**
  - Saat offline (`auth.isOfflineMode` atau tanpa token): tampilkan info ringkas yang sudah ada di `SocialFriend` (`username`, `displayName`, `level`, `streakDays`) beserta catatan bahwa EXP dan statistik lengkap membutuhkan koneksi online (**dilarang** mengarang angka EXP/statistik palsu).
  - Saat `403`: tampilkan pesan ramah 3 bahasa (`id`/`en`/`ko`) bahwa detail profil hanya tersedia untuk teman yang sudah diterima, lalu segarkan daftar teman.
  - Saat `429`: tampilkan pesan batas sementara ramah.
- **Optimasi data & cache ringan:**
  - Klien mengambil detail profil teman **hanya saat dibuka (on-demand)** tanpa prefetch daftar teman.
  - Detail profil teman **tidak pernah disimpan ke penyimpanan disk (`SharedPreferences`)**; hanya disimpan di cache memori sementara maksimal `10` entri (LRU) dengan TTL `60` detik, otomatis dibersihkan saat ganti akun, logout, atau `403`, serta memakai ulang `ETag` (`If-None-Match` → `304 Not Modified`) agar transfer data minimal.
  - Cache daftar teman & feed pada `SharedPreferences` dibatasi maksimal `50` teman dan `30` postingan agar tidak membengkak.
  - Gambar avatar teman didekode sesuai ukuran tampil (`cacheWidth`/`cacheHeight`) agar hemat RAM.

## 7. Rencana Berkas & Matriks Pengujian Lintas Repo (Pasca-Persetujuan)

### `ieum-backend` (branch `feat/friend-profile-detail`)

- **Berkas target:** `docs/API_SPEC.md`, `internal/repository/social_repo.go`, `internal/httpapi/social_handler.go`, `internal/httpapi/router.go`, `internal/httpapi/friend_profile_test.go`, serta tes repository Postgres (`go test -race ./...`).
- **Kasus uji wajib:**
  - `200 OK` untuk teman `accepted` (kedua arah requester dan addressee) mengembalikan username, target TOPIK, streak, EXP, dan statistik; **memastikan JSON respons tidak mengandung `"email"` maupun string email teman**.
  - `403 Forbidden` untuk `pending` incoming, `pending` outgoing, `blocked`, orang asing, diri sendiri, dan username tidak ada.
  - `401 Unauthorized` tanpa JWT, `400 Bad Request` untuk format username tidak valid, dan `429 Too Many Requests` saat rate limit terlampaui.

### `ieum` (branch `feat/friend-profile-detail`)

- **Berkas target:** `app/lib/core/network/ieum_api_client.dart`, `app/lib/features/social/friend_profile_models.dart`, `app/lib/features/social/friend_profile_screen.dart`, `app/lib/features/social/social_feeds_screen.dart`, `app/lib/routing/app_router.dart`, `app/lib/core/l10n/ieum_l10n.dart`, dan `app/test/friend_profile_detail_test.dart`.
- **Kasus uji wajib:**
  - Parsing DTO tidak memuat field email.
  - Ketuk teman `accepted` membuka layar detail dengan username, target TOPIK, streak, EXP, dan statistik; permintaan `pending` tidak membuka layar detail.
  - Error `403` dan mode offline tampil ramah tanpa data palsu; tata letak aman pada lebar 360px dan skala teks 1.5x.

## 8. Kompatibilitas Mundur

Menambah satu rute baru `GET /v1/social/friends/{username}` tanpa mengubah struktur atau perilaku `GET /v1/social/friends`, `POST /v1/social/friends`, `POST /v1/social/friends/respond`, maupun `GET /v1/social/feeds`.

## 9. Keputusan Disetujui Pengguna

Keputusan berikut telah disetujui pengguna sebagai dasar implementasi di `ieum-backend` dan `ieum`:

1. **Rute & payload:** memakai `GET /v1/social/friends/{username}` yang mengembalikan `username`, `display_name`, `target_topik_level`, `avatar_config`, `friends_since`, dan `stats` (`level`, `exp`, `streak_days`, `longest_streak_days`, `total_cards`, `mastered_cards`, `topik_attempts`, `avg_topik_score`, `readiness_percent`) tanpa `email` dan tanpa `user_id`.
2. **Kode status anti-enumerasi:** memakai `403 Forbidden` seragam (`forbidden: accepted friendship required`) untuk semua kondisi selain teman `accepted` (termasuk `pending`, `blocked`, orang asing, maupun username tak dikenal agar tidak membocorkan keberadaan akun).
3. **Mode offline & angka 0 nyata:** saat offline layar detail hanya menampilkan info dasar yang sudah ada di perangkat disertai info butuh koneksi (tanpa mengarang EXP/statistik palsu), dan saat online menampilkan angka nyata `0` bila teman belum pernah sinkronisasi SRS/TOPIK ke server.
4. **Optimasi data & cache ringan:** muat on-demand dengan `ETag`/`304` + `gzip`, tanpa menyimpan detail profil teman di disk, cache memori LRU maks. `10` entri / `60` detik, batas cache list sosial (`<= 50` teman, `<= 30` post), serta `cacheWidth`/`cacheHeight` pada aset avatar.
