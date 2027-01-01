import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ieum_app/domain/topik_scoring_engine.dart';
import 'package:ieum_app/domain/topik_session.dart';
import 'package:ieum_app/features/content/content_controller.dart';
import 'package:ieum_app/features/practice/topik_content_adapter.dart';
import 'package:ieum_app/state/progress_store.dart';
import 'package:ieum_app/state/session_controller.dart';
import 'package:ieum_app/state/srs_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

typedef TopikClock = DateTime Function();

final topikClockProvider = Provider<TopikClock>((_) => DateTime.now);

class TopikSessionConfig {
  const TopikSessionConfig({
    required this.scheme,
    required this.tier,
    required this.mode,
    required this.selectedSection,
    required this.bookSlug,
    required this.questionCount,
    required this.instantFeedback,
    required this.timerEnabled,
  });

  static const String allDownloadedBooksSlug = 'all_downloaded_books';
  static const String builtInBookSlug = 'built_in_sample';
  static const int defaultPracticeQuestionCount = 10;

  final TopikExamScheme scheme;
  final TopikExamTier tier;
  final TopikPracticeMode mode;
  final TopikSection? selectedSection;
  final String bookSlug;
  final int questionCount;
  final bool instantFeedback;
  final bool timerEnabled;

  TopikExamFormatSpec get format => TopikExamFormats.resolve(scheme, tier);

  bool get isSimulation => mode == TopikPracticeMode.simulation;

  bool get effectiveTimerEnabled => isSimulation || timerEnabled;

  bool get effectiveInstantFeedback => !isSimulation && instantFeedback;

  int get plannedDurationSeconds {
    if (isSimulation) {
      if (selectedSection != null) {
        final spec = format.specFor(selectedSection!);
        if (spec != null) {
          return spec.durationMinutes * 60;
        }
      }
      return format.totalDurationMinutes * 60;
    }
    return questionCount * 60;
  }

  TopikSessionConfig copyWith({
    TopikExamScheme? scheme,
    TopikExamTier? tier,
    TopikPracticeMode? mode,
    TopikSection? selectedSection,
    bool clearSection = false,
    String? bookSlug,
    int? questionCount,
    bool? instantFeedback,
    bool? timerEnabled,
  }) {
    final nextTier = tier ?? this.tier;
    var nextSection =
        clearSection ? null : (selectedSection ?? this.selectedSection);
    if (nextTier == TopikExamTier.topik1 &&
        nextSection == TopikSection.writing) {
      nextSection = TopikSection.reading;
    }
    return TopikSessionConfig(
      scheme: scheme ?? this.scheme,
      tier: nextTier,
      mode: mode ?? this.mode,
      selectedSection: nextSection,
      bookSlug: bookSlug ?? this.bookSlug,
      questionCount: questionCount ?? this.questionCount,
      instantFeedback: instantFeedback ?? this.instantFeedback,
      timerEnabled: timerEnabled ?? this.timerEnabled,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'scheme': scheme.code,
      'tier': tier.code,
      'mode': mode.code,
      'section': selectedSection?.code,
      'book_slug': bookSlug,
      'question_count': questionCount,
      'instant_feedback': instantFeedback,
      'timer_enabled': timerEnabled,
    };
  }

  factory TopikSessionConfig.fromJson(Map<String, dynamic> json) {
    final scheme = json['scheme'] == TopikExamScheme.ibt.code
        ? TopikExamScheme.ibt
        : TopikExamScheme.pbt;
    final tier = json['tier'] == TopikExamTier.topik2.code
        ? TopikExamTier.topik2
        : TopikExamTier.topik1;
    final mode = json['mode'] == TopikPracticeMode.simulation.code
        ? TopikPracticeMode.simulation
        : TopikPracticeMode.practice;
    final rawSection = json['section'] as String?;
    TopikSection? section;
    for (final s in TopikSection.values) {
      if (s.code == rawSection) {
        section = s;
        break;
      }
    }
    if (tier == TopikExamTier.topik1 && section == TopikSection.writing) {
      section = TopikSection.reading;
    }
    return TopikSessionConfig(
      scheme: scheme,
      tier: tier,
      mode: mode,
      selectedSection: section,
      bookSlug: json['book_slug'] as String? ?? allDownloadedBooksSlug,
      questionCount: (json['question_count'] as num?)?.toInt() ??
          defaultPracticeQuestionCount,
      instantFeedback: json['instant_feedback'] as bool? ?? true,
      timerEnabled: json['timer_enabled'] as bool? ?? true,
    );
  }
}

