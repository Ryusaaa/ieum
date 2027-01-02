# Spesifikasi Simulasi Ujian TOPIK (Ieum)

Status dokumen: `Approved` (disetujui pengguna pada 2027-01-02 mengikuti format NIIED).
Acuan keputusan terkait: `D-015` di [DESIGN_DECISIONS.md](../DESIGN_DECISIONS.md), [CONTENT_POLICY.md](CONTENT_POLICY.md), dan [BOOK_CREDITS.md](../BOOK_CREDITS.md).

---

## 1. Tujuan & Prinsip Desain

1. Menyediakan simulasi **TOPIK I** dan **TOPIK II** yang mengikuti struktur resmi NIIED secara jujur, offline-first, dan mudah dipahami pemelajar.
2. Sesuai `D-015`, format bawaan adalah **Kertas (PBT)**, audio **듣기** menggunakan TTS perangkat (`ko-KR`) dari transkrip, dan hasil dari buku pengguna diberi label **Latihan dari Buku / Estimasi** — bukan skor resmi NIIED.
3. Tidak ada soal berhak cipta milik NIIED atau PDF referensi (`assets/components-book-reference/`) yang dibundel ke repo atau APK.

---

## 2. Struktur Ujian, Jumlah Soal, Timer & Ambang Kelulusan

### 2.1 Format Bawaan: PBT (Paper-Based Test)

#### TOPIK I (PBT)
| Urutan | Bagian | Jumlah Soal | Durasi | Skor Maksimal |
|---|---|---|---|---|
| 1 | `듣기` (Mendengar) | 30 | 40 menit | 100 |
| 2 | `읽기` (Membaca) | 40 | 60 menit | 100 |
| **Total** | | **70** | **100 menit** | **200** |

Ambang kelulusan TOPIK I (PBT):
- **Tingkat 1 (1급):** `>= 80`
- **Tingkat 2 (2급):** `>= 140`

#### TOPIK II (PBT)
| Urutan | Sesi Ujian | Bagian | Jumlah Soal | Durasi | Skor Maksimal |
|---|---|---|---|---|---|
| 1 | Sesi 1 | `듣기` (Mendengar) | 50 | 60 menit | 100 |
| 2 | Sesi 1 | `쓰기` (Menulis) | 4 (No. 51–54) | 50 menit | 100 |
| 3 | Sesi 2 | `읽기` (Membaca) | 50 | 70 menit | 100 |
| **Total** | | | **104** | **180 menit** | **300** |

Ambang kelulusan TOPIK II (PBT):
- **Tingkat 3 (3급):** `>= 120`
- **Tingkat 4 (4급):** `>= 150`
- **Tingkat 5 (5급):** `>= 190`
- **Tingkat 6 (6급):** `>= 230`

> **Catatan kesenjangan implementasi saat ini:** `TopikExamFormats.pbtTopik2` di `app/lib/domain/topik_scoring_engine.dart` masih mengurutkan `[listening, reading, writing]`. Saat implementasi nanti, urutan bagian TOPIK II harus diselaraskan ke urutan resmi `[listening, writing, reading]`.

### 2.2 Format Sekunder (Opsional): iBT

Tanggal verifikasi spesifikasi: `2026-12-18`.

| Tingkat | Bagian & Jumlah Soal | Durasi per Bagian | Skor Maksimal | Ambang Tingkat |
|---|---|---|---|---|
| **TOPIK I (iBT)** | `듣기` (26) + `읽기` (26) | 30 mnt + 40 mnt (total 70 mnt) | 400 (200 + 200) | Lv.1 `>= 121`, Lv.2 `>= 236` |
| **TOPIK II (iBT)** | `듣기` (30) + `쓰기` (3) + `읽기` (30) | 35 mnt + 50 mnt + 40 mnt (total 125 mnt) | 600 (200 × 3) | Lv.3 `>= 191`, Lv.4 `>= 291`, Lv.5 `>= 361`, Lv.6 `>= 431` |

---

## 3. Mode Sesi, Timer & Aturan Audio `듣기`

### 3.1 Perbandingan Mode

