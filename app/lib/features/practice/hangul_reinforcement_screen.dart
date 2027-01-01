import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/feedback/voice_service.dart';
import 'package:ieum_app/core/l10n/ieum_l10n.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/core/widgets/animated_voxel_icon.dart';
import 'package:ieum_app/core/widgets/block_progress.dart';
import 'package:ieum_app/core/widgets/pressable_block.dart';
import 'package:ieum_app/core/widgets/voxel_button.dart';
import 'package:ieum_app/domain/exp_policy.dart';
import 'package:ieum_app/domain/hangul_catalog.dart';
import 'package:ieum_app/domain/study_streak.dart';
import 'package:ieum_app/features/avatar/avatar_state.dart';
import 'package:ieum_app/features/avatar/voxel_avatar.dart';
import 'package:ieum_app/features/practice/hangul_mastery_controller.dart';
import 'package:ieum_app/features/quests/daily_quest_controller.dart';
import 'package:ieum_app/routing/app_router.dart';
import 'package:ieum_app/state/progress_store.dart';
import 'package:ieum_app/state/session_controller.dart';

class HangulReinforcementScreen extends ConsumerStatefulWidget {
  const HangulReinforcementScreen({super.key});

  @override
  ConsumerState<HangulReinforcementScreen> createState() =>
      _HangulReinforcementScreenState();
}

