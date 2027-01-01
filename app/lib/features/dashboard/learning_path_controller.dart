import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ieum_app/domain/hangul_catalog.dart';
import 'package:ieum_app/domain/learning_path.dart';
import 'package:ieum_app/features/practice/grammar_checkpoint_controller.dart';
import 'package:ieum_app/features/practice/hangul_mastery_controller.dart';
import 'package:ieum_app/state/progress_store.dart';
import 'package:ieum_app/state/srs_controller.dart';

class LearningPathState {
  const LearningPathState({
    required this.nodes,
    required this.placementUnlocked,
    required this.unlockedFurnitureIds,
    required this.newlyGrantedFurnitureIds,
  });

  final List<LearningIslandNode> nodes;
  final Set<LearningIslandId> placementUnlocked;
  final Set<String> unlockedFurnitureIds;
  final Set<String> newlyGrantedFurnitureIds;

  LearningIslandNode nodeFor(LearningIslandId id) {
    return nodes.firstWhere((n) => n.id == id);
  }
}

class LearningPathController extends Notifier<LearningPathState> {
  bool _disposed = false;
  String _accountKey = 'local';
  Set<LearningIslandId> _placementUnlocked = const {};
  Set<String> _claimedRewards = const {};

  @override
  LearningPathState build() {
    _disposed = false;
    ref.onDispose(() => _disposed = true);
    _accountKey = ref.watch(progressAccountIdProvider);

    final hangulMap = ref.watch(hangulMasteryProvider);
    final grammarState = ref.watch(grammarCheckpointProvider);
    final srsDeck = ref.watch(srsProvider);

    unawaited(_hydrate(_accountKey));

    return _computeState(
      hangulMap: hangulMap,
      grammarProgress: grammarState.progressByCategory,
      srsCardsTotal: srsDeck.cards.length,
      srsCardsMastered:
          srsDeck.cards.where((c) => c.state.repetitions >= 2).length,
      newlyGranted: const {},
    );
  }

  Future<void> _hydrate(String accountKey) async {
    final loaded =
        await ref.read(progressStoreProvider).loadLearningPath(accountKey);
    if (_disposed || _accountKey != accountKey) {
      return;
    }
    _placementUnlocked = {
      ..._placementUnlocked,
      for (final raw in loaded.placementUnlocked)
        ...LearningIslandId.values.where((id) => id.name == raw),
    };
    _claimedRewards = {..._claimedRewards, ...loaded.claimedRewards};
    _recomputeAndSync();
  }

  LearningPathState _computeState({
    required Map<String, HangulLetterProgress> hangulMap,
    required Map<String, GrammarCategoryProgress> grammarProgress,
    required int srsCardsTotal,
    required int srsCardsMastered,
    required Set<String> newlyGranted,
  }) {
    final hangulTotal = HangulCatalog.entries.length;
    final hangulMastered = hangulMap.values.where((p) => p.isMastered).length;

    final partikel = grammarProgress['partikel'];
    final partikelPct = _grammarProgressPercent(partikel);
    final partikelMastered = partikel?.status == GrammarMasteryStatus.mastered;

    final konjugasi = grammarProgress['konjugasi'];
    final konjugasiPct = _grammarProgressPercent(konjugasi);
    final konjugasiMastered =
        konjugasi?.status == GrammarMasteryStatus.mastered;

    final ekspresiPct = srsCardsTotal == 0
        ? 0
        : ((srsCardsMastered * 100) ~/ srsCardsTotal).clamp(0, 100);
    final ekspresiMastered =
        srsCardsTotal > 0 && srsCardsMastered >= srsCardsTotal;

    final penghubung = grammarProgress['penghubung'];
    final penghubungPct = _grammarProgressPercent(penghubung);
    final penghubungMastered =
        penghubung?.status == GrammarMasteryStatus.mastered;

    final nodes = LearningPathEngine.buildPath(
      hangulMasteredCount: hangulMastered,
      hangulTotalCount: hangulTotal,
      partikelProgressPercent: partikelPct,
      partikelMastered: partikelMastered,
      konjugasiProgressPercent: konjugasiPct,
      konjugasiMastered: konjugasiMastered,
      ekspresiProgressPercent: ekspresiPct,
      ekspresiMastered: ekspresiMastered,
      penghubungProgressPercent: penghubungPct,
      penghubungMastered: penghubungMastered,
      placementUnlockedIslands: _placementUnlocked,
    );

    final masteredSet = {
      for (final node in nodes)
        if (node.isMastered) node.id,
    };

    final rewardResult = LearningPathEngine.grantRewardsForMastered(
      masteredIslands: masteredSet,
      alreadyClaimed: _claimedRewards,
    );

    return LearningPathState(
      nodes: nodes,
      placementUnlocked: _placementUnlocked,
      unlockedFurnitureIds: rewardResult.allUnlocked,
      newlyGrantedFurnitureIds: newlyGranted,
    );
  }

  int _grammarProgressPercent(GrammarCategoryProgress? progress) {
    if (progress == null) {
      return 0;
    }
    if (progress.status == GrammarMasteryStatus.mastered) {
      return 100;
    }
    if (progress.status == GrammarMasteryStatus.passed) {
      return 90;
    }
    return (progress.completedCp * 20).clamp(0, 80);
  }

  void _recomputeAndSync({Set<String> newlyGranted = const {}}) {
    final hangulMap = ref.read(hangulMasteryProvider);
    final grammarState = ref.read(grammarCheckpointProvider);
    final srsDeck = ref.read(srsProvider);

    state = _computeState(
      hangulMap: hangulMap,
      grammarProgress: grammarState.progressByCategory,
      srsCardsTotal: srsDeck.cards.length,
      srsCardsMastered:
          srsDeck.cards.where((c) => c.state.repetitions >= 2).length,
      newlyGranted: newlyGranted,
    );
  }

  Set<String> syncMasteryRewards() {
    final masteredSet = {
      for (final node in state.nodes)
        if (node.isMastered) node.id,
    };
    final result = LearningPathEngine.grantRewardsForMastered(
      masteredIslands: masteredSet,
      alreadyClaimed: _claimedRewards,
    );
    if (result.newlyGranted.isNotEmpty) {
      _claimedRewards = {..._claimedRewards, ...result.newlyGranted};
      unawaited(_persist());
      _recomputeAndSync(newlyGranted: result.newlyGranted);
    }
    return result.newlyGranted;
  }

  Future<PlacementEvaluation> submitPlacementTest({
    required LearningIslandId islandId,
    required Map<String, int> answers,
  }) async {
    final questions = PlacementTestBank.questionsFor(islandId);
    final evaluation = LearningPathEngine.evaluatePlacement(
      islandId: islandId,
      questions: questions,
      answers: answers,
    );
    if (evaluation.passed && !_placementUnlocked.contains(islandId)) {
      _placementUnlocked = {..._placementUnlocked, islandId};
      await _persist();
      _recomputeAndSync();
    }
    return evaluation;
  }

  Future<void> _persist() {
    return ref.read(progressStoreProvider).saveLearningPath(
          _accountKey,
          placementUnlocked: _placementUnlocked.map((e) => e.name).toSet(),
          claimedRewards: _claimedRewards,
        );
  }
}

final learningPathProvider =
    NotifierProvider<LearningPathController, LearningPathState>(
  LearningPathController.new,
);
