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
import 'package:ieum_app/domain/study_streak.dart';
import 'package:ieum_app/features/content/book_content_organizer.dart';
import 'package:ieum_app/features/content/content_controller.dart';
import 'package:ieum_app/features/content/content_models.dart';
import 'package:ieum_app/features/quests/daily_quest_controller.dart';
import 'package:ieum_app/routing/app_router.dart';
import 'package:ieum_app/state/progress_store.dart';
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
  List<({String bookSlug, String bookTitle, String chapter, ContentItem item})>
      _downloadedGrammar = const [];
  String _loadedSignature = '';
  String _sourceFilter = 'all';
  int? _selectedUnitIndex;

  Future<void> _syncDownloadedGrammar(
    Map<String, DownloadedBookMeta> downloaded,
  ) async {
    final completed = downloaded.values
        .where((meta) => meta.isComplete)
        .toList(growable: false)
      ..sort((a, b) => a.book.slug.compareTo(b.book.slug));
    final signature = completed
        .map((m) => '${m.book.slug}:${m.book.version}:${m.downloadedItems}')
        .join('|');
    if (signature == _loadedSignature) {
      return;
    }
    _loadedSignature = signature;

    final controller = ref.read(contentControllerProvider.notifier);
    final collected = <({
      String bookSlug,
      String bookTitle,
      String chapter,
      ContentItem item
    })>[];
    for (final meta in completed) {
      final items = await controller.loadOfflineItems(meta.book.slug);
      for (final item in items) {
        if (item.type != 'soal_tata_bahasa') {
          continue;
        }
        final chapter =
            item.chapter.trim().isEmpty ? 'Umum' : item.chapter.trim();
        collected.add((
          bookSlug: meta.book.slug,
          bookTitle: meta.book.title,
          chapter: chapter,
          item: item,
        ));
      }
    }
    if (!mounted) {
      return;
    }
    setState(() => _downloadedGrammar = collected);
  }

  void _selectAnswer(GrammarUnit unit, int index) {
    final correct = index == unit.correctIndex;
    setState(() => _selectedOptions[unit.id] = index);
    IeumFeedback.play(correct ? FeedbackType.correct : FeedbackType.wrong);
    var expEarned = 0;
    if (correct && _rewardedUnits.add(unit.id)) {
      final expDelta = ExpPolicy.expFor(ExpAwardEvent.grammarDrillCorrect);
      final awarded = ref
          .read(profileProvider.notifier)
          .addExp(expDelta, itemKey: 'grammar:${unit.id}');
      if (awarded) {
        expEarned = expDelta;
      }
      ref.read(profileProvider.notifier).recordStudySession();
      ref
          .read(dailyQuestProvider.notifier)
          .increment(DailyQuestKind.drillPractice);
    }
    ref.read(studyActivityProvider.notifier).recordActivity(
          kind: StudyActivityKind.grammar,
          correct: correct,
          expEarned: expEarned,
          completedSession: correct,
        );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    final profile = ref.watch(profileProvider);
    final contentState = ref.watch(contentControllerProvider);
    final l10n = IeumL10n.of(profile.preferredLanguage);
    final textTheme = Theme.of(context).textTheme;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _syncDownloadedGrammar(contentState.downloaded);
      }
    });

    final downloadedBooks = <String, String>{};
    for (final entry in _downloadedGrammar) {
      downloadedBooks[entry.bookSlug] = entry.bookTitle;
    }
    final showBuiltIn = _sourceFilter == 'all' || _sourceFilter == 'builtin';
    final filteredBookItems = _sourceFilter == 'builtin'
        ? const <({
            String bookSlug,
            String bookTitle,
            String chapter,
            ContentItem item
          })>[]
        : _sourceFilter == 'all'
            ? _downloadedGrammar
            : _downloadedGrammar
                .where((e) => e.bookSlug == _sourceFilter)
                .toList(growable: false);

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
          if (_downloadedGrammar.isNotEmpty) ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterChip(tokens, textTheme, 'all', 'Semua'),
                  const SizedBox(width: IeumSpace.xs),
                  _buildFilterChip(tokens, textTheme, 'builtin', 'Bawaan'),
                  for (final entry in downloadedBooks.entries) ...[
                    const SizedBox(width: IeumSpace.xs),
                    _buildFilterChip(
                      tokens,
                      textTheme,
                      entry.key,
                      entry.value,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: IeumSpace.m),
          ],
          if (showBuiltIn) ...[
            _buildUnitBlockMap(tokens, textTheme),
            const SizedBox(height: IeumSpace.m),
            for (var i = 0; i < GrammarCatalog.units.length; i++)
              if (_selectedUnitIndex == null || _selectedUnitIndex == i) ...[
                Builder(builder: (context) {
                  final unit = GrammarCatalog.units[i];
                  return PressableBlock(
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
                                unit.exampleTranslationFor(
                                    profile.preferredLanguage),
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
                                      ? tokens.dangerFill
                                          .withValues(alpha: 0.16)
                                      : tokens.surfaceMuted,
                              borderColor: right
                                  ? tokens.successBorder
                                  : wrong
                                      ? tokens.dangerFill
                                      : tokens.border,
                              borderRadius: IeumRadius.s,
                              shadowDepth: chosen
                                  ? IeumElevation.subtle
                                  : IeumElevation.none,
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
                  );
                }),
                const SizedBox(height: IeumSpace.m),
              ],
          ],
          for (final entry in filteredBookItems) ...[
            _buildBookGrammarCard(tokens, l10n, textTheme, entry),
            const SizedBox(height: IeumSpace.m),
          ],
        ],
      ),
    );
  }

  Widget _buildFilterChip(
    IeumThemeTokens tokens,
    TextTheme textTheme,
    String key,
    String label,
  ) {
    final selected = _sourceFilter == key;
    return PressableBlock(
      onTap: () => setState(() => _sourceFilter = key),
      backgroundColor: selected ? tokens.selectedFill : tokens.surfaceMuted,
      borderColor: selected ? tokens.selectedBorder : tokens.border,
      borderRadius: IeumRadius.pill,
      padding: const EdgeInsets.symmetric(
        horizontal: IeumSpace.m,
        vertical: IeumSpace.xs,
      ),
      child: Text(
        label,
        style: textTheme.labelSmall?.copyWith(
          color: selected ? tokens.onSelectedFill : tokens.textPrimary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildBookGrammarCard(
    IeumThemeTokens tokens,
    IeumL10n l10n,
    TextTheme textTheme,
    ({
      String bookSlug,
      String bookTitle,
      String chapter,
      ContentItem item
    }) entry,
  ) {
    final structured = BookContentOrganizer.structureExplanation(entry.item);
    final speakTarget = structured.examples.isNotEmpty
        ? structured.examples.first
        : structured.headline;
    return PressableBlock(
      padding: const EdgeInsets.all(IeumSpace.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${entry.bookTitle} • ${entry.chapter}',
            style: textTheme.labelSmall?.copyWith(
              color: tokens.textSecondary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: IeumSpace.xs),
          Row(
            children: [
              Expanded(
                child: Text(
                  structured.headline,
                  style: textTheme.titleMedium?.copyWith(
                    color: tokens.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              PressableBlock(
                onTap: () =>
                    ref.read(voiceOverProvider).speakKorean(speakTarget),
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
          for (final p in structured.paragraphs) ...[
            const SizedBox(height: IeumSpace.xs),
            Text(p, style: textTheme.bodySmall),
          ],
          if (structured.examples.isNotEmpty) ...[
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
                  for (final ex in structured.examples)
                    Text(
                      ex,
                      style: textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildUnitBlockMap(IeumThemeTokens tokens, TextTheme textTheme) {
    return Container(
      padding: const EdgeInsets.all(IeumSpace.sPlus),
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Peta 8 Blok',
                style: textTheme.titleSmall?.copyWith(
                  color: tokens.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              PressableBlock(
                onTap: () => setState(() => _selectedUnitIndex = null),
                backgroundColor: _selectedUnitIndex == null
                    ? tokens.selectedFill
                    : tokens.surfaceMuted,
                borderColor: _selectedUnitIndex == null
                    ? tokens.selectedBorder
                    : tokens.border,
                borderRadius: IeumRadius.pill,
                padding: const EdgeInsets.symmetric(
                  horizontal: IeumSpace.s,
                  vertical: IeumSpace.xxs,
                ),
                child: Text(
                  'Semua',
                  style: textTheme.labelSmall?.copyWith(
                    color: _selectedUnitIndex == null
                        ? tokens.onSelectedFill
                        : tokens.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: IeumSpace.xs),
          Wrap(
            spacing: IeumSpace.xs,
            runSpacing: IeumSpace.xs,
            children: [
              for (var i = 0; i < GrammarCatalog.units.length; i++)
                PressableBlock(
                  onTap: () => setState(() => _selectedUnitIndex = i),
                  backgroundColor: _selectedUnitIndex == i
                      ? tokens.primaryAction
                      : tokens.surfaceMuted,
                  borderColor: _selectedUnitIndex == i
                      ? tokens.primaryActionBorder
                      : tokens.border,
                  borderRadius: IeumRadius.s,
                  padding: const EdgeInsets.symmetric(
                    horizontal: IeumSpace.s,
                    vertical: IeumSpace.xs,
                  ),
                  child: Text(
                    '${i + 1}. ${GrammarCatalog.units[i].pattern}',
                    style: textTheme.labelSmall?.copyWith(
                      color: _selectedUnitIndex == i
                          ? tokens.onPrimaryAction
                          : tokens.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
