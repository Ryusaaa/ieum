import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/l10n/ieum_l10n.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/core/widgets/block_progress.dart';
import 'package:ieum_app/core/widgets/ieum_top_bar.dart';
import 'package:ieum_app/core/widgets/pressable_block.dart';
import 'package:ieum_app/core/widgets/voxel_button.dart';
import 'package:ieum_app/domain/exp_policy.dart';
import 'package:ieum_app/domain/hangul_catalog.dart';
import 'package:ieum_app/domain/learning_engine.dart';
import 'package:ieum_app/domain/review_item.dart';
import 'package:ieum_app/domain/sm2_scheduler.dart';
import 'package:ieum_app/domain/study_streak.dart';
import 'package:ieum_app/features/practice/grammar_checkpoint_controller.dart';
import 'package:ieum_app/features/practice/hangul_mastery_controller.dart';
import 'package:ieum_app/features/quests/daily_quest_controller.dart';
import 'package:ieum_app/routing/app_router.dart';
import 'package:ieum_app/state/progress_store.dart';
import 'package:ieum_app/state/session_controller.dart';
import 'package:ieum_app/state/srs_controller.dart';

class TodaySessionScreen extends ConsumerStatefulWidget {
  const TodaySessionScreen({super.key});

  @override
  ConsumerState<TodaySessionScreen> createState() => _TodaySessionScreenState();
}

class _TodaySessionScreenState extends ConsumerState<TodaySessionScreen> {
  TodaySessionPlan? _plan;
  int? _planLevel;
  DateTime? _planExamDate;
  int _index = 0;
  bool _revealed = false;
  final List<TodaySessionAttempt> _attempts = [];

  TodaySessionPlan _buildPlan(
    DateTime now, {
    required int targetTopikLevel,
    required DateTime? targetExamDate,
  }) {
    final srsState = ref.read(srsProvider);
    final hangulProgress = ref.read(hangulMasteryProvider);
    final grammarProgress = ref.read(grammarCheckpointProvider);

    final reviewPool = <ReviewItem>[];
    final newVocab = <ReviewItem>[];
    for (final card in srsState.cards) {
      final item = ReviewItem(
        id: 'vocab:${card.id}',
        kind: ReviewItemKind.vocab,
        srsState: card.state,
        title: card.hangul,
        prompt: card.hangul,
        answer: card.meaningId,
      );
      if (card.state.repetitions == 0) {
        newVocab.add(item);
      } else {
        reviewPool.add(item);
      }
    }

    final newHangul = <ReviewItem>[];
    for (final entry in HangulCatalog.entries) {
      final prog = hangulProgress[entry.glyph];
      if (prog == null || prog.stage == 0) {
        newHangul.add(
          ReviewItem(
            id: 'hangul:${entry.glyph}',
            kind: ReviewItemKind.hangul,
            srsState: SrsCardState(
              easeFactor: Sm2Scheduler.defaultEaseFactor,
              intervalDays: 0,
              repetitions: 0,
              dueAt: now,
            ),
            title: entry.glyph,
            prompt: '${entry.glyph} (${entry.romanization})',
            answer: entry.romanization,
          ),
        );
      } else if (prog.stage >= HangulMasteryController.masteredStage &&
          prog.nextReviewAt != null) {
        reviewPool.add(
          ReviewItem(
            id: 'hangul:${entry.glyph}',
            kind: ReviewItemKind.hangul,
            srsState: SrsCardState(
              easeFactor: Sm2Scheduler.defaultEaseFactor,
              intervalDays: 1,
              repetitions: 1,
              dueAt: prog.nextReviewAt!,
            ),
            title: entry.glyph,
            prompt: '${entry.glyph} (${entry.romanization})',
            answer: entry.romanization,
          ),
        );
      }
    }

    final partikel = grammarProgress.progressFor('partikel');
    final newGrammar = <ReviewItem>[];
    if (partikel.srsState != null) {
      reviewPool.add(
        ReviewItem(
          id: 'grammar:partikel',
          kind: ReviewItemKind.grammar,
          srsState: partikel.srsState!,
          lapses: partikel.lapses,
          title: 'Partikel Inti (조사)',
          prompt: 'Partikel Inti (조사)',
          answer: '은/는 · 이/가 · 을/를 · 에/에서 · 도 · 와/과 · (으)로',
        ),
      );
    } else {
      newGrammar.add(
        ReviewItem(
          id: 'grammar:partikel',
          kind: ReviewItemKind.grammar,
          srsState: SrsCardState(
            easeFactor: Sm2Scheduler.defaultEaseFactor,
            intervalDays: 0,
            repetitions: 0,
            dueAt: now,
          ),
          title: 'Partikel Inti (조사)',
          prompt: 'Partikel Inti (조사)',
          answer: '은/는 · 이/가 · 을/를 · 에/에서 · 도 · 와/과 · (으)로',
        ),
      );
    }

    return LearningEngine.buildTodaySession(
      reviewPool: reviewPool,
      newGrammar: newGrammar,
      newHangul: newHangul,
      newVocab: newVocab,
      targetTopikLevel: targetTopikLevel,
      targetExamDate: targetExamDate,
      now: now,
    );
  }

