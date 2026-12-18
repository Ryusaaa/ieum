# Baseline Performa & Ukuran — Ieum (`v0.2.3+5`)

Status dokumen: `In Progress` (diukur pada tahap **R0** sebelum perubahan kode redesign; menjadi pembanding wajib untuk R1–R4).

- **Tanggal pengukuran:** 2026-12-17
- **Commit dasar (`main`):** `82d97a0` (`v0.2.3+5`)
- **Lingkungan host:** Windows 11 26H2, PowerShell, Flutter `3.50.3` (stable), Dart `3.14.3`
- **Status perangkat fisik saat audit R0:** `adb devices` kosong (tidak ada perangkat Android fisik maupun emulator yang terhubung saat sesi R0 dijalankan). Metrik runtime perangkat (cold start & frame time mode `--profile`) dicatat jujur sebagai **belum terukur di perangkat pada sesi R0** dan wajib dilengkapi begitu perangkat Android tersambung sebelum klaim peningkatan frame time dibuat.

---

## 1. Ukuran Artefak Build (`app-release.apk`)

Sumber pengukuran: `app/build/app/outputs/flutter-apk/app-release.apk` (universal/fat release APK dengan font tree-shaking aktif).

| Metrik | Nilai Terukur | Catatan |
|---|---|---|
| Total ukuran `app-release.apk` | **64.322.814 byte (61,34 MiB)** | Universal APK (3 ABI sekaligus) |
| `lib/x86_64/` (4 file `.so`) | 20,13 MiB terkompresi (20,13 MiB raw) | Hanya dipakai emulator x86_64 |
| `lib/arm64-v8a/` (4 file `.so`) | 18,77 MiB terkompresi (18,77 MiB raw) | Perangkat Android fisik modern |
| `lib/armeabi-v7a/` (4 file `.so`) | 17,06 MiB terkompresi (17,06 MiB raw) | Perangkat Android 32-bit lama |
| `flutter_assets` — font, shader Impeller/GPU, manifest (17 file) | 2,79 MiB terkompresi (8,92 MiB raw) | Termasuk shader bundle `flutter_scene` |
| `flutter_assets` — aset 2D, brand, SFX, background (71 file) | 1,32 MiB terkompresi (1,84 MiB raw) | WebP karakter, objek dunia, audio SFX |
| `classes.dex` (1 file) | 0,41 MiB terkompresi (0,87 MiB raw) | Kode Kotlin/Java plugin Android |
| `flutter_assets/assets/sprites/` (13 file) | 0,24 MiB terkompresi (0,24 MiB raw) | 12 sprite sheet `.webp` + JSON manifest |
| `flutter_assets/flutter_scene_generated/` (21 file) | **0,05 MiB terkompresi (0,13 MiB raw)** | 20 file `.fsceneb` hasil build hook + manifest |
| `flutter_assets/assets/models_3d/` (21 file) | **0,04 MiB terkompresi (0,24 MiB raw)** | 20 file `.glb` mentah + JSON manifest (duplikat dengan `.fsceneb`) |
| Meta/resource APK lainnya (367 file) | 0,34 MiB terkompresi (0,45 MiB raw) | Android resources, signature, manifest |

### Temuan Baseline Ukuran
1. **Duplikasi bundel 3D (`.glb` + `.fsceneb`):** Kedua format ikut masuk ke APK (`0,24 MiB` raw `.glb` + `0,13 MiB` raw `.fsceneb`), padahal runtime saat ini hanya membaca `.glb` mentah.
2. **Buku referensi (`assets/components-book-reference/`, 487,03 MiB):** **0 byte** masuk ke APK maupun Git (terbukti tidak terdaftar di `app/pubspec.yaml` dan diabaikan oleh `.gitignore`).

---

## 2. Waktu Mulai Dingin & Frame Time Mode Profile

| Metrik | Layar | Nilai R0 | Status Pengukuran |
|---|---|---|---|
| Cold start (`am start -W` / time-to-initial-display) | Boot → Auth/Dashboard | **Belum diukur** | `adb devices` kosong saat audit R0 |
| Frame build / raster time (p50 / p95, `--profile`) | `DashboardScreen` (dengan `DashboardVoxelShowcase` 3D) | **Belum diukur** | `adb devices` kosong saat audit R0 |
| Frame build / raster time (p50 / p95, `--profile`) | `TopikPracticeScreen` (tanpa 3D) | **Belum diukur** | `adb devices` kosong saat audit R0 |
| Waktu parse model 3D saat masuk Dashboard | 6 model `.glb` via `Node.fromGlbBytes` | ~6 model diurai runtime di UI isolate | Terverifikasi dari logcat sesi sebelumnya (`Unpacking glTF`); latensi ms belum diprofilkan di `--profile` |

### Prosedur Pengukuran Perangkat (Saat HP Android Terhubung)
Jalankan perintah berikut di PowerShell sebelum perubahan R3/R4 diklaim lebih cepat:

```powershell
cd D:\ngoding\ieum\app
flutter build apk --profile
adb install -r build\app\outputs\flutter-apk\app-profile.apk
adb shell am force-stop com.ieum.ieum_app
adb shell am start -W -n com.ieum.ieum_app/.MainActivity
```

Untuk frame timing (`p50` / `p95` build & raster), jalankan `flutter run --profile -d <device_id>` dan rekam `FrameTiming` (`SchedulerBinding.instance.addTimingsCallback`) selama 10 detik orbit di Dashboard dan 10 detik navigasi soal di TOPIK.

---

## 3. Baseline Kualitas & Suite Pengujian

| Pemeriksaan | Hasil pada `82d97a0` |
|---|---|
| `dart format --output=none --set-exit-if-changed .` | Lulus (`94` file, `0` perubahan, `2,97s`) |
| `flutter analyze --no-fatal-infos` | Lulus (`0` error, `0` warning; `62` info: `60` depresiasi `package:flutter/material.dart` Flutter 3.50 + `2` `depend_on_referenced_packages` pada `hooks` & `vector_math`) |
| `flutter test` (`app/test/`) | Lulus (`50/50` tes lulus dalam `63s`) |
| `python -m pytest source_assets/tests/ -v` | Lulus (`8/8` tes lulus) |
