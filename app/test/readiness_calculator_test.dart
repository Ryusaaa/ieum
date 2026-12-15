import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/domain/readiness_calculator.dart';

void main() {
  test('computes TOPIK readiness percent within 0..100', () {
    expect(
      ReadinessCalculator.computePercent(
          masteredCards: 0, totalCards: 0, avgTopikScore: 0),
      0,
    );
    expect(
      ReadinessCalculator.computePercent(
          masteredCards: 5, totalCards: 10, avgTopikScore: 80),
      65,
    );
    expect(
      ReadinessCalculator.computePercent(
          masteredCards: 10, totalCards: 10, avgTopikScore: 100),
      100,
    );
  });
}
