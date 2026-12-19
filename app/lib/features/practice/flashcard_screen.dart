import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ieum_app/assets/asset_catalog.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/feedback/voice_service.dart';
import 'package:ieum_app/core/l10n/ieum_l10n.dart';
import 'package:ieum_app/core/motion/ieum_motion.dart';
import 'package:ieum_app/core/motion/motion_scope.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/core/widgets/animated_voxel_icon.dart';
import 'package:ieum_app/core/widgets/block_progress.dart';
import 'package:ieum_app/core/widgets/ieum_bottom_nav.dart';
import 'package:ieum_app/core/widgets/ieum_connecting_progress.dart';
import 'package:ieum_app/core/widgets/ieum_dialog.dart';
import 'package:ieum_app/core/widgets/practice_feedback_popup.dart';
import 'package:ieum_app/core/widgets/pressable_block.dart';
import 'package:ieum_app/core/widgets/voxel_button.dart';
import 'package:ieum_app/domain/exp_policy.dart';
import 'package:ieum_app/features/avatar/avatar_state.dart';
import 'package:ieum_app/features/avatar/voxel_avatar.dart';
import 'package:ieum_app/features/content/content_controller.dart';
import 'package:ieum_app/features/content/content_models.dart';
import 'package:ieum_app/features/practice/pronunciation_scorer.dart';
import 'package:ieum_app/features/quests/daily_quest_controller.dart';
import 'package:ieum_app/features/rewards/celebration_dialog.dart';
import 'package:ieum_app/features/settings/settings_controller.dart';
import 'package:ieum_app/models/profile_models.dart';
import 'package:ieum_app/routing/app_router.dart';
import 'package:ieum_app/state/session_controller.dart';
import 'package:ieum_app/state/srs_controller.dart';

class LessonPracticeScreen extends ConsumerStatefulWidget {
  const LessonPracticeScreen({super.key});

  @override
  ConsumerState<LessonPracticeScreen> createState() =>
      _LessonPracticeScreenState();
}

