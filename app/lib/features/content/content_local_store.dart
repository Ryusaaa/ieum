import 'dart:convert';
import 'dart:io';

import 'package:ieum_app/features/content/content_models.dart';
import 'package:path_provider/path_provider.dart';

const int defaultContentStorageLimitBytes = 50 * 1024 * 1024;
const String contentStoreFolderName = 'ieum_content_store';
const String contentBooksFolderName = 'books';
const String bookManifestFileName = 'manifest.json';
const String bookItemsFileName = 'items.ndjson';
const String bookIndexFileName = 'index.json';
const String storageConfigFileName = 'storage_config.json';
const String catalogCacheFileName = 'catalog_cache.json';

class CachedCatalogSnapshot {
  const CachedCatalogSnapshot({
    required this.etag,
    required this.books,
  });

  final String etag;
  final List<ContentBook> books;

  bool get isValid => books.isNotEmpty;
}

final RegExp _validSlugPattern = RegExp(r'^[a-z0-9_]+$');

abstract interface class ContentLocalStore {
  Future<Map<String, DownloadedBookMeta>> listDownloaded();
  Future<DownloadedBookMeta?> getBookMeta(String slug);
  Future<void> saveBookMeta(DownloadedBookMeta meta);
  Future<void> appendItems(String slug, List<ContentItem> items);
  Future<void> replaceItems(String slug, List<ContentItem> items);
  Future<void> mergeItemsByKey(
    String slug,
    List<ContentItem> upserts,
    List<String> removedKeys,
  );
  Future<List<ContentItem>> loadItems(String slug);
  Future<void> deleteBook(String slug);
  Future<int> getStorageLimitBytes();
  Future<void> setStorageLimitBytes(int limitBytes);
  Future<ContentStorageUsage> computeStorageUsage();
  Future<String> getCatalogEtag();
  Future<void> saveCatalogEtag(String etag);
  Future<CachedCatalogSnapshot> getCachedCatalog();
  Future<void> saveCachedCatalog(String etag, List<ContentBook> books);
}

class FileContentLocalStore implements ContentLocalStore {
  FileContentLocalStore({
    Future<Directory> Function()? rootDirectoryProvider,
  }) : _rootDirectoryProvider = rootDirectoryProvider;

  final Future<Directory> Function()? _rootDirectoryProvider;

