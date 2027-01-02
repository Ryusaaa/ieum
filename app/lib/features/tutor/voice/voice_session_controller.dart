import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ieum_app/core/feedback/voice_service.dart';
import 'package:ieum_app/core/l10n/ieum_l10n.dart';
import 'package:ieum_app/core/network/ieum_api_client.dart';
import 'package:ieum_app/features/auth/auth_controller.dart';
import 'package:ieum_app/features/tutor/tutor_book_context.dart';
import 'package:ieum_app/features/tutor/voice/audio_level_source.dart';
import 'package:ieum_app/features/tutor/voice/clause_speaker.dart';
import 'package:ieum_app/features/tutor/voice/signal_orb_painter.dart';
import 'package:ieum_app/features/tutor/voice/tutor_turns_client.dart';
import 'package:ieum_app/state/session_controller.dart';
import 'package:ieum_app/state/tutor_controller.dart';

class VoiceSessionState {
  const VoiceSessionState({
    required this.orbState,
    required this.liveTranscript,
    required this.showTranscript,
    required this.micNoticeAccepted,
    this.statusBanner = '',
    this.lastCorrection,
    this.quota,
  });

  final OrbState orbState;
  final String liveTranscript;
  final bool showTranscript;
  final bool micNoticeAccepted;
  final String statusBanner;
  final TutorCorrectionCard? lastCorrection;
  final TutorQuotaStatus? quota;

  VoiceSessionState copyWith({
    OrbState? orbState,
    String? liveTranscript,
    bool? showTranscript,
    bool? micNoticeAccepted,
    String? statusBanner,
    TutorCorrectionCard? lastCorrection,
    TutorQuotaStatus? quota,
    bool clearCorrection = false,
  }) {
    return VoiceSessionState(
      orbState: orbState ?? this.orbState,
      liveTranscript: liveTranscript ?? this.liveTranscript,
      showTranscript: showTranscript ?? this.showTranscript,
      micNoticeAccepted: micNoticeAccepted ?? this.micNoticeAccepted,
      statusBanner: statusBanner ?? this.statusBanner,
      lastCorrection:
          clearCorrection ? null : (lastCorrection ?? this.lastCorrection),
      quota: quota ?? this.quota,
    );
  }
}

class VoiceSessionController extends Notifier<VoiceSessionState> {
  final AudioLevelSource levelSource = AudioLevelSource();
  ClauseSpeaker? _speaker;
  late SpeechCaptureService _speechCapture;
  StreamSubscription<TutorTurnEvent>? _turnSub;
  bool _disposed = false;

  @override
  VoiceSessionState build() {
    _disposed = false;
    _speechCapture = ref.read(speechCaptureProvider);
    _speaker = ClauseSpeaker(
      voiceOver: ref.read(voiceOverProvider),
      levelSource: levelSource,
      onSpeakingStateChanged: _onSpeakingChanged,
    );
    ref.onDispose(() {
      _disposed = true;
      unawaited(_turnSub?.cancel());
      _turnSub = null;
      unawaited(_speaker?.interrupt());
      levelSource.dispose();
    });
    return const VoiceSessionState(
      orbState: OrbState.idle,
      liveTranscript: '',
      showTranscript: true,
      micNoticeAccepted: false,
    );
  }

  void _onSpeakingChanged(bool speaking) {
    if (_disposed) {
      return;
    }
    if (speaking) {
      state = state.copyWith(orbState: OrbState.speaking);
    } else if (state.orbState == OrbState.speaking) {
      state = state.copyWith(orbState: OrbState.idle);
    }
  }

  void acceptMicNotice() {
    state = state.copyWith(micNoticeAccepted: true);
  }

  void toggleTranscript() {
    state = state.copyWith(showTranscript: !state.showTranscript);
  }

  Future<void> pause() async {
    await stopAll();
    if (!_disposed) {
      state = state.copyWith(orbState: OrbState.paused);
    }
  }

  Future<void> stopAll() async {
    await _turnSub?.cancel();
    _turnSub = null;
    await _speechCapture.stopListening();
    await _speaker?.interrupt();
    levelSource.reset();
    if (!_disposed) {
      state = state.copyWith(orbState: OrbState.idle);
    }
  }

  Future<void> handleOrbTap() async {
    switch (state.orbState) {
      case OrbState.idle:
      case OrbState.paused:
      case OrbState.offline:
        await _startListening();
      case OrbState.listening:
        await _finishListeningAndRunTurn();
      case OrbState.thinking:
        await _turnSub?.cancel();
        _turnSub = null;
        state = state.copyWith(orbState: OrbState.idle);
      case OrbState.speaking:
        await _speaker?.interrupt();
        state = state.copyWith(orbState: OrbState.idle);
    }
  }

  Future<void> submitTextTurn(String transcript) async {
    final trimmed = transcript.trim();
    if (trimmed.isEmpty) {
      return;
    }
    state = state.copyWith(
      liveTranscript: trimmed,
      orbState: OrbState.thinking,
      clearCorrection: true,
    );
    await _runCascadeTurn(trimmed);
  }

  Future<void> _startListening() async {
    await _speaker?.interrupt();
    if (_disposed) {
      return;
    }
    state = state.copyWith(
      micNoticeAccepted: true,
      orbState: OrbState.listening,
      liveTranscript: '',
      statusBanner: '',
    );

    final started = await _speechCapture.startListening(
      onResult: (words) {
        if (!_disposed && words.trim().isNotEmpty) {
          state = state.copyWith(liveTranscript: words.trim());
        }
      },
      onSoundLevel: (lvl) {
        levelSource.pushRawLevel(lvl);
      },
    );

    if (!started && !_disposed) {
      levelSource.reset();
      state = state.copyWith(
        orbState: OrbState.offline,
        statusBanner: 'Mikrofon tidak tersedia di perangkat ini.',
      );
    }
  }

