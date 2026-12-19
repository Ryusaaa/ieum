---
trigger: glob
globs: app/lib/**/*.dart
description: Aturan layout, token, dan gerak untuk UI Flutter Ieum
---

# Ieum: layout dan gerak

- Warna, spasi, radius, durasi, kurva hanya dari token. Tidak ada literal.
- Semua layar memakai kerangka layar bersama; semua dialog, lembar bawah, toast lewat komponen bersama.
- Target sentuh minimal 48x48 dp, jarak minimal 8 dp.
- Gerak: durasi dari token (micro 100-150, small 200-250, medium 300-400, large 450-500 ms); keluar lebih pendek dari masuk; tanpa gerak dekoratif di sesi TOPIK fullscreen.
- Semua animasi kustom lewat pembungkus kurangi-animasi; hormati disableAnimations dan reduceMotion.
- Animasikan transform dan opasitas; jangan pakai widget Opacity pada animasi; hindari klip dan saveLayer saat animasi.
- 3D hanya Avatar dan Voxel Room; satu Scene aktif; poster 2D dulu.
- Kode tanpa komentar, modular, dapat dipakai ulang. Setiap perubahan disertai tes.
