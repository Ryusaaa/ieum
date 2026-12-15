enum SyllableMatchRating { good, fair, retry }

class SyllableScoreResult {
  const SyllableScoreResult({
    required this.syllable,
    required this.rating,
  });

  final String syllable;
  final SyllableMatchRating rating;
}

class PronunciationEvaluation {
  const PronunciationEvaluation({
    required this.percent,
    required this.syllables,
  });

  final int percent;
  final List<SyllableScoreResult> syllables;
}

class PronunciationScorer {
  PronunciationScorer._();

  static PronunciationEvaluation evaluate({
    required String target,
    required String recognized,
  }) {
    final cleanTarget = target.replaceAll(RegExp(r'\s+'), '');
    final cleanRec = recognized.replaceAll(RegExp(r'\s+'), '');
    if (cleanTarget.isEmpty) {
      return const PronunciationEvaluation(percent: 0, syllables: []);
    }

    final targetChars = cleanTarget.runes.map(String.fromCharCode).toList();
    final recChars = cleanRec.runes.map(String.fromCharCode).toList();
    final results = <SyllableScoreResult>[];
    var points = 0;

    for (var i = 0; i < targetChars.length; i++) {
      final expected = targetChars[i];
      if (i < recChars.length && recChars[i] == expected) {
        points += 2;
        results.add(
          SyllableScoreResult(
            syllable: expected,
            rating: SyllableMatchRating.good,
          ),
        );
      } else if (recChars.contains(expected) ||
          _sharesInitialConsonant(expected, recChars, i)) {
        points += 1;
        results.add(
          SyllableScoreResult(
            syllable: expected,
            rating: SyllableMatchRating.fair,
          ),
        );
      } else {
        results.add(
          SyllableScoreResult(
            syllable: expected,
            rating: SyllableMatchRating.retry,
          ),
        );
      }
    }

    final maxPoints = targetChars.length * 2;
    final pct = ((points * 100) ~/ maxPoints).clamp(0, 100);
    return PronunciationEvaluation(percent: pct, syllables: results);
  }

  static bool _sharesInitialConsonant(
    String expected,
    List<String> recChars,
    int index,
  ) {
    if (index >= recChars.length) {
      return false;
    }
    final a = expected.runes.first;
    final b = recChars[index].runes.first;
    if (a < 0xAC00 || a > 0xD7A3 || b < 0xAC00 || b > 0xD7A3) {
      return false;
    }
    final choA = (a - 0xAC00) ~/ 588;
    final choB = (b - 0xAC00) ~/ 588;
    return choA == choB;
  }
}
