import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/feedback/korean_speech_normalizer.dart';
import 'package:ieum_app/core/feedback/voice_service.dart';
import 'package:ieum_app/core/l10n/ieum_l10n.dart';
import 'package:ieum_app/core/widgets/ieum_bottom_nav.dart';
import 'package:ieum_app/core/widgets/ieum_dialog.dart';
import 'package:ieum_app/domain/study_streak.dart';
import 'package:ieum_app/features/avatar/avatar_state.dart';
import 'package:ieum_app/features/quests/daily_quest_controller.dart';
import 'package:ieum_app/features/settings/settings_controller.dart';
import 'package:ieum_app/features/tutor/voice/voice_session_controller.dart';
import 'package:ieum_app/features/tutor/widgets/tutor_composer.dart';
import 'package:ieum_app/features/tutor/widgets/tutor_empty_state.dart';
import 'package:ieum_app/features/tutor/widgets/tutor_header.dart';
import 'package:ieum_app/features/tutor/widgets/tutor_message_list.dart';
import 'package:ieum_app/features/tutor/widgets/tutor_settings_sheet.dart';
import 'package:ieum_app/features/tutor/widgets/tutor_voice_stage.dart';
import 'package:ieum_app/routing/app_router.dart';
import 'package:ieum_app/state/progress_store.dart';
import 'package:ieum_app/state/session_controller.dart';
import 'package:ieum_app/state/tutor_controller.dart';

class TutorChatScreen extends ConsumerStatefulWidget {
  const TutorChatScreen({super.key});

  @override
  ConsumerState<TutorChatScreen> createState() => _TutorChatScreenState();
}

class _TutorChatScreenState extends ConsumerState<TutorChatScreen> {
  static const double _nearBottomThreshold = 80;
  static const double _reattachBottomThreshold = 24;
  static const int _navIndexTutor = 3;
  static const Duration _sleepDelay = Duration(seconds: 30);

  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late final VoiceOverService _voiceOver;
  late final SpeechCaptureService _speechCapture;
  late final VoiceSessionController _voiceSession;
  Timer? _sleepTimer;
  String? _checkingTarget;
  bool _isSubmitting = false;
  bool _isVoiceActive = false;
  int? _speakingMessageIndex;
  bool _isVoiceConversationMode = false;
  bool _autoFollow = true;
  bool _isUserDragging = false;
  bool _isProgrammaticJump = false;
  bool _scrollFrameScheduled = false;
  bool _showScrollToBottom = false;
  double _lastViewInsetBottom = 0;
  int _lastMessageCount = 0;
  int _lastAutoSpokenIndex = -1;

  @override
  void initState() {
    super.initState();
    _voiceOver = ref.read(voiceOverProvider);
    _speechCapture = ref.read(speechCaptureProvider);
    _voiceSession = ref.read(voiceSessionControllerProvider.notifier);
    _scrollController.addListener(_onScrollChanged);
    if (_voiceOver is TtsVoiceOverService) {
      _voiceOver.isSpeaking.addListener(_onTtsSpeakingChanged);
    }
    Future<void>(() {
      if (mounted) {
        _resetSleepTimer();
      }
    });
  }

  void _setShowScrollToBottom(bool show) {
    if (!mounted || _showScrollToBottom == show) {
      return;
    }
    setState(() => _showScrollToBottom = show);
  }

  void _handleScrollNotification(ScrollNotification notification) {
    if (!mounted || _isProgrammaticJump) {
      return;
    }
    if (notification is ScrollStartNotification) {
      if (notification.dragDetails != null) {
        _isUserDragging = true;
      }
      return;
    }
    if (notification is UserScrollNotification) {
      if (notification.direction == ScrollDirection.forward) {
        _autoFollow = false;
        if (notification.metrics.maxScrollExtent > 0) {
          _setShowScrollToBottom(true);
        }
      } else if (notification.direction == ScrollDirection.reverse) {
        final distance =
            notification.metrics.maxScrollExtent - notification.metrics.pixels;
        if (distance <= _reattachBottomThreshold) {
          _autoFollow = true;
          _setShowScrollToBottom(false);
        }
      }
      return;
    }
    if (notification is ScrollUpdateNotification) {
      if (notification.dragDetails != null &&
          (notification.scrollDelta ?? 0) < 0) {
        _autoFollow = false;
        if (notification.metrics.maxScrollExtent > 0) {
          _setShowScrollToBottom(true);
        }
      }
      return;
    }
    if (notification is ScrollEndNotification) {
      _isUserDragging = false;
      final distance =
          notification.metrics.maxScrollExtent - notification.metrics.pixels;
      if (notification.metrics.maxScrollExtent <= 0 ||
          distance <= _reattachBottomThreshold) {
        _autoFollow = true;
        _setShowScrollToBottom(false);
      } else {
        _autoFollow = false;
        _setShowScrollToBottom(true);
      }
    }
  }

