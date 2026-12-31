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

  HangulEntry _selected = HangulCatalog.entries.first;
  final List<List<Offset>> _strokes = [];
  List<Offset> _activeStroke = [];
  int? _activePointer;
  bool _isDrawing = false;
  int _strokeVersion = 0;
  IeumCharacterState _avatarState = IeumCharacterState.idle;
  String? _strokeFeedback;

  void _selectEntry(HangulEntry entry) {
    setState(() {
      _selected = entry;
      _strokes.clear();
      _activeStroke = [];
      _activePointer = null;
      _isDrawing = false;
      _strokeVersion++;
      _strokeFeedback = null;
      _avatarState = IeumCharacterState.idle;
    });
    if (ref.read(settingsProvider).voiceOverEnabled) {
      ref.read(voiceOverProvider).speakKorean(entry.glyph);
    }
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

  void _checkStroke(IeumL10n l10n) {
    final pointCount = _strokes.fold<int>(0, (sum, s) => sum + s.length);
    if (pointCount < 4) {
      IeumFeedback.play(FeedbackType.wrong);
      ref.read(studyActivityProvider.notifier).recordActivity(
            kind: StudyActivityKind.hangul,
            correct: false,
          );
      setState(() {
        _avatarState = IeumCharacterState.sadSoft;
        _strokeFeedback = l10n.wrongBanner;
      });
      return;
    }
    IeumFeedback.play(FeedbackType.correct);
    final expDelta = ExpPolicy.expFor(ExpAwardEvent.hangulStrokeComplete);
    final awarded = ref
        .read(profileProvider.notifier)
        .addExp(expDelta, itemKey: 'hangul:${_selected.glyph}');
    ref.read(profileProvider.notifier).recordStudySession();
    ref
        .read(hangulMasteryProvider.notifier)
        .recordSuccess(_selected.glyph, delta: 25);
    ref
        .read(dailyQuestProvider.notifier)
        .increment(DailyQuestKind.drillPractice);
    ref.read(studyActivityProvider.notifier).recordActivity(
          kind: StudyActivityKind.hangul,
          correct: true,
          expEarned: awarded ? expDelta : 0,
          completedSession: true,
        );
    setState(() {
      _avatarState = IeumCharacterState.cheer;
      _strokeFeedback =
          awarded ? '${l10n.correctBanner} +$expDelta EXP' : l10n.correctBanner;
    });
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    final profile = ref.watch(profileProvider);
    final mastery = ref.watch(hangulMasteryProvider);
    final l10n = IeumL10n.of(profile.preferredLanguage);
    final textTheme = Theme.of(context).textTheme;

    final masteredCount = mastery.values.where((v) => v >= 100).length;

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
                      tokens, profile.avatarConfig, l10n, textTheme),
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
    IeumL10n l10n,
    TextTheme textTheme,
  ) {
    final isSuccess = _avatarState == IeumCharacterState.cheer;
    return PressableBlock(
      padding: const EdgeInsets.all(IeumSpace.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                _selected.glyph,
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
                      '${_selected.glyph}  (${_selected.romanization})',
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (_selected.sampleWord.isNotEmpty)
                      Text(
                        _selected.sampleWord,
                        style: textTheme.bodySmall?.copyWith(
                          color: tokens.textSecondary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    Text(l10n.traceHint, style: textTheme.bodySmall),
                  ],
                ),
              ),
              PressableBlock(
                onTap: () => ref
                    .read(voiceOverProvider)
                    .speakKorean(_selected.glyph, rate: 0.75),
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
          const SizedBox(height: IeumSpace.m),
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
                      glyph: _selected.glyph,
                      strokes: _strokes,
                      version: _strokeVersion,
                      guideColor: tokens.border,
                      strokeColor: tokens.textPrimary,
                    ),
                  ),
                ),
              ),
            ),
          ),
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
                Text(
                  _strokeFeedback!,
                  style: textTheme.bodySmall?.copyWith(
                    color: isSuccess ? tokens.successText : tokens.dangerText,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: IeumSpace.m),
          Row(
            children: [
              Expanded(
                child: VoxelButton(
                  label: l10n.clearStroke,
                  variant: VoxelButtonVariant.surface,
                  onTap: () => setState(() {
                    _strokes.clear();
                    _activeStroke = [];
                    _activePointer = null;
                    _isDrawing = false;
                    _strokeVersion++;
                    _strokeFeedback = null;
                  }),
                ),
              ),
              const SizedBox(width: IeumSpace.s),
              Expanded(
                child: VoxelButton(
                  label: l10n.checkStroke,
                  variant: VoxelButtonVariant.primary,
                  onTap: () => _checkStroke(l10n),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _section(
    IeumThemeTokens tokens,
    String title,
    String assetId,
    HangulKind kind,
    Map<String, int> mastery,
    TextTheme textTheme,
  ) {
    final items = HangulCatalog.byKind(kind);
    return PressableBlock(
      padding: const EdgeInsets.all(IeumSpace.m),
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
              final pct = (mastery[e.glyph] ?? 0).clamp(0, 100);
              return PressableBlock(
                onTap: () => _selectEntry(e),
                backgroundColor:
                    active ? tokens.secondaryAction : tokens.surfaceMuted,
                borderColor:
                    active ? tokens.secondaryActionBorder : tokens.border,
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
                        color: active
                            ? tokens.onSecondaryAction
                            : tokens.textPrimary,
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
                          backgroundColor:
                              active ? IeumColors.inkMuted : tokens.border,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            pct >= 80
                                ? IeumColors.moss
                                : (pct >= 40
                                    ? IeumColors.ochre
                                    : IeumColors.clay),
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
                            ? tokens.onBannerAccent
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

class _HangulTracePainter extends CustomPainter {
  const _HangulTracePainter({
    required this.glyph,
    required this.strokes,
    required this.version,
    required this.guideColor,
    required this.strokeColor,
  });

  final String glyph;
  final List<List<Offset>> strokes;
  final int version;
  final Color guideColor;
  final Color strokeColor;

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

    final guidePainter = TextPainter(
      text: TextSpan(
        text: glyph,
        style: TextStyle(
          fontFamily: IeumTypography.displayFontFamily,
          fontSize: IeumTypography.hangulGlyphSize,
          color: guideColor.withValues(alpha: 0.45),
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
    return oldDelegate.glyph != glyph || oldDelegate.version != version;
  }
}
