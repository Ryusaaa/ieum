import 'package:ieum_app/domain/topik_scoring_engine.dart';
import 'package:ieum_app/models/profile_models.dart';

enum TopikSection {
  reading('reading', 'Reading'),
  listening('listening', 'Listening'),
  writing('writing', 'Writing');

  const TopikSection(this.code, this.label);

  final String code;
  final String label;
}

class TopikQuestion {
  const TopikQuestion({
    required this.id,
    required this.section,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    this.promptEn,
    this.promptKo,
    this.speechScript,
    this.explanationId = '',
    this.explanationEn = '',
    this.explanationKo = '',
    this.pointWeight,
    this.sourceBookSlug,
  });

  static const int unkeyedIndex = -1;

  final String id;
  final TopikSection section;
  final String prompt;
  final String? promptEn;
  final String? promptKo;
  final String? speechScript;
  final List<String> options;
  final int correctIndex;
  final String explanationId;
  final String explanationEn;
  final String explanationKo;
  final double? pointWeight;
  final String? sourceBookSlug;

  bool get hasAnswerKey => correctIndex >= 0 && correctIndex < options.length;

  TopikScorableItem toScorableItem() {
    return TopikScorableItem(
      id: id,
      section: section,
      optionCount: options.length,
      correctIndex: hasAnswerKey ? correctIndex : null,
      pointWeight: pointWeight,
    );
  }

  String promptFor(PreferredLanguage lang) => switch (lang) {
        PreferredLanguage.id => prompt,
        PreferredLanguage.en => promptEn ?? prompt,
        PreferredLanguage.ko => promptKo ?? prompt,
      };

  String explanationFor(PreferredLanguage lang) => switch (lang) {
        PreferredLanguage.id => explanationId,
        PreferredLanguage.en => explanationEn,
        PreferredLanguage.ko => explanationKo,
      };

  String get ttsText => speechScript ?? prompt;
}

class TopikCatalog {
  TopikCatalog._();

