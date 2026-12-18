import 'package:flutter/material.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/core/widgets/pressable_block.dart';
import 'package:ieum_app/core/widgets/voxel_button.dart';
import 'package:ieum_app/domain/topik_scoring_engine.dart';
import 'package:ieum_app/domain/topik_session.dart';

class TopikResultView extends StatelessWidget {
  const TopikResultView({
    super.key,
    required this.evaluation,
    required this.readiness,
    required this.writingSelfMin,
    required this.writingSelfMax,
    required this.onWritingRangeChanged,
    required this.onReviewQuestions,
    required this.onBackToTopik,
  });

  final TopikExamEvaluation evaluation;
  final TopikReadinessResult readiness;
  final double? writingSelfMin;
  final double? writingSelfMax;
  final void Function(double minScore, double maxScore) onWritingRangeChanged;
  final VoidCallback onReviewQuestions;
  final VoidCallback onBackToTopik;

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    final textTheme = Theme.of(context).textTheme;
    final format = evaluation.format;
    final writingSpec = format.specFor(TopikSection.writing);

    return ListView(
      padding: const EdgeInsets.all(IeumSpace.m),
      children: [
        PressableBlock(
          padding: const EdgeInsets.all(IeumSpace.m),
          backgroundColor: tokens.surface,
          borderColor: tokens.border,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: IeumSpace.s,
                runSpacing: IeumSpace.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: IeumSpace.s,
                      vertical: IeumSpace.xs,
                    ),
                    decoration: BoxDecoration(
                      color: tokens.badgeAccent,
                      borderRadius: BorderRadius.circular(IeumRadius.pill),
                    ),
                    child: Text(
                      'Estimasi (Bukan Skor Resmi)',
                      style: TextStyle(
                        fontSize: IeumTypography.captionSize,
                        fontWeight: FontWeight.w700,
                        color: tokens.onBadgeAccent,
                      ),
                    ),
                  ),
                  Text(
                    '${format.tier.label} · ${format.scheme.label}',
                    style: textTheme.bodySmall?.copyWith(
                      color: tokens.textSecondary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: IeumSpace.m),
              Text(
                evaluation.hasScoreRange
                    ? '${evaluation.roundedScoreMin}–${evaluation.roundedScoreMax} / ${format.maxTotalScore}'
                    : '${evaluation.roundedScoreMin} / ${format.maxTotalScore}',
                style: textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: tokens.textPrimary,
                ),
              ),
              const SizedBox(height: IeumSpace.xs),
              Text(
                _levelSummary(evaluation),
                style: textTheme.titleSmall?.copyWith(
                  color: tokens.primaryAction,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (evaluation.unkeyedCount > 0) ...[
                const SizedBox(height: IeumSpace.s),
                Text(
                  '${evaluation.unkeyedCount} soal tanpa kunci jawaban dikecualikan dari skor.',
                  style: textTheme.bodySmall?.copyWith(
                    color: tokens.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: IeumSpace.m),
        PressableBlock(
          padding: const EdgeInsets.all(IeumSpace.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Rincian Per Bagian', style: textTheme.titleSmall),
              const SizedBox(height: IeumSpace.s),
              for (final entry in evaluation.sectionResults.entries)
                Padding(
                  padding: const EdgeInsets.only(bottom: IeumSpace.s),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '${entry.key.label} (${entry.value.correctCount}/${entry.value.scorableCount})',
                          style: textTheme.bodyMedium,
                        ),
                      ),
                      Text(
                        '${entry.value.roundedScore} / ${entry.value.maxScore}',
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        if (writingSpec != null) ...[
          const SizedBox(height: IeumSpace.m),
          PressableBlock(
            padding: const EdgeInsets.all(IeumSpace.m),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Penilaian Mandiri Writing (쓰기)',
                  style: textTheme.titleSmall,
                ),
                const SizedBox(height: IeumSpace.xs),
                Text(
                  'Writing tidak dapat dinilai mesin secara akurat. Geser rentang estimasi rubrik mandiri (0–${writingSpec.maxPoints}) untuk melihat rentang level.',
                  style: textTheme.bodySmall?.copyWith(
                    color: tokens.textSecondary,
                  ),
                ),
                RangeSlider(
                  min: 0,
                  max: writingSpec.maxPoints.toDouble(),
                  divisions: 20,
                  values: RangeValues(
                    (writingSelfMin ?? 0)
                        .clamp(0, writingSpec.maxPoints.toDouble()),
                    (writingSelfMax ?? (writingSpec.maxPoints * 0.5)).clamp(
                      (writingSelfMin ?? 0)
                          .clamp(0, writingSpec.maxPoints.toDouble()),
                      writingSpec.maxPoints.toDouble(),
                    ),
                  ),
                  onChanged: (values) {
                    onWritingRangeChanged(values.start, values.end);
                  },
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: IeumSpace.m),
        PressableBlock(
          padding: const EdgeInsets.all(IeumSpace.m),
          child: Row(
            children: [
              Icon(Icons.insights_outlined, color: tokens.primaryAction),
              const SizedBox(width: IeumSpace.s),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Kesiapan TOPIK', style: textTheme.titleSmall),
                    Text(
                      _readinessSummary(readiness),
                      style: textTheme.bodySmall?.copyWith(
                        color: tokens.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: IeumSpace.l),
        VoxelButton(
          label: 'Tinjau Jawaban',
          leading: const Icon(Icons.fact_check_outlined, size: 18),
          variant: VoxelButtonVariant.secondary,
          expand: true,
          onTap: onReviewQuestions,
        ),
        const SizedBox(height: IeumSpace.s),
        VoxelButton(
          label: 'Kembali ke Layar TOPIK',
          leading: const Icon(Icons.check_circle_outline, size: 18),
          variant: VoxelButtonVariant.primary,
          expand: true,
          onTap: onBackToTopik,
        ),
      ],
    );
  }

  String _levelSummary(TopikExamEvaluation eval) {
    if (!eval.allRequiredSectionsCompleted) {
      return 'Bagian belum lengkap — menampilkan skor per bagian saja.';
    }
    if (eval.estimatedLevelMin == null && eval.estimatedLevelMax == null) {
      return 'Belum mencapai batas lulus estimasi.';
    }
    if (eval.hasLevelRange) {
      final minLabel = eval.estimatedLevelMin != null
          ? 'Level ${eval.estimatedLevelMin}'
          : 'Di bawah batas';
      final maxLabel = eval.estimatedLevelMax != null
          ? 'Level ${eval.estimatedLevelMax}'
          : 'Di bawah batas';
      return 'Estimasi rentang: $minLabel – $maxLabel';
    }
    return 'Estimasi: TOPIK Level ${eval.estimatedLevelMin}';
  }

  String _readinessSummary(TopikReadinessResult r) {
    if (r.attemptCount == 0) {
      return 'Minimal ${TopikReadinessEvaluator.minimumAttemptsForPointEstimate} percobaan untuk estimasi kesiapan.';
    }
    if (r.isRange) {
      return 'Rentang estimasi ${r.minPercent}%–${r.maxPercent}% (${r.attemptCount}/${TopikReadinessEvaluator.minimumAttemptsForPointEstimate} percobaan).';
    }
    return 'Estimasi kesiapan ${r.weightedPercent}% (${r.attemptCount} percobaan, bobot lebih besar di sesi terbaru).';
  }
}
