---
name: ieum-motion-system
description: Cara menambah animasi dan komponen UI Ieum sesuai token gerak, kalibrasi FPS sprite/voxel, dan aturan performa.
---

# Ieum Motion System

Gunakan skill ini saat menambah atau mengubah animasi, transisi, dialog, atau lembar bawah di `app/lib/`.

## Aturan Wajib
1. Ambil durasi dan kurva dari token (`IeumMotionTokens` / `IeumMotion`), bukan `Duration(milliseconds: ...)` atau `Curves.*` literal di widget. Transisi halaman berada di rentang 220–260 ms dan seluruh animasi berbasis waktu, bukan hitungan frame.
2. Pisahkan *sprite frame step* (2–12 FPS crisp di `V04SpriteManifest` dan 1× native di `scene.json`, tanpa alpha cross-fade *ghosting*) dari gerak spasial 60/120 Hz.
3. Widget dengan `Ticker` kustom wajib memeriksa `TickerMode.valuesOf(context).enabled` agar animasi berhenti otomatis saat tidak terlihat, dan memperbarui `CustomPainter(repaint: ...)` tanpa memanggil `setState` tiap tick.
4. Animasikan `Transform` dan `FadeTransition`/`AnimatedOpacity` — hindari widget `Opacity(...)`, clipping berlebih, atau `saveLayer()` di area beranimasi.
5. Sesi TOPIK fullscreen tidak boleh memiliki gerak dekoratif, 3D, atau konfeti.
6. Dialog, popup, dan lembar bawah harus memakai komponen bersama (`showPracticeFeedbackPopup`, `showIeumPopupDialog`, `showIeumDialog`, `showIeumSheet`), bukan `showDialog` atau `showModalBottomSheet` mentah.
