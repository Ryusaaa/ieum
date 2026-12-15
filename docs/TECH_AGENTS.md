# TECH_AGENTS.md — Aturan Teknis Pembangunan Aplikasi Ieum

Berlaku untuk seluruh pekerjaan kode aplikasi di `app/` (repo `ieum`), `backend/` (repo `ieum-backend`), `scripts/`, `.github/workflows/`, `.githooks/`, dan `docs/tech/`.

## 1. Batas kepemilikan berkas

- **Boleh dibuat/diubah:** `app/`, `backend/`, `docs/tech/`, `docs/TECH_AGENTS.md`, `scripts/`, `.github/workflows/`, `.githooks/`, `docker-compose.yml`, `.env.example`, `.gitignore`, `.gitattributes`.
- **Dilarang diubah:** `assets/`, `source_assets/`, dan dokumen desain fase aset (`DESIGN_DECISIONS.md`, `VOXEL_STYLE_GUIDE.md`, `BRAND_GUIDELINES.md`, `ASSET_*.md`, `AVATAR_SYSTEM.md`).
- **Kebutuhan aset baru/perubahan:** catat di `docs/tech/ASSET_REQUESTS.md` (ID aset, ukuran, layar pemakai) dan laporkan ke pengguna.

## 2. Standar kode (Flutter & Go)

- **Tanpa komentar dan tanpa docstring.** Kode harus jelas lewat penamaan. Alasan arsitektur ditulis di `docs/tech/`.
- **Modular:** satu tanggung jawab per berkas dan fungsi (sekitar 30 baris atau kurang). Pisahkan lapisan `handler` → `service` → `repository` → `domain` di Go, serta lapisan UI/widget → state/controller → repository/domain di Flutter.
- **Tanpa angka dan string ajaib:** warna, font, dan ukuran di Flutter dihasilkan dari `assets/design_tokens.json` oleh skrip pembangkit tema; konfigurasi runtime dibaca dari environment (`.env.example`).
- **Penamaan jelas:** hindari `utils`, `helpers`, `manager`, `common`, `data`, serta akhiran `enhanced` atau `final2`.
- **Tanpa AI slop:** tidak ada emoji di kode/log, tidak ada `try/catch` atau `recover` lebar, tidak ada parameter tak terpakai, kode mati, atau abstraksi spekulatif.
- **Tanpa data palsu di UI:** data contoh hanya lewat seed berlabel yang terpisah dari migrasi.

## 3. Aturan Git & Tes

Ikuti `docs/GIT_AND_TESTING_RULES.md` sepenuhnya:
- Branch dari `main` (`feat/`, `fix/`, `refactor/`, `test/`, `docs/`, `chore/`), Conventional Commits berbahasa Inggris, tidak ada `--no-verify`, tidak ada force push, tidak ada `.env` atau rahasia di commit.
- Setiap fitur punya unit test (Go: `go test -race ./...` dengan PostgreSQL asli di Docker untuk repository; Flutter: `flutter test`).
- Jalankan `scripts/check.ps1` sebelum push.
