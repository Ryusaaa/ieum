# Rencana Arsitektur Konten & Penyimpanan Backend–Klien (Tahap C1 & C2)

- **Status dokumen:** `Proposed` *(menunggu persetujuan pengguna sebelum menulis atau mengubah kode di `ieum-backend` maupun `ieum`)*
- **Tanggal penyusunan:** 2026-12-17
- **Cakupan repositori:** `ieum-backend` (Tahap C1) dan `ieum` Flutter (Tahap C2, serta catatan migrasi skor R2)
- **Rujukan dasar:** `docs/_context/IEUM_CONTENT_BACKEND_PROMPT.md`, `docs/_context/IEUM_REDESIGN_PROMPT.md`, `docs/redesign/R0_AUDIT.md`, `docs/BASELINE.md`

---

## 1. Tujuan & Prinsip Arsitektur

1. **APK Tetap Ringan (Nol Konten Buku di Bundel Aplikasi):**
   Seluruh materi latihan hasil olahan buku referensi (`.md`) disimpan secara terpusat di PostgreSQL pada `ieum-backend` dan diunduh secara terpaginasi oleh aplikasi saat dibutuhkan. Tidak ada berkas `.md`, `.pdf`, maupun hasil parsing JSON/SQLite yang pernah masuk ke Git kedua repositori, `app/pubspec.yaml`, image Docker, atau bundel `app-release.apk` (baseline `61,34 MiB` di `docs/BASELINE.md`).
2. **Murni Teks Terstruktur, Nol Gambar & Biner:**
   Sesuai keputusan pengguna (17 Des 2026), backend **hanya** mengimpor, menyimpan, dan melayani data teks latihan (kartu kosakata, soal pilihan, latihan/catatan tata bahasa, teks bacaan). Semua gambar (`data:image/...;base64,...`, `![...](...)`, `<img ...>`) dibuang saat streaming parsing dan tidak pernah disimpan referensinya. Visual aplikasi tetap 100% menggunakan aset voxel 2D/3D milik Ieum.
3. **Kompatibilitas Mundur Penuh dengan Klien `v0.2.3+5`:**
   - Seluruh endpoint lama di bawah `/v1/` (`/v1/health`, `/v1/auth/*`, `/v1/profile`, `/v1/vocab`, `/v1/srs/*`, `/v1/learning-path`, `/v1/topik/attempts`, `/v1/tutor/*`, `/v1/stats/summary`, `/v1/social/*`) tidak diubah kontrak request/response-nya.
   - Seluruh endpoint konten buku ditempatkan di namespace baru `/v1/content/*`.
   - Migrasi database hanya bersifat aditif (menambah tabel baru di `00008` dan kelak menambah kolom opsional ber-`DEFAULT` di `00009`).
4. **Perlindungan Hak Cipta & Kejujuran Validasi:**
   - Karena lisensi tiap buku belum diverifikasi dan endpoint `/v1/auth/register` terbuka, setiap buku hasil impor secara bawaan dikunci `visibility = 'private'` dan hanya dapat diakses oleh UUID akun pemilik pada daftar izin `CONTENT_ALLOWED_USER_IDS`.
   - Parser **dilarang keras menebak kunci jawaban**. Setiap item yang teks Koreanya hilang/rusak, pilihannya tidak lengkap, atau kuncinya tercampur kolom disimpan dengan `status = 'needs_review'` dan **tidak pernah** dikirim ke klien.

---

## 2. Skema Migrasi Database (`ieum-backend`)

### 2.1 Migrasi C1: `migrations/00008_content_books_and_items.sql`

Migrasi ini hanya menambah dua tabel teks terstruktur (`content_books` dan `content_items`) beserta indeks paginasi. Tidak ada kolom `BYTEA`, URL media, atau penyimpanan berkas mentah.

```sql
-- +goose Up
CREATE TABLE IF NOT EXISTS content_books (
    id UUID PRIMARY KEY,
    slug TEXT NOT NULL UNIQUE CHECK (slug ~ '^[a-z0-9_]+$'),
    source_checksum TEXT NOT NULL CHECK (char_length(source_checksum) = 64),
    title TEXT NOT NULL CHECK (btrim(title) <> ''),
    kind TEXT NOT NULL CHECK (kind IN ('kosakata', 'tata_bahasa', 'teks')),
    level TEXT NOT NULL CHECK (level IN ('basic', 'topik1', 'intermediate', 'topik2', 'mixed')),
    visibility TEXT NOT NULL DEFAULT 'private' CHECK (visibility IN ('private', 'public')),
    version INTEGER NOT NULL DEFAULT 1 CHECK (version >= 1),
    item_count INTEGER NOT NULL DEFAULT 0 CHECK (item_count >= 0),
    needs_review_count INTEGER NOT NULL DEFAULT 0 CHECK (needs_review_count >= 0),
    payload_bytes BIGINT NOT NULL DEFAULT 0 CHECK (payload_bytes >= 0),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS content_items (
    id UUID PRIMARY KEY,
    book_id UUID NOT NULL REFERENCES content_books(id) ON DELETE CASCADE,
    chapter TEXT NOT NULL DEFAULT '',
    position INTEGER NOT NULL CHECK (position >= 1),
    type TEXT NOT NULL CHECK (type IN (
        'kartu_kosakata',
        'soal_pilihan',
        'soal_tata_bahasa',
        'teks_bacaan'
    )),
    payload JSONB NOT NULL CHECK (jsonb_typeof(payload) = 'object'),
    content_hash TEXT NOT NULL CHECK (char_length(content_hash) = 64),
    status TEXT NOT NULL CHECK (status IN ('ok', 'needs_review')),
    version INTEGER NOT NULL DEFAULT 1 CHECK (version >= 1),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (book_id, position)
);

CREATE UNIQUE INDEX IF NOT EXISTS idx_content_items_ok_unique_hash
    ON content_items (book_id, content_hash)
    WHERE status = 'ok';

CREATE INDEX IF NOT EXISTS idx_content_items_book_status_position
    ON content_items (book_id, status, position);

CREATE INDEX IF NOT EXISTS idx_content_items_book_status_version_position
    ON content_items (book_id, status, version, position);

-- +goose Down
DROP INDEX IF EXISTS idx_content_items_book_status_version_position;
DROP INDEX IF EXISTS idx_content_items_book_status_position;
DROP INDEX IF EXISTS idx_content_items_ok_unique_hash;
DROP TABLE IF EXISTS content_items;
DROP TABLE IF EXISTS content_books;
```

