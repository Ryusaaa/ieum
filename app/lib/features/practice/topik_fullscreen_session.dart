import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/feedback/voice_service.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/core/widgets/ieum_dialog.dart';
import 'package:ieum_app/core/widgets/practice_feedback_popup.dart';
import 'package:ieum_app/core/widgets/pressable_block.dart';
import 'package:ieum_app/core/widgets/voxel_button.dart';
import 'package:ieum_app/domain/topik_session.dart';
import 'package:ieum_app/features/practice/topik_result_view.dart';
import 'package:ieum_app/models/profile_models.dart';
import 'package:ieum_app/state/topik_controller.dart';

typedef SystemUiModeSetter = Future<void> Function(SystemUiMode mode);

Future<void> _defaultSystemUiModeSetter(SystemUiMode mode) {
  return SystemChrome.setEnabledSystemUIMode(mode);
}

class TopikFullscreenSessionView extends ConsumerStatefulWidget {
  const TopikFullscreenSessionView({
    super.key,
    required this.preferredLanguage,
    this.setSystemUiMode = _defaultSystemUiModeSetter,
  });

  final PreferredLanguage preferredLanguage;
  final SystemUiModeSetter setSystemUiMode;

  @override
  ConsumerState<TopikFullscreenSessionView> createState() =>
      _TopikFullscreenSessionViewState();
}

