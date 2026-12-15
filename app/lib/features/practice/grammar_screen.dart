import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ieum_app/assets/asset_catalog.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/feedback/voice_service.dart';
import 'package:ieum_app/core/l10n/ieum_l10n.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/core/widgets/pressable_block.dart';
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
      ref.read(profileProvider.notifier).addExp(5);
      ref
          .read(dailyQuestProvider.notifier)
          .increment(DailyQuestKind.drillPractice);
    }
  }

  @override
  Widget build(BuildContext context) {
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
                            'world.learning_objects.vocab_book'),
                        width: 40,
                        height: 40,
                      ),
                      const SizedBox(width: IeumSpace.s),
                      Expanded(
                        child: Text(
                          unit.pattern,
                          style: textTheme.titleMedium?.copyWith(
                            color: IeumColors.indigoDeep,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      PressableBlock(
                        onTap: () => ref
                            .read(voiceOverProvider)
                            .speakKorean(unit.exampleKo),
                        backgroundColor: IeumColors.indigoDeep,
                        borderColor: IeumColors.indigoRight,
                        borderRadius: IeumRadius.s,
                        shadowDepth: 2,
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
                      color: IeumColors.cream,
                      borderRadius: BorderRadius.circular(IeumRadius.s),
                      border: Border.all(color: IeumColors.sand),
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
                    children: List.generate(unit.options.length, (idx) {
                      final chosen = _selectedOptions[unit.id] == idx;
                      final right = chosen && idx == unit.correctIndex;
                      final wrong = chosen && idx != unit.correctIndex;
                      return PressableBlock(
                        onTap: () => _selectAnswer(unit, idx),
                        backgroundColor: right
                            ? IeumColors.sage.withValues(alpha: 0.4)
                            : wrong
                                ? IeumColors.terracotta.withValues(alpha: 0.25)
                                : IeumColors.paper,
                        borderColor: right
                            ? IeumColors.sageDark
                            : wrong
                                ? IeumColors.terracotta
                                : IeumColors.sand,
                        borderRadius: IeumRadius.s,
                        shadowDepth: chosen ? 2 : 1,
                        padding: const EdgeInsets.symmetric(
                          horizontal: IeumSpace.m,
                          vertical: IeumSpace.xs + 2,
                        ),
                        child: Text(
                          unit.options[idx],
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: IeumColors.indigoDeep,
                          ),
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
