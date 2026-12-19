# Bahasa Desain Ieum (`DESIGN_LANGUAGE.md`)

Status: `Approved` (keputusan pemilik 19 Des 2026)

## 1. Motif Khas: "Blok yang Menyambung"
Nama **이음 (Ieum)** berarti *penghubung*. Hangul membentuk blok suku kata dari huruf-hurufnya, dan identitas visual Ieum dibangun dari **blok voxel tanah liat matte yang saling mengait**:
- **Indikator kemajuan (`IeumConnectingProgress`):** rangkaian blok berjarak sambungan (`connector joints`) yang menyala berurutan.
- **Permukaan & warna:** palet *paper & ink* (`#E6DCC6` / `#2B3552` untuk Terang, `#1F2535` / `#EFE8D6` untuk Gelap) dengan aksen maksimal satu per layar (`clay` `#8F4A33`).
- **Aset 3D vs 2D (`D-013`):** 3D (`.glb` / `flutter_scene`) hanya untuk Avatar & Voxel Room; seluruh ikon menu dan UI memakai 2D Voxel Art (`assets/ui/icons/`).

## 2. Bahasa Gerak: "Klik"
- Token durasi di `IeumMotion`: `micro` (`120 ms`), `small` (`220 ms`), `medium` (`320 ms`), `large` (`450 ms`), `reward` (`700 ms`), `exitMicro` (`90 ms`), `exitMedium` (`220 ms`).
- Kurva khas `IeumMotion.click` (`Cubic(0.2, 0.9, 0.25, 1.0)`), `enter` (`Easing.emphasizedDecelerate`), `exit` (`Easing.emphasizedAccelerate`).
- Transisi rute memakai `animations` (`FadeThroughTransition` untuk 5 tab utama, `SharedAxisTransition` untuk halaman anak).
- Seluruh animasi menghormati `MediaQuery.disableAnimations` dan sakelar *Kurangi animasi* di Pengaturan (`IeumMotion.resolve`).
- Sesi TOPIK fullscreen bebas dari gerak dekoratif dan bebas 3D.
