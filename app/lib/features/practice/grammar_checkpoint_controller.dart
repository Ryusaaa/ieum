import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ieum_app/domain/grammar_content.dart';
import 'package:ieum_app/domain/sm2_scheduler.dart';
import 'package:ieum_app/state/progress_store.dart';

enum GrammarMasteryStatus { notStarted, inProgress, passed, mastered }

class GrammarCategoryProgress {
  const GrammarCategoryProgress({
    required this.categoryId,
    this.reviewedExampleIds = const {},
    this.completedCp = 0,
    this.status = GrammarMasteryStatus.notStarted,
    this.passedAt,
    this.srsState,
    this.weakPatternIds = const {},
    this.lapses = 0,
  });

  final String categoryId;
  final Set<String> reviewedExampleIds;
  final int completedCp;
  final GrammarMasteryStatus status;
  final DateTime? passedAt;
  final SrsCardState? srsState;
  final Set<String> weakPatternIds;
  final int lapses;

  bool isDueForReview(DateTime now) {
    final srs = srsState;
    if (srs == null) {
      return false;
    }
    return !now.toUtc().isBefore(srs.dueAt.toUtc());
  }

  GrammarCategoryProgress copyWith({
    Set<String>? reviewedExampleIds,
    int? completedCp,
    GrammarMasteryStatus? status,
    DateTime? passedAt,
    SrsCardState? srsState,
    Set<String>? weakPatternIds,
    int? lapses,
  }) {
    return GrammarCategoryProgress(
      categoryId: categoryId,
      reviewedExampleIds: reviewedExampleIds ?? this.reviewedExampleIds,
      completedCp: completedCp ?? this.completedCp,
      status: status ?? this.status,
      passedAt: passedAt ?? this.passedAt,
      srsState: srsState ?? this.srsState,
      weakPatternIds: weakPatternIds ?? this.weakPatternIds,
      lapses: lapses ?? this.lapses,
    );
  }

  Map<String, dynamic> toJson() => {
        'categoryId': categoryId,
        'reviewedExamples': reviewedExampleIds.toList(growable: false),
        'completedCp': completedCp,
        'status': status.name,
        if (passedAt != null) 'passedAt': passedAt!.toUtc().toIso8601String(),
        if (srsState != null)
          'srs': {
            'ease': srsState!.easeFactor,
            'interval': srsState!.intervalDays,
            'reps': srsState!.repetitions,
            'dueAt': srsState!.dueAt.toUtc().toIso8601String(),
          },
        'weakPatterns': weakPatternIds.toList(growable: false),
        'lapses': lapses,
      };

  factory GrammarCategoryProgress.fromJson(
    String categoryId,
    Map<String, dynamic> raw,
  ) {
    final reviewed = (raw['reviewedExamples'] as List<dynamic>? ?? const [])
        .map((e) => e.toString())
        .toSet();
    final weak = (raw['weakPatterns'] as List<dynamic>? ?? const [])
        .map((e) => e.toString())
        .toSet();
    final statusName = (raw['status'] ?? '').toString();
    final status = GrammarMasteryStatus.values.firstWhere(
      (s) => s.name == statusName,
      orElse: () => GrammarMasteryStatus.notStarted,
    );
    final passedRaw = raw['passedAt']?.toString();
    final passedAt = passedRaw == null ? null : DateTime.tryParse(passedRaw);

    SrsCardState? srs;
    final rawSrs = raw['srs'];
    if (rawSrs is Map) {
      final dueRaw = rawSrs['dueAt']?.toString();
      final dueAt = dueRaw == null ? null : DateTime.tryParse(dueRaw);
      if (dueAt != null) {
        srs = SrsCardState(
          easeFactor: (rawSrs['ease'] as num?)?.toDouble() ??
              Sm2Scheduler.defaultEaseFactor,
          intervalDays: (rawSrs['interval'] as num?)?.toInt() ?? 0,
          repetitions: (rawSrs['reps'] as num?)?.toInt() ?? 0,
          dueAt: dueAt.toUtc(),
        );
      }
    }

    return GrammarCategoryProgress(
      categoryId: categoryId,
      reviewedExampleIds: reviewed,
      completedCp: ((raw['completedCp'] as num?)?.toInt() ?? 0).clamp(0, 4),
      status: status,
      passedAt: passedAt,
      srsState: srs,
      weakPatternIds: weak,
      lapses: (raw['lapses'] as num?)?.toInt() ?? 0,
    );
  }
}