class TopikSessionState {
  const TopikSessionState({
    required this.targetLevel,
    required this.selectedSection,
    required this.examStarted,
    required this.currentIndex,
    required this.questions,
    required this.answers,
    required this.submitted,
    required this.remainingSeconds,
    required this.isRefreshing,
    required this.resetCount,
    required this.config,
    required this.isPaused,
    required this.hasSavedSession,
    required this.attemptPercents,
    this.deadlineAt,
    this.writingSelfScoreMin,
    this.writingSelfScoreMax,
    this.lastEvaluation,
  });

  static const int initialSeconds = 300;

  final int targetLevel;
  final TopikSection? selectedSection;
  final bool examStarted;
  final int currentIndex;
  final List<TopikQuestion> questions;
  final Map<String, int> answers;
  final bool submitted;
  final int remainingSeconds;
  final bool isRefreshing;
  final int resetCount;
  final TopikSessionConfig config;
  final bool isPaused;
  final bool hasSavedSession;
  final List<double> attemptPercents;
  final DateTime? deadlineAt;
  final double? writingSelfScoreMin;
  final double? writingSelfScoreMax;
  final TopikExamEvaluation? lastEvaluation;

  TopikReadinessResult get readiness =>
      TopikReadinessEvaluator.evaluate(attemptPercents);

  TopikSessionState copyWith({
    int? targetLevel,
    TopikSection? selectedSection,
    bool clearSection = false,
    bool? examStarted,
    int? currentIndex,
    List<TopikQuestion>? questions,
    Map<String, int>? answers,
    bool? submitted,
    int? remainingSeconds,
    bool? isRefreshing,
    int? resetCount,
    TopikSessionConfig? config,
    bool? isPaused,
    bool? hasSavedSession,
    List<double>? attemptPercents,
    DateTime? deadlineAt,
    bool clearDeadline = false,
    double? writingSelfScoreMin,
    double? writingSelfScoreMax,
    bool clearWritingSelfScore = false,
    TopikExamEvaluation? lastEvaluation,
    bool clearEvaluation = false,
  }) {
    return TopikSessionState(
      targetLevel: targetLevel ?? this.targetLevel,
      selectedSection:
          clearSection ? null : (selectedSection ?? this.selectedSection),
      examStarted: examStarted ?? this.examStarted,
      currentIndex: currentIndex ?? this.currentIndex,
      questions: questions ?? this.questions,
      answers: answers ?? this.answers,
      submitted: submitted ?? this.submitted,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      resetCount: resetCount ?? this.resetCount,
      config: config ?? this.config,
      isPaused: isPaused ?? this.isPaused,
      hasSavedSession: hasSavedSession ?? this.hasSavedSession,
      attemptPercents: attemptPercents ?? this.attemptPercents,
      deadlineAt: clearDeadline ? null : (deadlineAt ?? this.deadlineAt),
      writingSelfScoreMin: clearWritingSelfScore
          ? null
          : (writingSelfScoreMin ?? this.writingSelfScoreMin),
      writingSelfScoreMax: clearWritingSelfScore
          ? null
          : (writingSelfScoreMax ?? this.writingSelfScoreMax),
      lastEvaluation:
          clearEvaluation ? null : (lastEvaluation ?? this.lastEvaluation),
    );
  }
}

class TopikSessionController extends Notifier<TopikSessionState> {
  static const Duration _refreshDelay = Duration(milliseconds: 520);
  static const String _prefsConfigKey = 'ieum_topik_last_config_v1';
  static const String _prefsActiveSessionKey = 'ieum_topik_active_session_v1';
  static const String _prefsHistoryKey = 'ieum_topik_attempt_history_v1';

  bool _disposed = false;