#### Catatan Desain Skema `00008`
- **`item_count` dan `payload_bytes` pada `content_books`** hanya menghitung baris dengan `status = 'ok'`, sehingga angka ukuran unduhan dan jumlah soal yang ditampilkan di katalog aplikasi akurat 100% dengan data yang benar-benar bisa diunduh klien.
- **`needs_review_count`** disimpan terpisah untuk keperluan audit/laporan impor tanpa membocorkan item rusak ke endpoint API.
- **Indeks `(book_id, status, position)`** melayani unduhan awal terpaginasi berbasis kursor (`WHERE book_id = $1 AND status = 'ok' AND position > $2 ORDER BY position ASC LIMIT $3`) dengan *index range scan* tanpa *OFFSET* lambat.
- **Indeks `(book_id, status, version, position)`** melayani sinkronisasi diferensial (`since_version`) saat sebuah buku diperbarui versinya di kemudian hari.
- **Partial Unique Index `idx_content_items_ok_unique_hash`** menjamin tidak pernah ada duplikat materi yang lolos sebagai `status = 'ok'` dalam satu buku di tingkat basis data, sementara baris `needs_review` tetap dapat mencatat baris bermasalah untuk audit.

#### Kontrak Bentuk `payload JSONB` per `type` (0 Kolom Gambar)

Seluruh string di dalam `payload` wajib ternormalisasi Unicode **NFC** dan diverifikasi bebas pola `data:image/`, `<img`, maupun `![`:

1. **`kartu_kosakata`**:
   ```json
   {
     "hangul": "가계부",
     "meaning_en": "household ledger",
     "meaning_id": "",
     "meaning_ko": "",
     "part_of_speech": "명사",
     "example_ko": "",
     "example_translation": ""
   }
   ```
2. **`soal_pilihan`**:
   ```json
   {
     "prompt_ko": "신랑, 신부에 대한 것으로 맞는 것을 고르세요.",
     "passage_ko": "",
     "options": [
       "두 사람은 1년 전에 처음 만나서 연애를 하게 되었다.",
       "신부는 신랑과 결혼하기 위해 유학 가는 것을 포기했다.",
       "신랑은 신부의 밝은 성격이 마음에 들었다.",
       "두 사람은 결혼식 후에 제주도로 이사할 예정이다."
     ],
     "answer_index": 2,
     "explanation": ""
   }
   ```
3. **`soal_tata_bahasa`**:
   ```json
   {
     "grammar_pattern": "명사 (이)야말로",
     "prompt_ko": "빈칸에 알맞은 말을 완성하세요: 한글___ 가장 과학적인 문자예요.",
     "options": ["이야말로", "야말로", "이나마", "조차"],
     "answer_index": 0,
     "explanation": "받침이 있는 명사 뒤에는 '이야말로'를 쓴다."
   }
   ```
   *(Apabila latihan di buku berbentuk isian kalimat dengan kunci eksak satu frasa yang terverifikasi, `options` boleh kosong `[]` dan menggunakan `"answer_text": "한글이야말로"` secara eksplisit; bila kunci ambigu/tercampur kolom, item masuk `status = 'needs_review'` dengan `"review_reason"`).*
4. **`teks_bacaan`**:
   ```json
   {
     "title_ko": "한국의 결혼 문화",
     "body_ko": "옛날에는 중매를 통해 결혼하는 경우가 많았지만...",
     "glossary": [
       {"hangul": "중매", "meaning": "matchmaking"}
     ]
   }
   ```

---

### 2.2 Rencana Migrasi Tahap R2 Nanti: `migrations/00009_topik_attempts_scoring_version.sql`

Migrasi ini **belum dieksekusi di C1**, melainkan disiapkan untuk tahap **R2** setelah pengguna menyetujui format ujian default (PBT vs iBT) dan penanganan Simulasi:

```sql
-- +goose Up
ALTER TABLE topik_attempts
    ADD COLUMN IF NOT EXISTS scoring_version SMALLINT NOT NULL DEFAULT 1 CHECK (scoring_version >= 1),
    ADD COLUMN IF NOT EXISTS exam_format TEXT NOT NULL DEFAULT 'legacy_v1'
        CHECK (exam_format IN ('legacy_v1', 'pbt_v1', 'ibt_v1', 'book_practice_v1')),
    ADD COLUMN IF NOT EXISTS session_mode TEXT NOT NULL DEFAULT 'practice'
        CHECK (session_mode IN ('practice', 'simulation')),
    ADD COLUMN IF NOT EXISTS estimated_score INTEGER CHECK (estimated_score IS NULL OR estimated_score >= 0);

-- +goose Down
ALTER TABLE IF EXISTS topik_attempts
    DROP COLUMN IF EXISTS estimated_score,
    DROP COLUMN IF EXISTS session_mode,
    DROP COLUMN IF EXISTS exam_format,
    DROP COLUMN IF EXISTS scoring_version;
```

- **Jaminan kompatibilitas mundur:** Klien `v0.2.3+5` yang mengirim `POST /v1/topik/attempts` hanya dengan `{section, topik_level, total_questions, correct_count, duration_seconds}` tetap berfungsi tanpa galat karena seluruh kolom baru memiliki nilai `DEFAULT` (`scoring_version = 1`, `exam_format = 'legacy_v1'`) atau `NULL`-able (`estimated_score`).

---

## 3. Desain CLI Impor Streaming (`cmd/import-books`)

### 3.1 Pemilihan Toolchain & Isolasi Artefak (`.gitignore` & `.dockerignore`)

- **Toolchain:** Ditulis dalam **Go** (`cmd/import-books` + paket modular di `internal/bookimport/`) agar berbagi tipe domain, koneksi `pgxpool`, normalisasi `golang.org/x/text/unicode/norm` (sudah tersedia di `go.mod` `v0.18.0` tanpa perlu menambah dependensi eksternal baru), dan gerbang kualitas (`go test -race ./...`) yang sama dengan backend.
- **Aturan tambahan wajib pada `backend/.gitignore`:**
  ```gitignore
  # Raw books and import / dry-run artifacts (never commit)
  books/
  imports/
  assets/components-book-reference/
  *.book.md
  *.pdf
  *dry-run*.json
  *dry_run*.json
  *import-report*.json
  tmp/
  ```
- **Penambahan `backend/.dockerignore` baru:** Saat ini `backend/` belum memiliki `.dockerignore` sementara `Dockerfile` baris 5 melakukan `COPY . .` ke stage builder. File `.dockerignore` wajib ditambahkan dengan daftar pola yang sama agar berkas buku lokal tidak pernah ikut terkirim ke Docker build daemon.
- **Eksekusi lokal murni:** `cmd/import-books` hanya dijalankan secara lokal oleh pengguna dari mesin pengembangan ke `DATABASE_URL` target; tidak ada endpoint upload HTTP, tidak ada langkah CI yang membaca buku, dan binary `import-books` tidak disalin ke runtime stage `Dockerfile`.

### 3.2 Pembacaan Streaming Hemat Memori & Pembuangan Gambar

Audit R0 membuktikan berkas `.md` mencapai **46,76 MiB** (`30-days-intermediate-vocabulary.md`) dengan satu baris `data:image/jpeg;base64,...` tunggal mencapai **357.924 byte+** (melampaui batas bawaan `bufio.Scanner` Go sebesar `64 KiB` yang akan memicu `bufio.ErrTooLong`).

