import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/domain/topik_session.dart';

void main() {
  test('scores answered TOPIK sample questions accurately', () {
    final questions = TopikCatalog.sampleQuestions;
    final answers = {
      'q-r1': 0,
      'q-l1': 1,
      'q-w1': 2,
    };
    expect(TopikCatalog.scoreAnswers(questions, answers), 2);
  });
}
