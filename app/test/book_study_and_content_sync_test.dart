import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/core/feedback/voice_service.dart';
import 'package:ieum_app/core/network/ieum_api_client.dart';
import 'package:ieum_app/domain/topik_session.dart';
import 'package:ieum_app/features/auth/auth_controller.dart';
import 'package:ieum_app/features/content/book_content_organizer.dart';
import 'package:ieum_app/features/content/book_translator_service.dart';
import 'package:ieum_app/features/content/content_book_study_screen.dart';
import 'package:ieum_app/features/content/content_local_store.dart';
import 'package:ieum_app/features/content/content_models.dart';
import 'package:ieum_app/features/content/content_remote_client.dart';
import 'package:ieum_app/features/content/content_repository.dart';
import 'package:ieum_app/features/practice/topik_content_adapter.dart';
import 'package:ieum_app/features/tutor/tutor_book_context.dart';
import 'package:ieum_app/models/profile_models.dart';
import 'package:ieum_app/state/srs_controller.dart';
import 'package:ieum_app/theme/ieum_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _SpyVoiceOverService implements VoiceOverService {
  int speakCalls = 0;
  int stopCalls = 0;

  @override
  Future<void> speakKorean(String text, {double rate = 1.0}) async {
    speakCalls++;
  }

  @override
  Future<void> stop() async {
    stopCalls++;
  }
}

class _StubContentLocalStore implements ContentLocalStore {
  _StubContentLocalStore(this._items);

  final List<ContentItem> _items;

  @override
  Future<void> appendItems(String slug, List<ContentItem> items) async {}

  @override
  Future<void> replaceItems(String slug, List<ContentItem> items) async {}

  @override
  Future<void> mergeItemsByKey(
    String slug,
    List<ContentItem> upserts,
    List<String> removedKeys,
  ) async {}

  @override
  Future<void> deleteBook(String slug) async {}

  @override
  Future<DownloadedBookMeta?> getBookMeta(String slug) async => null;

  @override
  Future<String> getCatalogEtag() async => '';

  @override
  Future<int> getStorageLimitBytes() async => defaultContentStorageLimitBytes;

  @override
  Future<Map<String, DownloadedBookMeta>> listDownloaded() async {
    return {
      'test-book': DownloadedBookMeta(
        book: ContentBook(
          id: 'b1',
          slug: 'test-book',
          title: 'Test Book',
          kind: 'teks',
          level: 'intermediate',
          visibility: 'private',
          version: 1,
          itemCount: _items.length,
          payloadBytes: 512,
          updatedAt: DateTime.utc(2026, 12, 19),
        ),
        downloadedItems: _items.length,
        lastPosition: _items.length,
        isComplete: true,
        storedBytes: 512,
        downloadedAt: DateTime.utc(2026, 12, 19),
      ),
    };
  }

  @override
  Future<List<ContentItem>> loadItems(String slug) async => _items;

  @override
  Future<void> saveBookMeta(DownloadedBookMeta meta) async {}

  @override
  Future<void> saveCatalogEtag(String etag) async {}

  @override
  Future<CachedCatalogSnapshot> getCachedCatalog() async =>
      const CachedCatalogSnapshot(etag: '', books: []);

  @override
  Future<void> saveCachedCatalog(String etag, List<ContentBook> books) async {}

  @override
  Future<void> setStorageLimitBytes(int bytes) async {}

  @override
  Future<ContentStorageUsage> computeStorageUsage() async =>
      const ContentStorageUsage(
        usedBytes: 512,
        limitBytes: defaultContentStorageLimitBytes,
        downloadedBookCount: 1,
      );
}

class _StubContentRemoteClient implements ContentRemoteClient {
  @override
  Future<ContentItemsPage> fetchBookItems({
    required String accessToken,
    required String slug,
    int after = 0,
    int limit = defaultContentPageLimit,
    int sinceVersion = 0,
    String ifNoneMatch = '',
  }) async {
    return ContentItemsPage(
      bookSlug: slug,
      bookVersion: 1,
      items: const [],
      nextAfter: 0,
      hasMore: false,
    );
  }