Untuk mencegah `ErrTooLong` sekaligus menghindari alokasi heap puluhan megabyte:
1. Pembaca menggunakan **`bufio.Reader`** (`64 KiB` chunk buffer) yang membaca potongan baris secara streaming (`ReadSlice('\n')`) dalam UTF-8.
2. Saat mendeteksi awalan `data:image/` atau `![](data:image/` pada chunk berjalan, state machine *image stripper* langsung membuang byte base64 berikutnya di tempat (tanpa menampung seluruh 350 KB+ ke `strings.Builder` baris teks) sampai penutup `)` atau akhir baris tercapai, sambil mengakumulasi `stripped_image_count` dan `stripped_image_bytes`.
3. Untuk baris teks biasa, pembersih menghapus seluruh pola gambar tersisa:
   - Sintaks gambar Markdown: `![...](...)`
   - Tag HTML: `<img ...>` dan `<image ...>`
   - Data URI inline: `data:image/[a-zA-Z0-9.+-]+;base64,[A-Za-z0-9+/=\s]+`
4. Penghitung byte mencatat secara presisi per berkas:
   - `raw_bytes`: ukuran asli berkas `.md` yang dibaca
   - `stripped_image_count`: jumlah kemunculan gambar/data URI yang dibuang
   - `stripped_image_bytes`: total byte gambar yang dibuang
   - `clean_text_bytes`: ukuran teks bersih UTF-8 setelah pembuangan gambar

### 3.3 Pemetaan Manifest Lokal & Strategi Parser per Berkas Hasil Audit R0

Nama berkas asli di `assets/components-book-reference/` tidak diubah (termasuk spasi, Hangul, dan typo `무화`). CLI menerima path folder sumber lokal dan memetakannya ke 6 `slug` ASCII kanonik dengan strategi parser spesifik berikut:

| `slug` (ASCII) | Berkas Asli (Lokal) | `kind` / `level` | Strategi Parser & Perilaku Validasi berdasarkan Temuan R0 |
|---|---|---|---|
| `vocab_1500_intermediate` | `1500-intermediate.md` (43,0 KiB) | `kosakata` / `intermediate` | Melacak header kelas kata (`# 명 사`, `# 동 사`, `# 형 용 사`, `# 부 사` → dinormalisasi tanpa spasi internal menjadi `명사`, `동사`, `형용사`, `부사`), membuang 1 gambar (~10 KiB) dan nomor urut awal baris (`1 `), lalu memindai token berurutan `<segmen Hangul> <segmen arti Inggris>` pada tiap baris untuk menghasilkan satu `kartu_kosakata` per pasangan kata. |
| `vocab_30days_intermediate` | `30-days-intermediate-vocabulary.md` (46,76 MiB) | `kosakata` / `intermediate` | 100% terdiri dari 181 baris scan `data:image/jpeg;base64,...`. Stream stripper membuang 181 gambar (~46,76 MiB), menyisakan `0` byte teks bermakna dan **`0` item `ok`**. Dry-run melaporkannya secara eksplisit sebagai berkas scan gambar tanpa lapisan teks (tidak di-upsert ke `content_books` kecuali diminta, atau tercatat `item_count = 0`). |
| `vocab_soksok_topik1_40days` | `쏙쏙 한국어 초급 TOPIK I Vocabulary 40 Days.md` (4,94 MiB) | `kosakata` / `topik1` | 100% terdiri dari 326 baris scan `data:image/{jpeg,png};base64,...`. Stream stripper membuang 326 gambar (~4,94 MiB), menyisakan `0` byte teks dan **`0` item `ok`**. |
| `grammar_andrew_byon_basic` | `basic-korean-grammar-and-workbook-by-andrew-byon.md` (392,4 KiB) | `tata_bahasa` / `basic` | Membuang 1 gambar (~80 KiB), mengurai 25 unit tata bahasa & `# KEY TO EXERCISES`. Karena audit R0 menemukan **0 karakter Hangul** di seluruh berkas (glip Korea hilang/berubah menjadi `G G` saat konversi PDF), aturan validator wajib-Hangul otomatis menandai **100% item buku ini sebagai `status = 'needs_review'`** dengan `review_reason = "missing_hangul_glyphs"`. Hasil: **`0` item `ok`** yang dilayani ke API. |
| `kiip_korean_culture_int1` | `한국어와 문화 중급1.md` (36,55 MiB) | `teks` / `intermediate` | Membuang 1.632 gambar (~36,25 MiB) dan mengurai ~310 KiB teks Korea per bab: (a) kosakata bab → `kartu_kosakata`; (b) penjelasan pola tata bahasa & contoh kalimat → `soal_tata_bahasa`; (c) wacana bacaan → `teks_bacaan`; (d) soal pilihan `①–④` / `O-X` → `soal_pilihan`. Lihat aturan ketat lampiran 2-kolom di bawah. |
| `kiip_korean_culture_int2` | `한국어와 무화 중급2.md` (26,22 MiB) | `teks` / `intermediate` | Membuang 2.477 gambar (~25,89 MiB) dan mengurai ~335 KiB teks Korea per bab dengan pipeline KIIP yang sama seperti buku 중급 1. |

#### Aturan Ketat Lampiran Kunci Jawaban 2-Kolom pada KIIP 1 & KIIP 2 (Tanpa Tebakan)
Pada `한국어와 문화 중급1.md` (mulai baris 11069) dan `한국어와 무화 중급2.md` (mulai baris 13592), bagian `# 듣기 지문과 정답` hasil konversi dua kolom mengalami pencampuran baris antara transkrip percakapan (`가:`, `나:`, `메이`, `에릭`) dan daftar nomor jawaban (`1. (1) ...`).
- Parser KIIP bekerja dalam **dua lintasan ringan di atas teks bersih (~310–335 KiB setelah gambar dibuang)**:
  1. Lintasan 1 mengumpulkan kandidat soal beserta alamat struktural `(bab, bagian, nomor_soal)` dan daftar pilihannya (`①`..`④` atau `O`/`X`).
  2. Lintasan 2 mengurai bagian `# 듣기 지문과 정답`, menolak setiap baris kunci yang terkontaminasi penanda dialog di baris yang sama atau tidak memiliki konteks header bab/subbagian yang tunggal.
- Sebuah `soal_pilihan` atau `soal_tata_bahasa` **hanya** diberi `status = 'ok'` bila:
  1. Ditemukan tepat satu kunci kandidat untuk `(bab, bagian, nomor_soal)` tersebut (tidak nol dan tidak ganda); **dan**
  2. Simbol/teks kunci tersebut cocok persis dengan tepat satu elemen di `options`.
- Bila kunci tidak ditemukan, ganda, atau baris lampirannya tercampur teks kolom sebelah, parser **tidak pernah menebak** dan menyimpannya dengan `status = 'needs_review'` serta `review_reason` spesifik (`"missing_answer_key"`, `"ambiguous_interleaved_key"`, atau `"answer_not_in_options"`).

### 3.4 Aturan Validasi Otomatis & Upsert Idempoten

