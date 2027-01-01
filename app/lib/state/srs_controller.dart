import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ieum_app/domain/sm2_scheduler.dart';
import 'package:ieum_app/features/content/content_models.dart';
import 'package:ieum_app/models/profile_models.dart';
import 'package:ieum_app/state/progress_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

class VocabCard {
  const VocabCard({
    required this.id,
    required this.hangul,
    required this.romanization,
    required this.meaningId,
    required this.meaningEn,
    required this.meaningKo,
    required this.state,
    this.exampleKo = '',
    this.exampleId = '',
    this.exampleEn = '',
    this.sourceBookSlug,
    this.sourceBookTitle = '',
    this.isMachineTranslated = false,
  });

  final String id;
  final String hangul;
  final String romanization;
  final String meaningId;
  final String meaningEn;
  final String meaningKo;
  final SrsCardState state;
  final String exampleKo;
  final String exampleId;
  final String exampleEn;
  final String? sourceBookSlug;
  final String sourceBookTitle;
  final bool isMachineTranslated;

  String meaningFor(PreferredLanguage language) {
    return switch (language) {
      PreferredLanguage.id => meaningId.isNotEmpty ? meaningId : meaningEn,
      PreferredLanguage.en => meaningEn,
      PreferredLanguage.ko => meaningKo.isNotEmpty ? meaningKo : hangul,
    };
  }

  bool isFallbackEnglishFor(PreferredLanguage language) {
    return language == PreferredLanguage.id &&
        meaningId.isEmpty &&
        meaningEn.isNotEmpty;
  }

  String exampleTranslationFor(PreferredLanguage language) {
    return switch (language) {
      PreferredLanguage.id => exampleId,
      PreferredLanguage.en => exampleEn,
      PreferredLanguage.ko => exampleKo,
    };
  }

  VocabCard copyWith({SrsCardState? state}) {
    return VocabCard(
      id: id,
      hangul: hangul,
      romanization: romanization,
      meaningId: meaningId,
      meaningEn: meaningEn,
      meaningKo: meaningKo,
      state: state ?? this.state,
      exampleKo: exampleKo,
      exampleId: exampleId,
      exampleEn: exampleEn,
      sourceBookSlug: sourceBookSlug,
      sourceBookTitle: sourceBookTitle,
      isMachineTranslated: isMachineTranslated,
    );
  }
}

class PendingReviewEvent {
  const PendingReviewEvent({
    required this.clientEventId,
    required this.cardId,
    required this.grade,
    required this.reviewedAt,
  });

  final String clientEventId;
  final String cardId;
  final int grade;
  final DateTime reviewedAt;
}

class SrsDeckState {
  const SrsDeckState({
    required this.cards,
    required this.pendingEvents,
    this.activeSourceLabel = 'Bawaan Ieum',
    this.reportedTranslationIds = const <String>{},
    this.archivedCards = const <String, SrsCardState>{},
  });

  final List<VocabCard> cards;
  final List<PendingReviewEvent> pendingEvents;
  final String activeSourceLabel;
  final Set<String> reportedTranslationIds;
  final Map<String, SrsCardState> archivedCards;

  List<VocabCard> dueCards(DateTime now) {
    return cards.where((c) => !c.state.dueAt.isAfter(now)).toList();
  }
}

class SrsController extends Notifier<SrsDeckState> {
  static const String _reportedTranslationsKey =
      'ieum_reported_vocab_translations_v1';

  final SrsScheduler _scheduler = const Sm2Scheduler();
  bool _disposed = false;
  String _accountKey = 'local';
  Map<String, SrsCardState> _persistedCards = {};
  final Set<String> _reviewedInSession = {};
  Future<void> _hydrateFuture = Future<void>.value();

  Future<void> ensureHydrated() => _hydrateFuture;

