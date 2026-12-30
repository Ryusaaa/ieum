import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/l10n/ieum_l10n.dart';
import 'package:ieum_app/core/motion/motion_scope.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/core/widgets/animated_voxel_icon.dart';
import 'package:ieum_app/core/widgets/block_progress.dart';
import 'package:ieum_app/core/widgets/ieum_bottom_nav.dart';
import 'package:ieum_app/core/widgets/ieum_dialog.dart';
import 'package:ieum_app/core/widgets/pressable_block.dart';
import 'package:ieum_app/core/widgets/voxel_button.dart';
import 'package:ieum_app/domain/topik_scoring_engine.dart';
import 'package:ieum_app/domain/topik_session.dart';
import 'package:ieum_app/features/content/content_controller.dart';
import 'package:ieum_app/features/practice/topik_fullscreen_session.dart';
import 'package:ieum_app/features/practice/topik_setup_sheet.dart';
import 'package:ieum_app/state/session_controller.dart';
import 'package:ieum_app/state/topik_controller.dart';

class TopikPracticeScreen extends ConsumerStatefulWidget {
  const TopikPracticeScreen({
    super.key,
    this.setSystemUiMode,
  });

  final SystemUiModeSetter? setSystemUiMode;

  @override
  ConsumerState<TopikPracticeScreen> createState() =>
      _TopikPracticeScreenState();
}

class _TopikPracticeScreenState extends ConsumerState<TopikPracticeScreen> {
  static const int _levelCount = 6;
  static const double _badgeSize = 52;
  static const int _quickCount = 10;
  static const int _readinessBlocks = 6;

  int? _pendingLevel;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        ref.read(topikSessionProvider.notifier).tickSecond();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  TopikExamTier _tierForLevel(int level) =>
      level <= 2 ? TopikExamTier.topik1 : TopikExamTier.topik2;

  Future<void> _selectLevel(
    int level,
    TopikSessionController topikCtrl,
  ) async {
    IeumFeedback.play(FeedbackType.tab);
    setState(() => _pendingLevel = level);
    await topikCtrl.applyTargetLevel(level);
    if (mounted) {
      IeumFeedback.play(FeedbackType.complete);
    }
  }

