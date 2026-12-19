# Peta Alur & Ketukan (`FLOW_MAP.md`)

## Perbandingan Baseline O0 vs Sesudah Overhaul

| Aksi Inti | Alur O0 | Ketukan O0 | Alur O2–O3 | Ketukan Sekarang |
|---|---|---|---|---|
| 1. Lanjut belajar | `/home` → *Lanjut Belajar* → `/flashcards` | 1 | `/home` → *Lanjut Belajar* → `/flashcards` | **1** |
| 2. Buka Flashcard | `/home` → tab *Belajar* → `/flashcards` | 1 | `/home` → tab *Belajar* (`FadeThrough`) → `/flashcards` | **1** |
| 3. Mulai latihan TOPIK | `/home` → tab *TOPIK* → *Mulai latihan* → *Mulai* | 3 (atau 2 lewat *Ulangi terakhir*) | `/home` → tab *TOPIK* → *Ulangi terakhir* (atau sheet inline) | **2** (*Ulangi terakhir*) / **3** (custom) |
| 4. Buka Tutor | `/home` → tab *Tutor* → `/tutor` | 1 | `/home` → tab *Tutor* (`FadeThrough`) → `/tutor` | **1** |
| 5. Buka Buku | `/home` → *Pustaka Buku* → `/library` → pilih buku | 2 | `/home` → *Pustaka Buku* → `/library` → pilih buku | **2** |

## Kerangka & Komponen Bersama
- `IeumScreen` (`app/lib/core/widgets/ieum_screen.dart`): kerangka aman, header panggung, area gulir, dan bilah aksi bawah di zona jempol.
- `IeumLoadingSkeleton`, `IeumEmptyState`, `IeumErrorState`, `IeumOfflineBanner` (`app/lib/core/widgets/ieum_state_views.dart`).
- `showIeumDialog`, `showIeumBottomSheet`, `showIeumToast` (`app/lib/core/widgets/ieum_dialog.dart`).
