enum ContentErrorKind {
  unauthorized,
  forbidden,
  rateLimited,
  notFound,
  offline,
  storageLimitExceeded,
  serverError,
}

class ContentException implements Exception {
  const ContentException(this.kind, this.message);

  final ContentErrorKind kind;
  final String message;

  @override
  String toString() => 'ContentException($kind, $message)';
}

class ContentBook {
  const ContentBook({
    required this.id,
    required this.slug,
    required this.title,
    required this.kind,
    required this.level,
    required this.visibility,
    required this.version,
    required this.itemCount,
    required this.payloadBytes,
    required this.updatedAt,
  });

  final String id;
  final String slug;
  final String title;
  final String kind;
  final String level;
  final String visibility;
  final int version;
  final int itemCount;
  final int payloadBytes;
  final DateTime updatedAt;

  bool get isPrivate => visibility == 'private';

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'slug': slug,
      'title': title,
      'kind': kind,
      'level': level,
      'visibility': visibility,
      'version': version,
      'item_count': itemCount,
      'payload_bytes': payloadBytes,
      'updated_at': updatedAt.toUtc().toIso8601String(),
    };
  }

  factory ContentBook.fromJson(Map<String, dynamic> json) {
    return ContentBook(
      id: json['id'] as String? ?? '',
      slug: json['slug'] as String? ?? '',
      title: json['title'] as String? ?? '',
      kind: json['kind'] as String? ?? 'kosakata',
      level: json['level'] as String? ?? 'intermediate',
      visibility: json['visibility'] as String? ?? 'private',
      version: (json['version'] as num?)?.toInt() ?? 1,
      itemCount: (json['item_count'] as num?)?.toInt() ?? 0,
      payloadBytes: (json['payload_bytes'] as num?)?.toInt() ?? 0,
      updatedAt: DateTime.tryParse(json['updated_at'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    );
  }
}

class ContentItem {
  const ContentItem({
    required this.id,
    required this.chapter,
    required this.position,
    required this.type,
    required this.payload,
    required this.version,
  });

  final String id;
  final String chapter;
  final int position;
  final String type;
  final Map<String, dynamic> payload;
  final int version;

  String get koreanText =>
      payload['korean'] as String? ??
      payload['pattern'] as String? ??
      payload['title'] as String? ??
      payload['prompt'] as String? ??
      '';

  String get secondaryText =>
      payload['meaning'] as String? ??
      payload['explanation'] as String? ??
      payload['body'] as String? ??
      '';

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'chapter': chapter,
      'position': position,
      'type': type,
      'payload': payload,
      'version': version,
    };
  }

  factory ContentItem.fromJson(Map<String, dynamic> json) {
    final rawPayload = json['payload'];
    final mapPayload = rawPayload is Map<String, dynamic>
        ? rawPayload
        : rawPayload is Map
            ? Map<String, dynamic>.from(rawPayload)
            : <String, dynamic>{};
    return ContentItem(
      id: json['id'] as String? ?? '',
      chapter: json['chapter'] as String? ?? '',
      position: (json['position'] as num?)?.toInt() ?? 0,
      type: json['type'] as String? ?? 'kartu_kosakata',
      payload: mapPayload,
      version: (json['version'] as num?)?.toInt() ?? 1,
    );
  }
}

class ContentItemsPage {
  const ContentItemsPage({
    required this.bookSlug,
    required this.bookVersion,
    required this.items,
    required this.nextAfter,
    required this.hasMore,
    this.etag = '',
    this.notModified = false,
  });

  final String bookSlug;
  final int bookVersion;
  final List<ContentItem> items;
  final int nextAfter;
  final bool hasMore;
  final String etag;
  final bool notModified;

