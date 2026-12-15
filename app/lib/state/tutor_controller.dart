import 'package:flutter_riverpod/flutter_riverpod.dart';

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
  });

  final List<TutorMessage> messages;
  final bool isStreaming;
}

class TutorController extends Notifier<TutorState> {
  final TutorClient _client = const FakeTutorClient();

  @override
  TutorState build() {
    return const TutorState(messages: [], isStreaming: false);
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
    );

    final buffer = StringBuffer();
    await for (final token in _client.streamReply(trimmed)) {
      buffer.write(token);
      final updated = [...state.messages];
      updated[updated.length - 1] =
          TutorMessage(isUser: false, text: buffer.toString());
      state = TutorState(messages: updated, isStreaming: true);
    }
    state = TutorState(messages: state.messages, isStreaming: false);
  }
}

final tutorProvider =
    NotifierProvider<TutorController, TutorState>(TutorController.new);
