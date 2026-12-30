import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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

  static const List<VoxelRoomItem> items = [
    VoxelRoomItem(
      assetId: 'world.learning_objects.learning_path_node',
      label: 'Meja',
      category: 'Furnitur',
    ),
    VoxelRoomItem(
      assetId: 'world.hangul.hangul_tile_consonant',
      label: 'Kursi',
      category: 'Furnitur',
    ),
    VoxelRoomItem(
      assetId: 'world.learning_objects.vocab_book',
      label: 'Rak',
      category: 'Furnitur',
    ),
    VoxelRoomItem(
      assetId: 'ui.icon.flame',
      label: 'Lampu',
      category: 'Furnitur',
    ),
    VoxelRoomItem(
      assetId: 'world.learning_objects.srs_flashcard',
      label: 'Tanaman',
      category: 'Furnitur',
    ),
    VoxelRoomItem(
      assetId: 'world.topik_objects.topik_reading_object',
      label: 'Jendela',
      category: 'Furnitur',
    ),
    VoxelRoomItem(
      assetId: 'world.topik_objects.topik_writing_object',
      label: 'Poster',
      category: 'Furnitur',
    ),
    VoxelRoomItem(
      assetId: 'world.learning_objects.progress_trophy',
      label: 'Karpet',
      category: 'Furnitur',
    ),
    VoxelRoomItem(
      assetId: 'world.learning_objects.tutor_chat_bubble',
      label: 'Papan',
      category: 'Dekor',
    ),
    VoxelRoomItem(
      assetId: 'ui.icon.speaker',
      label: 'Speaker',
      category: 'Dekor',
    ),
    VoxelRoomItem(
      assetId: 'ui.icon.mic',
      label: 'Mikrofon',
      category: 'Dekor',
    ),
    VoxelRoomItem(
      assetId: 'world.topik_objects.topik_listening_object',
      label: 'Headset',
      category: 'Dekor',
    ),
    VoxelRoomItem(
      assetId: 'world.topik_objects.topik_timer_target',
      label: 'Jam Musim',
      category: 'Musim',
    ),
    VoxelRoomItem(
      assetId: 'sprite.v04.world_island1_float',
      label: 'Sakura',
      category: 'Musim',
    ),
    VoxelRoomItem(
      assetId: 'sprite.v04.world_island2_float',
      label: 'Pantai',
      category: 'Musim',
    ),
    VoxelRoomItem(
      assetId: 'sprite.v04.world_island4_float',
      label: 'Salju',
      category: 'Musim',
    ),
  ];

  static List<String> get placeableAssetIds =>
      items.map((item) => item.assetId).toList(growable: false);

  static List<VoxelRoomItem> itemsForCategory(String category) =>
      items.where((item) => item.category == category).toList(growable: false);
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
  static const String _prefsKey = 'ieum.voxel_room.tiles';

  bool _disposed = false;

  @override
  VoxelRoomState build() {
    _disposed = false;
    ref.onDispose(() => _disposed = true);
    unawaited(Future<void>(_load));
    return VoxelRoomState(
      tiles: {
        5: VoxelRoomCatalog.placeableAssetIds[0],
        10: VoxelRoomCatalog.placeableAssetIds[3],
      },
      selectedAssetId: VoxelRoomCatalog.placeableAssetIds[1],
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

  void tapTile(int index) {
    final updated = Map<int, String>.from(state.tiles);
    final brush = state.selectedAssetId;
    if (brush == null) {
      updated.remove(index);
    } else {
      updated[index] = brush;
    }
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
