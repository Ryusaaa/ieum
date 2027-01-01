import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ieum_app/assets/asset_catalog.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/l10n/ieum_l10n.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/core/widgets/block_progress.dart';
import 'package:ieum_app/core/widgets/count_up.dart';
import 'package:ieum_app/core/widgets/pressable_block.dart';
import 'package:ieum_app/domain/hangul_catalog.dart';
import 'package:ieum_app/domain/readiness_calculator.dart';
import 'package:ieum_app/domain/review_item.dart';
import 'package:ieum_app/domain/statistics_calculator.dart';
import 'package:ieum_app/features/practice/grammar_checkpoint_controller.dart';
import 'package:ieum_app/features/practice/hangul_mastery_controller.dart';
import 'package:ieum_app/routing/app_router.dart';
import 'package:ieum_app/state/progress_store.dart';
import 'package:ieum_app/state/session_controller.dart';
import 'package:ieum_app/state/srs_controller.dart';

class StudyStatsScreen extends ConsumerStatefulWidget {
  const StudyStatsScreen({super.key});

  @override
  ConsumerState<StudyStatsScreen> createState() => _StudyStatsScreenState();
}

class _StudyStatsScreenState extends ConsumerState<StudyStatsScreen> {
  StatsTimeRange _range = StatsTimeRange.days7;
  List<PersistedTopikResult> _topikHistory = const [];

  @override
  void initState() {
    super.initState();
    Future<void>(_loadTopikHistory);
  }

