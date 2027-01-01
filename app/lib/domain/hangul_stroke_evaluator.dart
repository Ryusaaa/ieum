import 'dart:math' as math;
import 'dart:ui';

enum HangulStrokeFeedbackCode {
  passed,
  tooShort,
  lowCoverage,
  lowPrecision,
  wrongStrokeOrder,
}

class HangulStrokeEvaluation {
  const HangulStrokeEvaluation({
    required this.passed,
    required this.totalScore,
    required this.coverageScore,
    required this.precisionScore,
    required this.strokeScore,
    required this.feedbackCode,
  });

  final bool passed;
  final int totalScore;
  final int coverageScore;
  final int precisionScore;
  final int strokeScore;
  final HangulStrokeFeedbackCode feedbackCode;
}

class _TemplateStroke {
  const _TemplateStroke(this.points, {this.isLoop = false});

  final List<Offset> points;
  final bool isLoop;
}

class HangulStrokeEvaluator {
  HangulStrokeEvaluator._();

  static const int resamplePoints = 32;
  static const double tolerance = 0.10;
  static const double minLengthRatio = 0.30;
  static const int passTotal = 70;
  static const int passCoverage = 60;
  static const int passPrecision = 60;

  static const int _hangulBase = 0xAC00;
  static const int _hangulEnd = 0xD7A3;
  static const int _medialCount = 21;
  static const int _finalCount = 28;

  static const List<String> _initials = [
    'ㄱ',
    'ㄲ',
    'ㄴ',
    'ㄷ',
    'ㄸ',
    'ㄹ',
    'ㅁ',
    'ㅂ',
    'ㅃ',
    'ㅅ',
    'ㅆ',
    'ㅇ',
    'ㅈ',
    'ㅉ',
    'ㅊ',
    'ㅋ',
    'ㅌ',
    'ㅍ',
    'ㅎ',
  ];

  static const List<String> _medials = [
    'ㅏ',
    'ㅐ',
    'ㅑ',
    'ㅒ',
    'ㅓ',
    'ㅔ',
    'ㅕ',
    'ㅖ',
    'ㅗ',
    'ㅘ',
    'ㅙ',
    'ㅚ',
    'ㅛ',
    'ㅜ',
    'ㅝ',
    'ㅞ',
    'ㅟ',
    'ㅠ',
    'ㅡ',
    'ㅢ',
    'ㅣ',
  ];

  static const List<String> _finals = [
    '',
    'ㄱ',
    'ㄲ',
    'ㄳ',
    'ㄴ',
    'ㄵ',
    'ㄶ',
    'ㄷ',
    'ㄹ',
    'ㄺ',
    'ㄻ',
    'ㄼ',
    'ㄽ',
    'ㄾ',
    'ㄿ',
    'ㅀ',
    'ㅁ',
    'ㅂ',
    'ㅄ',
    'ㅅ',
    'ㅆ',
    'ㅇ',
    'ㅈ',
    'ㅊ',
    'ㅋ',
    'ㅌ',
    'ㅍ',
    'ㅎ',
  ];

  static const Set<int> _horizontalVowels = {8, 12, 13, 17, 18};
  static const Set<int> _compoundVowels = {9, 10, 11, 14, 15, 16, 19};

  static const Map<String, List<String>> _doubleFinals = {
    'ㄳ': ['ㄱ', 'ㅅ'],
    'ㄵ': ['ㄴ', 'ㅈ'],
    'ㄶ': ['ㄴ', 'ㅎ'],
    'ㄺ': ['ㄹ', 'ㄱ'],
    'ㄻ': ['ㄹ', 'ㅁ'],
    'ㄼ': ['ㄹ', 'ㅂ'],
    'ㄽ': ['ㄹ', 'ㅅ'],
    'ㄾ': ['ㄹ', 'ㅌ'],
    'ㄿ': ['ㄹ', 'ㅍ'],
    'ㅀ': ['ㄹ', 'ㅎ'],
    'ㅄ': ['ㅂ', 'ㅅ'],
  };

