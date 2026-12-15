import 'package:ieum_app/models/profile_models.dart';

class GrammarUnit {
  const GrammarUnit({
    required this.id,
    required this.pattern,
    required this.explanationId,
    required this.explanationEn,
    required this.explanationKo,
    required this.exampleKo,
    required this.exampleId,
    required this.exampleEn,
    required this.quizPrompt,
    required this.options,
    required this.correctIndex,
  });

  final String id;
  final String pattern;
  final String explanationId;
  final String explanationEn;
  final String explanationKo;
  final String exampleKo;
  final String exampleId;
  final String exampleEn;
  final String quizPrompt;
  final List<String> options;
  final int correctIndex;

  String explanationFor(PreferredLanguage lang) => switch (lang) {
        PreferredLanguage.id => explanationId,
        PreferredLanguage.en => explanationEn,
        PreferredLanguage.ko => explanationKo,
      };

  String exampleTranslationFor(PreferredLanguage lang) => switch (lang) {
        PreferredLanguage.id => exampleId,
        PreferredLanguage.en => exampleEn,
        PreferredLanguage.ko => exampleKo,
      };
}

class GrammarCatalog {
  GrammarCatalog._();

  static const List<GrammarUnit> units = [
    GrammarUnit(
      id: 'g-topic',
      pattern: '은 / 는',
      explanationId:
          'Menandai topik kalimat atau perbandingan (는 setelah vokal, 은 setelah konsonan).',
      explanationEn:
          'Marks the sentence topic or contrast (는 after a vowel, 은 after a consonant).',
      explanationKo: '문장의 화제나 대조를 나타냅니다 (모음 뒤 는, 자음 뒤 은).',
      exampleKo: '저는 한국어를 배워요.',
      exampleId: 'Saya belajar bahasa Korea.',
      exampleEn: 'I am learning Korean.',
      quizPrompt: '학생(   ) 도서관에 있어요.',
      options: ['은', '는', '를'],
      correctIndex: 0,
    ),
    GrammarUnit(
      id: 'g-subject',
      pattern: '이 / 가',
      explanationId:
          'Menandai subjek kalimat atau informasi baru (가 setelah vokal, 이 setelah konsonan).',
      explanationEn:
          'Marks the grammatical subject or new focus (가 after vowel, 이 after consonant).',
      explanationKo: '주어나 새로운 정보를 강조할 때 씁니다 (모음 뒤 가, 자음 뒤 이).',
      exampleKo: '오늘 날씨가 정말 좋아요.',
      exampleId: 'Hari ini cuacanya sangat bagus.',
      exampleEn: 'The weather is really nice today.',
      quizPrompt: '시간(   ) 없어요.',
      options: ['가', '이', '은'],
      correctIndex: 1,
    ),
    GrammarUnit(
      id: 'g-object',
      pattern: '을 / 를',
      explanationId:
          'Menandai objek langsung dari kata kerja aktif (를 setelah vokal, 을 setelah konsonan).',
      explanationEn:
          'Marks the direct object of an action verb (를 after vowel, 을 after consonant).',
      explanationKo: '동사의 직접 목적어를 나타냅니다 (모음 뒤 를, 자음 뒤 을).',
      exampleKo: '매일 아침 물을 마셔요.',
      exampleId: 'Setiap pagi saya minum air.',
      exampleEn: 'I drink water every morning.',
      quizPrompt: '한국어(   ) 공부해요.',
      options: ['을', '를', '에'],
      correctIndex: 1,
    ),
    GrammarUnit(
      id: 'g-place-at',
      pattern: '에 / 에서',
      explanationId:
          '에 untuk tujuan atau keberadaan statis; 에서 untuk lokasi berlangsungnya aktivitas.',
      explanationEn:
          '에 marks destination or static location; 에서 marks where an action takes place.',
      explanationKo: '에는 방향이나 존재 위치를, 에서는 동작이 이루어지는 장소를 나타냅니다.',
      exampleKo: '도서관에서 책을 읽어요.',
      exampleId: 'Saya membaca buku di perpustakaan.',
      exampleEn: 'I read a book at the library.',
      quizPrompt: '학교(   ) 친구를 만나요.',
      options: ['에', '에서', '으로'],
      correctIndex: 1,
    ),
    GrammarUnit(
      id: 'g-polite',
      pattern: '-아/어요',
      explanationId:
          'Akhiran kalimat sopan informal untuk percakapan sehari-hari.',
      explanationEn:
          'Polite informal verb/adjective ending for everyday conversation.',
      explanationKo: '일상 대화에서 가장 널리 쓰는 해요체 어미입니다.',
      exampleKo: '집에서 쉬어요.',
      exampleId: 'Saya beristirahat di rumah.',
      exampleEn: 'I rest at home.',
      quizPrompt: '친구와 커피를 (   ).',
      options: ['마셔요', '마시다', '마셨'],
      correctIndex: 0,
    ),
    GrammarUnit(
      id: 'g-past',
      pattern: '-았/었어요',
      explanationId:
          'Menyatakan tindakan atau keadaan yang sudah terjadi di masa lampau.',
      explanationEn: 'Expresses a completed action or state in the past.',
      explanationKo: '과거에 일어난 동작이나 상태를 나타냅니다.',
      exampleKo: '어제 한국어 시험을 봤어요.',
      exampleId: 'Kemarin saya mengikuti ujian bahasa Korea.',
      exampleEn: 'I took the Korean exam yesterday.',
      quizPrompt: '어제 집에서 요리(   ).',
      options: ['해요', '했어요', '할 거예요'],
      correctIndex: 1,
    ),
    GrammarUnit(
      id: 'g-future',
      pattern: '-(으)ㄹ 거예요',
      explanationId: 'Menyatakan rencana atau perkiraan di masa mendatang.',
      explanationEn:
          'Expresses a future plan, intention, or likely expectation.',
      explanationKo: '미래의 계획이나 추측을 나타낼 때 사용합니다.',
      exampleKo: '내일 친구를 만날 거예요.',
      exampleId: 'Besok saya akan bertemu teman.',
      exampleEn: 'I will meet a friend tomorrow.',
      quizPrompt: '주말에 여행을 (   ).',
      options: ['갈 거예요', '갔어요', '가요'],
      correctIndex: 0,
    ),
    GrammarUnit(
      id: 'g-want',
      pattern: '-고 싶다',
      explanationId:
          'Menyatakan keinginan melakukan suatu tindakan ("ingin ...").',
      explanationEn: 'Expresses a desire to do something ("want to ...").',
      explanationKo: '어떤 행동을 하고 싶은 희망이나 바람을 나타냅니다.',
      exampleKo: '서울에 가고 싶어요.',
      exampleId: 'Saya ingin pergi ke Seoul.',
      exampleEn: 'I want to go to Seoul.',
      quizPrompt: '한국 노래를 잘 부르(   ).',
      options: ['고 싶어요', '었어요', '세요'],
      correctIndex: 0,
    ),
  ];
}
