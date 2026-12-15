import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ieum_app/assets/asset_catalog.dart';
import 'package:ieum_app/routing/app_router.dart';
import 'package:ieum_app/state/session_controller.dart';
import 'package:ieum_app/state/srs_controller.dart';
import 'package:ieum_app/theme/ieum_tokens.dart';

class FlashcardScreen extends ConsumerStatefulWidget {
  const FlashcardScreen({super.key});

  @override
  ConsumerState<FlashcardScreen> createState() => _FlashcardScreenState();
}

class _FlashcardScreenState extends ConsumerState<FlashcardScreen> {
  static const double _iconSize = 72;
  bool _revealed = false;

  @override
  Widget build(BuildContext context) {
    final deck = ref.watch(srsProvider);
    final profile = ref.watch(profileProvider);
    final due = deck.dueCards(DateTime.now().toUtc());
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Flashcard SRS'),
        leading: IconButton(
          onPressed: () => context.go(IeumRoutes.home),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(IeumSpacing.lg),
        child: due.isEmpty
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      AssetCatalog.resolve(
                          'world.learning_objects.srs_flashcard'),
                      width: _iconSize,
                      height: _iconSize,
                    ),
                    const SizedBox(height: IeumSpacing.md),
                    Text('Semua kartu selesai direview!',
                        style: textTheme.titleMedium),
                    Text(
                      'Antrean sinkron offline: ${deck.pendingEvents.length} review',
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Jatuh tempo: ${due.length} kartu',
                      style: textTheme.bodySmall),
                  const SizedBox(height: IeumSpacing.md),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(IeumSpacing.xl),
                      child: Column(
                        children: [
                          Text(due.first.hangul,
                              style: textTheme.headlineMedium),
                          const SizedBox(height: IeumSpacing.sm),
                          Text(due.first.romanization,
                              style: textTheme.bodySmall),
                          if (_revealed) ...[
                            const SizedBox(height: IeumSpacing.md),
                            Text(
                              due.first.meaningFor(profile.preferredLanguage),
                              style: textTheme.titleMedium,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: IeumSpacing.md),
                  if (!_revealed)
                    FilledButton(
                      onPressed: () => setState(() => _revealed = true),
                      child: const Text('Lihat Arti'),
                    )
                  else
                    Wrap(
                      alignment: WrapAlignment.spaceEvenly,
                      spacing: IeumSpacing.sm,
                      children: [
                        _gradeButton(due.first.id, 'Ulang', 1),
                        _gradeButton(due.first.id, 'Sulit', 3),
                        _gradeButton(due.first.id, 'Baik', 4),
                        _gradeButton(due.first.id, 'Mudah', 5),
                      ],
                    ),
                ],
              ),
      ),
    );
  }

  Widget _gradeButton(String cardId, String label, int grade) {
    return FilledButton(
      onPressed: () {
        ref.read(srsProvider.notifier).reviewCard(cardId, grade);
        setState(() => _revealed = false);
      },
      child: Text(label),
    );
  }
}
