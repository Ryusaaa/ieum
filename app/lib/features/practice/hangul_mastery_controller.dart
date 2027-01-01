import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ieum_app/domain/hangul_catalog.dart';
import 'package:ieum_app/state/progress_store.dart';

class HangulLetterProgress {
  const HangulLetterProgress({
    required this.stage,
    this.nextReviewAt,
  });

  final int stage;
  final DateTime? nextReviewAt;

  int get percent => ProgressStore.stageToPercent(stage);

  bool get isMastered => stage >= HangulMasteryController.masteredStage;

  PersistedHangulRecord toRecord() => PersistedHangulRecord(
        stage: stage,
        nextReviewAt: nextReviewAt,
      );

  factory HangulLetterProgress.fromRecord(PersistedHangulRecord record) {
    return HangulLetterProgress(
      stage: record.stage.clamp(0, HangulMasteryController.masteredStage),
      nextReviewAt: record.nextReviewAt,
    );
  }
}

class HangulMasteryController
    extends Notifier<Map<String, HangulLetterProgress>> {
  static const int masteredStage = 4;

  bool _disposed = false;
  String _accountKey = 'local';
  Future<void> _hydrateFuture = Future<void>.value();

  Future<void> ensureHydrated() => _hydrateFuture;

  @override
  Map<String, HangulLetterProgress> build() {
    _disposed = false;
    ref.onDispose(() => _disposed = true);
    _accountKey = ref.watch(progressAccountIdProvider);
    _hydrateFuture = _load(_accountKey);
    return const {};
  }

  Future<void> _load(String accountKey) async {
    final restored = await ref
        .read(progressStoreProvider)
        .loadHangulStagesWithMigration(accountKey);
    if (_disposed || _accountKey != accountKey || restored == null) {
      return;
    }
    final mapped = {
      for (final e in restored.entries)
        e.key: HangulLetterProgress.fromRecord(e.value),
    };
    if (state.isEmpty) {
      state = mapped;
      return;
    }
    final merged = Map<String, HangulLetterProgress>.from(mapped);
    for (final entry in state.entries) {
      merged[entry.key] = entry.value;
    }
    state = merged;
  }

  int stageOf(String glyph) =>
      (state[glyph]?.stage ?? 0).clamp(0, masteredStage);

  int percentOf(String glyph) => ProgressStore.stageToPercent(stageOf(glyph));

  bool isMastered(String glyph) => stageOf(glyph) >= masteredStage;

  bool isDueForReview(String glyph, {DateTime? now}) {
    final record = state[glyph];
    if (record == null || record.stage < masteredStage) {
      return false;
    }
    final due = record.nextReviewAt;
    if (due == null) {
      return false;
    }
    final ts = now ?? ref.read(progressClockProvider)();
    return !ts.isBefore(due);
  }

  void completeStage(String glyph, int stage, {DateTime? now}) {
    final targetStage = stage.clamp(1, masteredStage);
    final current = state[glyph];
    final nextStage = current == null || targetStage > current.stage
        ? targetStage
        : current.stage;
    final ts = now ?? ref.read(progressClockProvider)();
    final nextReview = nextStage >= masteredStage
        ? (current?.nextReviewAt ?? DateTime(ts.year, ts.month, ts.day + 1))
        : current?.nextReviewAt;
    final updated = Map<String, HangulLetterProgress>.from(state)
      ..[glyph] = HangulLetterProgress(
        stage: nextStage,
        nextReviewAt: nextReview,
      );
    state = updated;
    unawaited(_save(updated));
  }

  void recordReviewResult(
    String glyph, {
    required bool passed,
    DateTime? now,
  }) {
    final current = state[glyph];
    if (current == null || current.stage < masteredStage) {
      return;
    }
    final ts = now ?? ref.read(progressClockProvider)();
    final updatedItem = passed
        ? HangulLetterProgress(
            stage: masteredStage,
            nextReviewAt: DateTime(ts.year, ts.month, ts.day + 3),
          )
        : const HangulLetterProgress(
            stage: masteredStage - 1,
            nextReviewAt: null,
          );
    final updated = Map<String, HangulLetterProgress>.from(state)
      ..[glyph] = updatedItem;
    state = updated;
    unawaited(_save(updated));
  }

  double overallAverage() {
    if (HangulCatalog.entries.isEmpty) {
      return 0;
    }
    var sum = 0;
    for (final entry in HangulCatalog.entries) {
      sum += percentOf(entry.glyph);
    }
    return sum / HangulCatalog.entries.length;
  }

  int masteredCount() {
    return HangulCatalog.entries.where((e) => isMastered(e.glyph)).length;
  }

  Future<void> _save(Map<String, HangulLetterProgress> data) {
    return ref.read(progressStoreProvider).saveHangulStages(
      _accountKey,
      {for (final e in data.entries) e.key: e.value.toRecord()},
    );
  }
}

final hangulMasteryProvider = NotifierProvider<HangulMasteryController,
    Map<String, HangulLetterProgress>>(
  HangulMasteryController.new,
);