class GrammarDrillSession {
  const GrammarDrillSession({
    required this.categoryId,
    required this.checkpoint,
    required this.showHint,
    required this.queue,
    required this.uniqueQuestionCount,
    this.currentIndex = 0,
    this.firstAttemptResults = const {},
    this.retryCounts = const {},
    this.weakPatternIds = const {},
    this.lastAnswerCorrect,
    this.lastWasRequeued = false,
  });

  static const int cp2QuestionCount = 8;
  static const int cp3QuestionCount = 8;
  static const int cp4QuestionCount = 10;
  static const int reviewQuestionCount = 8;
  static const int maxRetriesPerQuestion = 2;
  static const int passingAccuracyPercent = 80;

  final String categoryId;
  final int checkpoint;
  final bool showHint;
  final List<GrammarQuestion> queue;
  final int uniqueQuestionCount;
  final int currentIndex;
  final Map<String, bool> firstAttemptResults;
  final Map<String, int> retryCounts;
  final Set<String> weakPatternIds;
  final bool? lastAnswerCorrect;
  final bool lastWasRequeued;

  bool get isFinished => currentIndex >= queue.length;

  GrammarQuestion? get currentQuestion =>
      isFinished ? null : queue[currentIndex];

  int get firstAttemptAccuracyPercent {
    if (uniqueQuestionCount <= 0) {
      return 0;
    }
    final correct = firstAttemptResults.values.where((v) => v).length;
    return ((correct / uniqueQuestionCount) * 100).round();
  }

  bool get passed =>
      isFinished && firstAttemptAccuracyPercent >= passingAccuracyPercent;

  GrammarDrillSession submitAnswer(int optionIndex) {
    final q = currentQuestion;
    if (q == null) {
      return this;
    }
    final correct = optionIndex == q.correctIndex;
    final nextFirst = Map<String, bool>.from(firstAttemptResults);
    nextFirst.putIfAbsent(q.id, () => correct);

    final nextRetries = Map<String, int>.from(retryCounts);
    final nextQueue = List<GrammarQuestion>.from(queue);
    final nextWeak = Set<String>.from(weakPatternIds);
    var requeued = false;

    if (!correct) {
      nextWeak.add(q.patternId);
      final used = nextRetries[q.id] ?? 0;
      if (used < maxRetriesPerQuestion) {
        nextRetries[q.id] = used + 1;
        nextQueue.add(q);
        requeued = true;
      }
    }

    return GrammarDrillSession(
      categoryId: categoryId,
      checkpoint: checkpoint,
      showHint: showHint,
      queue: nextQueue,
      uniqueQuestionCount: uniqueQuestionCount,
      currentIndex: currentIndex + 1,
      firstAttemptResults: nextFirst,
      retryCounts: nextRetries,
      weakPatternIds: nextWeak,
      lastAnswerCorrect: correct,
      lastWasRequeued: requeued,
    );
  }
}

class GrammarCheckpointState {
  const GrammarCheckpointState({
    this.progressByCategory = const {},
    this.activeSession,
    this.lastCompletedSession,
  });

  final Map<String, GrammarCategoryProgress> progressByCategory;
  final GrammarDrillSession? activeSession;
  final GrammarDrillSession? lastCompletedSession;

  GrammarCategoryProgress progressFor(String categoryId) {
    return progressByCategory[categoryId] ??
        GrammarCategoryProgress(categoryId: categoryId);
  }

  GrammarCheckpointState copyWith({
    Map<String, GrammarCategoryProgress>? progressByCategory,
    GrammarDrillSession? activeSession,
    bool clearSession = false,
    GrammarDrillSession? lastCompletedSession,
  }) {
    return GrammarCheckpointState(
      progressByCategory: progressByCategory ?? this.progressByCategory,
      activeSession:
          clearSession ? null : (activeSession ?? this.activeSession),
      lastCompletedSession: lastCompletedSession ?? this.lastCompletedSession,
    );
  }
}

class GrammarCheckpointController extends Notifier<GrammarCheckpointState> {
  static const int cp1MinExamples = 3;