  @override
  TopikSessionState build() {
    _disposed = false;
    ref.onDispose(() {
      _disposed = true;
    });
    final target = ref.read(profileProvider).targetTopikLevel;
    final defaultTier =
        target >= 3 ? TopikExamTier.topik2 : TopikExamTier.topik1;
    final defaultConfig = TopikSessionConfig(
      scheme: TopikExamScheme.pbt,
      tier: defaultTier,
      mode: TopikPracticeMode.practice,
      selectedSection: null,
      bookSlug: TopikSessionConfig.allDownloadedBooksSlug,
      questionCount: TopikSessionConfig.defaultPracticeQuestionCount,
      instantFeedback: true,
      timerEnabled: true,
    );
    Future<void>(_hydratePersistedState);
    return TopikSessionState(
      targetLevel: target,
      selectedSection: null,
      examStarted: false,
      currentIndex: 0,
      questions: TopikCatalog.questionsForTarget(target),
      answers: const {},
      submitted: false,
      remainingSeconds: TopikSessionState.initialSeconds,
      isRefreshing: false,
      resetCount: 0,
      config: defaultConfig,
      isPaused: false,
      hasSavedSession: false,
      attemptPercents: const [],
    );
  }

  DateTime _now() => ref.read(topikClockProvider)();

  Future<void> _hydratePersistedState() async {
    final prefs = await SharedPreferences.getInstance();
    if (_disposed) {
      return;
    }
    TopikSessionConfig? restoredConfig;
    final rawConfig = prefs.getString(_prefsConfigKey);
    if (rawConfig != null && rawConfig.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawConfig);
        if (decoded is Map<String, dynamic>) {
          restoredConfig = TopikSessionConfig.fromJson(decoded);
        }
      } on FormatException {
        restoredConfig = null;
      }
    }

    final rawHistory = prefs.getStringList(_prefsHistoryKey) ?? const [];
    final history = rawHistory
        .map(double.tryParse)
        .whereType<double>()
        .toList(growable: false);
    final hasSaved = prefs.containsKey(_prefsActiveSessionKey);

    if (_disposed) {
      return;
    }
    state = state.copyWith(
      config: restoredConfig ?? state.config,
      selectedSection: restoredConfig?.selectedSection,
      clearSection:
          restoredConfig != null && restoredConfig.selectedSection == null,
      hasSavedSession: hasSaved,
      attemptPercents: history,
    );
  }

  Future<void> _persistConfig(TopikSessionConfig config) async {
    if (_disposed) {
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsConfigKey, jsonEncode(config.toJson()));
  }

  Future<void> _persistActiveSession() async {
    if (_disposed || !state.examStarted || state.submitted) {
      return;
    }
    final payload = {
      'config': state.config.toJson(),
      'current_index': state.currentIndex,
      'answers': state.answers,
      'remaining_seconds': computeRemainingSeconds(),
      'deadline_epoch_ms': state.deadlineAt?.millisecondsSinceEpoch,
      'is_paused': state.isPaused,
    };
    final prefs = await SharedPreferences.getInstance();
    if (_disposed) {
      return;
    }
    await prefs.setString(_prefsActiveSessionKey, jsonEncode(payload));
    if (_disposed) {
      return;
    }
    state = state.copyWith(hasSavedSession: true);
  }

  Future<void> _clearActiveSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefsActiveSessionKey);
    if (_disposed) {
      return;
    }
    state = state.copyWith(hasSavedSession: false);
  }

  Future<void> _recordAttemptPercent(double percent) async {
    if (_disposed) {
      return;
    }
    final updated = [...state.attemptPercents, percent.clamp(0.0, 100.0)];
    state = state.copyWith(attemptPercents: updated);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _prefsHistoryKey,
      updated.map((v) => v.toStringAsFixed(2)).toList(growable: false),
    );
  }

  int computeRemainingSeconds() {
    if (!state.config.effectiveTimerEnabled) {
      return state.remainingSeconds;
    }
    if (state.isPaused || state.deadlineAt == null) {
      return state.remainingSeconds;
    }
    final diff = state.deadlineAt!.difference(_now()).inSeconds;
    return diff > 0 ? diff : 0;
  }

  void updateConfig(TopikSessionConfig config) {
    state = state.copyWith(
      config: config,
      selectedSection: config.selectedSection,
      clearSection: config.selectedSection == null,
    );
    Future<void>(() => _persistConfig(config));
  }

  Future<void> startConfiguredSession(TopikSessionConfig config) async {
    if (state.isRefreshing) {
      return;
    }
    await _persistConfig(config);
    final questions = await _loadQuestionsForConfig(config);
    if (questions.isEmpty) {
      return;
    }
    final durationSeconds = config.plannedDurationSeconds;
    final deadline = config.effectiveTimerEnabled
        ? _now().add(Duration(seconds: durationSeconds))
        : null;
    state = state.copyWith(
      config: config,
      selectedSection: config.selectedSection,
      clearSection: config.selectedSection == null,
      questions: questions,
      answers: const {},
      currentIndex: 0,
      submitted: false,
      examStarted: true,
      isPaused: false,
      remainingSeconds: durationSeconds,
      deadlineAt: deadline,
      clearDeadline: deadline == null,
      clearWritingSelfScore: true,
      clearEvaluation: true,
    );
    await _persistActiveSession();
  }

  Future<bool> resumeSavedSession() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsActiveSessionKey);
    if (raw == null || raw.isEmpty) {
      return false;
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        return false;
      }
      final configJson = decoded['config'];
      if (configJson is! Map<String, dynamic>) {
        return false;
      }
      final config = TopikSessionConfig.fromJson(configJson);
      final questions = await _loadQuestionsForConfig(config);
      if (questions.isEmpty) {
        return false;
      }
      final rawAnswers = decoded['answers'];
      final answers = <String, int>{};
      if (rawAnswers is Map) {
        for (final entry in rawAnswers.entries) {
          final value = entry.value;
          if (value is num) {
            answers[entry.key.toString()] = value.toInt();
          }
        }
      }
      final savedIndex = ((decoded['current_index'] as num?)?.toInt() ?? 0)
          .clamp(0, questions.length - 1);
      final wasPaused = decoded['is_paused'] as bool? ?? false;
      final savedRemaining = (decoded['remaining_seconds'] as num?)?.toInt() ??
          config.plannedDurationSeconds;
      final deadlineMs = (decoded['deadline_epoch_ms'] as num?)?.toInt();

      DateTime? deadline;
      var remaining = savedRemaining;
      if (config.effectiveTimerEnabled && !wasPaused) {
        if (deadlineMs != null) {
          deadline = DateTime.fromMillisecondsSinceEpoch(deadlineMs);
          final diff = deadline.difference(_now()).inSeconds;
          remaining = diff > 0 ? diff : 0;
        } else {
          deadline = _now().add(Duration(seconds: savedRemaining));
        }
      }

      state = state.copyWith(
        config: config,
        selectedSection: config.selectedSection,
        clearSection: config.selectedSection == null,
        questions: questions,
        answers: answers,
        currentIndex: savedIndex,
        submitted: false,
        examStarted: true,
        isPaused: wasPaused,
        remainingSeconds: remaining,
        deadlineAt: deadline,
        clearDeadline: deadline == null,
        hasSavedSession: true,
        clearEvaluation: true,
      );
      if (config.effectiveTimerEnabled && !wasPaused && remaining == 0) {
        submit();
      }
      return true;
    } on FormatException {
      return false;
    }
  }

  Future<List<TopikQuestion>> _loadQuestionsForConfig(
    TopikSessionConfig config,
  ) async {
    final target = config.tier == TopikExamTier.topik2 ? 4 : 1;
    final limit = config.isSimulation ? null : config.questionCount;
    final random = Random();

    if (config.bookSlug == TopikSessionConfig.allDownloadedBooksSlug) {
      final downloaded = ref
          .read(contentControllerProvider)
          .downloaded
          .values
          .where((meta) => meta.isComplete)
          .toList(growable: false);
      final combined = <TopikQuestion>[];
      final language = ref.read(profileProvider).preferredLanguage;
      final contentCtrl = ref.read(contentControllerProvider.notifier);
      for (final meta in downloaded) {
        final items = await contentCtrl.loadOfflineItems(meta.book.slug);
        final adapted = TopikContentAdapter.adaptBookItems(
          bookSlug: meta.book.slug,
          items: items,
          sectionFilter: config.selectedSection,
          random: random,
          language: language,
        );
        combined.addAll(adapted.questions);
      }
      if (combined.isNotEmpty) {
        combined.shuffle(random);
        if (limit != null && limit > 0 && combined.length > limit) {
          return combined.sublist(0, limit);
        }
        return combined;
      }
    } else if (config.bookSlug != TopikSessionConfig.builtInBookSlug) {
      final language = ref.read(profileProvider).preferredLanguage;
      final items = await ref
          .read(contentControllerProvider.notifier)
          .loadOfflineItems(config.bookSlug);
      final adapted = TopikContentAdapter.adaptBookItems(
        bookSlug: config.bookSlug,
        items: items,
        sectionFilter: config.selectedSection,
        maxQuestions: limit,
        random: random,
        language: language,
      );
      if (adapted.questions.isNotEmpty) {
        return adapted.questions;
      }
    }

    var fallback = TopikCatalog.questionsForTarget(
      target,
      sectionFilter: config.selectedSection,
    ).toList();
    if (config.tier == TopikExamTier.topik1) {
      fallback =
          fallback.where((q) => q.section != TopikSection.writing).toList();
    }
    fallback.shuffle(random);
    if (limit != null && limit > 0 && fallback.length > limit) {
      return fallback.sublist(0, limit);
    }
    return fallback;
  }

  void togglePause() {
    if (!state.examStarted ||
        state.submitted ||
        state.config.isSimulation ||
        !state.config.effectiveTimerEnabled) {
      return;
    }
    if (state.isPaused) {
      final resumedDeadline =
          _now().add(Duration(seconds: state.remainingSeconds));
      state = state.copyWith(
        isPaused: false,
        deadlineAt: resumedDeadline,
      );
    } else {
      final left = computeRemainingSeconds();
      state = state.copyWith(
        isPaused: true,
        remainingSeconds: left,
        clearDeadline: true,
      );
    }
    Future<void>(_persistActiveSession);
  }

  Future<void> saveAndExitSession() async {
    if (state.examStarted && !state.submitted) {
      if (!state.isPaused && state.config.effectiveTimerEnabled) {
        final left = computeRemainingSeconds();
        state = state.copyWith(remainingSeconds: left);
      }
      await _persistActiveSession();
    }
    state = state.copyWith(examStarted: false, currentIndex: 0);
  }

  Future<void> discardAndExitSession() async {
    await _clearActiveSession();
    state = state.copyWith(
      examStarted: false,
      submitted: false,
      currentIndex: 0,
      answers: const {},
      isPaused: false,
      clearDeadline: true,
      clearEvaluation: true,
    );
  }

  void selectSection(TopikSection? section) {
    if (state.isRefreshing) {
      return;
    }
    final filtered = TopikCatalog.questionsForTarget(
      state.targetLevel,
      sectionFilter: section,
    );
    final nextConfig = state.config.copyWith(
      selectedSection: section,
      clearSection: section == null,
    );
    state = state.copyWith(
      config: nextConfig,
      selectedSection: section,
      clearSection: section == null,
      questions: filtered,
      currentIndex: 0,
      answers: const {},
      submitted: false,
      remainingSeconds: TopikSessionState.initialSeconds,
      clearDeadline: true,
      clearEvaluation: true,
    );
  }

  void startExam() {
    if (state.isRefreshing || state.questions.isEmpty) {
      return;
    }
    final deadline = state.config.effectiveTimerEnabled
        ? _now().add(Duration(seconds: state.remainingSeconds))
        : null;
    state = state.copyWith(
      examStarted: true,
      currentIndex: 0,
      isPaused: false,
      deadlineAt: deadline,
      clearDeadline: deadline == null,
    );
  }

  void returnToSetup() {
    state = state.copyWith(
      examStarted: false,
      currentIndex: 0,
      isPaused: false,
      clearDeadline: true,
    );
  }

  void goToQuestion(int index) {
    if (state.questions.isEmpty) {
      return;
    }
    final clamped = index.clamp(0, state.questions.length - 1);
    state = state.copyWith(currentIndex: clamped);
    Future<void>(_persistActiveSession);
  }

  void nextQuestion() => goToQuestion(state.currentIndex + 1);

  void previousQuestion() => goToQuestion(state.currentIndex - 1);

  void selectAnswer(String questionId, int optionIndex) {
    if (state.submitted || state.isRefreshing) {
      return;
    }
    final next = Map<String, int>.from(state.answers)
      ..[questionId] = optionIndex;
    state = state.copyWith(answers: next);
    Future<void>(_persistActiveSession);
  }

  void tickSecond() {
    if (!state.examStarted ||
        state.submitted ||
        state.isRefreshing ||
        state.isPaused ||
        !state.config.effectiveTimerEnabled) {
      return;
    }
    if (state.deadlineAt != null) {
      final left = computeRemainingSeconds();
      if (left != state.remainingSeconds) {
        state = state.copyWith(remainingSeconds: left);
      }
      if (left <= 0) {
        submit();
      }
      return;
    }
    if (state.remainingSeconds > 0) {
      state = state.copyWith(remainingSeconds: state.remainingSeconds - 1);
    }
  }

  void setWritingSelfScoreRange(double minScore, double maxScore) {
    final evaluation = _evaluateCurrent(
      writingMin: minScore,
      writingMax: maxScore,
    );
    state = state.copyWith(
      writingSelfScoreMin: minScore,
      writingSelfScoreMax: maxScore,
      lastEvaluation: evaluation,
    );
  }

  TopikExamEvaluation _evaluateCurrent({
    double? writingMin,
    double? writingMax,
  }) {
    final format = state.config.format;
    final items =
        state.questions.map((q) => q.toScorableItem()).toList(growable: false);
    final presentSections = state.questions.map((q) => q.section).toSet();
    final sectionResults = <TopikSection, TopikSectionScoreResult>{};
    for (final section in presentSections) {
      sectionResults[section] = TopikScoringEngine.scoreSection(
        format: format,
        section: section,
        items: items,
        answers: state.answers,
      );
    }
    return TopikScoringEngine.evaluateExam(
      format: format,
      sectionResults: sectionResults,
      writingSelfScoreMin: writingMin ?? state.writingSelfScoreMin,
      writingSelfScoreMax: writingMax ?? state.writingSelfScoreMax,
    );
  }

  void submit() {
    if (state.submitted || state.isRefreshing) {
      return;
    }
    final evaluation = _evaluateCurrent();
    final totalMax = evaluation.sectionResults.values
        .fold<int>(0, (acc, r) => acc + r.maxScore);
    final percent =
        totalMax > 0 ? (evaluation.totalScoreMin / totalMax) * 100.0 : 0.0;
    state = state.copyWith(
      submitted: true,
      currentIndex: 0,
      isPaused: false,
      clearDeadline: true,
      lastEvaluation: evaluation,
    );
    Future<void>(_clearActiveSession);
    Future<void>(() => _recordAttemptPercent(percent));
    final accountKey = ref.read(progressAccountIdProvider);
    final now = ref.read(topikClockProvider)();
    unawaited(
      ref.read(progressStoreProvider).appendTopikResult(
            accountKey,
            PersistedTopikResult(
              score: evaluation.totalScoreMin.round(),
              maxScore: totalMax,
              tierCode: state.config.tier.code,
              passed: percent >= 60,
              completedAt: now,
            ),
          ),
    );
  }

  Future<void> applyTargetLevel(int level) async {
    if (state.isRefreshing) {
      return;
    }
    state = state.copyWith(isRefreshing: true);
    ref.read(profileProvider.notifier).setTargetTopikLevel(level);
    ref.read(srsProvider.notifier).resetAllCards();
    await Future<void>.delayed(_refreshDelay);
    final nextTier = level >= 3 ? TopikExamTier.topik2 : TopikExamTier.topik1;
    final nextConfig = state.config.copyWith(tier: nextTier);
    state = TopikSessionState(
      targetLevel: level,
      selectedSection: state.selectedSection,
      examStarted: false,
      currentIndex: 0,
      questions: TopikCatalog.questionsForTarget(
        level,
        sectionFilter: state.selectedSection,
      ),
      answers: const {},
      submitted: false,
      remainingSeconds: TopikSessionState.initialSeconds,
      isRefreshing: false,
      resetCount: state.resetCount + 1,
      config: nextConfig,
      isPaused: false,
      hasSavedSession: state.hasSavedSession,
      attemptPercents: state.attemptPercents,
    );
  }
}

final topikSessionProvider =
    NotifierProvider<TopikSessionController, TopikSessionState>(
  TopikSessionController.new,
);
