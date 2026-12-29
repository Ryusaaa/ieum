import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/features/content/content_local_store.dart';
import 'package:ieum_app/features/content/content_models.dart';
import 'package:ieum_app/features/content/content_remote_client.dart';
import 'package:ieum_app/features/content/content_repository.dart';

class _ScriptedContentRemote implements ContentRemoteClient {
  List<ContentBook> books = const [];
  String catalogEtag = '"cat-v1"';
  bool forceNotModified = false;
  final List<String> receivedIfNoneMatch = [];
  final Map<int, ContentItemsPage> pagesByAfter = {};
  bool failAfterFirstPage = false;

  @override
  Future<RemoteCatalogResult> fetchBooks({
    required String accessToken,
    String ifNoneMatch = '',
  }) async {
    receivedIfNoneMatch.add(ifNoneMatch);
    if (forceNotModified && ifNoneMatch == catalogEtag) {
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
    if (failAfterFirstPage && after > 0) {
      throw const ContentException(
        ContentErrorKind.offline,
        'Interrupted on page 2',
      );
    }
    return pagesByAfter[after] ??
        ContentItemsPage(
          bookSlug: slug,
          bookVersion: 1,
          items: const [],
          nextAfter: after,
          hasMore: false,
        );
  }
}

ContentBook _book({
  String slug = 'sync_book',
  int version = 1,
  int itemCount = 3,
}) {
  return ContentBook(
    id: 'book-$slug',
    slug: slug,
    title: 'Sync Book',
    kind: 'kosakata',
    level: 'basic',
    visibility: 'private',
    ownerId: 'user-1',
    rightsBasis: 'personal_use',
    version: version,
    itemCount: itemCount,
    payloadBytes: 512,
    updatedAt: DateTime.utc(2026, 12, 29),
  );
}

void main() {
  test('B2: persisted catalog + ETag survives restart and 304 Not Modified',
      () async {
    final tempDir = Directory.systemTemp.createTempSync('ieum_b2_restart_');
    addTearDown(() {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    final remote1 = _ScriptedContentRemote()
      ..books = [_book(slug: 'alpha_vocab')]
      ..catalogEtag = '"cat-persist-1"';
    final store1 = FileContentLocalStore(
      rootDirectoryProvider: () async => tempDir,
    );
    final repo1 = ContentRepository(
      localStore: store1,
      remoteClient: remote1,
    );

    final firstLoad = await repo1.loadCatalog(accessToken: 'tok-1');
    expect(firstLoad.isOffline, isFalse);
    expect(firstLoad.catalog.length, 1);
    expect(firstLoad.catalog.single.slug, 'alpha_vocab');

    final remote2 = _ScriptedContentRemote()
      ..catalogEtag = '"cat-persist-1"'
      ..forceNotModified = true;
    final store2 = FileContentLocalStore(
      rootDirectoryProvider: () async => tempDir,
    );
    final repo2 = ContentRepository(
      localStore: store2,
      remoteClient: remote2,
    );

    final afterRestart = await repo2.loadCatalog(accessToken: 'tok-1');
    expect(remote2.receivedIfNoneMatch.single, '"cat-persist-1"');
    expect(afterRestart.isOffline, isFalse);
    expect(afterRestart.catalog.length, 1);
    expect(afterRestart.catalog.single.slug, 'alpha_vocab');
  });

  test('B2: missing or corrupt catalog cache never sends If-None-Match',
      () async {
    final tempDir = Directory.systemTemp.createTempSync('ieum_b2_corrupt_');
    addTearDown(() {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    final store = FileContentLocalStore(
      rootDirectoryProvider: () async => tempDir,
    );
    await store.saveCatalogEtag('"stale-only-etag"');
    final cacheFile = File(
      '${tempDir.path}${Platform.pathSeparator}$catalogCacheFileName',
    );
    await cacheFile.writeAsString('{broken-json');

    final remote = _ScriptedContentRemote()
      ..books = [_book(slug: 'recovered_vocab')];
    final repo = ContentRepository(localStore: store, remoteClient: remote);

    final res = await repo.loadCatalog(accessToken: 'tok-1');
    expect(remote.receivedIfNoneMatch.single, isEmpty);
    expect(res.catalog.single.slug, 'recovered_vocab');
  });

  test(
      'B3: mergeItemsByKey handles middle insert, tombstone removal, and re-import edit',
      () async {
    final tempDir = Directory.systemTemp.createTempSync('ieum_b3_merge_');
    addTearDown(() {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    final store = FileContentLocalStore(
      rootDirectoryProvider: () async => tempDir,
    );
    final remote = _ScriptedContentRemote();
    final repo = ContentRepository(localStore: store, remoteClient: remote);

    final v1Book = _book(version: 1, itemCount: 3);
    remote.pagesByAfter[0] = ContentItemsPage(
      bookSlug: v1Book.slug,
      bookVersion: 1,
      items: const [
        ContentItem(
          id: 'id-1',
          itemKey: 'k1',
          chapter: 'Bab 1',
          position: 1,
          type: 'kartu_kosakata',
          payload: {'korean': '학교', 'meaning': 'school'},
          version: 1,
        ),
        ContentItem(
          id: 'id-2',
          itemKey: 'k2',
          chapter: 'Bab 1',
          position: 2,
          type: 'kartu_kosakata',
          payload: {'korean': '가방', 'meaning': 'bag'},
          version: 1,
        ),
        ContentItem(
          id: 'id-3',
          itemKey: 'k3',
          chapter: 'Bab 1',
          position: 3,
          type: 'kartu_kosakata',
          payload: {'korean': '책', 'meaning': 'book'},
          version: 1,
        ),
      ],
      nextAfter: 3,
      hasMore: false,
    );

    await repo.downloadOrUpdateBook(
      book: v1Book,
      accessToken: 'tok-1',
      onProgress: (_) {},
      isPaused: () => false,
    );

    final v2Book = _book(version: 2, itemCount: 3);
    remote.pagesByAfter[0] = ContentItemsPage(
      bookSlug: v2Book.slug,
      bookVersion: 2,
      items: const [
        ContentItem(
          id: 'id-mid',
          itemKey: 'k_mid',
          chapter: 'Bab 1',
          position: 2,
          type: 'kartu_kosakata',
          payload: {'korean': '연필', 'meaning': 'pencil'},
          version: 2,
        ),
        ContentItem(
          id: 'id-3',
          itemKey: 'k3',
          chapter: 'Bab 1',
          position: 3,
          type: 'kartu_kosakata',
          payload: {'korean': '책', 'meaning': 'textbook'},
          version: 2,
        ),
      ],
      removed: const ['k2'],
      nextAfter: 3,
      hasMore: false,
    );

    final v2Meta = await repo.downloadOrUpdateBook(
      book: v2Book,
      accessToken: 'tok-1',
      onProgress: (_) {},
      isPaused: () => false,
    );
    expect(v2Meta.book.version, 2);
    expect(v2Meta.downloadedItems, 3);

    final merged = await repo.loadOfflineItems(v2Book.slug);
    expect(merged.map((e) => e.itemKey).toList(), ['k1', 'k_mid', 'k3']);
    expect(merged.map((e) => e.position).toList(), [1, 2, 3]);
    expect(merged[2].secondaryText, 'textbook');
  });

  test('B3: diff update keeps old book.version if a later page fails',
      () async {
    final tempDir = Directory.systemTemp.createTempSync('ieum_b3_atomic_');
    addTearDown(() {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    final store = FileContentLocalStore(
      rootDirectoryProvider: () async => tempDir,
    );
    final remote = _ScriptedContentRemote();
    final repo = ContentRepository(localStore: store, remoteClient: remote);

    final v1Book = _book(version: 1, itemCount: 1);
    remote.pagesByAfter[0] = ContentItemsPage(
      bookSlug: v1Book.slug,
      bookVersion: 1,
      items: const [
        ContentItem(
          id: 'id-1',
          itemKey: 'k1',
          chapter: 'Bab 1',
          position: 1,
          type: 'kartu_kosakata',
          payload: {'korean': '학교', 'meaning': 'school'},
          version: 1,
        ),
      ],
      nextAfter: 1,
      hasMore: false,
    );
    await repo.downloadOrUpdateBook(
      book: v1Book,
      accessToken: 'tok-1',
      onProgress: (_) {},
      isPaused: () => false,
    );

    final v2Book = _book(version: 2, itemCount: 2);
    remote.failAfterFirstPage = true;
    remote.pagesByAfter[0] = ContentItemsPage(
      bookSlug: v2Book.slug,
      bookVersion: 2,
      items: const [
        ContentItem(
          id: 'id-2',
          itemKey: 'k2',
          chapter: 'Bab 1',
          position: 2,
          type: 'kartu_kosakata',
          payload: {'korean': '우유', 'meaning': 'milk'},
          version: 2,
        ),
      ],
      nextAfter: 2,
      hasMore: true,
    );

    await expectLater(
      () => repo.downloadOrUpdateBook(
        book: v2Book,
        accessToken: 'tok-1',
        onProgress: (_) {},
        isPaused: () => false,
      ),
      throwsA(isA<ContentException>()),
    );

    final metaAfterFailure = await store.getBookMeta(v1Book.slug);
    expect(metaAfterFailure?.book.version, 1);
    final itemsAfterFailure = await store.loadItems(v1Book.slug);
    expect(itemsAfterFailure.map((e) => e.itemKey).toList(), ['k1']);
  });
}