  final Sm2Scheduler _scheduler = const Sm2Scheduler();
  bool _disposed = false;
  String _accountKey = 'local';
  Future<void> _hydrateFuture = Future<void>.value();

  Future<void> ensureHydrated() => _hydrateFuture;

  @override
  GrammarCheckpointState build() {
    _disposed = false;
    ref.onDispose(() => _disposed = true);
    _accountKey = ref.watch(progressAccountIdProvider);
    _hydrateFuture = _load(_accountKey);
    return const GrammarCheckpointState();
  }

  Future<void> _load(String accountKey) async {
    final decoded =
        await ref.read(progressStoreProvider).loadGrammarProgress(accountKey);
    if (_disposed || _accountKey != accountKey || decoded == null) {
      return;
    }
    final rawCats = decoded['categories'];
    if (rawCats is! Map) {
      return;
    }
    final parsed = <String, GrammarCategoryProgress>{};
    for (final entry in rawCats.entries) {
      final val = entry.value;
      if (val is Map) {
        parsed[entry.key.toString()] = GrammarCategoryProgress.fromJson(
          entry.key.toString(),
          Map<String, dynamic>.from(val),
        );
      }
    }
    if (state.progressByCategory.isEmpty) {
      state = state.copyWith(progressByCategory: parsed);
    }
  }

  void markExampleReviewed(String categoryId, String exampleId) {
    final current = state.progressFor(categoryId);
    final reviewed = Set<String>.from(current.reviewedExampleIds)
      ..add(exampleId);
    final nextCp = reviewed.length >= cp1MinExamples && current.completedCp < 1
        ? 1
        : current.completedCp;
    final nextStatus = current.status == GrammarMasteryStatus.notStarted
        ? GrammarMasteryStatus.inProgress
        : current.status;
    final updated = current.copyWith(
      reviewedExampleIds: reviewed,
      completedCp: nextCp,
      status: nextStatus,
    );
    _saveCategory(updated);
  }

  void startCheckpoint(GrammarCategory category, int cp) {
    final targetCount = switch (cp) {
      2 => GrammarDrillSession.cp2QuestionCount,
      3 => GrammarDrillSession.cp3QuestionCount,
      4 => GrammarDrillSession.cp4QuestionCount,
      _ => GrammarDrillSession.reviewQuestionCount,
    };
    final pool = category.allQuestions;
    final selected = _pickQuestionsForCp(pool, cp, targetCount);
    final session = GrammarDrillSession(
      categoryId: category.id,
      checkpoint: cp,
      showHint: cp < 4,
      queue: selected,
      uniqueQuestionCount: selected.length,
    );
    state = state.copyWith(activeSession: session);
  }

  void cancelSession() {
    state = state.copyWith(clearSession: true);
  }

  GrammarDrillSession? submitAnswer(int optionIndex, {DateTime? now}) {
    final session = state.activeSession;
    if (session == null || session.isFinished) {
      return session;
    }
    final next = session.submitAnswer(optionIndex);
    if (!next.isFinished) {
      state = state.copyWith(activeSession: next);
      return next;
    }
    _finalizeSession(next, now: now);
    state = state.copyWith(
      clearSession: true,
      lastCompletedSession: next,
    );
    return next;
  }