  static List<VocabCard> _starterDeck(SrsCardState initialState) {
    const raw = [
      (
        'seed-ieum',
        '이음',
        'ieum',
        'penghubung',
        'connection',
        '서로를 잇다',
        '우리는 한국어로 마음을 이어요.',
        'Kita menghubungkan hati lewat bahasa Korea.',
        'We connect hearts through Korean.'
      ),
      (
        'seed-gongbu',
        '공부',
        'gongbu',
        'belajar',
        'study',
        '배움',
        '매일 한국어 공부를 해요.',
        'Saya belajar bahasa Korea setiap hari.',
        'I study Korean every day.'
      ),
      (
        'seed-annyeong',
        '안녕하세요',
        'annyeonghaseyo',
        'halo / apa kabar',
        'hello',
        '인사말',
        '선생님, 안녕하세요!',
        'Halo, guru!',
        'Hello, teacher!'
      ),
      (
        'seed-gamsa',
        '감사합니다',
        'gamsahamnida',
        'terima kasih',
        'thank you',
        '고마움 표현',
        '도와주셔서 감사합니다.',
        'Terima kasih sudah membantu.',
        'Thank you for helping.'
      ),
      (
        'seed-hakgyo',
        '학교',
        'hakgyo',
        'sekolah',
        'school',
        '배우는 곳',
        '아침에 학교에 갑니다.',
        'Pagi hari saya pergi ke sekolah.',
        'I go to school in the morning.'
      ),
      (
        'seed-doseogwan',
        '도서관',
        'doseogwan',
        'perpustakaan',
        'library',
        '책 읽는 곳',
        '도서관에서 책을 빌렸어요.',
        'Saya meminjam buku di perpustakaan.',
        'I borrowed a book at the library.'
      ),
      (
        'seed-seonsaengnim',
        '선생님',
        'seonsaengnim',
        'guru',
        'teacher',
        '가르치는 분',
        '선생님께서 문법을 설명해요.',
        'Guru menjelaskan tata bahasa.',
        'The teacher explains grammar.'
      ),
      (
        'seed-haksaeng',
        '학생',
        'haksaeng',
        'siswa / pelajar',
        'student',
        '배우는 사람',
        '저는 한국어 학생이에요.',
        'Saya adalah pelajar bahasa Korea.',
        'I am a Korean language student.'
      ),
      (
        'seed-chingu',
        '친구',
        'chingu',
        'teman',
        'friend',
        '가까운 벗',
        '주말에 친구를 만나요.',
        'Akhir pekan saya bertemu teman.',
        'I meet my friend on the weekend.'
      ),
      (
        'seed-gajok',
        '가족',
        'gajok',
        'keluarga',
        'family',
        '부모와 형제',
        '가족과 저녁을 먹어요.',
        'Saya makan malam bersama keluarga.',
        'I eat dinner with my family.'
      ),
      (
        'seed-jip',
        '집',
        'jip',
        'rumah',
        'home',
        '사는 곳',
        '수업 후에 집에 돌아가요.',
        'Setelah kelas saya pulang ke rumah.',
        'I return home after class.'
      ),
      (
        'seed-mul',
        '물',
        'mul',
        'air',
        'water',
        '마시는 액체',
        '시원한 물을 한 잔 주세요.',
        'Tolong beri segelas air dingin.',
        'Please give me a glass of cold water.'
      ),
      (
        'seed-bap',
        '밥',
        'bap',
        'nasi / makan',
        'rice / meal',
        '끼니 음식',
        '점심에 맛있는 밥을 먹어요.',
        'Siang ini makan nasi yang lezat.',
        'I eat delicious rice for lunch.'
      ),
      (
        'seed-keopi',
        '커피',
        'keopi',
        'kopi',
        'coffee',
        '카페 음료',
        '공부하면서 커피를 마셔요.',
        'Saya minum kopi sambil belajar.',
        'I drink coffee while studying.'
      ),
      (
        'seed-sigan',
        '시간',
        'sigan',
        'waktu',
        'time',
        '시각과 동안',
        '내일 시간이 있어요?',
        'Apakah besok ada waktu?',
        'Do you have time tomorrow?'
      ),
      (
        'seed-oneul',
        '오늘',
        'oneul',
        'hari ini',
        'today',
        '지금 날짜',
        '오늘 날씨가 참 맑아요.',
        'Hari ini cuacanya sangat cerah.',
        'The weather is very clear today.'
      ),
      (
        'seed-naeil',
        '내일',
        'naeil',
        'besok',
        'tomorrow',
        '오늘 다음 날',
        '내일 아침에 일찍 일어나요.',
        'Besok pagi saya bangun pagi-pagi.',
        'I wake up early tomorrow morning.'
      ),
      (
        'seed-hangugeo',
        '한국어',
        'hangugeo',
        'bahasa Korea',
        'Korean language',
        '한국의 말',
        '한국어 발음이 점점 좋아져요.',
        'Pelafalan bahasa Korea semakin membaik.',
        'My Korean pronunciation is getting better.'
      ),
      (
        'seed-siheom',
        '시험',
        'siheom',
        'ujian',
        'exam',
        '실력 평가',
        '다음 달에 TOPIK 시험을 봐요.',
        'Bulan depan saya ikut ujian TOPIK.',
        'I will take the TOPIK exam next month.'
      ),
      (
        'seed-yeonseup',
        '연습',
        'yeonseup',
        'latihan',
        'practice',
        '반복 학습',
        '말하기 연습을 꾸준히 해요.',
        'Saya rutin latihan berbicara.',
        'I practice speaking consistently.'
      ),
      (
        'seed-deutgi',
        '듣기',
        'deutgi',
        'mendengar',
        'listening',
        '소리 이해',
        '듣기 문제를 다시 들었어요.',
        'Saya mendengarkan ulang soal listening.',
        'I listened to the listening question again.'
      ),
      (
        'seed-ilgi',
        '읽기',
        'ilgi',
        'membaca',
        'reading',
        '글 이해',
        '짧은 한국어 글을 읽어요.',
        'Saya membaca teks pendek bahasa Korea.',
        'I read a short Korean passage.'
      ),
      (
        'seed-sseugi',
        '쓰기',
        'sseugi',
        'menulis',
        'writing',
        '글 작성',
        '매일 일기 쓰기를 연습해요.',
        'Setiap hari saya berlatih menulis buku harian.',
        'I practice writing a diary every day.'
      ),
      (
        'seed-jilmun',
        '질문',
        'jilmun',
        'pertanyaan',
        'question',
        '묻는 말',
        '모르는 단어는 질문하세요.',
        'Silakan tanya kosakata yang belum tahu.',
        'Please ask about words you do not know.'
      ),
    ];
    return [
      for (final item in raw)
        VocabCard(
          id: item.$1,
          hangul: item.$2,
          romanization: item.$3,
          meaningId: item.$4,
          meaningEn: item.$5,
          meaningKo: item.$6,
          state: initialState,
          exampleKo: item.$7,
          exampleId: item.$8,
          exampleEn: item.$9,
        ),
    ];
  }

