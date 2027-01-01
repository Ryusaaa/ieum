import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ieum_app/assets/asset_catalog.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/feedback/voice_service.dart';
import 'package:ieum_app/core/l10n/ieum_l10n.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/core/widgets/animated_voxel_icon.dart';
import 'package:ieum_app/core/widgets/ieum_top_bar.dart';
import 'package:ieum_app/core/widgets/pressable_block.dart';
import 'package:ieum_app/core/widgets/voxel_button.dart';
import 'package:ieum_app/domain/exp_policy.dart';
import 'package:ieum_app/domain/hangul_catalog.dart';
import 'package:ieum_app/domain/hangul_stroke_evaluator.dart';
import 'package:ieum_app/domain/hangul_syllable_family.dart';
import 'package:ieum_app/domain/study_streak.dart';
import 'package:ieum_app/features/avatar/avatar_state.dart';
import 'package:ieum_app/features/avatar/voxel_avatar.dart';
import 'package:ieum_app/features/practice/hangul_mastery_controller.dart';
import 'package:ieum_app/features/quests/daily_quest_controller.dart';
import 'package:ieum_app/features/settings/settings_controller.dart';
import 'package:ieum_app/routing/app_router.dart';
import 'package:ieum_app/state/progress_store.dart';
import 'package:ieum_app/state/session_controller.dart';

class HangulStudioScreen extends ConsumerStatefulWidget {
  const HangulStudioScreen({super.key});

  @override
  ConsumerState<HangulStudioScreen> createState() => _HangulStudioScreenState();
}

class _HangulStudioScreenState extends ConsumerState<HangulStudioScreen> {
  static const double _boardWidth = 240;
  static const double _boardHeight = 190;
  static const int _maxStage = 4;

  HangulEntry _selected = HangulCatalog.entries.first;
  int _activeStage = 1;
  int _stageTwoIndex = 0;
  int? _stageThreeChoice;
  final List<List<Offset>> _strokes = [];
  List<Offset> _activeStroke = [];
  int? _activePointer;
  bool _isDrawing = false;
  int _strokeVersion = 0;
  IeumCharacterState _avatarState = IeumCharacterState.idle;
  String? _strokeFeedback;
  HangulStrokeEvaluation? _lastEval;
  bool _showStageFourHint = false;

  int _initialStageFor(HangulEntry entry) {
    final completed =
        ref.read(hangulMasteryProvider.notifier).stageOf(entry.glyph);
    if (completed >= _maxStage) {
      return _maxStage;
    }
    return (completed + 1).clamp(1, _maxStage);
  }

  void _selectEntry(HangulEntry entry) {
    final nextStage = _initialStageFor(entry);
    setState(() {
      _selected = entry;
      _activeStage = nextStage;
      _stageTwoIndex = 0;
      _stageThreeChoice = null;
      _showStageFourHint = false;
      _strokes.clear();
      _activeStroke = [];
      _activePointer = null;
      _isDrawing = false;
      _strokeVersion++;
      _strokeFeedback = null;
      _lastEval = null;
      _showStageFourHint = false;
      _avatarState = IeumCharacterState.idle;
    });
    if (ref.read(settingsProvider).voiceOverEnabled) {
      ref.read(voiceOverProvider).speakKorean(entry.glyph);
    }
  }

  void _selectStage(int stage) {
    setState(() {
      _activeStage = stage.clamp(1, _maxStage);
      _stageTwoIndex = 0;
      _stageThreeChoice = null;
      _strokes.clear();
      _activeStroke = [];
      _activePointer = null;
      _isDrawing = false;
      _strokeVersion++;
      _strokeFeedback = null;
      _lastEval = null;
      _showStageFourHint = false;
      _avatarState = IeumCharacterState.idle;
    });
  }

  Offset _clampPoint(Offset local) {
    return Offset(
      local.dx.clamp(0.0, _boardWidth),
      local.dy.clamp(0.0, _boardHeight),
    );
  }