Setiap item hasil ekstraksi melewati pipa validator murni (`internal/bookimport/validate.go`):
1. **Normalisasi Unicode NFC:** Seluruh field teks dinormalisasi dengan `norm.NFC.String(...)` dan spasi berlebih dirapikan.
2. **Bebas Residu Gambar/HTML:** Menolak item apabila JSON hasil serialisasi masih memuat substring `data:image`, `<img`, `<image`, atau `![`.
3. **Kewajiban Aksara Hangul:** Field utama bahasa Korea (`hangul`, `prompt_ko`, atau `body_ko`) wajib mengandung minimal satu karakter Hangul silabik (`U+AC00`–`U+D7A3`). Kegagalan → `status = 'needs_review'`.
4. **Integritas Pilihan & Kunci:**
   - Untuk `soal_pilihan`: jumlah `options` wajib `2` (soal benar/salah `O`/`X`) atau `4` (`①–④`); setiap opsi tidak boleh kosong dan harus saling unik setelah normalisasi NFC; `answer_index` wajib `0 <= answer_index < len(options)`.
   - Kegagalan salah satu syarat → `status = 'needs_review'`.
5. **Deteksi Duplikat (`content_hash`):**
   - Menghitung `SHA-256` atas representasi kanonik NFC `(type, field_utama_ko, options, answer)`.
   - Jika `content_hash` sudah muncul pada buku yang sama di sesi impor tersebut, duplikatnya dilewati dan dihitung ke metrik `duplicate_skipped_count`.
6. **Upsert Transaksional & Penomoran Versi Diferensial:**
   - Berjalan di dalam satu transaksi PostgreSQL per buku.
   - Jika `slug` sudah ada dengan `source_checksum` yang identik dan tidak ada perubahan `content_hash` pada daftar item, transaksi menjadi *no-op* (`content_books.version` tidak naik).
   - Jika ada item baru atau berubah, `content_books.version` dinaikkan (`old_version + 1`); item yang `content_hash`-nya tidak berubah mempertahankan `content_items.version` lamanya, sedangkan item baru/berubah diberi `content_items.version = new_book_version`. Dengan demikian, query klien `since_version` hanya mengunduh selisih item yang benar-benar berubah.

### 3.5 Spesifikasi Mode `--dry-run`

Perintah wajib dijalankan lebih dulu sebelum impor nyata:
```powershell
go run ./cmd/import-books --source "D:\ngoding\ieum\assets\components-book-reference" --dry-run
```
- Mode `--dry-run` **tidak membutuhkan koneksi tulis ke database** (tidak melakukan `INSERT`/`UPDATE` sama sekali) dan tidak menulis berkas ke dalam pohon Git.
- Output standar `--dry-run` mencetak laporan terukur per buku dan total keseluruhan:
  ```text
  BOOK SLUG                    RAW BYTES    IMG COUNT   IMG STRIPPED   CLEAN TEXT   OK (VOCAB/MCQ/GRAM/READ)   NEEDS_REVIEW   DUPES   PAYLOAD JSON   EST. GZIP
  vocab_1500_intermediate      ...          ...         ...            ...          ...                        ...            ...     ...            ...
  vocab_30days_intermediate    ...          ...         ...            ...          0 (0/0/0/0)                0              0       0 B            0 B
  vocab_soksok_topik1_40days   ...          ...         ...            ...          0 (0/0/0/0)                0              0       0 B            0 B
  grammar_andrew_byon_basic    ...          ...         ...            ...          0 (0/0/0/0)                ...            ...     0 B            0 B
  kiip_korean_culture_int1     ...          ...         ...            ...          ...                        ...            ...     ...            ...
  kiip_korean_culture_int2     ...          ...         ...            ...          ...                        ...            ...     ...            ...
  ------------------------------------------------------------------------------------------------------------------------------------------------------------
  TOTAL                        ...          ...         ...            ...          ...                        ...            ...     ...            ...
  ```
  *(Seluruh angka aktual baru boleh dilaporkan pada Checkpoint C1 setelah `cmd/import-books --dry-run` benar-benar dijalankan dan diukur, serta dibandingkan terhadap kuota penyimpanan paket hosting PostgreSQL yang dipilih).*

---

## 4. Kontrol Akses, Lisensi, & Pembatasan Laju

### 4.1 Konfigurasi Variabel Lingkungan (`internal/config/config.go`)

Penambahan variabel lingkungan opsional (kompatibel mundur penuh — server tetap menyala walau variabel belum disetel):

| Variabel Lingkungan | Contoh Nilai | Default | Fungsi |
|---|---|---|---|
| `CONTENT_ALLOWED_USER_IDS` | `550e8400-e29b-41d4-a716-446655440000,7c9e6679-...` | `""` *(kosong)* | Daftar CSV UUID pengguna pemilik yang diizinkan mengakses buku berstatus `visibility = 'private'`. Di-trim dan divalidasi format UUID saat `config.Load()`; bila kosong, **tidak ada** akun yang bisa membaca buku `private`. |
| `CONTENT_RATE_LIMIT_RPS` | `2` | `2` | Laju pengisian token per detik per `user_id` pada grup `/v1/content/*`. |
| `CONTENT_RATE_LIMIT_BURST` | `10` | `10` | Kapasitas burst maksimum per `user_id` (cukup untuk memuat katalog + mengunduh beberapa halaman buku berurutan, namun menahan penyedotan massal). |

### 4.2 Matriks Kontrol Akses & Status HTTP

Evaluasi middleware dan handler dijalankan dengan urutan ketat: **`RequireAuth` (JWT)** → **`RateLimitContent` (per `user_id`)** → **Pengecekan `visibility` & Allowlist** → **Evaluasi `If-None-Match` (`304`)** → **Penyajian Data (`200`)**.
*(Penting: pengecekan `401` dan `403` wajib selesai **sebelum** mengecek header `If-None-Match` agar akun tanpa izin tidak dapat memverifikasi keberadaan/versi buku `private` lewat respons `304`).*

| Skenario Pemanggil | `GET /v1/content/books` | `GET /v1/content/books/{slug}/items` (Buku `private`) | `GET /v1/content/books/{slug}/items` (Buku `public`) |
|---|---|---|---|
| Tanpa JWT / format Bearer salah / JWT kedaluwarsa | **`401 Unauthorized`** | **`401 Unauthorized`** | **`401 Unauthorized`** |
| JWT valid, akun **biasa** (UUID tidak ada di `CONTENT_ALLOWED_USER_IDS`) | **`200 OK`** *(hanya menampilkan daftar buku `public`; buku `private` tidak disertakan)* | **`403 Forbidden`** `{"error":"forbidden: private book access denied"}` | **`200 OK`** *(atau `304 Not Modified` bila `ETag` cocok)* |
| JWT valid, akun **diizinkan** (UUID terdaftar di `CONTENT_ALLOWED_USER_IDS`) | **`200 OK`** *(menampilkan buku `public` + `private`)* | **`200 OK`** *(atau `304 Not Modified` bila `ETag` cocok)* | **`200 OK`** *(atau `304 Not Modified` bila `ETag` cocok)* |
| JWT valid, `slug` buku tidak ditemukan di DB | — | **`404 Not Found`** *(untuk akun biasa: dicek sesudah/setara kebijakan; bila buku ada tetapi `private` wajib `403` agar klien menampilkan status "Tidak ada izin" sesuai spesifikasi Bagian 7)* | **`404 Not Found`** |
| JWT valid, melebihi kuota token-bucket | **`429 Too Many Requests`** + header `Retry-After: 1` | **`429 Too Many Requests`** + header `Retry-After: 1` | **`429 Too Many Requests`** + header `Retry-After: 1` |