  void _onScrollChanged() {
    if (!mounted ||
        !_scrollController.hasClients ||
        _isProgrammaticJump ||
        _isUserDragging) {
      return;
    }
    final pos = _scrollController.position;
    if (!pos.hasContentDimensions) {
      return;
    }
    final distance = pos.maxScrollExtent - pos.pixels;
    if (pos.maxScrollExtent <= 0 || distance <= _reattachBottomThreshold) {
      _autoFollow = true;
      _setShowScrollToBottom(false);
    } else if (distance > _nearBottomThreshold) {
      _autoFollow = false;
      _setShowScrollToBottom(true);
    }
  }

  void _onTtsSpeakingChanged() {
    if (!mounted || _voiceOver is! TtsVoiceOverService) {
      return;
    }
    final speaking = _voiceOver.isSpeaking.value;
    if (_isVoiceActive != speaking) {
      setState(() {
        _isVoiceActive = speaking;
        if (!speaking) {
          _speakingMessageIndex = null;
        }
      });
    }
    if (!speaking) {
      ref.read(tutorProvider.notifier).setTalkingAmplitude(0);
    }
  }

  void _silenceAudio() {
    unawaited(_voiceOver.stop());
    unawaited(_speechCapture.stopListening());
    unawaited(_voiceSession.stopAll());
  }

  void _switchMode(bool voiceMode) {
    if (_isVoiceConversationMode == voiceMode) {
      return;
    }
    _silenceAudio();
    setState(() => _isVoiceConversationMode = voiceMode);
  }

  Future<void> _stopVoiceOver() async {
    if (mounted && (_isVoiceActive || _speakingMessageIndex != null)) {
      setState(() {
        _isVoiceActive = false;
        _speakingMessageIndex = null;
      });
    }
    await _voiceOver.stop();
    if (mounted) {
      ref.read(tutorProvider.notifier).setTalkingAmplitude(0);
    }
  }

  @override
  void deactivate() {
    _silenceAudio();
    super.deactivate();
  }

