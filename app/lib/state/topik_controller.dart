import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ieum_app/domain/topik_session.dart';
import 'package:ieum_app/state/session_controller.dart';
import 'package:ieum_app/state/srs_controller.dart';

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
    );
  }
}

class TopikSessionController extends Notifier<TopikSessionState> {
  static const Duration _refreshDelay = Duration(milliseconds: 520);

  @override
  TopikSessionState build() {
    final target = ref.read(profileProvider).targetTopikLevel;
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
    state = state.copyWith(
      selectedSection: section,
      clearSection: section == null,
      questions: filtered,
      currentIndex: 0,
      answers: const {},
      submitted: false,
      remainingSeconds: TopikSessionState.initialSeconds,
    );
  }

  void startExam() {
    if (state.isRefreshing || state.questions.isEmpty) {
      return;
    }
    state = state.copyWith(
      examStarted: true,
      currentIndex: 0,
    );
  }

  void returnToSetup() {
    state = state.copyWith(
      examStarted: false,
      currentIndex: 0,
    );
  }

  void goToQuestion(int index) {
    if (state.questions.isEmpty) {
      return;
    }
    final clamped = index.clamp(0, state.questions.length - 1);
    state = state.copyWith(currentIndex: clamped);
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
  }

  void tickSecond() {
    if (state.examStarted &&
        state.remainingSeconds > 0 &&
        !state.submitted &&
        !state.isRefreshing) {
      state = state.copyWith(remainingSeconds: state.remainingSeconds - 1);
    }
  }

  void submit() {
    if (state.submitted || state.isRefreshing) {
      return;
    }
    state = state.copyWith(submitted: true, currentIndex: 0);
  }

  Future<void> applyTargetLevel(int level) async {
    if (state.isRefreshing) {
      return;
    }
    state = state.copyWith(isRefreshing: true);
    ref.read(profileProvider.notifier).setTargetTopikLevel(level);
    ref.read(srsProvider.notifier).resetAllCards();
    await Future<void>.delayed(_refreshDelay);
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
    );
  }
}

final topikSessionProvider =
    NotifierProvider<TopikSessionController, TopikSessionState>(
  TopikSessionController.new,
);