### 4.3 Desain Rate Limiter Token-Bucket

- Diimplementasikan ringan di `internal/httpapi/ratelimit.go` tanpa menambah ketergantungan Redis eksternal: map per `user_id` dilindungi `sync.Mutex` dengan injeksi fungsi jam `now func() time.Time` (deterministik saat unit test tanpa `time.Sleep`) dan pembersihan entri kedaluwarsa berkala (eviction > 15 menit idle) agar memori tetap konstan.

---

## 5. Kontrak REST API (`/v1/content/...`)

Kontrak ini akan didokumentasikan secara resmi ke `backend/docs/API_SPEC.md` saat implementasi C1 disetujui.

### 5.1 Katalog Buku: `GET /v1/content/books`

Mengembalikan daftar buku yang berhak diakses oleh pengguna pemanggil dan memiliki `item_count > 0` (buku hasil scan kosong dengan `0` item `ok` tidak ditampilkan di katalog unduhan klien).

- **Request Headers:**
  - `Authorization: Bearer <access_token>` *(wajib)*
  - `Accept-Encoding: gzip` *(opsional, disarankan)*
  - `If-None-Match: "<etag>"` *(opsional)*
- **Response Headers (`200 OK`):**
  - `Content-Type: application/json; charset=utf-8`
  - `Content-Encoding: gzip` *(bila klien mendukung gzip)*
  - `ETag: "books-v1-<sha256_ringkas_daftar_buku_terfilter>"`
  - `Cache-Control: private, max-age=0, must-revalidate`
  - `Vary: Authorization, Accept-Encoding`
- **Response Body (`200 OK`):**
  ```json
  {
    "books": [
      {
        "slug": "vocab_1500_intermediate",
        "title": "1500 Intermediate Korean Vocabulary",
        "kind": "kosakata",
        "level": "intermediate",
        "visibility": "private",
        "version": 1,
        "item_count": 1480,
        "payload_bytes": 182400,
        "updated_at": "2026-12-17T07:00:00Z"
      },
      {
        "slug": "kiip_korean_culture_int1",
        "title": "한국어와 문화 중급 1 (KIIP)",
        "kind": "teks",
        "level": "intermediate",
        "visibility": "private",
        "version": 1,
        "item_count": 620,
        "payload_bytes": 245120,
        "updated_at": "2026-12-17T07:00:00Z"
      }
    ]
  }
  ```
  *(Catatan: angka `item_count` dan `payload_bytes` di atas hanyalah ilustrasi struktur skema JSON, bukan klaim hasil pengukuran).*

### 5.2 Halaman Item Buku: `GET /v1/content/books/{slug}/items`

Mengunduh halaman item berstatus `status = 'ok'` secara berurutan menurut `position` untuk mendukung progres unduhan, *resume* setelah koneksi terputus, dan pembaruan diferensial (`since_version`).

- **Query Parameters:**
  - `after` *(integer, opsional, default `0`)*: posisi item terakhir yang sudah diterima klien (`position > after`). Validasi: `after >= 0` (selain itu `400 Bad Request`).
  - `limit` *(integer, opsional, default `200`)*: jumlah item maksimum per halaman. Validasi: `1 <= limit <= 500` (selain itu `400 Bad Request`).
  - `since_version` *(integer, opsional, default `0`)*: bila `> 0`, hanya mengembalikan item dengan `content_items.version > since_version` untuk sinkronisasi hemat kuota. Validasi: `since_version >= 0`.
- **Response Headers (`200 OK`):**
  - `Content-Type: application/json; charset=utf-8`
  - `Content-Encoding: gzip` *(middleware kompresi gzip aktif otomatis pada `/v1/content/*` saat `Accept-Encoding` memuat `gzip`)*
  - `ETag: "items-kiip_korean_culture_int1-v1-a0-l200-sv0"` *(dibentuk deterministik dari `slug`, `book.version`, `after`, `limit`, `since_version`)*
  - `Cache-Control: private, max-age=0, must-revalidate`
  - `Vary: Authorization, Accept-Encoding`
- **Respons `304 Not Modified`:**
  - Dikembalikan tanpa body dalam < 1 query item (cukup membaca baris metadata `content_books.version` + `visibility`) apabila pengguna lolos pemeriksaan akses dan `If-None-Match` cocok dengan `ETag` halaman tersebut.
- **Response Body (`200 OK`):**
  ```json
  {
    "book": {
      "slug": "kiip_korean_culture_int1",
      "version": 1,
      "total_ok_items": 620,
      "payload_bytes": 245120
    },
    "pagination": {
      "after": 0,
      "limit": 2,
      "since_version": 0,
      "next_after": 2,
      "has_more": true
    },
    "items": [
      {
        "id": "9b2f4c10-4d1a-4e8e-9b2a-000000000001",
        "chapter": "1과",
        "position": 1,
        "type": "kartu_kosakata",
        "version": 1,
        "payload": {
          "hangul": "적응하다",
          "meaning_en": "to adapt",
          "meaning_id": "",
          "meaning_ko": "일정한 조건이나 환경에 맞추어 응하다",
          "part_of_speech": "동사",
          "example_ko": "한국 생활에 빨리 적응했어요.",
          "example_translation": ""
        }
      },
      {
        "id": "9b2f4c10-4d1a-4e8e-9b2a-000000000002",
        "chapter": "1과",
        "position": 2,
        "type": "soal_pilihan",
        "version": 1,
        "payload": {
          "prompt_ko": "다음 대화의 내용과 같은 것을 고르세요.",
          "passage_ko": "가: 에미 씨는 한국말을 잘하시잖아요.\n나: 잘하기는요. 이제 겨우 물건을 살 정도예요.",
          "options": [
            "에미 씨는 한국말을 전혀 못 합니다.",
            "에미 씨는 물건을 살 수 있을 만큼 한국말을 합니다.",
            "에미 씨는 한국어 선생님입니다.",
            "에미 씨는 한국에 온 지 10년이 되었습니다."
          ],
          "answer_index": 1,
          "explanation": ""
        }
      }
    ]
  }
  ```
- **Jaminan Query SQL:**
  Query repository mematenkan klausa `WHERE book_id = $1 AND status = 'ok'` secara permanen (tanpa parameter yang mengizinkan klien meminta `needs_review`). Cara menentukan `has_more` secara presisi tanpa query `COUNT(*)` tambahan: ambil `LIMIT ($limit + 1)` baris; bila kembali `limit + 1` baris, potong ke `limit` baris dan set `has_more = true`, `next_after = items[limit-1].position`.

---

## 6. Temuan Bug Tes Migrasi & Race CI di `ieum-backend`

