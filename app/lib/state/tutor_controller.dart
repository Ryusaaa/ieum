import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/network/ieum_api_client.dart';
import 'package:ieum_app/features/auth/auth_controller.dart';
import 'package:ieum_app/features/avatar/avatar_state.dart';
import 'package:ieum_app/state/session_controller.dart';

class TutorMessage {
  const TutorMessage({
    required this.isUser,
    required this.text,
  });

  final bool isUser;
  final String text;
}

abstract interface class TutorClient {
  Stream<String> streamReply(String prompt);
}

class FakeTutorClient implements TutorClient {
  const FakeTutorClient();

  @override
  Stream<String> streamReply(String prompt) async* {
    yield '안녕하세요! ';
    yield 'Pertanyaanmu "$prompt" ';
    yield 'sudah diterima oleh tutor 이음.';
  }
}

class TutorState {
  const TutorState({
    required this.messages,
    required this.isStreaming,
    this.isListening = false,
    this.characterState = IeumCharacterState.idle,
    this.amplitude = 0,
    this.canRetry = false,
    this.lastPrompt,
  });

  final List<TutorMessage> messages;
  final bool isStreaming;
  final bool isListening;
  final IeumCharacterState characterState;
  final double amplitude;
  final bool canRetry;
  final String? lastPrompt;

  TutorState copyWith({
    List<TutorMessage>? messages,
    bool? isStreaming,
    bool? isListening,
    IeumCharacterState? characterState,
    double? amplitude,
    bool? canRetry,
    String? lastPrompt,
  }) {
    return TutorState(
      messages: messages ?? this.messages,
      isStreaming: isStreaming ?? this.isStreaming,
      isListening: isListening ?? this.isListening,
      characterState: characterState ?? this.characterState,
      amplitude: amplitude ?? this.amplitude,
      canRetry: canRetry ?? this.canRetry,
      lastPrompt: lastPrompt ?? this.lastPrompt,
    );
  }
}

class TutorController extends Notifier<TutorState> {
  final TutorClient _fallbackClient = const FakeTutorClient();

  @override
  TutorState build() {
    return const TutorState(messages: [], isStreaming: false);
  }

  void setListening(bool active, {double amplitude = 0}) {
    state = state.copyWith(
      isListening: active,
      amplitude: active ? amplitude : 0,
      characterState:
          active ? IeumCharacterState.listen : IeumCharacterState.idle,
    );
  }

  void setTalkingAmplitude(double amplitude) {
    state = state.copyWith(
      amplitude: amplitude.clamp(0.0, 1.0),
      characterState:
          amplitude > 0 ? IeumCharacterState.talk : IeumCharacterState.idle,
    );
  }

  void markSleep() {
    if (state.isStreaming || state.isListening) {
      return;
    }
    state = state.copyWith(characterState: IeumCharacterState.sleep);
  }

  void wakeUp() {
    if (state.characterState == IeumCharacterState.sleep) {
      state = state.copyWith(characterState: IeumCharacterState.idle);
    }
  }

  Future<void> sendMessage(String prompt) async {
    final trimmed = prompt.trim();
    if (trimmed.isEmpty || state.isStreaming) {
      return;
    }
    state = TutorState(
      messages: [
        ...state.messages,
        TutorMessage(isUser: true, text: trimmed),
        const TutorMessage(isUser: false, text: ''),
      ],
      isStreaming: true,
      isListening: false,
      characterState: IeumCharacterState.think,
      lastPrompt: trimmed,
    );

    await _consumeStream(trimmed);
  }

  Future<void> retryLast() async {
    final prompt = state.lastPrompt;
    if (prompt == null || state.isStreaming) {
      return;
    }
    state = state.copyWith(
      isStreaming: true,
      canRetry: false,
      characterState: IeumCharacterState.think,
    );
    await _consumeStream(prompt);
  }

  Future<void> _consumeStream(String prompt) async {
    final auth = ref.read(authProvider);
    final langCode = ref.read(profileProvider).preferredLanguage.code;
    final useRemote = !auth.isOfflineMode && auth.accessToken.isNotEmpty;
    final Stream<String> stream = useRemote
        ? ref.read(ieumApiClientProvider).streamTutor(
              accessToken: auth.accessToken,
              prompt: prompt,
              languageCode: langCode,
            )
        : _fallbackClient.streamReply(prompt);

    final buffer = StringBuffer();
    try {
      await for (final token in stream) {
        buffer.write(token);
        final updated = [...state.messages];
        updated[updated.length - 1] =
            TutorMessage(isUser: false, text: buffer.toString());
        state = state.copyWith(
          messages: updated,
          isStreaming: true,
          characterState: IeumCharacterState.talk,
          amplitude: 0.72,
        );
      }
      IeumFeedback.play(FeedbackType.tutorMsg);
      state = state.copyWith(
        isStreaming: false,
        canRetry: false,
        amplitude: 0,
        characterState: IeumCharacterState.idle,
      );
    } catch (_) {
      IeumFeedback.play(FeedbackType.error);
      if (buffer.isEmpty) {
        final fallback = await _collectFallback(prompt);
        final updated = [...state.messages];
        updated[updated.length - 1] =
            TutorMessage(isUser: false, text: fallback);
        state = state.copyWith(
          messages: updated,
          isStreaming: false,
          canRetry: false,
          amplitude: 0,
          characterState: IeumCharacterState.sadSoft,
        );
      } else {
        state = state.copyWith(
          isStreaming: false,
          canRetry: true,
          amplitude: 0,
          characterState: IeumCharacterState.sadSoft,
        );
      }
    }
  }

  Future<String> _collectFallback(String prompt) async {
    final buffer = StringBuffer();
    await for (final tok in _fallbackClient.streamReply(prompt)) {
      buffer.write(tok);
    }
    return buffer.toString();
  }
}

final tutorProvider =
    NotifierProvider<TutorController, TutorState>(TutorController.new);
