import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ieum_app/features/auth/auth_controller.dart';
import 'package:ieum_app/features/content/content_local_store.dart';
import 'package:ieum_app/features/content/content_models.dart';
import 'package:ieum_app/features/content/content_repository.dart';

const int bytesPerMegabyte = 1024 * 1024;
const int minimumStorageLimitMegabytes = 1;

class ContentLibraryState {
  const ContentLibraryState({
    required this.catalog,
    required this.downloaded,
    required this.activeDownloads,
    required this.storageUsage,
    required this.isLoading,
    required this.isOffline,
    this.errorKind,
    this.errorMessage,
  });

  final List<ContentBook> catalog;
  final Map<String, DownloadedBookMeta> downloaded;
  final Map<String, BookDownloadProgress> activeDownloads;
  final ContentStorageUsage storageUsage;
  final bool isLoading;
  final bool isOffline;
  final ContentErrorKind? errorKind;
  final String? errorMessage;

  bool isDownloadedComplete(String slug) {
    return downloaded[slug]?.isComplete ?? false;
  }

  bool hasUpdateAvailable(ContentBook book) {
    final meta = downloaded[book.slug];
    return meta != null && meta.isComplete && book.version > meta.book.version;
  }

  ContentLibraryState copyWith({
    List<ContentBook>? catalog,
    Map<String, DownloadedBookMeta>? downloaded,
    Map<String, BookDownloadProgress>? activeDownloads,
    ContentStorageUsage? storageUsage,
    bool? isLoading,
    bool? isOffline,
    ContentErrorKind? errorKind,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ContentLibraryState(
      catalog: catalog ?? this.catalog,
      downloaded: downloaded ?? this.downloaded,
      activeDownloads: activeDownloads ?? this.activeDownloads,
      storageUsage: storageUsage ?? this.storageUsage,
      isLoading: isLoading ?? this.isLoading,
      isOffline: isOffline ?? this.isOffline,
      errorKind: clearError ? null : (errorKind ?? this.errorKind),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class ContentController extends Notifier<ContentLibraryState> {
  bool _disposed = false;
  final Set<String> _pausedSlugs = <String>{};

  @override
  ContentLibraryState build() {
    _disposed = false;
    _pausedSlugs.clear();
    ref.onDispose(() {
      _disposed = true;
    });
    Future<void>(_hydrateLocalAndCatalog);
    return const ContentLibraryState(
      catalog: [],
      downloaded: {},
      activeDownloads: {},
      storageUsage: ContentStorageUsage(
        usedBytes: 0,
        limitBytes: defaultContentStorageLimitBytes,
        downloadedBookCount: 0,
      ),
      isLoading: true,
      isOffline: false,
    );
  }

  Future<void> _hydrateLocalAndCatalog() async {
    await refreshCatalog();
  }

  Future<void> refreshCatalog() async {
    if (_disposed) {
      return;
    }
    state = state.copyWith(isLoading: true, clearError: true);
    final accessToken = ref.read(authProvider).accessToken;
    final repository = ref.read(contentRepositoryProvider);
    final result = await repository.loadCatalog(accessToken: accessToken);
    final usage = await repository.storageUsage();
    if (_disposed) {
      return;
    }
    state = state.copyWith(
      catalog: result.catalog,
      downloaded: result.downloaded,
      storageUsage: usage,
      isLoading: false,
      isOffline: result.isOffline,
      errorKind: result.errorKind,
      errorMessage: result.errorMessage,
      clearError: result.errorKind == null,
    );
  }

  Future<bool> downloadBook(ContentBook book) async {
    if (_disposed) {
      return false;
    }
    _pausedSlugs.remove(book.slug);
    state = state.copyWith(clearError: true);
    final accessToken = ref.read(authProvider).accessToken;
    final repository = ref.read(contentRepositoryProvider);
    try {
      final meta = await repository.downloadOrUpdateBook(
        book: book,
        accessToken: accessToken,
        onProgress: (progress) => _updateDownloadProgress(book.slug, progress),
        isPaused: () => _disposed || _pausedSlugs.contains(book.slug),
      );
      if (_disposed) {
        return false;
      }
      final updatedDownloaded = Map<String, DownloadedBookMeta>.from(
        state.downloaded,
      )..[book.slug] = meta;
      final updatedActive = Map<String, BookDownloadProgress>.from(
        state.activeDownloads,
      );
      if (meta.isComplete) {
        updatedActive.remove(book.slug);
      }
      final usage = await repository.storageUsage();
      if (_disposed) {
        return false;
      }
      state = state.copyWith(
        downloaded: updatedDownloaded,
        activeDownloads: updatedActive,
        storageUsage: usage,
        clearError: true,
      );
      return meta.isComplete;
    } on ContentException catch (e) {
      if (_disposed) {
        return false;
      }
      final updatedActive = Map<String, BookDownloadProgress>.from(
        state.activeDownloads,
      )..remove(book.slug);
      final usage = await repository.storageUsage();
      if (_disposed) {
        return false;
      }
      state = state.copyWith(
        activeDownloads: updatedActive,
        storageUsage: usage,
        isOffline: e.kind == ContentErrorKind.offline ? true : state.isOffline,
        errorKind: e.kind,
        errorMessage: e.message,
      );
      return false;
    }
  }

  void pauseDownload(String slug) {
    _pausedSlugs.add(slug);
    final current = state.activeDownloads[slug];
    if (current == null || _disposed) {
      return;
    }
    final updated = Map<String, BookDownloadProgress>.from(
      state.activeDownloads,
    )..[slug] = BookDownloadProgress(
        slug: current.slug,
        downloadedItems: current.downloadedItems,
        totalItems: current.totalItems,
        isDownloading: false,
        isPaused: true,
      );
    state = state.copyWith(activeDownloads: updated);
  }

  Future<void> deleteBook(String slug) async {
    _pausedSlugs.add(slug);
    final repository = ref.read(contentRepositoryProvider);
    await repository.deleteBook(slug);
    if (_disposed) {
      return;
    }
    final updatedDownloaded = Map<String, DownloadedBookMeta>.from(
      state.downloaded,
    )..remove(slug);
    final updatedActive = Map<String, BookDownloadProgress>.from(
      state.activeDownloads,
    )..remove(slug);
    final usage = await repository.storageUsage();
    if (_disposed) {
      return;
    }
    state = state.copyWith(
      downloaded: updatedDownloaded,
      activeDownloads: updatedActive,
      storageUsage: usage,
      clearError: true,
    );
  }

  Future<void> setStorageLimitMb(int megabytes) async {
    final safeMb = megabytes < minimumStorageLimitMegabytes
        ? minimumStorageLimitMegabytes
        : megabytes;
    final repository = ref.read(contentRepositoryProvider);
    await repository.setStorageLimitBytes(safeMb * bytesPerMegabyte);
    final usage = await repository.storageUsage();
    if (_disposed) {
      return;
    }
    state = state.copyWith(storageUsage: usage);
  }

  Future<List<ContentItem>> loadOfflineItems(String slug) {
    return ref.read(contentRepositoryProvider).loadOfflineItems(slug);
  }

  void _updateDownloadProgress(String slug, BookDownloadProgress progress) {
    if (_disposed) {
      return;
    }
    final updated = Map<String, BookDownloadProgress>.from(
      state.activeDownloads,
    );
    if (!progress.isDownloading && !progress.isPaused) {
      updated.remove(slug);
    } else {
      updated[slug] = progress;
    }
    state = state.copyWith(activeDownloads: updated);
  }
}

final contentControllerProvider =
    NotifierProvider<ContentController, ContentLibraryState>(
  ContentController.new,
);
