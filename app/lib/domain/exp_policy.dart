enum ExpAwardEvent {
  srsReviewGood,
  quizCorrect,
  grammarDrillCorrect,
  hangulStrokeComplete,
  dailyQuestClaim,
}

class ExpPolicy {
  ExpPolicy._();

  static int expFor(ExpAwardEvent event) {
    return switch (event) {
      ExpAwardEvent.srsReviewGood => 10,
      ExpAwardEvent.quizCorrect => 0,
      ExpAwardEvent.grammarDrillCorrect => 5,
      ExpAwardEvent.hangulStrokeComplete => 5,
      ExpAwardEvent.dailyQuestClaim => 25,
    };
  }

  static bool showExpInPracticePopup(ExpAwardEvent event) {
    return false;
  }
}
