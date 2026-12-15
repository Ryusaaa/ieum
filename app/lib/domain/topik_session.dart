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
  });

  final String id;
  final TopikSection section;
  final String prompt;
  final List<String> options;
  final int correctIndex;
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
    ),
    TopikQuestion(
      id: 'q-l1',
      section: TopikSection.listening,
      prompt: '가: 이름이 뭐예요?  나: (   )입니다.',
      options: ['학교', '이음', '도서관', '내일'],
      correctIndex: 1,
    ),
    TopikQuestion(
      id: 'q-w1',
      section: TopikSection.writing,
      prompt: 'Pilih bentuk sopan yang tepat untuk "Saya pergi ke sekolah".',
      options: ['학교에 갑니다', '학교에 먹습니다', '학교가 큽니다', '학교를 봅니다'],
      correctIndex: 0,
    ),
  ];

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