Audit pembacaan terhadap `backend/internal/migrate/migrate_test.go`, `backend/internal/migrate/migrate.go`, `backend/migrations/00006_seed_learning_content.sql`, dan `backend/.github/workflows/ci.yml` menemukan **dua bug nyata** yang menjelaskan masalah `go test -race ./...` saat `TEST_DATABASE_URL` aktif di CI:

### 6.1 Temuan 1 — Kegagalan Deterministik `ApplyDown` pada Database Kosong (`SQLSTATE 42P01`)
1. Di `.github/workflows/ci.yml` (baris 13–35), GitHub Actions menyalakan kontainer `postgres:16-alpine` yang **masih kosong**, lalu menjalankan `go test -race ./...` dengan `TEST_DATABASE_URL=postgres://ieum:ieum_dev@localhost:5432/ieum?sslmode=disable`.
2. Di `internal/migrate/migrate_test.go:25`, `TestMigrationsUpAndDownAgainstPostgres` memanggil `migrate.ApplyDown(ctx, pool, migrations.Files, ".")` **sebelum** `ApplyUp` pernah dijalankan.
3. Di `internal/migrate/migrate.go:23-61`, `ApplyDown` tidak memiliki tabel pencatat versi migrasi (`schema_migrations`), melainkan langsung mengeksekusi blok `-- +goose Down` dari semua file `.sql` secara mundur (`00007` → `00001`).
4. Migrasi `00007` lolos pada DB kosong karena memakai `DROP TABLE IF EXISTS` dan `ALTER TABLE IF EXISTS`. **Namun `migrations/00006_seed_learning_content.sql` baris 43 & 55** (ditambahkan pada commit `a2953b0`) menjalankan pernyataan telanjang:
   ```sql
   DELETE FROM learning_units WHERE id IN (...);
   DELETE FROM vocab_items WHERE id IN (...);
   ```
   Karena pada DB kosong tabel `learning_units` dan `vocab_items` **belum ada**, PostgreSQL langsung menggagalkan tes dengan `00006_seed_learning_content.sql: ERROR: relation "learning_units" does not exist (SQLSTATE 42P01)`.
5. Dampak tambahan di produksi: karena `migrate.go` tidak melacak versi yang sudah diterapkan, setiap kali `cmd/api/main.go:43` menyala, server mengeksekusi ulang seluruh file `00001` s.d. `00007` dari awal (termasuk query `UPDATE profiles` pada `00007`).

### 6.2 Temuan 2 — Tabrakan Skema Paralel Lintas-Paket pada `go test -race ./...`
- Perintah `go test -race ./...` menjalankan binary pengujian beberapa paket Go **secara paralel** (`-p GOMAXPROCS`) terhadap satu URL database yang sama (`TEST_DATABASE_URL`).
- Saat Tahap C1 menambahkan tes integrasi PostgreSQL di paket `internal/repository` (sesuai aturan wajib *"repository terhadap PostgreSQL asli di Docker"*), paket `internal/migrate` yang menjalankan `ApplyDown` (`DROP TABLE ...`) di skema `public` akan bertabrakan langsung dengan query `internal/repository` yang sedang berjalan bersamaan, memicu kegagalan acak (*flaky race* pada DDL PostgreSQL).

### 6.3 Rencana Perbaikan Bersih di Tahap C1
1. **Tabel Pelacak Versi Migrasi (`schema_migrations`) + Advisory Lock di `internal/migrate/migrate.go`:**
   - Gunakan `pg_advisory_lock` selama proses migrasi berlangsung.
   - Simpan nama file migrasi yang telah berhasil dijalankan di tabel `schema_migrations (version TEXT PRIMARY KEY, applied_at TIMESTAMPTZ NOT NULL DEFAULT NOW())`.
   - `ApplyUp` hanya mengeksekusi file `.sql` yang belum tercatat di `schema_migrations`.
   - `ApplyDown` hanya mengeksekusi blok `-- +goose Down` untuk versi yang **sudah tercatat** di `schema_migrations` (urut terbalik), lalu menghapus catatannya. Pada database kosong di CI, `ApplyDown` menjadi *no-op* yang bersih tanpa mengeksekusi `DELETE FROM learning_units` sebelum tabelnya dibuat, sementara siklus `ApplyUp` → `ApplyDown` → `ApplyUp` pada tes migrasi tetap menguji seluruh blok `Up` dan `Down` secara penuh.
2. **Isolasi Skema PostgreSQL per Tes (`testdb.OpenIsolatedPool(t)`):**
   - Buat helper tes kecil yang membuat skema unik sementara per tes (`CREATE SCHEMA test_<hex_acak>`), menyetel `search_path` koneksi `pgxpool` khusus ke skema tersebut, dan mendaftarkan `DROP SCHEMA test_<hex_acak> CASCADE` pada `t.Cleanup(...)`.
   - Dengan isolasi skema per tes, `internal/migrate` dan `internal/repository` dapat berjalan 100% paralel di bawah `go test -race ./...` terhadap satu kontainer PostgreSQL tanpa pernah saling menjatuhkan tabel.

---

## 7. Rencana Penyimpanan Lokal & Klien Konten C2 (`ieum` Flutter)

### 7.1 Hasil Audit Penyimpanan Lokal & Jaringan Saat Ini (`v0.2.3+5`)

