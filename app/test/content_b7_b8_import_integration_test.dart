import 'dart:ui' show Locale;
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ieum_app/core/network/auth_refresh_interceptor.dart';
import 'package:ieum_app/theme/ieum_theme.dart';
import 'package:ieum_app/features/auth/auth_controller.dart';
import 'package:ieum_app/features/content/content_import_client.dart';
import 'package:ieum_app/features/content/content_import_controller.dart';
import 'package:ieum_app/features/content/content_import_models.dart';
import 'package:ieum_app/features/content/content_library_screen.dart';
import 'package:ieum_app/features/content/content_local_store.dart';
import 'package:ieum_app/features/content/content_models.dart';
import 'package:ieum_app/features/content/content_remote_client.dart';
import 'package:ieum_app/features/content/content_repository.dart';
import 'package:ieum_app/features/practice/grammar_screen.dart';
import 'package:ieum_app/features/practice/topik_content_adapter.dart';
import 'package:ieum_app/state/srs_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAuthController extends AuthController {
  @override
  AuthSessionState build() => const AuthSessionState(
        isSignedIn: true,
        isOfflineMode: false,
        email: 'user@ieum.id',
        accessToken: 'token-123',
        refreshToken: 'refresh-123',
        isLoading: false,
      );
}

class _MemoryContentStore implements ContentLocalStore {
  final Map<String, DownloadedBookMeta> metas = {};
  final Map<String, List<ContentItem>> itemsBySlug = {};
  CachedCatalogSnapshot cached =
      const CachedCatalogSnapshot(etag: '', books: []);

  @override
  Future<void> appendItems(String slug, List<ContentItem> items) async {
    itemsBySlug[slug] = [...(itemsBySlug[slug] ?? const []), ...items];
  }

  @override
  Future<ContentStorageUsage> computeStorageUsage() async =>
      ContentStorageUsage(
        usedBytes: 0,
        limitBytes: defaultContentStorageLimitBytes,
        downloadedBookCount: metas.length,
      );

  @override
  Future<void> deleteBook(String slug) async {
    metas.remove(slug);
    itemsBySlug.remove(slug);
  }

  @override
  Future<DownloadedBookMeta?> getBookMeta(String slug) async => metas[slug];

  @override
  Future<CachedCatalogSnapshot> getCachedCatalog() async => cached;

  @override
  Future<String> getCatalogEtag() async => cached.etag;

  @override
  Future<int> getStorageLimitBytes() async => defaultContentStorageLimitBytes;

  @override
  Future<Map<String, DownloadedBookMeta>> listDownloaded() async => metas;

  @override
  Future<List<ContentItem>> loadItems(String slug) async =>
      itemsBySlug[slug] ?? const [];

  @override
  Future<void> mergeItemsByKey(
    String slug,
    List<ContentItem> upserts,
    List<String> removedKeys,
  ) async {}

  @override
  Future<void> replaceItems(String slug, List<ContentItem> items) async {
    itemsBySlug[slug] = List<ContentItem>.from(items);
  }

  @override
  Future<void> saveBookMeta(DownloadedBookMeta meta) async {
    metas[meta.book.slug] = meta;
  }

  @override
  Future<void> saveCatalogEtag(String etag) async {
    cached = CachedCatalogSnapshot(etag: etag, books: cached.books);
  }

  @override
  Future<void> saveCachedCatalog(String etag, List<ContentBook> books) async {
    cached = CachedCatalogSnapshot(etag: etag, books: books);
  }

  @override
  Future<void> setStorageLimitBytes(int limitBytes) async {}
}

class _StubContentRemoteClient implements ContentRemoteClient {
  int fetchBooksCalls = 0;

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
    fetchBooksCalls++;
    return const RemoteCatalogResult(
      books: [],
      etag: '"v1"',
      notModified: false,
    );
  }
}

class _StubImportClient implements ContentImportClient {
  List<ImportJob> jobs = const [];
  ContentBook publishedBook = ContentBook(
    id: 'b-1',
    slug: 'u_12345678_notes',
    title: 'Catatan Saya',
    kind: 'kosakata',
    level: 'topik1',
    visibility: 'private',
    version: 1,
    itemCount: 2,
    payloadBytes: 512,
    updatedAt: DateTime.utc(2026, 12, 1),
  );

  @override
  Future<void> cancelImport({
    required String accessToken,
    required String jobId,
  }) async {}

  @override
  Future<ImportJob> getImport({
    required String accessToken,
    required String jobId,
  }) async =>
      jobs.firstWhere((j) => j.jobId == jobId);

  @override
  Future<List<ImportJob>> listImports({required String accessToken}) async =>
      jobs;

  @override
  Future<ImportReviewPage> listReviewItems({
    required String accessToken,
    required String jobId,
    int after = 0,
    int limit = defaultContentPageLimit,
  }) async =>
      ImportReviewPage(
        jobId: jobId,
        items: const [],
        nextAfter: 0,
        hasMore: false,
      );

