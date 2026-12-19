# Laporan Tahap R3 & R4 — Ieum Redesign

Status dokumen: `Proposed` (menunggu review & testing akhir di perangkat fisik oleh pengguna).

## 1. Pembagian Aset 3D vs 2D (`D-013`)

Sesuai keputusan pengguna (`19 Des 2026`), aset **3D (`.glb` / `flutter_scene`)** dibatasi hanya untuk **Avatar** dan **Voxel Room**. Seluruh ikon menu, ikon aplikasi, dan elemen UI memakai **2D Voxel Art**.

| Layar / Komponen | Aset 3D (`flutter_scene`) | Aset 2D Voxel Art |
|---|---|---|
| Dashboard (`DashboardScreen`) | `DashboardVoxelShowcase` (Avatar + panggung Room) | `ui.icon.menu_library`, `ui.icon.settings`, `ui.icon.flame`, tile jalur Hangul/Kosakata/TOPIK |
| Ruang Voxel (`VoxelRoomScreen`) | `Voxel3DStage` (Ruang belajar 3D + Avatar & Tutor) | Kontrol & ikon UI 2D |
| Profil & Editor Avatar | Pratinjau Avatar | Layer sprite 2D `512×512` (`base → outfit → expression → hair → accessory`) |
| Bottom Navigation (`IeumBottomNav`) | Tidak ada | `ui.icon.nav_home`, `nav_study`, `nav_topik`, `nav_tutor`, `nav_profile` (`128×128` WebP, `cacheWidth: 96`) |
| Pustaka Buku & Studi Buku | Tidak ada | Ikon 2D + kontrol audio & terjemahan real-time |
| Latihan TOPIK & Simulasi | Tidak ada | Ikon 2D + popup umpan balik teranimasi |
| Flashcard / Kosakata & Hangul | Tidak ada | Avatar 2D + ikon 2D |

## 2. Ukuran Aset R3 (Ikon Menu 2D Voxel Art)

Diproduksi melalui `source_assets/render_r3_menu_icons.py` (`128×128` px, palet R1 `BrandColors`):

- `ui_icon_nav_home.webp`: 4.012 byte (`png`: 12.315 B)
- `ui_icon_nav_study.webp`: 3.208 byte (`png`: 9.859 B)
- `ui_icon_nav_topik.webp`: 2.582 byte (`png`: 7.154 B)
- `ui_icon_nav_tutor.webp`: 2.422 byte (`png`: 7.314 B)
- `ui_icon_nav_profile.webp`: 3.138 byte (`png`: 9.494 B)
- `ui_icon_menu_library.webp`: 2.550 byte (`png`: 8.666 B)
- `ui_icon_menu_hangul.webp`: 3.182 byte (`png`: 6.921 B)
- `ui_icon_menu_grammar.webp`: 3.036 byte (`png`: 9.227 B)
- `ui_icon_menu_room.webp`: 3.094 byte (`png`: 10.337 B)
- `ui_icon_menu_translate.webp`: 2.478 byte (`png`: 7.852 B)
- **Total tambahan aset runtime (10 file WebP):** **29.702 byte (~29,0 KiB)** dibanding baseline `docs/BASELINE.md` (`61,34 MiB` universal APK).

Contact sheet verifikasi visual: `assets/ui/icons/r3_menu_icons_contact_sheet.png`.

## 3. Poles Performa (R4) & Penjaga Otomatis

- `IeumBottomNav` membungkus animasi indikator geser di dalam `RepaintBoundary` dan mendekode ikon pada `cacheWidth: 96, cacheHeight: 96`.
- `DashboardScreen` mendekode ikon menu 2D dengan `cacheWidth: 128, cacheHeight: 128`.
- Guard test (`app/test/r3_r4_redesign_guard_test.dart`) memastikan seluruh 10 ikon tersedia `< 16 KB` dan **tidak ada** referensi `flutter_scene` / `Voxel3DStage` / `DashboardVoxelShowcase` di `practice/`, `content/`, `settings/`, maupun `IeumBottomNav`.

## 4. Hasil Pemeriksaan Nyata

- `python -m pytest source_assets/tests/ -v`: **14/14 lulus** (`3,23s`).
- `dart format`: **0 perubahan** pada file R3/R4 setelah format.
- `dart analyze` pada file yang diubah: **0 error, 0 warning**.
- `flutter test` (suite penuh): **86/86 lulus** (`51s`).

## 5. Belum Diperiksa (Ditunda Sesuai Arahan Pengguna)

- Pengukuran cold start & frame time `--profile` serta uji end-to-end langsung di perangkat Android fisik akan dijalankan bersama pengguna setelah seluruh tahapan selesai.
