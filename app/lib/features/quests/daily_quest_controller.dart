import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum DailyQuestKind { reviewCards, tutorChat, drillPractice }

class DailyQuestItem {
  const DailyQuestItem({
    required this.kind,
    required this.progress,
    required this.target,
    required this.claimed,
  });

  final DailyQuestKind kind;
  final int progress;
  final int target;
  final bool claimed;

  bool get isCompleted => progress >= target;

  DailyQuestItem copyWith({int? progress, bool? claimed}) {
    return DailyQuestItem(
      kind: kind,
      progress: progress ?? this.progress,
      target: target,
      claimed: claimed ?? this.claimed,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'kind': kind.name,
      'progress': progress,
      'target': target,
      'claimed': claimed,
    };
  }
}

class DailyQuestState {
  const DailyQuestState({
    required this.dateKey,
    required this.quests,
  });

  final String dateKey;
  final List<DailyQuestItem> quests;

  bool get allCompleted => quests.every((q) => q.isCompleted);
  bool get rewardClaimed => quests.every((q) => q.claimed);
}

class DailyQuestController extends Notifier<DailyQuestState> {
  static const String _prefsKeyPrefix = 'ieum.quests.';

  bool _disposed = false;

  @override
  DailyQuestState build() {
    _disposed = false;
    ref.onDispose(() => _disposed = true);
    final today = _todayKey();
    unawaited(Future<void>(() => _load(today)));
    return _defaultFor(today);
  }

  static String _todayKey() {
    final now = DateTime.now().toUtc();
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    return '${now.year}-$m-$d';
  }

  DailyQuestState _defaultFor(String dateKey) {
    return DailyQuestState(
      dateKey: dateKey,
      quests: const [
        DailyQuestItem(
          kind: DailyQuestKind.reviewCards,
          progress: 0,
          target: 5,
          claimed: false,
        ),
        DailyQuestItem(
          kind: DailyQuestKind.tutorChat,
          progress: 0,
          target: 1,
          claimed: false,
        ),
        DailyQuestItem(
          kind: DailyQuestKind.drillPractice,
          progress: 0,
          target: 1,
          claimed: false,
        ),
      ],
    );
  }

  Future<void> _load(String dateKey) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_disposed) {
        return;
      }
      final raw = prefs.getString('$_prefsKeyPrefix$dateKey');
      if (raw == null || raw.isEmpty) {
        return;
      }
      final list = jsonDecode(raw) as List<dynamic>;
      final parsed = list.map((e) {
        final m = e as Map<String, dynamic>;
        final kind = DailyQuestKind.values.firstWhere(
          (k) => k.name == m['kind'],
          orElse: () => DailyQuestKind.reviewCards,
        );
        return DailyQuestItem(
          kind: kind,
          progress: m['progress'] as int? ?? 0,
          target: m['target'] as int? ?? 1,
          claimed: m['claimed'] as bool? ?? false,
        );
      }).toList();
      if (!_disposed && parsed.isNotEmpty) {
        state = DailyQuestState(dateKey: dateKey, quests: parsed);
      }
    } on MissingPluginException {
      return;
    } on PlatformException {
      return;
    }
  }

  void increment(DailyQuestKind kind, {int amount = 1}) {
    final updated = state.quests.map((q) {
      if (q.kind != kind) {
        return q;
      }
      final next = (q.progress + amount).clamp(0, q.target);
      return q.copyWith(progress: next);
    }).toList();
    state = DailyQuestState(dateKey: state.dateKey, quests: updated);
    unawaited(_save());
  }

  void claimReward() {
    if (!state.allCompleted) {
      return;
    }
    final updated = state.quests.map((q) => q.copyWith(claimed: true)).toList();
    state = DailyQuestState(dateKey: state.dateKey, quests: updated);
    unawaited(_save());
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(state.quests.map((q) => q.toJson()).toList());
      await prefs.setString('$_prefsKeyPrefix${state.dateKey}', encoded);
    } on MissingPluginException {
      return;
    } on PlatformException {
      return;
    }
  }
}

final dailyQuestProvider =
    NotifierProvider<DailyQuestController, DailyQuestState>(
  DailyQuestController.new,
);