  @override
  Future<ImportJobCounts> patchReviewItem({
    required String accessToken,
    required String jobId,
    required String itemKey,
    String action = '',
    Map<String, dynamic>? payload,
  }) async =>
      const ImportJobCounts(ok: 2, needsReview: 0, total: 2);

  @override
  Future<ContentBook> publishImport({
    required String accessToken,
    required String jobId,
  }) async =>
      publishedBook;

  @override
  Future<ImportJob> uploadImport({
    required String accessToken,
    required ImportUploadRequest request,
  }) async =>
      jobs.first;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    TestWidgetsFlutterBinding.instance.platformDispatcher
        .clearLocaleTestValue();
  });

  setUp(() {
    TestWidgetsFlutterBinding.instance.platformDispatcher.localeTestValue =
        const Locale('id', 'ID');
    SharedPreferences.setMockInitialValues({});
  });

  test('nextImportPollDelay backs off from 2s to 10s', () {
    expect(nextImportPollDelay(0), const Duration(seconds: 2));
    expect(nextImportPollDelay(1), const Duration(seconds: 4));
    expect(nextImportPollDelay(2), const Duration(seconds: 6));
    expect(nextImportPollDelay(3), const Duration(seconds: 8));
    expect(nextImportPollDelay(4), const Duration(seconds: 10));
    expect(nextImportPollDelay(10), const Duration(seconds: 10));
  });

  test('HttpContentImportClient retries 401 and parses review and publish',
      () async {
    var uploadAttempts = 0;
    final mockHttp = MockClient((request) async {
      if (request.url.path == '/v1/content/imports' &&
          request.method == 'POST') {
        uploadAttempts++;
        if (uploadAttempts == 1) {
          return http.Response('{"error":"expired"}', 401);
        }
        expect(request.headers['Authorization'], 'Bearer fresh-token');
        return http.Response(
          jsonEncode({
            'job_id': 'job-1',
            'book_slug': 'u_12345678_notes',
            'status': 'queued',
            'stage_progress': 0,
          }),
          202,
        );
      }
      if (request.url.path == '/v1/content/imports/job-1/review') {
        return http.Response.bytes(
          utf8.encode(
            jsonEncode({
              'job_id': 'job-1',
              'items': [
                {
                  'id': 'item-1',
                  'item_key': 'k1',
                  'chapter': 'Bab 1',
                  'position': 1,
                  'type': 'kartu_kosakata',
                  'payload': {'korean': '사과', 'meaning': 'apel'},
                  'version': 1,
                }
              ],
              'next_after': 1,
              'has_more': false,
            }),
          ),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
      if (request.url.path == '/v1/content/imports/job-1/items/k1' &&
          request.method == 'PATCH') {
        return http.Response(
          jsonEncode({
            'job_id': 'job-1',
            'counts': {'ok': 1, 'needs_review': 0, 'total': 1},
          }),
          200,
        );
      }
      if (request.url.path == '/v1/content/imports/job-1/publish' &&
          request.method == 'POST') {
        return http.Response(
          jsonEncode({
            'job_id': 'job-1',
            'status': 'published',
            'book': {
              'id': 'book-1',
              'slug': 'u_12345678_notes',
              'title': 'Catatan Saya',
              'kind': 'kosakata',
              'level': 'topik1',
              'visibility': 'private',
              'version': 1,
              'item_count': 1,
              'payload_bytes': 256,
              'updated_at': '2026-12-01T00:00:00Z',
            },
          }),
          200,
        );
      }
      return http.Response('{}', 404);
    });

    var currentToken = 'stale-token';
    final refresher = SingleFlightTokenRefresher(
      readCurrentAccessToken: () => currentToken,
      performRefresh: () async {
        currentToken = 'fresh-token';
        return const TokenRefreshOutcome(
          status: TokenRefreshStatus.refreshed,
          accessToken: 'fresh-token',
        );
      },
    );

    final client = HttpContentImportClient(
      baseUrl: 'https://api.example.test',
      httpClient: mockHttp,
      tokenRefresher: refresher,
    );

    final job = await client.uploadImport(
      accessToken: 'stale-token',
      request: ImportUploadRequest(
        title: 'Catatan Saya',
        kind: 'kosakata',
        level: 'topik1',
        rightsBasis: 'personal_use',
        filename: 'notes.md',
        bytes: Uint8List.fromList(utf8.encode('사과 - apel')),
      ),
    );
    expect(uploadAttempts, 2);
    expect(job.jobId, 'job-1');

    final reviewPage = await client.listReviewItems(
      accessToken: 'fresh-token',
      jobId: 'job-1',
    );
    expect(reviewPage.items.length, 1);

    final counts = await client.patchReviewItem(
      accessToken: 'fresh-token',
      jobId: 'job-1',
      itemKey: 'k1',
      payload: {'korean': '사과', 'meaning': 'apel'},
    );
    expect(counts.ok, 1);

    final book = await client.publishImport(
      accessToken: 'fresh-token',
      jobId: 'job-1',
    );
    expect(book.slug, 'u_12345678_notes');
    expect(book.visibility, 'private');
  });

  test('ContentImportController.publishJob refreshes catalog', () async {
    final importClient = _StubImportClient()
      ..jobs = [
        const ImportJob(
          jobId: 'job-1',
          ownerId: 'user-1',
          bookSlug: 'u_12345678_notes',
          sourceChecksum: 'abc',
          title: 'Catatan Saya',
          kind: 'kosakata',
          level: 'topik1',
          rightsBasis: 'personal_use',
          status: 'awaiting_review',
          stageProgress: 100,
          counts: ImportJobCounts(ok: 2, needsReview: 0, total: 2),
        ),
      ];
    final remoteClient = _StubContentRemoteClient();
    final container = ProviderContainer(
      overrides: [
        authProvider.overrideWith(_FakeAuthController.new),
        contentImportClientProvider.overrideWithValue(importClient),
        contentLocalStoreProvider.overrideWithValue(_MemoryContentStore()),
        contentRemoteClientProvider.overrideWithValue(remoteClient),
      ],
    );
    addTearDown(container.dispose);

    await container
        .read(contentImportControllerProvider.notifier)
        .refreshJobs();
    final beforeCalls = remoteClient.fetchBooksCalls;
    final book = await container
        .read(contentImportControllerProvider.notifier)
        .publishJob('job-1');

    expect(book?.slug, 'u_12345678_notes');
    expect(remoteClient.fetchBooksCalls, greaterThan(beforeCalls));
  });

  test('SrsController binds SM-2 state to item_key and archives removed items',
      () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final controller = container.read(srsProvider.notifier);

    const itemA1 = ContentItem(
      id: 'uuid-v1-a',
      itemKey: 'key-apple',
      chapter: 'Bab 1',
      position: 1,
      type: 'kartu_kosakata',
      payload: {'korean': '사과', 'meaning': 'apple', 'meaning_id': 'apel'},
      version: 1,
    );
    const itemB1 = ContentItem(
      id: 'uuid-v1-b',
      itemKey: 'key-school',
      chapter: 'Bab 1',
      position: 2,
      type: 'kartu_kosakata',
      payload: {'korean': '학교', 'meaning': 'school', 'meaning_id': 'sekolah'},
      version: 1,
    );

    controller.syncDownloadedBookVocab([
      (
        bookSlug: 'book-1',
        bookTitle: 'Book 1',
        items: const [itemA1, itemB1],
      ),
    ]);

    controller.reviewCard('book-1:key-apple', 4,
        now: DateTime.utc(2026, 12, 2));
    final reviewed = container
        .read(srsProvider)
        .cards
        .firstWhere((c) => c.id == 'book-1:key-apple');
    expect(reviewed.state.repetitions, 1);

    const itemA2NewIdMovedPos = ContentItem(
      id: 'uuid-v2-a-new',
      itemKey: 'key-apple',
      chapter: 'Bab 2',
      position: 5,
      type: 'kartu_kosakata',
      payload: {'korean': '사과', 'meaning': 'apple', 'meaning_id': 'apel'},
      version: 2,
    );

    controller.syncDownloadedBookVocab([
      (
        bookSlug: 'book-1',
        bookTitle: 'Book 1',
        items: const [itemA2NewIdMovedPos],
      ),
    ]);

    final afterReimport = container.read(srsProvider);
    expect(afterReimport.cards.length, 1);
    expect(afterReimport.cards.first.id, 'book-1:key-apple');
    expect(afterReimport.cards.first.state.repetitions, 1);
    expect(
        afterReimport.archivedCards.containsKey('book-1:key-school'), isTrue);

    controller.syncDownloadedBookVocab([
      (
        bookSlug: 'book-1',
        bookTitle: 'Book 1',
        items: const [itemA2NewIdMovedPos, itemB1],
      ),
    ]);

    final afterRestore = container.read(srsProvider);
    expect(afterRestore.cards.length, 2);
    expect(
        afterRestore.archivedCards.containsKey('book-1:key-school'), isFalse);
  });

  test(
      'TopikContentAdapter keys by item_key, adapts keyed reading, and skips review items',
      () {
    final report = TopikContentAdapter.adaptBookItems(
      bookSlug: 'book-topik',
      items: const [
        ContentItem(
          id: 'id-1',
          itemKey: 'k-mcq',
          chapter: 'Bab 1',
          position: 1,
          type: 'soal_pilihan',
          payload: {
            'prompt': '다음 중 과일은 무엇입니까?',
            'choices': ['사과', '책상', '의자', '창문'],
            'answer_index': 0,
          },
          version: 1,
        ),
        ContentItem(
          id: 'id-2',
          itemKey: 'k-reading-ok',
          chapter: 'Bab 1',
          position: 2,
          type: 'teks_bacaan',
          payload: {
            'title': '아침 식사',
            'body': '저는 매일 아침에 사과와 우유를 먹습니다. 건강에 아주 좋습니다.',
            'question': '이 사람은 아침에 무엇을 먹습니까?',
            'choices': ['사과와 우유', '김치와 밥', '빵과 커피', '라면'],
            'answer_index': 0,
          },
          version: 1,
        ),
        ContentItem(
          id: 'id-3',
          itemKey: 'k-reading-unkeyed',
          chapter: 'Bab 1',
          position: 3,
          type: 'teks_bacaan',
          payload: {
            'title': '메모',
            'body': '오늘 날씨가 아주 좋습니다.',
          },
          version: 1,
        ),
        ContentItem(
          id: 'id-4',
          itemKey: 'k-needs-review',
          chapter: 'Bab 1',
          position: 4,
          type: 'soal_pilihan',
          payload: {
            'prompt': '검토 필요',
            'choices': ['하나', '둘'],
            'answer_index': 0,
            'review_reason': 'ocr_needs_review',
          },
          version: 1,
        ),
      ],
    );

    expect(report.questions.length, 2);
    expect(report.questions[0].id, 'book-topik_k-mcq');
    expect(report.questions[1].id, 'book-topik_reading_k-reading-ok');
    expect(report.skippedCount, 2);
  });

  testWidgets(
      'GrammarStudioScreen renders downloaded grammar items grouped by chapter',
      (tester) async {
    final store = _MemoryContentStore();
    final book = ContentBook(
      id: 'b-grammar',
      slug: 'grammar-book',
      title: 'Buku Tata Bahasa',
      kind: 'tata_bahasa',
      level: 'basic',
      visibility: 'private',
      version: 1,
      itemCount: 1,
      payloadBytes: 200,
      updatedAt: DateTime.utc(2026, 12, 1),
    );
    store.metas[book.slug] = DownloadedBookMeta(
      book: book,
      downloadedItems: 1,
      lastPosition: 1,
      isComplete: true,
      storedBytes: 200,
      downloadedAt: DateTime.utc(2026, 12, 1),
    );
    store.itemsBySlug[book.slug] = const [
      ContentItem(
        id: 'g-1',
        itemKey: 'g-key-1',
        chapter: 'Bab 3',
        position: 1,
        type: 'soal_tata_bahasa',
        payload: {
          'pattern': '-고 싶다',
          'explanation': 'Menyatakan keinginan melakukan sesuatu.',
          'examples': ['한국에 가고 싶어요.'],
        },
        version: 1,
      ),
    ];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authProvider.overrideWith(_FakeAuthController.new),
          contentLocalStoreProvider.overrideWithValue(store),
          contentRemoteClientProvider
              .overrideWithValue(_StubContentRemoteClient()),
        ],
        child: MaterialApp(
          theme: IeumTheme.light(),
          home: const GrammarStudioScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();
    await tester.tap(find.text('Buku Tata Bahasa'));
    await tester.pumpAndSettle();

    expect(find.text('Buku Tata Bahasa • Bab 3'), findsOneWidget);
    expect(find.text('-고 싶다'), findsOneWidget);
  });

  testWidgets('ContentLibraryScreen renders Impor Buku and active job card',
      (tester) async {
    final importClient = _StubImportClient()
      ..jobs = [
        const ImportJob(
          jobId: 'job-99',
          ownerId: 'user-1',
          bookSlug: 'u_12345678_notes',
          sourceChecksum: 'deadbeef',
          title: 'Catatan Korea Saya',
          kind: 'kosakata',
          level: 'topik1',
          rightsBasis: 'personal_use',
          status: 'awaiting_review',
          stageProgress: 100,
          counts: ImportJobCounts(ok: 3, needsReview: 1, total: 4),
        ),
      ];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authProvider.overrideWith(_FakeAuthController.new),
          contentLocalStoreProvider.overrideWithValue(_MemoryContentStore()),
          contentRemoteClientProvider
              .overrideWithValue(_StubContentRemoteClient()),
          contentImportClientProvider.overrideWithValue(importClient),
        ],
        child: MaterialApp(
          theme: IeumTheme.light(),
          home: const ContentLibraryScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Impor Buku'), findsOneWidget);
    expect(find.text('Catatan Korea Saya'), findsOneWidget);
    expect(find.text('Tinjau'), findsOneWidget);
    expect(find.text('Terbitkan'), findsOneWidget);
  });
}