  Future<void> _openInlineSetupSheet(
    TopikSessionState topikState,
    TopikSessionController topikCtrl,
  ) async {
    final contentState = ref.read(contentControllerProvider);
    final downloadedBooks = contentState.downloaded.values
        .where((meta) => meta.isComplete)
        .map((meta) => meta.book)
        .toList(growable: false);

    await showIeumBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        return TopikSetupSheet(
          initialConfig: topikState.config,
          downloadedBooks: downloadedBooks,
          onStart: (chosenConfig) {
            Navigator.of(sheetContext).pop();
            topikCtrl.startConfiguredSession(chosenConfig);
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    final profile = ref.watch(profileProvider);
    final topikState = ref.watch(topikSessionProvider);
    final topikCtrl = ref.read(topikSessionProvider.notifier);
    final l10n = IeumL10n.of(profile.preferredLanguage);
    final textTheme = Theme.of(context).textTheme;
    final chosenTarget = _pendingLevel ?? profile.targetTopikLevel;

    if (topikState.examStarted) {
      return MotionScope(
        reduceMotionOverride: true,
        child: widget.setSystemUiMode != null
            ? TopikFullscreenSessionView(
                preferredLanguage: profile.preferredLanguage,
                setSystemUiMode: widget.setSystemUiMode!,
              )
            : TopikFullscreenSessionView(
                preferredLanguage: profile.preferredLanguage,
              ),
      );
    }

    final tier = _tierForLevel(chosenTarget);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildTopHeader(tokens, l10n.topikTitle),
            Expanded(
              child: ClipRect(
                child: ListView(
                  padding: const EdgeInsets.all(IeumSpace.m),
                  children: [
                    _buildLevelTabs(tokens, chosenTarget, topikCtrl),
                    if (topikState.isRefreshing) ...[
                      const SizedBox(height: IeumSpace.s),
                      const LinearProgressIndicator(),
                    ],
                    const SizedBox(height: IeumSpace.mMinus),
                    _buildQuickHeroCard(
                      tokens: tokens,
                      textTheme: textTheme,
                      chosenTarget: chosenTarget,
                      tier: tier,
                      topikState: topikState,
                      topikCtrl: topikCtrl,
                    ),
                    if (topikState.hasSavedSession) ...[
                      const SizedBox(height: IeumSpace.s),
                      VoxelButton(
                        label: 'Lanjutkan Sesi Tersimpan',
                        leading: const Icon(Icons.restore_rounded, size: 18),
                        variant: VoxelButtonVariant.secondary,
                        expand: true,
                        onTap: () {
                          IeumFeedback.play(FeedbackType.open);
                          topikCtrl.resumeSavedSession();
                        },
                      ),
                    ],
                    const SizedBox(height: IeumSpace.mMinus),
                    _buildPresetTile(
                      tokens: tokens,
                      textTheme: textTheme,
                      title: 'Simulasi penuh ${tier.label}',
                      subtitle: 'PBT · Listening + Reading · berwaktu',
                      onTap: () {
                        IeumFeedback.play(FeedbackType.open);
                        topikCtrl.startConfiguredSession(
                          topikState.config.copyWith(
                            scheme: TopikExamScheme.pbt,
                            tier: tier,
                            mode: TopikPracticeMode.simulation,
                            clearSection: true,
                            instantFeedback: false,
                            timerEnabled: true,
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: IeumSpace.mMinus),
                    _buildPresetTile(
                      tokens: tokens,
                      textTheme: textTheme,
                      title: 'Ulangi yang salah',
                      subtitle: 'Latihan ulang soal yang perlu diperkuat',
                      onTap: () {
                        IeumFeedback.play(FeedbackType.open);
                        topikCtrl.startConfiguredSession(
                          topikState.config.copyWith(
                            tier: tier,
                            mode: TopikPracticeMode.practice,
                            clearSection: true,
                            questionCount: _quickCount,
                            instantFeedback: true,
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: IeumSpace.mMinus),
                    VoxelButton(
                      label: 'Atur sendiri: bagian, sumber buku, jumlah',
                      variant: VoxelButtonVariant.surface,
                      expand: true,
                      onTap: () => _openInlineSetupSheet(topikState, topikCtrl),
                    ),
                    const SizedBox(height: IeumSpace.mMinus),
                    _buildReadinessCard(
                      tokens: tokens,
                      textTheme: textTheme,
                      readiness: topikState.readiness,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: IeumBottomNav(currentIndex: 2, l10n: l10n),
    );
  }

  Widget _buildTopHeader(IeumThemeTokens tokens, String title) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        IeumSpace.m,
        IeumSpace.sPlus,
        IeumSpace.m,
        IeumSpace.sPlus,
      ),
      decoration: BoxDecoration(
        color: tokens.background,
        border: Border(
          bottom: BorderSide(
            color: tokens.border,
            width: tokens.cardBorderWidth,
          ),
        ),
      ),
      child: Text(
        title,
        style: TextStyle(
          fontFamily: IeumTypography.displayFontFamily,
          fontSize: IeumTypography.titleSize,
          color: tokens.textPrimary,
        ),
      ),
    );
  }

  Widget _buildLevelTabs(
    IeumThemeTokens tokens,
    int chosenTarget,
    TopikSessionController topikCtrl,
  ) {
    return Row(
      children: [
        for (var level = 1; level <= _levelCount; level++) ...[
          if (level > 1) const SizedBox(width: IeumSpace.xsPlus),
          Expanded(
            child: PressableBlock(
              key: ValueKey('topik_level_$level'),
              onTap: () => _selectLevel(level, topikCtrl),
              feedbackType: FeedbackType.tab,
              backgroundColor: chosenTarget == level
                  ? tokens.bannerBackground
                  : tokens.surface,
              borderColor: chosenTarget == level
                  ? tokens.bannerBackground
                  : tokens.border,
              borderRadius: IeumRadius.s,
              shadowDepth: IeumElevation.none,
              padding: const EdgeInsets.symmetric(vertical: IeumSpace.mMinus),
              child: Center(
                child: Text(
                  '$level',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: chosenTarget == level
                        ? tokens.onBannerPrimary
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

  Widget _buildQuickHeroCard({
    required IeumThemeTokens tokens,
    required TextTheme textTheme,
    required int chosenTarget,
    required TopikExamTier tier,
    required TopikSessionState topikState,
    required TopikSessionController topikCtrl,
  }) {
    return Container(
      padding: const EdgeInsets.all(IeumSpace.m),
      decoration: BoxDecoration(
        color: tokens.bannerBackground,
        borderRadius: BorderRadius.circular(IeumRadius.m),
        border: Border.all(
          color: tokens.bannerBorder,
          width: tokens.cardBorderWidth,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              AnimatedVoxelIcon(
                assetId:
                    'sprite.v04.ui_badge_topik${chosenTarget.clamp(1, _levelCount)}_shine',
                size: _badgeSize,
              ),
              const SizedBox(width: IeumSpace.mMinus),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Latihan cepat',
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: tokens.onBannerPrimary,
                      ),
                    ),
                    const SizedBox(height: IeumSpace.xxs),
                    Text(
                      '10 soal · Reading · dengan pembahasan',
                      style: textTheme.bodySmall?.copyWith(
                        color: tokens.onBannerAccent,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: IeumSpace.mMinus),
          VoxelButton(
            label: 'Mulai',
            variant: VoxelButtonVariant.primary,
            expand: true,
            onTap: () {
              IeumFeedback.play(FeedbackType.open);
              topikCtrl.startConfiguredSession(
                topikState.config.copyWith(
                  scheme: TopikExamScheme.pbt,
                  tier: tier,
                  mode: TopikPracticeMode.practice,
                  selectedSection: TopikSection.reading,
                  questionCount: _quickCount,
                  instantFeedback: true,
                  timerEnabled: false,
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPresetTile({
    required IeumThemeTokens tokens,
    required TextTheme textTheme,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return PressableBlock(
      onTap: onTap,
      backgroundColor: tokens.surface,
      borderColor: tokens.border,
      borderRadius: IeumRadius.m,
      padding: const EdgeInsets.all(IeumSpace.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: tokens.textPrimary,
            ),
          ),
          const SizedBox(height: IeumSpace.xxs),
          Text(
            subtitle,
            style: textTheme.bodySmall?.copyWith(
              color: tokens.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReadinessCard({
    required IeumThemeTokens tokens,
    required TextTheme textTheme,
    required TopikReadinessResult readiness,
  }) {
    final pct = readiness.weightedPercent.clamp(0, 100);
    final subtitle = readiness.attemptCount == 0
        ? 'Selesaikan minimal ${TopikReadinessEvaluator.minimumAttemptsForPointEstimate} sesi. Perkiraan, bukan skor resmi.'
        : 'Dari ${readiness.attemptCount} sesi. Perkiraan, bukan skor resmi.';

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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Perkiraan kesiapan $pct%',
            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: IeumSpace.s),
          BlockProgress(
            value: pct / 100,
            totalBlocks: _readinessBlocks,
            height: IeumSpace.sPlus,
          ),
          const SizedBox(height: IeumSpace.s),
          Text(
            subtitle,
            style: textTheme.bodySmall?.copyWith(color: tokens.textSecondary),
          ),
        ],
      ),
    );
  }
}
