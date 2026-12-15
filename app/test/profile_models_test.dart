import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/models/profile_models.dart';

void main() {
  test('parses user profile and stats from API json', () {
    final json = {
      'user_id': '11111111-1111-1111-1111-111111111111',
      'display_name': 'Sari',
      'target_topik_level': 3,
      'preferred_language': 'ko',
      'avatar_config': {
        'base': 'default',
        'preset': 'preset_02',
        'palette': {'background': '#26346E'},
      },
      'stats': {
        'level': 4,
        'exp': 420,
        'streak_days': 7,
        'longest_streak_days': 12,
      },
    };

    final profile = UserProfile.fromJson(json);
    expect(profile.displayName, 'Sari');
    expect(profile.preferredLanguage, PreferredLanguage.ko);
    expect(profile.avatarConfig.assetId(), 'characters.avatar_preset_02');
    expect(profile.stats.level, 4);
    expect(profile.stats.streakDays, 7);
  });

  test('throws ArgumentError for unsupported language code', () {
    expect(
      () => PreferredLanguage.fromCode('fr'),
      throwsArgumentError,
    );
  });
}
