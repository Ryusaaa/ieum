import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ieum_app/domain/hangul_catalog.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HangulMasteryController extends Notifier<Map<String, int>> {
  static const String _prefsKey = 'ieum.hangul.mastery';
  static const int masteryThreshold = 80;

  bool _disposed = false;

  @override
  Map<String, int> build() {
    _disposed = false;
    ref.onDispose(() => _disposed = true);
    unawaited(Future<void>(_load));
    return const {};
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_disposed) {
        return;
      }
      final raw = prefs.getString(_prefsKey);
      if (raw == null || raw.isEmpty) {
        return;
      }
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final restored = <String, int>{};
      for (final entry in decoded.entries) {
        final pct = int.tryParse(entry.value.toString());
        if (pct != null) {
          restored[entry.key] = pct.clamp(0, 100);
        }
      }
      if (!_disposed) {
        state = restored;
      }
    } on MissingPluginException {
      return;
    } on PlatformException {
      return;
    }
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

  Future<void> _save(Map<String, int> data) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefsKey, jsonEncode(data));
    } on MissingPluginException {
      return;
    } on PlatformException {
      return;
    }
  }
}

final hangulMasteryProvider =
    NotifierProvider<HangulMasteryController, Map<String, int>>(
  HangulMasteryController.new,
);