class _TopikFullscreenSessionViewState
    extends ConsumerState<TopikFullscreenSessionView>
    with WidgetsBindingObserver {
  bool _showSummaryOnly = false;
  late final VoiceOverService _voiceOver;

  @override
  void initState() {
    super.initState();
    _voiceOver = ref.read(voiceOverProvider);
    WidgetsBinding.instance.addObserver(this);
    widget.setSystemUiMode(SystemUiMode.immersiveSticky);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _voiceOver.stop();
    widget.setSystemUiMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  Future<void> _handleOptionTap(
    TopikSessionState topikState,
    TopikSessionController topikCtrl,
    TopikQuestion current,
    int optionIndex,
  ) async {
    topikCtrl.selectAnswer(current.id, optionIndex);
    if (!topikState.config.effectiveInstantFeedback) {
      IeumFeedback.play(FeedbackType.tap);
      return;
    }
    final isCorrect =
        current.hasAnswerKey && optionIndex == current.correctIndex;
    IeumFeedback.play(isCorrect ? FeedbackType.correct : FeedbackType.wrong);
    final answerText = current.hasAnswerKey
        ? 'Jawaban benar: ${current.options[current.correctIndex]}'
        : 'Soal tanpa kunci jawaban';
    final detail = current.explanationFor(widget.preferredLanguage).trim();
    final explanation =
        detail.isNotEmpty ? '$answerText\n\n$detail' : answerText;
    await showPracticeFeedbackPopup(
      context: context,
      isCorrect: isCorrect,
      title: isCorrect ? 'Jawaban Benar' : 'Kurang Tepat',
      explanation: explanation,
      continueLabel: topikState.currentIndex < topikState.questions.length - 1
          ? 'Lanjut'
          : 'Selesai',
    );
    if (!mounted) {
      return;
    }
    if (topikState.currentIndex < topikState.questions.length - 1) {
      topikCtrl.nextQuestion();
    } else {
      topikCtrl.submit();
      setState(() => _showSummaryOnly = true);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      ref.read(topikSessionProvider.notifier).tickSecond();
    }
  }

  Future<void> _confirmExit() async {
    final topikState = ref.read(topikSessionProvider);
    final topikCtrl = ref.read(topikSessionProvider.notifier);
    if (topikState.submitted) {
      await widget.setSystemUiMode(SystemUiMode.edgeToEdge);
      topikCtrl.returnToSetup();
      return;
    }

    final action = await showIeumDialog<String>(
      context: context,
      builder: (dialogContext) {
        final tokens = dialogContext.ieumTokens;
        return AlertDialog(
          backgroundColor: tokens.surface,
          title: const Text('Keluar dari Sesi?'),
          content: const Text(
            'Kamu bisa melanjutkan sesi, menyimpan progres untuk dilanjutkan nanti, atau mengakhiri sesi sekarang.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop('continue'),
              child: const Text('Lanjut'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop('save_exit'),
              child: const Text('Simpan & keluar'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop('end'),
              child: Text(
                'Akhiri',
                style: TextStyle(color: tokens.dangerText),
              ),
            ),
          ],
        );
      },
    );

    if (!mounted || action == null || action == 'continue') {
      return;
    }
    if (action == 'save_exit') {
      await widget.setSystemUiMode(SystemUiMode.edgeToEdge);
      await topikCtrl.saveAndExitSession();
    } else if (action == 'end') {
      topikCtrl.submit();
    }
  }

  Future<void> _openQuestionNavigator(
    TopikSessionState topikState,
    TopikSessionController topikCtrl,
  ) async {
    await showIeumBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        final tokens = sheetContext.ieumTokens;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(IeumSpace.m),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Navigator Soal (${topikState.answers.length}/${topikState.questions.length} terjawab)',
                  style: Theme.of(sheetContext).textTheme.titleMedium,
                ),
                const SizedBox(height: IeumSpace.m),
                Flexible(
                  child: GridView.builder(
                    shrinkWrap: true,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 5,
                      mainAxisSpacing: IeumSpace.s,
                      crossAxisSpacing: IeumSpace.s,
                    ),
                    itemCount: topikState.questions.length,
                    itemBuilder: (_, idx) {
                      final q = topikState.questions[idx];
                      final answered = topikState.answers.containsKey(q.id);
                      final isCurrent = idx == topikState.currentIndex;
                      return PressableBlock(
                        onTap: () {
                          topikCtrl.goToQuestion(idx);
                          Navigator.of(sheetContext).pop();
                        },
                        backgroundColor: isCurrent
                            ? tokens.primaryAction
                            : (answered
                                ? tokens.successFill
                                : tokens.surfaceMuted),
                        borderColor: isCurrent
                            ? tokens.primaryActionBorder
                            : tokens.border,
                        borderRadius: IeumRadius.s,
                        shadowDepth: IeumElevation.none,
                        padding: EdgeInsets.zero,
                        child: Center(
                          child: Text(
                            '${idx + 1}',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: isCurrent
                                  ? tokens.onPrimaryAction
                                  : (answered
                                      ? tokens.onSuccessFill
                                      : tokens.textPrimary),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    final topikState = ref.watch(topikSessionProvider);
    final topikCtrl = ref.read(topikSessionProvider.notifier);
    final textTheme = Theme.of(context).textTheme;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _confirmExit();
        }
      },
      child: Scaffold(
        backgroundColor: tokens.background,
        body: SafeArea(
          child: topikState.submitted && _showSummaryOnly
              ? TopikResultView(
                  evaluation: topikState.lastEvaluation!,
                  readiness: topikState.readiness,
                  writingSelfMin: topikState.writingSelfScoreMin,
                  writingSelfMax: topikState.writingSelfScoreMax,
                  onWritingRangeChanged: topikCtrl.setWritingSelfScoreRange,
                  onReviewQuestions: () =>
                      setState(() => _showSummaryOnly = false),
                  onBackToTopik: () async {
                    await widget.setSystemUiMode(SystemUiMode.edgeToEdge);
                    topikCtrl.returnToSetup();
                  },
                )
              : _buildMinimalExamChrome(
                  tokens: tokens,
                  textTheme: textTheme,
                  topikState: topikState,
                  topikCtrl: topikCtrl,
                ),
        ),
      ),
    );
  }

  Widget _buildMinimalExamChrome({
    required IeumThemeTokens tokens,
    required TextTheme textTheme,
    required TopikSessionState topikState,
    required TopikSessionController topikCtrl,
  }) {
    if (topikState.questions.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(IeumSpace.l),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Tidak ada soal tersedia untuk filter ini.'),
              const SizedBox(height: IeumSpace.m),
              VoxelButton(
                label: 'Kembali',
                onTap: topikCtrl.returnToSetup,
              ),
            ],
          ),
        ),
      );
    }

    final current = topikState.questions[topikState.currentIndex];
    final selected = topikState.answers[current.id];
    final minutes =
        (topikState.remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds =
        (topikState.remainingSeconds % 60).toString().padLeft(2, '0');
    final showFeedback = topikState.submitted ||
        (topikState.config.effectiveInstantFeedback && selected != null);

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: IeumSpace.m,
            vertical: IeumSpace.s,
          ),
          decoration: BoxDecoration(
            color: tokens.surface,
            border: Border(bottom: BorderSide(color: tokens.border)),
          ),
          child: Row(
            children: [
              IconButton(
                tooltip: 'Keluar sesi',
                onPressed: _confirmExit,
                icon: const Icon(Icons.close),
              ),
              Text(
                '${topikState.currentIndex + 1} / ${topikState.questions.length}',
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              if (topikState.config.effectiveTimerEnabled) ...[
                Text(
                  '$minutes:$seconds',
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                if (!topikState.config.isSimulation && !topikState.submitted)
                  IconButton(
                    tooltip: topikState.isPaused ? 'Lanjut timer' : 'Jeda',
                    onPressed: topikCtrl.togglePause,
                    icon: Icon(
                      topikState.isPaused
                          ? Icons.play_arrow_rounded
                          : Icons.pause_rounded,
                    ),
                  ),
              ],
              IconButton(
                tooltip: 'Navigator soal',
                onPressed: () => _openQuestionNavigator(topikState, topikCtrl),
                icon: const Icon(Icons.grid_view_rounded),
              ),
            ],
          ),
        ),
        Expanded(
          child: topikState.isPaused
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Sesi Dijeda', style: textTheme.titleLarge),
                      const SizedBox(height: IeumSpace.m),
                      VoxelButton(
                        label: 'Lanjutkan',
                        leading: const Icon(Icons.play_arrow_rounded, size: 18),
                        onTap: topikCtrl.togglePause,
                      ),
                    ],
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(IeumSpace.m),
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: IeumSpace.s,
                            vertical: IeumSpace.xs,
                          ),
                          decoration: BoxDecoration(
                            color: tokens.surfaceMuted,
                            borderRadius:
                                BorderRadius.circular(IeumRadius.pill),
                            border: Border.all(color: tokens.border),
                          ),
                          child: Text(
                            current.section.label,
                            style: textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (!current.hasAnswerKey) ...[
                          const SizedBox(width: IeumSpace.s),
                          Text(
                            'Tanpa kunci (tidak dihitung)',
                            style: textTheme.bodySmall?.copyWith(
                              color: tokens.textSecondary,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: IeumSpace.m),
                    Text(
                      current.promptFor(widget.preferredLanguage),
                      style: textTheme.titleMedium?.copyWith(height: 1.45),
                    ),
                    if (current.section == TopikSection.listening) ...[
                      const SizedBox(height: IeumSpace.m),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: VoxelButton(
                          label: 'Putar Audio (TTS)',
                          leading: Icon(
                            Icons.volume_up_rounded,
                            size: 18,
                            color: tokens.onSecondaryAction,
                          ),
                          variant: VoxelButtonVariant.secondary,
                          onTap: () {
                            ref
                                .read(voiceOverProvider)
                                .speakKorean(current.ttsText);
                          },
                        ),
                      ),
                    ],
                    const SizedBox(height: IeumSpace.m),
                    for (var i = 0; i < current.options.length; i++) ...[
                      if (i > 0) const SizedBox(height: IeumSpace.s),
                      _buildOptionTile(
                        tokens: tokens,
                        index: i,
                        label: current.options[i],
                        isSelected: selected == i,
                        showFeedback: showFeedback,
                        isCorrect:
                            current.hasAnswerKey && i == current.correctIndex,
                        onTap: topikState.submitted
                            ? null
                            : () => _handleOptionTap(
                                  topikState,
                                  topikCtrl,
                                  current,
                                  i,
                                ),
                      ),
                    ],
                    if (showFeedback &&
                        current
                            .explanationFor(widget.preferredLanguage)
                            .isNotEmpty) ...[
                      const SizedBox(height: IeumSpace.m),
                      PressableBlock(
                        padding: const EdgeInsets.all(IeumSpace.m),
                        backgroundColor: tokens.surfaceMuted,
                        shadowDepth: IeumElevation.none,
                        child: Text(
                          current.explanationFor(widget.preferredLanguage),
                          style: textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ],
                ),
        ),
        Container(
          padding: const EdgeInsets.all(IeumSpace.m),
          decoration: BoxDecoration(
            color: tokens.surface,
            border: Border(top: BorderSide(color: tokens.border)),
          ),
          child: Row(
            children: [
              Expanded(
                child: VoxelButton(
                  label: 'Sebelumnya',
                  variant: VoxelButtonVariant.secondary,
                  onTap: topikState.currentIndex > 0
                      ? topikCtrl.previousQuestion
                      : null,
                ),
              ),
              const SizedBox(width: IeumSpace.s),
              Expanded(
                child: topikState.currentIndex < topikState.questions.length - 1
                    ? VoxelButton(
                        label: 'Berikutnya',
                        variant: VoxelButtonVariant.primary,
                        onTap: topikCtrl.nextQuestion,
                      )
                    : VoxelButton(
                        label: topikState.submitted
                            ? 'Lihat Ringkasan'
                            : 'Kumpulkan',
                        variant: VoxelButtonVariant.primary,
                        onTap: () {
                          if (topikState.submitted) {
                            setState(() => _showSummaryOnly = true);
                          } else {
                            topikCtrl.submit();
                            setState(() => _showSummaryOnly = true);
                          }
                        },
                      ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildOptionTile({
    required IeumThemeTokens tokens,
    required int index,
    required String label,
    required bool isSelected,
    required bool showFeedback,
    required bool isCorrect,
    required VoidCallback? onTap,
  }) {
    var bg = tokens.surface;
    var border = tokens.border;
    var textColor = tokens.textPrimary;
    IconData? statusIcon;

    if (showFeedback) {
      if (isCorrect) {
        bg = tokens.successFill;
        border = tokens.successBorder;
        textColor = tokens.onSuccessFill;
        statusIcon = Icons.check_circle_outline_rounded;
      } else if (isSelected) {
        bg = tokens.dangerFill;
        border = tokens.dangerBorder;
        textColor = tokens.onDangerFill;
        statusIcon = Icons.cancel_outlined;
      }
    } else if (isSelected) {
      bg = tokens.secondaryAction;
      border = tokens.secondaryActionBorder;
      textColor = tokens.onSecondaryAction;
      statusIcon = Icons.radio_button_checked;
    }

    return PressableBlock(
      onTap: onTap,
      backgroundColor: bg,
      borderColor: border,
      borderRadius: IeumRadius.m,
      shadowDepth: IeumElevation.none,
      padding: const EdgeInsets.all(IeumSpace.m),
      child: Row(
        children: [
          Text(
            '${index + 1}.',
            style: TextStyle(fontWeight: FontWeight.w800, color: textColor),
          ),
          const SizedBox(width: IeumSpace.s),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: textColor,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
          if (statusIcon != null) ...[
            const SizedBox(width: IeumSpace.s),
            Icon(statusIcon, size: 18, color: textColor),
          ],
        ],
      ),
    );
  }
}
