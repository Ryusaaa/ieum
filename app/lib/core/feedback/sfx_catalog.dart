import 'package:ieum_app/core/feedback/feedback_service.dart';

class SfxCatalog {
  SfxCatalog._();

  static const Map<FeedbackType, String> assetSources = {
    FeedbackType.tap: 'audio/sfx/ui_tap.wav',
    FeedbackType.tab: 'audio/sfx/ui_tab.wav',
    FeedbackType.open: 'audio/sfx/ui_open.wav',
    FeedbackType.close: 'audio/sfx/ui_close.wav',
    FeedbackType.toggle: 'audio/sfx/ui_toggle_on.wav',
    FeedbackType.toggleOff: 'audio/sfx/ui_toggle_off.wav',
    FeedbackType.blockPlace: 'audio/sfx/block_place.wav',
    FeedbackType.correct: 'audio/sfx/answer_correct.wav',
    FeedbackType.wrong: 'audio/sfx/answer_wrong.wav',
    FeedbackType.expTick: 'audio/sfx/exp_tick.wav',
    FeedbackType.streak: 'audio/sfx/streak_up.wav',
    FeedbackType.complete: 'audio/sfx/lesson_complete.wav',
    FeedbackType.levelUp: 'audio/sfx/level_up.wav',
    FeedbackType.chest: 'audio/sfx/reward_chest.wav',
    FeedbackType.avatarPop: 'audio/sfx/avatar_pop.wav',
    FeedbackType.micOn: 'audio/sfx/mic_on.wav',
    FeedbackType.micOff: 'audio/sfx/mic_off.wav',
    FeedbackType.tutorMsg: 'audio/sfx/tutor_msg_in.wav',
    FeedbackType.cardFlip: 'audio/sfx/card_flip.wav',
    FeedbackType.error: 'audio/sfx/ui_error_soft.wav',
  };

  static String resolveSource(FeedbackType type) {
    return assetSources[type]!;
  }
}
