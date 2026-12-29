# Content and Reference Book Policy

Status dokumen: Approved (dipilih pengguna di Checkpoint T0: **konten buatan sendiri / impor pribadi**).

## 1. Status `assets/components-book-reference/`

Folder `assets/components-book-reference/` berisi 9 berkas PDF referensi (~390 MB):
- `1500-intermediate.pdf`
- `30-days-intermediate-vocabulary.pdf`
- `basic-korean-grammar-and-workbook-by-andrew-byon.pdf`
- `세종학당 한국어3A_인도네시아어.pdf`
- `세종학당 한국어3B_인도네시아어.pdf`
- `세종학당 한국어4B_인도네시아어.pdf`
- `쏙쏙 한국어 초급 TOPIK I Vocabulary 40 Days.pdf`
- `한국어와 무화 중급2.pdf`
- `한국어와 문화 중급1.pdf`

## 2. Aturan keras

1. **Tidak pernah di-commit:** `assets/components-book-reference/` dan `.reference_cache/` wajib berada di `.gitignore` sebelum commit awal dan tidak boleh masuk riwayat Git.
2. **Tidak dibundel & tidak diunggah:** PDF tidak boleh masuk `app/assets/`, image Docker, backend Go, atau dikirim ke layanan AI pihak ketiga.
3. **Penggunaan yang diizinkan:** buku/materi yang diunggah oleh pengguna disimpan sebagai **`private`** khusus untuk akun pemiliknya (sinkronisasi hanya ke perangkat akun yang sama), sedangkan **`public`** hanya untuk materi bawaan buatan sendiri (`own_work`) atau berlisensi terbuka (`open_license`). Terjemahan dan pengayaan teks lewat AI diizinkan untuk buku milik pengguna dengan pemberitahuan saat unggah bahwa teks dikirim ke penyedia AI.
4. **Penggunaan yang dilarang:** menyalin atau mendistribusikan ulang materi berhak cipta pihak ketiga sebagai katalog `public` atau membundel gambar/file mentah ke dalam APK maupun repositori.
5. **Status lapisan teks PDF:** belum diperiksa secara otomatis karena paket pembaca PDF (`pypdf` / `pymupdf` / `pdfplumber` / `pdfminer`) belum terpasang di lingkungan Python saat ini. Tidak ada OCR massal yang dijalankan tanpa persetujuan pengguna.

## 3. Sumber konten alternatif yang diajukan (untuk dipilih di T0)

| Sumber | Cakupan | Lisensi (hasil pemeriksaan resmi) | Kewajiban / catatan | Status |
|---|---|---|---|---|
| **NIKL Korean Learners' Dictionary** (`krdict.korean.go.kr`) | Kosakata dasar–menengah, definisi, contoh teks | **CC BY-SA 2.0 KR** (untuk data teks) | Wajib mencantumkan atribusi National Institute of Korean Language & tautan sumber; turunan mengikuti ShareAlike; file audio/multimedia dikecualikan dari CC BY-SA | Proposed |
| **Kengdic** (`github.com/garfieldnate/kengdic`) | Entri kamus Korea–Inggris (`kengdic_2011.tsv`) | **Dual: MPL 2.0 atau LGPL-2.0+** | Pilih salah satu lisensi dan sertakan teks lisensi di repo jika dipakai sebagai seed | Proposed |
| **Konten buatan sendiri / impor pribadi** | Kalimat contoh, catatan tata bahasa, latihan TOPIK buatan sendiri | Milik pengguna sendiri | Aman penuh tanpa kewajiban atribusi pihak ketiga | Approved |