  @override
  SrsDeckState build() {
    _disposed = false;
    ref.onDispose(() {
      _disposed = true;
    });
    _accountKey = ref.watch(progressAccountIdProvider);
    _persistedCards = {};
    _reviewedInSession.clear();
    _hydrateFuture = _hydrateState(_accountKey);
    final initialDue = DateTime.utc(2026, 1, 1);
    final initialState = SrsCardState(
      easeFactor: Sm2Scheduler.defaultEaseFactor,
      intervalDays: 0,
      repetitions: 0,
      dueAt: initialDue,
    );
    return SrsDeckState(
      cards: _starterDeck(initialState),
      pendingEvents: const [],
    );
  }

  Future<void> _hydrateState(String accountKey) async {
    await Future.wait([
      _hydrateReportedTranslations(),
      _hydratePersistedCards(accountKey),
    ]);
  }

  Future<void> _hydratePersistedCards(String accountKey) async {
    final saved = await ref.read(progressStoreProvider).loadSrsCards(
          accountKey,
        );
    if (_disposed || _accountKey != accountKey || saved == null) {
      return;
    }
    _persistedCards = Map<String, SrsCardState>.from(saved.cards);
    final mergedArchived = Map<String, SrsCardState>.from(saved.archived)
      ..addAll(state.archivedCards);
    final updatedCards = state.cards.map((card) {
      if (_reviewedInSession.contains(card.id)) {
        return card;
      }
      final savedCard = _persistedCards[card.id];
      return savedCard == null ? card : card.copyWith(state: savedCard);
    }).toList();
    state = SrsDeckState(
      cards: updatedCards,
      pendingEvents: state.pendingEvents,
      activeSourceLabel: state.activeSourceLabel,
      reportedTranslationIds: state.reportedTranslationIds,
      archivedCards: mergedArchived,
    );
  }

