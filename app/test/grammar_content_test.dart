import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/domain/grammar_content.dart';

void main() {
  test(
      'grammar_v1.json is valid with unique IDs, >=4 examples, and unique options',
      () {
    final file = File('assets/learning/grammar_v1.json');
    expect(file.existsSync(), isTrue);

    final bundle = GrammarContentRepository.parseJson(file.readAsStringSync());
    expect(bundle.status, 'Proposed');
    expect(bundle.categories, isNotEmpty);

    final partikel = bundle.byId('partikel');
    expect(partikel, isNotNull);
    expect(partikel!.patterns.length, greaterThanOrEqualTo(7));

    final patternIds = <String>{};
    final questionIds = <String>{};

    for (final cat in bundle.categories) {
      expect(cat.allQuestions.length, greaterThanOrEqualTo(10));
      for (final p in cat.patterns) {
        expect(patternIds.add(p.id), isTrue,
            reason: 'Duplicate pattern ${p.id}');
        expect(p.ruleId, isNotEmpty);
        expect(p.ruleEn, isNotEmpty);
        expect(p.ruleKo, isNotEmpty);
        expect(
          p.examples.length,
          greaterThanOrEqualTo(4),
          reason: '${p.id} must have >=4 examples',
        );
        for (final ex in p.examples) {
          expect(ex.ko, isNotEmpty);
          expect(ex.idText, isNotEmpty);
          expect(ex.en, isNotEmpty);
        }
        for (final q in p.questions) {
          expect(
            questionIds.add(q.id),
            isTrue,
            reason: 'Duplicate question ${q.id}',
          );
          expect(q.options.length, greaterThanOrEqualTo(3));
          expect(
            q.options.toSet().length,
            q.options.length,
            reason: '${q.id} has duplicate options',
          );
          expect(q.correctIndex, inInclusiveRange(0, q.options.length - 1));
          expect(q.hintId, isNotEmpty);
          expect(q.hintEn, isNotEmpty);
          expect(q.hintKo, isNotEmpty);
        }
      }
    }
  });
}