  static List<Offset> _circlePoints(Offset center, double radius) {
    const steps = 16;
    return [
      for (var i = 0; i <= steps; i++)
        Offset(
          center.dx + radius * math.cos(-math.pi / 2 + 2 * math.pi * i / steps),
          center.dy + radius * math.sin(-math.pi / 2 + 2 * math.pi * i / steps),
        ),
    ];
  }

  static List<_TemplateStroke> _shift(
    List<_TemplateStroke> strokes,
    Rect target,
  ) {
    return [
      for (final s in strokes)
        _TemplateStroke(
          [
            for (final p in s.points)
              Offset(
                target.left + p.dx * target.width,
                target.top + p.dy * target.height,
              ),
          ],
          isLoop: s.isLoop,
        ),
    ];
  }

  static List<_TemplateStroke> _doubleCluster(List<_TemplateStroke> base) {
    return [
      ..._shift(base, const Rect.fromLTWH(0.05, 0.08, 0.42, 0.84)),
      ..._shift(base, const Rect.fromLTWH(0.53, 0.08, 0.42, 0.84)),
    ];
  }

  static final Map<String, List<_TemplateStroke>> _jamoTemplates = {
    'ㄱ': const [
      _TemplateStroke([
        Offset(0.18, 0.20),
        Offset(0.82, 0.20),
        Offset(0.82, 0.84),
      ]),
    ],
    'ㄴ': const [
      _TemplateStroke([
        Offset(0.22, 0.16),
        Offset(0.22, 0.82),
        Offset(0.84, 0.82),
      ]),
    ],
    'ㄷ': const [
      _TemplateStroke([Offset(0.20, 0.20), Offset(0.80, 0.20)]),
      _TemplateStroke([
        Offset(0.20, 0.20),
        Offset(0.20, 0.82),
        Offset(0.82, 0.82),
      ]),
    ],
    'ㄹ': const [
      _TemplateStroke([
        Offset(0.20, 0.16),
        Offset(0.80, 0.16),
        Offset(0.80, 0.48),
      ]),
      _TemplateStroke([Offset(0.20, 0.48), Offset(0.80, 0.48)]),
      _TemplateStroke([
        Offset(0.20, 0.48),
        Offset(0.20, 0.84),
        Offset(0.82, 0.84),
      ]),
    ],
    'ㅁ': const [
      _TemplateStroke([Offset(0.22, 0.20), Offset(0.22, 0.82)]),
      _TemplateStroke([
        Offset(0.22, 0.20),
        Offset(0.78, 0.20),
        Offset(0.78, 0.82),
      ]),
      _TemplateStroke([Offset(0.22, 0.82), Offset(0.78, 0.82)]),
    ],
    'ㅂ': const [
      _TemplateStroke([Offset(0.24, 0.16), Offset(0.24, 0.84)]),
      _TemplateStroke([Offset(0.76, 0.16), Offset(0.76, 0.84)]),
      _TemplateStroke([Offset(0.24, 0.50), Offset(0.76, 0.50)]),
      _TemplateStroke([Offset(0.24, 0.84), Offset(0.76, 0.84)]),
    ],
    'ㅅ': const [
      _TemplateStroke([Offset(0.50, 0.16), Offset(0.20, 0.84)]),
      _TemplateStroke([Offset(0.50, 0.40), Offset(0.82, 0.84)]),
    ],
    'ㅇ': [
      _TemplateStroke(_circlePoints(const Offset(0.50, 0.50), 0.34),
          isLoop: true),
    ],
    'ㅈ': const [
      _TemplateStroke([
        Offset(0.20, 0.22),
        Offset(0.80, 0.22),
        Offset(0.22, 0.84),
      ]),
      _TemplateStroke([Offset(0.50, 0.46), Offset(0.80, 0.84)]),
    ],
    'ㅊ': const [
      _TemplateStroke([Offset(0.50, 0.10), Offset(0.50, 0.22)]),
      _TemplateStroke([
        Offset(0.20, 0.30),
        Offset(0.80, 0.30),
        Offset(0.22, 0.86),
      ]),
      _TemplateStroke([Offset(0.50, 0.52), Offset(0.80, 0.86)]),
    ],
    'ㅋ': const [
      _TemplateStroke([
        Offset(0.18, 0.18),
        Offset(0.82, 0.18),
        Offset(0.82, 0.84),
      ]),
      _TemplateStroke([Offset(0.20, 0.50), Offset(0.82, 0.50)]),
    ],
    'ㅌ': const [
      _TemplateStroke([Offset(0.22, 0.18), Offset(0.80, 0.18)]),
      _TemplateStroke([Offset(0.22, 0.50), Offset(0.76, 0.50)]),
      _TemplateStroke([
        Offset(0.22, 0.18),
        Offset(0.22, 0.84),
        Offset(0.82, 0.84),
      ]),
    ],
    'ㅍ': const [
      _TemplateStroke([Offset(0.18, 0.20), Offset(0.82, 0.20)]),
      _TemplateStroke([Offset(0.36, 0.20), Offset(0.36, 0.82)]),
      _TemplateStroke([Offset(0.64, 0.20), Offset(0.64, 0.82)]),
      _TemplateStroke([Offset(0.18, 0.82), Offset(0.82, 0.82)]),
    ],
    'ㅎ': [
      const _TemplateStroke([Offset(0.50, 0.10), Offset(0.50, 0.22)]),
      const _TemplateStroke([Offset(0.18, 0.28), Offset(0.82, 0.28)]),
      _TemplateStroke(_circlePoints(const Offset(0.50, 0.64), 0.24),
          isLoop: true),
    ],
    'ㅏ': const [
      _TemplateStroke([Offset(0.36, 0.12), Offset(0.36, 0.88)]),
      _TemplateStroke([Offset(0.36, 0.50), Offset(0.78, 0.50)]),
    ],
    'ㅑ': const [
      _TemplateStroke([Offset(0.36, 0.12), Offset(0.36, 0.88)]),
      _TemplateStroke([Offset(0.36, 0.36), Offset(0.78, 0.36)]),
      _TemplateStroke([Offset(0.36, 0.64), Offset(0.78, 0.64)]),
    ],
    'ㅓ': const [
      _TemplateStroke([Offset(0.22, 0.50), Offset(0.64, 0.50)]),
      _TemplateStroke([Offset(0.64, 0.12), Offset(0.64, 0.88)]),
    ],
    'ㅕ': const [
      _TemplateStroke([Offset(0.22, 0.36), Offset(0.64, 0.36)]),
      _TemplateStroke([Offset(0.22, 0.64), Offset(0.64, 0.64)]),
      _TemplateStroke([Offset(0.64, 0.12), Offset(0.64, 0.88)]),
    ],
    'ㅗ': const [
      _TemplateStroke([Offset(0.50, 0.22), Offset(0.50, 0.64)]),
      _TemplateStroke([Offset(0.14, 0.64), Offset(0.86, 0.64)]),
    ],
    'ㅛ': const [
      _TemplateStroke([Offset(0.36, 0.22), Offset(0.36, 0.64)]),
      _TemplateStroke([Offset(0.64, 0.22), Offset(0.64, 0.64)]),
      _TemplateStroke([Offset(0.14, 0.64), Offset(0.86, 0.64)]),
    ],
    'ㅜ': const [
      _TemplateStroke([Offset(0.14, 0.36), Offset(0.86, 0.36)]),
      _TemplateStroke([Offset(0.50, 0.36), Offset(0.50, 0.78)]),
    ],
    'ㅠ': const [
      _TemplateStroke([Offset(0.14, 0.36), Offset(0.86, 0.36)]),
      _TemplateStroke([Offset(0.36, 0.36), Offset(0.36, 0.78)]),
      _TemplateStroke([Offset(0.64, 0.36), Offset(0.64, 0.78)]),
    ],
    'ㅡ': const [
      _TemplateStroke([Offset(0.14, 0.50), Offset(0.86, 0.50)]),
    ],
    'ㅣ': const [
      _TemplateStroke([Offset(0.50, 0.12), Offset(0.50, 0.88)]),
    ],
    'ㅐ': const [
      _TemplateStroke([Offset(0.28, 0.12), Offset(0.28, 0.88)]),
      _TemplateStroke([Offset(0.28, 0.50), Offset(0.64, 0.50)]),
      _TemplateStroke([Offset(0.70, 0.12), Offset(0.70, 0.88)]),
    ],
    'ㅒ': const [
      _TemplateStroke([Offset(0.26, 0.12), Offset(0.26, 0.88)]),
      _TemplateStroke([Offset(0.26, 0.36), Offset(0.62, 0.36)]),
      _TemplateStroke([Offset(0.26, 0.64), Offset(0.62, 0.64)]),
      _TemplateStroke([Offset(0.72, 0.12), Offset(0.72, 0.88)]),
    ],
    'ㅔ': const [
      _TemplateStroke([Offset(0.20, 0.50), Offset(0.50, 0.50)]),
      _TemplateStroke([Offset(0.50, 0.12), Offset(0.50, 0.88)]),
      _TemplateStroke([Offset(0.74, 0.12), Offset(0.74, 0.88)]),
    ],
    'ㅖ': const [
      _TemplateStroke([Offset(0.18, 0.36), Offset(0.48, 0.36)]),
      _TemplateStroke([Offset(0.18, 0.64), Offset(0.48, 0.64)]),
      _TemplateStroke([Offset(0.48, 0.12), Offset(0.48, 0.88)]),
      _TemplateStroke([Offset(0.74, 0.12), Offset(0.74, 0.88)]),
    ],
    'ㅘ': const [
      _TemplateStroke([Offset(0.36, 0.24), Offset(0.36, 0.64)]),
      _TemplateStroke([Offset(0.14, 0.64), Offset(0.58, 0.64)]),
      _TemplateStroke([Offset(0.68, 0.12), Offset(0.68, 0.88)]),
      _TemplateStroke([Offset(0.68, 0.50), Offset(0.90, 0.50)]),
    ],
    'ㅙ': const [
      _TemplateStroke([Offset(0.32, 0.24), Offset(0.32, 0.64)]),
      _TemplateStroke([Offset(0.12, 0.64), Offset(0.52, 0.64)]),
      _TemplateStroke([Offset(0.60, 0.12), Offset(0.60, 0.88)]),
      _TemplateStroke([Offset(0.60, 0.50), Offset(0.78, 0.50)]),
      _TemplateStroke([Offset(0.84, 0.12), Offset(0.84, 0.88)]),
    ],
    'ㅚ': const [
      _TemplateStroke([Offset(0.36, 0.24), Offset(0.36, 0.64)]),
      _TemplateStroke([Offset(0.14, 0.64), Offset(0.58, 0.64)]),
      _TemplateStroke([Offset(0.74, 0.12), Offset(0.74, 0.88)]),
    ],
    'ㅝ': const [
      _TemplateStroke([Offset(0.14, 0.36), Offset(0.56, 0.36)]),
      _TemplateStroke([Offset(0.35, 0.36), Offset(0.35, 0.78)]),
      _TemplateStroke([Offset(0.58, 0.50), Offset(0.76, 0.50)]),
      _TemplateStroke([Offset(0.76, 0.12), Offset(0.76, 0.88)]),
    ],
    'ㅞ': const [
      _TemplateStroke([Offset(0.12, 0.36), Offset(0.48, 0.36)]),
      _TemplateStroke([Offset(0.30, 0.36), Offset(0.30, 0.78)]),
      _TemplateStroke([Offset(0.48, 0.50), Offset(0.66, 0.50)]),
      _TemplateStroke([Offset(0.66, 0.12), Offset(0.66, 0.88)]),
      _TemplateStroke([Offset(0.84, 0.12), Offset(0.84, 0.88)]),
    ],
    'ㅟ': const [
      _TemplateStroke([Offset(0.14, 0.36), Offset(0.58, 0.36)]),
      _TemplateStroke([Offset(0.36, 0.36), Offset(0.36, 0.78)]),
      _TemplateStroke([Offset(0.74, 0.12), Offset(0.74, 0.88)]),
    ],
    'ㅢ': const [
      _TemplateStroke([Offset(0.14, 0.52), Offset(0.64, 0.52)]),
      _TemplateStroke([Offset(0.74, 0.12), Offset(0.74, 0.88)]),
    ],
  };