  void _onPointerDown(PointerDownEvent event) {
    final point = _clampPoint(event.localPosition);
    setState(() {
      _activePointer = event.pointer;
      _isDrawing = true;
      _strokeFeedback = null;
      _activeStroke = [point];
      _strokes.add(_activeStroke);
      _strokeVersion++;
    });
  }

  void _onPointerMove(PointerMoveEvent event) {
    if (!_isDrawing || _activePointer != event.pointer) {
      return;
    }
    final point = _clampPoint(event.localPosition);
    setState(() {
      _activeStroke.add(point);
      _strokeVersion++;
    });
  }

  void _onPointerEnd(int pointer) {
    if (_activePointer != pointer) {
      return;
    }
    setState(() {
      _isDrawing = false;
      _activePointer = null;
      _strokeVersion++;
    });
  }

  String _activeBoardGlyph(List<HangulSyllableChallenge> family) {
    if (_activeStage == 2 && family.isNotEmpty) {
      return family[_stageTwoIndex % family.length].glyph;
    }
    return _selected.glyph;
  }

  String _feedbackTextFor(HangulStrokeEvaluation eval, IeumL10n l10n) {
    return switch (eval.feedbackCode) {
      HangulStrokeFeedbackCode.passed => l10n.correctBanner,
      HangulStrokeFeedbackCode.tooShort => l10n.hangulFeedbackTooShort,
      HangulStrokeFeedbackCode.lowCoverage => l10n.hangulFeedbackLowCoverage,
      HangulStrokeFeedbackCode.lowPrecision => l10n.hangulFeedbackLowPrecision,
      HangulStrokeFeedbackCode.wrongStrokeOrder =>
        l10n.hangulFeedbackWrongOrder,
    };
  }

  void _clearBoard() {
    setState(() {
      _strokes.clear();
      _activeStroke = [];
      _activePointer = null;
      _isDrawing = false;
      _strokeVersion++;
      _strokeFeedback = null;
      _lastEval = null;
      _showStageFourHint = false;
    });
  }

  void _checkStroke(IeumL10n l10n, List<HangulSyllableChallenge> family) {
    final targetGlyph = _activeBoardGlyph(family);
    final eval = HangulStrokeEvaluator.evaluate(
      glyph: targetGlyph,
      strokes: _strokes,
      boardSize: const Size(_boardWidth, _boardHeight),
    );
    if (!eval.passed) {
      IeumFeedback.play(FeedbackType.wrong);
      ref.read(studyActivityProvider.notifier).recordActivity(
            kind: StudyActivityKind.hangul,
            correct: false,
          );
      setState(() {
        _lastEval = eval;
        _avatarState = IeumCharacterState.sadSoft;
        _strokeFeedback = _feedbackTextFor(eval, l10n);
      });
      return;
    }

    IeumFeedback.play(FeedbackType.correct);
    if (_activeStage == 2 && _stageTwoIndex + 1 < family.length) {
      final nextIdx = _stageTwoIndex + 1;
      setState(() {
        _lastEval = eval;
        _stageTwoIndex = nextIdx;
        _strokes.clear();
        _activeStroke = [];
        _strokeVersion++;
        _avatarState = IeumCharacterState.cheer;
        _strokeFeedback =
            '${l10n.correctBanner} (${l10n.hangulSyllableStepLabel(nextIdx + 1, family.length)})';
      });
      if (ref.read(settingsProvider).voiceOverEnabled) {
        ref.read(voiceOverProvider).speakKorean(family[nextIdx].glyph);
      }
      return;
    }

    _completeCurrentStage(l10n, eval: eval);
  }

