import 'package:ieum_app/routing/app_router.dart';

enum LearningIslandId { hangul, partikel, konjugasi, ekspresi, penghubung }

class LearningIslandNode {
  const LearningIslandNode({
    required this.number,
    required this.id,
    required this.spriteAssetId,
    required this.route,
    required this.progressPercent,
    required this.isUnlocked,
    required this.isMastered,
    required this.unlockedByPlacement,
    required this.rewardFurnitureId,
  });

  final int number;
  final LearningIslandId id;
  final String spriteAssetId;
  final String route;
  final int progressPercent;
  final bool isUnlocked;
  final bool isMastered;
  final bool unlockedByPlacement;
  final String rewardFurnitureId;
}

class PlacementQuestion {
  const PlacementQuestion({
    required this.id,
    required this.islandId,
    required this.prompt,
    required this.options,
    required this.correctIndex,
  });

  final String id;
  final LearningIslandId islandId;
  final String prompt;
  final List<String> options;
  final int correctIndex;
}

class PlacementEvaluation {
  const PlacementEvaluation({
    required this.islandId,
    required this.correctCount,
    required this.totalCount,
    required this.percent,
    required this.passed,
  });

  final LearningIslandId islandId;
  final int correctCount;
  final int totalCount;
  final int percent;
  final bool passed;
}

class LearningRewardGrantResult {
  const LearningRewardGrantResult({
    required this.newlyGranted,
    required this.allUnlocked,
  });

  final Set<String> newlyGranted;
  final Set<String> allUnlocked;
}

class PlacementTestBank {
  PlacementTestBank._();

  static const int passingPercent = 80;
  static const int questionsPerTest = 10;

  static List<PlacementQuestion> questionsFor(LearningIslandId islandId) {
    return switch (islandId) {
      LearningIslandId.hangul => const [],
      LearningIslandId.partikel => _partikelQuestions,
      LearningIslandId.konjugasi => _konjugasiQuestions,
      LearningIslandId.ekspresi => _ekspresiQuestions,
      LearningIslandId.penghubung => _penghubungQuestions,
    };
  }

  static const List<PlacementQuestion> _partikelQuestions = [
    PlacementQuestion(
      id: 'place_part_1',
      islandId: LearningIslandId.partikel,
      prompt: '학생(   ) 도서관에서 공부해요.',
      options: ['은', '는', '을', '를'],
      correctIndex: 0,
    ),
    PlacementQuestion(
      id: 'place_part_2',
      islandId: LearningIslandId.partikel,
      prompt: '오늘 날씨(   ) 아주 좋아요.',
      options: ['이', '가', '을', '에'],
      correctIndex: 1,
    ),
    PlacementQuestion(
      id: 'place_part_3',
      islandId: LearningIslandId.partikel,
      prompt: '저는 매일 아침 커피(   ) 마셔요.',
      options: ['을', '를', '이', '가'],
      correctIndex: 1,
    ),
    PlacementQuestion(
      id: 'place_part_4',
      islandId: LearningIslandId.partikel,
      prompt: '학교(   ) 친구를 만났어요.',
      options: ['에', '에서', '으로', '도'],
      correctIndex: 1,
    ),
    PlacementQuestion(
      id: 'place_part_5',
      islandId: LearningIslandId.partikel,
      prompt: '오후 3시(   ) 회의가 있어요.',
      options: ['에', '에서', '를', '과'],
      correctIndex: 0,
    ),
    PlacementQuestion(
      id: 'place_part_6',
      islandId: LearningIslandId.partikel,
      prompt: '사과를 좋아해요. 딸기(   ) 좋아해요.',
      options: ['는', '도', '을', '에'],
      correctIndex: 1,
    ),
    PlacementQuestion(
      id: 'place_part_7',
      islandId: LearningIslandId.partikel,
      prompt: '책(   ) 공책이 책상 위에 있어요.',
      options: ['과', '와', '랑', '으로'],
      correctIndex: 0,
    ),
    PlacementQuestion(
      id: 'place_part_8',
      islandId: LearningIslandId.partikel,
      prompt: '지하철(   ) 회사에 가요.',
      options: ['로', '으로', '에서', '까지'],
      correctIndex: 1,
    ),
    PlacementQuestion(
      id: 'place_part_9',
      islandId: LearningIslandId.partikel,
      prompt: '바다(   ) 갈 거예요.',
      options: ['로', '으로', '을', '이'],
      correctIndex: 0,
    ),
    PlacementQuestion(
      id: 'place_part_10',
      islandId: LearningIslandId.partikel,
      prompt: '어머니(   ) 요리를 잘하세요.',
      options: ['은', '는', '을', '로'],
      correctIndex: 1,
    ),
  ];

