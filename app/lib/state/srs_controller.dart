import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ieum_app/domain/sm2_scheduler.dart';
import 'package:ieum_app/models/profile_models.dart';

class VocabCard {
  const VocabCard({
    required this.id,
    required this.hangul,
    required this.romanization,
    required this.meaningId,
    required this.meaningEn,
    required this.meaningKo,
    required this.state,
  });

  final String id;
  final String hangul;
  final String romanization;
  final String meaningId;
  final String meaningEn;
  final String meaningKo;
  final SrsCardState state;

  String meaningFor(PreferredLanguage language) {
    return switch (language) {
      PreferredLanguage.id => meaningId,
      PreferredLanguage.en => meaningEn,
      PreferredLanguage.ko => meaningKo,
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
  });

  final List<VocabCard> cards;
  final List<PendingReviewEvent> pendingEvents;

  List<VocabCard> dueCards(DateTime now) {
    return cards.where((c) => !c.state.dueAt.isAfter(now)).toList();
  }
}

class SrsController extends Notifier<SrsDeckState> {
  final SrsScheduler _scheduler = const Sm2Scheduler();

  @override
  SrsDeckState build() {
    final initialDue = DateTime.utc(2026, 1, 1);
    final initialState = SrsCardState(
      easeFactor: Sm2Scheduler.defaultEaseFactor,
      intervalDays: 0,
      repetitions: 0,
      dueAt: initialDue,
    );
    return SrsDeckState(
      cards: [
        VocabCard(
          id: 'seed-ieum',
          hangul: '이음',
          romanization: 'ieum',
          meaningId: 'penghubung',
          meaningEn: 'connection',
          meaningKo: '서로를 잇다',
          state: initialState,
        ),
        VocabCard(
          id: 'seed-gongbu',
          hangul: '공부',
          romanization: 'gongbu',
          meaningId: 'belajar',
          meaningEn: 'study',
          meaningKo: '배움',
          state: initialState,
        ),
      ],
      pendingEvents: const [],
    );
  }

  void reviewCard(String cardId, int grade, {DateTime? now}) {
    final reviewedAt = (now ?? DateTime.now()).toUtc();
    final updatedCards = state.cards.map((card) {
      if (card.id != cardId) {
        return card;
      }
      return card.copyWith(
          state: _scheduler.schedule(card.state, grade, reviewedAt));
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
    );
  }
}

final srsProvider =
    NotifierProvider<SrsController, SrsDeckState>(SrsController.new);