  Future<void> _finishListeningAndRunTurn() async {
    await _speechCapture.stopListening();
    levelSource.reset();
    if (_disposed) {
      return;
    }
    final spoken = state.liveTranscript.trim();
    if (spoken.isEmpty) {
      state = state.copyWith(orbState: OrbState.idle);
      return;
    }
    state = state.copyWith(
      orbState: OrbState.thinking,
      clearCorrection: true,
    );
    await _runCascadeTurn(spoken);
  }

  Future<void> _runCascadeTurn(String prompt) async {
    final auth = ref.read(authProvider);
    final profile = ref.read(profileProvider);
    final tutorState = ref.read(tutorProvider);
    final useRemote = !auth.isOfflineMode && auth.accessToken.isNotEmpty;

    if (!useRemote) {
      await _runLocalFallbackTurn(prompt, banner: 'offline');
      return;
    }

    final history = _recentHistory(tutorState.messages);
    final selectedBook = tutorState.selectedBook;
    final fullText = StringBuffer();
    TutorCorrectionCard? correction;
    TutorQuotaStatus? latestQuota;
    var latestCitations = const <TutorBookCitation>[];
    var receivedAny = false;

    final completer = Completer<void>();
    _turnSub = ref
        .read(tutorTurnsClientProvider)
        .streamTurn(
          accessToken: auth.accessToken,
          prompt: prompt,
          languageCode: profile.preferredLanguage.code,
          history: history,
          sandbox: tutorState.sandbox.toDto(profile.targetTopikLevel),
          mode: 'cascade',
          bookContext: selectedBook?.toDto(),
        )
        .listen(
      (event) {
        if (_disposed) {
          return;
        }
        switch (event.type) {
          case TutorTurnEventType.token:
            receivedAny = true;
            fullText.write(event.token);
          case TutorTurnEventType.clause:
            receivedAny = true;
            _speaker?.enqueue(
              VoiceClause(seq: event.seq, text: event.text, lang: event.lang),
            );
          case TutorTurnEventType.correction:
            correction = event.correction;
          case TutorTurnEventType.citations:
            latestCitations = event.citations;
          case TutorTurnEventType.usage:
            latestQuota = event.quota;
          case TutorTurnEventType.error:
            state = state.copyWith(
              statusBanner: mapTutorErrorToFriendlyMessage(
                event.errorMessage,
                IeumL10n.of(profile.preferredLanguage),
                hasBookContext: selectedBook != null,
              ),
            );
          case TutorTurnEventType.translation:
          case TutorTurnEventType.done:
            break;
        }
      },
      onError: (Object err) async {
        final friendly = mapTutorErrorToFriendlyMessage(
          err,
          IeumL10n.of(profile.preferredLanguage),
          hasBookContext: selectedBook != null,
        );
        final strictRemoteError = err is ApiException &&
            (err.statusCode == 429 ||
                (selectedBook != null &&
                    (err.statusCode == 403 || err.statusCode == 404)));
        if (!receivedAny && !strictRemoteError && !_disposed) {
          await _runLocalFallbackTurn(prompt, banner: friendly);
        } else if (!_disposed) {
          state = state.copyWith(
            orbState: OrbState.idle,
            statusBanner: friendly,
          );
        }
        if (!completer.isCompleted) {
          completer.complete();
        }
      },
      onDone: () {
        if (!_disposed) {
          final reply = fullText.toString().trim();
          if (reply.isNotEmpty) {
            ref.read(tutorProvider.notifier).appendExternalExchange(
                  userText: prompt,
                  assistantText: reply,
                  feedbackNote: correction?.explanationId,
                  isLive: true,
                  citations: latestCitations,
                );
          }
          state = state.copyWith(
            lastCorrection: correction,
            quota: latestQuota,
            orbState: (_speaker?.isSpeaking ?? false)
                ? OrbState.speaking
                : OrbState.idle,
          );
        }
        if (!completer.isCompleted) {
          completer.complete();
        }
      },
    );

    await completer.future;
  }

  Future<void> _runLocalFallbackTurn(
    String prompt, {
    required String banner,
  }) async {
    final profile = ref.read(profileProvider);
    final sandbox = ref.read(tutorProvider).sandbox;
    final offlineClient = const SmartOfflineTutorClient();
    final buffer = StringBuffer();
    await for (final tok in offlineClient.streamReply(
      prompt,
      profile.preferredLanguage,
      sandbox,
      profile.targetTopikLevel,
    )) {
      if (_disposed) {
        return;
      }
      buffer.write(tok);
    }
    final reply = buffer.toString().trim();
    if (reply.isNotEmpty) {
      ref.read(tutorProvider.notifier).appendExternalExchange(
            userText: prompt,
            assistantText: reply,
            isLive: false,
          );
      _speaker?.enqueue(VoiceClause(seq: 1, text: reply, lang: 'ko'));
    }
    if (!_disposed) {
      state = state.copyWith(
        statusBanner: banner,
        orbState:
            (_speaker?.isSpeaking ?? false) ? OrbState.speaking : OrbState.idle,
      );
    }
  }

  List<Map<String, String>> _recentHistory(List<TutorMessage> messages) {
    final valid = messages.where((m) => m.text.trim().isNotEmpty).toList();
    final start = valid.length > 6 ? valid.length - 6 : 0;
    return [
      for (final msg in valid.sublist(start))
        {
          'role': msg.isUser ? 'user' : 'assistant',
          'content': msg.text,
        },
    ];
  }
}

final voiceSessionControllerProvider =
    NotifierProvider<VoiceSessionController, VoiceSessionState>(
  VoiceSessionController.new,
);