  static const List<PlacementQuestion> _konjugasiQuestions = [
    PlacementQuestion(
      id: 'place_konj_1',
      islandId: LearningIslandId.konjugasi,
      prompt: 'Bentuk sopan sekarang dari 가다:',
      options: ['가요', '갔어요', '갈 거예요', '가세요'],
      correctIndex: 0,
    ),
    PlacementQuestion(
      id: 'place_konj_2',
      islandId: LearningIslandId.konjugasi,
      prompt: 'Bentuk lampau dari 먹다:',
      options: ['먹어요', '먹었어요', '먹을 거예요', '먹고 있어요'],
      correctIndex: 1,
    ),
    PlacementQuestion(
      id: 'place_konj_3',
      islandId: LearningIslandId.konjugasi,
      prompt: '내일 친구를 만날 (   ).',
      options: ['거예요', '었어요', '고 있어요', '세요'],
      correctIndex: 0,
    ),
    PlacementQuestion(
      id: 'place_konj_4',
      islandId: LearningIslandId.konjugasi,
      prompt: '지금 음악을 듣(   ).',
      options: ['고 있어요', '었어요', '을 거예요', '았어요'],
      correctIndex: 0,
    ),
    PlacementQuestion(
      id: 'place_konj_5',
      islandId: LearningIslandId.konjugasi,
      prompt: '여기에 잠깐 앉으(   ).',
      options: ['세요', '었어요', '고 있어요', '거예요'],
      correctIndex: 0,
    ),
    PlacementQuestion(
      id: 'place_konj_6',
      islandId: LearningIslandId.konjugasi,
      prompt: 'Bentuk sopan sekarang dari 마시다:',
      options: ['마셔요', '마셨어요', '마실 거예요', '마시고'],
      correctIndex: 0,
    ),
    PlacementQuestion(
      id: 'place_konj_7',
      islandId: LearningIslandId.konjugasi,
      prompt: '어제 한국 영화를 (   ).',
      options: ['봐요', '봤어요', '볼 거예요', '보고 있어요'],
      correctIndex: 1,
    ),
    PlacementQuestion(
      id: 'place_konj_8',
      islandId: LearningIslandId.konjugasi,
      prompt: 'Bentuk sopan sekarang dari 공부하다:',
      options: ['공부해요', '공부했어요', '공부할 거예요', '공부하세요'],
      correctIndex: 0,
    ),
    PlacementQuestion(
      id: 'place_konj_9',
      islandId: LearningIslandId.konjugasi,
      prompt: '할머니께서 진지를 (   ).',
      options: ['드세요', '먹어요', '먹을 거예요', '먹고'],
      correctIndex: 0,
    ),
    PlacementQuestion(
      id: 'place_konj_10',
      islandId: LearningIslandId.konjugasi,
      prompt: '다음 주에 부산에 (   ).',
      options: ['갔어요', '가고 있어요', '갈 거예요', '가세요'],
      correctIndex: 2,
    ),
  ];

