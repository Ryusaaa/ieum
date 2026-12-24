# Panduan Deploy Backend Ieum Live (Gratis)

Panduan ini menjelaskan cara men-deploy `ieum-backend` ke cloud **100% gratis** agar APK yang diinstal di perangkat mana saja dapat terhubung ke **Auth, Profile, Sync SRS, Pustaka Buku, AI Tutor (Agnes AI), dan Social WebSocket (`/v1/social/ws`)**.

## Arsitektur Gratis yang Direkomendasikan

1. **Database PostgreSQL:** **Neon Postgres** (Free Plan — tanpa batas kedaluwarsa 30 hari, 1 GB storage, auto-sleep 5 menit saat idle).
2. **Backend Go + Docker + WebSocket:** **Koyeb** (Free Web Service — 512 MB RAM, Docker langsung dari GitHub, mendukung WebSocket `wss://`, tidur setelah 1 jam tanpa trafik).
   - *Alternatif:* **Render** (Free Web Service — 512 MB RAM, tidur setelah 15 menit tanpa trafik).

---

## Langkah 1 — Siapkan Database di Neon Postgres

1. Daftar / masuk ke [neon.tech](https://neon.tech) lalu buat project baru (misal `ieum-prod`, pilih region terdekat seperti Singapore jika tersedia).
2. Di dashboard project, salin **Connection String** (format `postgresql://user:pass@ep-xxxx.aws.neon.tech/neondb?sslmode=require`).
3. Simpan URL tersebut untuk diisi sebagai `DATABASE_URL`.

---

## Langkah 2 — Push Repo `backend/` ke GitHub

Pastikan perubahan terbaru `backend/` (termasuk `Dockerfile` dengan `ca-certificates`, `PORT` fallback, dan `/v1/social/ws`) sudah di-push ke repository GitHub `ieum-backend`.

---

## Langkah 3 — Deploy Backend di Koyeb (Gratis)

1. Daftar / masuk ke [koyeb.com](https://www.koyeb.com) menggunakan akun GitHub.
2. Klik **Create Service** → **Web Service** → pilih **GitHub** dan pilih repo `ieum-backend`.
3. Pada bagian **Builder**, pilih **Dockerfile** (`Dockerfile` berada di root `backend/`).
4. Pilih instance **Free** (`0.1 vCPU`, `512 MB RAM`).
5. Tambahkan **Environment Variables** berikut di Koyeb:
   - `APP_ENV` = `production`
   - `DATABASE_URL` = `<connection string dari Neon>`
   - `JWT_ACCESS_SECRET` = `<string acak panjang minimal 32 karakter>`
   - `JWT_REFRESH_SECRET` = `<string acak panjang berbeda minimal 32 karakter>`
   - `AI_PROVIDER` = `agnes`
   - `AI_BASE_URL` = `https://apihub.agnes-ai.com/v1`
   - `AI_MODEL` = `agnes-3.0-flash`
   - `AI_API_KEY` = `<API key Agnes AI Anda>`
   - `CONTENT_RATE_LIMIT_PER_MIN` = `60`
6. Pada bagian **Health Check**, atur path ke `/v1/health` pada port `8080`.
7. Klik **Deploy** dan tunggu proses build Docker selesai. Anda akan mendapatkan domain HTTPS publik, misalnya:
   `https://ieum-api-xxxx.koyeb.app`

> **Alternatif Render:** Jika memakai Render, buat **New Web Service** → hubungkan repo `ieum-backend` → Runtime **Docker** → Plan **Free** → isi Environment Variables yang sama → Health Check Path `/v1/health`.

---

## Langkah 4 — Verifikasi Endpoint Live & WebSocket

1. Cek health endpoint di browser atau terminal:
   ```powershell
   Invoke-WebRequest -Uri "https://<domain-koyeb-anda>/v1/health" -UseBasicParsing
   ```
   Pastikan status `200` dan body `{"status":"ok","database":"connected"}`.
2. Migrasi tabel (`00001`–`00008`) berjalan **otomatis** saat `ieum-api` pertama kali menyala.
3. WebSocket sosial otomatis aktif di `wss://<domain-koyeb-anda>/v1/social/ws`.

---

## Langkah 5 — (Opsional) Impor & Terjemahkan Buku ke Database Neon

Jalankan sekali dari laptop dengan `DATABASE_URL` mengarah ke Neon agar Pustaka Buku tersedia untuk semua pengguna APK:

```powershell
cd backend
$env:DATABASE_URL="postgresql://..."
go run ./cmd/import-books --dir ../assets/components-book-reference
$env:AI_API_KEY="<API key Agnes AI>"
go run ./cmd/translate-books --dry-run=false --set-public=true
```

---

## Langkah 6 — Build APK Release untuk Dibagikan

Setelah backend live dan domain HTTPS siap, build APK release dengan `--dart-define=IEUM_API_URL` mengarah ke domain live tersebut:

```powershell
cd app
flutter build apk --release --dart-define=IEUM_API_URL=https://<domain-koyeb-anda>
```

File APK siap dibagikan berada di:
`app/build/app/outputs/flutter-apk/app-release.apk`

Siapa pun yang menginstal APK tersebut tidak perlu terhubung ke laptop maupun Wi-Fi yang sama—semua fitur (Login/Register, AI Tutor, Social WebSocket, Sinkronisasi SRS, Pustaka Buku) langsung terhubung ke server live.

---

## Catatan Penting Free Tier

- **Cold Start:** Karena Koyeb Free tidur setelah 1 jam tanpa trafik (Render 15 menit) dan Neon tidur setelah 5 menit tanpa query, request pertama setelah lama tidak dipakai bisa memakan waktu **3–6 detik** untuk bangun.
- **Reconnect WebSocket:** Klien Flutter (`SocialController`) sudah dilengkapi auto-reconnect tiap 5 detik jika koneksi WebSocket terputus saat server tidur atau jaringan berpindah.