  Future<void> _hydrateReportedTranslations() async {
    final prefs = await SharedPreferences.getInstance();
    if (_disposed) {
      return;
    }
    final saved = prefs.getStringList(_reportedTranslationsKey) ?? const [];
    if (saved.isEmpty || _disposed) {
      return;
    }
    state = SrsDeckState(
      cards: state.cards,
      pendingEvents: state.pendingEvents,
      activeSourceLabel: state.activeSourceLabel,
      reportedTranslationIds: saved.toSet(),
      archivedCards: state.archivedCards,
    );
  }

  Future<void> reportTranslationIssue(String cardId) async {
    final next = Set<String>.from(state.reportedTranslationIds)..add(cardId);
    state = SrsDeckState(
      cards: state.cards,
      pendingEvents: state.pendingEvents,
      activeSourceLabel: state.activeSourceLabel,
      reportedTranslationIds: next,
      archivedCards: state.archivedCards,
    );
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _reportedTranslationsKey,
      next.toList(growable: false),
    );
  }

  void reviewCard(String cardId, int grade, {DateTime? now}) {
    final reviewedAt = (now ?? ref.read(progressClockProvider)()).toUtc();
    final updatedCards = state.cards.map((card) {
      if (card.id != cardId) {
        return card;
      }
      final nextState = _scheduler.schedule(card.state, grade, reviewedAt);
      _persistedCards[cardId] = nextState;
      _reviewedInSession.add(cardId);
      return card.copyWith(state: nextState);
    }).toList();
    final event = PendingReviewEvent(
      clientEventId: '$cardId-${reviewedAt.microsecondsSinceEpoch}',
      cardId: cardId,
      grade: grade,
      reviewedAt: reviewedAt,
    );
    state = SrsDeckState(
      cards: updatedCards,
      pendingEvents: [...state.pendingEvents, event],
      activeSourceLabel: state.activeSourceLabel,
      reportedTranslationIds: state.reportedTranslationIds,
      archivedCards: state.archivedCards,
    );
    unawaited(_persistDeck());
  }

  Future<void> _persistDeck() {
    final allCards = Map<String, SrsCardState>.from(_persistedCards);
    for (final card in state.cards) {
      if (card.state.repetitions > 0 || card.state.intervalDays > 0) {
        allCards[card.id] = card.state;
      }
    }
    return ref.read(progressStoreProvider).saveSrsCards(
          _accountKey,
          PersistedSrsData(
            cards: allCards,
            archived: state.archivedCards,
          ),
        );
  }

  void syncDownloadedBookVocab(
    List<({String bookSlug, String bookTitle, List<ContentItem> items})> books,
  ) {
    final existingStates = <String, SrsCardState>{
      for (final card in state.cards) card.id: card.state,
    };
    final updatedArchived = Map<String, SrsCardState>.from(state.archivedCards);
    final syncedSlugs = books.map((b) => b.bookSlug).toSet();
    final initialDue = DateTime.utc(2026, 1, 1);
    final initialState = SrsCardState(
      easeFactor: Sm2Scheduler.defaultEaseFactor,
      intervalDays: 0,
      repetitions: 0,
      dueAt: initialDue,
    );

    final bookCards = <VocabCard>[];
    final activeIds = <String>{};
    final titles = <String>[];
    for (final book in books) {
      var countForBook = 0;
      for (final item in book.items) {
        if (item.type != 'kartu_kosakata') {
          continue;
        }
        final korean = item.koreanText.trim();
        final meaningEn = item.secondaryText.trim();
        final meaningId = (item.payload['meaning_id'] as String? ?? '').trim();
        final meaningKo = (item.payload['meaning_ko'] as String? ?? '').trim();
        final isMachine =
            item.payload['translation'] == 'machine' && meaningId.isNotEmpty;
        if (korean.isEmpty || (meaningEn.isEmpty && meaningId.isEmpty)) {
          continue;
        }
        final cardId = '${book.bookSlug}:${item.effectiveKey}';
        final legacyId = '${book.bookSlug}:${item.id}';
        final restoredState = existingStates[cardId] ??
            existingStates[legacyId] ??
            _persistedCards[cardId] ??
            _persistedCards[legacyId] ??
            updatedArchived.remove(cardId) ??
            updatedArchived.remove(legacyId) ??
            initialState;
        final example = (item.payload['example'] as String? ?? '').trim();
        final romanization =
            (item.payload['romanization'] as String? ?? '').trim();
        activeIds.add(cardId);
        bookCards.add(
          VocabCard(
            id: cardId,
            hangul: korean,
            romanization: romanization,
            meaningId: meaningId,
            meaningEn: meaningEn,
            meaningKo: meaningKo,
            state: restoredState,
            exampleKo: example,
            exampleId: meaningId,
            exampleEn: meaningEn,
            sourceBookSlug: book.bookSlug,
            sourceBookTitle: book.bookTitle,
            isMachineTranslated: isMachine,
          ),
        );
        countForBook++;
      }
      if (countForBook > 0) {
        titles.add(book.bookTitle);
      }
    }

    for (final card in state.cards) {
      if (syncedSlugs.contains(card.sourceBookSlug) &&
          !activeIds.contains(card.id)) {
        updatedArchived[card.id] = card.state;
      }
    }

    if (bookCards.isEmpty &&
        updatedArchived.length == state.archivedCards.length) {
      return;
    }

    final label = titles.isEmpty
        ? 'Bawaan Ieum'
        : titles.length == 1
            ? titles.first
            : '${titles.first} +${titles.length - 1} buku';
    state = SrsDeckState(
      cards: bookCards.isEmpty ? state.cards : bookCards,
      pendingEvents: state.pendingEvents,
      activeSourceLabel: bookCards.isEmpty ? state.activeSourceLabel : label,
      reportedTranslationIds: state.reportedTranslationIds,
      archivedCards: updatedArchived,
    );
    unawaited(_persistDeck());
  }

  void resetAllCards() {
    final initialDue = DateTime.utc(2026, 1, 1);
    final initialState = SrsCardState(
      easeFactor: Sm2Scheduler.defaultEaseFactor,
      intervalDays: 0,
      repetitions: 0,
      dueAt: initialDue,
    );
    _persistedCards.clear();
    _reviewedInSession.clear();
    state = SrsDeckState(
      cards: _starterDeck(initialState),
      pendingEvents: const [],
    );
    unawaited(ref.read(progressStoreProvider).clearSrsCards(_accountKey));
  }
}

final srsProvider =
    NotifierProvider<SrsController, SrsDeckState>(SrsController.new);
