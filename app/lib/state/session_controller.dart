import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ieum_app/models/profile_models.dart';

class ProfileController extends Notifier<UserProfile> {
  @override
  UserProfile build() {
    return const UserProfile(
      userId: 'local-preview',
      username: 'pembelajar_ieum',
      displayName: 'Pembelajar Ieum',
      targetTopikLevel: 1,
      preferredLanguage: PreferredLanguage.id,
      avatarConfig: AvatarConfig(
        base: 'default',
        preset: 'preset_01',
        palette: {'background': '#26346E', 'accent': '#F7D46E'},
        layers: AvatarLayers(),
      ),
      stats:
          ProfileStats(level: 1, exp: 0, streakDays: 0, longestStreakDays: 0),
    );
  }

  void selectPreset(String preset) {
    state = state.copyWith(
      avatarConfig: state.avatarConfig.copyWith(
        preset: preset,
        layers: AvatarLayers.fromPreset(preset),
      ),
    );
  }

  void updateAvatarLayers(AvatarLayers layers) {
    state = state.copyWith(
      avatarConfig: state.avatarConfig.copyWith(layers: layers),
    );
  }

  void setSkinTone(String skinId) {
    final nextPalette = Map<String, String>.from(state.avatarConfig.palette);
    nextPalette['skin'] = skinId;
    state = state.copyWith(
      avatarConfig: state.avatarConfig.copyWith(palette: nextPalette),
    );
  }

  void setLanguage(PreferredLanguage language) {
    state = state.copyWith(preferredLanguage: language);
  }

  void setTargetTopikLevel(int level) {
    state = state.copyWith(targetTopikLevel: level);
  }

  void applyProfile(UserProfile profile) {
    state = profile;
  }

  void addExp(int delta) {
    final nextExp = state.stats.exp + delta;
    final nextLevel = (nextExp ~/ 100) + 1;
    state = state.copyWith(
      stats: state.stats.copyWith(
        exp: nextExp,
        level: nextLevel > state.stats.level ? nextLevel : state.stats.level,
      ),
    );
  }

  void incrementStreak() {
    final next = state.stats.streakDays + 1;
    final longest = next > state.stats.longestStreakDays
        ? next
        : state.stats.longestStreakDays;
    state = state.copyWith(
      stats: state.stats.copyWith(
        streakDays: next,
        longestStreakDays: longest,
      ),
    );
  }
}

final profileProvider =
    NotifierProvider<ProfileController, UserProfile>(ProfileController.new);
