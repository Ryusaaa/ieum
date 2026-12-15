# Voxel Style Guide

Status dokumen: Proposed. Nilai belum diuji pada render nyata kecuali bagian yang ditandai "diuji".

## 1. Kamera

| Objek | Kamera | Status |
|---|---|---|
| Lingkungan, objek belajar, tile Hangul | Isometrik ortografik (yaw 45°, pitch ±30-35°) | Proposed |
| Karakter avatar dan tutor | Tampak depan, putar 15-20° (3/4 ringan), ortografik | Proposed |
| Ikon aplikasi | 3/4 depan, yaw ≈18°, pitch ≈16° | Approved (Checkpoint B) — diuji di Tahap B: isometrik murni (yaw 45°) menekan glyph dan menutup lubang cincin pada 48 px |

Satu kamera per kategori. Tanpa perspektif atau lensa lebar.

## 2. Unit voxel

- 1 voxel = 1 unit; semua objek kelipatan bulat. Pengecualian detail mata/mulut karakter pada 1/2 unit harus ditandai.
- Karakter: tinggi 16 voxel, kepala 6×6×6, badan 6×4×6, kaki 6×3×4 (Proposed).
- Objek belajar (buku, kartu): sisi terpanjang 6-10 voxel.
- Tile Hangul: 8×8 voxel, tebal 2.
- Glyph ikon `이`: cincin 10×10 duduk di alas, batang 2×11, jarak 2, tebal 3, alas pas tanpa tepi (Approved di Checkpoint B, varian B2).

## 3. Pencahayaan dan bayangan

- Satu cahaya utama dari kiri-atas depan.
- Tiga nilai bidang: atas paling terang, kiri sedang, kanan paling gelap.
- Bayangan jatuh ke kanan-bawah, lembut, opasitas ±20%.
- Tanpa specular, tanpa glow.

## 4. Material dan detail

- Matte; tanpa kilap plastik atau tekstur noise.
- Garis tepi antarkubus: tipis, satu nada lebih gelap dari bidangnya (dipakai di generator ikon).
- Maksimal 3 warna utama + 1 aksen per objek. Siluet harus terbaca pada 48 px.
- Tanpa dekorasi yang tidak berfungsi.

## 5. Render

Latar transparan untuk aset, margin aman 8%, anti-alias aktif, tanpa halo (pemeriksaan halo belum dilakukan).

## 6. Hindari

Meniru Minecraft atau aset game tertentu; gaya manhwa, anime, chibi, flat sebagai gaya utama; gradien ungu-biru generik, glow, outline acak, tekstur berisik.
