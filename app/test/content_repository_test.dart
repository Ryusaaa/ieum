import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/features/content/content_controller.dart';
import 'package:ieum_app/features/content/content_local_store.dart';
import 'package:ieum_app/features/content/content_models.dart';
import 'package:ieum_app/features/content/content_remote_client.dart';
import 'package:ieum_app/features/content/content_repository.dart';

class _ItemsCall {
  const _ItemsCall({
    required this.slug,
    required this.after,
    required this.limit,
    required this.sinceVersion,
  });

  final String slug;
  final int after;
  final int limit;
  final int sinceVersion;
}

class _FakeContentRemoteClient implements ContentRemoteClient {
  List<ContentBook> books = const [];
  String catalogEtag = '"cat-v1"';
  bool isOffline = false;
  ContentErrorKind? forcedBooksError;
  ContentErrorKind? forcedItemsError;
  final Map<String, List<ContentItem>> itemsBySlug = {};
  final List<String> receivedIfNoneMatch = [];
  final List<_ItemsCall> itemsCalls = [];
  int pageSize = 2;

  @override
  Future<RemoteCatalogResult> fetchBooks({
    required String accessToken,
    String ifNoneMatch = '',
  }) async {
    receivedIfNoneMatch.add(ifNoneMatch);
    if (isOffline) {
      throw const ContentException(
        ContentErrorKind.offline,
        'Server unreachable',
      );
    }
    if (forcedBooksError != null) {
      throw ContentException(forcedBooksError!, 'Forced catalog error');
    }
    if (ifNoneMatch.isNotEmpty && ifNoneMatch == catalogEtag) {
      return RemoteCatalogResult(
        books: const [],
        etag: catalogEtag,
        notModified: true,
      );
    }
    return RemoteCatalogResult(
      books: books,
      etag: catalogEtag,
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
    itemsCalls.add(
      _ItemsCall(
        slug: slug,
        after: after,
        limit: limit,
        sinceVersion: sinceVersion,
      ),
    );
    if (isOffline) {
      throw const ContentException(
        ContentErrorKind.offline,
        'Server unreachable',
      );
    }
    if (forcedItemsError != null) {
      throw ContentException(forcedItemsError!, 'Forced items error');
    }
    final all = List<ContentItem>.from(itemsBySlug[slug] ?? const [])
      ..sort((a, b) => a.position.compareTo(b.position));
    final filtered = all
        .where((item) => item.position > after && item.version > sinceVersion)
        .toList(growable: false);
    final effectiveLimit = pageSize < limit ? pageSize : limit;
    final slice = filtered.take(effectiveLimit).toList(growable: false);
    final hasMore = filtered.length > slice.length;
    final nextAfter = slice.isEmpty ? after : slice.last.position;
    final bookVersion = books
        .where((b) => b.slug == slug)
        .map((b) => b.version)
        .fold<int>(1, (prev, curr) => curr);
    return ContentItemsPage(
      bookSlug: slug,
      bookVersion: bookVersion,
      items: slice,
      nextAfter: nextAfter,
      hasMore: hasMore,
      etag: '"$slug-v$bookVersion"',
    );
  }
}

ContentBook _sampleBook({
  String slug = 'topik_vocab_1',
  int version = 1,
  int itemCount = 4,
  int payloadBytes = 4096,
  String visibility = 'public',
}) {
  return ContentBook(
    id: 'book-$slug',
    slug: slug,
    title: 'TOPIK Vocab $slug',
    kind: 'kosakata',
    level: 'intermediate',
    visibility: visibility,
    version: version,
    itemCount: itemCount,
    payloadBytes: payloadBytes,
    updatedAt: DateTime.utc(2026, 1, 1),
  );
}

List<ContentItem> _sampleItems({int count = 4, int version = 1}) {
  return List<ContentItem>.generate(
    count,
    (index) {
      final pos = index + 1;
      return ContentItem(
        id: 'item-$pos',
        chapter: 'Bab 1',
        position: pos,
        type: 'kartu_kosakata',
        payload: {
          'korean': '단어$pos',
          'meaning': 'Arti $pos v$version',
        },
        version: version,
      );
    },
    growable: false,
  );
}

void main() {
  test('pubspec.yaml assets guard excludes reference books, pdf, and md', () {
    final pubspecFile = File('pubspec.yaml');
    expect(pubspecFile.existsSync(), isTrue);
    final lines = pubspecFile.readAsLinesSync();
    final assetsLines = <String>[];
    var inAssets = false;
    for (final line in lines) {
      if (line.trim() == 'assets:') {
        inAssets = true;
        continue;
      }
      if (inAssets) {
        if (line.isNotEmpty && !line.startsWith('    ')) {
          break;
        }
        assetsLines.add(line.toLowerCase());
      }
    }
    expect(assetsLines, isNotEmpty);
    for (final entry in assetsLines) {
      expect(entry.contains('components-book-reference'), isFalse);
      expect(entry.contains('.pdf'), isFalse);
      expect(entry.contains('.md'), isFalse);
    }
  });

  test('NDJSON store round-trip, resume, slug guard, and delete', () async {
    final tempDir = Directory.systemTemp.createTempSync('ieum_store_test_');
    addTearDown(() {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    final store = FileContentLocalStore(
      rootDirectoryProvider: () async => tempDir,
    );
    final book = _sampleBook(slug: 'topik_vocab_1', itemCount: 4);
    final items = _sampleItems(count: 4);

    await expectLater(
      () => store.loadItems('../escape'),
      throwsArgumentError,
    );

    await store.appendItems(book.slug, items.sublist(0, 2));
    await store.saveBookMeta(
      DownloadedBookMeta(
        book: book,
        downloadedItems: 2,
        lastPosition: 2,
        isComplete: false,
        storedBytes: 0,
        downloadedAt: DateTime.utc(2026, 1, 1),
      ),
    );

    final partialMeta = await store.getBookMeta(book.slug);
    expect(partialMeta, isNotNull);
    expect(partialMeta!.isComplete, isFalse);
    expect(partialMeta.lastPosition, 2);

    await store.appendItems(book.slug, items.sublist(2, 4));
    await store.saveBookMeta(
      partialMeta.copyWith(
        downloadedItems: 4,
        lastPosition: 4,
        isComplete: true,
        storedBytes: 0,
      ),
    );

    final loaded = await store.loadItems(book.slug);
    expect(loaded.length, 4);
    expect(loaded.map((e) => e.position).toList(), [1, 2, 3, 4]);
    expect(loaded.first.koreanText, '단어1');

    final usage = await store.computeStorageUsage();
    expect(usage.usedBytes, greaterThan(0));
    expect(usage.downloadedBookCount, 1);

    await store.deleteBook(book.slug);
    final afterDelete = await store.computeStorageUsage();
    expect(afterDelete.usedBytes, 0);
    expect(afterDelete.downloadedBookCount, 0);
    expect(await store.loadItems(book.slug), isEmpty);
  });

  test('online download then offline mode keeps downloaded book readable',
      () async {
    final tempDir = Directory.systemTemp.createTempSync('ieum_offline_test_');
    addTearDown(() {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    final store = FileContentLocalStore(
      rootDirectoryProvider: () async => tempDir,
    );
    final remote = _FakeContentRemoteClient();
    final book = _sampleBook(slug: 'topik_grammar_1', itemCount: 4);
    remote.books = [book];
    remote.itemsBySlug[book.slug] = _sampleItems(count: 4);

    final repository = ContentRepository(
      localStore: store,
      remoteClient: remote,
    );

    final onlineCatalog = await repository.loadCatalog(accessToken: 'tok');
    expect(onlineCatalog.isOffline, isFalse);
    expect(onlineCatalog.catalog.length, 1);

    var pauseOnce = true;
    final pausedMeta = await repository.downloadOrUpdateBook(
      book: book,
      accessToken: 'tok',
      onProgress: (progress) {
        if (progress.downloadedItems >= 2) {
          pauseOnce = true;
        }
      },
      isPaused: () {
        if (pauseOnce && remote.itemsCalls.isNotEmpty) {
          return true;
        }
        return false;
      },
    );
    expect(pausedMeta.isComplete, isFalse);
    expect(pausedMeta.lastPosition, 2);

    final completedMeta = await repository.downloadOrUpdateBook(
      book: book,
      accessToken: 'tok',
      onProgress: (_) {},
      isPaused: () => false,
    );
    expect(completedMeta.isComplete, isTrue);
    expect(completedMeta.downloadedItems, 4);
    expect(remote.itemsCalls.last.after, 2);

    remote.isOffline = true;
    final offlineCatalog = await repository.loadCatalog(accessToken: 'tok');
    expect(offlineCatalog.isOffline, isTrue);
    expect(offlineCatalog.errorKind, ContentErrorKind.offline);
    expect(offlineCatalog.downloaded.containsKey(book.slug), isTrue);
    expect(offlineCatalog.catalog.map((b) => b.slug), contains(book.slug));

    final offlineItems = await repository.loadOfflineItems(book.slug);
    expect(offlineItems.length, 4);
    expect(offlineItems.last.koreanText, '단어4');
  });

  test(
      'differential update since_version, 304 ETag, 403 forbidden, and quota limit',
      () async {
    final tempDir = Directory.systemTemp.createTempSync('ieum_diff_test_');
    addTearDown(() {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    final store = FileContentLocalStore(
      rootDirectoryProvider: () async => tempDir,
    );
    final remote = _FakeContentRemoteClient();
    final bookV1 = _sampleBook(
      slug: 'topik_vocab_v',
      version: 1,
      itemCount: 3,
      payloadBytes: 2048,
    );
    remote.books = [bookV1];
    remote.itemsBySlug[bookV1.slug] = _sampleItems(count: 3, version: 1);

    final repository = ContentRepository(
      localStore: store,
      remoteClient: remote,
    );

    final firstLoad = await repository.loadCatalog(accessToken: 'tok');
    expect(firstLoad.catalog.length, 1);
    final secondLoad = await repository.loadCatalog(accessToken: 'tok');
    expect(secondLoad.isOffline, isFalse);
    expect(secondLoad.catalog.length, 1);
    expect(remote.receivedIfNoneMatch.last, remote.catalogEtag);

    final v1Meta = await repository.downloadOrUpdateBook(
      book: bookV1,
      accessToken: 'tok',
      onProgress: (_) {},
      isPaused: () => false,
    );
    expect(v1Meta.book.version, 1);

    final bookV2 = _sampleBook(
      slug: 'topik_vocab_v',
      version: 2,
      itemCount: 3,
      payloadBytes: 2048,
    );
    remote.books = [bookV2];
    remote.itemsBySlug[bookV2.slug] = [
      _sampleItems(count: 3, version: 1)[0],
      const ContentItem(
        id: 'item-2',
        chapter: 'Bab 1',
        position: 2,
        type: 'kartu_kosakata',
        payload: {'korean': '단어2_수정', 'meaning': 'Arti 2 v2'},
        version: 2,
      ),
      _sampleItems(count: 3, version: 1)[2],
    ];
    remote.itemsCalls.clear();

    final v2Meta = await repository.downloadOrUpdateBook(
      book: bookV2,
      accessToken: 'tok',
      onProgress: (_) {},
      isPaused: () => false,
    );
    expect(v2Meta.book.version, 2);
    expect(v2Meta.isComplete, isTrue);
    expect(remote.itemsCalls.single.sinceVersion, 1);

    final mergedItems = await repository.loadOfflineItems(bookV2.slug);
    expect(mergedItems.length, 3);
    expect(mergedItems[1].koreanText, '단어2_수정');
    expect(mergedItems[1].secondaryText, 'Arti 2 v2');

    remote.forcedItemsError = ContentErrorKind.forbidden;
    final privateBook = _sampleBook(
      slug: 'private_book',
      visibility: 'private',
      payloadBytes: 1024,
    );
    await expectLater(
      () => repository.downloadOrUpdateBook(
        book: privateBook,
        accessToken: 'tok',
        onProgress: (_) {},
        isPaused: () => false,
      ),
      throwsA(
        isA<ContentException>().having(
          (e) => e.kind,
          'kind',
          ContentErrorKind.forbidden,
        ),
      ),
    );

    remote.forcedItemsError = null;
    await repository.setStorageLimitBytes(3000);
    final hugeBook = _sampleBook(
      slug: 'huge_book',
      payloadBytes: 10000,
    );
    await expectLater(
      () => repository.downloadOrUpdateBook(
        book: hugeBook,
        accessToken: 'tok',
        onProgress: (_) {},
        isPaused: () => false,
      ),
      throwsA(
        isA<ContentException>().having(
          (e) => e.kind,
          'kind',
          ContentErrorKind.storageLimitExceeded,
        ),
      ),
    );
  });

  test('ContentController manages catalog, download, limit, and delete',
      () async {
    final tempDir = Directory.systemTemp.createTempSync('ieum_ctrl_test_');
    addTearDown(() {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    final store = FileContentLocalStore(
      rootDirectoryProvider: () async => tempDir,
    );
    final remote = _FakeContentRemoteClient();
    final book = _sampleBook(slug: 'ctrl_book', itemCount: 2);
    remote.books = [book];
    remote.itemsBySlug[book.slug] = _sampleItems(count: 2);

    final container = ProviderContainer(
      overrides: [
        contentLocalStoreProvider.overrideWithValue(store),
        contentRemoteClientProvider.overrideWithValue(remote),
      ],
    );
    addTearDown(container.dispose);

    final notifier = container.read(contentControllerProvider.notifier);
    await notifier.refreshCatalog();
    final downloaded = await notifier.downloadBook(book);
    expect(downloaded, isTrue);

    final stateAfterDownload = container.read(contentControllerProvider);
    expect(stateAfterDownload.isDownloadedComplete(book.slug), isTrue);
    expect(stateAfterDownload.storageUsage.downloadedBookCount, 1);

    await notifier.setStorageLimitMb(25);
    expect(
      container.read(contentControllerProvider).storageUsage.limitBytes,
      25 * bytesPerMegabyte,
    );

    final items = await notifier.loadOfflineItems(book.slug);
    expect(items.length, 2);

    await notifier.deleteBook(book.slug);
    expect(
      container.read(contentControllerProvider).isDownloadedComplete(book.slug),
      isFalse,
    );
  });
}
