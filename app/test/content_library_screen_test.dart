import 'dart:ui' show Locale;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/features/auth/auth_controller.dart';
import 'package:ieum_app/features/content/content_library_screen.dart';
import 'package:ieum_app/features/content/content_local_store.dart';
import 'package:ieum_app/features/content/content_models.dart';
import 'package:ieum_app/features/content/content_remote_client.dart';
import 'package:ieum_app/features/content/content_repository.dart';
import 'package:ieum_app/theme/ieum_theme.dart';

class _FakeAuthController extends AuthController {
  _FakeAuthController(this._token);

  final String _token;

  @override
  AuthSessionState build() {
    return AuthSessionState(
      isSignedIn: _token.isNotEmpty,
      isOfflineMode: _token.isEmpty,
      email: 'owner@ieum.id',
      accessToken: _token,
      refreshToken: '',
      isLoading: false,
    );
  }
}

class _InMemoryContentLocalStore implements ContentLocalStore {
  final Map<String, DownloadedBookMeta> _meta = {};
  final Map<String, List<ContentItem>> _items = {};
  int _limitBytes = defaultContentStorageLimitBytes;
  String _catalogEtag = '';
  List<ContentBook> _cachedBooks = const [];

  @override
  Future<Map<String, DownloadedBookMeta>> listDownloaded() async {
    return Map<String, DownloadedBookMeta>.from(_meta);
  }

  @override
  Future<DownloadedBookMeta?> getBookMeta(String slug) async {
    return _meta[slug];
  }

  @override
  Future<void> saveBookMeta(DownloadedBookMeta meta) async {
    final stored =
        meta.storedBytes > 0 ? meta.storedBytes : meta.book.payloadBytes;
    _meta[meta.book.slug] = meta.copyWith(storedBytes: stored);
  }

  @override
  Future<void> appendItems(String slug, List<ContentItem> items) async {
    final existing = List<ContentItem>.from(_items[slug] ?? const []);
    final byPos = <int, ContentItem>{
      for (final item in existing) item.position: item,
      for (final item in items) item.position: item,
    };
    final merged = byPos.values.toList()
      ..sort((a, b) => a.position.compareTo(b.position));
    _items[slug] = merged;
  }

  @override
  Future<void> replaceItems(String slug, List<ContentItem> items) async {
    _items[slug] = List<ContentItem>.from(items)
      ..sort((a, b) => a.position.compareTo(b.position));
  }

  @override
  Future<void> mergeItemsByKey(
    String slug,
    List<ContentItem> upserts,
    List<String> removedKeys,
  ) async {
    final existing = List<ContentItem>.from(_items[slug] ?? const []);
    final byKey = <String, ContentItem>{
      for (final item in existing) item.effectiveKey: item,
    };
    for (final key in removedKeys) {
      byKey.remove(key);
    }
    for (final item in upserts) {
      byKey[item.effectiveKey] = item;
    }
    final merged = byKey.values.toList()
      ..sort((a, b) => a.position.compareTo(b.position));
    _items[slug] = merged;
  }

  @override
  Future<List<ContentItem>> loadItems(String slug) async {
    return List<ContentItem>.from(_items[slug] ?? const []);
  }

  @override
  Future<void> deleteBook(String slug) async {
    _meta.remove(slug);
    _items.remove(slug);
  }

  @override
  Future<int> getStorageLimitBytes() async => _limitBytes;

  @override
  Future<void> setStorageLimitBytes(int limitBytes) async {
    _limitBytes = limitBytes;
  }

  @override
  Future<ContentStorageUsage> computeStorageUsage() async {
    var used = 0;
    for (final entry in _meta.values) {
      used += entry.storedBytes;
    }
    return ContentStorageUsage(
      usedBytes: used,
      limitBytes: _limitBytes,
      downloadedBookCount: _meta.length,
    );
  }

  @override
  Future<String> getCatalogEtag() async => _catalogEtag;

  @override
  Future<CachedCatalogSnapshot> getCachedCatalog() async =>
      CachedCatalogSnapshot(etag: _catalogEtag, books: _cachedBooks);

  @override
  Future<void> saveCachedCatalog(String etag, List<ContentBook> books) async {
    _catalogEtag = etag;
    _cachedBooks = List<ContentBook>.from(books);
  }

  @override
  Future<void> saveCatalogEtag(String etag) async {
    _catalogEtag = etag;
  }
}

class _FakeContentRemoteClient implements ContentRemoteClient {
  _FakeContentRemoteClient({
    this.books = const [],
    this.itemsBySlug = const {},
    this.catalogError,
  });

  final List<ContentBook> books;
  final Map<String, List<ContentItem>> itemsBySlug;
  final ContentException? catalogError;

  @override
  Future<RemoteCatalogResult> fetchBooks({
    required String accessToken,
    String ifNoneMatch = '',
  }) async {
    if (catalogError != null) {
      throw catalogError!;
    }
    return RemoteCatalogResult(
      books: books,
      etag: 'etag-v1',
      notModified: false,
    );
  }