  @override
  Future<Map<String, DownloadedBookMeta>> listDownloaded() async {
    final booksDir = await _booksDir(createIfMissing: false);
    if (!await booksDir.exists()) {
      return const {};
    }
    final result = <String, DownloadedBookMeta>{};
    await for (final entity in booksDir.list()) {
      if (entity is! Directory) {
        continue;
      }
      final manifestFile = _childFile(entity, bookManifestFileName);
      if (!await manifestFile.exists()) {
        continue;
      }
      final raw = await manifestFile.readAsString();
      if (raw.trim().isEmpty) {
        continue;
      }
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        final meta = DownloadedBookMeta.fromJson(decoded);
        if (meta.book.slug.isNotEmpty) {
          result[meta.book.slug] = meta;
        }
      }
    }
    return result;
  }

  @override
  Future<DownloadedBookMeta?> getBookMeta(String slug) async {
    _validateSlug(slug);
    final dir = await _bookDir(slug, createIfMissing: false);
    final manifestFile = _childFile(dir, bookManifestFileName);
    if (!await manifestFile.exists()) {
      return null;
    }
    final raw = await manifestFile.readAsString();
    if (raw.trim().isEmpty) {
      return null;
    }
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      return null;
    }
    return DownloadedBookMeta.fromJson(decoded);
  }

  @override
  Future<void> saveBookMeta(DownloadedBookMeta meta) async {
    _validateSlug(meta.book.slug);
    final dir = await _bookDir(meta.book.slug, createIfMissing: true);
    final manifestFile = _childFile(dir, bookManifestFileName);
    final encoded = jsonEncode(meta.toJson());
    await _writeStringAtomic(manifestFile, encoded);
    if (meta.storedBytes <= 0) {
      final actualBytes = await _directorySizeBytes(dir);
      final updated = meta.copyWith(storedBytes: actualBytes);
      await _writeStringAtomic(manifestFile, jsonEncode(updated.toJson()));
    }
  }

  @override
  Future<void> appendItems(String slug, List<ContentItem> items) async {
    _validateSlug(slug);
    if (items.isEmpty) {
      return;
    }
    final dir = await _bookDir(slug, createIfMissing: true);
    final itemsFile = _childFile(dir, bookItemsFileName);
    if (!await itemsFile.exists()) {
      await replaceItems(slug, items);
      return;
    }
    final existing = await loadItems(slug);
    final maxExistingPosition = existing.isEmpty ? -1 : existing.last.position;
    final incomingSorted = List<ContentItem>.from(items)
      ..sort((a, b) => a.position.compareTo(b.position));
    final isPureAppend = _isStrictlyIncreasingAfter(
      incomingSorted,
      maxExistingPosition,
    );
    if (isPureAppend) {
      final buffer = StringBuffer();
      for (final item in incomingSorted) {
        buffer.writeln(jsonEncode(item.toJson()));
      }
      await itemsFile.writeAsString(
        buffer.toString(),
        mode: FileMode.append,
        flush: true,
      );
      await _writeIndex(dir, [...existing, ...incomingSorted]);
      return;
    }
    final mergedByPosition = <int, ContentItem>{
      for (final item in existing) item.position: item,
      for (final item in items) item.position: item,
    };
    final merged = mergedByPosition.values.toList()
      ..sort((a, b) => a.position.compareTo(b.position));
    await _writeItemsAndIndexAtomic(dir, merged);
  }

  @override
  Future<void> replaceItems(String slug, List<ContentItem> items) async {
    _validateSlug(slug);
    final dir = await _bookDir(slug, createIfMissing: true);
    final deduped = <String, ContentItem>{
      for (final item in items) item.effectiveKey: item,
    };
    final sorted = deduped.values.toList()
      ..sort((a, b) => a.position.compareTo(b.position));
    await _writeItemsAndIndexAtomic(dir, sorted);
  }

  @override
  Future<void> mergeItemsByKey(
    String slug,
    List<ContentItem> upserts,
    List<String> removedKeys,
  ) async {
    _validateSlug(slug);
    final dir = await _bookDir(slug, createIfMissing: true);
    final existing = await loadItems(slug);
    final mergedByKey = <String, ContentItem>{
      for (final item in existing) item.effectiveKey: item,
    };
    for (final key in removedKeys) {
      mergedByKey.remove(key);
    }
    for (final item in upserts) {
      mergedByKey[item.effectiveKey] = item;
    }
    final sorted = mergedByKey.values.toList()
      ..sort((a, b) => a.position.compareTo(b.position));
    await _writeItemsAndIndexAtomic(dir, sorted);
  }

  @override
  Future<List<ContentItem>> loadItems(String slug) async {
    _validateSlug(slug);
    final dir = await _bookDir(slug, createIfMissing: false);
    final itemsFile = _childFile(dir, bookItemsFileName);
    if (!await itemsFile.exists()) {
      return const [];
    }
    final lines = await itemsFile.readAsLines();
    final parsed = <ContentItem>[];
    for (final line in lines) {
      final trimmed = line.trim();
      if (trimmed.isEmpty) {
        continue;
      }
      final decoded = jsonDecode(trimmed);
      if (decoded is Map<String, dynamic>) {
        parsed.add(ContentItem.fromJson(decoded));
      }
    }
    parsed.sort((a, b) => a.position.compareTo(b.position));
    return parsed;
  }

  @override
  Future<void> deleteBook(String slug) async {
    _validateSlug(slug);
    final dir = await _bookDir(slug, createIfMissing: false);
    if (await dir.exists()) {
      await dir.delete(recursive: true);
    }
  }

  @override
  Future<int> getStorageLimitBytes() async {
    final config = await _readStorageConfig();
    final stored = (config['limit_bytes'] as num?)?.toInt();
    if (stored == null || stored <= 0) {
      return defaultContentStorageLimitBytes;
    }
    return stored;
  }

  @override
  Future<void> setStorageLimitBytes(int limitBytes) async {
    final config = await _readStorageConfig();
    config['limit_bytes'] =
        limitBytes > 0 ? limitBytes : defaultContentStorageLimitBytes;
    await _writeStorageConfig(config);
  }

  @override
  Future<ContentStorageUsage> computeStorageUsage() async {
    final limitBytes = await getStorageLimitBytes();
    final booksDir = await _booksDir(createIfMissing: false);
    if (!await booksDir.exists()) {
      return ContentStorageUsage(
        usedBytes: 0,
        limitBytes: limitBytes,
        downloadedBookCount: 0,
      );
    }
    var usedBytes = 0;
    var bookCount = 0;
    await for (final entity in booksDir.list()) {
      if (entity is! Directory) {
        continue;
      }
      final dirBytes = await _directorySizeBytes(entity);
      usedBytes += dirBytes;
      final manifestFile = _childFile(entity, bookManifestFileName);
      if (await manifestFile.exists()) {
        bookCount += 1;
      }
    }
    return ContentStorageUsage(
      usedBytes: usedBytes,
      limitBytes: limitBytes,
      downloadedBookCount: bookCount,
    );
  }

  @override
  Future<String> getCatalogEtag() async {
    final config = await _readStorageConfig();
    return config['catalog_etag'] as String? ?? '';
  }

  @override
  Future<void> saveCatalogEtag(String etag) async {
    final config = await _readStorageConfig();
    config['catalog_etag'] = etag;
    await _writeStorageConfig(config);
  }

  @override
  Future<CachedCatalogSnapshot> getCachedCatalog() async {
    final root = await _resolveRootDir();
    final cacheFile = _childFile(root, catalogCacheFileName);
    if (!await cacheFile.exists()) {
      return const CachedCatalogSnapshot(etag: '', books: []);
    }
    try {
      final raw = await cacheFile.readAsString();
      if (raw.trim().isEmpty) {
        return const CachedCatalogSnapshot(etag: '', books: []);
      }
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        return const CachedCatalogSnapshot(etag: '', books: []);
      }
      final etag = decoded['etag'] as String? ?? '';
      final rawBooks = decoded['books'] as List<dynamic>? ?? const [];
      final books = rawBooks
          .whereType<Map>()
          .map((e) => ContentBook.fromJson(Map<String, dynamic>.from(e)))
          .toList(growable: false);
      return CachedCatalogSnapshot(etag: etag, books: books);
    } catch (_) {
      return const CachedCatalogSnapshot(etag: '', books: []);
    }
  }

  @override
  Future<void> saveCachedCatalog(String etag, List<ContentBook> books) async {
    final root = await _resolveRootDir();
    final cacheFile = _childFile(root, catalogCacheFileName);
    final payload = jsonEncode({
      'etag': etag,
      'books': books.map((book) => book.toJson()).toList(growable: false),
    });
    await _writeStringAtomic(cacheFile, payload);
    await saveCatalogEtag(etag);
  }

  void _validateSlug(String slug) {
    if (slug.isEmpty || !_validSlugPattern.hasMatch(slug)) {
      throw ArgumentError.value(slug, 'slug', 'Invalid content book slug');
    }
  }

  bool _isStrictlyIncreasingAfter(List<ContentItem> items, int minExclusive) {
    var cursor = minExclusive;
    for (final item in items) {
      if (item.position <= cursor) {
        return false;
      }
      cursor = item.position;
    }
    return true;
  }

  Future<void> _writeItemsAndIndexAtomic(
    Directory bookDir,
    List<ContentItem> items,
  ) async {
    final buffer = StringBuffer();
    for (final item in items) {
      buffer.writeln(jsonEncode(item.toJson()));
    }
    final itemsFile = _childFile(bookDir, bookItemsFileName);
    await _writeStringAtomic(itemsFile, buffer.toString());
    await _writeIndex(bookDir, items);
  }

  Future<void> _writeIndex(Directory bookDir, List<ContentItem> items) async {
    final entries = items
        .map(
          (item) => {
            'id': item.id,
            'item_key': item.effectiveKey,
            'position': item.position,
            'type': item.type,
            'chapter': item.chapter,
            'version': item.version,
          },
        )
        .toList(growable: false);
    final indexFile = _childFile(bookDir, bookIndexFileName);
    await _writeStringAtomic(indexFile, jsonEncode(entries));
  }

  Future<Map<String, dynamic>> _readStorageConfig() async {
    final root = await _resolveRootDir();
    final configFile = _childFile(root, storageConfigFileName);
    if (!await configFile.exists()) {
      return <String, dynamic>{};
    }
    final raw = await configFile.readAsString();
    if (raw.trim().isEmpty) {
      return <String, dynamic>{};
    }
    final decoded = jsonDecode(raw);
    if (decoded is Map<String, dynamic>) {
      return Map<String, dynamic>.from(decoded);
    }
    return <String, dynamic>{};
  }

  Future<void> _writeStorageConfig(Map<String, dynamic> config) async {
    final root = await _resolveRootDir();
    final configFile = _childFile(root, storageConfigFileName);
    await _writeStringAtomic(configFile, jsonEncode(config));
  }

  Future<Directory> _resolveRootDir() async {
    final provider = _rootDirectoryProvider;
    final dir = provider != null
        ? await provider()
        : Directory(
            '${(await getApplicationDocumentsDirectory()).path}'
            '${Platform.pathSeparator}$contentStoreFolderName',
          );
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<Directory> _booksDir({required bool createIfMissing}) async {
    final root = await _resolveRootDir();
    final dir = Directory(
      '${root.path}${Platform.pathSeparator}$contentBooksFolderName',
    );
    if (createIfMissing && !await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<Directory> _bookDir(
    String slug, {
    required bool createIfMissing,
  }) async {
    final booksDir = await _booksDir(createIfMissing: createIfMissing);
    final dir = Directory('${booksDir.path}${Platform.pathSeparator}$slug');
    if (createIfMissing && !await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  File _childFile(Directory dir, String fileName) {
    return File('${dir.path}${Platform.pathSeparator}$fileName');
  }

  Future<void> _writeStringAtomic(File target, String content) async {
    if (!await target.parent.exists()) {
      await target.parent.create(recursive: true);
    }
    final tempFile = File('${target.path}.tmp');
    await tempFile.writeAsString(content, flush: true);
    await tempFile.rename(target.path);
  }

  Future<int> _directorySizeBytes(Directory dir) async {
    if (!await dir.exists()) {
      return 0;
    }
    var total = 0;
    await for (final entity in dir.list(recursive: true)) {
      if (entity is File) {
        total += await entity.length();
      }
    }
    return total;
  }
}
