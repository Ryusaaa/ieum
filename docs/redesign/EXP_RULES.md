# Aturan Pemberian EXP Ieum (`ExpPolicy`)

Sumber kebenaran tunggal di kode: `app/lib/domain/exp_policy.dart`.

| Event (`ExpAwardEvent`) | EXP | Lokasi Pemanggil | Tampil di Popup Latihan? |
|---|---|---|---|
| `srsReviewGood` | +10 | `LessonPracticeScreen._gradeCard` (saat `grade >= 3`) | Tidak |
| `quizCorrect` | 0 | `LessonPracticeScreen._selectQuizOption` (nilai akhir tetap lewat `_gradeCard` agar tidak dobel) | Tidak (`expAwarded: 0`) |
| `grammarDrillCorrect` | +5 | `GrammarStudioScreen._selectAnswer` (maksimal 1x per unit) | — |
| `hangulStrokeComplete` | +5 | `HangulScreen._checkStroke` & `HangulReinforcementScreen` | — |
| `dailyQuestClaim` | +25 | `DashboardScreen` (saat peti Daily Quest dibuka) | — |