  static const List<PlacementQuestion> _ekspresiQuestions = [
    PlacementQuestion(
      id: 'place_eksp_1',
      islandId: LearningIslandId.ekspresi,
      prompt: '한국에 가(   ). (Ingin pergi ke Korea)',
      options: ['고 싶어요', 'ㄹ 수 있어요', '야 돼요', '면 안 돼요'],
      correctIndex: 0,
    ),
    PlacementQuestion(
      id: 'place_eksp_2',
      islandId: LearningIslandId.ekspresi,
      prompt: '한국어를 읽(   ). (Bisa membaca bahasa Korea)',
      options: ['을 수 있어요', '고 싶어요', '어야 돼요', '으면 안 돼요'],
      correctIndex: 0,
    ),
    PlacementQuestion(
      id: 'place_eksp_3',
      islandId: LearningIslandId.ekspresi,
      prompt: '내일 시험이 있어서 일찍 자(   ). (Harus tidur awal)',
      options: ['야 돼요', '고 싶어요', 'ㄹ 수 있어요', '면 안 돼요'],
      correctIndex: 0,
    ),
    PlacementQuestion(
      id: 'place_eksp_4',
      islandId: LearningIslandId.ekspresi,
      prompt: '도서관에서 크게 말하(   ). (Tidak boleh bicara keras)',
      options: ['면 안 돼요', '고 싶어요', 'ㄹ 수 있어요', '야 돼요'],
      correctIndex: 0,
    ),
    PlacementQuestion(
      id: 'place_eksp_5',
      islandId: LearningIslandId.ekspresi,
      prompt: '매운 음식을 잘 못 (   ).',
      options: ['먹어요', '먹고 싶어요', '먹어야 돼요', '먹으면 안 돼요'],
      correctIndex: 0,
    ),
    PlacementQuestion(
      id: 'place_eksp_6',
      islandId: LearningIslandId.ekspresi,
      prompt: '수영을 할 (   ). (Tidak bisa berenang)',
      options: ['수 없어요', '고 싶어요', '야 돼요', '면 안 돼요'],
      correctIndex: 0,
    ),
    PlacementQuestion(
      id: 'place_eksp_7',
      islandId: LearningIslandId.ekspresi,
      prompt: '여기에 사진을 찍(   )? (Bolehkah memotret?)',
      options: ['어도 돼요', '고 싶어요', '을 수 없어요', '어야 돼요'],
      correctIndex: 0,
    ),
    PlacementQuestion(
      id: 'place_eksp_8',
      islandId: LearningIslandId.ekspresi,
      prompt: '김치를 만들 (   ). (Ingin membuat kimchi)',
      options: ['고 싶어요', '수 있어요', '어야 돼요', '면 안 돼요'],
      correctIndex: 0,
    ),
    PlacementQuestion(
      id: 'place_eksp_9',
      islandId: LearningIslandId.ekspresi,
      prompt: '숙제를 오늘까지 끝내(   ). (Harus menyelesaikan PR)',
      options: ['야 돼요', '고 싶어요', 'ㄹ 수 없어요', '면 안 돼요'],
      correctIndex: 0,
    ),
    PlacementQuestion(
      id: 'place_eksp_10',
      islandId: LearningIslandId.ekspresi,
      prompt: '교실에 쓰레기를 버리(   ). (Tidak boleh membuang sampah)',
      options: ['면 안 돼요', '고 싶어요', 'ㄹ 수 있어요', '야 돼요'],
      correctIndex: 0,
    ),
  ];

