import 'package:flutter/material.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/l10n/ieum_l10n.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/core/widgets/pressable_block.dart';
import 'package:ieum_app/domain/learning_engine.dart';

class StudyGoalSelectorCard extends StatelessWidget {
  const StudyGoalSelectorCard({
    super.key,
    required this.keyPrefix,
    required this.l10n,
    required this.selectedLevel,
    required this.targetExamDate,
    required this.now,
    required this.onSelectLevel,
    required this.onPickExamDate,
    required this.onClearExamDate,
  });

  static const int _levelCount = 6;

  final String keyPrefix;
  final IeumL10n l10n;
  final int selectedLevel;
  final DateTime? targetExamDate;
  final DateTime now;
  final ValueChanged<int> onSelectLevel;
  final VoidCallback onPickExamDate;
  final VoidCallback onClearExamDate;

  String _formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    final textTheme = Theme.of(context).textTheme;
    final pace = LearningEngine.resolvePace(
      targetTopikLevel: selectedLevel,
      targetExamDate: targetExamDate,
      now: now,
    );

    return Container(
      padding: const EdgeInsets.all(IeumSpace.m),
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(IeumRadius.m),
        border: Border.all(
          color: tokens.border,
          width: tokens.cardBorderWidth,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: IeumSpace.xs,
            runSpacing: IeumSpace.xs,
            children: [
              Text(
                l10n.onboardingGoalTitle,
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: tokens.textPrimary,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: IeumSpace.s,
                  vertical: IeumSpace.xxs,
                ),
                decoration: BoxDecoration(
                  color: tokens.badgeAccent,
                  borderRadius: BorderRadius.circular(IeumRadius.pill),
                  border: Border.all(color: tokens.badgeAccentBorder),
                ),
                child: Text(
                  l10n.topikBandLabel(selectedLevel),
                  style: textTheme.labelSmall?.copyWith(
                    color: tokens.onBadgeAccent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: IeumSpace.xs),
          Text(
            l10n.onboardingGoalSubtitle,
            style: textTheme.bodySmall?.copyWith(
              color: tokens.textSecondary,
            ),
          ),
          const SizedBox(height: IeumSpace.s),
          Row(
            children: List.generate(_levelCount, (idx) {
              final level = idx + 1;
              final active = level == selectedLevel;
              final isLast = idx == _levelCount - 1;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: isLast ? 0 : IeumSpace.xs),
                  child: PressableBlock(
                    key: ValueKey('${keyPrefix}_topik_level_$level'),
                    onTap: () => onSelectLevel(level),
                    feedbackType: FeedbackType.toggle,
                    backgroundColor:
                        active ? tokens.selectedFill : tokens.surfaceMuted,
                    borderColor: active ? tokens.selectedBorder : tokens.border,
                    borderRadius: IeumRadius.s,
                    padding: const EdgeInsets.symmetric(
                      vertical: IeumSpace.s,
                    ),
                    child: Center(
                      child: Text(
                        '$level',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: active
                              ? tokens.onSelectedFill
                              : tokens.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: IeumSpace.s),
          Row(
            children: [
              Icon(
                Icons.event_outlined,
                size: 18,
                color: tokens.textSecondary,
              ),
              const SizedBox(width: IeumSpace.xs),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.examDateOptionalLabel,
                      style: textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: tokens.textPrimary,
                      ),
                    ),
                    Text(
                      targetExamDate == null
                          ? l10n.examDateNotSetLabel
                          : '${_formatDate(targetExamDate!)}${pace.daysUntilExam != null ? ' • ${l10n.examCountdownBadge(pace.daysUntilExam!)}' : ''}',
                      style: textTheme.bodySmall?.copyWith(
                        color: tokens.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (targetExamDate != null) ...[
                IconButton(
                  key: ValueKey('${keyPrefix}_exam_date_clear_btn'),
                  onPressed: onClearExamDate,
                  tooltip: l10n.examDateClearLabel,
                  icon: Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: tokens.textSecondary,
                  ),
                ),
              ],
              PressableBlock(
                key: ValueKey('${keyPrefix}_exam_date_btn'),
                onTap: onPickExamDate,
                feedbackType: FeedbackType.open,
                backgroundColor: tokens.surfaceMuted,
                borderColor: tokens.border,
                borderRadius: IeumRadius.s,
                padding: const EdgeInsets.symmetric(
                  horizontal: IeumSpace.sPlus,
                  vertical: IeumSpace.xsPlus,
                ),
                child: Text(
                  l10n.examDatePickCta,
                  style: textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: tokens.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: IeumSpace.s),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: IeumSpace.sPlus,
              vertical: IeumSpace.xsPlus,
            ),
            decoration: BoxDecoration(
              color: tokens.surfaceMuted,
              borderRadius: BorderRadius.circular(IeumRadius.s),
              border: Border.all(color: tokens.border),
            ),
            child: Text(
              l10n.todaySessionGoalSummary(
                pace.targetTopikLevel,
                pace.maxDueReviews,
                pace.daysUntilExam,
                pace.isExamSprint,
              ),
              style: textTheme.bodySmall?.copyWith(
                color: tokens.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
