enum HangulKind { consonant, vowel, syllable }

class HangulEntry {
  const HangulEntry({
    required this.glyph,
    required this.romanization,
    required this.kind,
    this.sampleWord = '',
  });

  final String glyph;
  final String romanization;
  final HangulKind kind;
  final String sampleWord;
}

class HangulCatalog {
  HangulCatalog._();

  static const List<HangulEntry> entries = [
    HangulEntry(
        glyph: 'ㄱ',
        romanization: 'g / k',
        kind: HangulKind.consonant,
        sampleWord: '가방'),
    HangulEntry(
        glyph: 'ㄴ',
        romanization: 'n',
        kind: HangulKind.consonant,
        sampleWord: '나무'),
    HangulEntry(
        glyph: 'ㄷ',
        romanization: 'd / t',
        kind: HangulKind.consonant,
        sampleWord: '다리'),
    HangulEntry(
        glyph: 'ㄹ',
        romanization: 'r / l',
        kind: HangulKind.consonant,
        sampleWord: '라디오'),
    HangulEntry(
        glyph: 'ㅁ',
        romanization: 'm',
        kind: HangulKind.consonant,
        sampleWord: '모자'),
    HangulEntry(
        glyph: 'ㅂ',
        romanization: 'b / p',
        kind: HangulKind.consonant,
        sampleWord: '바다'),
    HangulEntry(
        glyph: 'ㅅ',
        romanization: 's',
        kind: HangulKind.consonant,
        sampleWord: '사과'),
    HangulEntry(
        glyph: 'ㅇ',
        romanization: 'ng / silent',
        kind: HangulKind.consonant,
        sampleWord: '아이'),
    HangulEntry(
        glyph: 'ㅈ',
        romanization: 'j',
        kind: HangulKind.consonant,
        sampleWord: '지도'),
    HangulEntry(
        glyph: 'ㅊ',
        romanization: 'ch',
        kind: HangulKind.consonant,
        sampleWord: '차'),
    HangulEntry(
        glyph: 'ㅋ',
        romanization: 'k',
        kind: HangulKind.consonant,
        sampleWord: '코'),
    HangulEntry(
        glyph: 'ㅌ',
        romanization: 't',
        kind: HangulKind.consonant,
        sampleWord: '토끼'),
    HangulEntry(
        glyph: 'ㅍ',
        romanization: 'p',
        kind: HangulKind.consonant,
        sampleWord: '포도'),
    HangulEntry(
        glyph: 'ㅎ',
        romanization: 'h',
        kind: HangulKind.consonant,
        sampleWord: '하늘'),
    HangulEntry(
        glyph: 'ㄲ',
        romanization: 'kk',
        kind: HangulKind.consonant,
        sampleWord: '꽃'),
    HangulEntry(
        glyph: 'ㄸ',
        romanization: 'tt',
        kind: HangulKind.consonant,
        sampleWord: '딸기'),
    HangulEntry(
        glyph: 'ㅃ',
        romanization: 'pp',
        kind: HangulKind.consonant,
        sampleWord: '빵'),
    HangulEntry(
        glyph: 'ㅆ',
        romanization: 'ss',
        kind: HangulKind.consonant,
        sampleWord: '쓰다'),
    HangulEntry(
        glyph: 'ㅉ',
        romanization: 'jj',
        kind: HangulKind.consonant,
        sampleWord: '짜다'),
    HangulEntry(
        glyph: 'ㅏ',
        romanization: 'a',
        kind: HangulKind.vowel,
        sampleWord: '아이'),
    HangulEntry(
        glyph: 'ㅑ',
        romanization: 'ya',
        kind: HangulKind.vowel,
        sampleWord: '야구'),
    HangulEntry(
        glyph: 'ㅓ',
        romanization: 'eo',
        kind: HangulKind.vowel,
        sampleWord: '어머니'),
    HangulEntry(
        glyph: 'ㅕ',
        romanization: 'yeo',
        kind: HangulKind.vowel,
        sampleWord: '여름'),
    HangulEntry(
        glyph: 'ㅗ',
        romanization: 'o',
        kind: HangulKind.vowel,
        sampleWord: '오이'),
    HangulEntry(
        glyph: 'ㅛ',
        romanization: 'yo',
        kind: HangulKind.vowel,
        sampleWord: '요리'),
    HangulEntry(
        glyph: 'ㅜ',
        romanization: 'u',
        kind: HangulKind.vowel,
        sampleWord: '우유'),
    HangulEntry(
        glyph: 'ㅠ',
        romanization: 'yu',
        kind: HangulKind.vowel,
        sampleWord: '유리'),
    HangulEntry(
        glyph: 'ㅡ',
        romanization: 'eu',
        kind: HangulKind.vowel,
        sampleWord: '으뜸'),
    HangulEntry(
        glyph: 'ㅣ',
        romanization: 'i',
        kind: HangulKind.vowel,
        sampleWord: '이름'),
    HangulEntry(
        glyph: 'ㅐ',
        romanization: 'ae',
        kind: HangulKind.vowel,
        sampleWord: '개'),
    HangulEntry(
        glyph: 'ㅒ',
        romanization: 'yae',
        kind: HangulKind.vowel,
        sampleWord: '얘기'),
    HangulEntry(
        glyph: 'ㅔ',
        romanization: 'e',
        kind: HangulKind.vowel,
        sampleWord: '세상'),
    HangulEntry(
        glyph: 'ㅖ',
        romanization: 'ye',
        kind: HangulKind.vowel,
        sampleWord: '예습'),
    HangulEntry(
        glyph: 'ㅘ',
        romanization: 'wa',
        kind: HangulKind.vowel,
        sampleWord: '과일'),
    HangulEntry(
        glyph: 'ㅙ',
        romanization: 'wae',
        kind: HangulKind.vowel,
        sampleWord: '왜'),
    HangulEntry(
        glyph: 'ㅚ',
        romanization: 'oe',
        kind: HangulKind.vowel,
        sampleWord: '외국'),
    HangulEntry(
        glyph: 'ㅝ',
        romanization: 'wo',
        kind: HangulKind.vowel,
        sampleWord: '더워요'),
    HangulEntry(
        glyph: 'ㅞ',
        romanization: 'we',
        kind: HangulKind.vowel,
        sampleWord: '웨딩'),
    HangulEntry(
        glyph: 'ㅟ',
        romanization: 'wi',
        kind: HangulKind.vowel,
        sampleWord: '위'),
    HangulEntry(
        glyph: 'ㅢ',
        romanization: 'ui',
        kind: HangulKind.vowel,
        sampleWord: '의자'),
    HangulEntry(glyph: '가', romanization: 'ga', kind: HangulKind.syllable),
    HangulEntry(glyph: '나', romanization: 'na', kind: HangulKind.syllable),
    HangulEntry(glyph: '다', romanization: 'da', kind: HangulKind.syllable),
    HangulEntry(glyph: '라', romanization: 'ra', kind: HangulKind.syllable),
    HangulEntry(glyph: '마', romanization: 'ma', kind: HangulKind.syllable),
    HangulEntry(glyph: '바', romanization: 'ba', kind: HangulKind.syllable),
    HangulEntry(glyph: '사', romanization: 'sa', kind: HangulKind.syllable),
    HangulEntry(glyph: '아', romanization: 'a', kind: HangulKind.syllable),
    HangulEntry(glyph: '자', romanization: 'ja', kind: HangulKind.syllable),
    HangulEntry(glyph: '차', romanization: 'cha', kind: HangulKind.syllable),
    HangulEntry(glyph: '카', romanization: 'ka', kind: HangulKind.syllable),
    HangulEntry(glyph: '타', romanization: 'ta', kind: HangulKind.syllable),
    HangulEntry(glyph: '파', romanization: 'pa', kind: HangulKind.syllable),
    HangulEntry(glyph: '하', romanization: 'ha', kind: HangulKind.syllable),
    HangulEntry(glyph: '고', romanization: 'go', kind: HangulKind.syllable),
    HangulEntry(glyph: '노', romanization: 'no', kind: HangulKind.syllable),
    HangulEntry(glyph: '물', romanization: 'mul', kind: HangulKind.syllable),
    HangulEntry(glyph: '밥', romanization: 'bap', kind: HangulKind.syllable),
    HangulEntry(glyph: '이', romanization: 'i', kind: HangulKind.syllable),
    HangulEntry(glyph: '음', romanization: 'eum', kind: HangulKind.syllable),
  ];

  static List<HangulEntry> byKind(HangulKind kind) {
    return entries.where((e) => e.kind == kind).toList();
  }
}