  static const List<PlacementQuestion> _penghubungQuestions = [
    PlacementQuestion(
      id: 'place_peng_1',
      islandId: LearningIslandId.penghubung,
      prompt: '밥을 먹(   ) 커피를 마셔요. (lalu)',
      options: ['고', '지만', '어서', '면'],
      correctIndex: 0,
    ),
    PlacementQuestion(
      id: 'place_peng_2',
      islandId: LearningIslandId.penghubung,
      prompt: '한국어는 어렵(   ) 재미있어요. (tetapi)',
      options: ['지만', '고', '어서', '니까'],
      correctIndex: 0,
    ),
    PlacementQuestion(
      id: 'place_peng_3',
      islandId: LearningIslandId.penghubung,
      prompt: '배가 고파(   ) 식당에 갔어요. (karena)',
      options: ['서', '지만', '고', '면'],
      correctIndex: 0,
    ),
    PlacementQuestion(
      id: 'place_peng_4',
      islandId: LearningIslandId.penghubung,
      prompt: '시간이 있으(   ) 같이 가요. (jika)',
      options: ['면', '지만', '고', '어서'],
      correctIndex: 0,
    ),
    PlacementQuestion(
      id: 'place_peng_5',
      islandId: LearningIslandId.penghubung,
      prompt: '비가 오(   ) 우산을 쓰세요. (karena)',
      options: ['니까', '지만', '고', '면'],
      correctIndex: 0,
    ),
    PlacementQuestion(
      id: 'place_peng_6',
      islandId: LearningIslandId.penghubung,
      prompt: '아침에 일어나(   ) 세수를 해요. (lalu)',
      options: ['서', '지만', '니까', '면'],
      correctIndex: 0,
    ),
    PlacementQuestion(
      id: 'place_peng_7',
      islandId: LearningIslandId.penghubung,
      prompt: '날씨가 춥(   ) 옷을 따뜻하게 입으세요.',
      options: ['으니까', '지만', '고', '면'],
      correctIndex: 0,
    ),
    PlacementQuestion(
      id: 'place_peng_8',
      islandId: LearningIslandId.penghubung,
      prompt: '저는 키가 크(   ) 동생은 작아요.',
      options: ['지만', '어서', '니까', '면'],
      correctIndex: 0,
    ),
    PlacementQuestion(
      id: 'place_peng_9',
      islandId: LearningIslandId.penghubung,
      prompt: '한국에 가(   ) 경복궁을 보고 싶어요.',
      options: ['면', '지만', '고', '니까'],
      correctIndex: 0,
    ),
    PlacementQuestion(
      id: 'place_peng_10',
      islandId: LearningIslandId.penghubung,
      prompt: '피곤해(   ) 일찍 잤어요.',
      options: ['서', '지만', '고', '면'],
      correctIndex: 0,
    ),
  ];
}

class LearningPathEngine {
  LearningPathEngine._();

  static const Set<String> starterFurnitureIds = {
    'meja',
    'kursi',
    'tanaman',
    'jendela_seoul',
  };

  static const Map<LearningIslandId, String> masteryFurnitureRewards = {
    LearningIslandId.hangul: 'poster_hangul',
    LearningIslandId.partikel: 'rak_buku',
    LearningIslandId.konjugasi: 'lampu_meja',
    LearningIslandId.ekspresi: 'karpet',
    LearningIslandId.penghubung: 'peti',
  };

  static const Set<String> seasonalRewardIds = {
    'musim_semi',
    'chuseok',
    'seollal',
  };

  static const int seasonalMilestoneCount = 3;

