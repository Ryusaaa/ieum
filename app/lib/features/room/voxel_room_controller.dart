import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ieum_app/features/voxel/voxel_room_layout.dart';
import 'package:ieum_app/features/voxel/voxel_scene.dart';
import 'package:shared_preferences/shared_preferences.dart';

class VoxelRoomItem {
  const VoxelRoomItem({
    required this.assetId,
    required this.label,
    required this.category,
  });

  final String assetId;
  final String label;
  final String category;
}

class VoxelRoomCatalog {
  VoxelRoomCatalog._();

  static const int gridSize = 4;

  static const List<String> categories = ['Furnitur', 'Dekor', 'Musim'];

  static const Set<String> wallIds = {'jendela_seoul', 'poster_hangul'};
  static const String rugId = 'karpet';

  static const List<VoxelRoomItem> items = [
    VoxelRoomItem(
      assetId: 'meja',
      label: 'Meja',
      category: 'Furnitur',
    ),
    VoxelRoomItem(
      assetId: 'kursi',
      label: 'Kursi',
      category: 'Furnitur',
    ),
    VoxelRoomItem(
      assetId: 'rak_buku',
      label: 'Rak',
      category: 'Furnitur',
    ),
    VoxelRoomItem(
      assetId: 'lampu_meja',
      label: 'Lampu',
      category: 'Furnitur',
    ),
    VoxelRoomItem(
      assetId: 'tanaman',
      label: 'Tanaman',
      category: 'Furnitur',
    ),
    VoxelRoomItem(
      assetId: 'peti',
      label: 'Peti',
      category: 'Furnitur',
    ),
    VoxelRoomItem(
      assetId: 'jendela_seoul',
      label: 'Jendela',
      category: 'Dekor',
    ),
    VoxelRoomItem(
      assetId: 'poster_hangul',
      label: 'Poster',
      category: 'Dekor',
    ),
    VoxelRoomItem(
      assetId: 'karpet',
      label: 'Karpet',
      category: 'Dekor',
    ),
    VoxelRoomItem(
      assetId: 'musim_semi',
      label: 'Sakura',
      category: 'Musim',
    ),
    VoxelRoomItem(
      assetId: 'chuseok',
      label: 'Chuseok',
      category: 'Musim',
    ),
    VoxelRoomItem(
      assetId: 'seollal',
      label: 'Seollal',
      category: 'Musim',
    ),
  ];

  static bool accepts(String itemId, int slot) => VoxelRoomSlots.accepts(
        wallIds.contains(itemId)
            ? VoxelItemKind.wall
            : itemId == rugId
                ? VoxelItemKind.rug
                : VoxelItemKind.floor,
        slot,
      );

  static List<String> get placeableAssetIds =>
      items.map((item) => item.assetId).toList(growable: false);

  static List<VoxelRoomItem> itemsForCategory(String category) =>
      items.where((item) => item.category == category).toList(growable: false);

  static String unlockRequirementFor(String assetId) => switch (assetId) {
        'poster_hangul' => 'hangul',
        'rak_buku' => 'partikel',
        'lampu_meja' => 'konjugasi',
        'karpet' => 'ekspresi',
        'peti' => 'penghubung',
        'musim_semi' || 'chuseok' || 'seollal' => 'milestone_3',
        _ => 'starter',
      };
}

class VoxelRoomState {
  const VoxelRoomState({
    required this.tiles,
    required this.selectedAssetId,
  });

  final Map<int, String> tiles;
  final String? selectedAssetId;

  VoxelRoomState copyWith({
    Map<int, String>? tiles,
    String? selectedAssetId,
    bool clearSelected = false,
  }) {
    return VoxelRoomState(
      tiles: tiles ?? this.tiles,
      selectedAssetId:
          clearSelected ? null : (selectedAssetId ?? this.selectedAssetId),
    );
  }
}

class VoxelRoomController extends Notifier<VoxelRoomState> {
  static const String _prefsKey = 'ieum.voxel_room.tiles.v2';

  bool _disposed = false;

  @override
  VoxelRoomState build() {
    _disposed = false;
    ref.onDispose(() => _disposed = true);
    unawaited(Future<void>(_load));
    return const VoxelRoomState(
      tiles: {0: 'rak_buku', 5: 'meja', 12: 'tanaman', 17: 'jendela_seoul'},
      selectedAssetId: 'kursi',
    );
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
      final restored = <int, String>{};
      for (final entry in decoded.entries) {
        final idx = int.tryParse(entry.key);
        if (idx != null) {
          restored[idx] = entry.value.toString();
        }
      }
      if (!_disposed) {
        state = state.copyWith(tiles: restored);
      }
    } on MissingPluginException {
      return;
    } on PlatformException {
      return;
    }
  }

  void selectBrush(String? assetId) {
    if (assetId == null) {
      state = state.copyWith(clearSelected: true);
    } else {
      state = state.copyWith(selectedAssetId: assetId);
    }
  }

  void tapTile(int slot) {
    final updated = Map<int, String>.from(state.tiles);
    final brush = state.selectedAssetId;
    final current = updated[slot];
    if (brush == null) {
      if (updated.remove(slot) == null) {
        return;
      }
    } else if (!VoxelRoomCatalog.accepts(brush, slot)) {
      return;
    } else if (current != null && roomItemId(current) == brush) {
      updated[slot] = '$brush@${(roomItemTurns(current) + 1) % 4}';
    } else {
      updated[slot] = brush;
    }
    _commit(updated);
  }

  void moveItem(int from, int to) {
    final value = state.tiles[from];
    if (value == null ||
        state.tiles.containsKey(to) ||
        !VoxelRoomCatalog.accepts(roomItemId(value), to)) {
      return;
    }
    final updated = Map<int, String>.from(state.tiles)
      ..remove(from)
      ..[to] = value;
    _commit(updated);
  }

  void _commit(Map<int, String> updated) {
    state = state.copyWith(tiles: updated);
    unawaited(_save(updated));
  }

  Future<void> _save(Map<int, String> tiles) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final map = tiles.map((k, v) => MapEntry(k.toString(), v));
      await prefs.setString(_prefsKey, jsonEncode(map));
    } on MissingPluginException {
      return;
    } on PlatformException {
      return;
    }
  }
}

final voxelRoomProvider = NotifierProvider<VoxelRoomController, VoxelRoomState>(
  VoxelRoomController.new,
);