Berdasarkan pemeriksaan `app/pubspec.yaml`, `app/pubspec.lock`, `app/lib/core/network/ieum_api_client.dart`, dan seluruh `app/lib/`:
- **HTTP Client:** Menggunakan `http: ^1.7.0` melalui abstraksi `abstract interface class IeumApiClient` (`HttpIeumApiClient`). Di platform Android/iOS/Desktop (`dart:io`), `http.Client` sudah mendukung dekompresi transparan `Accept-Encoding: gzip` serta pembacaan/pengiriman header kustom `ETag` dan `If-None-Match`.
- **Penyimpanan Lokal Saat Ini:** Satu-satunya paket penyimpanan lokal di `app/pubspec.yaml` adalah **`shared_preferences: ^2.5.6`** (dipakai di 5 controller untuk preferensi ringan, status quest harian, penguasaan Hangul, dan tata letak kamar voxel). Paket `path_provider` **sudah terpasang secara transitif** di `app/pubspec.lock` (dibawa oleh `shared_preferences` dan `audioplayers`), tetapi belum dideklarasikan langsung di `app/pubspec.yaml`.
- **Mengapa `shared_preferences` Tidak Cocok untuk Buku Latihan Terpaginasi:**
  1. Di Android (`SharedPreferences` berbasis berkas XML tunggal) dan iOS (`NSUserDefaults` plist), seluruh isi preferensi dimuat sekaligus ke RAM proses saat inisialisasi dan ditulis ulang secara penuh setiap kali ada perubahan.
  2. Menyimpan ribuan item latihan lintas buku (~400 KiB–1 MiB+ JSON UTF-8) di dalam `SharedPreferences` akan membebani memori UI isolate, menyebabkan *jank* saat menulis halaman demi halaman selama progres unduhan/*resume*, dan tidak memungkinkan penghapusan/penghitungan byte per buku secara akurat di menu **Kelola Ruang**.
  3. `shared_preferences` tetap dipertahankan hanya untuk data kecil: konfigurasi terakhir panel pemilihan TOPIK (Bagian 5.1), preferensi batas kuota penyimpanan buku, dan status sesi.

### 7.2 Arsitektur Abstraksi Repository Klien (C2)

Seluruh akses konten buku di Flutter dibungkus di balik dua antarmuka murni agar mudah diuji dengan *fake* deterministik tanpa jaringan maupun disk:
- `ContentApiClient` (atau perluasan terpisah `IeumContentApi`): `listBooks(...)`, `fetchBookItemsPage(slug, {after, limit, sinceVersion, ifNoneMatch})`.
- `ContentLocalStore`:
  - `listDownloadedBooks()`
  - `getDownloadCheckpoint(String slug)` *(posisi `last_after` untuk melanjutkan unduhan yang terputus)*
  - `appendItemsPage(String slug, BookMeta meta, List<ContentItem> items, {required bool isComplete})`
  - `applyDifferentialUpdate(String slug, int newVersion, List<ContentItem> changedItems)`
  - `queryItems({required String slug, ContentItemType? type, String? chapter, int? limit})`
  - `deleteBook(String slug)`
  - `getTotalStorageBytes()` / `enforceStorageQuotaBytes(...)`

### 7.3 Perbandingan Dua Opsi Implementasi `ContentLocalStore` (Menunggu Keputusan Pengguna Sebelum C2)

Sesuai `IEUM_CONTENT_BACKEND_PROMPT.md` Bagian 7 (*"bila belum ada yang cocok, ajukan opsi dan minta persetujuan sebelum menambah dependensi"*), berikut perbandingan objektif dua kandidat implementasi `ContentLocalStore`:

| Aspek | **Opsi 1: File Store NDJSON Terindeks per Buku (`dart:io` + `path_provider`)** | **Opsi 2: Database Embedded SQLite (`sqflite` atau `sqlite3`)** |
|---|---|---|
| **Tambahan paket baru** | **0 paket native baru.** Hanya mendeklarasikan `path_provider` secara eksplisit di `pubspec.yaml` (paketnya sudah ada di `pubspec.lock` sebagai dependensi transitif). | **Paket pihak ketiga baru (wajib izin pengguna):**<br>• **2A `sqflite`** (lisensi **BSD-2-Clause**, memakai SQLite bawaan OS Android/iOS via platform channel; butuh `sqflite_common_ffi` untuk menjalankan `flutter test` berbasis SQLite nyata di Windows/Linux), *atau*<br>• **2B `sqlite3` + `sqlite3_flutter_libs`** (lisensi **MIT**, FFI langsung lintas platform). |
| **Dampak ke ukuran `app-release.apk`** | **`0 byte` kenaikan kode native** terhadap baseline `61,34 MiB` (`docs/BASELINE.md`). | • Varian **2A (`sqflite`)**: naik ringan **~60–120 KiB** (kode Kotlin/DEX plugin, tanpa `.so` baru).<br>• Varian **2B (`sqlite3_flutter_libs`)**: naik sekitar **~1,5–2,5 MiB** pada universal APK karena membundel `libsqlite3.so` untuk 3 ABI (`arm64-v8a`, `armeabi-v7a`, `x86_64`). |
| **Mekanisme simpan, *resume* unduhan, & `since_version`** | Folder `<appSupportDir>/content_books/<slug>/` berisi:<br>• `manifest.json` (`version`, `etag`, `downloaded_after`, `is_complete`, `disk_bytes`)<br>• `items.ndjson` (1 baris JSON per item terurut `position`; halaman baru cukup di-*append* `O(halaman)` untuk *resume* cepat)<br>• `index.json` (indeks ringan jumlah & offset per `type` dan `chapter`).<br>Pembaruan `since_version` menulis ulang berkas buku tunggal (~200–350 KiB) secara atomik melalui `items.ndjson.tmp` → `rename`. | Satu berkas `ieum_content.db` dengan tabel `local_books` dan `local_items` berindeks `(book_slug, type, chapter, position)`. *Resume* unduhan dan pembaruan diferensial `since_version` dilakukan lewat `INSERT OR REPLACE` di dalam satu transaksi SQLite ACID. |
| **Kecocokan dengan volume data nyata R0** | **Sangat memadai.** Seluruh teks bersih dari 3 buku valid di R0 berjumlah ~680 KiB total (~2.000–3.500 item). Memindai atau mengindeks 1 buku (~250 KiB NDJSON) di Dart memakan waktu beberapa milidetik dan `File.length()` memberi angka pemakaian ruang disk yang eksak per buku. | **Sangat kuat untuk skala besar.** Unggul apabila di masa depan jumlah buku bertambah menjadi puluhan ribu soal (>50.000 item) dengan kebutuhan query acak lintas banyak buku sekaligus (`ORDER BY RANDOM() LIMIT N` langsung di SQL). |
| **Kemudahan tes (`flutter test`)** | Berjalan langsung di VM Dart pada Windows/Linux CI menggunakan `Directory.systemTemp.createTempSync()` tanpa plugin native maupun setup FFI tambahan. | Membutuhkan mock/fake di level repository, atau paket tambahan `sqflite_common_ffi` + binary `sqlite3.dll`/`libsqlite3.so` di runner tes desktop. |

- **Rekomendasi Arsitek:** **Opsi 1 (File Store NDJSON Terindeks per Buku)** direkomendasikan untuk menjaga penambahan ukuran APK tepat **0 byte** dan menghindari dependensi native baru untuk volume teks ~680 KiB saat ini, di balik antarmuka `ContentLocalStore` sehingga dapat diganti ke SQLite kapan saja tanpa menyentuh UI/controller. Namun bila pengguna menginginkan fleksibilitas query SQL sejak awal, **Opsi 2A (`sqflite`, BSD-2-Clause)** adalah pilihan SQLite paling hemat ukuran APK. Keputusan final diserahkan kepada pengguna sebelum Tahap C2 dimulai.

---

## 8. Daftar Tes Wajib & Gerbang Kualitas

### 8.1 Tahap C1 (`ieum-backend`)
1. **Unit Test Parser & Image Stripper (`internal/bookimport/*_test.go`):**
   - Potongan Markdown berisi baris `![](data:image/jpeg;base64,...)` panjang (> 100 KB), tag `<img src="...">`, dan teks Hangul: memastikan output `0` residu gambar serta hitungan `stripped_image_count` dan `stripped_image_bytes` akurat.
   - Potongan nyata kecil `1500-intermediate.md` (multi-pasangan kata sebaris + header `# 명 사`): memastikan ekstraksi `kartu_kosakata` dan normalisasi Unicode NFC.
   - Potongan rusak seperti `basic-korean-grammar` (bahasa Inggris + kunci `G G` tanpa Hangul): memastikan `status = 'needs_review'` (`0` item `ok`).
   - Potongan KIIP dengan dua kasus: (a) soal `①–④` dengan kunci valid → `status = 'ok'`; (b) lampiran kunci 2-kolom yang tercampur dialog → `status = 'needs_review'` (membuktikan parser tidak menebak kunci).
   - Deteksi duplikat `content_hash` dalam buku yang sama.
2. **Integration Test Migrasi & Repository di PostgreSQL Docker (`internal/migrate`, `internal/repository`):**
   - Tes reproduksi bug `ApplyDown` pada skema kosong (gagal sebelum perbaikan `00006`/`schema_migrations`, lulus sesudah perbaikan), diikuti `ApplyUp` dari kosong s.d. `00008` → `ApplyDown` → `ApplyUp`.
   - Upsert buku idempoten, kenaikan `version` hanya pada item yang berubah, paginasi `after` + `limit`, filter `since_version`, dan pembuktian bahwa baris `status = 'needs_review'` **tidak pernah** muncul dari query repository katalog maupun item.
   - Eksekusi paralel bersama paket lain dengan `TEST_DATABASE_URL` aktif di bawah `-race`.
3. **Contract & Access Handler Test (`internal/httpapi/content_handler_test.go` dengan `httptest`):**
   - Matriks akses wajib: tanpa JWT (`401`), JWT kedaluwarsa (`401`), akun biasa ke buku `private` (`403` pada `/items`, tersembunyi pada `/books`), akun di `CONTENT_ALLOWED_USER_IDS` ke buku `private` (`200`), akun biasa ke buku `public` (`200`).
   - Kompresi `Accept-Encoding: gzip` (`Content-Encoding: gzip` terverifikasi bisa didekompresi), kecocokan `ETag` + `If-None-Match` (`304 Not Modified`), keamanan `If-None-Match` oleh akun tanpa izin (tetap `403`, bukan `304`), dan pembatasan laju token-bucket (`429 Too Many Requests`).
   - Regresi kompatibilitas mundur: seluruh tes endpoint lama `v0.2.3` tetap hijau tanpa perubahan kontrak.
4. **Gerbang Kualitas Wajib Sebelum Push `ieum-backend`:**
   - `gofmt -l .` *(output wajib kosong)*
   - `go vet ./...`
   - `golangci-lint run`
   - `go test -race -cover ./...` *(dengan `TEST_DATABASE_URL` mengarah ke PostgreSQL Docker aktif)*
   - Pemeriksaan kebersihan Git: `git status` dan `git diff --stat --cached` memastikan `0` file buku/laporan impor ter-stage.

### 8.2 Tahap C2 (`ieum` Flutter)
1. **Guard Test Bundel (`app/test/content_bundle_guard_test.dart`):**
   - Membaca `pubspec.yaml` dan gagal otomatis apabila `flutter.assets` memuat `components-book-reference`, `.md`, atau `.pdf`.
2. **Unit Test `ContentRepository` & `ContentLocalStore`:**
   - Unduh bertahap multi-halaman, simulasi putus jaringan di tengah halaman lalu *resume* dari `next_after` terakhir, respons `304 Not Modified`, pembaruan diferensial `since_version`, penghapusan buku, penegakan batas ruang penyimpanan, dan pembacaan penuh saat server dimatikan (offline).
3. **Widget Test Katalog & Keadaan UI:**
   - Menguji seluruh keadaan UI dengan token warna/spasi R1: *memuat (skeleton)*, *kosong*, *belum diunduh / perlu internet*, *progres unduhan*, *tidak ada izin (`403`)*, *terbatas laju (`429`)*, dan *server mati*, termasuk pada skala teks `1,6×` tanpa overflow.
   - Regresi Mode Belajar Offline & dek SRS bawaan tetap berfungsi utuh.
4. **Gerbang Kualitas & Pengukuran Wajib Sebelum Push `ieum`:**
   - `dart format --output=none --set-exit-if-changed .`
   - `flutter analyze --no-fatal-infos`
   - `flutter test --coverage`
   - Pengukuran nyata `flutter build apk --release` dibanding baseline `64.322.814 byte (61,34 MiB)` di `docs/BASELINE.md`, ukuran unduhan nyata per buku, dan waktu muat lokal.

---

## 9. Keputusan yang Menunggu Persetujuan Pengguna

Sebelum agent menulis satu baris pun kode implementasi Tahap C1 di `ieum-backend` atau Tahap C2 di `ieum`, mohon konfirmasi pengguna atas poin-poin berikut:

1. **Persetujuan Skema & Kontrak C1 (`ieum-backend`):**
   Apakah skema migrasi `00008_content_books_and_items.sql`, perbaikan pelacak versi `schema_migrations` pada `internal/migrate` (untuk mengatasi bug `00006` & race `TEST_DATABASE_URL`), mekanisme allowlist `CONTENT_ALLOWED_USER_IDS` (`visibility = 'private'` default), dan kontrak endpoint `/v1/content/books` serta `/v1/content/books/{slug}/items` disetujui untuk mulai dikerjakan pada branch fitur yang sama di kedua repo?
2. **Perlakuan terhadap 2 Buku Scan Gambar (`30-days-intermediate-vocabulary.md` & `쏙쏙 한국어 초급 TOPIK I Vocabulary 40 Days.md`) dan 1 Buku Rusak Hangul (`basic-korean-grammar`):**
   Setujukah pengguna bahwa di C1 ketiganya hanya diproses oleh `--dry-run` sebagai bukti audit (menghasilkan `0` item `ok` tanpa OCR otomatis dan tanpa menebak teks Hangul yang hilang), sehingga hanya 3 buku yang memiliki teks Hangul valid (`1500-intermediate.md`, `한국어와 문화 중급1.md`, `한국어와 무화 중급2.md`) yang diimpor ke database lokal setelah laporan `--dry-run` ditinjau?
3. **Lisensi per Buku (`visibility`):**
   Apakah seluruh buku yang diimpor tetap berstatus `private` (hanya untuk UUID akun pemilik pengguna sendiri), atau adakah buku tertentu yang lisensinya sudah pengguna pastikan boleh dibuka `public`?
4. **Target Paket Hosting PostgreSQL:**
   Penyedia dan paket database PostgreSQL mana yang direncanakan pengguna untuk produksi (mis. Neon Free tier 0,5 GiB, VPS mandiri, dll.) agar hasil ukuran byte `--dry-run` nanti dapat diverifikasi terhadap batas kuota nyata sebelum impor produksi?
5. **Pilihan Penyimpanan Lokal Klien untuk Tahap C2 (`ieum` Flutter):**
   Pilih **Opsi 1** (File Store NDJSON terindeks per buku via `dart:io` + `path_provider` — `0` paket native baru, `0 byte` kenaikan ukuran APK) **atau** **Opsi 2** (menambah dependensi SQLite baru: `sqflite` BSD-2-Clause *atau* `sqlite3` MIT)?
6. **Pertanyaan Terbuka R0 yang Beririsan dengan R2 Nanti:**
   Format ujian default (PBT kertas atau iBT), perlakuan terhadap mode **Simulasi penuh** mengingat keenam buku tidak memuat paket soal ujian TOPIK resmi, sumber audio Listening, serta keputusan dukungan mode gelap.