  static List<LearningIslandNode> buildPath({
    required int hangulMasteredCount,
    required int hangulTotalCount,
    required int partikelProgressPercent,
    required bool partikelMastered,
    required int konjugasiProgressPercent,
    required bool konjugasiMastered,
    required int ekspresiProgressPercent,
    required bool ekspresiMastered,
    required int penghubungProgressPercent,
    required bool penghubungMastered,
    required Set<LearningIslandId> placementUnlockedIslands,
  }) {
    final hangulPct = hangulTotalCount <= 0
        ? 0
        : ((hangulMasteredCount * 100) ~/ hangulTotalCount).clamp(0, 100);
    final hangulMastered =
        hangulTotalCount > 0 && hangulMasteredCount >= hangulTotalCount;

    final specs = <({
      int number,
      LearningIslandId id,
      String sprite,
      String route,
      int progress,
      bool mastered,
    })>[
      (
        number: 1,
        id: LearningIslandId.hangul,
        sprite: 'sprite.v04.world_island1_float',
        route: IeumRoutes.hangul,
        progress: hangulPct,
        mastered: hangulMastered,
      ),
      (
        number: 2,
        id: LearningIslandId.partikel,
        sprite: 'sprite.v04.world_island2_float',
        route: IeumRoutes.grammar,
        progress: partikelProgressPercent.clamp(0, 100),
        mastered: partikelMastered,
      ),
      (
        number: 3,
        id: LearningIslandId.konjugasi,
        sprite: 'sprite.v04.world_island3_float',
        route: IeumRoutes.grammar,
        progress: konjugasiProgressPercent.clamp(0, 100),
        mastered: konjugasiMastered,
      ),
      (
        number: 4,
        id: LearningIslandId.ekspresi,
        sprite: 'sprite.v04.world_island4_float',
        route: IeumRoutes.flashcards,
        progress: ekspresiProgressPercent.clamp(0, 100),
        mastered: ekspresiMastered,
      ),
      (
        number: 5,
        id: LearningIslandId.penghubung,
        sprite: 'sprite.v04.world_island1_float',
        route: IeumRoutes.topik,
        progress: penghubungProgressPercent.clamp(0, 100),
        mastered: penghubungMastered,
      ),
    ];

    final nodes = <LearningIslandNode>[];
    for (var i = 0; i < specs.length; i++) {
      final spec = specs[i];
      final unlockedByPrev = i == 0 || specs[i - 1].mastered;
      final byPlacement = placementUnlockedIslands.contains(spec.id);
      nodes.add(
        LearningIslandNode(
          number: spec.number,
          id: spec.id,
          spriteAssetId: spec.sprite,
          route: spec.route,
          progressPercent: spec.progress,
          isUnlocked: unlockedByPrev || byPlacement,
          isMastered: spec.mastered,
          unlockedByPlacement: byPlacement && !unlockedByPrev,
          rewardFurnitureId:
              masteryFurnitureRewards[spec.id] ?? 'poster_hangul',
        ),
      );
    }
    return nodes;
  }

  static PlacementEvaluation evaluatePlacement({
    required LearningIslandId islandId,
    required List<PlacementQuestion> questions,
    required Map<String, int> answers,
  }) {
    if (questions.isEmpty) {
      return PlacementEvaluation(
        islandId: islandId,
        correctCount: 0,
        totalCount: 0,
        percent: 100,
        passed: true,
      );
    }
    var correct = 0;
    for (final q in questions) {
      if (answers[q.id] == q.correctIndex) {
        correct++;
      }
    }
    final percent = (correct * 100) ~/ questions.length;
    return PlacementEvaluation(
      islandId: islandId,
      correctCount: correct,
      totalCount: questions.length,
      percent: percent,
      passed: percent >= PlacementTestBank.passingPercent,
    );
  }

  static LearningRewardGrantResult grantRewardsForMastered({
    required Set<LearningIslandId> masteredIslands,
    required Set<String> alreadyClaimed,
  }) {
    final unlocked = <String>{...starterFurnitureIds, ...alreadyClaimed};
    final newlyGranted = <String>{};

    for (final island in masteredIslands) {
      final reward = masteryFurnitureRewards[island];
      if (reward != null && unlocked.add(reward)) {
        newlyGranted.add(reward);
      }
    }

    if (masteredIslands.length >= seasonalMilestoneCount) {
      for (final seasonal in seasonalRewardIds) {
        if (unlocked.add(seasonal)) {
          newlyGranted.add(seasonal);
        }
      }
    }

    return LearningRewardGrantResult(
      newlyGranted: newlyGranted,
      allUnlocked: unlocked,
    );
  }

  static LearningIslandId? requiredIslandForFurniture(String assetId) {
    for (final entry in masteryFurnitureRewards.entries) {
      if (entry.value == assetId) {
        return entry.key;
      }
    }
    return null;
  }
}
