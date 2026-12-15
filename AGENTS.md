# AGENTS.md — instruksi untuk agent code (Ieum)

Salin sebagai `CLAUDE.md` jika agent Anda membaca nama itu. Baca file ini lebih dulu, lalu dokumen di `docs/` sesuai urutan di bawah.

## Tujuan saat ini

Membangun identitas visual dan sistem aset voxel untuk Ieum (이음), aplikasi belajar bahasa Korea / persiapan TOPIK. **Fase ini hanya aset dan dokumentasi.** Jangan mengerjakan backend (Go), database, atau fitur Flutter sampai pengguna meminta.

Catatan fase aplikasi: aturan pembangunan Flutter, Go, PostgreSQL, dan Docker berada di [docs/TECH_AGENTS.md](docs/TECH_AGENTS.md) dan [docs/GIT_AND_TESTING_RULES.md](docs/GIT_AND_TESTING_RULES.md).

## Urutan baca

1. `docs/DESIGN_DECISIONS.md` — apa yang sudah final dan apa yang masih terbuka
2. `docs/VOXEL_STYLE_GUIDE.md`
3. `docs/ASSET_SPECIFICATION.md`
4. `docs/ASSET_PIPELINE.md` dan `docs/ASSET_INVENTORY.md`
5. `docs/_context/IEUM_DESIGN_HANDOFF_PROMPT.md` — brief asli lengkap (tahap A-E, kriteria penerimaan)

## Aturan keras

- Jangan mengubah keputusan berstatus `Approved` tanpa menjelaskan dampaknya dan meminta persetujuan.
- Status hanya empat: `Proposed`, `In Progress`, `Approved`, `Deprecated`. Jangan menandai `Approved` sebelum pengguna menyetujui.
- Jangan menyatakan file sudah dibuat atau diuji bila belum. Setelah merender, lihat hasilnya (buka gambar) sebelum melapor.
- Aset lama (ikon dua cincin, avatar manhwa 60-an layer SVG) berstatus `Deprecated`: simpan di `assets/_archive_deprecated/`, jangan hapus.
- Jangan meniru Minecraft atau aset berhak cipta; jangan memakai gaya manhwa, anime, chibi, atau flat sebagai gaya utama.
- Satu checkpoint pada satu waktu. Berhenti di checkpoint dan tunggu pengguna.
- Nama file `snake_case`. Format ada di `docs/ASSET_SPECIFICATION.md`.
- Setiap aset baru: tambah baris di `docs/ASSET_INVENTORY.md`, simpan file sumber yang dapat diedit di `source_assets/`, dan perbarui `docs/DESIGN_DECISIONS.md` bila ada keputusan baru.
- Jangan menulis `assets/manifest.json` final sebelum file dan struktur folder benar-benar ada.

## Standar kode

Berlaku untuk semua kode di repositori ini (generator aset, skrip, dan nanti Flutter/Go, dengan konvensi bahasa masing-masing). Tujuan: mudah dipahami, tampak ditulis manusia, bukan keluaran AI generik.

- **Tanpa komentar.** Tidak ada komentar, banner, maupun docstring di kode. Kode menjelaskan dirinya lewat nama. Alasan desain ("mengapa") ditulis di `docs/`, bukan di kode.
- **Modular.** Satu tanggung jawab per modul dan fungsi. Pisahkan mesin render generik dari definisi aset. Pisahkan minimal: material/palet, kamera/proyeksi, rasterisasi, bayangan, ekspor, contact sheet, dan satu titik masuk CLI yang tipis. Fungsi pendek (sekitar 30 baris atau kurang).
- **Reusable.** Mesin voxel harus bisa dipakai ulang untuk ikon, avatar, dan objek dunia tanpa diubah. Scene adalah data (grid, glyph, palet), bukan logika yang ditanam di renderer.
- **Tanpa angka ajaib.** Nilai seperti ukuran kanvas, radius zona aman, dan sudut kamera adalah konstanta atau objek konfigurasi bernama, ditaruh di satu tempat.
- **Penamaan jelas.** Nama menyebut isi, tanpa singkatan samar. Hindari nama generik seperti `utils`, `helpers`, `manager`, `common`, `data`.
- **Tanpa tanda khas AI slop:** komentar yang mengulang kode, docstring boilerplate, emoji di kode atau log, log berlebihan, `try/except` lebar yang menelan error, parameter yang tidak dipakai, kode mati, abstraksi atau kelas "untuk jaga-jaga", fallback spekulatif, dan nama berimbuhan seperti `enhanced`, `advanced`, `final2`.
- **Sesederhana mungkin.** Jangan menambah lapisan, pola desain, atau dependensi yang belum dibutuhkan saat ini.
- **Konsisten.** Pakai formatter dan linter (mis. ruff untuk Python), type hints, dan dependensi dicatat di `requirements.txt`.
- **Teruji secukupnya.** Logika murni (proyeksi, bentuk glyph, fit ke zona aman) punya tes kecil. Refaktor tidak boleh mengubah hasil render: bandingkan keluaran sebelum dan sesudah.
- Dokumentasi tinggal di `docs/` dan `README.md`, bukan di dalam kode.

Catatan: `source_assets/brand/ieum_icon_voxel_gen.py` saat ini satu file besar dan masih berisi komentar serta docstring. Itu belum memenuhi standar ini dan harus direfaktor lebih dulu sebelum diubah fungsinya.

## Posisi sekarang

- Checkpoint A: selesai. Palet = dasar krem hangat + kontras indigo; tipografi = Noto Sans KR + Do Hyeon (lisensi belum diverifikasi).
- Tahap B (ikon): eksplorasi sudah dirender di `assets/brand/icon/exploration/`. **Belum lolos Checkpoint B.** Konsep B (3/4 depan) paling terbaca; ketiga konsep berisiko terbaca sebagai huruf Latin "d".
- Tahap C-E: belum dimulai.

## Langkah berikutnya (menunggu keputusan pengguna)

Perbaiki proporsi `이` pada konsep terpilih (batang lebih pendek, alas lebih kecil), buat wordmark `이음`, ekspor foreground/background/monochrome launcher, perbarui dokumen.

## Cara merender ulang ikon

```bash
pip install pillow numpy
python3 source_assets/brand/ieum_icon_voxel_gen.py assets/brand/icon/exploration
```