  static List<_TemplateStroke> _jamoStrokes(String jamo) {
    final direct = _jamoTemplates[jamo];
    if (direct != null) {
      return direct;
    }
    return switch (jamo) {
      'ㄲ' => _doubleCluster(_jamoTemplates['ㄱ']!),
      'ㄸ' => _doubleCluster(_jamoTemplates['ㄷ']!),
      'ㅃ' => _doubleCluster(_jamoTemplates['ㅂ']!),
      'ㅆ' => _doubleCluster(_jamoTemplates['ㅅ']!),
      'ㅉ' => _doubleCluster(_jamoTemplates['ㅈ']!),
      _ => const [],
    };
  }

  static List<_TemplateStroke> _composeFinalStrokes(String jamo, Rect target) {
    final pair = _doubleFinals[jamo];
    if (pair == null) {
      return _shift(_jamoStrokes(jamo), target);
    }
    final left = Rect.fromLTWH(
      target.left,
      target.top,
      target.width * 0.48,
      target.height,
    );
    final right = Rect.fromLTWH(
      target.left + target.width * 0.52,
      target.top,
      target.width * 0.48,
      target.height,
    );
    return [
      ..._shift(_jamoStrokes(pair[0]), left),
      ..._shift(_jamoStrokes(pair[1]), right),
    ];
  }

