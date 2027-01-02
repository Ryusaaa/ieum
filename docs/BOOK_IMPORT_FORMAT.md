# Aturan Format Impor Buku Ieum

Dokumen ini menjelaskan format file yang diterima oleh parser impor buku Ieum (`ieum-backend/internal/bookimport`) dan validator klien (`app/lib/features/content/book_import_validator.dart`).

File template siap pakai tersedia di [ieum_book_template.md](templates/ieum_book_template.md).

---

## 1. Format File yang Didukung

| Format | Ekstensi | Batas & Catatan |
|---|---|---|
| **Markdown / Teks** | `.md`, `.markdown`, `.txt` | Encoding UTF-8, tanpa byte NUL (`\0`), ukuran maks **50 MB** |
| **Tabel CSV / TSV** | `.csv`, `.tsv` | Encoding UTF-8, pemisah koma (`.csv`) atau tab (`.tsv`), minimal 2 kolom (`한국어`, `Arti`, opsional `Jenis Kata`, `Contoh`) |
| **PDF Berteks** | `.pdf` | Header wajib `%PDF-`, ukuran maks **50 MB**, maks **600 halaman**. Teks diekstrak langsung dari stream PDF; jika rata-rata karakter `< 50` per halaman, server mencoba fallback OCR bila tersedia |

> **Catatan gambar:** Sisa gambar (`data:image`, `<img`, `<image`, `![...](...)`) akan ditolak pada validasi klien dengan pesan nomor baris atau ditandai `needs_review` oleh server.

---

## 2. Aturan Pembagian Bab

Gunakan heading di awal baris untuk memisahkan bab (`ChapterChunk`):
- Markdown heading: `# Bab 1: ...`, `## Unit 2`, `### Lesson 3`
- Awalan tanpa `#`: `Bab 1`, `Unit 2`, `Lesson 3`, `Chapter 4`, atau `제1과`

Jika tidak ada heading bab dan isi > 120 baris, parser memecah otomatis per 120 baris (`Bagian 1`, `Bagian 2`, ...).

---

## 3. Aturan 4 Tipe Blok Konten

Pisahkan setiap blok dengan **satu baris kosong**.

### 3.1 Kosakata (`kartu_kosakata`)
**Cara A — Tabel Markdown (disarankan):**
```markdown
| 한국어 | Arti | Jenis Kata |
|---|---|---|
| 안녕하세요 | Halo / Apa kabar | ungkapan |
| 도서관 | Perpustakaan | nomina |
```

**Cara B — Daftar berpemisah** (` - `, ` — `, ` : `, `: `, atau tab `\t`):
```markdown
- 공부하다 - Belajar
- 학생 : Pelajar
```
Syarat valid: kolom kiri wajib mengandung **Hangul**, kolom kanan tidak boleh kosong.

### 3.2 Tata Bahasa (`soal_tata_bahasa`)
Awali baris pertama blok dengan `Pola:`, `Grammar:`, atau `문법:`, diikuti baris penjelasan (minimal 1 baris non-bullet), lalu contoh kalimat berawalan `- ` / `* `:
```markdown
Pola: -은/는 (Partikel Topik)
Penanda topik kalimat; -은 dipakai setelah konsonan akhir (받침), sedangkan -는 setelah vokal.
- 저는 학생입니다. (Saya adalah pelajar.)
```
Syarat valid: nama pola wajib mengandung **Hangul** dan wajib memiliki **penjelasan**.

### 3.3 Soal Pilihan Ganda (`soal_pilihan`)
Tulis kalimat soal (mengandung Hangul), diikuti **tepat 4 pilihan** (`1)`–`4)`, `A)`–`D)`, atau `①`–`④`) yang unik dan tidak kosong, serta baris kunci jawaban (`Kunci:`, `Answer:`, `정답:`, atau `답:`):
```markdown
도서관에서 조용히 책을 (   ).
1) 읽습니다
2) 먹습니다
3) 입습니다
4) 탑니다
Kunci: 1
```

