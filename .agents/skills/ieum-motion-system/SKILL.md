---
name: ieum-motion-system
description: Cara menambah animasi dan komponen UI Ieum sesuai token gerak, pembungkus kurangi-animasi, dan aturan performa.
---

# Ieum Motion System

Gunakan skill ini saat menambah atau mengubah animasi, transisi, dialog, atau lembar bawah di `app/lib/`.

## Aturan Wajib
1. Ambil durasi dan kurva dari token (`IeumMotionTokens` / `IeumMotion`), bukan `Duration(milliseconds: ...)` atau `Curves.*` literal di widget.
2. Bungkus animasi kustom dengan `MotionScope.of(context).reduceMotion` (yang juga memeriksa `MediaQuery.disableAnimations` dan pengaturan pengguna) sehingga durasi menjadi `Duration.zero` atau fade silang singkat.
3. Animasikan `Transform` dan `FadeTransition`/`AnimatedOpacity` — hindari widget `Opacity(...)`, clipping, atau `saveLayer()` di area beranimasi.
4. Sesi TOPIK fullscreen tidak boleh memiliki gerak dekoratif, 3D, atau konfeti.
5. Dialog, popup, dan lembar bawah harus memakai komponen bersama (`showPracticeFeedbackPopup`, `showIeumPopupDialog`, dll.), bukan `showDialog` atau `showModalBottomSheet` mentah.
