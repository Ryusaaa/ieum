import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ieum_app/assets/asset_catalog.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/feedback/voice_service.dart';
import 'package:ieum_app/core/l10n/ieum_l10n.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/core/widgets/pressable_block.dart';
import 'package:ieum_app/domain/exp_policy.dart';
import 'package:ieum_app/domain/grammar_catalog.dart';
import 'package:ieum_app/features/quests/daily_quest_controller.dart';
import 'package:ieum_app/routing/app_router.dart';
import 'package:ieum_app/state/session_controller.dart';

class GrammarStudioScreen extends ConsumerStatefulWidget {
  const GrammarStudioScreen({super.key});

  @override
  ConsumerState<GrammarStudioScreen> createState() =>
      _GrammarStudioScreenState();
}

class _GrammarStudioScreenState extends ConsumerState<GrammarStudioScreen> {
  final Map<String, int> _selectedOptions = {};
  final Set<String> _rewardedUnits = {};

  void _selectAnswer(GrammarUnit unit, int index) {
    final correct = index == unit.correctIndex;
    setState(() => _selectedOptions[unit.id] = index);
    IeumFeedback.play(correct ? FeedbackType.correct : FeedbackType.wrong);
    if (correct && _rewardedUnits.add(unit.id)) {
      ref
          .read(profileProvider.notifier)
          .addExp(ExpPolicy.expFor(ExpAwardEvent.grammarDrillCorrect));
      ref
          .read(dailyQuestProvider.notifier)
          .increment(DailyQuestKind.drillPractice);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    final profile = ref.watch(profileProvider);
    final l10n = IeumL10n.of(profile.preferredLanguage);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.grammarTitle),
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
          for (final unit in GrammarCatalog.units) ...[
            PressableBlock(
              padding: const EdgeInsets.all(IeumSpace.m),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Image.asset(
                        AssetCatalog.resolve(
                          'world.learning_objects.vocab_book',
                        ),
                        width: 40,
                        height: 40,
                      ),
                      const SizedBox(width: IeumSpace.s),
                      Expanded(
                        child: Text(
                          unit.pattern,
                          style: textTheme.titleMedium?.copyWith(
                            color: tokens.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      PressableBlock(
                        onTap: () => ref
                            .read(voiceOverProvider)
                            .speakKorean(unit.exampleKo),
                        backgroundColor: tokens.secondaryAction,
                        borderColor: tokens.secondaryActionBorder,
                        borderRadius: IeumRadius.s,
                        shadowDepth: IeumElevation.subtle,
                        padding: const EdgeInsets.all(IeumSpace.s),
                        semanticLabel: l10n.playVoiceOver,
                        child: Image.asset(
                          AssetCatalog.resolve('ui.icon.speaker'),
                          width: 20,
                          height: 20,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: IeumSpace.s),
                  Text(
                    unit.explanationFor(profile.preferredLanguage),
                    style: textTheme.bodySmall,
                  ),
                  const SizedBox(height: IeumSpace.s),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(IeumSpace.s),
                    decoration: BoxDecoration(
                      color: tokens.surfaceMuted,
                      borderRadius: BorderRadius.circular(IeumRadius.s),
                      border: Border.all(color: tokens.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${l10n.grammarSampleLabel}: ${unit.exampleKo}',
                          style: textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          unit.exampleTranslationFor(profile.preferredLanguage),
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: IeumSpace.s),
                  Text(
                    '${l10n.grammarCheckLabel}: ${unit.quizPrompt}',
                    style: textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: IeumSpace.xs),
                  Wrap(
                    spacing: IeumSpace.s,
                    runSpacing: IeumSpace.xs,
                    children: List.generate(unit.options.length, (idx) {
                      final chosen = _selectedOptions[unit.id] == idx;
                      final right = chosen && idx == unit.correctIndex;
                      final wrong = chosen && idx != unit.correctIndex;
                      return PressableBlock(
                        onTap: () => _selectAnswer(unit, idx),
                        backgroundColor: right
                            ? tokens.successFill.withValues(alpha: 0.32)
                            : wrong
                                ? tokens.dangerFill.withValues(alpha: 0.16)
                                : tokens.surfaceMuted,
                        borderColor: right
                            ? tokens.successBorder
                            : wrong
                                ? tokens.dangerFill
                                : tokens.border,
                        borderRadius: IeumRadius.s,
                        shadowDepth:
                            chosen ? IeumElevation.subtle : IeumElevation.none,
                        padding: const EdgeInsets.symmetric(
                          horizontal: IeumSpace.m,
                          vertical: IeumSpace.xsPlus,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (right) ...[
                              Icon(
                                Icons.check_circle_outline_rounded,
                                size: 16,
                                color: tokens.successText,
                              ),
                              const SizedBox(width: IeumSpace.xs),
                            ] else if (wrong) ...[
                              Icon(
                                Icons.cancel_outlined,
                                size: 16,
                                color: tokens.dangerText,
                              ),
                              const SizedBox(width: IeumSpace.xs),
                            ],
                            Text(
                              unit.options[idx],
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: tokens.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),
            const SizedBox(height: IeumSpace.m),
          ],
        ],
      ),
    );
  }
}
