import 'package:flutter/services.dart';

enum FeedbackType {
  tap,
  tab,
  open,
  close,
  toggle,
  toggleOff,
  blockPlace,
  correct,
  wrong,
  expTick,
  streak,
  complete,
  levelUp,
  chest,
  avatarPop,
  micOn,
  micOff,
  tutorMsg,
  cardFlip,
  error,
}

abstract interface class FeedbackService {
  bool get sfxEnabled;
  bool get hapticsEnabled;
  Future<void> init();
  void play(FeedbackType type);
  void setSfxEnabled(bool enabled);
  void setHapticsEnabled(bool enabled);
  Future<void> duckFor(Duration duration);
}

class HapticFeedbackService implements FeedbackService {
  bool _sfxEnabled = true;
  bool _hapticsEnabled = true;

  @override
  bool get sfxEnabled => _sfxEnabled;

  @override
  bool get hapticsEnabled => _hapticsEnabled;

  @override
  Future<void> init() async {}

  @override
  void setSfxEnabled(bool enabled) {
    _sfxEnabled = enabled;
  }

  @override
  void setHapticsEnabled(bool enabled) {
    _hapticsEnabled = enabled;
  }

  @override
  Future<void> duckFor(Duration duration) async {}

  @override
  void play(FeedbackType type) {
    if (!_hapticsEnabled) {
      return;
    }
    triggerHapticFor(type);
  }

  static void triggerHapticFor(FeedbackType type) {
    switch (type) {
      case FeedbackType.tap:
      case FeedbackType.tab:
      case FeedbackType.toggle:
      case FeedbackType.toggleOff:
      case FeedbackType.expTick:
      case FeedbackType.cardFlip:
        HapticFeedback.selectionClick();
      case FeedbackType.open:
      case FeedbackType.close:
      case FeedbackType.blockPlace:
      case FeedbackType.avatarPop:
      case FeedbackType.micOn:
      case FeedbackType.micOff:
      case FeedbackType.tutorMsg:
        HapticFeedback.lightImpact();
      case FeedbackType.correct:
      case FeedbackType.streak:
      case FeedbackType.wrong:
      case FeedbackType.error:
        HapticFeedback.mediumImpact();
      case FeedbackType.complete:
      case FeedbackType.levelUp:
      case FeedbackType.chest:
        HapticFeedback.heavyImpact();
    }
  }
}

class IeumFeedback {
  IeumFeedback._();

  static FeedbackService _instance = HapticFeedbackService();

  static FeedbackService get instance => _instance;

  static void install(FeedbackService service) {
    _instance = service;
  }

  static void play(FeedbackType type) {
    _instance.play(type);
  }
}
