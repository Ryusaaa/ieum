import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/l10n/ieum_l10n.dart';
import 'package:ieum_app/core/motion/motion_scope.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/core/widgets/ieum_bottom_nav.dart';
import 'package:ieum_app/core/widgets/pressable_block.dart';
import 'package:ieum_app/core/widgets/voxel_button.dart';
import 'package:ieum_app/domain/topik_scoring_engine.dart';
import 'package:ieum_app/features/content/content_controller.dart';
import 'package:ieum_app/features/practice/topik_fullscreen_session.dart';
import 'package:ieum_app/features/practice/topik_setup_sheet.dart';
import 'package:ieum_app/routing/app_router.dart';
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

  Future<void> _openInlineSetupSheet(
    TopikSessionState topikState,
    TopikSessionController topikCtrl,
  ) async {
    final contentState = ref.read(contentControllerProvider);
    final downloadedBooks = contentState.downloaded.values
        .where((meta) => meta.isComplete)
        .map((meta) => meta.book)
        .toList(growable: false);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.ieumTokens.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(IeumRadius.l),
        ),
      ),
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

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.topikTitle),
        leading: IconButton(
          onPressed: () {
            IeumFeedback.play(FeedbackType.tap);
            context.go(IeumRoutes.home);
          },
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(IeumSpace.m),
        children: [
          _buildHeroLaunchCard(
            tokens: tokens,
            textTheme: textTheme,
            topikState: topikState,
            topikCtrl: topikCtrl,
          ),
          const SizedBox(height: IeumSpace.m),
          _buildReadinessCard(
            tokens: tokens,
            textTheme: textTheme,
            readiness: topikState.readiness,
          ),
          const SizedBox(height: IeumSpace.m),
          _buildTargetLevelCard(
            tokens: tokens,
            textTheme: textTheme,
            l10n: l10n,
            chosenTarget: chosenTarget,
            isRefreshing: topikState.isRefreshing,
            onApply: () async {
              IeumFeedback.play(FeedbackType.open);
              await topikCtrl.applyTargetLevel(chosenTarget);
              if (mounted) {
                IeumFeedback.play(FeedbackType.complete);
              }
            },
          ),
        ],
      ),
      bottomNavigationBar: IeumBottomNav(currentIndex: 2, l10n: l10n),
    );
  }

  Widget _buildHeroLaunchCard({
    required IeumThemeTokens tokens,
    required TextTheme textTheme,
    required TopikSessionState topikState,
    required TopikSessionController topikCtrl,
  }) {
    final cfg = topikState.config;
    final modeLabel = cfg.isSimulation ? 'Simulasi' : 'Latihan';
    final sectionLabel = cfg.selectedSection?.label ?? 'Semua bagian';

    return PressableBlock(
      padding: const EdgeInsets.all(IeumSpace.m),
      backgroundColor: tokens.surface,
      borderColor: tokens.border,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Latihan & Simulasi TOPIK',
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: IeumSpace.xs),
          Text(
            'Pilih format, bagian, dan sumber buku langsung di sini. Sesi berjalan layar penuh tanpa distraksi.',
            style: textTheme.bodySmall?.copyWith(color: tokens.textSecondary),
          ),
          const SizedBox(height: IeumSpace.m),
          if (topikState.hasSavedSession) ...[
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
            const SizedBox(height: IeumSpace.s),
          ],
          VoxelButton(
            label: 'Mulai latihan',
            leading: const Icon(Icons.tune_rounded, size: 18),
            variant: VoxelButtonVariant.primary,
            expand: true,
            onTap: () => _openInlineSetupSheet(topikState, topikCtrl),
          ),
          const SizedBox(height: IeumSpace.s),
          PressableBlock(
            onTap: () {
              IeumFeedback.play(FeedbackType.open);
              topikCtrl.startConfiguredSession(cfg);
            },
            backgroundColor: tokens.surfaceMuted,
            borderColor: tokens.border,
            borderRadius: IeumRadius.s,
            shadowDepth: IeumElevation.none,
            padding: const EdgeInsets.symmetric(
              horizontal: IeumSpace.m,
              vertical: IeumSpace.s,
            ),
            child: Row(
              children: [
                Icon(
                  Icons.replay_rounded,
                  size: 18,
                  color: tokens.primaryAction,
                ),
                const SizedBox(width: IeumSpace.s),
                Expanded(
                  child: Text(
                    'Ulangi terakhir: ${cfg.tier.label} · ${cfg.scheme.label} · $modeLabel · $sectionLabel',
                    style: textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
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
    final subtitle = readiness.attemptCount == 0
        ? 'Selesaikan minimal ${TopikReadinessEvaluator.minimumAttemptsForPointEstimate} sesi untuk estimasi kesiapan.'
        : (readiness.isRange
            ? 'Rentang estimasi ${readiness.minPercent}%–${readiness.maxPercent}% (${readiness.attemptCount}/${TopikReadinessEvaluator.minimumAttemptsForPointEstimate} sesi)'
            : 'Estimasi kesiapan ${readiness.weightedPercent}% (${readiness.attemptCount} sesi)');

    return PressableBlock(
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
                const SizedBox(height: IeumSpace.xs),
                Text(
                  subtitle,
                  style: textTheme.bodySmall?.copyWith(
                    color: tokens.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTargetLevelCard({
    required IeumThemeTokens tokens,
    required TextTheme textTheme,
    required IeumL10n l10n,
    required int chosenTarget,
    required bool isRefreshing,
    required Future<void> Function() onApply,
  }) {
    return PressableBlock(
      padding: const EdgeInsets.all(IeumSpace.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Target Level TOPIK', style: textTheme.titleSmall),
          const SizedBox(height: IeumSpace.s),
          Wrap(
            spacing: IeumSpace.xs,
            runSpacing: IeumSpace.xs,
            children: [
              for (var level = 1; level <= _levelCount; level++)
                PressableBlock(
                  onTap: () => setState(() => _pendingLevel = level),
                  feedbackType: FeedbackType.tab,
                  backgroundColor: chosenTarget == level
                      ? tokens.secondaryAction
                      : tokens.surfaceMuted,
                  borderColor: chosenTarget == level
                      ? tokens.secondaryActionBorder
                      : tokens.border,
                  borderRadius: IeumRadius.s,
                  shadowDepth: IeumElevation.none,
                  padding: const EdgeInsets.symmetric(
                    horizontal: IeumSpace.m,
                    vertical: IeumSpace.s,
                  ),
                  child: Text(
                    'L$level',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: chosenTarget == level
                          ? tokens.onSecondaryAction
                          : tokens.textPrimary,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: IeumSpace.m),
          VoxelButton(
            label: isRefreshing ? 'Memperbarui...' : 'Terapkan Target',
            variant: VoxelButtonVariant.secondary,
            isLoading: isRefreshing,
            expand: true,
            onTap: isRefreshing ? null : onApply,
          ),
        ],
      ),
    );
  }
}
