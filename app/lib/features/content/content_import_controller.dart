import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ieum_app/features/auth/auth_controller.dart';
import 'package:ieum_app/features/content/content_controller.dart';
import 'package:ieum_app/features/content/content_import_client.dart';
import 'package:ieum_app/features/content/content_import_models.dart';
import 'package:ieum_app/features/content/content_models.dart';

Duration nextImportPollDelay(int attempt) {
  final seconds = 2 + (attempt * 2);
  final clamped = seconds > 10 ? 10 : seconds;
  return Duration(seconds: clamped);
}

class ContentImportState {
  const ContentImportState({
    required this.jobs,
    required this.isLoading,
    required this.isUploading,
    required this.isPublishing,
    required this.pollAttempt,
    this.errorMessage,
  });

  final List<ImportJob> jobs;
  final bool isLoading;
  final bool isUploading;
  final bool isPublishing;
  final int pollAttempt;
  final String? errorMessage;

  ContentImportState copyWith({
    List<ImportJob>? jobs,
    bool? isLoading,
    bool? isUploading,
    bool? isPublishing,
    int? pollAttempt,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ContentImportState(
      jobs: jobs ?? this.jobs,
      isLoading: isLoading ?? this.isLoading,
      isUploading: isUploading ?? this.isUploading,
      isPublishing: isPublishing ?? this.isPublishing,
      pollAttempt: pollAttempt ?? this.pollAttempt,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class ContentImportController extends Notifier<ContentImportState> {
  bool _disposed = false;
  Timer? _pollTimer;

  @override
  ContentImportState build() {
    _disposed = false;
    _pollTimer?.cancel();
    _pollTimer = null;
    ref.onDispose(() {
      _disposed = true;
      _pollTimer?.cancel();
      _pollTimer = null;
    });
    return const ContentImportState(
      jobs: [],
      isLoading: false,
      isUploading: false,
      isPublishing: false,
      pollAttempt: 0,
    );
  }

  Future<void> refreshJobs() async {
    final accessToken = ref.read(authProvider).accessToken;
    if (accessToken.isEmpty || _disposed) {
      return;
    }
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final jobs = await ref
          .read(contentImportClientProvider)
          .listImports(accessToken: accessToken);
      if (_disposed) {
        return;
      }
      state = state.copyWith(
        jobs: jobs,
        isLoading: false,
        clearError: true,
      );
      _schedulePollingIfNeeded();
    } on ContentException catch (e) {
      if (_disposed) {
        return;
      }
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.message,
      );
    }
  }

  Future<ImportJob?> uploadImport(ImportUploadRequest request) async {
    final accessToken = ref.read(authProvider).accessToken;
    if (accessToken.isEmpty || _disposed) {
      return null;
    }
    state = state.copyWith(
      isUploading: true,
      pollAttempt: 0,
      clearError: true,
    );
    try {
      final job = await ref.read(contentImportClientProvider).uploadImport(
            accessToken: accessToken,
            request: request,
          );
      if (_disposed) {
        return null;
      }
      final nextJobs = [
        job,
        ...state.jobs.where((existing) => existing.jobId != job.jobId),
      ];
      state = state.copyWith(
        jobs: nextJobs,
        isUploading: false,
        pollAttempt: 0,
        clearError: true,
      );
      _schedulePollingIfNeeded();
      return job;
    } on ContentException catch (e) {
      if (_disposed) {
        return null;
      }
      state = state.copyWith(
        isUploading: false,
        errorMessage: e.message,
      );
      return null;
    }
  }

  Future<List<ContentItem>> loadReviewItems(String jobId) async {
    final accessToken = ref.read(authProvider).accessToken;
    if (accessToken.isEmpty) {
      return const [];
    }
    final page = await ref.read(contentImportClientProvider).listReviewItems(
          accessToken: accessToken,
          jobId: jobId,
        );
    return page.items;
  }

  Future<void> approveReviewItem(
    String jobId,
    String itemKey,
    Map<String, dynamic> payload,
  ) async {
    final accessToken = ref.read(authProvider).accessToken;
    if (accessToken.isEmpty || _disposed) {
      return;
    }
    final counts = await ref.read(contentImportClientProvider).patchReviewItem(
          accessToken: accessToken,
          jobId: jobId,
          itemKey: itemKey,
          payload: payload,
        );
    _updateJobCounts(jobId, counts);
  }

  Future<void> discardReviewItem(String jobId, String itemKey) async {
    final accessToken = ref.read(authProvider).accessToken;
    if (accessToken.isEmpty || _disposed) {
      return;
    }
    final counts = await ref.read(contentImportClientProvider).patchReviewItem(
          accessToken: accessToken,
          jobId: jobId,
          itemKey: itemKey,
          action: 'discard',
        );
    _updateJobCounts(jobId, counts);
  }

  Future<ContentBook?> publishJob(String jobId) async {
    final accessToken = ref.read(authProvider).accessToken;
    if (accessToken.isEmpty || _disposed) {
      return null;
    }
    state = state.copyWith(isPublishing: true, clearError: true);
    try {
      final book = await ref.read(contentImportClientProvider).publishImport(
            accessToken: accessToken,
            jobId: jobId,
          );
      if (_disposed) {
        return null;
      }
      final updatedJobs = state.jobs.map((job) {
        if (job.jobId != jobId) {
          return job;
        }
        return ImportJob(
          jobId: job.jobId,
          ownerId: job.ownerId,
          bookSlug: book.slug,
          sourceChecksum: job.sourceChecksum,
          title: job.title,
          kind: job.kind,
          level: job.level,
          rightsBasis: job.rightsBasis,
          status: 'published',
          stageProgress: 100,
          counts: job.counts,
          createdAt: job.createdAt,
          updatedAt: DateTime.now().toUtc(),
        );
      }).toList(growable: false);
      state = state.copyWith(
        jobs: updatedJobs,
        isPublishing: false,
        clearError: true,
      );
      await ref.read(contentControllerProvider.notifier).refreshCatalog();
      return book;
    } on ContentException catch (e) {
      if (_disposed) {
        return null;
      }
      state = state.copyWith(
        isPublishing: false,
        errorMessage: e.message,
      );
      return null;
    }
  }

  Future<void> cancelJob(String jobId) async {
    final accessToken = ref.read(authProvider).accessToken;
    if (accessToken.isEmpty || _disposed) {
      return;
    }
    try {
      await ref.read(contentImportClientProvider).cancelImport(
            accessToken: accessToken,
            jobId: jobId,
          );
      if (_disposed) {
        return;
      }
      final nextJobs =
          state.jobs.where((job) => job.jobId != jobId).toList(growable: false);
      state = state.copyWith(jobs: nextJobs, clearError: true);
      _schedulePollingIfNeeded();
    } on ContentException catch (e) {
      if (_disposed) {
        return;
      }
      state = state.copyWith(errorMessage: e.message);
    }
  }

  void _updateJobCounts(String jobId, ImportJobCounts counts) {
    if (_disposed) {
      return;
    }
    final nextJobs = state.jobs.map((job) {
      if (job.jobId != jobId) {
        return job;
      }
      return ImportJob(
        jobId: job.jobId,
        ownerId: job.ownerId,
        bookSlug: job.bookSlug,
        sourceChecksum: job.sourceChecksum,
        title: job.title,
        kind: job.kind,
        level: job.level,
        rightsBasis: job.rightsBasis,
        status: job.status,
        stageProgress: job.stageProgress,
        counts: counts,
        errorCode: job.errorCode,
        createdAt: job.createdAt,
        updatedAt: DateTime.now().toUtc(),
      );
    }).toList(growable: false);
    state = state.copyWith(jobs: nextJobs);
  }

  void _schedulePollingIfNeeded() {
    _pollTimer?.cancel();
    _pollTimer = null;
    if (_disposed) {
      return;
    }
    final hasActive = state.jobs.any((job) => job.isActive);
    if (!hasActive) {
      return;
    }
    final delay = nextImportPollDelay(state.pollAttempt);
    _pollTimer = Timer(delay, _pollActiveJobs);
  }

  Future<void> _pollActiveJobs() async {
    if (_disposed) {
      return;
    }
    final accessToken = ref.read(authProvider).accessToken;
    if (accessToken.isEmpty) {
      return;
    }
    final client = ref.read(contentImportClientProvider);
    final updated = <ImportJob>[];
    for (final job in state.jobs) {
      if (!job.isActive) {
        updated.add(job);
        continue;
      }
      try {
        final latest = await client.getImport(
          accessToken: accessToken,
          jobId: job.jobId,
        );
        updated.add(latest);
      } on ContentException {
        updated.add(job);
      }
    }
    if (_disposed) {
      return;
    }
    state = state.copyWith(
      jobs: updated,
      pollAttempt: state.pollAttempt + 1,
    );
    _schedulePollingIfNeeded();
  }
}

final contentImportControllerProvider =
    NotifierProvider<ContentImportController, ContentImportState>(
  ContentImportController.new,
);
