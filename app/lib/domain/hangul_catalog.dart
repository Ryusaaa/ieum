enum HangulKind { consonant, vowel, syllable }

class HangulEntry {
  const HangulEntry({
    required this.glyph,
    required this.romanization,
    required this.kind,
  });

  final String glyph;
  final String romanization;
  final HangulKind kind;
}

class HangulCatalog {
  HangulCatalog._();

  static const List<HangulEntry> entries = [
    HangulEntry(glyph: 'ㄱ', romanization: 'g / k', kind: HangulKind.consonant),
    HangulEntry(glyph: 'ㄴ', romanization: 'n', kind: HangulKind.consonant),
    HangulEntry(glyph: 'ㅁ', romanization: 'm', kind: HangulKind.consonant),
    HangulEntry(
        glyph: 'ㅇ', romanization: 'ng / silent', kind: HangulKind.consonant),
    HangulEntry(glyph: 'ㅏ', romanization: 'a', kind: HangulKind.vowel),
    HangulEntry(glyph: 'ㅓ', romanization: 'eo', kind: HangulKind.vowel),
    HangulEntry(glyph: 'ㅗ', romanization: 'o', kind: HangulKind.vowel),
    HangulEntry(glyph: 'ㅣ', romanization: 'i', kind: HangulKind.vowel),
    HangulEntry(glyph: '가', romanization: 'ga', kind: HangulKind.syllable),
    HangulEntry(glyph: '나', romanization: 'na', kind: HangulKind.syllable),
    HangulEntry(glyph: '이', romanization: 'i', kind: HangulKind.syllable),
    HangulEntry(glyph: '음', romanization: 'eum', kind: HangulKind.syllable),
  ];

  static List<HangulEntry> byKind(HangulKind kind) {
    return entries.where((e) => e.kind == kind).toList();
  }
}