  @override
  Future<RemoteCatalogResult> fetchBooks({
    required String accessToken,
    String ifNoneMatch = '',
  }) async {
    return const RemoteCatalogResult(books: [], etag: '', notModified: false);
  }
}

class _FakeAuthController extends AuthController {
  _FakeAuthController({required this.token});

  final String token;

  @override
  AuthSessionState build() {
    return AuthSessionState(
      isSignedIn: token.isNotEmpty,
      isOfflineMode: token.isEmpty,
      email: 'test@ieum.id',
      accessToken: token,
      refreshToken: '',
      isLoading: false,
    );
  }
}

class _FakeTranslateApiClient extends HttpIeumApiClient {
  int streamCalls = 0;
  String? lastMode;

  @override
  Stream<String> streamTutor({
    required String accessToken,
    required String prompt,
    required String languageCode,
    List<Map<String, String>> history = const [],
    TutorSandboxDto? sandbox,
    String? mode,
    TutorBookContextDto? bookContext,
    void Function(List<TutorBookCitation> citations, String status)?
        onCitations,
  }) async* {
    streamCalls++;
    lastMode = mode;
    yield 'Buku catatan ';
    yield 'keuangan rumah tangga.';
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('BookContentOrganizer', () {
    test(
        'sorts by learning category, chapter, and position and cleans markdown',
        () {
      const items = [
        ContentItem(
          id: 'r1',
          chapter: 'Bab 2',
          position: 1,
          type: 'teks_bacaan',
          version: 1,
          payload: {'body': '**1** 안녕하세요.\n• 반갑습니다.'},
        ),
        ContentItem(
          id: 'v1',
          chapter: 'Bab 1',
          position: 2,
          type: 'kartu_kosakata',
          version: 1,
          payload: {'korean': '가계부', 'meaning': 'ledger'},
        ),
        ContentItem(
          id: 'g1',
          chapter: 'Bab 1',
          position: 1,
          type: 'soal_tata_bahasa',
          version: 1,
          payload: {
            'pattern': '잖아요',
            'explanation': 'Penjelasan • contoh kalimat',
          },
        ),
      ];

      final sorted = BookContentOrganizer.sortForLearning(items);
      expect(sorted.map((e) => e.id).toList(), ['v1', 'g1', 'r1']);

      final structuredReading =
          BookContentOrganizer.structureExplanation(sorted[2]);
      expect(structuredReading.paragraphs, ['1 안녕하세요.']);
      expect(structuredReading.examples, ['반갑습니다.']);
    });
  });

  group('ContentBookStudyScreen voice-over lifecycle', () {
    testWidgets('stops voice-over when screen is disposed', (tester) async {
      final spyVoice = _SpyVoiceOverService();
      const items = [
        ContentItem(
          id: 'r1',
          chapter: 'Bab 1',
          position: 1,
          type: 'teks_bacaan',
          version: 1,
          payload: {'body': '긴 한국어 읽기 지문입니다.'},
        ),
      ];
      final repo = ContentRepository(
        localStore: _StubContentLocalStore(items),
        remoteClient: _StubContentRemoteClient(),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            voiceOverProvider.overrideWithValue(spyVoice),
            contentRepositoryProvider.overrideWithValue(repo),
          ],
          child: MaterialApp(
            theme: IeumTheme.light(),
            home: const ContentBookStudyScreen(slug: 'test-book'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.volume_up_rounded));
      await tester.pump();
      expect(spyVoice.speakCalls, 1);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      expect(spyVoice.stopCalls, greaterThanOrEqualTo(1));
    });
  });

  group('BookTranslatorService', () {
    test('streams realtime translation with translate mode and caches result',
        () async {
      final fakeApi = _FakeTranslateApiClient();
      final container = ProviderContainer(
        overrides: [
          authProvider.overrideWith(() => _FakeAuthController(token: 'jwt-1')),
          ieumApiClientProvider.overrideWithValue(fakeApi),
        ],
      );
      addTearDown(container.dispose);

      final svc = container.read(bookTranslatorProvider);
      final chunks = await svc
          .streamTranslation(
            cacheKey: 'book:1:id',
            sourceText: '가계부',
            targetLanguage: PreferredLanguage.id,
          )
          .toList();

      expect(fakeApi.lastMode, 'translate');
      expect(fakeApi.streamCalls, 1);
      expect(chunks.last, 'Buku catatan keuangan rumah tangga.');

      final cachedChunks = await svc
          .streamTranslation(
            cacheKey: 'book:1:id',
            sourceText: '가계부',
            targetLanguage: PreferredLanguage.id,
          )
          .toList();
      expect(fakeApi.streamCalls, 1);
      expect(cachedChunks, ['Buku catatan keuangan rumah tangga.']);
    });

    test('throws ApiException when offline', () async {
      final container = ProviderContainer(
        overrides: [
          authProvider.overrideWith(() => _FakeAuthController(token: '')),
        ],
      );
      addTearDown(container.dispose);

      final svc = container.read(bookTranslatorProvider);
      expect(
        () => svc
            .streamTranslation(
              cacheKey: 'book:1:id',
              sourceText: '가계부',
              targetLanguage: PreferredLanguage.id,
            )
            .toList(),
        throwsA(isA<ApiException>()),
      );
    });
  });

  group('TopikContentAdapter KIIP grammar & SrsController book sync', () {
    test('builds grammar MCQs from pattern+explanation items and shuffles', () {
      const items = [
        ContentItem(
          id: 'g1',
          chapter: 'ch1',
          position: 1,
          type: 'soal_tata_bahasa',
          version: 1,
          payload: {'pattern': '잖아요', 'explanation': '• 집이 가깝잖아요.'},
        ),
        ContentItem(
          id: 'g2',
          chapter: 'ch1',
          position: 2,
          type: 'soal_tata_bahasa',
          version: 1,
          payload: {'pattern': '(이)야말로', 'explanation': '• 사랑이야말로 중요하다.'},
        ),
        ContentItem(
          id: 'g3',
          chapter: 'ch1',
          position: 3,
          type: 'soal_tata_bahasa',
          version: 1,
          payload: {'pattern': '-는 편이다', 'explanation': '• 키가 큰 편이다.'},
        ),
        ContentItem(
          id: 'g4',
          chapter: 'ch1',
          position: 4,
          type: 'soal_tata_bahasa',
          version: 1,
          payload: {'pattern': '-기 마련이다', 'explanation': '• 노력하면 성공하기 마련이다.'},
        ),
      ];

      final report = TopikContentAdapter.adaptBookItems(
        bookSlug: 'kiip-1',
        items: items,
        random: Random(7),
      );

      expect(report.questions.length, 4);
      for (final q in report.questions) {
        expect(q.section, TopikSection.reading);
        expect(q.options.length, 4);
        expect(q.hasAnswerKey, isTrue);
      }
    });

    test('syncs downloaded vocab into SrsController while keeping progress',
        () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final ctrl = container.read(srsProvider.notifier);
      const bookItems = [
        ContentItem(
          id: '1',
          chapter: 'ch1',
          position: 1,
          type: 'kartu_kosakata',
          version: 1,
          payload: {'korean': '가계부', 'meaning': 'household ledger'},
        ),
        ContentItem(
          id: '2',
          chapter: 'ch1',
          position: 2,
          type: 'kartu_kosakata',
          version: 1,
          payload: {'korean': '가격', 'meaning': 'price'},
        ),
      ];

      ctrl.syncDownloadedBookVocab([
        (bookSlug: 'vocab_1500', bookTitle: '1500 Vocab', items: bookItems),
      ]);
      expect(container.read(srsProvider).cards.length, 2);
      expect(container.read(srsProvider).activeSourceLabel, '1500 Vocab');

      ctrl.reviewCard('vocab_1500:1', 5, now: DateTime.utc(2026, 12, 19));
      final repsAfterReview =
          container.read(srsProvider).cards.first.state.repetitions;
      expect(repsAfterReview, 1);

      ctrl.syncDownloadedBookVocab([
        (bookSlug: 'vocab_1500', bookTitle: '1500 Vocab', items: bookItems),
      ]);
      expect(
        container.read(srsProvider).cards.first.state.repetitions,
        1,
      );
    });
  });
}