  Future<void> _loadTopikHistory() async {
    final accountKey = ref.read(progressAccountIdProvider);
    final loaded =
        await ref.read(progressStoreProvider).loadTopikHistory(accountKey);
    if (mounted) {
      setState(() => _topikHistory = loaded);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    final profile = ref.watch(profileProvider);
    final deck = ref.watch(srsProvider);
    final activityMap = ref.watch(studyActivityProvider);
    final hangulMap = ref.watch(hangulMasteryProvider);
    final grammarState = ref.watch(grammarCheckpointProvider);
    final clock = ref.read(progressClockProvider);
    final l10n = IeumL10n.of(profile.preferredLanguage);
    final textTheme = Theme.of(context).textTheme;

    final masteredVocab =
        deck.cards.where((c) => c.state.repetitions >= 2).length;
    final vocabPct = deck.cards.isEmpty
        ? 0
        : ((masteredVocab * 100) ~/ deck.cards.length).clamp(0, 100);
    final hangulMastered = hangulMap.values.where((p) => p.isMastered).length;
    final hangulPct = HangulCatalog.entries.isEmpty
        ? 0
        : ((hangulMastered * 100) ~/ HangulCatalog.entries.length)
            .clamp(0, 100);
    final partikel = grammarState.progressByCategory['partikel'];
    final grammarPct = partikel == null
        ? 0
        : (partikel.status == GrammarMasteryStatus.mastered
            ? 100
            : partikel.status == GrammarMasteryStatus.passed
                ? 90
                : (partikel.completedCp * 20).clamp(0, 80));

    final avgTopik = _topikHistory.isEmpty
        ? 0
        : _topikHistory.map((r) => r.percent).reduce((a, b) => a + b) ~/
            _topikHistory.length;
    final readiness = ReadinessCalculator.computePercent(
      masteredCards: masteredVocab,
      totalCards: deck.cards.length,
      avgTopikScore: avgTopik,
    );

    final reviewItems = [
      for (final card in deck.cards)
        ReviewItem(
          id: card.id,
          kind: ReviewItemKind.vocab,
          title: card.hangul,
          srsState: card.state,
          lapses: card.state.repetitions == 0 ? 1 : 0,
        ),
    ];

    final snapshot = StatisticsCalculator.compute(
      now: clock(),
      range: _range,
      streakDays: profile.stats.streakDays,
      longestStreakDays: profile.stats.longestStreakDays,
      activityByDate: activityMap,
      skillMastery: SkillMasterySummary(
        hangulPercent: hangulPct,
        vocabPercent: vocabPct,
        grammarPercent: grammarPct,
        topikPercent: readiness,
      ),
      reviewItems: reviewItems,
      topikHistory: _topikHistory,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.statsTitle),
        leading: IconButton(
          onPressed: () {
            IeumFeedback.play(FeedbackType.tap);
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(IeumRoutes.home);
            }
          },
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(IeumSpace.m),
        children: [
          _buildRangeSelector(tokens, l10n),
          const SizedBox(height: IeumSpace.m),
          PressableBlock(
            padding: const EdgeInsets.all(IeumSpace.m),
            child: Row(
              children: [
                Image.asset(
                  AssetCatalog.resolve(
                      'world.learning_objects.progress_trophy'),
                  width: 64,
                  height: 64,
                ),
                const SizedBox(width: IeumSpace.m),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CountUp(
                        value: profile.stats.exp,
                        prefix: 'Lv.${profile.stats.level} • ',
                        suffix: ' EXP',
                        style: textTheme.titleMedium,
                      ),
                      Text(
                        l10n.daysLabel(snapshot.streakDays),
                        style: textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: IeumSpace.s),
          Row(
            children: [
              Expanded(
                child: PressableBlock(
                  padding: const EdgeInsets.all(IeumSpace.mMinus),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.statsAccuracyLabel,
                        style: textTheme.labelSmall?.copyWith(
                          color: tokens.textSecondary,
                        ),
                      ),
                      const SizedBox(height: IeumSpace.xxs),
                      Text(
                        snapshot.accuracyPercent == null
                            ? '—'
                            : '${snapshot.accuracyPercent}%',
                        style: textTheme.titleLarge,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: IeumSpace.s),
              Expanded(
                child: PressableBlock(
                  padding: const EdgeInsets.all(IeumSpace.mMinus),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.statsStudyTimeLabel,
                        style: textTheme.labelSmall?.copyWith(
                          color: tokens.textSecondary,
                        ),
                      ),
                      const SizedBox(height: IeumSpace.xxs),
                      Text(
                        '${snapshot.totalStudyMinutes}m',
                        style: textTheme.titleLarge,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: IeumSpace.m),
          PressableBlock(
            padding: const EdgeInsets.all(IeumSpace.m),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Image.asset(
                      AssetCatalog.resolve(
                          'world.topik_objects.topik_timer_target'),
                      width: 64,
                      height: 64,
                    ),
                    const SizedBox(width: IeumSpace.m),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${l10n.topikReadyLabel}: $readiness%',
                            style: textTheme.titleMedium,
                          ),
                          Text(
                            l10n.masteredLabel(masteredVocab),
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: IeumSpace.m),
                BlockProgress(value: readiness / 100, totalBlocks: 10),
              ],
            ),
          ),
          const SizedBox(height: IeumSpace.m),
          _buildHeatmapCard(tokens, snapshot, l10n, textTheme),
          const SizedBox(height: IeumSpace.m),
          _buildSkillMasteryCard(
              tokens, snapshot.skillMastery, l10n, textTheme),
          const SizedBox(height: IeumSpace.m),
          _buildReviewScheduleCard(tokens, snapshot, l10n, textTheme),
          const SizedBox(height: IeumSpace.m),
          _buildWeakItemsCard(tokens, snapshot, l10n, textTheme),
          const SizedBox(height: IeumSpace.m),
          _buildTopikHistoryCard(tokens, snapshot, l10n, textTheme),
        ],
      ),
    );
  }

  Widget _buildRangeSelector(IeumThemeTokens tokens, IeumL10n l10n) {
    final options = [
      (StatsTimeRange.days7, l10n.statsRange7d),
      (StatsTimeRange.days30, l10n.statsRange30d),
      (StatsTimeRange.all, l10n.statsRangeAll),
    ];
    return Row(
      children: [
        for (var i = 0; i < options.length; i++) ...[
          if (i > 0) const SizedBox(width: IeumSpace.s),
          Expanded(
            child: PressableBlock(
              key: ValueKey('stats_range_${options[i].$1.name}'),
              onTap: () => setState(() => _range = options[i].$1),
              backgroundColor: _range == options[i].$1
                  ? tokens.selectedFill
                  : tokens.surface,
              borderColor: _range == options[i].$1
                  ? tokens.selectedBorder
                  : tokens.border,
              borderRadius: IeumRadius.s,
              padding: const EdgeInsets.symmetric(vertical: IeumSpace.s),
              child: Center(
                child: Text(
                  options[i].$2,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: _range == options[i].$1
                        ? tokens.onSelectedFill
                        : tokens.textPrimary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildHeatmapCard(
    IeumThemeTokens tokens,
    StatisticsSnapshot snapshot,
    IeumL10n l10n,
    TextTheme textTheme,
  ) {
    return PressableBlock(
      padding: const EdgeInsets.all(IeumSpace.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.statsHeatmapTitle, style: textTheme.titleSmall),
          const SizedBox(height: IeumSpace.s),
          if (snapshot.totalAttempts == 0)
            Text(
              l10n.statsEmptyActivity,
              style: textTheme.bodySmall?.copyWith(color: tokens.textSecondary),
            )
          else
            Wrap(
              spacing: IeumSpace.xs,
              runSpacing: IeumSpace.xs,
              children: [
                for (final day in snapshot.heatmapDays)
                  Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: day.intensity == 0
                          ? tokens.surfaceMuted
                          : day.intensity <= 2
                              ? tokens.badgeAccent
                              : tokens.successFill,
                      borderRadius: BorderRadius.circular(IeumRadius.xs),
                      border: Border.all(color: tokens.border),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildSkillMasteryCard(
    IeumThemeTokens tokens,
    SkillMasterySummary skills,
    IeumL10n l10n,
    TextTheme textTheme,
  ) {
    final rows = [
      ('Hangul', skills.hangulPercent),
      ('Kosakata', skills.vocabPercent),
      (l10n.grammarTitle, skills.grammarPercent),
      ('TOPIK', skills.topikPercent),
    ];
    return PressableBlock(
      padding: const EdgeInsets.all(IeumSpace.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.statsSkillMasteryTitle, style: textTheme.titleSmall),
          const SizedBox(height: IeumSpace.s),
          for (final row in rows) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(row.$1, style: textTheme.bodySmall),
                Text('${row.$2}%', style: textTheme.labelMedium),
              ],
            ),
            const SizedBox(height: IeumSpace.xxs),
            BlockProgress(value: row.$2 / 100, totalBlocks: 10),
            const SizedBox(height: IeumSpace.s),
          ],
        ],
      ),
    );
  }

  Widget _buildReviewScheduleCard(
    IeumThemeTokens tokens,
    StatisticsSnapshot snapshot,
    IeumL10n l10n,
    TextTheme textTheme,
  ) {
    return PressableBlock(
      padding: const EdgeInsets.all(IeumSpace.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.statsReviewScheduleTitle, style: textTheme.titleSmall),
          const SizedBox(height: IeumSpace.s),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${l10n.statsDueToday}: ${snapshot.dueNowCount}'),
              Text('${l10n.statsDueTomorrow}: ${snapshot.dueTomorrowCount}'),
              Text('${l10n.statsDueWeek}: ${snapshot.dueWeekCount}'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWeakItemsCard(
    IeumThemeTokens tokens,
    StatisticsSnapshot snapshot,
    IeumL10n l10n,
    TextTheme textTheme,
  ) {
    return PressableBlock(
      padding: const EdgeInsets.all(IeumSpace.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.statsWeakItemsTitle, style: textTheme.titleSmall),
          const SizedBox(height: IeumSpace.s),
          if (snapshot.weakItems.isEmpty)
            Text(
              l10n.statsEmptyWeak,
              style: textTheme.bodySmall?.copyWith(color: tokens.textSecondary),
            )
          else
            for (final item in snapshot.weakItems)
              Padding(
                padding: const EdgeInsets.only(bottom: IeumSpace.xs),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(item.title, style: textTheme.bodyMedium),
                    Text(
                      '${item.lapses}×',
                      style: textTheme.labelSmall?.copyWith(
                        color: tokens.dangerText,
                      ),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }

  Widget _buildTopikHistoryCard(
    IeumThemeTokens tokens,
    StatisticsSnapshot snapshot,
    IeumL10n l10n,
    TextTheme textTheme,
  ) {
    return PressableBlock(
      padding: const EdgeInsets.all(IeumSpace.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.statsTopikHistoryTitle, style: textTheme.titleSmall),
          const SizedBox(height: IeumSpace.s),
          if (snapshot.topikHistory.isEmpty)
            Text(
              l10n.statsEmptyTopik,
              style: textTheme.bodySmall?.copyWith(color: tokens.textSecondary),
            )
          else
            for (final entry in snapshot.topikHistory.take(5))
              Padding(
                padding: const EdgeInsets.only(bottom: IeumSpace.xs),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(entry.tierCode.toUpperCase()),
                    Text(
                        '${entry.score}/${entry.maxScore} (${entry.percent}%)'),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}