  static List<_TemplateStroke> _resolveTemplate(String glyph) {
    if (glyph.isEmpty) {
      return const [];
    }
    final direct = _jamoStrokes(glyph);
    if (direct.isNotEmpty) {
      return direct;
    }
    final code = glyph.codeUnitAt(0);
    if (code < _hangulBase || code > _hangulEnd) {
      return const [];
    }
    final offset = code - _hangulBase;
    final initialIdx = offset ~/ (_medialCount * _finalCount);
    final medialIdx = (offset ~/ _finalCount) % _medialCount;
    final finalIdx = offset % _finalCount;

    final hasFinal = finalIdx > 0;
    final initialGlyph = _initials[initialIdx];
    final medialGlyph = _medials[medialIdx];
    final finalGlyph = _finals[finalIdx];

    final Rect initialRect;
    final Rect medialRect;
    final Rect? finalRect;

    if (_horizontalVowels.contains(medialIdx)) {
      initialRect = hasFinal
          ? const Rect.fromLTWH(0.18, 0.06, 0.64, 0.30)
          : const Rect.fromLTWH(0.18, 0.10, 0.64, 0.42);
      medialRect = hasFinal
          ? const Rect.fromLTWH(0.12, 0.36, 0.76, 0.24)
          : const Rect.fromLTWH(0.12, 0.52, 0.76, 0.36);
      finalRect = hasFinal ? const Rect.fromLTWH(0.18, 0.62, 0.64, 0.32) : null;
    } else if (_compoundVowels.contains(medialIdx)) {
      initialRect = hasFinal
          ? const Rect.fromLTWH(0.12, 0.08, 0.42, 0.34)
          : const Rect.fromLTWH(0.12, 0.12, 0.44, 0.44);
      medialRect = hasFinal
          ? const Rect.fromLTWH(0.10, 0.12, 0.80, 0.48)
          : const Rect.fromLTWH(0.10, 0.14, 0.80, 0.72);
      finalRect = hasFinal ? const Rect.fromLTWH(0.18, 0.62, 0.64, 0.32) : null;
    } else {
      initialRect = hasFinal
          ? const Rect.fromLTWH(0.10, 0.10, 0.42, 0.46)
          : const Rect.fromLTWH(0.08, 0.12, 0.46, 0.74);
      medialRect = hasFinal
          ? const Rect.fromLTWH(0.54, 0.08, 0.36, 0.50)
          : const Rect.fromLTWH(0.54, 0.10, 0.38, 0.80);
      finalRect = hasFinal ? const Rect.fromLTWH(0.16, 0.60, 0.68, 0.32) : null;
    }

    return [
      ..._shift(_jamoStrokes(initialGlyph), initialRect),
      ..._shift(_jamoStrokes(medialGlyph), medialRect),
      if (finalRect != null) ..._composeFinalStrokes(finalGlyph, finalRect),
    ];
  }

