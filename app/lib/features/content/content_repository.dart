import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ieum_app/features/auth/auth_controller.dart';
import 'package:ieum_app/features/content/content_local_store.dart';
import 'package:ieum_app/features/content/content_models.dart';
import 'package:ieum_app/features/content/content_remote_client.dart';

class CatalogLoadResult {
  const CatalogLoadResult({
    required this.catalog,
    required this.downloaded,
    required this.isOffline,
    this.errorKind,
    this.errorMessage,
  });

  final List<ContentBook> catalog;
  final Map<String, DownloadedBookMeta> downloaded;
  final bool isOffline;
  final ContentErrorKind? errorKind;
  final String? errorMessage;
}

class ContentRepository {
  ContentRepository({
    required this.localStore,
    required this.remoteClient,
  });

  final ContentLocalStore localStore;
  final ContentRemoteClient remoteClient;
  List<ContentBook> _cachedCatalog = const [];

  Future<CatalogLoadResult> loadCatalog({required String accessToken}) async {
    final downloaded = await localStore.listDownloaded();
    final offlineBooks = _fallbackCatalog(downloaded);
    if (accessToken.isEmpty) {
      return CatalogLoadResult(
        catalog: offlineBooks,
        downloaded: downloaded,
        isOffline: true,
      );
    }
    final cachedEtag = await localStore.getCatalogEtag();
    try {
      final remote = await remoteClient.fetchBooks(
        accessToken: accessToken,
        ifNoneMatch: cachedEtag,
      );
      if (remote.notModified) {
        return CatalogLoadResult(
          catalog: offlineBooks,
          downloaded: downloaded,
          isOffline: false,
        );
      }
      if (remote.etag.isNotEmpty) {
        await localStore.saveCatalogEtag(remote.etag);
      }
      _cachedCatalog = remote.books;
      return CatalogLoadResult(
        catalog: remote.books,
        downloaded: downloaded,
        isOffline: false,
      );
    } on ContentException catch (e) {
      final isOfflineFallback = e.kind == ContentErrorKind.offline ||
          e.kind == ContentErrorKind.serverError;
      return CatalogLoadResult(
        catalog: offlineBooks,
        downloaded: downloaded,
        isOffline: isOfflineFallback,
        errorKind: e.kind,
        errorMessage: e.message,
      );
    }
  }

  Future<DownloadedBookMeta> downloadOrUpdateBook({
    required ContentBook book,
    required String accessToken,
    required void Function(BookDownloadProgress) onProgress,
    required bool Function() isPaused,
  }) async {
    final existing = await localStore.getBookMeta(book.slug);
    await _ensureStorageQuota(book: book, existing: existing);

    final isResume = existing != null &&
        !existing.isComplete &&
        existing.book.version == book.version;
    final isDiffUpdate = existing != null &&
        existing.isComplete &&
        book.version > existing.book.version;

    if (existing != null && !isResume && !isDiffUpdate) {
      await localStore.deleteBook(book.slug);
    }

    var after = isResume ? existing.lastPosition : 0;
    final sinceVersion = isDiffUpdate ? existing.book.version : 0;
    var downloadedCount =
        (isResume || isDiffUpdate) ? existing.downloadedItems : 0;
    var lastPosition = (isResume || isDiffUpdate) ? existing.lastPosition : 0;
    var latestEtag = existing?.catalogEtag ?? '';

    onProgress(
      BookDownloadProgress(
        slug: book.slug,
        downloadedItems: downloadedCount,
        totalItems: book.itemCount,
        isDownloading: true,
      ),
    );

    while (true) {
      if (isPaused()) {
        final pausedMeta = await _saveProgressMeta(
          book: isDiffUpdate ? existing.book : book,
          downloadedItems: downloadedCount,
          lastPosition: lastPosition,
          isComplete: isDiffUpdate,
          catalogEtag: latestEtag,
        );
        onProgress(
          BookDownloadProgress(
            slug: book.slug,
            downloadedItems: downloadedCount,
            totalItems: book.itemCount,
            isDownloading: false,
            isPaused: true,
          ),
        );
        return pausedMeta;
      }

      final page = await remoteClient.fetchBookItems(
        accessToken: accessToken,
        slug: book.slug,
        after: after,
        limit: defaultContentPageLimit,
        sinceVersion: sinceVersion,
      );

      if (page.etag.isNotEmpty) {
        latestEtag = page.etag;
      }

      if (page.items.isNotEmpty) {
        await localStore.appendItems(book.slug, page.items);
        final storedItems = await localStore.loadItems(book.slug);
        downloadedCount = storedItems.length;
        lastPosition = storedItems.last.position;
      }

      final isDone = !page.hasMore || page.nextAfter <= after;
      final savedMeta = await _saveProgressMeta(
        book: isDone ? book : (isDiffUpdate ? existing.book : book),
        downloadedItems: downloadedCount,
        lastPosition: lastPosition,
        isComplete: isDone,
        catalogEtag: latestEtag,
      );

      onProgress(
        BookDownloadProgress(
          slug: book.slug,
          downloadedItems: downloadedCount,
          totalItems: book.itemCount > 0 ? book.itemCount : downloadedCount,
          isDownloading: !isDone,
        ),
      );

      if (isDone) {
        return savedMeta;
      }
      after = page.nextAfter;
    }
  }