  factory ContentItemsPage.fromJson(
    Map<String, dynamic> json, {
    String etag = '',
  }) {
    final rawItems = json['items'] as List<dynamic>? ?? const [];
    return ContentItemsPage(
      bookSlug: json['book_slug'] as String? ?? '',
      bookVersion: (json['book_version'] as num?)?.toInt() ?? 1,
      items: rawItems
          .whereType<Map>()
          .map((e) => ContentItem.fromJson(Map<String, dynamic>.from(e)))
          .toList(growable: false),
      nextAfter: (json['next_after'] as num?)?.toInt() ?? 0,
      hasMore: json['has_more'] as bool? ?? false,
      etag: etag,
    );
  }
}

class DownloadedBookMeta {
  const DownloadedBookMeta({
    required this.book,
    required this.downloadedItems,
    required this.lastPosition,
    required this.isComplete,
    required this.storedBytes,
    required this.downloadedAt,
    this.catalogEtag = '',
  });

  final ContentBook book;
  final int downloadedItems;
  final int lastPosition;
  final bool isComplete;
  final int storedBytes;
  final DateTime downloadedAt;
  final String catalogEtag;

  DownloadedBookMeta copyWith({
    ContentBook? book,
    int? downloadedItems,
    int? lastPosition,
    bool? isComplete,
    int? storedBytes,
    DateTime? downloadedAt,
    String? catalogEtag,
  }) {
    return DownloadedBookMeta(
      book: book ?? this.book,
      downloadedItems: downloadedItems ?? this.downloadedItems,
      lastPosition: lastPosition ?? this.lastPosition,
      isComplete: isComplete ?? this.isComplete,
      storedBytes: storedBytes ?? this.storedBytes,
      downloadedAt: downloadedAt ?? this.downloadedAt,
      catalogEtag: catalogEtag ?? this.catalogEtag,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'book': book.toJson(),
      'downloaded_items': downloadedItems,
      'last_position': lastPosition,
      'is_complete': isComplete,
      'stored_bytes': storedBytes,
      'downloaded_at': downloadedAt.toUtc().toIso8601String(),
      'catalog_etag': catalogEtag,
    };
  }

  factory DownloadedBookMeta.fromJson(Map<String, dynamic> json) {
    final rawBook = json['book'];
    final bookMap = rawBook is Map<String, dynamic>
        ? rawBook
        : rawBook is Map
            ? Map<String, dynamic>.from(rawBook)
            : <String, dynamic>{};
    return DownloadedBookMeta(
      book: ContentBook.fromJson(bookMap),
      downloadedItems: (json['downloaded_items'] as num?)?.toInt() ?? 0,
      lastPosition: (json['last_position'] as num?)?.toInt() ?? 0,
      isComplete: json['is_complete'] as bool? ?? false,
      storedBytes: (json['stored_bytes'] as num?)?.toInt() ?? 0,
      downloadedAt: DateTime.tryParse(json['downloaded_at'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      catalogEtag: json['catalog_etag'] as String? ?? '',
    );
  }
}

class BookDownloadProgress {
  const BookDownloadProgress({
    required this.slug,
    required this.downloadedItems,
    required this.totalItems,
    required this.isDownloading,
    this.isPaused = false,
  });

  final String slug;
  final int downloadedItems;
  final int totalItems;
  final bool isDownloading;
  final bool isPaused;

  double get ratio {
    if (totalItems <= 0) {
      return isDownloading ? 0.0 : 1.0;
    }
    return (downloadedItems / totalItems).clamp(0.0, 1.0);
  }
}

class ContentStorageUsage {
  const ContentStorageUsage({
    required this.usedBytes,
    required this.limitBytes,
    required this.downloadedBookCount,
  });

  final int usedBytes;
  final int limitBytes;
  final int downloadedBookCount;

  double get ratio {
    if (limitBytes <= 0) {
      return 0.0;
    }
    return (usedBytes / limitBytes).clamp(0.0, 1.0);
  }
}

String formatByteSize(int bytes) {
  if (bytes < 1024) {
    return '$bytes B';
  }
  final kb = bytes / 1024.0;
  if (kb < 1024.0) {
    return '${kb.toStringAsFixed(1)} KB';
  }
  final mb = kb / 1024.0;
  return '${mb.toStringAsFixed(2)} MB';
}
