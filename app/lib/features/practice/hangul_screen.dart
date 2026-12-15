import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ieum_app/assets/asset_catalog.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/feedback/voice_service.dart';
import 'package:ieum_app/core/l10n/ieum_l10n.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/core/widgets/pressable_block.dart';
import 'package:ieum_app/core/widgets/voxel_button.dart';
import 'package:ieum_app/domain/hangul_catalog.dart';
import 'package:ieum_app/features/avatar/avatar_state.dart';
import 'package:ieum_app/features/avatar/voxel_avatar.dart';
import 'package:ieum_app/features/quests/daily_quest_controller.dart';
import 'package:ieum_app/features/settings/settings_controller.dart';
import 'package:ieum_app/routing/app_router.dart';
import 'package:ieum_app/state/session_controller.dart';

class HangulStudioScreen extends ConsumerStatefulWidget {
  const HangulStudioScreen({super.key});

  @override
  ConsumerState<HangulStudioScreen> createState() => _HangulStudioScreenState();
}

class _HangulStudioScreenState extends ConsumerState<HangulStudioScreen> {
  HangulEntry _selected = HangulCatalog.entries.first;
  final List<List<Offset>> _strokes = [];
  List<Offset> _activeStroke = [];
  IeumCharacterState _avatarState = IeumCharacterState.idle;
  String? _strokeFeedback;

  void _selectEntry(HangulEntry entry) {
    setState(() {
      _selected = entry;
      _strokes.clear();
      _strokeFeedback = null;
      _avatarState = IeumCharacterState.idle;
    });
    if (ref.read(settingsProvider).voiceOverEnabled) {
      ref.read(voiceOverProvider).speakKorean(entry.glyph);
    }
  }

  void _checkStroke(IeumL10n l10n) {
    final pointCount = _strokes.fold<int>(0, (sum, s) => sum + s.length);
    if (pointCount < 4) {
      IeumFeedback.play(FeedbackType.wrong);
      setState(() {
        _avatarState = IeumCharacterState.sadSoft;
        _strokeFeedback = l10n.wrongBanner;
      });
      return;
    }
    IeumFeedback.play(FeedbackType.correct);
    ref.read(profileProvider.notifier).addExp(5);
    ref
        .read(dailyQuestProvider.notifier)
        .increment(DailyQuestKind.drillPractice);
    setState(() {
      _avatarState = IeumCharacterState.cheer;
      _strokeFeedback = '${l10n.correctBanner} +5 EXP';
    });
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider);
    final l10n = IeumL10n.of(profile.preferredLanguage);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.hangulTitle),
        leading: IconButton(
          tooltip: 'Back',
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
          _buildTracingCard(profile.avatarConfig, l10n, textTheme),
          const SizedBox(height: IeumSpace.m),
          _section(
            l10n.consonants,
            'world.hangul.hangul_tile_consonant',
            HangulKind.consonant,
            textTheme,
          ),
          const SizedBox(height: IeumSpace.m),
          _section(
            l10n.vowels,
            'world.hangul.hangul_tile_vowel',
            HangulKind.vowel,
            textTheme,
          ),
          const SizedBox(height: IeumSpace.m),
          _section(
            l10n.syllables,
            'world.hangul.hangul_tile_syllable',
            HangulKind.syllable,
            textTheme,
          ),
        ],
      ),
    );
  }

  Widget _buildTracingCard(
    dynamic avatarConfig,
    IeumL10n l10n,
    TextTheme textTheme,
  ) {
    return PressableBlock(
      padding: const EdgeInsets.all(IeumSpace.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              VoxelAvatar(
                config: avatarConfig,
                size: 56,
                state: _avatarState,
              ),
              const SizedBox(width: IeumSpace.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_selected.glyph}  (${_selected.romanization})',
                      style: textTheme.headlineMedium,
                    ),
                    if (_selected.sampleWord.isNotEmpty)
                      Text(
                        _selected.sampleWord,
                        style: textTheme.bodySmall?.copyWith(
                          color: IeumColors.indigoTop,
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
                backgroundColor: IeumColors.indigoDeep,
                borderColor: IeumColors.indigoRight,
                borderRadius: IeumRadius.s,
                padding: const EdgeInsets.all(IeumSpace.s),
                semanticLabel: l10n.playVoiceOver,
                child: Image.asset(
                  AssetCatalog.resolve('ui.icon.speaker'),
                  width: 24,
                  height: 24,
                ),
              ),
            ],
          ),
          const SizedBox(height: IeumSpace.m),
          Center(
            child: GestureDetector(
              onPanStart: (d) => setState(() {
                _activeStroke = [d.localPosition];
                _strokes.add(_activeStroke);
              }),
              onPanUpdate: (d) => setState(() {
                _activeStroke.add(d.localPosition);
              }),
              child: Container(
                width: 220,
                height: 180,
                decoration: BoxDecoration(
                  color: IeumColors.cream,
                  borderRadius: BorderRadius.circular(IeumRadius.m),
                  border: Border.all(color: IeumColors.sand, width: 1.5),
                ),
                child: CustomPaint(
                  painter: _HangulTracePainter(
                    glyph: _selected.glyph,
                    strokes: _strokes,
                  ),
                ),
              ),
            ),
          ),
          if (_strokeFeedback != null) ...[
            const SizedBox(height: IeumSpace.s),
            Center(
              child: Text(
                _strokeFeedback!,
                style: textTheme.bodySmall?.copyWith(
                  color: _avatarState == IeumCharacterState.cheer
                      ? IeumColors.sageDark
                      : IeumColors.terracottaDark,
                  fontWeight: FontWeight.w700,
                ),
              ),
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
    String title,
    String assetId,
    HangulKind kind,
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
              return PressableBlock(
                onTap: () => _selectEntry(e),
                backgroundColor:
                    active ? IeumColors.indigoDeep : IeumColors.cream,
                borderColor: active ? IeumColors.indigoRight : IeumColors.sand,
                borderRadius: IeumRadius.s,
                shadowDepth: active ? 2 : 1,
                padding: const EdgeInsets.symmetric(
                  horizontal: IeumSpace.m,
                  vertical: IeumSpace.s,
                ),
                child: Text(
                  '${e.glyph} (${e.romanization})',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: active ? IeumColors.cream : IeumColors.indigoDeep,
                  ),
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
  const _HangulTracePainter({required this.glyph, required this.strokes});

  final String glyph;
  final List<List<Offset>> strokes;

  @override
  void paint(Canvas canvas, Size size) {
    final guidePainter = TextPainter(
      text: TextSpan(
        text: glyph,
        style: TextStyle(
          fontFamily: IeumTypography.displayFontFamily,
          fontSize: 112,
          color: IeumColors.sand.withValues(alpha: 0.45),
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
      ..color = IeumColors.indigoDeep
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 7
      ..style = PaintingStyle.stroke;

    for (final stroke in strokes) {
      if (stroke.length < 2) {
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
    return oldDelegate.glyph != glyph || oldDelegate.strokes != strokes;
  }
}