  static List<List<Offset>> templateForGlyph(String glyph) {
    return [for (final s in _resolveTemplate(glyph)) s.points];
  }

  static HangulStrokeEvaluation evaluate({
    required String glyph,
    required List<List<Offset>> strokes,
    required Size boardSize,
  }) {
    final template = _resolveTemplate(glyph);
    final validStrokes = [
      for (final s in strokes)
        if (s.length >= 2) s,
    ];
    if (template.isEmpty || validStrokes.isEmpty) {
      return const HangulStrokeEvaluation(
        passed: false,
        totalScore: 0,
        coverageScore: 0,
        precisionScore: 0,
        strokeScore: 0,
        feedbackCode: HangulStrokeFeedbackCode.tooShort,
      );
    }

    final minBoardDim =
        math.max(1.0, math.min(boardSize.width, boardSize.height));
    var totalUserLen = 0.0;
    for (final s in validStrokes) {
      totalUserLen += _polylineLength(s);
    }
    if (totalUserLen < minBoardDim * minLengthRatio) {
      return const HangulStrokeEvaluation(
        passed: false,
        totalScore: 0,
        coverageScore: 0,
        precisionScore: 0,
        strokeScore: 0,
        feedbackCode: HangulStrokeFeedbackCode.tooShort,
      );
    }

    final resampledTemplate = [
      for (final s in template) _resample(s.points, resamplePoints),
    ];
    final resampledUser = [
      for (final s in validStrokes) _resample(s, resamplePoints),
    ];

    final normTemplate = _normalizeStrokes(resampledTemplate);
    final normUser = _normalizeStrokes(resampledUser);

    final templatePoints = [for (final s in normTemplate) ...s];
    final userPoints = [for (final s in normUser) ...s];

    final coverage = _coverageFraction(templatePoints, userPoints) * 100.0;
    final precision = _coverageFraction(userPoints, templatePoints) * 100.0;
    final strokeScore = _strokeOrderScore(
      template: template,
      normTemplate: normTemplate,
      normUser: normUser,
    );

    final coverageScore = coverage.round().clamp(0, 100);
    final precisionScore = precision.round().clamp(0, 100);
    final roundedStroke = strokeScore.round().clamp(0, 100);
    final totalScore =
        (0.40 * coverageScore + 0.35 * precisionScore + 0.25 * roundedStroke)
            .round()
            .clamp(0, 100);

    final passed = totalScore >= passTotal &&
        coverageScore >= passCoverage &&
        precisionScore >= passPrecision;

    final feedbackCode = _pickFeedback(
      passed: passed,
      coverageScore: coverageScore,
      precisionScore: precisionScore,
      strokeScore: roundedStroke,
    );

    return HangulStrokeEvaluation(
      passed: passed,
      totalScore: totalScore,
      coverageScore: coverageScore,
      precisionScore: precisionScore,
      strokeScore: roundedStroke,
      feedbackCode: feedbackCode,
    );
  }