  void _completeCurrentStage(IeumL10n l10n, {HangulStrokeEvaluation? eval}) {
    final expDelta = ExpPolicy.expFor(ExpAwardEvent.hangulStrokeComplete);
    final awarded = ref.read(profileProvider.notifier).addExp(
          expDelta,
          itemKey: 'hangul:${_selected.glyph}:s$_activeStage',
        );
    ref.read(profileProvider.notifier).recordStudySession();
    ref
        .read(hangulMasteryProvider.notifier)
        .completeStage(_selected.glyph, _activeStage);
    ref
        .read(dailyQuestProvider.notifier)
        .increment(DailyQuestKind.drillPractice);
    ref.read(studyActivityProvider.notifier).recordActivity(
          kind: StudyActivityKind.hangul,
          correct: true,
          expEarned: awarded ? expDelta : 0,
          completedSession: true,
        );
    final finishedStage = _activeStage;
    final nextStage = finishedStage < _maxStage ? finishedStage + 1 : _maxStage;
    setState(() {
      _lastEval = eval;
      _avatarState = IeumCharacterState.cheer;
      _strokeFeedback = finishedStage >= _maxStage
          ? l10n.hangulMasteredNotice
          : (awarded
              ? '${l10n.correctBanner} +$expDelta EXP'
              : l10n.correctBanner);
      _activeStage = nextStage;
      _stageTwoIndex = 0;
      _stageThreeChoice = null;
      _showStageFourHint = false;
      _strokes.clear();
      _activeStroke = [];
      _strokeVersion++;
    });
  }

