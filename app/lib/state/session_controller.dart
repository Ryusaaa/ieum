import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ieum_app/models/profile_models.dart';

class ProfileController extends Notifier<UserProfile> {
  @override
  UserProfile build() {
    return const UserProfile(
      userId: 'local-preview',
      displayName: 'Pembelajar Ieum',
      targetTopikLevel: 1,
      preferredLanguage: PreferredLanguage.id,
      avatarConfig: AvatarConfig(
        base: 'default',
        preset: 'preset_01',
        palette: {'background': '#26346E', 'accent': '#F7D46E'},
      ),
      stats:
          ProfileStats(level: 1, exp: 0, streakDays: 0, longestStreakDays: 0),
    );
  }

  void selectPreset(String preset) {
    state = state.copyWith(
        avatarConfig: state.avatarConfig.copyWith(preset: preset));
  }

  void setLanguage(PreferredLanguage language) {
    state = state.copyWith(preferredLanguage: language);
  }

  void setTargetTopikLevel(int level) {
    state = state.copyWith(targetTopikLevel: level);
  }
}

final profileProvider =
    NotifierProvider<ProfileController, UserProfile>(ProfileController.new);
