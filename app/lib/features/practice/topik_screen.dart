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
import 'package:ieum_app/core/widgets/ieum_bottom_nav.dart';
import 'package:ieum_app/core/widgets/pressable_block.dart';
import 'package:ieum_app/core/widgets/voxel_button.dart';
import 'package:ieum_app/domain/topik_session.dart';
import 'package:ieum_app/features/rewards/celebration_dialog.dart';
import 'package:ieum_app/routing/app_router.dart';
import 'package:ieum_app/state/session_controller.dart';

class TopikPracticeScreen extends ConsumerStatefulWidget {
  const TopikPracticeScreen({super.key});

  @override
  ConsumerState<TopikPracticeScreen> createState() =>
      _TopikPracticeScreenState();
}

class _TopikPracticeScreenState extends ConsumerState<TopikPracticeScreen> {
  static const int _initialSeconds = 300;
  final Map<String, int> _answers = {};
  int _remainingSeconds = _initialSeconds;
  bool _submitted = false;
  bool _focusMode = true;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_remainingSeconds > 0 && !_submitted) {
        setState(() => _remainingSeconds--);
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
    final profile = ref.watch(profileProvider);
    final l10n = IeumL10n.of(profile.preferredLanguage);
    final questions = TopikCatalog.sampleQuestions;
    final textTheme = Theme.of(context).textTheme;
    final minutes = (_remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (_remainingSeconds % 60).toString().padLeft(2, '0');
    final score = TopikCatalog.scoreAnswers(questions, _answers);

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
            _buildHeaderBanner(l10n, textTheme, score, questions.length),
            const SizedBox(height: IeumSpace.m),
            for (final q in questions) ...[
              _buildQuestionCard(q, profile.preferredLanguage, l10n, textTheme),
              const SizedBox(height: IeumSpace.s),
            ],
            const SizedBox(height: IeumSpace.m),
            VoxelButton(
              label: l10n.submitExam,
              variant: VoxelButtonVariant.primary,
              expand: true,
              feedbackType: FeedbackType.complete,
              onTap: _submitted
                  ? null
                  : () {
                      final prevLevel = ref.read(profileProvider).stats.level;
                      ref.read(profileProvider.notifier).addExp(20);
                      setState(() => _submitted = true);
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
          ],
        ),
        bottomNavigationBar: IeumBottomNav(currentIndex: 2, l10n: l10n),
      ),
    );
  }

  Widget _buildHeaderBanner(
    IeumL10n l10n,
    TextTheme textTheme,
    int score,
    int total,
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
              _submitted ? l10n.scoreResult(score, total) : l10n.topikTitle,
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
    TopikQuestion q,
    dynamic preferredLanguage,
    IeumL10n l10n,
    TextTheme textTheme,
  ) {
    final chosen = _answers[q.id];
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
                  backgroundColor: IeumColors.indigoDeep,
                  borderColor: IeumColors.indigoRight,
                  borderRadius: IeumRadius.s,
                  shadowDepth: 2,
                  padding: const EdgeInsets.all(IeumSpace.s),
                  child: Image.asset(
                    AssetCatalog.resolve('ui.icon.speaker'),
                    width: 22,
                    height: 22,
                  ),
                ),
            ],
          ),
          const SizedBox(height: IeumSpace.s),
          Wrap(
            spacing: IeumSpace.s,
            runSpacing: IeumSpace.s,
            children: List.generate(q.options.length, (idx) {
              final selected = chosen == idx;
              final isCorrectChoice = _submitted && idx == q.correctIndex;
              final isWrongChoice =
                  _submitted && selected && idx != q.correctIndex;
              return PressableBlock(
                onTap: _submitted
                    ? null
                    : () => setState(() => _answers[q.id] = idx),
                backgroundColor: isCorrectChoice
                    ? IeumColors.sage.withValues(alpha: 0.4)
                    : isWrongChoice
                        ? IeumColors.terracotta.withValues(alpha: 0.25)
                        : selected
                            ? IeumColors.gold
                            : IeumColors.cream,
                borderColor: isCorrectChoice
                    ? IeumColors.sageDark
                    : isWrongChoice
                        ? IeumColors.terracotta
                        : selected
                            ? IeumColors.goldDark
                            : IeumColors.sand,
                borderRadius: IeumRadius.s,
                shadowDepth: selected ? 2 : 1,
                padding: const EdgeInsets.symmetric(
                  horizontal: IeumSpace.m,
                  vertical: IeumSpace.s,
                ),
                child: Text(
                  q.options[idx],
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: IeumColors.indigoDeep,
                  ),
                ),
              );
            }),
          ),
          if (_submitted && explanation.isNotEmpty) ...[
            const SizedBox(height: IeumSpace.s),
            Text(
              '${l10n.explanationLabel}: $explanation',
              style: textTheme.bodySmall?.copyWith(
                color: chosen == q.correctIndex
                    ? IeumColors.sageDark
                    : IeumColors.terracottaDark,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
