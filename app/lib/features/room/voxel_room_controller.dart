import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class VoxelRoomCatalog {
  VoxelRoomCatalog._();

  static const int gridSize = 4;

  static const List<String> placeableAssetIds = [
    'world.learning_objects.learning_path_node',
    'world.learning_objects.vocab_book',
    'world.learning_objects.srs_flashcard',
    'world.learning_objects.progress_trophy',
    'world.topik_objects.topik_timer_target',
    'world.hangul.hangul_tile_consonant',
  ];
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

  @override
  VoxelRoomState build() {
    unawaited(_load());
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
      state = state.copyWith(tiles: restored);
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