  static HangulStrokeFeedbackCode _pickFeedback({
    required bool passed,
    required int coverageScore,
    required int precisionScore,
    required int strokeScore,
  }) {
    if (passed) {
      return HangulStrokeFeedbackCode.passed;
    }
    if (precisionScore < passPrecision && precisionScore <= coverageScore) {
      return HangulStrokeFeedbackCode.lowPrecision;
    }
    if (coverageScore < passCoverage) {
      return HangulStrokeFeedbackCode.lowCoverage;
    }
    if (strokeScore < passTotal) {
      return HangulStrokeFeedbackCode.wrongStrokeOrder;
    }
    return HangulStrokeFeedbackCode.lowCoverage;
  }

  static double _polylineLength(List<Offset> points) {
    var sum = 0.0;
    for (var i = 1; i < points.length; i++) {
      sum += (points[i] - points[i - 1]).distance;
    }
    return sum;
  }

  static List<Offset> _resample(List<Offset> points, int count) {
    if (points.length <= 1) {
      return List<Offset>.filled(count, points.first);
    }
    final total = _polylineLength(points);
    if (total <= 1e-6) {
      return List<Offset>.filled(count, points.first);
    }
    final step = total / (count - 1);
    final out = <Offset>[points.first];
    var accumulated = 0.0;
    var prev = points.first;
    var idx = 1;
    while (idx < points.length && out.length < count) {
      final curr = points[idx];
      final seg = (curr - prev).distance;
      if (accumulated + seg >= step) {
        final t = (step - accumulated) / seg;
        final interpolated = Offset(
          prev.dx + t * (curr.dx - prev.dx),
          prev.dy + t * (curr.dy - prev.dy),
        );
        out.add(interpolated);
        prev = interpolated;
        accumulated = 0.0;
      } else {
        accumulated += seg;
        prev = curr;
        idx++;
      }
    }
    while (out.length < count) {
      out.add(points.last);
    }
    return out;
  }

