# ieum_app

Aplikasi Flutter untuk **Ieum (이음)** — platform belajar bahasa Korea dan persiapan TOPIK berbasis desain **Voxel Living Diorama**.

Dokumentasi proyek utama, arsitektur menyeluruh, daftar fitur, lisensi (`MIT`, © 2026 Ryusaaa), dan panduan rilis tersedia di [../README.md](../README.md).

## Perintah Cepat

```powershell
flutter pub get
dart format --output=none --set-exit-if-changed lib test
flutter analyze --no-fatal-infos
flutter test
flutter run --dart-define=IEUM_API_URL=http://127.0.0.1:8080
```

## Build APK

```powershell
flutter build apk --debug
flutter build apk --release
```