class _LessonPracticeScreenState extends ConsumerState<LessonPracticeScreen>
    with SingleTickerProviderStateMixin {
  bool _flashcardMode = true;
  bool _revealed = false;
  bool _slowVoice = false;
  bool _listeningPronunciation = false;
  String _recognizedPronunciation = '';
  int? _selectedOption;
  bool? _answerCorrect;
  PronunciationEvaluation? _pronunciation;
  IeumCharacterState _avatarState = IeumCharacterState.idle;
  late final AnimationController _shakeController;
  late final VoiceOverService _voiceOver;

  @override
  void initState() {
    super.initState();
    _voiceOver = ref.read(voiceOverProvider);
    _shakeController = AnimationController(
      vsync: this,
      duration: IeumMotion.wrongShake,
    );
    Future<void>(_syncDownloadedBookVocab);
  }

  Future<void> _syncDownloadedBookVocab() async {
    final contentState = ref.read(contentControllerProvider);
    final complete = contentState.downloaded.values
        .where((meta) => meta.isComplete)
        .toList(growable: false);
    if (complete.isEmpty) {
      return;
    }
    final contentCtrl = ref.read(contentControllerProvider.notifier);
    final books =
        <({String bookSlug, String bookTitle, List<ContentItem> items})>[];
    for (final meta in complete) {
      final items = await contentCtrl.loadOfflineItems(meta.book.slug);
      books.add((
        bookSlug: meta.book.slug,
        bookTitle: meta.book.title,
        items: items,
      ));
    }
    if (!mounted) {
      return;
    }
    ref.read(srsProvider.notifier).syncDownloadedBookVocab(books);
  }

  @override
  void dispose() {
    _voiceOver.stop();
    _shakeController.dispose();
    super.dispose();
  }

  Future<void> _runPronunciationCheck(
    String target,
    IeumL10n l10n,
  ) async {
    if (_listeningPronunciation) {
      IeumFeedback.play(FeedbackType.micOff);
      await ref.read(speechCaptureProvider).stopListening();
      final eval = PronunciationScorer.evaluate(
        target: target,
        recognized: _recognizedPronunciation,
      );
      if (mounted) {
        setState(() {
          _listeningPronunciation = false;
          _pronunciation = eval;
          _avatarState = eval.percent >= 70
              ? IeumCharacterState.cheer
              : IeumCharacterState.sadSoft;
        });
      }
      return;
    }

    IeumFeedback.play(FeedbackType.micOn);
    _recognizedPronunciation = '';
    setState(() => _listeningPronunciation = true);
    final started = await ref.read(speechCaptureProvider).startListening(
          onResult: (words) {
            if (!mounted || words.isEmpty) {
              return;
            }
            _recognizedPronunciation = words;
            final liveEval = PronunciationScorer.evaluate(
              target: target,
              recognized: words,
            );
            setState(() => _pronunciation = liveEval);
          },
          onSoundLevel: (_) {},
        );
    if (!started && mounted) {
      setState(() => _listeningPronunciation = false);
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(
          content: Text(l10n.tutorMicUnavailable),
          backgroundColor: IeumColors.clayDark,
        ),
      );
    }
  }

  void _speakCard(String hangul) {
    if (!ref.read(settingsProvider).voiceOverEnabled) {
      return;
    }
    ref
        .read(voiceOverProvider)
        .speakKorean(hangul, rate: _slowVoice ? 0.75 : 1.0);
  }

  void _toggleReveal() {
    IeumFeedback.play(FeedbackType.cardFlip);
    setState(() => _revealed = !_revealed);
  }

  void _gradeCard(String cardId, int grade) {
    final isGood = grade >= 3;
    final prevLevel = ref.read(profileProvider).stats.level;
    IeumFeedback.play(isGood ? FeedbackType.correct : FeedbackType.wrong);
    ref.read(srsProvider.notifier).reviewCard(cardId, grade);
    ref.read(dailyQuestProvider.notifier).increment(DailyQuestKind.reviewCards);
    if (isGood) {
      ref
          .read(profileProvider.notifier)
          .addExp(ExpPolicy.expFor(ExpAwardEvent.srsReviewGood));
    }
    final remaining =
        ref.read(srsProvider).dueCards(DateTime.now().toUtc()).length;
    setState(() {
      _revealed = false;
      _selectedOption = null;
      _answerCorrect = null;
      _pronunciation = null;
      _avatarState =
          isGood ? IeumCharacterState.cheer : IeumCharacterState.sadSoft;
    });
    if (remaining == 0) {
      final profile = ref.read(profileProvider);
      final l10n = IeumL10n.of(profile.preferredLanguage);
      final kind = profile.stats.level > prevLevel
          ? CelebrationKind.levelUp
          : CelebrationKind.lessonComplete;
      showCelebrationMoment(
        context: context,
        kind: kind,
        profile: profile,
        l10n: l10n,
      );
    }
  }

  Future<void> _selectQuizOption(
    int index,
    int correctIndex,
    VocabCard card,
    PreferredLanguage lang,
  ) async {
    if (_answerCorrect != null) {
      return;
    }
    final isCorrect = index == correctIndex;
    setState(() {
      _selectedOption = index;
      _answerCorrect = isCorrect;
      _avatarState =
          isCorrect ? IeumCharacterState.cheer : IeumCharacterState.sadSoft;
    });
    if (isCorrect) {
      IeumFeedback.play(FeedbackType.correct);
    } else {
      IeumFeedback.play(FeedbackType.wrong);
      if (!MotionScope.of(context).reduceMotion) {
        _shakeController.forward(from: 0);
      }
    }

    final meaning = card.meaningFor(lang);
    final example = card.exampleKo.trim();
    final explanation = example.isNotEmpty
        ? '${card.hangul} = $meaning\n\n$example'
        : '${card.hangul} = $meaning';
    await showPracticeFeedbackPopup(
      context: context,
      isCorrect: isCorrect,
      title: isCorrect ? 'Jawaban Benar' : 'Kurang Tepat',
      explanation: explanation,
      continueLabel: 'Lanjut',
      expAwarded: ExpPolicy.showExpInPracticePopup(ExpAwardEvent.quizCorrect)
          ? ExpPolicy.expFor(ExpAwardEvent.quizCorrect)
          : 0,
    );
    if (!mounted) {
      return;
    }
    _gradeCard(card.id, isCorrect ? 4 : 1);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    final deck = ref.watch(srsProvider);
    final profile = ref.watch(profileProvider);
    final due = deck.dueCards(DateTime.now().toUtc());
    final l10n = IeumL10n.of(profile.preferredLanguage);
    final textTheme = Theme.of(context).textTheme;
    final total = deck.cards.length;
    final completed = (total - due.length).clamp(0, total);
    final progressValue = total == 0 ? 1.0 : completed / total;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(IeumSpace.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildTopProgress(
                tokens: tokens,
                context: context,
                profile: profile,
                completed: completed,
                total: total,
                progressValue: progressValue,
              ),
              const SizedBox(height: IeumSpace.s),
              _buildModeSwitcher(tokens, l10n),
              const SizedBox(height: IeumSpace.xs),
              Text(
                'Sumber: ${deck.activeSourceLabel}',
                textAlign: TextAlign.center,
                style: textTheme.labelSmall?.copyWith(
                  color: tokens.textSecondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: IeumSpace.s),
              Expanded(
                child: due.isEmpty
                    ? _buildCompletedEmpty(deck, l10n, textTheme)
                    : _buildActiveCardArea(
                        tokens: tokens,
                        due: due,
                        allCards: deck.cards,
                        profile: profile,
                        l10n: l10n,
                        textTheme: textTheme,
                      ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: IeumBottomNav(currentIndex: 1, l10n: l10n),
    );
  }

  Widget _buildTopProgress({
    required IeumThemeTokens tokens,
    required BuildContext context,
    required UserProfile profile,
    required int completed,
    required int total,
    required double progressValue,
  }) {
    return Row(
      children: [
        PressableBlock(
          onTap: () => context.go(IeumRoutes.home),
          borderRadius: IeumRadius.s,
          padding: const EdgeInsets.all(IeumSpace.s),
          child: Icon(Icons.close, color: tokens.textPrimary, size: 20),
        ),
        const SizedBox(width: IeumSpace.s),
        Expanded(
          child: IeumConnectingProgress(
            value: progressValue,
            blocks: 6,
            semanticLabel: '$completed / $total',
          ),
        ),
        const SizedBox(width: IeumSpace.s),
        Text(
          '$completed/$total',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: tokens.textPrimary,
          ),
        ),
        const SizedBox(width: IeumSpace.xs),
        VoxelAvatar(
          config: profile.avatarConfig,
          size: IeumSpace.xxl,
          state: _avatarState,
        ),
      ],
    );
  }

  Widget _buildModeSwitcher(IeumThemeTokens tokens, IeumL10n l10n) {
    return Row(
      children: [
        _modeChip(
          tokens: tokens,
          label: l10n.modeFlashcard,
          active: _flashcardMode,
          onTap: () => setState(() => _flashcardMode = true),
        ),
        const SizedBox(width: IeumSpace.s),
        _modeChip(
          tokens: tokens,
          label: l10n.modeQuiz,
          active: !_flashcardMode,
          onTap: () => setState(() => _flashcardMode = false),
        ),
        const Spacer(),
        PressableBlock(
          onTap: () => setState(() => _slowVoice = !_slowVoice),
          feedbackType: FeedbackType.toggle,
          backgroundColor: _slowVoice ? tokens.secondaryAction : tokens.surface,
          borderColor:
              _slowVoice ? tokens.secondaryActionBorder : tokens.border,
          borderRadius: IeumRadius.pill,
          padding: const EdgeInsets.symmetric(
            horizontal: IeumSpace.m,
            vertical: IeumSpace.xsPlus,
          ),
          child: Text(
            l10n.slowRate,
            style: TextStyle(
              fontSize: IeumTypography.captionSize,
              fontWeight: FontWeight.w700,
              color: _slowVoice ? tokens.onSecondaryAction : tokens.textPrimary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _modeChip({
    required IeumThemeTokens tokens,
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) {
    return PressableBlock(
      onTap: onTap,
      feedbackType: FeedbackType.tab,
      backgroundColor: active ? tokens.secondaryAction : tokens.surface,
      borderColor: active ? tokens.secondaryActionBorder : tokens.border,
      borderRadius: IeumRadius.pill,
      shadowDepth: active ? IeumElevation.subtle : IeumElevation.none,
      padding: const EdgeInsets.symmetric(
        horizontal: IeumSpace.m,
        vertical: IeumSpace.xsPlus,
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: IeumTypography.captionSize,
          fontWeight: FontWeight.w700,
          color: active ? tokens.onSecondaryAction : tokens.textPrimary,
        ),
      ),
    );
  }

  Widget _buildCompletedEmpty(
    SrsDeckState deck,
    IeumL10n l10n,
    TextTheme textTheme,
  ) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            AssetCatalog.resolve('world.learning_objects.srs_flashcard'),
            width: 88,
            height: 88,
          ),
          const SizedBox(height: IeumSpace.m),
          Text(l10n.deckDoneTitle, style: textTheme.titleMedium),
          const SizedBox(height: IeumSpace.xs),
          Text(
            l10n.offlineQueueLabel(deck.pendingEvents.length),
            style: textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _buildActiveCardArea({
    required IeumThemeTokens tokens,
    required List<VocabCard> due,
    required List<VocabCard> allCards,
    required UserProfile profile,
    required IeumL10n l10n,
    required TextTheme textTheme,
  }) {
    final card = due.first;
    final motion = MotionScope.of(context);
    final meaning = card.meaningFor(profile.preferredLanguage);
    final exampleTranslation =
        card.exampleTranslationFor(profile.preferredLanguage);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.dueCardsLabel(due.length), style: textTheme.bodySmall),
          const SizedBox(height: IeumSpace.s),
          AnimatedBuilder(
            animation: _shakeController,
            builder: (context, child) {
              final dx = motion.reduceMotion
                  ? 0.0
                  : math.sin(_shakeController.value * math.pi * 4) * 6.0;
              return Transform.translate(offset: Offset(dx, 0), child: child);
            },
            child: Dismissible(
              key: ValueKey('swipe-${card.id}'),
              direction: _flashcardMode
                  ? DismissDirection.horizontal
                  : DismissDirection.none,
              onDismissed: (dir) {
                final grade = dir == DismissDirection.startToEnd ? 4 : 1;
                _gradeCard(card.id, grade);
              },
              child: PressableBlock(
                onTap: _flashcardMode ? _toggleReveal : null,
                padding: const EdgeInsets.all(IeumSpace.l),
                child: Column(
                  children: [
                    Image.asset(
                      AssetCatalog.resolve(
                        'world.learning_objects.srs_flashcard',
                      ),
                      width: 68,
                      height: 68,
                    ),
                    const SizedBox(height: IeumSpace.s),
                    Text(
                      card.hangul,
                      style: textTheme.headlineMedium?.copyWith(
                        fontSize: IeumTypography.flashcardSize,
                      ),
                    ),
                    const SizedBox(height: IeumSpace.xs),
                    Text(card.romanization, style: textTheme.bodySmall),
                    if (_revealed) ...[
                      const SizedBox(height: IeumSpace.m),
                      Text(
                        meaning,
                        style: textTheme.titleMedium?.copyWith(
                          color: tokens.textSecondary,
                        ),
                      ),
                      if (card.isMachineTranslated ||
                          card.isFallbackEnglishFor(
                              profile.preferredLanguage)) ...[
                        const SizedBox(height: IeumSpace.xs),
                        Wrap(
                          spacing: IeumSpace.s,
                          runSpacing: IeumSpace.xs,
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: IeumSpace.s,
                                vertical: IeumSpace.xxs,
                              ),
                              decoration: BoxDecoration(
                                color: tokens.surfaceMuted,
                                borderRadius:
                                    BorderRadius.circular(IeumRadius.pill),
                                border: Border.all(color: tokens.border),
                              ),
                              child: Text(
                                card.isMachineTranslated
                                    ? 'Terjemahan otomatis'
                                    : 'Bahasa Inggris (belum diterjemahkan)',
                                style: textTheme.labelSmall?.copyWith(
                                  color: tokens.textSecondary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            if (card.isMachineTranslated)
                              TextButton(
                                onPressed: () {
                                  ref
                                      .read(srsProvider.notifier)
                                      .reportTranslationIssue(card.id);
                                  showIeumToast(
                                    context,
                                    message:
                                        'Laporan terjemahan disimpan secara lokal.',
                                  );
                                },
                                child: const Text('Laporkan terjemahan'),
                              ),
                          ],
                        ),
                      ],
                      if (card.exampleKo.isNotEmpty) ...[
                        const SizedBox(height: IeumSpace.s),
                        Text(
                          card.exampleKo,
                          textAlign: TextAlign.center,
                          style: textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (exampleTranslation.isNotEmpty &&
                            exampleTranslation != card.exampleKo)
                          Text(
                            exampleTranslation,
                            textAlign: TextAlign.center,
                            style: textTheme.bodySmall,
                          ),
                      ],
                    ],
                    const SizedBox(height: IeumSpace.m),
                    VoxelButton(
                      label: l10n.playVoiceOver,
                      variant: VoxelButtonVariant.secondary,
                      leading: const AnimatedVoxelIcon(
                        assetId: 'ui.icon.speaker',
                        size: 22,
                        playing: false,
                      ),
                      onTap: () => _speakCard(card.hangul),
                    ),
                    const SizedBox(height: IeumSpace.s),
                    VoxelButton(
                      label: _listeningPronunciation
                          ? l10n.tutorListening
                          : l10n.pronunciationCheckCta,
                      variant: _listeningPronunciation
                          ? VoxelButtonVariant.danger
                          : VoxelButtonVariant.surface,
                      leading: AnimatedVoxelIcon(
                        assetId: 'ui.icon.mic',
                        size: 20,
                        playing: _listeningPronunciation,
                      ),
                      onTap: () => _runPronunciationCheck(card.hangul, l10n),
                    ),
                    if (_pronunciation != null) ...[
                      const SizedBox(height: IeumSpace.s),
                      Text(
                        l10n.pronunciationScoreLabel(_pronunciation!.percent),
                        style: textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: IeumSpace.xs),
                      Wrap(
                        spacing: IeumSpace.xs,
                        children: _pronunciation!.syllables.map((s) {
                          final bg = switch (s.rating) {
                            SyllableMatchRating.good => tokens.successFill,
                            SyllableMatchRating.fair => tokens.badgeAccent,
                            SyllableMatchRating.retry => tokens.dangerFill,
                          };
                          final fg = switch (s.rating) {
                            SyllableMatchRating.good => tokens.onSuccessFill,
                            SyllableMatchRating.fair => tokens.onBadgeAccent,
                            SyllableMatchRating.retry => tokens.onDangerFill,
                          };
                          return Chip(
                            backgroundColor: bg,
                            label: Text(
                              s.syllable,
                              style: TextStyle(
                                color: fg,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: IeumSpace.m),
          if (_flashcardMode)
            _buildFlashcardControls(card, l10n)
          else
            _buildQuizOptions(
              tokens,
              card,
              allCards,
              profile.preferredLanguage,
              meaning,
              l10n,
              textTheme,
            ),
        ],
      ),
    );
  }

  Widget _buildFlashcardControls(VocabCard card, IeumL10n l10n) {
    if (!_revealed) {
      return VoxelButton(
        label: l10n.showMeaning,
        variant: VoxelButtonVariant.primary,
        expand: true,
        onTap: _toggleReveal,
      );
    }
    return Wrap(
      alignment: WrapAlignment.spaceEvenly,
      spacing: IeumSpace.s,
      runSpacing: IeumSpace.s,
      children: [
        _gradeButton(card.id, l10n.gradeAgain, 1, VoxelButtonVariant.danger),
        _gradeButton(card.id, l10n.gradeHard, 3, VoxelButtonVariant.surface),
        _gradeButton(card.id, l10n.gradeGood, 4, VoxelButtonVariant.primary),
        _gradeButton(card.id, l10n.gradeEasy, 5, VoxelButtonVariant.success),
      ],
    );
  }

  Widget _gradeButton(
    String cardId,
    String label,
    int grade,
    VoxelButtonVariant variant,
  ) {
    return VoxelButton(
      label: label,
      variant: variant,
      onTap: () => _gradeCard(cardId, grade),
    );
  }

  Widget _buildQuizOptions(
    IeumThemeTokens tokens,
    VocabCard card,
    List<VocabCard> allCards,
    PreferredLanguage language,
    String meaning,
    IeumL10n l10n,
    TextTheme textTheme,
  ) {
    final distractors = allCards
        .where((c) => c.id != card.id)
        .map((c) => c.meaningFor(language))
        .where((m) => m != meaning && m.isNotEmpty)
        .take(3)
        .toList();
    final rawOptions = [meaning, ...distractors];
    final shift =
        rawOptions.isEmpty ? 0 : card.id.hashCode.abs() % rawOptions.length;
    final options = [
      for (var i = 0; i < rawOptions.length; i++)
        rawOptions[(i + shift) % rawOptions.length],
    ];
    final correctIndex = options.indexOf(meaning);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: IeumSpace.s,
          crossAxisSpacing: IeumSpace.s,
          childAspectRatio: 2.3,
          children: List.generate(options.length, (idx) {
            final selected = _selectedOption == idx;
            final isRight = selected && _answerCorrect == true;
            final isWrong = selected && _answerCorrect == false;
            return PressableBlock(
              onTap: () => _selectQuizOption(idx, correctIndex, card, language),
              backgroundColor: isRight
                  ? tokens.successFill.withValues(alpha: 0.32)
                  : isWrong
                      ? tokens.dangerFill.withValues(alpha: 0.16)
                      : tokens.surface,
              borderColor: isRight
                  ? tokens.successBorder
                  : isWrong
                      ? tokens.dangerFill
                      : tokens.border,
              padding: const EdgeInsets.all(IeumSpace.s),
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
                    Flexible(
                      child: Text(
                        options[idx],
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: tokens.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
        if (_answerCorrect != null) ...[
          const SizedBox(height: IeumSpace.m),
          Container(
            padding: const EdgeInsets.all(IeumSpace.m),
            decoration: BoxDecoration(
              color: tokens.surface,
              borderRadius: BorderRadius.circular(IeumRadius.m),
              border: Border.all(
                color:
                    _answerCorrect! ? tokens.successBorder : tokens.dangerFill,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(
                      _answerCorrect!
                          ? Icons.check_circle_outline_rounded
                          : Icons.cancel_outlined,
                      size: 20,
                      color: _answerCorrect!
                          ? tokens.successText
                          : tokens.dangerText,
                    ),
                    const SizedBox(width: IeumSpace.s),
                    Expanded(
                      child: Text(
                        _answerCorrect! ? l10n.correctBanner : l10n.wrongBanner,
                        style: textTheme.titleMedium?.copyWith(
                          color: _answerCorrect!
                              ? tokens.successText
                              : tokens.dangerText,
                        ),
                      ),
                    ),
                  ],
                ),
                if (_answerCorrect!) ...[
                  const SizedBox(height: IeumSpace.s),
                  VoxelButton(
                    label: l10n.nextButton,
                    variant: VoxelButtonVariant.success,
                    expand: true,
                    onTap: () => _gradeCard(card.id, 4),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}