### 3.4 Teks Bacaan (`teks_bacaan`)
Paragraf yang mengandung Hangul dengan panjang minimal **40 karakter** akan otomatis dikenali sebagai blok bacaan:
```markdown
오늘 아침에 도서관에 가서 한국어 단어를 열심히 외웠습니다. 처음에는 조금 어려웠지만 매일 연습하니까 점점 재미있어졌습니다.
```

---

## 4. Pesan Error & Nomor Baris (`Baris N`)

Validator klien memeriksa isi file sebelum diunggah dan melaporkan nomor baris 1-based (`Baris N: ...`):

| Kode | Kondisi | Contoh Pesan |
|---|---|---|
| `emptyFile` | File kosong | `Baris 1: File kosong, isi catatan atau pilih file lain.` |
| `fileTooLarge` | Ukuran `> 50 MB` | `Baris 1: Ukuran file melebihi batas 50 MB.` |
| `unsupportedFormat` | Ekstensi/header biner tidak valid atau `.pdf` palsu | `Baris 1: Format file tidak didukung (gunakan .md, .txt, .csv, .tsv, atau PDF berteks).` |
| `invalidUtf8` | File teks bukan UTF-8 valid | `Baris 1: File teks harus menggunakan encoding UTF-8.` |
| `imageResidue` | Ada `data:image`, `<img`, `<image`, atau `![` | `Baris 6: Hapus tag atau tautan gambar agar impor bersih.` |
| `missingHangul` | Entri kosakata/pola/soal tidak memuat Hangul | `Baris 5: Kolom atau teks Korea wajib memuat huruf Hangul.` |
| `missingMeaning` | Arti kosakata kosong | `Baris 5: Arti atau terjemahan tidak boleh kosong.` |
| `incompleteChoices` | Pilihan ganda bukan 4 opsi | `Baris 4: Soal pilihan ganda harus memiliki tepat 4 opsi.` |
| `duplicateOrEmptyChoices` | Ada opsi kosong atau ganda | `Baris 4: Opsi pilihan ganda tidak boleh kosong atau ganda.` |
| `missingAnswerKey` | Kunci jawaban tidak ada atau di luar 1–4 / A–D | `Baris 4: Tambahkan baris "Kunci: 1" sampai "4" (atau A–D).` |
| `missingExplanation` | Blok tata bahasa tanpa penjelasan | `Baris 3: Blok tata bahasa wajib memiliki baris penjelasan.` |
| `noExtractableItems` | Tidak ada satu pun blok yang memenuhi format | `Baris 1: Tidak ditemukan kosakata, tata bahasa, soal, atau bacaan yang valid.` |

---

## 5. Prompt Konversi Siap Salin

Salin prompt berikut ke AI pilihan Anda bersama potongan materi belajar atau teks PDF pribadi Anda untuk menghasilkan file `.md` yang langsung lolos impor Ieum:

```text
Ubah materi bahasa Korea berikut menjadi dokumen Markdown (.md) sesuai format impor aplikasi Ieum:
1. Pisahkan bab dengan heading `# Bab N: Judul Bab`.
2. Untuk kosakata, gunakan tabel Markdown 3 kolom:
   | 한국어 | Arti | Jenis Kata |
   |---|---|---|
   (Pastikan kolom 한국어 berisi huruf Hangul dan kolom Arti terisi jelas.)
3. Untuk tata bahasa, buat blok terpisah dengan baris kosong:
   Pola: <pola Hangul>
   <1–2 baris penjelasan ringkas>
   - <contoh kalimat Korea> (<terjemahan>)
4. Untuk soal pilihan ganda, buat blok terpisah dengan tepat 4 opsi:
   <kalimat soal mengandung Hangul>
   1) <opsi 1>
   2) <opsi 2>
   3) <opsi 3>
   4) <opsi 4>
   Kunci: <1-4>
5. Untuk teks bacaan, tulis paragraf Hangul minimal 40 karakter dalam satu blok.
6. JANGAN sertakan gambar (`![...]`, `<img`, `data:image`). Keluarkan hanya Markdown bersih siap simpan sebagai `.md`.

Materi sumber:
[TEMPEL TEKS BUKU / CATATAN ANDA DI SINI]
```