  @override
  Future<ContentItemsPage> fetchBookItems({
    required String accessToken,
    required String slug,
    int after = 0,
    int limit = defaultContentPageLimit,
    int sinceVersion = 0,
    String ifNoneMatch = '',
  }) async {
    final all = itemsBySlug[slug] ?? const [];
    final slice =
        all.where((item) => item.position > after).take(limit).toList();
    final nextAfter = slice.isEmpty ? after : slice.last.position;
    return ContentItemsPage(
      bookSlug: slug,
      bookVersion: 1,
      items: slice,
      nextAfter: nextAfter,
      hasMore: false,
      etag: 'items-etag-v1',
    );
  }
}

ContentBook _sampleBook() {
  return ContentBook(
    id: 'book-1',
    slug: 'kosa_kata_topik_1',
    title: 'Kosakata Inti TOPIK I',
    kind: 'kosakata',
    level: 'TOPIK I',
    visibility: 'private',
    version: 1,
    itemCount: 2,
    payloadBytes: 87859,
    updatedAt: DateTime.utc(2026, 1, 1),
  );
}

List<ContentItem> _sampleItems() {
  return const [
    ContentItem(
      id: 'item-1',
      chapter: 'Bab 1',
      position: 1,
      type: 'kartu_kosakata',
      payload: {'korean': '안녕하세요', 'meaning': 'Halo'},
      version: 1,
    ),
    ContentItem(
      id: 'item-2',
      chapter: 'Bab 1',
      position: 2,
      type: 'kartu_kosakata',
      payload: {'korean': '감사합니다', 'meaning': 'Terima kasih'},
      version: 1,
    ),
  ];
}

Widget _buildTestApp({
  required ContentLocalStore localStore,
  required ContentRemoteClient remoteClient,
  String accessToken = 'test-token',
}) {
  final repository = ContentRepository(
    localStore: localStore,
    remoteClient: remoteClient,
  );
  return ProviderScope(
    overrides: [
      authProvider.overrideWith(() => _FakeAuthController(accessToken)),
      contentRepositoryProvider.overrideWithValue(repository),
    ],
    child: TickerMode(
      enabled: false,
      child: MaterialApp(
        theme: IeumTheme.light(),
        home: const ContentLibraryScreen(),
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    TestWidgetsFlutterBinding.instance.platformDispatcher.localeTestValue =
        const Locale('id', 'ID');
  });
  tearDown(() {
    TestWidgetsFlutterBinding.instance.platformDispatcher
        .clearLocaleTestValue();
  });
  testWidgets(
      'displays download size before downloading, downloads via popup, and deletes via popup',
      (WidgetTester tester) async {
    final store = _InMemoryContentLocalStore();
    final book = _sampleBook();
    final remote = _FakeContentRemoteClient(
      books: [book],
      itemsBySlug: {book.slug: _sampleItems()},
    );

    await tester.pumpWidget(
      _buildTestApp(localStore: store, remoteClient: remote),
    );
    await tester.pumpAndSettle();

    expect(find.text('Kosakata Inti TOPIK I'), findsOneWidget);
    expect(find.text('85.8 KB'), findsOneWidget);
    expect(find.text('Unduh'), findsOneWidget);

    await tester.tap(find.text('Unduh'));
    await tester.pumpAndSettle();

    expect(find.text('Konfirmasi Unduh Buku'), findsOneWidget);
    expect(find.text('85.8 KB'), findsWidgets);

    await tester.tap(find.text('Unduh').last);
    await tester.pumpAndSettle();

    expect(find.text('Unduhan Selesai!'), findsOneWidget);
    await tester.tap(find.text('Tutup'));
    await tester.pumpAndSettle();

    expect(find.text('Tersedia Offline'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_outline_rounded), findsOneWidget);
    expect(find.text('Buka'), findsOneWidget);
    expect(find.text('Hapus'), findsOneWidget);

    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();

    expect(find.text('Hapus Buku Offline?'), findsOneWidget);
    await tester.tap(find.text('Hapus').last);
    await tester.pumpAndSettle();

    expect(find.text('Tersedia Offline'), findsNothing);
    expect(find.text('Unduh'), findsOneWidget);
  });

  testWidgets('renders 403 forbidden banner with lock icon',
      (WidgetTester tester) async {
    final store = _InMemoryContentLocalStore();
    final remote = _FakeContentRemoteClient(
      catalogError: const ContentException(
        ContentErrorKind.forbidden,
        'Forbidden',
      ),
    );

    await tester.pumpWidget(
      _buildTestApp(localStore: store, remoteClient: remote),
    );
    await tester.pumpAndSettle();

    expect(find.text('Akses Buku Privat Dibatasi (403)'), findsOneWidget);
    expect(find.byIcon(Icons.lock_outline_rounded), findsOneWidget);
  });

  testWidgets('renders offline banner and explains offline download block',
      (WidgetTester tester) async {
    final store = _InMemoryContentLocalStore();
    final remote = _FakeContentRemoteClient(
      catalogError: const ContentException(
        ContentErrorKind.offline,
        'Network unavailable',
      ),
    );

    await tester.pumpWidget(
      _buildTestApp(localStore: store, remoteClient: remote),
    );
    await tester.pumpAndSettle();

    expect(find.text('Mode Offline Aktif'), findsOneWidget);
    expect(find.byIcon(Icons.cloud_off_rounded), findsWidgets);
  });
}
