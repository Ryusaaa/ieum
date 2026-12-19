import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/features/content/content_models.dart';
import 'package:ieum_app/models/profile_models.dart';
import 'package:ieum_app/state/srs_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Book vocab translation payload handling', () {
    test('separates meaning_id and meaning_en without polluting meaningKo',
        () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final ctrl = container.read(srsProvider.notifier);
      ctrl.syncDownloadedBookVocab([
        (
          bookSlug: 'vocab_1500_intermediate',
          bookTitle: '1500 Intermediate Korean Vocabulary',
          items: const [
            ContentItem(
              id: '1',
              chapter: 'ch1',
              position: 1,
              type: 'kartu_kosakata',
              version: 1,
              payload: {
                'korean': '가계부',
                'meaning': 'household ledger',
                'meaning_id': 'buku catatan keuangan',
                'translation': 'machine',
              },
            ),
            ContentItem(
              id: '2',
              chapter: 'ch1',
              position: 2,
              type: 'kartu_kosakata',
              version: 1,
              payload: {
                'korean': '가격',
                'meaning': 'price',
              },
            ),
          ],
        ),
      ]);

      final cards = container.read(srsProvider).cards;
      expect(cards.length, 2);

      final translated = cards[0];
      expect(translated.meaningId, 'buku catatan keuangan');
      expect(translated.meaningEn, 'household ledger');
      expect(translated.meaningKo, isEmpty);
      expect(translated.isMachineTranslated, isTrue);
      expect(
          translated.meaningFor(PreferredLanguage.id), 'buku catatan keuangan');
      expect(translated.isFallbackEnglishFor(PreferredLanguage.id), isFalse);

      final untranslated = cards[1];
      expect(untranslated.meaningId, isEmpty);
      expect(untranslated.meaningKo, isEmpty);
      expect(untranslated.isMachineTranslated, isFalse);
      expect(untranslated.meaningFor(PreferredLanguage.id), 'price');
      expect(untranslated.isFallbackEnglishFor(PreferredLanguage.id), isTrue);

      await ctrl.reportTranslationIssue(translated.id);
      expect(
        container.read(srsProvider).reportedTranslationIds,
        contains(translated.id),
      );
    });
  });
}
