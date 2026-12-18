import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ieum_app/assets/asset_catalog.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/feedback/voice_service.dart';
import 'package:ieum_app/core/l10n/ieum_l10n.dart';
import 'package:ieum_app/core/motion/motion_scope.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/core/widgets/block_progress.dart';
import 'package:ieum_app/core/widgets/ieum_bottom_nav.dart';
import 'package:ieum_app/core/widgets/pressable_block.dart';
import 'package:ieum_app/core/widgets/voxel_button.dart';
import 'package:ieum_app/domain/topik_session.dart';
import 'package:ieum_app/features/rewards/celebration_dialog.dart';
import 'package:ieum_app/models/profile_models.dart';
import 'package:ieum_app/routing/app_router.dart';
import 'package:ieum_app/state/session_controller.dart';
import 'package:ieum_app/state/topik_controller.dart';

class TopikPracticeScreen extends ConsumerStatefulWidget {
  const TopikPracticeScreen({super.key});

  @override
  ConsumerState<TopikPracticeScreen> createState() =>
      _TopikPracticeScreenState();
}

class _TopikPracticeScreenState extends ConsumerState<TopikPracticeScreen> {
  static const int _levelCount = 6;

  bool _focusMode = true;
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

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    final profile = ref.watch(profileProvider);
    final topikState = ref.watch(topikSessionProvider);
    final topikCtrl = ref.read(topikSessionProvider.notifier);
    final l10n = IeumL10n.of(profile.preferredLanguage);
    final questions = topikState.questions;
    final textTheme = Theme.of(context).textTheme;
    final minutes =
        (topikState.remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds =
        (topikState.remainingSeconds % 60).toString().padLeft(2, '0');
    final score = TopikCatalog.scoreAnswers(questions, topikState.answers);
    final chosenTarget = _pendingLevel ?? profile.targetTopikLevel;

    return MotionScope(
      reduceMotionOverride: _focusMode || MotionScope.of(context).reduceMotion,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.topikTitle),
          leading: IconButton(
            onPressed: () {
              IeumFeedback.play(FeedbackType.tap);
              context.go(IeumRoutes.home);
            },
            icon: const Icon(Icons.arrow_back),
          ),
          actions: [
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: IeumSpace.m),
                child: Text(
                  '$minutes:$seconds',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(IeumSpace.m),
          children: [
            _buildHeaderBanner(
              l10n,
              textTheme,
              score,
              questions.length,
              topikState.submitted,
            ),
            const SizedBox(height: IeumSpace.s),
            if (topikState.isRefreshing)
              _buildRefreshingCard(tokens, l10n, textTheme)
            else if (!topikState.examStarted)
              _buildSetupView(
                tokens: tokens,
                chosenTarget: chosenTarget,
                topikState: topikState,
                topikCtrl: topikCtrl,
                l10n: l10n,
                textTheme: textTheme,
              )
            else
              _buildExamPageView(
                tokens: tokens,
                questions: questions,
                preferredLanguage: profile.preferredLanguage,
                topikState: topikState,
                topikCtrl: topikCtrl,
                l10n: l10n,
                textTheme: textTheme,
              ),
          ],
        ),
        bottomNavigationBar: IeumBottomNav(currentIndex: 2, l10n: l10n),
      ),
    );
  }

  Widget _buildSetupView({
    required IeumThemeTokens tokens,
    required int chosenTarget,
    required TopikSessionState topikState,
    required TopikSessionController topikCtrl,
    required IeumL10n l10n,
    required TextTheme textTheme,
  }) {
    final skillChoices = [
      (null, l10n.topikSkillAll, 'world.topik_objects.topik_timer_target'),
      (
        TopikSection.reading,
        l10n.topikSkillReading,
        'world.topik_objects.topik_reading_object',
      ),
      (
        TopikSection.listening,
        l10n.topikSkillListening,
        'world.topik_objects.topik_listening_object',
      ),
      (
        TopikSection.writing,
        l10n.topikSkillWriting,
        'world.topik_objects.topik_writing_object',
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildTargetLevelApplyCard(
          tokens: tokens,
          chosenTarget: chosenTarget,
          isRefreshing: topikState.isRefreshing,
          l10n: l10n,
          textTheme: textTheme,
          onApply: () async {
            IeumFeedback.play(FeedbackType.open);
            await topikCtrl.applyTargetLevel(chosenTarget);
            if (mounted) {
              IeumFeedback.play(FeedbackType.complete);
            }
          },
        ),
        const SizedBox(height: IeumSpace.m),
        PressableBlock(
          padding: const EdgeInsets.all(IeumSpace.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.topikSkillFocusTitle, style: textTheme.titleSmall),
              const SizedBox(height: IeumSpace.s),
              for (var rowIdx = 0; rowIdx < 2; rowIdx++) ...[
                if (rowIdx > 0) const SizedBox(height: IeumSpace.s),
                Row(
                  children: [
                    for (var colIdx = 0; colIdx < 2; colIdx++) ...[
                      if (colIdx > 0) const SizedBox(width: IeumSpace.s),
                      Expanded(
                        child: Builder(
                          builder: (_) {
                            final choice = skillChoices[rowIdx * 2 + colIdx];
                            final active =
                                topikState.selectedSection == choice.$1;
                            return PressableBlock(
                              onTap: () => topikCtrl.selectSection(choice.$1),
                              feedbackType: FeedbackType.tab,
                              backgroundColor: active
                                  ? tokens.secondaryAction
                                  : tokens.surfaceMuted,
                              borderColor: active
                                  ? tokens.secondaryActionBorder
                                  : tokens.border,
                              borderRadius: IeumRadius.s,
                              shadowDepth: active
                                  ? IeumElevation.subtle
                                  : IeumElevation.none,
                              padding: const EdgeInsets.symmetric(
                                horizontal: IeumSpace.s,
                                vertical: IeumSpace.s,
                              ),
                              child: Row(
                                children: [
                                  Image.asset(
                                    AssetCatalog.resolve(choice.$3),
                                    width: 28,
                                    height: 28,
                                  ),
                                  const SizedBox(width: IeumSpace.xs),
                                  Expanded(
                                    child: Text(
                                      choice.$2,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: IeumTypography.captionSize,
                                        fontWeight: FontWeight.w700,
                                        color: active
                                            ? tokens.onSecondaryAction
                                            : tokens.textPrimary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ],
                ),
              ],
              const SizedBox(height: IeumSpace.m),
              Text(
                '${topikState.questions.length} ${l10n.topikTitle}',
                textAlign: TextAlign.center,
                style: textTheme.bodySmall,
              ),
              const SizedBox(height: IeumSpace.s),
              VoxelButton(
                label: l10n.topikStartExamCta,
                variant: VoxelButtonVariant.primary,
                expand: true,
                onTap: topikCtrl.startExam,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildExamPageView({
    required IeumThemeTokens tokens,
    required List<TopikQuestion> questions,
    required PreferredLanguage preferredLanguage,
    required TopikSessionState topikState,
    required TopikSessionController topikCtrl,
    required IeumL10n l10n,
    required TextTheme textTheme,
  }) {
    if (questions.isEmpty) {
      return const SizedBox.shrink();
    }
    final idx = topikState.currentIndex.clamp(0, questions.length - 1);
    final currentQuestion = questions[idx];
    final isFirst = idx == 0;
    final isLast = idx == questions.length - 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.topikQuestionCounter(idx + 1, questions.length),
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: tokens.textPrimary,
                ),
              ),
            ),
            TextButton(
              onPressed: topikCtrl.returnToSetup,
              child: Text(l10n.topikChangeFocusCta),
            ),
          ],
        ),
        BlockProgress(
          value: (idx + 1) / questions.length,
          totalBlocks: questions.length.clamp(2, 12),
          height: IeumSpace.sPlus,
        ),
        const SizedBox(height: IeumSpace.m),
        _buildQuestionCard(
          tokens,
          currentQuestion,
          preferredLanguage,
          topikState,
          l10n,
          textTheme,
        ),
        const SizedBox(height: IeumSpace.m),
        Row(
          children: [
            Expanded(
              child: VoxelButton(
                label: l10n.prevButton,
                variant: VoxelButtonVariant.surface,
                onTap: isFirst ? null : topikCtrl.previousQuestion,
              ),
            ),
            const SizedBox(width: IeumSpace.s),
            if (!isLast)
              Expanded(
                child: VoxelButton(
                  label: l10n.nextQuestionButton,
                  variant: VoxelButtonVariant.primary,
                  onTap: topikCtrl.nextQuestion,
                ),
              )
            else
              Expanded(
                child: VoxelButton(
                  label: l10n.submitExam,
                  variant: VoxelButtonVariant.success,
                  feedbackType: FeedbackType.complete,
                  onTap: topikState.submitted
                      ? null
                      : () {
                          final prevLevel =
                              ref.read(profileProvider).stats.level;
                          ref.read(profileProvider.notifier).addExp(20);
                          topikCtrl.submit();
                          final updated = ref.read(profileProvider);
                          showCelebrationMoment(
                            context: context,
                            kind: updated.stats.level > prevLevel
                                ? CelebrationKind.levelUp
                                : CelebrationKind.lessonComplete,
                            profile: updated,
                            l10n: l10n,
                          );
                        },
                ),
              ),
          ],
        ),
        const SizedBox(height: IeumSpace.s),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: IeumSpace.xs,
          runSpacing: IeumSpace.xs,
          children: List.generate(questions.length, (i) {
            final answered = topikState.answers.containsKey(questions[i].id);
            final current = i == idx;
            return PressableBlock(
              onTap: () => topikCtrl.goToQuestion(i),
              backgroundColor: current
                  ? tokens.secondaryAction
                  : (answered ? tokens.badgeAccent : tokens.surface),
              borderColor: current
                  ? tokens.secondaryActionBorder
                  : (answered ? tokens.badgeAccentBorder : tokens.border),
              borderRadius: IeumRadius.s,
              shadowDepth: current ? IeumElevation.subtle : IeumElevation.none,
              padding: const EdgeInsets.symmetric(
                horizontal: IeumSpace.sPlus,
                vertical: IeumSpace.xs,
              ),
              child: Text(
                '${i + 1}',
                style: TextStyle(
                  fontSize: IeumTypography.captionSize,
                  fontWeight: FontWeight.w700,
                  color: current
                      ? tokens.onSecondaryAction
                      : (answered ? tokens.onBadgeAccent : tokens.textPrimary),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildTargetLevelApplyCard({
    required IeumThemeTokens tokens,
    required int chosenTarget,
    required bool isRefreshing,
    required IeumL10n l10n,
    required TextTheme textTheme,
    required VoidCallback onApply,
  }) {
    return PressableBlock(
      padding: const EdgeInsets.all(IeumSpace.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.targetTopikTitle, style: textTheme.bodySmall),
          const SizedBox(height: IeumSpace.xs),
          Row(
            children: List.generate(_levelCount, (idx) {
              final level = idx + 1;
              final active = level == chosenTarget;
              final isLast = idx == _levelCount - 1;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: isLast ? 0 : IeumSpace.xs),
                  child: PressableBlock(
                    onTap: isRefreshing
                        ? null
                        : () => setState(() => _pendingLevel = level),
                    feedbackType: FeedbackType.toggle,
                    backgroundColor:
                        active ? tokens.secondaryAction : tokens.surfaceMuted,
                    borderColor:
                        active ? tokens.secondaryActionBorder : tokens.border,
                    borderRadius: IeumRadius.s,
                    padding: const EdgeInsets.symmetric(
                      vertical: IeumSpace.xsPlus,
                    ),
                    child: Center(
                      child: Text(
                        '$level',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: active
                              ? tokens.onSecondaryAction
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
          VoxelButton(
            label: l10n.applyTargetCta,
            variant: VoxelButtonVariant.secondary,
            expand: true,
            isLoading: isRefreshing,
            onTap: isRefreshing ? null : onApply,
          ),
        ],
      ),
    );
  }

  Widget _buildRefreshingCard(
    IeumThemeTokens tokens,
    IeumL10n l10n,
    TextTheme textTheme,
  ) {
    return Container(
      padding: const EdgeInsets.all(IeumSpace.l),
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(IeumRadius.m),
        border: Border.all(
          color: tokens.border,
          width: tokens.cardBorderWidth,
        ),
      ),
      child: Column(
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: IeumSpace.m),
          Text(
            l10n.refreshingQuestionsLabel,
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: IeumSpace.s),
          const LinearProgressIndicator(),
        ],
      ),
    );
  }

  Widget _buildHeaderBanner(
    IeumL10n l10n,
    TextTheme textTheme,
    int score,
    int total,
    bool submitted,
  ) {
    return PressableBlock(
      padding: const EdgeInsets.all(IeumSpace.m),
      child: Row(
        children: [
          Image.asset(
            AssetCatalog.resolve('world.topik_objects.topik_timer_target'),
            width: 52,
            height: 52,
          ),
          const SizedBox(width: IeumSpace.s),
          Expanded(
            child: Text(
              submitted ? l10n.scoreResult(score, total) : l10n.topikTitle,
              style: textTheme.titleMedium,
            ),
          ),
          Row(
            children: [
              Text(l10n.focusMode, style: textTheme.bodySmall),
              Switch(
                value: _focusMode,
                onChanged: (v) {
                  IeumFeedback.play(
                    v ? FeedbackType.toggle : FeedbackType.toggleOff,
                  );
                  setState(() => _focusMode = v);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionCard(
    IeumThemeTokens tokens,
    TopikQuestion q,
    PreferredLanguage preferredLanguage,
    TopikSessionState topikState,
    IeumL10n l10n,
    TextTheme textTheme,
  ) {
    final chosen = topikState.answers[q.id];
    final explanation = q.explanationFor(preferredLanguage);

    return PressableBlock(
      padding: const EdgeInsets.all(IeumSpace.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${q.section.label}: ${q.promptFor(preferredLanguage)}',
                  style: textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (q.section == TopikSection.listening || q.speechScript != null)
                PressableBlock(
                  onTap: () =>
                      ref.read(voiceOverProvider).speakKorean(q.ttsText),
                  backgroundColor: tokens.secondaryAction,
                  borderColor: tokens.secondaryActionBorder,
                  borderRadius: IeumRadius.s,
                  shadowDepth: IeumElevation.subtle,
                  padding: const EdgeInsets.all(IeumSpace.s),
                  child: Image.asset(
                    AssetCatalog.resolve('ui.icon.speaker'),
                    width: 22,
                    height: 22,
                  ),
                ),
            ],
          ),
          const SizedBox(height: IeumSpace.m),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: List.generate(q.options.length, (idx) {
              final selected = chosen == idx;
              final isCorrectChoice =
                  topikState.submitted && idx == q.correctIndex;
              final isWrongChoice =
                  topikState.submitted && selected && idx != q.correctIndex;
              final backgroundColor = isCorrectChoice
                  ? tokens.successFill.withValues(alpha: 0.32)
                  : isWrongChoice
                      ? tokens.dangerFill.withValues(alpha: 0.16)
                      : (!topikState.submitted && selected)
                          ? tokens.secondaryAction
                          : tokens.surfaceMuted;
              final borderColor = isCorrectChoice
                  ? tokens.successBorder
                  : isWrongChoice
                      ? tokens.dangerFill
                      : (!topikState.submitted && selected)
                          ? tokens.secondaryActionBorder
                          : tokens.border;
              final textColor = (!topikState.submitted && selected)
                  ? tokens.onSecondaryAction
                  : tokens.textPrimary;
              final statusIcon = isCorrectChoice
                  ? Icon(
                      Icons.check_circle_outline_rounded,
                      size: 20,
                      color: tokens.successText,
                    )
                  : isWrongChoice
                      ? Icon(
                          Icons.cancel_outlined,
                          size: 20,
                          color: tokens.dangerText,
                        )
                      : Icon(
                          (!topikState.submitted && selected)
                              ? Icons.radio_button_checked_rounded
                              : Icons.radio_button_unchecked_rounded,
                          size: 20,
                          color: (!topikState.submitted && selected)
                              ? tokens.onSecondaryAction
                              : tokens.textSecondary,
                        );

              return Padding(
                padding: const EdgeInsets.only(bottom: IeumSpace.s),
                child: PressableBlock(
                  onTap: topikState.submitted
                      ? null
                      : () => ref
                          .read(topikSessionProvider.notifier)
                          .selectAnswer(q.id, idx),
                  backgroundColor: backgroundColor,
                  borderColor: borderColor,
                  borderRadius: IeumRadius.s,
                  shadowDepth: (!topikState.submitted && selected)
                      ? IeumElevation.subtle
                      : IeumElevation.none,
                  padding: const EdgeInsets.symmetric(
                    horizontal: IeumSpace.m,
                    vertical: IeumSpace.sPlus,
                  ),
                  child: Row(
                    children: [
                      statusIcon,
                      const SizedBox(width: IeumSpace.s),
                      Expanded(
                        child: Text(
                          '${idx + 1}. ${q.options[idx]}',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: textColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
          if (topikState.submitted && explanation.isNotEmpty) ...[
            const SizedBox(height: IeumSpace.xs),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  chosen == q.correctIndex
                      ? Icons.check_circle_outline_rounded
                      : Icons.cancel_outlined,
                  size: 16,
                  color: chosen == q.correctIndex
                      ? tokens.successText
                      : tokens.dangerText,
                ),
                const SizedBox(width: IeumSpace.xs),
                Expanded(
                  child: Text(
                    '${l10n.explanationLabel}: $explanation',
                    style: textTheme.bodySmall?.copyWith(
                      color: chosen == q.correctIndex
                          ? tokens.successText
                          : tokens.dangerText,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
