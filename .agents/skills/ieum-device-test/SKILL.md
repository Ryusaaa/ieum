---
name: ieum-device-test
description: Daftar langkah manual pengujian dan pengukuran performa pada perangkat Android fisik untuk Ieum.
---

# Ieum Physical Device Test Checklist

Langkah manual (jalankan hanya saat perangkat Android terhubung via ADB):

1. Pastikan perangkat terdeteksi: `adb devices`.
2. Jika menguji backend lokal: jalankan `adb reverse tcp:8080 tcp:8080` dan server Go lokal.
3. Build dan pasang mode profile untuk pengukuran performa:
   - `cd app; flutter build apk --profile`
   - `adb install -r build\app\outputs\flutter-apk\app-profile.apk`
4. Ukur cold start: `adb shell am force-stop com.ieum.ieum_app; adb shell am start -W -n com.ieum.ieum_app/.MainActivity`.
5. Uji alur utama: Login/Offline, Beranda, Belajar/Flashcard, Pustaka Buku (unduh, audio stop, terjemah real-time), TOPIK (inline setup, fullscreen, pop-up back), Tutor, Profil/Avatar, Ruang Voxel 3D, mode Kurangi Animasi, dan skala teks besar 1,5x.