  static const List<TopikQuestion> sampleQuestions = [
    TopikQuestion(
      id: 'q-r1',
      section: TopikSection.reading,
      prompt: '저는 매일 한국어를 (   ).',
      options: ['공부합니다', '먹습니다', '잡니다', '갑니다'],
      correctIndex: 0,
      explanationId: '한국어를 공부합니다 berarti "belajar bahasa Korea".',
      explanationEn: '한국어를 공부합니다 means "I study Korean".',
      explanationKo: '"한국어를 공부합니다"가 문맥상 가장 자연스럽습니다.',
    ),
    TopikQuestion(
      id: 'q-l1',
      section: TopikSection.listening,
      prompt: '가: 이름이 뭐예요?  나: (   )입니다.',
      speechScript: '이름이 뭐예요? 저는 이음입니다.',
      options: ['학교', '이음', '도서관', '내일'],
      correctIndex: 1,
      explanationId: 'Pertanyaan menanyakan nama (이름), jawabannya "이음".',
      explanationEn: 'The question asks for a name (이름), so "이음" fits.',
      explanationKo: '이름을 묻는 질문이므로 사람 이름 "이음"이 알맞습니다.',
    ),
    TopikQuestion(
      id: 'q-w1',
      section: TopikSection.writing,
      prompt: 'Pilih bentuk sopan yang tepat untuk "Saya pergi ke sekolah".',
      promptEn: 'Choose the polite Korean sentence for "I go to school".',
      promptKo: '"저는 학교에 갑니다"에 알맞은 문장을 고르세요.',
      speechScript: '학교에 갑니다.',
      options: ['학교에 갑니다', '학교에 먹습니다', '학교가 큽니다', '학교를 봅니다'],
      correctIndex: 0,
      explanationId: '에 갑니다 menyatakan arah pergi ke tempat tujuan.',
      explanationEn: '에 갑니다 expresses going to a destination.',
      explanationKo: '목적지 뒤에 "에 갑니다"를 씁니다.',
    ),
    TopikQuestion(
      id: 'q-r2',
      section: TopikSection.reading,
      prompt: '도서관에서 조용히 책을 (   ).',
      options: ['입습니다', '읽습니다', '탑니다', '신습니다'],
      correctIndex: 1,
      explanationId: '책을 읽습니다 berarti "membaca buku".',
      explanationEn: '책을 읽습니다 means "read a book".',
      explanationKo: '책과 어울리는 동사는 "읽습니다"입니다.',
    ),
    TopikQuestion(
      id: 'q-r3',
      section: TopikSection.reading,
      prompt: '목이 말라서 시원한 (   )을 마시고 싶어요.',
      options: ['물', '가방', '의자', '시계'],
      correctIndex: 0,
      explanationId: 'Karena haus (목이 말라서), yang diminum adalah 물 (air).',
      explanationEn: 'Because you are thirsty, you drink 물 (water).',
      explanationKo: '목이 마를 때 마시는 것은 "물"입니다.',
    ),
    TopikQuestion(
      id: 'q-r4',
      section: TopikSection.reading,
      prompt: '오늘 비가 와서 (   )을 가지고 나갑니다.',
      options: ['모자', '우산', '안경', '신발'],
      correctIndex: 1,
      explanationId: 'Saat turun hujan (비가 와서), kita membawa 우산 (payung).',
      explanationEn: 'When it rains, you take an umbrella (우산).',
      explanationKo: '비가 올 때는 "우산"을 가지고 나갑니다.',
    ),
    TopikQuestion(
      id: 'q-l2',
      section: TopikSection.listening,
      prompt: '가: 지금 몇 시예요?  나: 오전 (   )입니다.',
      speechScript: '지금 몇 시예요? 오전 아홉 시입니다.',
      options: ['월요일', '아홉 시', '여름', '서점'],
      correctIndex: 1,
      explanationId: '몇 시예요 menanyakan jam; jawabannya 아홉 시 (pukul 9).',
      explanationEn: '몇 시예요 asks the time; 아홉 시 means 9 o’clock.',
      explanationKo: '시간을 묻는 말에는 "아홉 시"로 대답합니다.',
    ),
    TopikQuestion(
      id: 'q-l3',
      section: TopikSection.listening,
      prompt: '가: 어디에 가요?  나: 친구를 만나러 (   )에 가요.',
      speechScript: '어디에 가요? 친구를 만나러 카페에 가요.',
      options: ['어제', '카페', '내년', '연필'],
      correctIndex: 1,
      explanationId:
          '어디에 가요 menanyakan tempat tujuan; 카페 (kafe) adalah tempat.',
      explanationEn: '어디에 가요 asks where you are going; 카페 (cafe) is a place.',
      explanationKo: '장소를 묻는 질문에 "카페"가 알맞습니다.',
    ),
    TopikQuestion(
      id: 'q-l4',
      section: TopikSection.listening,
      prompt: '가: 주말에 뭐 했어요?  나: 집에서 영화를 (   ).',
      speechScript: '주말에 뭐 했어요? 집에서 영화를 봤어요.',
      options: ['봤어요', '걸었어요', '자랐어요', '불렀어요'],
      correctIndex: 0,
      explanationId: 'Menonton film menggunakan kata kerja 영화를 봤어요.',
      explanationEn: 'Watching a movie uses 영화를 봤어요.',
      explanationKo: '영화는 "보다(봤어요)"와 함께 사용합니다.',
    ),
    TopikQuestion(
      id: 'q-w2',
      section: TopikSection.writing,
      prompt: 'Lengkapi: 어제 가족과 맛있는 저녁을 (   ).',
      promptEn: 'Complete: Yesterday I ate delicious dinner with family.',
      promptKo: '빈칸 채우기: 어제 가족과 맛있는 저녁을 (   ).',
      options: ['먹었어요', '먹을 거예요', '먹고 있어요', '먹습니다'],
      correctIndex: 0,
      explanationId: 'Kata "어제" (kemarin) membutuhkan bentuk lampau 먹었어요.',
      explanationEn: '"어제" (yesterday) requires past tense 먹었어요.',
      explanationKo: '"어제"가 있으므로 과거형 "먹었어요"를 씁니다.',
    ),
    TopikQuestion(
      id: 'q-w3',
      section: TopikSection.writing,
      prompt: 'Pilih partikel tepat: 저는 한국 친구(   ) 한국어를 연습해요.',
      promptEn: 'Choose the particle: I practice Korean with a Korean friend.',
      promptKo: '알맞은 조사 고르기: 저는 한국 친구(   ) 한국어를 연습해요.',
      options: ['하고', '에서', '보다', '까지'],
      correctIndex: 0,
      explanationId: '하고 berarti "bersama / dengan" untuk kata benda orang.',
      explanationEn: '하고 means "with" when paired with a person noun.',
      explanationKo: '함께 행동하는 대상을 나타낼 때 "하고"를 씁니다.',
    ),
    TopikQuestion(
      id: 'q-w4',
      section: TopikSection.writing,
      prompt:
          'Pilih kalimat rencana masa depan yang benar untuk "Besok akan belajar".',
      promptEn:
          'Choose the correct future plan sentence: "Will study tomorrow".',
      promptKo: '미래 계획 표현 고르기: "내일 공부(   )".',
      options: ['내일 공부했어요', '내일 공부할 거예요', '어제 공부할 거예요', '내일 공부합시다'],
      correctIndex: 1,
      explanationId: '-(으)ㄹ 거예요 menyatakan rencana di masa mendatang (내일).',
      explanationEn: '-(으)ㄹ 거예요 expresses a future plan for tomorrow (내일).',
      explanationKo: '미래 계획은 "-(으)ㄹ 거예요"로 표현합니다.',
    ),
  ];

