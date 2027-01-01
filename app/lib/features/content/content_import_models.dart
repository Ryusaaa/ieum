import 'dart:typed_data';

import 'package:ieum_app/features/content/content_models.dart';

class ImportJobCounts {
  const ImportJobCounts({
    required this.ok,
    required this.needsReview,
    required this.total,
  });

  final int ok;
  final int needsReview;
  final int total;

  factory ImportJobCounts.fromJson(Map<String, dynamic> json) {
    return ImportJobCounts(
      ok: (json['ok'] as num?)?.toInt() ?? 0,
      needsReview: (json['needs_review'] as num?)?.toInt() ?? 0,
      total: (json['total'] as num?)?.toInt() ?? 0,
    );
  }
}

class ImportJob {
  const ImportJob({
    required this.jobId,
    required this.ownerId,
    required this.bookSlug,
    required this.sourceChecksum,
    required this.title,
    required this.kind,
    required this.level,
    required this.rightsBasis,
    required this.status,
    required this.stageProgress,
    required this.counts,
    this.errorCode = '',
    this.createdAt,
    this.updatedAt,
  });

  final String jobId;
  final String ownerId;
  final String bookSlug;
  final String sourceChecksum;
  final String title;
  final String kind;
  final String level;
  final String rightsBasis;
  final String status;
  final int stageProgress;
  final ImportJobCounts counts;
  final String errorCode;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get isActive =>
      status == 'queued' ||
      status == 'extracting' ||
      status == 'classifying' ||
      status == 'enriching';

  bool get isAwaitingReview => status == 'awaiting_review';
  bool get isPublished => status == 'published';
  bool get isFailed => status == 'failed';
  bool get isCancelled => status == 'cancelled';

  factory ImportJob.fromJson(Map<String, dynamic> json) {
    final countsJson = json['counts'];
    return ImportJob(
      jobId: (json['job_id'] as String? ?? '').trim(),
      ownerId: (json['owner_id'] as String? ?? '').trim(),
      bookSlug: (json['book_slug'] as String? ?? '').trim(),
      sourceChecksum: (json['source_checksum'] as String? ?? '').trim(),
      title: (json['title'] as String? ?? '').trim(),
      kind: (json['kind'] as String? ?? 'kosakata').trim(),
      level: (json['level'] as String? ?? 'mixed').trim(),
      rightsBasis: (json['rights_basis'] as String? ?? 'personal_use').trim(),
      status: (json['status'] as String? ?? 'queued').trim(),
      stageProgress: (json['stage_progress'] as num?)?.toInt() ?? 0,
      counts: countsJson is Map<String, dynamic>
          ? ImportJobCounts.fromJson(countsJson)
          : countsJson is Map
              ? ImportJobCounts.fromJson(Map<String, dynamic>.from(countsJson))
              : const ImportJobCounts(ok: 0, needsReview: 0, total: 0),
      errorCode: (json['error_code'] as String? ?? '').trim(),
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? ''),
      updatedAt: DateTime.tryParse(json['updated_at'] as String? ?? ''),
    );
  }
}

class ImportReviewPage {
  const ImportReviewPage({
    required this.jobId,
    required this.items,
    required this.nextAfter,
    required this.hasMore,
  });

  final String jobId;
  final List<ContentItem> items;
  final int nextAfter;
  final bool hasMore;

  factory ImportReviewPage.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>? ?? const [];
    final items = rawItems
        .whereType<Map>()
        .map((entry) => ContentItem.fromJson(Map<String, dynamic>.from(entry)))
        .toList(growable: false);
    return ImportReviewPage(
      jobId: (json['job_id'] as String? ?? '').trim(),
      items: items,
      nextAfter: (json['next_after'] as num?)?.toInt() ?? 0,
      hasMore: json['has_more'] == true,
    );
  }
}

class ImportUploadRequest {
  const ImportUploadRequest({
    required this.title,
    required this.kind,
    required this.level,
    required this.rightsBasis,
    required this.filename,
    required this.bytes,
  });

  final String title;
  final String kind;
  final String level;
  final String rightsBasis;
  final String filename;
  final Uint8List bytes;
}