  Future<void> deleteBook(String slug) {
    return localStore.deleteBook(slug);
  }

  Future<List<ContentItem>> loadOfflineItems(String slug) {
    return localStore.loadItems(slug);
  }

  Future<ContentStorageUsage> storageUsage() {
    return localStore.computeStorageUsage();
  }

  Future<void> setStorageLimitBytes(int limitBytes) {
    return localStore.setStorageLimitBytes(limitBytes);
  }

  List<ContentBook> _fallbackCatalog(
    Map<String, DownloadedBookMeta> downloaded,
  ) {
    if (_cachedCatalog.isNotEmpty) {
      return _cachedCatalog;
    }
    return downloaded.values.map((meta) => meta.book).toList(growable: false);
  }

  Future<void> _ensureStorageQuota({
    required ContentBook book,
    required DownloadedBookMeta? existing,
  }) async {
    final usage = await localStore.computeStorageUsage();
    final existingBytes = existing?.storedBytes ?? 0;
    final projectedBytes = usage.usedBytes - existingBytes + book.payloadBytes;
    if (projectedBytes > usage.limitBytes) {
      throw const ContentException(
        ContentErrorKind.storageLimitExceeded,
        'Offline storage quota exceeded',
      );
    }
  }

  Future<DownloadedBookMeta> _saveProgressMeta({
    required ContentBook book,
    required int downloadedItems,
    required int lastPosition,
    required bool isComplete,
    required String catalogEtag,
  }) async {
    final meta = DownloadedBookMeta(
      book: book,
      downloadedItems: downloadedItems,
      lastPosition: lastPosition,
      isComplete: isComplete,
      storedBytes: 0,
      downloadedAt: DateTime.now().toUtc(),
      catalogEtag: catalogEtag,
    );
    await localStore.saveBookMeta(meta);
    return await localStore.getBookMeta(book.slug) ?? meta;
  }
}

final contentLocalStoreProvider = Provider<ContentLocalStore>(
  (_) => FileContentLocalStore(),
);

final contentRemoteClientProvider = Provider<ContentRemoteClient>(
  (ref) => HttpContentRemoteClient(
    tokenRefresher: ref.read(authTokenRefresherProvider),
  ),
);

final contentRepositoryProvider = Provider<ContentRepository>(
  (ref) => ContentRepository(
    localStore: ref.watch(contentLocalStoreProvider),
    remoteClient: ref.watch(contentRemoteClientProvider),
  ),
);
