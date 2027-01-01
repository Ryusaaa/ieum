import 'package:ieum_app/domain/sm2_scheduler.dart';

enum ReviewItemKind { vocab, hangul, grammar }

enum ReviewLastResult { none, pass, fail }

class ReviewItem {
  const ReviewItem({
    required this.id,
    required this.kind,
    required this.srsState,
    this.lapses = 0,
    this.lastResult = ReviewLastResult.none,
    this.title = '',
    this.prompt = '',
    this.answer = '',
    this.options = const [],
    this.correctIndex = 0,
  });

  final String id;
  final ReviewItemKind kind;
  final SrsCardState srsState;
  final int lapses;
  final ReviewLastResult lastResult;
  final String title;
  final String prompt;
  final String answer;
  final List<String> options;
  final int correctIndex;

  bool isDueAt(DateTime now) => !now.toUtc().isBefore(srsState.dueAt.toUtc());

  bool get isWeak => lapses > 0 || lastResult == ReviewLastResult.fail;

  ReviewItem copyWith({
    SrsCardState? srsState,
    int? lapses,
    ReviewLastResult? lastResult,
  }) {
    return ReviewItem(
      id: id,
      kind: kind,
      srsState: srsState ?? this.srsState,
      lapses: lapses ?? this.lapses,
      lastResult: lastResult ?? this.lastResult,
      title: title,
      prompt: prompt,
      answer: answer,
      options: options,
      correctIndex: correctIndex,
    );
  }
}
