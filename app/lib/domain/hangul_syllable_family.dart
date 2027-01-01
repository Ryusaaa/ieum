import 'package:ieum_app/domain/hangul_catalog.dart';

class HangulSyllableChallenge {
  const HangulSyllableChallenge({
    required this.glyph,
    required this.romanization,
    required this.coreGlyph,
  });

  final String glyph;
  final String romanization;
  final String coreGlyph;
}

class HangulSyllableFamilyGenerator {
  HangulSyllableFamilyGenerator._();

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

  static const List<String> _initialRom = [
    'g',
    'kk',
    'n',
    'd',
    'tt',
    'r',
    'm',
    'b',
    'pp',
    's',
    'ss',
    '',
    'j',
    'jj',
    'ch',
    'k',
    't',
    'p',
    'h',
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

  static const List<String> _medialRom = [
    'a',
    'ae',
    'ya',
    'yae',
    'eo',
    'e',
    'yeo',
    'ye',
    'o',
    'wa',
    'wae',
    'oe',
    'yo',
    'u',
    'wo',
    'we',
    'wi',
    'yu',
    'eu',
    'ui',
    'i',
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

  static const List<String> _finalRom = [
    '',
    'k',
    'k',
    'k',
    'n',
    'n',
    'n',
    't',
    'l',
    'k',
    'm',
    'l',
    'l',
    'l',
    'p',
    'l',
    'm',
    'p',
    'p',
    't',
    't',
    'ng',
    't',
    't',
    'k',
    't',
    'p',
    't',
  ];

  static String compose(int initialIdx, int medialIdx, [int finalIdx = 0]) {
    final code = _hangulBase +
        (initialIdx * _medialCount + medialIdx) * _finalCount +
        finalIdx;
    return String.fromCharCode(code);
  }

  static String romanizeSyllable(String glyph) {
    if (glyph.isEmpty) {
      return '';
    }
    final code = glyph.codeUnitAt(0);
    if (code < _hangulBase || code > _hangulEnd) {
      return glyph;
    }
    final offset = code - _hangulBase;
    final c = offset ~/ (_medialCount * _finalCount);
    final v = (offset ~/ _finalCount) % _medialCount;
    final f = offset % _finalCount;
    return '${_initialRom[c]}${_medialRom[v]}${_finalRom[f]}';
  }

  static HangulSyllableChallenge _make(
    int c,
    int v,
    int f,
    String coreGlyph,
  ) {
    final glyph = compose(c, v, f);
    return HangulSyllableChallenge(
      glyph: glyph,
      romanization: romanizeSyllable(glyph),
      coreGlyph: coreGlyph,
    );
  }

  static List<HangulSyllableChallenge> stageTwoSyllables(HangulEntry entry) {
    switch (entry.kind) {
      case HangulKind.consonant:
        final cIdx =
            _initials.indexOf(entry.glyph).clamp(0, _initials.length - 1);
        final fIdx = _finals.indexOf(entry.glyph);
        if (fIdx > 0) {
          final batchimInitial = entry.glyph == 'ㅁ' ? 11 : 6;
          return [
            _make(cIdx, 0, 0, entry.glyph),
            _make(cIdx, 8, 0, entry.glyph),
            _make(batchimInitial, 13, fIdx, entry.glyph),
          ];
        }
        return [
          _make(cIdx, 0, 0, entry.glyph),
          _make(cIdx, 8, 0, entry.glyph),
          _make(cIdx, 13, 0, entry.glyph),
        ];
      case HangulKind.vowel:
        final vIdx =
            _medials.indexOf(entry.glyph).clamp(0, _medials.length - 1);
        return [
          _make(11, vIdx, 0, entry.glyph),
          _make(0, vIdx, 0, entry.glyph),
          _make(2, vIdx, 0, entry.glyph),
        ];
      case HangulKind.syllable:
        final code = entry.glyph.codeUnitAt(0);
        if (code >= _hangulBase && code <= _hangulEnd) {
          final offset = code - _hangulBase;
          final c = offset ~/ (_medialCount * _finalCount);
          final v = (offset ~/ _finalCount) % _medialCount;
          final altV = v == 0 ? 8 : 0;
          final fA = _finals.indexOf('ㄴ');
          final fB = _finals.indexOf('ㄹ');
          return [
            _make(c, v, 0, entry.glyph),
            _make(c, altV, 0, entry.glyph),
            _make(c, v, fA > 0 ? fA : fB, entry.glyph),
          ];
        }
        return [
          HangulSyllableChallenge(
            glyph: entry.glyph,
            romanization: entry.romanization,
            coreGlyph: entry.glyph,
          ),
        ];
    }
  }

  static ({
    HangulSyllableChallenge target,
    List<HangulSyllableChallenge> options,
  }) stageThreeOptions(HangulEntry entry) {
    final family = stageTwoSyllables(entry);
    final target = family[1 % family.length];
    final seen = <String>{target.glyph};
    final distractors = <HangulSyllableChallenge>[];

    for (final item in family) {
      if (seen.add(item.glyph)) {
        distractors.add(item);
      }
    }

    const fallbackConsonants = [0, 2, 3, 5, 6, 7, 9, 11];
    const fallbackVowels = [0, 4, 8, 13, 20];
    for (final c in fallbackConsonants) {
      for (final v in fallbackVowels) {
        if (distractors.length >= 3) {
          break;
        }
        final candidate = _make(c, v, 0, entry.glyph);
        if (seen.add(candidate.glyph)) {
          distractors.add(candidate);
        }
      }
    }

    final raw = [target, ...distractors.take(3)];
    final shift = target.glyph.hashCode.abs() % raw.length;
    final options = [
      for (var i = 0; i < raw.length; i++) raw[(i + shift) % raw.length],
    ];
    return (target: target, options: options);
  }
}