  void _pickStageThreeOption(
    int index,
    HangulSyllableChallenge target,
    List<HangulSyllableChallenge> options,
    IeumL10n l10n,
  ) {
    final chosen = options[index];
    if (chosen.glyph == target.glyph) {
      IeumFeedback.play(FeedbackType.correct);
      _completeCurrentStage(l10n);
      return;
    }
    IeumFeedback.play(FeedbackType.wrong);
    ref.read(studyActivityProvider.notifier).recordActivity(
          kind: StudyActivityKind.hangul,
          correct: false,
        );
    setState(() {
      _stageThreeChoice = index;
      _avatarState = IeumCharacterState.sadSoft;
      _strokeFeedback = l10n.wrongBanner;
    });
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    final preferredLanguage = ref.watch(
      profileProvider.select((p) => p.preferredLanguage),
    );
    final avatarConfig = ref.watch(
      profileProvider.select((p) => p.avatarConfig),
    );
    final mastery = ref.watch(hangulMasteryProvider);
    final masteryCtrl = ref.read(hangulMasteryProvider.notifier);
    final l10n = IeumL10n.of(preferredLanguage);
    final textTheme = Theme.of(context).textTheme;
    final masteredCount = masteryCtrl.masteredCount();

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            IeumTopBar(
              title: l10n.hangulTitle,
              trailing: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: IeumSpace.s,
                  vertical: IeumSpace.xs,
                ),
                decoration: BoxDecoration(
                  color: tokens.successFill,
                  borderRadius: BorderRadius.circular(IeumRadius.s),
                ),
                child: Text(
                  '$masteredCount/${HangulCatalog.entries.length}',
                  style: textTheme.labelSmall?.copyWith(
                    color: tokens.onSuccessFill,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            Expanded(
              child: ListView(
                physics:
                    _isDrawing ? const NeverScrollableScrollPhysics() : null,
                padding: const EdgeInsets.all(IeumSpace.m),
                children: [
                  _buildTracingCard(
                    tokens,
                    avatarConfig,
                    masteryCtrl.stageOf(_selected.glyph),
                    l10n,
                    textTheme,
                  ),
                  const SizedBox(height: IeumSpace.m),
                  VoxelButton(
                    label: l10n.hangulReinforceCta,
                    variant: VoxelButtonVariant.secondary,
                    expand: true,
                    leading: Image.asset(
                      AssetCatalog.resolve('world.hangul.hangul_tile_syllable'),
                      width: 24,
                      height: 24,
                    ),
                    onTap: () => context.push(IeumRoutes.hangulReinforcement),
                  ),
                  const SizedBox(height: IeumSpace.m),
                  _section(
                    tokens,
                    l10n.consonants,
                    'world.hangul.hangul_tile_consonant',
                    HangulKind.consonant,
                    mastery,
                    textTheme,
                  ),
                  const SizedBox(height: IeumSpace.m),
                  _section(
                    tokens,
                    l10n.vowels,
                    'world.hangul.hangul_tile_vowel',
                    HangulKind.vowel,
                    mastery,
                    textTheme,
                  ),
                  const SizedBox(height: IeumSpace.m),
                  _section(
                    tokens,
                    l10n.syllables,
                    'world.hangul.hangul_tile_syllable',
                    HangulKind.syllable,
                    mastery,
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

  Widget _buildTracingCard(
    IeumThemeTokens tokens,
    dynamic avatarConfig,
    int completedStage,
    IeumL10n l10n,
    TextTheme textTheme,
  ) {
    final isSuccess = _avatarState == IeumCharacterState.cheer;
    final family = HangulSyllableFamilyGenerator.stageTwoSyllables(_selected);
    final activeGlyph = _activeBoardGlyph(family);
    final activeRom = _activeStage == 2 && family.isNotEmpty
        ? family[_stageTwoIndex % family.length].romanization
        : _selected.romanization;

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
          Row(
            children: [
              Text(
                activeGlyph,
                style: TextStyle(
                  fontFamily: IeumTypography.displayFontFamily,
                  fontSize: IeumTypography.displayHeroSize,
                  color: tokens.textPrimary,
                ),
              ),
              const SizedBox(width: IeumSpace.mMinus),
              VoxelAvatar(
                config: avatarConfig,
                size: 48,
                state: _avatarState,
              ),
              const SizedBox(width: IeumSpace.mMinus),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$activeGlyph  ($activeRom)',
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (_activeStage == 2 && family.isNotEmpty)
                      Text(
                        l10n.hangulSyllableStepLabel(
                          _stageTwoIndex + 1,
                          family.length,
                        ),
                        style: textTheme.bodySmall?.copyWith(
                          color: tokens.primaryAction,
                          fontWeight: FontWeight.w700,
                        ),
                      )
                    else if (_selected.sampleWord.isNotEmpty)
                      Text(
                        _selected.sampleWord,
                        style: textTheme.bodySmall?.copyWith(
                          color: tokens.textSecondary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    Text(
                      l10n.hangulStageLabel(_activeStage),
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              PressableBlock(
                onTap: () => ref
                    .read(voiceOverProvider)
                    .speakKorean(activeGlyph, rate: 0.75),
                backgroundColor: tokens.secondaryAction,
                borderColor: tokens.secondaryActionBorder,
                borderRadius: IeumRadius.s,
                shadowDepth: IeumElevation.subtle,
                padding: const EdgeInsets.all(IeumSpace.s),
                semanticLabel: l10n.playVoiceOver,
                child: const AnimatedVoxelIcon(
                  assetId: 'sprite.v04.ui_speaker_wave',
                  size: 32,
                  playing: false,
                ),
              ),
            ],
          ),
          const SizedBox(height: IeumSpace.s),
          Row(
            children: [
              for (var s = 1; s <= _maxStage; s++) ...[
                if (s > 1) const SizedBox(width: IeumSpace.xs),
                Expanded(
                  child: _StagePill(
                    stage: s,
                    active: _activeStage == s,
                    completed: completedStage >= s,
                    onTap: () => _selectStage(s),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: IeumSpace.m),
          if (_activeStage == 3)
            _buildStageThreeQuiz(tokens, l10n, textTheme)
          else ...[
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(IeumRadius.m),
                child: Listener(
                  key: const ValueKey('hangul_writing_board'),
                  behavior: HitTestBehavior.opaque,
                  onPointerDown: _onPointerDown,
                  onPointerMove: _onPointerMove,
                  onPointerUp: (e) => _onPointerEnd(e.pointer),
                  onPointerCancel: (e) => _onPointerEnd(e.pointer),
                  child: Container(
                    width: _boardWidth,
                    height: _boardHeight,
                    decoration: BoxDecoration(
                      color: tokens.surfaceMuted,
                      borderRadius: BorderRadius.circular(IeumRadius.m),
                      border: Border.all(
                        color: tokens.textPrimary,
                        width: IeumSpace.xxs,
                      ),
                    ),
                    child: CustomPaint(
                      painter: _HangulTracePainter(
                        glyph: activeGlyph,
                        strokes: _strokes,
                        version: _strokeVersion,
                        guideColor: tokens.border,
                        strokeColor: tokens.textPrimary,
                        showGuide:
                            _activeStage != _maxStage || _showStageFourHint,
                        guideAlpha: _activeStage == _maxStage
                            ? 0.22
                            : (_activeStage == 2 ? 0.30 : 0.45),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (_activeStage == _maxStage) ...[
              const SizedBox(height: IeumSpace.s),
              Center(
                child: TextButton.icon(
                  key: const ValueKey('hangul_cp4_hint_btn'),
                  onPressed: () =>
                      setState(() => _showStageFourHint = !_showStageFourHint),
                  icon: Icon(
                    Icons.lightbulb_outline_rounded,
                    size: 18,
                    color: tokens.primaryAction,
                  ),
                  label: Text(
                    _showStageFourHint
                        ? l10n.hangulHintHideCta
                        : l10n.hangulHintShowCta,
                    style: textTheme.labelMedium?.copyWith(
                      color: tokens.primaryAction,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              if (_showStageFourHint) ...[
                Text(
                  l10n.hangulHintDetail(
                    HangulStrokeEvaluator.templateForGlyph(activeGlyph).length,
                    activeRom,
                  ),
                  textAlign: TextAlign.center,
                  style: textTheme.bodySmall?.copyWith(
                    color: tokens.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
            if (_lastEval != null) ...[
              const SizedBox(height: IeumSpace.s),
              _buildScoreBreakdown(tokens, _lastEval!, l10n, textTheme),
            ],
          ],
          if (_strokeFeedback != null) ...[
            const SizedBox(height: IeumSpace.s),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  isSuccess
                      ? Icons.check_circle_outline_rounded
                      : Icons.cancel_outlined,
                  size: 16,
                  color: isSuccess ? tokens.successText : tokens.dangerText,
                ),
                const SizedBox(width: IeumSpace.xs),
                Flexible(
                  child: Text(
                    _strokeFeedback!,
                    textAlign: TextAlign.center,
                    style: textTheme.bodySmall?.copyWith(
                      color: isSuccess ? tokens.successText : tokens.dangerText,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ],
          if (_activeStage != 3) ...[
            const SizedBox(height: IeumSpace.m),
            Row(
              children: [
                Expanded(
                  child: VoxelButton(
                    label: l10n.clearStroke,
                    variant: VoxelButtonVariant.surface,
                    onTap: _clearBoard,
                  ),
                ),
                const SizedBox(width: IeumSpace.s),
                Expanded(
                  child: VoxelButton(
                    label: l10n.checkStroke,
                    variant: VoxelButtonVariant.primary,
                    onTap: () => _checkStroke(l10n, family),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStageThreeQuiz(
    IeumThemeTokens tokens,
    IeumL10n l10n,
    TextTheme textTheme,
  ) {
    final quiz = HangulSyllableFamilyGenerator.stageThreeOptions(_selected);
    final voiceService = ref.read(voiceOverProvider);
    final koreanTtsReady = voiceService is! TtsVoiceOverService ||
        voiceService.diagnostics.value.koreanAvailable;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.hangulAudioPrompt,
          style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: IeumSpace.s),
        if (!koreanTtsReady)
          Padding(
            padding: const EdgeInsets.only(bottom: IeumSpace.s),
            child: Text(
              l10n.hangulRomanizationFallbackHint(quiz.target.romanization),
              style: textTheme.bodySmall?.copyWith(
                color: tokens.textSecondary,
              ),
            ),
          ),
        VoxelButton(
          label: l10n.playVoiceOver,
          variant: VoxelButtonVariant.secondary,
          expand: true,
          onTap: () =>
              ref.read(voiceOverProvider).speakKorean(quiz.target.glyph),
        ),
        const SizedBox(height: IeumSpace.s),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: quiz.options.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: IeumSpace.s,
            crossAxisSpacing: IeumSpace.s,
            childAspectRatio: 2.2,
          ),
          itemBuilder: (_, idx) {
            final option = quiz.options[idx];
            final wrongPicked = _stageThreeChoice == idx;
            return PressableBlock(
              onTap: () => _pickStageThreeOption(
                idx,
                quiz.target,
                quiz.options,
                l10n,
              ),
              backgroundColor:
                  wrongPicked ? tokens.dangerFill : tokens.surfaceMuted,
              borderColor: wrongPicked ? tokens.dangerBorder : tokens.border,
              borderRadius: IeumRadius.s,
              child: Center(
                child: Text(
                  option.glyph,
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color:
                        wrongPicked ? tokens.onDangerFill : tokens.textPrimary,
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildScoreBreakdown(
    IeumThemeTokens tokens,
    HangulStrokeEvaluation eval,
    IeumL10n l10n,
    TextTheme textTheme,
  ) {
    final metrics = [
      (l10n.hangulScoreTotalLabel, '${eval.totalScore}%'),
      (l10n.hangulScoreCoverageLabel, '${eval.coverageScore}%'),
      (l10n.hangulScorePrecisionLabel, '${eval.precisionScore}%'),
      (l10n.hangulScoreStrokeLabel, '${eval.strokeScore}%'),
    ];
    return Row(
      children: [
        for (var i = 0; i < metrics.length; i++) ...[
          if (i > 0) const SizedBox(width: IeumSpace.xs),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(
                vertical: IeumSpace.xs,
                horizontal: IeumSpace.xxs,
              ),
              decoration: BoxDecoration(
                color: tokens.surfaceMuted,
                borderRadius: BorderRadius.circular(IeumRadius.s),
                border: Border.all(color: tokens.border),
              ),
              child: Column(
                children: [
                  Text(
                    metrics[i].$2,
                    style: textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: tokens.textPrimary,
                    ),
                  ),
                  Text(
                    metrics[i].$1,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelSmall?.copyWith(
                      color: tokens.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _section(
    IeumThemeTokens tokens,
    String title,
    String assetId,
    HangulKind kind,
    Map<String, HangulLetterProgress> mastery,
    TextTheme textTheme,
  ) {
    final items = HangulCatalog.byKind(kind);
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
          Row(
            children: [
              Image.asset(AssetCatalog.resolve(assetId), width: 48, height: 48),
              const SizedBox(width: IeumSpace.s),
              Text(title, style: textTheme.titleMedium),
            ],
          ),
          const SizedBox(height: IeumSpace.s),
          Wrap(
            spacing: IeumSpace.s,
            runSpacing: IeumSpace.s,
            children: items.map((e) {
              final active = e.glyph == _selected.glyph;
              final progress = mastery[e.glyph];
              final stage = progress?.stage ?? 0;
              final pct = ProgressStore.stageToPercent(stage);
              return PressableBlock(
                onTap: () => _selectEntry(e),
                backgroundColor:
                    active ? tokens.selectedFill : tokens.surfaceMuted,
                borderColor: active ? tokens.selectedBorder : tokens.border,
                borderRadius: IeumRadius.s,
                shadowDepth: active ? IeumElevation.subtle : IeumElevation.none,
                padding: const EdgeInsets.symmetric(
                  horizontal: IeumSpace.m,
                  vertical: IeumSpace.s,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${e.glyph} (${e.romanization})',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color:
                            active ? tokens.onSelectedFill : tokens.textPrimary,
                      ),
                    ),
                    const SizedBox(height: IeumSpace.xs),
                    SizedBox(
                      width: 56,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(IeumRadius.pill),
                        child: LinearProgressIndicator(
                          value: pct / 100,
                          minHeight: 5,
                          backgroundColor: tokens.border,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            stage >= _maxStage
                                ? tokens.successFill
                                : (stage >= 2
                                    ? tokens.badgeAccent
                                    : tokens.primaryAction),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: IeumSpace.xxs),
                    Text(
                      '$pct%',
                      style: TextStyle(
                        fontSize: IeumTypography.microSize,
                        fontWeight: FontWeight.w700,
                        color: active
                            ? tokens.onSelectedFill
                            : tokens.textSecondary,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _StagePill extends StatelessWidget {
  const _StagePill({
    required this.stage,
    required this.active,
    required this.completed,
    required this.onTap,
  });

  final int stage;
  final bool active;
  final bool completed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    final textTheme = Theme.of(context).textTheme;
    final bg = active
        ? tokens.selectedFill
        : (completed ? tokens.successFill : tokens.surfaceMuted);
    final fg = active
        ? tokens.onSelectedFill
        : (completed ? tokens.onSuccessFill : tokens.textSecondary);
    final border = active
        ? tokens.selectedBorder
        : (completed ? tokens.successBorder : tokens.border);

    return Material(
      color: bg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(IeumRadius.s),
        side: BorderSide(color: border),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(IeumRadius.s),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: IeumSpace.xs),
          child: Center(
            child: Text(
              'CP $stage',
              style: textTheme.labelSmall?.copyWith(
                color: fg,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HangulTracePainter extends CustomPainter {
  const _HangulTracePainter({
    required this.glyph,
    required this.strokes,
    required this.version,
    required this.guideColor,
    required this.strokeColor,
    this.showGuide = true,
    this.guideAlpha = 0.45,
  });

  final String glyph;
  final List<List<Offset>> strokes;
  final int version;
  final Color guideColor;
  final Color strokeColor;
  final bool showGuide;
  final double guideAlpha;

  @override
  void paint(Canvas canvas, Size size) {
    final guideLinePaint = Paint()
      ..color = guideColor.withValues(alpha: 0.55)
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(size.width / 2, 0),
      Offset(size.width / 2, size.height),
      guideLinePaint,
    );
    canvas.drawLine(
      Offset(0, size.height / 2),
      Offset(size.width, size.height / 2),
      guideLinePaint,
    );

    if (showGuide) {
      final guidePainter = TextPainter(
        text: TextSpan(
          text: glyph,
          style: TextStyle(
            fontFamily: IeumTypography.displayFontFamily,
            fontSize: IeumTypography.hangulGlyphSize,
            color: guideColor.withValues(alpha: guideAlpha),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      guidePainter.paint(
        canvas,
        Offset(
          (size.width - guidePainter.width) / 2,
          (size.height - guidePainter.height) / 2,
        ),
      );
    }

    final strokePaint = Paint()
      ..color = strokeColor
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 9
      ..style = PaintingStyle.stroke;

    final dotPaint = Paint()
      ..color = strokeColor
      ..style = PaintingStyle.fill;

    for (final stroke in strokes) {
      if (stroke.isEmpty) {
        continue;
      }
      if (stroke.length == 1) {
        canvas.drawCircle(stroke.first, 4.5, dotPaint);
        continue;
      }
      final path = Path()..moveTo(stroke.first.dx, stroke.first.dy);
      for (var i = 1; i < stroke.length; i++) {
        path.lineTo(stroke[i].dx, stroke[i].dy);
      }
      canvas.drawPath(path, strokePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _HangulTracePainter oldDelegate) {
    return oldDelegate.glyph != glyph ||
        oldDelegate.version != version ||
        oldDelegate.showGuide != showGuide ||
        oldDelegate.guideAlpha != guideAlpha;
  }
}