class _HangulReinforcementScreenState
    extends ConsumerState<HangulReinforcementScreen> {
  HangulKind? _filter;
  HangulEntry _target = HangulCatalog.entries.first;
  int? _selectedIndex;
  bool? _lastCorrect;

  List<HangulEntry> get _filteredEntries {
    final base = _filter == null
        ? HangulCatalog.entries
        : HangulCatalog.byKind(_filter!);
    return base;
  }

  List<HangulEntry> _buildOptions(HangulEntry target) {
    final pool = HangulCatalog.entries
        .where((e) => e.glyph != target.glyph && e.kind == target.kind)
        .take(3)
        .toList();
    final raw = [target, ...pool];
    final shift = target.glyph.hashCode.abs() % raw.length;
    return [
      for (var i = 0; i < raw.length; i++) raw[(i + shift) % raw.length],
    ];
  }

  void _pickNextWeakest() {
    final masteryCtrl = ref.read(hangulMasteryProvider.notifier);
    final candidates = List<HangulEntry>.from(_filteredEntries)
      ..sort((a, b) {
        final aDue = masteryCtrl.isDueForReview(a.glyph) ? 0 : 1;
        final bDue = masteryCtrl.isDueForReview(b.glyph) ? 0 : 1;
        if (aDue != bDue) {
          return aDue.compareTo(bDue);
        }
        return masteryCtrl
            .stageOf(a.glyph)
            .compareTo(masteryCtrl.stageOf(b.glyph));
      });
    final next = candidates.firstWhere(
      (e) => e.glyph != _target.glyph,
      orElse: () => candidates.first,
    );
    setState(() {
      _target = next;
      _selectedIndex = null;
      _lastCorrect = null;
    });
    ref.read(voiceOverProvider).speakKorean(next.glyph);
  }

  void _selectOption(int index, List<HangulEntry> options) {
    if (_lastCorrect == true) {
      return;
    }
    final chosen = options[index];
    final correct = chosen.glyph == _target.glyph;
    setState(() {
      _selectedIndex = index;
      _lastCorrect = correct;
    });
    if (correct) {
      IeumFeedback.play(FeedbackType.correct);
      ref
          .read(hangulMasteryProvider.notifier)
          .recordReviewResult(_target.glyph, passed: true);
      final expDelta = ExpPolicy.expFor(ExpAwardEvent.hangulStrokeComplete);
      final awarded = ref
          .read(profileProvider.notifier)
          .addExp(expDelta, itemKey: 'hangul_reinforce:${_target.glyph}');
      ref.read(profileProvider.notifier).recordStudySession();
      ref
          .read(dailyQuestProvider.notifier)
          .increment(DailyQuestKind.drillPractice);
      ref.read(studyActivityProvider.notifier).recordActivity(
            kind: StudyActivityKind.hangul,
            correct: true,
            expEarned: awarded ? expDelta : 0,
            completedSession: true,
          );
    } else {
      IeumFeedback.play(FeedbackType.wrong);
      ref
          .read(hangulMasteryProvider.notifier)
          .recordReviewResult(_target.glyph, passed: false);
      ref.read(studyActivityProvider.notifier).recordActivity(
            kind: StudyActivityKind.hangul,
            correct: false,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    final profile = ref.watch(profileProvider);
    final mastery = ref.watch(hangulMasteryProvider);
    final masteryCtrl = ref.read(hangulMasteryProvider.notifier);
    final l10n = IeumL10n.of(profile.preferredLanguage);
    final textTheme = Theme.of(context).textTheme;
    final avgPct = masteryCtrl.overallAverage().round();
    final strongCount = masteryCtrl.masteredCount();
    final entries = _filteredEntries;
    final options = _buildOptions(_target);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.hangulReinforceTitle),
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () {
            IeumFeedback.play(FeedbackType.tap);
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(IeumRoutes.hangul);
            }
          },
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              IeumSpace.m,
              IeumSpace.m,
              IeumSpace.m,
              IeumSpace.s,
            ),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildOverviewCard(
                    tokens: tokens,
                    profile: profile,
                    avgPct: avgPct,
                    strongCount: strongCount,
                    l10n: l10n,
                    textTheme: textTheme,
                  ),
                  const SizedBox(height: IeumSpace.m),
                  _buildDrillCard(
                    tokens: tokens,
                    options: options,
                    mastery: mastery,
                    l10n: l10n,
                    textTheme: textTheme,
                  ),
                  const SizedBox(height: IeumSpace.m),
                  _buildFilterRow(tokens, l10n),
                  const SizedBox(height: IeumSpace.s),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              IeumSpace.m,
              0,
              IeumSpace.m,
              IeumSpace.m,
            ),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: IeumSpace.s,
                crossAxisSpacing: IeumSpace.s,
                childAspectRatio: 0.95,
              ),
              delegate: SliverChildBuilderDelegate(
                (_, idx) {
                  final entry = entries[idx];
                  final pct = mastery[entry.glyph]?.percent ?? 0;
                  final active = entry.glyph == _target.glyph;
                  return _buildLetterCard(
                      tokens, entry, pct, active, textTheme);
                },
                childCount: entries.length,
                addAutomaticKeepAlives: false,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewCard({
    required IeumThemeTokens tokens,
    required dynamic profile,
    required int avgPct,
    required int strongCount,
    required IeumL10n l10n,
    required TextTheme textTheme,
  }) {
    return Container(
      padding: const EdgeInsets.all(IeumSpace.m),
      decoration: BoxDecoration(
        color: tokens.bannerBackground,
        borderRadius: BorderRadius.circular(IeumRadius.l),
        border: Border.all(
          color: tokens.bannerBorder,
          width: tokens.cardBorderWidth,
        ),
      ),
      child: Row(
        children: [
          VoxelAvatar(
            config: profile.avatarConfig,
            size: 56,
            state: _lastCorrect == true
                ? IeumCharacterState.cheer
                : IeumCharacterState.idle,
          ),
          const SizedBox(width: IeumSpace.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${l10n.hangulOverallMastery}: $avgPct%',
                  style: textTheme.titleMedium?.copyWith(
                    color: tokens.onBannerPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: IeumSpace.xs),
                BlockProgress(
                  value: avgPct / 100,
                  totalBlocks: 8,
                  height: IeumSpace.sPlus,
                  fillColor: IeumColors.ochre,
                ),
                const SizedBox(height: IeumSpace.xs),
                Text(
                  l10n.hangulMasteryRatio(
                    strongCount,
                    HangulCatalog.entries.length,
                  ),
                  style: textTheme.bodySmall?.copyWith(
                    color: tokens.onBannerAccent,
                  ),
                ),
                const SizedBox(height: IeumSpace.xxs),
                Text(
                  l10n.hangulReviewModeSubtitle,
                  style: textTheme.labelSmall?.copyWith(
                    color: tokens.onBannerAccent,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrillCard({
    required IeumThemeTokens tokens,
    required List<HangulEntry> options,
    required Map<String, HangulLetterProgress> mastery,
    required IeumL10n l10n,
    required TextTheme textTheme,
  }) {
    final targetPct = mastery[_target.glyph]?.percent ?? 0;
    return PressableBlock(
      padding: const EdgeInsets.all(IeumSpace.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.hangulDrillPrompt,
                      style: textTheme.bodySmall,
                    ),
                    const SizedBox(height: IeumSpace.xs),
                    Text(
                      '${_target.romanization}${_target.sampleWord.isNotEmpty ? ' • ${_target.sampleWord}' : ''}',
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              PressableBlock(
                onTap: () => ref
                    .read(voiceOverProvider)
                    .speakKorean(_target.glyph, rate: 0.75),
                backgroundColor: tokens.secondaryAction,
                borderColor: tokens.secondaryActionBorder,
                borderRadius: IeumRadius.s,
                shadowDepth: IeumElevation.subtle,
                padding: const EdgeInsets.all(IeumSpace.s),
                semanticLabel: l10n.playVoiceOver,
                child: const AnimatedVoxelIcon(
                  assetId: 'ui.icon.speaker',
                  size: 24,
                  playing: false,
                ),
              ),
            ],
          ),
          const SizedBox(height: IeumSpace.xs),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(IeumRadius.pill),
                  child: LinearProgressIndicator(
                    value: targetPct / 100,
                    minHeight: IeumSpace.s,
                    backgroundColor: tokens.surfaceMuted,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      IeumColors.moss,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: IeumSpace.s),
              Text(
                '$targetPct%',
                style: textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: IeumSpace.m),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: IeumSpace.s,
            crossAxisSpacing: IeumSpace.s,
            childAspectRatio: 2.3,
            children: List.generate(options.length, (idx) {
              final opt = options[idx];
              final selected = _selectedIndex == idx;
              final isRight = selected && _lastCorrect == true;
              final isWrong = selected && _lastCorrect == false;
              return PressableBlock(
                onTap: () => _selectOption(idx, options),
                backgroundColor: isRight
                    ? tokens.successFill.withValues(alpha: 0.32)
                    : isWrong
                        ? tokens.dangerFill.withValues(alpha: 0.16)
                        : tokens.surfaceMuted,
                borderColor: isRight
                    ? tokens.successBorder
                    : isWrong
                        ? tokens.dangerFill
                        : tokens.border,
                child: Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isRight) ...[
                        Icon(
                          Icons.check_circle_outline_rounded,
                          size: 18,
                          color: tokens.successText,
                        ),
                        const SizedBox(width: IeumSpace.xs),
                      ] else if (isWrong) ...[
                        Icon(
                          Icons.cancel_outlined,
                          size: 18,
                          color: tokens.dangerText,
                        ),
                        const SizedBox(width: IeumSpace.xs),
                      ],
                      Text(
                        opt.glyph,
                        style: textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: tokens.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
          if (_lastCorrect != null) ...[
            const SizedBox(height: IeumSpace.s),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  _lastCorrect!
                      ? Icons.check_circle_outline_rounded
                      : Icons.cancel_outlined,
                  size: 16,
                  color: _lastCorrect! ? tokens.successText : tokens.dangerText,
                ),
                const SizedBox(width: IeumSpace.xs),
                Text(
                  _lastCorrect!
                      ? '${l10n.correctBanner} +25%'
                      : l10n.wrongBanner,
                  textAlign: TextAlign.center,
                  style: textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color:
                        _lastCorrect! ? tokens.successText : tokens.dangerText,
                  ),
                ),
              ],
            ),
            const SizedBox(height: IeumSpace.s),
            VoxelButton(
              label: l10n.nextButton,
              variant: VoxelButtonVariant.primary,
              expand: true,
              onTap: _pickNextWeakest,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFilterRow(IeumThemeTokens tokens, IeumL10n l10n) {
    final filters = [
      (null, '${l10n.hangulAllFilter} (${HangulCatalog.entries.length})'),
      (HangulKind.consonant, l10n.consonants),
      (HangulKind.vowel, l10n.vowels),
      (HangulKind.syllable, l10n.syllables),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((item) {
          final active = _filter == item.$1;
          return Padding(
            padding: const EdgeInsets.only(right: IeumSpace.s),
            child: PressableBlock(
              onTap: () => setState(() {
                _filter = item.$1;
                if (_filteredEntries.isNotEmpty &&
                    !_filteredEntries.any((e) => e.glyph == _target.glyph)) {
                  _target = _filteredEntries.first;
                  _selectedIndex = null;
                  _lastCorrect = null;
                }
              }),
              feedbackType: FeedbackType.tab,
              backgroundColor: active ? tokens.secondaryAction : tokens.surface,
              borderColor:
                  active ? tokens.secondaryActionBorder : tokens.border,
              borderRadius: IeumRadius.pill,
              shadowDepth: active ? IeumElevation.subtle : IeumElevation.none,
              padding: const EdgeInsets.symmetric(
                horizontal: IeumSpace.m,
                vertical: IeumSpace.xsPlus,
              ),
              child: Text(
                item.$2,
                style: TextStyle(
                  fontSize: IeumTypography.captionSize,
                  fontWeight: FontWeight.w700,
                  color: active ? tokens.onSecondaryAction : tokens.textPrimary,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildLetterCard(
    IeumThemeTokens tokens,
    HangulEntry entry,
    int pct,
    bool active,
    TextTheme textTheme,
  ) {
    final barColor = pct >= 80
        ? IeumColors.moss
        : (pct >= 40 ? IeumColors.ochre : IeumColors.clay);
    return PressableBlock(
      onTap: () {
        setState(() {
          _target = entry;
          _selectedIndex = null;
          _lastCorrect = null;
        });
        ref.read(voiceOverProvider).speakKorean(entry.glyph);
      },
      backgroundColor: active ? tokens.secondaryAction : tokens.surface,
      borderColor: active ? tokens.secondaryActionBorder : tokens.border,
      borderRadius: IeumRadius.m,
      shadowDepth: active ? IeumElevation.subtle : IeumElevation.none,
      padding: const EdgeInsets.all(IeumSpace.s),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            entry.glyph,
            style: textTheme.headlineMedium?.copyWith(
              color: active ? tokens.onSecondaryAction : tokens.textPrimary,
            ),
          ),
          Text(
            entry.romanization,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodySmall?.copyWith(
              color: active ? tokens.onBannerAccent : tokens.textSecondary,
            ),
          ),
          Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(IeumRadius.pill),
                child: LinearProgressIndicator(
                  value: pct / 100,
                  minHeight: IeumSpace.xsPlus,
                  backgroundColor:
                      active ? IeumColors.inkMuted : tokens.surfaceMuted,
                  valueColor: AlwaysStoppedAnimation<Color>(barColor),
                ),
              ),
              const SizedBox(height: IeumSpace.xxs),
              Text(
                '$pct%',
                style: textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: active ? tokens.onSecondaryAction : tokens.textPrimary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