| Aspek | Simulasi Penuh | Simulasi Ringkas (Proporsional) | Latihan |
|---|---|---|---|
| Kapan aktif | Bank soal memenuhi jumlah resmi (`70` / `104`) | Bank soal tersedia `<` jumlah resmi | Dipilih pengguna (5/10/20/40 soal) |
| Label UI | `Simulasi TOPIK I/II` | `Simulasi Ringkas (Proporsional)` | `Latihan TOPIK` |
| Timer | Penuh sesuai tabel PBT/iBT, **per bagian** | Proporsional terhadap rasio jumlah soal tersedia (min. 1 mnt/bagian) | Opsional (dapat dijeda) |
| Jeda & Umpan Balik Langsung | Tidak boleh dijeda; umpan balik hanya setelah selesai | Tidak boleh dijeda; umpan balik hanya setelah selesai | Boleh dijeda; umpan balik langsung opsional |
| Putar Ulang Audio `듣기` | Maks **2× per soal**; transkrip disembunyikan selama ujian | Maks **2× per soal**; transkrip disembunyikan selama ujian | Bebas; transkrip dapat dibuka |

### 3.2 Aturan Timer & Persistensi Sesi

1. Timer berjalan **per bagian** (khusus mode Simulasi), memakai timestamp `deadline_epoch_ms` agar tetap akurat jika aplikasi masuk background atau di-restart.
2. Saat waktu suatu bagian habis: jawaban bagian tersebut dikunci dan sesi otomatis berpindah ke bagian berikutnya (`auto-advance`), atau otomatis submit bila sudah di bagian terakhir.
3. Peringatan visual halus muncul pada sisa waktu **5 menit** dan **1 menit** tanpa mengganggu fokus membaca soal.
4. Sesi yang belum selesai tersimpan di `SharedPreferences` (`ieum_topik_active_session_v1`) agar pengguna dapat melanjutkan bila aplikasi tertutup tidak sengaja.

### 3.3 Aturan Audio `듣기`

1. Sumber audio adalah TTS perangkat (`ko-KR`) yang membacakan `speechScript` tiap soal `듣기`.
2. Di mode Simulasi, setiap soal dibatasi maksimal **2× putar** (`0/2`, `1/2`, `2/2`) untuk menjaga keadilan waktu sembari tetap memberi toleransi terhadap kejelasan TTS perangkat.
3. Teks transkrip (`speechScript`) disembunyikan selama simulasi berlangsung dan baru ditampilkan di layar **Pembahasan** setelah seluruh simulasi selesai.
4. Jika perangkat tidak memiliki suara `ko-KR`, aplikasi menampilkan pemberitahuan sebelum simulasi dimulai dan menawarkan transkrip darurat atau beralih ke bagian `읽기`.

---

## 4. Spesifikasi Bagian `쓰기` (TOPIK II No. 51–54)

### 4.1 Struktur 4 Butir Resmi

| Nomor | Jenis Tugas | Target Panjang | Bobot Resmi (PBT) |
|---|---|---|---|
| **51** | Melengkapi kalimat formal/semi-formal (situasi praktis) | 1–2 frasa/klausa | 10 poin |
| **52** | Melengkapi kalimat penjelasan singkat | 1–2 klausa | 10 poin |
| **53** | Uraian informasi grafik/tabel/diagram | 200–300 karakter Hangul | 30 poin |
| **54** | Esai argumentatif/ekspositori | 600–700 karakter Hangul | 50 poin |

### 4.2 Mekanisme Penilaian `쓰기`

1. **Penilaian Mandiri Terstruktur (Utama — Offline & Gratis):**
   - Pengguna menulis jawaban di kotak teks dengan penghitung karakter Hangul langsung (`200–300자`, `600–700자`).
   - Setelah submit, aplikasi menampilkan jawaban contoh/poin kunci dan **rubrik 4 kriteria** (Kesesuaian Tugas, Organisasi, Kosakata & Tata Bahasa, Panjang Karakter) yang memetakan hasil ke rentang skor `writingSelfScoreMin..writingSelfScoreMax` (0–100 PBT / 0–200 iBT).
2. **Evaluasi AI Tutor (Opsional — Online):**
   - Jika pengguna online dan memilih evaluasi AI, draf dikirim ke Tutor AI untuk umpan balik tata bahasa, kohesi, dan estimasi rentang skor.
   - Menggunakan kuota Tutor AI dan wajib menampilkan label **"Estimasi Latihan — bukan skor resmi NIIED"**.

---

## 5. Aturan Penilaian, Bobot & Kesiapan TOPIK