  static List<List<Offset>> _normalizeStrokes(List<List<Offset>> strokes) {
    var minX = double.infinity;
    var minY = double.infinity;
    var maxX = double.negativeInfinity;
    var maxY = double.negativeInfinity;
    for (final s in strokes) {
      for (final p in s) {
        if (p.dx < minX) minX = p.dx;
        if (p.dy < minY) minY = p.dy;
        if (p.dx > maxX) maxX = p.dx;
        if (p.dy > maxY) maxY = p.dy;
      }
    }
    final span = math.max(1e-4, math.max(maxX - minX, maxY - minY));
    final cx = (minX + maxX) * 0.5;
    final cy = (minY + maxY) * 0.5;
    return [
      for (final s in strokes)
        [
          for (final p in s)
            Offset(
              0.5 + (p.dx - cx) / span,
              0.5 + (p.dy - cy) / span,
            ),
        ],
    ];
  }

  static double _coverageFraction(List<Offset> source, List<Offset> target) {
    if (source.isEmpty || target.isEmpty) {
      return 0.0;
    }
    const tolSq = tolerance * tolerance;
    var matched = 0;
    for (final p in source) {
      var found = false;
      for (final q in target) {
        final dx = p.dx - q.dx;
        final dy = p.dy - q.dy;
        if (dx * dx + dy * dy <= tolSq) {
          found = true;
          break;
        }
      }
      if (found) {
        matched++;
      }
    }
    return matched / source.length;
  }

  static double _strokeOrderScore({
    required List<_TemplateStroke> template,
    required List<List<Offset>> normTemplate,
    required List<List<Offset>> normUser,
  }) {
    final tCount = normTemplate.length;
    final uCount = normUser.length;
    final countDiff = (uCount - tCount).abs();
    final countScore = math.max(0.0, 100.0 - countDiff * 35.0);

    final pairs = math.min(tCount, uCount);
    final maxCount = math.max(tCount, uCount);
    if (pairs == 0 || maxCount == 0) {
      return countScore * 0.5;
    }
    var dirSum = 0.0;
    for (var i = 0; i < pairs; i++) {
      final forward = _directionSimilarity(normTemplate[i], normUser[i]);
      if (template[i].isLoop) {
        final reverse = _directionSimilarity(
          normTemplate[i].reversed.toList(),
          normUser[i],
        );
        dirSum += math.max(forward, reverse);
      } else {
        dirSum += forward;
      }
    }
    final dirScore = (dirSum / maxCount) * 100.0;
    return 0.5 * countScore + 0.5 * dirScore;
  }

  static double _directionSimilarity(List<Offset> a, List<Offset> b) {
    final n = math.min(a.length, b.length);
    if (n < 2) {
      return 0.0;
    }
    var sum = 0.0;
    var count = 0;
    for (var i = 1; i < n; i++) {
      final da = a[i] - a[i - 1];
      final db = b[i] - b[i - 1];
      final la = da.distance;
      final lb = db.distance;
      if (la <= 1e-5 || lb <= 1e-5) {
        continue;
      }
      final dot = (da.dx * db.dx + da.dy * db.dy) / (la * lb);
      sum += math.max(0.0, dot);
      count++;
    }
    if (count == 0) {
      return 0.0;
    }
    return sum / count;
  }
}
