class SpriteSheetSpec {
  const SpriteSheetSpec({
    required this.assetId,
    required this.frameCount,
    required this.fps,
    required this.loop,
    required this.frameSizePx,
  });

  final String assetId;
  final int frameCount;
  final int fps;
  final bool loop;
  final int frameSizePx;
}

class V04SpriteManifest {
  V04SpriteManifest._();

  static const Map<String, SpriteSheetSpec> specs = {
    'sprite.v04.ui_nav_home_active': SpriteSheetSpec(
      assetId: 'sprite.v04.ui_nav_home_active',
      frameCount: 6,
      fps: 12,
      loop: false,
      frameSizePx: 128,
    ),
    'sprite.v04.ui_nav_learn_active': SpriteSheetSpec(
      assetId: 'sprite.v04.ui_nav_learn_active',
      frameCount: 6,
      fps: 12,
      loop: false,
      frameSizePx: 128,
    ),
    'sprite.v04.ui_nav_topik_active': SpriteSheetSpec(
      assetId: 'sprite.v04.ui_nav_topik_active',
      frameCount: 6,
      fps: 12,
      loop: false,
      frameSizePx: 128,
    ),
    'sprite.v04.ui_nav_tutor_active': SpriteSheetSpec(
      assetId: 'sprite.v04.ui_nav_tutor_active',
      frameCount: 6,
      fps: 12,
      loop: false,
      frameSizePx: 128,
    ),
    'sprite.v04.ui_nav_profile_active': SpriteSheetSpec(
      assetId: 'sprite.v04.ui_nav_profile_active',
      frameCount: 6,
      fps: 12,
      loop: false,
      frameSizePx: 128,
    ),
    'sprite.v04.ui_streak_flame_burn': SpriteSheetSpec(
      assetId: 'sprite.v04.ui_streak_flame_burn',
      frameCount: 6,
      fps: 10,
      loop: true,
      frameSizePx: 128,
    ),
    'sprite.v04.ui_exp_star_twinkle': SpriteSheetSpec(
      assetId: 'sprite.v04.ui_exp_star_twinkle',
      frameCount: 8,
      fps: 8,
      loop: true,
      frameSizePx: 128,
    ),
    'sprite.v04.ui_trophy_shine': SpriteSheetSpec(
      assetId: 'sprite.v04.ui_trophy_shine',
      frameCount: 6,
      fps: 8,
      loop: true,
      frameSizePx: 128,
    ),
    'sprite.v04.ui_chest_open': SpriteSheetSpec(
      assetId: 'sprite.v04.ui_chest_open',
      frameCount: 12,
      fps: 12,
      loop: false,
      frameSizePx: 128,
    ),
    'sprite.v04.ui_speaker_wave': SpriteSheetSpec(
      assetId: 'sprite.v04.ui_speaker_wave',
      frameCount: 4,
      fps: 6,
      loop: true,
      frameSizePx: 128,
    ),
    'sprite.v04.ui_mic_pulse': SpriteSheetSpec(
      assetId: 'sprite.v04.ui_mic_pulse',
      frameCount: 6,
      fps: 10,
      loop: true,
      frameSizePx: 128,
    ),
    'sprite.v04.ui_book_flip': SpriteSheetSpec(
      assetId: 'sprite.v04.ui_book_flip',
      frameCount: 6,
      fps: 10,
      loop: false,
      frameSizePx: 128,
    ),
    'sprite.v04.ui_grammar_snap': SpriteSheetSpec(
      assetId: 'sprite.v04.ui_grammar_snap',
      frameCount: 4,
      fps: 10,
      loop: false,
      frameSizePx: 128,
    ),
    'sprite.v04.ui_timer_tick': SpriteSheetSpec(
      assetId: 'sprite.v04.ui_timer_tick',
      frameCount: 8,
      fps: 2,
      loop: true,
      frameSizePx: 128,
    ),
    'sprite.v04.ui_cheer_heart': SpriteSheetSpec(
      assetId: 'sprite.v04.ui_cheer_heart',
      frameCount: 8,
      fps: 12,
      loop: false,
      frameSizePx: 128,
    ),
    'sprite.v04.ui_answer_correct': SpriteSheetSpec(
      assetId: 'sprite.v04.ui_answer_correct',
      frameCount: 7,
      fps: 14,
      loop: false,
      frameSizePx: 128,
    ),
    'sprite.v04.ui_answer_wrong': SpriteSheetSpec(
      assetId: 'sprite.v04.ui_answer_wrong',
      frameCount: 6,
      fps: 14,
      loop: false,
      frameSizePx: 128,
    ),
    'sprite.v04.ui_bell_ring': SpriteSheetSpec(
      assetId: 'sprite.v04.ui_bell_ring',
      frameCount: 6,
      fps: 12,
      loop: false,
      frameSizePx: 128,
    ),
    'sprite.v04.ui_badge_topik1_shine': SpriteSheetSpec(
      assetId: 'sprite.v04.ui_badge_topik1_shine',
      frameCount: 6,
      fps: 10,
      loop: false,
      frameSizePx: 128,
    ),
    'sprite.v04.ui_badge_topik2_shine': SpriteSheetSpec(
      assetId: 'sprite.v04.ui_badge_topik2_shine',
      frameCount: 6,
      fps: 10,
      loop: false,
      frameSizePx: 128,
    ),
    'sprite.v04.ui_badge_topik3_shine': SpriteSheetSpec(
      assetId: 'sprite.v04.ui_badge_topik3_shine',
      frameCount: 6,
      fps: 10,
      loop: false,
      frameSizePx: 128,
    ),
    'sprite.v04.ui_badge_topik4_shine': SpriteSheetSpec(
      assetId: 'sprite.v04.ui_badge_topik4_shine',
      frameCount: 6,
      fps: 10,
      loop: false,
      frameSizePx: 128,
    ),
    'sprite.v04.ui_badge_topik5_shine': SpriteSheetSpec(
      assetId: 'sprite.v04.ui_badge_topik5_shine',
      frameCount: 6,
      fps: 10,
      loop: false,
      frameSizePx: 128,
    ),
    'sprite.v04.ui_badge_topik6_shine': SpriteSheetSpec(
      assetId: 'sprite.v04.ui_badge_topik6_shine',
      frameCount: 6,
      fps: 10,
      loop: false,
      frameSizePx: 128,
    ),
    'sprite.v04.chr_tutor_idle': SpriteSheetSpec(
      assetId: 'sprite.v04.chr_tutor_idle',
      frameCount: 6,
      fps: 4,
      loop: true,
      frameSizePx: 256,
    ),
    'sprite.v04.chr_tutor_listen': SpriteSheetSpec(
      assetId: 'sprite.v04.chr_tutor_listen',
      frameCount: 6,
      fps: 8,
      loop: true,
      frameSizePx: 256,
    ),
    'sprite.v04.chr_tutor_think': SpriteSheetSpec(
      assetId: 'sprite.v04.chr_tutor_think',
      frameCount: 6,
      fps: 6,
      loop: true,
      frameSizePx: 256,
    ),
    'sprite.v04.chr_tutor_talk': SpriteSheetSpec(
      assetId: 'sprite.v04.chr_tutor_talk',
      frameCount: 6,
      fps: 10,
      loop: true,
      frameSizePx: 256,
    ),
    'sprite.v04.chr_tutor_sleep': SpriteSheetSpec(
      assetId: 'sprite.v04.chr_tutor_sleep',
      frameCount: 6,
      fps: 3,
      loop: true,
      frameSizePx: 256,
    ),
    'sprite.v04.chr_tutor_cheer': SpriteSheetSpec(
      assetId: 'sprite.v04.chr_tutor_cheer',
      frameCount: 6,
      fps: 10,
      loop: false,
      frameSizePx: 256,
    ),
    'sprite.v04.chr_avatar_idle_preview': SpriteSheetSpec(
      assetId: 'sprite.v04.chr_avatar_idle_preview',
      frameCount: 4,
      fps: 4,
      loop: true,
      frameSizePx: 256,
    ),
    'sprite.v04.chr_avatar_walk_preview': SpriteSheetSpec(
      assetId: 'sprite.v04.chr_avatar_walk_preview',
      frameCount: 6,
      fps: 8,
      loop: true,
      frameSizePx: 256,
    ),
    'sprite.v04.chr_avatar_wave_preview': SpriteSheetSpec(
      assetId: 'sprite.v04.chr_avatar_wave_preview',
      frameCount: 6,
      fps: 8,
      loop: false,
      frameSizePx: 256,
    ),
    'sprite.v04.chr_avatar_study_preview': SpriteSheetSpec(
      assetId: 'sprite.v04.chr_avatar_study_preview',
      frameCount: 4,
      fps: 4,
      loop: true,
      frameSizePx: 256,
    ),
    'sprite.v04.chr_avatar_think_preview': SpriteSheetSpec(
      assetId: 'sprite.v04.chr_avatar_think_preview',
      frameCount: 4,
      fps: 4,
      loop: true,
      frameSizePx: 256,
    ),
    'sprite.v04.chr_avatar_cheer_preview': SpriteSheetSpec(
      assetId: 'sprite.v04.chr_avatar_cheer_preview',
      frameCount: 6,
      fps: 10,
      loop: false,
      frameSizePx: 256,
    ),
    'sprite.v04.chr_avatar_celebrate_preview': SpriteSheetSpec(
      assetId: 'sprite.v04.chr_avatar_celebrate_preview',
      frameCount: 6,
      fps: 10,
      loop: false,
      frameSizePx: 256,
    ),
    'sprite.v04.world_island1_float': SpriteSheetSpec(
      assetId: 'sprite.v04.world_island1_float',
      frameCount: 8,
      fps: 6,
      loop: true,
      frameSizePx: 256,
    ),
    'sprite.v04.world_island2_float': SpriteSheetSpec(
      assetId: 'sprite.v04.world_island2_float',
      frameCount: 8,
      fps: 6,
      loop: true,
      frameSizePx: 256,
    ),
    'sprite.v04.world_island3_float': SpriteSheetSpec(
      assetId: 'sprite.v04.world_island3_float',
      frameCount: 8,
      fps: 6,
      loop: true,
      frameSizePx: 256,
    ),
    'sprite.v04.world_island4_float': SpriteSheetSpec(
      assetId: 'sprite.v04.world_island4_float',
      frameCount: 8,
      fps: 6,
      loop: true,
      frameSizePx: 256,
    ),
  };

  static SpriteSheetSpec? resolve(String assetId) => specs[assetId];

  static int reducedMotionFrame(SpriteSheetSpec spec, {required bool active}) {
    if (!spec.loop && active && spec.frameCount > 1) {
      return spec.frameCount - 1;
    }
    return 0;
  }
}