  @override
  void dispose() {
    _sleepTimer?.cancel();
    _scrollController.removeListener(_onScrollChanged);
    if (_voiceOver is TtsVoiceOverService) {
      _voiceOver.isSpeaking.removeListener(_onTtsSpeakingChanged);
    }
    _silenceAudio();
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom({bool force = false}) {
    if (force) {
      _autoFollow = true;
      _isUserDragging = false;
      _setShowScrollToBottom(false);
    }
    if (!force && (!_autoFollow || _isUserDragging)) {
      return;
    }
    if (_scrollFrameScheduled) {
      return;
    }
    _scrollFrameScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollFrameScheduled = false;
      if (!mounted || !_scrollController.hasClients) {
        return;
      }
      if (!_autoFollow || _isUserDragging) {
        return;
      }
      final pos = _scrollController.position;
      if (!pos.hasContentDimensions) {
        return;
      }
      _isProgrammaticJump = true;
      _scrollController.jumpTo(pos.maxScrollExtent);
      _isProgrammaticJump = false;
      _setShowScrollToBottom(false);
    });
  }

  void _resetSleepTimer() {
    _sleepTimer?.cancel();
    ref.read(tutorProvider.notifier).wakeUp();
    _sleepTimer = Timer(_sleepDelay, () {
      if (mounted) {
        ref.read(tutorProvider.notifier).markSleep();
      }
    });
  }

  Future<void> _submit([String? overrideText]) async {
    _resetSleepTimer();
    final text = (overrideText ?? _inputController.text).trim();
    if (text.isEmpty || _isSubmitting || ref.read(tutorProvider).isStreaming) {
      return;
    }
    _isSubmitting = true;
    _autoFollow = true;
    unawaited(_stopVoiceOver());
    if (overrideText == null) {
      _inputController.clear();
    }
    _scrollToBottom(force: true);
    final previousCount = ref.read(tutorProvider).messages.length;
    try {
      await ref.read(tutorProvider.notifier).sendMessage(text);
      ref.read(dailyQuestProvider.notifier).increment(DailyQuestKind.tutorChat);
      ref.read(profileProvider.notifier).recordStudySession();
      ref.read(studyActivityProvider.notifier).recordActivity(
            kind: StudyActivityKind.tutor,
            correct: true,
            completedSession: true,
          );
      if (!mounted) {
        return;
      }
      _scrollToBottom();
      final state = ref.read(tutorProvider);
      final lastIndex = state.messages.length - 1;
      if (ref.read(settingsProvider).voiceOverEnabled &&
          state.messages.length > previousCount &&
          lastIndex >= 0 &&
          !state.messages[lastIndex].isUser &&
          lastIndex != _lastAutoSpokenIndex) {
        final preview = KoreanSpeechNormalizer.extractKoreanPreview(
          state.messages[lastIndex].text,
        );
        if (preview.isNotEmpty) {
          _lastAutoSpokenIndex = lastIndex;
          unawaited(_speakMessage(preview, messageIndex: lastIndex));
        }
      }
    } finally {
      _isSubmitting = false;
    }
  }

  Future<void> _toggleMic({String? pronunciationTarget}) async {
    _resetSleepTimer();
    final notifier = ref.read(tutorProvider.notifier);
    final current = ref.read(tutorProvider);
    final lang = ref.read(profileProvider).preferredLanguage;
    final l10n = IeumL10n.of(lang);

    if (current.isListening) {
      IeumFeedback.play(FeedbackType.micOff);
      await ref.read(speechCaptureProvider).stopListening();
      notifier.setListening(false);
      if (_checkingTarget != null) {
        final target = _checkingTarget!;
        _checkingTarget = null;
        notifier.recordPronunciationFeedback(
          target: target,
          recognized: _inputController.text,
          language: lang,
        );
        _inputController.clear();
        _scrollToBottom();
      }
      return;
    }

    _checkingTarget = pronunciationTarget;
    await _stopVoiceOver();
    if (!mounted) {
      return;
    }
    IeumFeedback.play(FeedbackType.micOn);
    notifier.setListening(true, amplitude: 0.5);
    final started = await ref.read(speechCaptureProvider).startListening(
      onResult: (words) {
        if (mounted && words.isNotEmpty) {
          _inputController.text = words;
        }
      },
      onSoundLevel: (lvl) {
        if (mounted) {
          notifier.setListening(true, amplitude: lvl);
        }
      },
    );
    if (!started && mounted) {
      _checkingTarget = null;
      notifier.setListening(false);
      notifier.setNotice(l10n.tutorMicUnavailable);
      showIeumToast(context, message: l10n.tutorMicUnavailable, isError: true);
    }
  }

  Future<void> _speakMessage(
    String text, {
    double rate = 1.0,
    int? messageIndex,
  }) async {
    await _voiceOver.stop();
    if (!mounted) {
      return;
    }
    final notifier = ref.read(tutorProvider.notifier);
    setState(() {
      _isVoiceActive = true;
      _speakingMessageIndex = messageIndex;
    });
    notifier.setTalkingAmplitude(0.8);
    await _voiceOver.speakKorean(text, rate: rate);
    if (mounted && _voiceOver is! TtsVoiceOverService) {
      setState(() {
        _isVoiceActive = false;
        _speakingMessageIndex = null;
      });
      notifier.setTalkingAmplitude(0);
    }
  }

  String _statusText(
    TutorState tutorState,
    int targetTopikLevel,
    IeumL10n l10n,
  ) {
    return switch (tutorState.characterState) {
      IeumCharacterState.listen => l10n.tutorListening,
      IeumCharacterState.think || IeumCharacterState.talk => l10n.tutorTyping,
      IeumCharacterState.sleep => l10n.tutorSleeping,
      _ => tutorState.isLiveMode
          ? l10n.tutorStatusOnline(targetTopikLevel)
          : l10n.tutorStatusOfflineLevel(targetTopikLevel),
    };
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider);
    final tutorState = ref.watch(tutorProvider);
    final voiceService = ref.read(voiceOverProvider);
    final koreanTtsReady = voiceService is! TtsVoiceOverService ||
        voiceService.diagnostics.value.koreanAvailable;
    final l10n = IeumL10n.of(profile.preferredLanguage);
    final viewInsetBottom = MediaQuery.viewInsetsOf(context).bottom;
    final keyboardOpen = viewInsetBottom > 0;
    final keyboardChanged = viewInsetBottom != _lastViewInsetBottom;
    _lastViewInsetBottom = viewInsetBottom;
    final messageCount = tutorState.messages.length;
    final messagesGrew = messageCount > _lastMessageCount;
    _lastMessageCount = messageCount;
    final inlineStatus = tutorState.statusNotice ??
        (!koreanTtsReady ? l10n.ttsCheckMissing : null);

    if (_autoFollow &&
        !_isUserDragging &&
        messageCount > 0 &&
        (tutorState.isStreaming || keyboardChanged || messagesGrew)) {
      _scrollToBottom();
    }

    return PopScope(
      onPopInvokedWithResult: (_, __) => _silenceAudio(),
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              TutorHeader(
                l10n: l10n,
                statusText: _statusText(
                  tutorState,
                  profile.targetTopikLevel,
                  l10n,
                ),
                characterState: tutorState.characterState,
                amplitude: tutorState.amplitude,
                isVoiceMode: _isVoiceConversationMode,
                onBack: () {
                  _silenceAudio();
                  IeumFeedback.play(FeedbackType.tap);
                  context.go(IeumRoutes.home);
                },
                onWakeTutor: _resetSleepTimer,
                onOpenSettings: () => showTutorSettingsSheet(
                  context: context,
                  l10n: l10n,
                  initial: tutorState.sandbox,
                  onApply: (next) =>
                      ref.read(tutorProvider.notifier).saveSandbox(next),
                  onConfirmClearChat: () {
                    unawaited(_stopVoiceOver());
                    _lastAutoSpokenIndex = -1;
                    ref.read(tutorProvider.notifier).clearConversation();
                  },
                ),
                onToggleMode: () => _switchMode(!_isVoiceConversationMode),
              ),
              if (_isVoiceConversationMode)
                Expanded(
                  child: TutorVoiceStage(
                    l10n: l10n,
                    characterState: tutorState.characterState,
                    amplitude: tutorState.amplitude,
                    messages: tutorState.messages,
                    onReplayKorean: (text) => _speakMessage(text),
                  ),
                )
              else ...[
                Expanded(
                  child: tutorState.messages.isEmpty
                      ? TutorEmptyState(
                          l10n: l10n,
                          characterState: tutorState.characterState,
                          amplitude: tutorState.amplitude,
                          onWakeTutor: _resetSleepTimer,
                          onSelectStarter: _submit,
                        )
                      : TutorMessageList(
                          controller: _scrollController,
                          messages: tutorState.messages,
                          l10n: l10n,
                          isStreaming: tutorState.isStreaming,
                          isVoiceActive: _isVoiceActive,
                          speakingMessageIndex: _speakingMessageIndex,
                          showScrollToBottom: _showScrollToBottom,
                          onScrollToBottom: () => _scrollToBottom(force: true),
                          onScrollNotification: _handleScrollNotification,
                          onMetricsChanged: () {
                            if (_autoFollow && !_isUserDragging) {
                              _scrollToBottom();
                            } else if (_scrollController.hasClients) {
                              final pos = _scrollController.position;
                              if (pos.hasContentDimensions &&
                                  pos.maxScrollExtent <= 0 &&
                                  (_showScrollToBottom || !_autoFollow)) {
                                _autoFollow = true;
                                _setShowScrollToBottom(false);
                              }
                            }
                          },
                          onQuickReply: _submit,
                          onPlayVoice: (idx, text) =>
                              _speakMessage(text, messageIndex: idx),
                          onPlaySlow: (idx, text) => _speakMessage(
                            text,
                            rate: 0.75,
                            messageIndex: idx,
                          ),
                          onStopVoice: _stopVoiceOver,
                          onCheckSpeech: (target) =>
                              _toggleMic(pronunciationTarget: target),
                        ),
                ),
                TutorComposer(
                  controller: _inputController,
                  l10n: l10n,
                  isStreaming: tutorState.isStreaming,
                  isListening: tutorState.isListening,
                  canRetry: tutorState.canRetry,
                  statusMessage: inlineStatus,
                  onChanged: _resetSleepTimer,
                  onSubmit: _submit,
                  onToggleMic: _toggleMic,
                  onRetry: tutorState.canRetry
                      ? () {
                          _autoFollow = true;
                          ref.read(tutorProvider.notifier).retryLast();
                        }
                      : null,
                ),
              ],
            ],
          ),
        ),
        bottomNavigationBar: keyboardOpen
            ? null
            : IeumBottomNav(
                currentIndex: _navIndexTutor,
                l10n: l10n,
                onBeforeNavigate: _silenceAudio,
              ),
      ),
    );
  }
}