  static const List<TopikQuestion> topik2Questions = [
    TopikQuestion(
      id: 'q-t2-1',
      section: TopikSection.reading,
      prompt: '한국어를 유창하게 말하려면 매일 조금씩이라도 꾸준히 (   ) 것이 중요합니다.',
      options: ['연습하는', '잊어버리는', '포기하는', '미루는'],
      correctIndex: 0,
      explanationId: '연습하는 것 berarti "berlatih" secara konsisten.',
      explanationEn: '연습하는 것 means "practicing" consistently.',
      explanationKo: '실력을 키우려면 꾸준히 "연습하는" 것이 중요합니다.',
    ),
    TopikQuestion(
      id: 'q-t2-2',
      section: TopikSection.listening,
      prompt: '가: 회의 자료는 다 준비했나요?  나: 네, 방금 이메일로 (   ).',
      speechScript: '회의 자료는 다 준비했나요? 네, 방금 이메일로 보냈습니다.',
      options: ['보냈습니다', '지웠습니다', '잃어버렸습니다', '물었습니다'],
      correctIndex: 0,
      explanationId:
          '방금 이메일로 보냈습니다 berarti "baru saja mengirimkannya lewat email".',
      explanationEn: '방금 이메일로 보냈습니다 means "just sent it by email".',
      explanationKo: '자료를 이메일로 전송했으므로 "보냈습니다"가 맞습니다.',
    ),
    TopikQuestion(
      id: 'q-t2-3',
      section: TopikSection.writing,
      prompt:
          'Pilih penghubung sebab-akibat yang tepat: 비가 많이 (   ) 소풍을 취소했습니다.',
      promptEn:
          'Choose the cause connector: It rained heavily, so the picnic was canceled.',
      promptKo: '원인 연결어미 고르기: 비가 많이 (   ) 소풍을 취소했습니다.',
      options: ['와서', '오지만', '오거나', '오려고'],
      correctIndex: 0,
      explanationId: '-아/어서 (와서) menyatakan alasan/sebab pembatalan.',
      explanationEn: '-아/어서 (와서) indicates the reason for canceling.',
      explanationKo: '앞 문장이 뒤 문장의 이유이므로 "-아서(와서)"를 씁니다.',
    ),
    TopikQuestion(
      id: 'q-t2-4',
      section: TopikSection.reading,
      prompt: '최근에는 종이 신문 대신 스마트폰으로 뉴스를 (   ) 사람들이 늘고 있습니다.',
      options: ['보는', '쓰는', '닫는', '묻는'],
      correctIndex: 0,
      explanationId: '뉴스를 보다 berarti "membaca/melihat berita".',
      explanationEn: '뉴스를 보다 means "to read or watch the news".',
      explanationKo: '뉴스는 보통 "보다(보는)" 동사와 결합합니다.',
    ),
  ];

  static List<TopikQuestion> questionsForTarget(
    int targetLevel, {
    TopikSection? sectionFilter,
  }) {
    final base = targetLevel >= 3
        ? [...topik2Questions, ...sampleQuestions]
        : (targetLevel == 2
            ? [...sampleQuestions.reversed]
            : [...sampleQuestions]);
    if (sectionFilter == null) {
      return base;
    }
    return base.where((q) => q.section == sectionFilter).toList();
  }

  static int scoreAnswers(
      List<TopikQuestion> questions, Map<String, int> answers) {
    var correct = 0;
    for (final q in questions) {
      if (answers[q.id] == q.correctIndex) {
        correct++;
      }
    }
    return correct;
  }
}
