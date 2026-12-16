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
    'world.learning_objects.tutor_chat_bubble',
    'world.topik_objects.topik_listening_object',
    'world.topik_objects.topik_reading_object',
    'world.topik_objects.topik_writing_object',
    'ui.icon.flame',
    'ui.icon.mic',
    'ui.icon.speaker',
  ];

  static const Map<String, ({String modelId, String? clip})> modelBindings = {
    'world.learning_objects.learning_path_node': (
      modelId: 'model3d.voxel_learning_path_node',
      clip: 'hover',
    ),
    'world.learning_objects.vocab_book': (
      modelId: 'model3d.voxel_vocab_book',
      clip: null,
    ),
    'world.learning_objects.srs_flashcard': (
      modelId: 'model3d.voxel_srs_flashcard',
      clip: 'hover',
    ),
    'world.learning_objects.progress_trophy': (
      modelId: 'model3d.voxel_progress_trophy',
      clip: 'celebrate',
    ),
    'world.topik_objects.topik_timer_target': (
      modelId: 'model3d.voxel_topik_target',
      clip: 'pulse',
    ),
    'world.hangul.hangul_tile_consonant': (
      modelId: 'model3d.voxel_hangul_tile_block',
      clip: null,
    ),
    'world.learning_objects.tutor_chat_bubble': (
      modelId: 'model3d.voxel_tutor_chat_bubble',
      clip: 'typing',
    ),
    'world.topik_objects.topik_listening_object': (
      modelId: 'model3d.voxel_topik_listening',
      clip: 'pulse',
    ),
    'world.topik_objects.topik_reading_object': (
      modelId: 'model3d.voxel_topik_reading',
      clip: null,
    ),
    'world.topik_objects.topik_writing_object': (
      modelId: 'model3d.voxel_topik_writing',
      clip: null,
    ),
    'ui.icon.flame': (
      modelId: 'model3d.voxel_streak_flame',
      clip: 'pulse',
    ),
    'ui.icon.mic': (
      modelId: 'model3d.voxel_mic_voice',
      clip: 'pulse',
    ),
    'ui.icon.speaker': (
      modelId: 'model3d.voxel_speaker_sound',
      clip: 'pulse',
    ),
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