  void _finalizeSession(GrammarDrillSession session, {DateTime? now}) {
    final ts = (now ?? ref.read(progressClockProvider)()).toUtc();
    final current = state.progressFor(session.categoryId);
    final accuracy = session.firstAttemptAccuracyPercent;

    if (session.checkpoint == 2 || session.checkpoint == 3) {
      final nextCp = session.passed && current.completedCp < session.checkpoint
          ? session.checkpoint
          : current.completedCp;
      final mergedWeak = Set<String>.from(current.weakPatternIds)
        ..addAll(session.weakPatternIds);
      _saveCategory(
        current.copyWith(
          completedCp: nextCp,
          status: current.status == GrammarMasteryStatus.notStarted
              ? GrammarMasteryStatus.inProgress
              : current.status,
          weakPatternIds: mergedWeak,
        ),
      );
      return;
    }

    final baseSrs = current.srsState ??
        SrsCardState(
          easeFactor: Sm2Scheduler.defaultEaseFactor,
          intervalDays: 0,
          repetitions: 0,
          dueAt: ts,
        );

    if (session.checkpoint == 4) {
      if (session.passed) {
        final grade = accuracy >= 95 ? 5 : 4;
        final nextSrs = _scheduler.schedule(baseSrs, grade, ts);
        final nextStatus = current.status == GrammarMasteryStatus.mastered
            ? GrammarMasteryStatus.mastered
            : GrammarMasteryStatus.passed;
        _saveCategory(
          current.copyWith(
            completedCp: 4,
            status: nextStatus,
            passedAt: current.passedAt ?? ts,
            srsState: nextSrs,
            weakPatternIds: session.weakPatternIds,
          ),
        );
      } else {
        final nextSrs = _scheduler.schedule(baseSrs, 2, ts);
        final mergedWeak = Set<String>.from(current.weakPatternIds)
          ..addAll(session.weakPatternIds);
        _saveCategory(
          current.copyWith(
            status: current.status == GrammarMasteryStatus.notStarted
                ? GrammarMasteryStatus.inProgress
                : current.status,
            srsState: nextSrs,
            weakPatternIds: mergedWeak,
            lapses: current.lapses + 1,
          ),
        );
      }
      return;
    }

    recordCategoryReview(
      session.categoryId,
      accuracyPercent: accuracy,
      now: ts,
      weakPatterns: session.weakPatternIds,
    );
  }

  void recordCategoryReview(
    String categoryId, {
    required int accuracyPercent,
    DateTime? now,
    Set<String> weakPatterns = const {},
  }) {
    final ts = (now ?? ref.read(progressClockProvider)()).toUtc();
    final current = state.progressFor(categoryId);
    final baseSrs = current.srsState ??
        SrsCardState(
          easeFactor: Sm2Scheduler.defaultEaseFactor,
          intervalDays: 0,
          repetitions: 0,
          dueAt: ts,
        );
    final grade = accuracyPercent >= 95
        ? 5
        : (accuracyPercent >= GrammarDrillSession.passingAccuracyPercent
            ? 4
            : 2);
    final nextSrs = _scheduler.schedule(baseSrs, grade, ts);

    var nextStatus = current.status;
    if (accuracyPercent >= GrammarDrillSession.passingAccuracyPercent &&
        current.passedAt != null &&
        ts.difference(current.passedAt!.toUtc()) >= const Duration(days: 1)) {
      nextStatus = GrammarMasteryStatus.mastered;
    } else if (accuracyPercent < GrammarDrillSession.passingAccuracyPercent &&
        current.status == GrammarMasteryStatus.mastered) {
      nextStatus = GrammarMasteryStatus.passed;
    }

    final mergedWeak = Set<String>.from(current.weakPatternIds)
      ..addAll(weakPatterns);
    _saveCategory(
      current.copyWith(
        status: nextStatus,
        srsState: nextSrs,
        weakPatternIds: mergedWeak,
        lapses: grade < Sm2Scheduler.passingGrade
            ? current.lapses + 1
            : current.lapses,
      ),
    );
  }

  List<GrammarQuestion> _pickQuestionsForCp(
    List<GrammarQuestion> pool,
    int cp,
    int count,
  ) {
    if (pool.isEmpty) {
      return const [];
    }
    final preferredKinds = switch (cp) {
      2 => const ['cloze', 'combination'],
      3 => const ['contrast', 'error_detection'],
      _ => const ['cloze', 'contrast', 'combination', 'error_detection'],
    };
    final prioritized = [
      for (final q in pool)
        if (preferredKinds.contains(q.kind)) q,
      for (final q in pool)
        if (!preferredKinds.contains(q.kind)) q,
    ];
    return prioritized.take(count).toList(growable: false);
  }

  void _saveCategory(GrammarCategoryProgress updated) {
    final nextMap =
        Map<String, GrammarCategoryProgress>.from(state.progressByCategory)
          ..[updated.categoryId] = updated;
    state = state.copyWith(progressByCategory: nextMap);
    unawaited(
      ref.read(progressStoreProvider).saveGrammarProgress(
        _accountKey,
        {for (final e in nextMap.entries) e.key: e.value.toJson()},
      ),
    );
  }
}

final grammarCheckpointProvider =
    NotifierProvider<GrammarCheckpointController, GrammarCheckpointState>(
  GrammarCheckpointController.new,
);