  void _gradeCurrent(ReviewItem item, int grade) {
    final now = ref.read(progressClockProvider)();
    final updated = LearningEngine.applyReview(item, grade: grade, now: now);
    final passed = grade >= Sm2Scheduler.passingGrade;
    IeumFeedback.play(passed ? FeedbackType.correct : FeedbackType.wrong);

    if (item.kind == ReviewItemKind.vocab) {
      final rawId = item.id.replaceFirst('vocab:', '');
      ref.read(srsProvider.notifier).reviewCard(rawId, grade, now: now);
    } else if (item.kind == ReviewItemKind.hangul) {
      final glyph = item.id.replaceFirst('hangul:', '');
      ref
          .read(hangulMasteryProvider.notifier)
          .recordReviewResult(glyph, passed: passed, now: now);
    } else if (item.kind == ReviewItemKind.grammar) {
      final catId = item.id.replaceFirst('grammar:', '');
      ref.read(grammarCheckpointProvider.notifier).recordCategoryReview(
            catId,
            accuracyPercent: passed ? 90 : 50,
            now: now,
          );
    }

    final expDelta = ExpPolicy.expFor(ExpAwardEvent.srsReviewGood);
    final awarded = passed
        ? ref.read(profileProvider.notifier).addExp(
              expDelta,
              itemKey: 'today:${item.id}',
            )
        : false;
    ref.read(profileProvider.notifier).recordStudySession();
    ref.read(dailyQuestProvider.notifier).increment(DailyQuestKind.reviewCards);
    ref.read(studyActivityProvider.notifier).recordActivity(
          kind: switch (item.kind) {
            ReviewItemKind.vocab => StudyActivityKind.vocab,
            ReviewItemKind.hangul => StudyActivityKind.hangul,
            ReviewItemKind.grammar => StudyActivityKind.grammar,
          },
          correct: passed,
          expEarned: awarded ? expDelta : 0,
          completedSession: _index + 1 >= (_plan?.queue.length ?? 0),
        );

    setState(() {
      _attempts.add(
        TodaySessionAttempt(
          item: updated,
          passed: passed,
          grade: grade,
          nextDueAt: updated.srsState.dueAt,
        ),
      );
      _index++;
      _revealed = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    final textTheme = Theme.of(context).textTheme;
    final lang = ref.watch(
      profileProvider.select((p) => p.preferredLanguage),
    );
    final targetLevel = ref.watch(
      profileProvider.select((p) => p.targetTopikLevel),
    );
    final targetExamDate = ref.watch(
      profileProvider.select((p) => p.targetExamDate),
    );
    final l10n = IeumL10n.of(lang);
    if (_plan == null ||
        (_attempts.isEmpty &&
            (_planLevel != targetLevel || _planExamDate != targetExamDate))) {
      _planLevel = targetLevel;
      _planExamDate = targetExamDate;
      _plan = _buildPlan(
        ref.read(progressClockProvider)(),
        targetTopikLevel: targetLevel,
        targetExamDate: targetExamDate,
      );
      _index = 0;
      _revealed = false;
    }
    final plan = _plan!;
    final queue = plan.queue;
    final finished = _index >= queue.length;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            IeumTopBar(title: l10n.todaySessionTitle),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(IeumSpace.m),
                children: [
                  Container(
                    key: const ValueKey('today_session_goal_banner'),
                    padding: const EdgeInsets.all(IeumSpace.sPlus),
                    decoration: BoxDecoration(
                      color: tokens.surface,
                      borderRadius: BorderRadius.circular(IeumRadius.m),
                      border: Border.all(color: tokens.border),
                    ),
                    child: Text(
                      l10n.todaySessionGoalSummary(
                        plan.pace.targetTopikLevel,
                        plan.pace.maxDueReviews,
                        plan.pace.daysUntilExam,
                        plan.pace.isExamSprint,
                      ),
                      style: textTheme.bodySmall?.copyWith(
                        color: tokens.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: IeumSpace.s),
                  if (plan.newMaterialDeferred) ...[
                    Container(
                      padding: const EdgeInsets.all(IeumSpace.sPlus),
                      decoration: BoxDecoration(
                        color: tokens.badgeAccent,
                        borderRadius: BorderRadius.circular(IeumRadius.m),
                        border: Border.all(color: tokens.badgeAccentBorder),
                      ),
                      child: Text(
                        l10n.todaySessionDeferredNotice,
                        style: textTheme.bodySmall?.copyWith(
                          color: tokens.onBadgeAccent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: IeumSpace.m),
                  ],
                  if (queue.isEmpty)
                    _buildEmptyState(tokens, l10n, textTheme)
                  else if (finished)
                    _buildSummary(tokens, l10n, textTheme)
                  else
                    _buildActiveCard(
                      tokens,
                      queue[_index],
                      queue.length,
                      l10n,
                      textTheme,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(
    IeumThemeTokens tokens,
    IeumL10n l10n,
    TextTheme textTheme,
  ) {
    return Container(
      padding: const EdgeInsets.all(IeumSpace.l),
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(IeumRadius.m),
        border: Border.all(color: tokens.border),
      ),
      child: Column(
        children: [
          Text(
            l10n.todaySessionEmptyTitle,
            textAlign: TextAlign.center,
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: IeumSpace.m),
          VoxelButton(
            label: l10n.todaySessionDoneCta,
            variant: VoxelButtonVariant.primary,
            expand: true,
            onTap: () => context.go(IeumRoutes.home),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveCard(
    IeumThemeTokens tokens,
    ReviewItem item,
    int total,
    IeumL10n l10n,
    TextTheme textTheme,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BlockProgress(
          value: (_index + 1) / total,
          totalBlocks: 8,
          height: IeumSpace.sPlus,
        ),
        const SizedBox(height: IeumSpace.xs),
        Text(
          '${_index + 1} / $total',
          textAlign: TextAlign.end,
          style: textTheme.labelSmall?.copyWith(color: tokens.textSecondary),
        ),
        const SizedBox(height: IeumSpace.m),
        Container(
          padding: const EdgeInsets.all(IeumSpace.l),
          decoration: BoxDecoration(
            color: tokens.surface,
            borderRadius: BorderRadius.circular(IeumRadius.m),
            border: Border.all(color: tokens.border),
          ),
          child: Column(
            children: [
              Text(
                item.kind.name.toUpperCase(),
                style: textTheme.labelSmall?.copyWith(
                  color: tokens.primaryAction,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: IeumSpace.s),
              Text(
                item.prompt,
                textAlign: TextAlign.center,
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: tokens.textPrimary,
                ),
              ),
              if (_revealed) ...[
                const SizedBox(height: IeumSpace.m),
                Text(
                  item.answer,
                  textAlign: TextAlign.center,
                  style: textTheme.titleMedium?.copyWith(
                    color: tokens.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: IeumSpace.m),
        if (!_revealed)
          VoxelButton(
            label: l10n.showMeaning,
            variant: VoxelButtonVariant.primary,
            expand: true,
            onTap: () => setState(() => _revealed = true),
          )
        else
          Row(
            children: [
              Expanded(
                child: PressableBlock(
                  onTap: () => _gradeCurrent(item, 2),
                  backgroundColor: tokens.dangerFill,
                  borderColor: tokens.dangerBorder,
                  borderRadius: IeumRadius.s,
                  padding:
                      const EdgeInsets.symmetric(vertical: IeumSpace.sPlus),
                  child: Center(
                    child: Text(
                      l10n.gradeAgain,
                      style: textTheme.labelLarge?.copyWith(
                        color: tokens.onDangerFill,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: IeumSpace.s),
              Expanded(
                child: PressableBlock(
                  onTap: () => _gradeCurrent(item, 4),
                  backgroundColor: tokens.successFill,
                  borderColor: tokens.successBorder,
                  borderRadius: IeumRadius.s,
                  padding:
                      const EdgeInsets.symmetric(vertical: IeumSpace.sPlus),
                  child: Center(
                    child: Text(
                      l10n.gradeGood,
                      style: textTheme.labelLarge?.copyWith(
                        color: tokens.onSuccessFill,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildSummary(
    IeumThemeTokens tokens,
    IeumL10n l10n,
    TextTheme textTheme,
  ) {
    final summary = LearningEngine.summarizeSession(_attempts);
    final nextDate = summary.nextReviewAt?.toLocal();
    final nextLabel = nextDate == null
        ? '-'
        : '${nextDate.year}-${nextDate.month.toString().padLeft(2, '0')}-${nextDate.day.toString().padLeft(2, '0')}';

    return Container(
      padding: const EdgeInsets.all(IeumSpace.l),
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(IeumRadius.m),
        border: Border.all(color: tokens.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.todaySessionSummaryTitle,
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: IeumSpace.m),
          Text(
            '${l10n.todaySessionMasteredLabel}: ${summary.masteredIds.length}',
            style: textTheme.bodyMedium?.copyWith(
              color: tokens.successText,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: IeumSpace.xs),
          Text(
            '${l10n.todaySessionWeakLabel}: ${summary.weakIds.length}',
            style: textTheme.bodyMedium?.copyWith(
              color: tokens.dangerText,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: IeumSpace.xs),
          Text(
            '${l10n.todaySessionNextReviewLabel}: $nextLabel',
            style: textTheme.bodySmall?.copyWith(color: tokens.textSecondary),
          ),
          const SizedBox(height: IeumSpace.l),
          VoxelButton(
            label: l10n.todaySessionDoneCta,
            variant: VoxelButtonVariant.primary,
            expand: true,
            onTap: () => context.go(IeumRoutes.home),
          ),
        ],
      ),
    );
  }
}