1. **Bobot Butir Pilihan Ganda (`듣기` & `읽기`):**
   - Jika seluruh soal di bagian tersebut memiliki `pointWeight` eksplisit (mis. 2/3/4 poin per soal sesuai distribusi NIIED), skor dihitung berdasarkan rasio bobot ternormalisasi ke `maxPoints` (`100` PBT / `200` iBT).
   - Jika tidak semua soal memiliki `pointWeight`, skor dihitung merata (`maxPoints / scorableCount`) dan `usesEstimatedWeights = true`.
2. **Soal Tanpa Kunci Jawaban (`unkeyedCount`):**
   - Soal tanpa kunci valid (`correctIndex == -1`) tidak dihitung ke dalam penyebut maupun pembilang skor dan dilaporkan transparan di ringkasan hasil.
3. **Penentuan Estimasi Tingkat (`resolveLevel`):**
   - Estimasi tingkat (`1–2` untuk TOPIK I, `3–6` untuk TOPIK II) hanya ditampilkan bila **seluruh bagian wajib** pada format tersebut terisi (`allRequiredSectionsCompleted == true`).
   - Jika bagian `쓰기` menghasilkan rentang skor, estimasi tingkat ditampilkan sebagai rentang (mis. `Tingkat 3–4`).
4. **Indikator Kesiapan (`TopikReadinessEvaluator`):**
   - Menggunakan rata-rata berbobot kronologis (percobaan terbaru memiliki bobot lebih besar).
   - Minimal **3 percobaan** untuk menampilkan angka tunggal; untuk `1–2` percobaan ditampilkan dalam rentang `±10%`.
   - Seluruh riwayat simulasi tersimpan per akun di `ProgressStore` (`ieum.topik.history.v1.<accountKey>`).

---

## 6. Sumber Soal & Kepatuhan Kebijakan Konten

Mengacu pada [CONTENT_POLICY.md](CONTENT_POLICY.md):

1. **Tier 1 — Bank Soal Bawaan Ieum (`own_work`, `public`):**
   - Soal orisinal buatan tim/pengembang Ieum dalam format JSON tervalidasi.
   - Setiap butir memuat: `id`, `tier` (`topik_1` / `topik_2`), `section` (`listening` / `reading` / `writing`), `item_number`, `prompt` (+ variasi `en`/`ko` bila perlu), `speech_script` (wajib untuk `listening`), `options` (4 opsi untuk PG), `correct_index`, `point_weight`, `rubric` (untuk `writing`), serta `explanation` (`id`/`en`/`ko`).
2. **Tier 2 — Impor Buku Pribadi Pengguna (`private`):**
   - Buku berstatus `private` diunduh oleh pemilik akun dan diadaptasi secara lokal oleh `TopikContentAdapter` (`soal_pilihan`, `soal_tata_bahasa`, `teks_bacaan`, `kartu_kosakata`).
   - Setiap sesi yang menggunakan sumber buku wajib menampilkan badge **"Latihan dari Buku / Estimasi"**.
3. **Larangan Keras:**
   - Dilarang memasukkan PDF buku referensi (`assets/components-book-reference/`), soal resmi NIIED berhak cipta, atau hasil ekstraksi buku pihak ketiga ke repositori publik maupun paket APK.

---

## 7. Keputusan Terbuka (Menunggu Persetujuan Sebelum Koding)

Mohon konfirmasi atau revisi 4 poin berikut sebelum implementasi kode dimulai:

1. **Urutan bagian TOPIK II & timer per bagian:** Menyelaraskan urutan TOPIK II ke resmi **`듣기 → 쓰기 → 읽기`** dengan timer terpisah per bagian dan *auto-advance* saat waktu bagian habis.
2. **Batas putar TTS `듣기`:** Pada mode Simulasi, audio TTS dibatasi maksimal **2× per soal** dengan transkrip tersembunyi hingga simulasi selesai.
3. **Penilaian `쓰기` TOPIK II:** Menggunakan **rubrik penilaian mandiri terstruktur** (offline) sebagai jalur utama, ditambah opsi evaluasi AI Tutor (online, memakai kuota Tutor) dengan label estimasi latihan.
4. **Simulasi Ringkas (Proporsional):** Bila jumlah soal tersedia belum mencapai `70` (TOPIK I) atau `104` (TOPIK II), sesi otomatis diberi label **Simulasi Ringkas (Proporsional)** dengan timer proporsional agar pengguna tidak mengira sedang mengerjakan ujian penuh.
