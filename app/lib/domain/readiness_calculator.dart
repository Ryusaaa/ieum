class ReadinessCalculator {
  ReadinessCalculator._();

  static int computePercent({
    required int masteredCards,
    required int totalCards,
    required int avgTopikScore,
  }) {
    final vocabRatio = totalCards > 0 ? (masteredCards * 100) ~/ totalCards : 0;
    final raw = (vocabRatio + avgTopikScore) ~/ 2;
    return raw.clamp(0, 100);
  }
}
