# Design Decisions

| ID | Keputusan | Status | Alasan / catatan |
|---|---|---|---|
| D-001 | Nama produk Ieum (이음) | Approved | Dipilih pengguna |
| D-002 | Arah visual voxel world | Approved | Menggantikan gaya manhwa |
| D-003 | Ikon harus memuat Hangul yang terbaca | Approved | Permintaan eksplisit pengguna |
| D-004 | Simbol utama ikon: huruf `이` (konsep B2) | Approved | Dipilih pengguna di Checkpoint B: konsep B2 (batang 11, jarak 2, alas pas) |
| D-005 | Palet | Approved (arah) / Proposed (nilai) | Checkpoint A: dasar krem hangat + kontras indigo. Nilai hex dan kontras WCAG belum diuji |
| D-006 | Avatar & objek runtime = render 2D WebP dari sumber voxel | Approved | Diuji di Tahap E: 18 aset runtime WebP total 282.428 byte (turun 68,6% dari PNG 898.577 byte), bebas halo |
| D-007 | Tipografi: Noto Sans KR (UI) + Do Hyeon (display) | Approved (pilihan) | Lisensi Do Hyeon diverifikasi OFL-1.1 (`source_assets/fonts/do_hyeon/OFL.txt`); Noto Sans KR belum diverifikasi |
| D-008 | Kamera ikon: 3/4 depan (`yaw 18°`, `pitch 16°`), objek dunia: isometrik | Approved (ikon) / Proposed (objek dunia) | Disetujui pengguna di Checkpoint B untuk kamera ikon |
| D-009 | Mengurangi kemiripan `이` dengan huruf Latin "d" | Approved | Disetujui varian `B2` (batang 11, jarak 2, cincin duduk di alas, alas pas tanpa tepi) |
| D-010 | Ikon dua cincin dan avatar manhwa 2D | Deprecated | Arsipkan di `assets/_archive_deprecated/`, jangan hapus |
| D-011 | Batas MVP produk | Open | Belum diputuskan |
| D-012 | Sprite avatar per layer (`512×512`, urutan z `base → outfit → expression → hair → accessory`, skema `schema_version: 1`) | Approved | Disetujui pengguna di Checkpoint C2: layer dirender dengan occluder masking agar menumpuk tanpa offset/tembus; varian warna menunggu keputusan lanjutan |
| D-013 | Pembagian aset R3: 2D voxel art untuk seluruh ikon menu, ikon aplikasi, dan ikon UI; aset 3D hanya untuk Avatar & Voxel Room | Approved | Permintaan eksplisit pengguna (19 Des 2026): ikon menu, ikon aplikasi, dan sejenisnya menggunakan 2D voxel art; `.glb` / `flutter_scene` dibatasi hanya pada Avatar dan Voxel Room |
| D-014 | Bug 3.2: terjemahan massal kosakata buku di backend (`cmd/translate-books`) + label terjemahan mesin di klien | Approved | Disetujui pemilik (19 Des 2026): `meaning_id` + `translation: "machine"` di payload JSONB, kompatibel mundur, tidak mencemari `meaningEn`/`meaningKo` |
| D-015 | Format ujian default TOPIK = Kertas (`PBT`); audio listening = TTS dari transkrip; simulasi buku berlabel Latihan/Estimasi | Approved | Disetujui pemilik (19 Des 2026) |
| D-016 | Dua tema aktif: Light & Dark (`ThemeMode.system` default, dapat dipilih di Pengaturan) dengan palet WCAG ≥ 4,5:1 | Approved | Disetujui pemilik (19 Des 2026) |
| D-017 | Visibilitas buku referensi: `public` dengan kredit sumber tertulis di `docs/BOOK_CREDITS.md` | Approved | Disetujui pemilik (19 Des 2026) |
| D-018 | Bahasa desain "blok yang menyambung" & gerak "klik" + paket `animations: 3.0.0` | Approved | Disetujui pemilik (19 Des 2026) |

## Hasil Checkpoint

- **A:** selesai. Pilihan pengguna: gabungan, dasar A (krem hangat) + kontras B (indigo), tipografi T3.
- **B:** selesai. Pilihan pengguna: ikon **B2** (`yaw 18°`, `pitch 16°`, batang 11, jarak 2, alas pas) dan wordmark `이음` (Do Hyeon).

- **C:** selesai. Disetujui pengguna: model dasar 16 voxel, 4 rambut, 4 pakaian, 4 aksesori, 5 ekspresi, 3 preset, dan tutor Ieum.
- **D:** selesai. 12 aset dunia belajar isometrik (`yaw 45°`, `pitch 32°`) dan mockup peta penggunaan pada 8 layar dibuat.
- **E:** selesai. Ekspor launcher Android 5 kepadatan (`mdpi`–`xxxhdpi`), 18 aset runtime WebP, validasi tepi alpha/halo, dan `assets/manifest.json` (40 entri).

## Riwayat

- 2026-12-15: Tahap A dan eksplorasi Tahap B awal.
- 2026-12-15: Tahap B lanjutan — refaktor mesin voxel modular (terbukti identik piksel), 3 varian proporsi konsep B (`B1`-`B3`), verifikasi lisensi OFL-1.1 Do Hyeon, dan wordmark `이음`.
- 2026-12-15: Checkpoint B disetujui — ikon B2 diekspor ke `assets/brand/icon/final/` dan wordmark `이음` disetujui.
