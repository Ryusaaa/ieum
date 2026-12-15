class AssetCatalog {
  AssetCatalog._();

  static const Map<String, String> paths = {
    'characters.avatar_accessory_beanie_01':
        'assets/characters/avatar/accessory/avatar_accessory_beanie_01.webp',
    'characters.avatar_accessory_glasses_01':
        'assets/characters/avatar/accessory/avatar_accessory_glasses_01.webp',
    'characters.avatar_accessory_headphones_01':
        'assets/characters/avatar/accessory/avatar_accessory_headphones_01.webp',
    'characters.avatar_accessory_scarf_01':
        'assets/characters/avatar/accessory/avatar_accessory_scarf_01.webp',
    'characters.avatar_base_default':
        'assets/characters/avatar/base/avatar_base_default.webp',
    'characters.avatar_preset_01':
        'assets/characters/avatar/base/avatar_preset_01.webp',
    'characters.avatar_preset_02':
        'assets/characters/avatar/base/avatar_preset_02.webp',
    'characters.avatar_preset_03':
        'assets/characters/avatar/base/avatar_preset_03.webp',
    'characters.avatar_expression_happy':
        'assets/characters/avatar/expression/avatar_expression_happy.webp',
    'characters.avatar_expression_neutral':
        'assets/characters/avatar/expression/avatar_expression_neutral.webp',
    'characters.avatar_expression_proud':
        'assets/characters/avatar/expression/avatar_expression_proud.webp',
    'characters.avatar_expression_surprised':
        'assets/characters/avatar/expression/avatar_expression_surprised.webp',
    'characters.avatar_expression_thinking':
        'assets/characters/avatar/expression/avatar_expression_thinking.webp',
    'characters.avatar_hair_bob_01':
        'assets/characters/avatar/hair/avatar_hair_bob_01.webp',
    'characters.avatar_hair_bun_01':
        'assets/characters/avatar/hair/avatar_hair_bun_01.webp',
    'characters.avatar_hair_parted_01':
        'assets/characters/avatar/hair/avatar_hair_parted_01.webp',
    'characters.avatar_hair_short_01':
        'assets/characters/avatar/hair/avatar_hair_short_01.webp',
    'characters.avatar_outfit_cardigan_01':
        'assets/characters/avatar/outfit/avatar_outfit_cardigan_01.webp',
    'characters.avatar_outfit_casual_01':
        'assets/characters/avatar/outfit/avatar_outfit_casual_01.webp',
    'characters.avatar_outfit_hanbok_01':
        'assets/characters/avatar/outfit/avatar_outfit_hanbok_01.webp',
    'characters.avatar_outfit_hoodie_01':
        'assets/characters/avatar/outfit/avatar_outfit_hoodie_01.webp',
    'characters.tutor_expression_happy':
        'assets/characters/tutor/tutor_expression_happy.webp',
    'characters.tutor_expression_neutral':
        'assets/characters/tutor/tutor_expression_neutral.webp',
    'characters.tutor_expression_proud':
        'assets/characters/tutor/tutor_expression_proud.webp',
    'characters.tutor_expression_surprised':
        'assets/characters/tutor/tutor_expression_surprised.webp',
    'characters.tutor_expression_thinking':
        'assets/characters/tutor/tutor_expression_thinking.webp',
    'characters.tutor_ieum_happy':
        'assets/characters/tutor/tutor_ieum_happy.webp',
    'characters.tutor_ieum_neutral':
        'assets/characters/tutor/tutor_ieum_neutral.webp',
    'world.hangul.hangul_tile_consonant':
        'assets/world/hangul/hangul_tile_consonant.webp',
    'world.hangul.hangul_tile_syllable':
        'assets/world/hangul/hangul_tile_syllable.webp',
    'world.hangul.hangul_tile_vowel':
        'assets/world/hangul/hangul_tile_vowel.webp',
    'world.learning_objects.learning_path_node':
        'assets/world/learning_objects/learning_path_node.webp',
    'world.learning_objects.progress_trophy':
        'assets/world/learning_objects/progress_trophy.webp',
    'world.learning_objects.srs_flashcard':
        'assets/world/learning_objects/srs_flashcard.webp',
    'world.learning_objects.tutor_chat_bubble':
        'assets/world/learning_objects/tutor_chat_bubble.webp',
    'world.learning_objects.vocab_book':
        'assets/world/learning_objects/vocab_book.webp',
    'world.topik_objects.topik_listening_object':
        'assets/world/topik_objects/topik_listening_object.webp',
    'world.topik_objects.topik_reading_object':
        'assets/world/topik_objects/topik_reading_object.webp',
    'world.topik_objects.topik_timer_target':
        'assets/world/topik_objects/topik_timer_target.webp',
    'world.topik_objects.topik_writing_object':
        'assets/world/topik_objects/topik_writing_object.webp',
    'ui.icon.settings': 'assets/ui/icons/ui_icon_settings_gear.webp',
    'ui.icon.mic': 'assets/ui/icons/ui_icon_mic_voice.webp',
    'ui.icon.speaker': 'assets/ui/icons/ui_icon_speaker_sound.webp',
    'ui.icon.flame': 'assets/ui/icons/ui_icon_streak_flame.webp',
    'ui.icon.friends': 'assets/ui/icons/ui_icon_friends_social.webp',
    'characters.avatar_hair_wave_01':
        'assets/characters/avatar/hair/avatar_hair_wave_01.webp',
    'characters.avatar_outfit_jacket_01':
        'assets/characters/avatar/outfit/avatar_outfit_jacket_01.webp',
    'characters.avatar_accessory_cap_01':
        'assets/characters/avatar/accessory/avatar_accessory_cap_01.webp',
    'characters.tutor_ieum_speaking':
        'assets/characters/tutor/tutor_ieum_speaking.webp',
  };

  static String resolve(String assetId) {
    final path = paths[assetId];
    if (path == null) {
      throw ArgumentError('Unknown asset id: $assetId');
    }
    return path;
  }
}
