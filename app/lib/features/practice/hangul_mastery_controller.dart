import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ieum_app/domain/hangul_catalog.dart';
import 'package:ieum_app/state/progress_store.dart';

class HangulMasteryController extends Notifier<Map<String, int>> {
  static const int masteryThreshold = 80;

  bool _disposed = false;
  String _accountKey = 'local';
  Future<void> _hydrateFuture = Future<void>.value();

  Future<void> ensureHydrated() => _hydrateFuture;

  @override
  Map<String, int> build() {
    _disposed = false;
    ref.onDispose(() => _disposed = true);
    _accountKey = ref.watch(progressAccountIdProvider);
    _hydrateFuture = _load(_accountKey);
    return const {};
  }

  Future<void> _load(String accountKey) async {
    final restored = await ref
        .read(progressStoreProvider)
        .loadHangulMasteryWithMigration(accountKey);
    if (_disposed || _accountKey != accountKey || restored == null) {
      return;
    }
    if (state.isEmpty) {
      state = restored;
      return;
    }
    final merged = Map<String, int>.from(restored);
    for (final entry in state.entries) {
      merged[entry.key] = entry.value;
    }
    state = merged;
  }

  int percentOf(String glyph) => (state[glyph] ?? 0).clamp(0, 100);

  void recordSuccess(String glyph, {int delta = 25}) {
    final current = percentOf(glyph);
    final next = (current + delta).clamp(0, 100);
    final updated = Map<String, int>.from(state)..[glyph] = next;
    state = updated;
    unawaited(_save(updated));
  }

  void recordMiss(String glyph, {int delta = 10}) {
    final current = percentOf(glyph);
    final next = (current - delta).clamp(0, 100);
    final updated = Map<String, int>.from(state)..[glyph] = next;
    state = updated;
    unawaited(_save(updated));
  }

  double overallAverage() {
    if (HangulCatalog.entries.isEmpty) {
      return 0;
    }
    var sum = 0;
    for (final entry in HangulCatalog.entries) {
      sum += percentOf(entry.glyph);
    }
    return sum / HangulCatalog.entries.length;
  }

  int masteredCount() {
    return HangulCatalog.entries
        .where((e) => percentOf(e.glyph) >= masteryThreshold)
        .length;
  }

  Future<void> _save(Map<String, int> data) {
    return ref.read(progressStoreProvider).saveHangulMastery(_accountKey, data);
  }
}

final hangulMasteryProvider =
    NotifierProvider<HangulMasteryController, Map<String, int>>(
  HangulMasteryController.new,
);
