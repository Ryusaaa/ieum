import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/feedback/korean_speech_normalizer.dart';
import 'package:ieum_app/core/network/ieum_api_client.dart';
import 'package:ieum_app/features/auth/auth_controller.dart';
import 'package:ieum_app/features/avatar/avatar_state.dart';
import 'package:ieum_app/features/practice/pronunciation_scorer.dart';
import 'package:ieum_app/models/profile_models.dart';
import 'package:ieum_app/state/session_controller.dart';

class TutorMessage {
  const TutorMessage({
    required this.isUser,
    required this.text,
    this.feedbackNote,
    this.pronunciationScore,
    this.isLive = false,
  });

  final bool isUser;
  final String text;
  final String? feedbackNote;
  final int? pronunciationScore;
  final bool isLive;
}

abstract interface class TutorClient {
  Stream<String> streamReply(String prompt, PreferredLanguage language);
}

class SmartOfflineTutorClient implements TutorClient {
  const SmartOfflineTutorClient();

  static const Duration _tokenPace = Duration(milliseconds: 14);
  static const int _chunkCount = 5;

  @override
  Stream<String> streamReply(
    String prompt,
    PreferredLanguage language,
  ) async* {
    final full = _composeReply(prompt, language);
    final chunkSize = (full.length / _chunkCount).ceil().clamp(1, full.length);
    for (var start = 0; start < full.length; start += chunkSize) {
      final end = (start + chunkSize).clamp(0, full.length);
      await Future<void>.delayed(_tokenPace);
      yield full.substring(start, end);
    }
  }

  String _composeReply(String prompt, PreferredLanguage language) {
    final lower = prompt.toLowerCase();
    final hangulSnippet = KoreanSpeechNormalizer.extractKoreanPreview(prompt);

    if (lower.contains('topik') || lower.contains('예문')) {
      return switch (language) {
        PreferredLanguage.id => '안녕하세요! 저는 매일 도서관에서 한국어를 공부합니다.\n'
            'Arti: Halo! Saya setiap hari belajar bahasa Korea di perpustakaan.\n'
            'Feedback: Perhatikan partikel 장소 "에서" (di tempat aktivitas) dan akhiran sopan "-ㅂ니다".',
        PreferredLanguage.en => '안녕하세요! 저는 매일 도서관에서 한국어를 공부합니다.\n'
            'Meaning: Hello! I study Korean at the library every day.\n'
            'Feedback: Notice the action-location particle "에서" and formal ending "-ㅂ니다".',
        PreferredLanguage.ko => '안녕하세요! 저는 매일 도서관에서 한국어를 공부합니다.\n'
            '피드백: 동작이 일어나는 장소에는 "에서"를 쓰고, 격식체 어미 "-ㅂ니다"를 확인해 보세요.',
      };
    }

    if (lower.contains('pelan') ||
        lower.contains('slow') ||
        lower.contains('천천히')) {
      return switch (language) {
        PreferredLanguage.id => '천천히 같이 연습해요. 안-녕-하-세-요.\n'
            'Feedback: Tekan tombol 0.75× Pelan di bawah untuk mendengar jeda tiap suku kata.',
        PreferredLanguage.en => '천천히 같이 연습해요. 안-녕-하-세-요.\n'
            'Feedback: Tap 0.75× Slow below to hear each syllable clearly.',
        PreferredLanguage.ko => '천천히 같이 연습해요. 안-녕-하-세-요.\n'
            '피드백: 아래 0.75× 버튼을 눌러 음절별 발음을 천천히 들어 보세요.',
      };
    }

    if (lower.contains('pelafalan') ||
        lower.contains('koreksi') ||
        lower.contains('pronunciation') ||
        lower.contains('발음')) {
      final target = hangulSnippet.isNotEmpty ? hangulSnippet : '안녕하세요';
      return switch (language) {
        PreferredLanguage.id =>
          '$target — Ucapkan dengan intonasi lembut di suku kata terakhir.\n'
              'Feedback: Tekan "Cek Ucap" di kartu pesan ini lalu ucapkan "$target" ke mikrofon untuk melihat skor per suku kata.',
        PreferredLanguage.en =>
          '$target — Keep a steady vowel length on the final syllable.\n'
              'Feedback: Tap "Speak Check" below and read "$target" aloud for a syllable-by-syllable score.',
        PreferredLanguage.ko => '$target — 마지막 음절 모음을 분명하고 부드럽게 발음해 보세요.\n'
            '피드백: 아래 "발음 확인" 버튼을 눌러 직접 말하면 음절별 정확도를 바로 확인할 수 있습니다.',
      };
    }

    if (hangulSnippet.isNotEmpty) {
      return switch (language) {
        PreferredLanguage.id =>
          '안녕하세요! "$hangulSnippet" frasa yang bagus untuk dilatih.\n'
              'Feedback: Dengarkan Voice Over ko-KR di bawah, lalu coba buat kalimat dengan "$hangulSnippet + 예요/입니다".',
        PreferredLanguage.en =>
          '안녕하세요! "$hangulSnippet" is a great Korean phrase to practice.\n'
              'Feedback: Play the ko-KR voice below and try combining "$hangulSnippet" with "-예요 / -입니다".',
        PreferredLanguage.ko => '안녕하세요! "$hangulSnippet" 표현을 아주 잘 선택하셨어요.\n'
            '피드백: 아래 음성으로 억양을 확인하고 "-예요 / -입니다" 문형으로 문장을 만들어 보세요.',
      };
    }

    return switch (language) {
      PreferredLanguage.id => '안녕하세요! 오늘도 한국어 공부를 이어가 볼까요?\n'
          'Feedback: Ketik kata Hangul atau tekan contoh TOPIK I untuk mendapatkan koreksi tata bahasa dan pelafalan langsung.',
      PreferredLanguage.en => '안녕하세요! Ready to practice Korean together today?\n'
          'Feedback: Enter a Korean phrase or pick a TOPIK I prompt for instant grammar and pronunciation feedback.',
      PreferredLanguage.ko => '안녕하세요! 오늘도 함께 한국어를 연습해 볼까요?\n'
          '피드백: 한국어 문장이나 TOPIK I 예문을 선택하면 바로 문법·발음 피드백을 드립니다.',
    };
  }
}

class TutorState {
  const TutorState({
    required this.messages,
    required this.isStreaming,
    this.isListening = false,
    this.isLiveMode = false,
    this.characterState = IeumCharacterState.idle,
    this.amplitude = 0,
    this.canRetry = false,
    this.lastPrompt,
    this.statusNotice,
  });

  final List<TutorMessage> messages;
  final bool isStreaming;
  final bool isListening;
  final bool isLiveMode;
  final IeumCharacterState characterState;
  final double amplitude;
  final bool canRetry;
  final String? lastPrompt;
  final String? statusNotice;

  TutorState copyWith({
    List<TutorMessage>? messages,
    bool? isStreaming,
    bool? isListening,
    bool? isLiveMode,
    IeumCharacterState? characterState,
    double? amplitude,
    bool? canRetry,
    String? lastPrompt,
    String? statusNotice,
    bool clearNotice = false,
  }) {
    return TutorState(
      messages: messages ?? this.messages,
      isStreaming: isStreaming ?? this.isStreaming,
      isListening: isListening ?? this.isListening,
      isLiveMode: isLiveMode ?? this.isLiveMode,
      characterState: characterState ?? this.characterState,
      amplitude: amplitude ?? this.amplitude,
      canRetry: canRetry ?? this.canRetry,
      lastPrompt: lastPrompt ?? this.lastPrompt,
      statusNotice: clearNotice ? null : (statusNotice ?? this.statusNotice),
    );
  }
}

class TutorController extends Notifier<TutorState> {
  final TutorClient _fallbackClient = const SmartOfflineTutorClient();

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

  void setNotice(String? notice) {
    state = state.copyWith(
      statusNotice: notice,
      clearNotice: notice == null,
    );
  }

  void recordPronunciationFeedback({
    required String target,
    required String recognized,
    required PreferredLanguage language,
  }) {
    final eval = PronunciationScorer.evaluate(
      target: target,
      recognized: recognized,
    );
    final pct = eval.percent;
    final good = eval.syllables
        .where((s) => s.rating == SyllableMatchRating.good)
        .map((s) => s.syllable)
        .join(' ');
    final retry = eval.syllables
        .where((s) => s.rating != SyllableMatchRating.good)
        .map((s) => s.syllable)
        .join(' ');
    final reply = switch (language) {
      PreferredLanguage.id => recognized.trim().isEmpty
          ? 'Suara belum tertangkap jelas untuk "$target".\n'
              'Feedback: Coba dekatkan mikrofon dan ucapkan "$target" perlahan.'
          : 'Hasil ucap: "$recognized" (Target: "$target") — Skor $pct%.\n'
              'Feedback: ${retry.isEmpty ? "Pelafalan sudah akurat!" : "Perjelas suku kata: $retry"}${good.isNotEmpty ? " • Bagus: $good" : ""}',
      PreferredLanguage.en => recognized.trim().isEmpty
          ? 'Could not clearly hear "$target".\n'
              'Feedback: Speak "$target" closer to the microphone at a steady pace.'
          : 'Spoken: "$recognized" (Target: "$target") — Score $pct%.\n'
              'Feedback: ${retry.isEmpty ? "Great pronunciation!" : "Refine syllables: $retry"}${good.isNotEmpty ? " • Clear: $good" : ""}',
      PreferredLanguage.ko => recognized.trim().isEmpty
          ? '"$target" 발음이 명확히 인식되지 않았습니다.\n'
              '피드백: 마이크 가까이에서 천천히 다시 말해 보세요.'
          : '인식 결과: "$recognized" (목표: "$target") — 정확도 $pct%.\n'
              '피드백: ${retry.isEmpty ? "발음이 아주 정확해요!" : "다시 연습할 음절: $retry"}${good.isNotEmpty ? " • 정확함: $good" : ""}',
    };
    IeumFeedback.play(pct >= 70 ? FeedbackType.correct : FeedbackType.wrong);
    state = state.copyWith(
      messages: [
        ...state.messages,
        TutorMessage(
          isUser: false,
          text: reply,
          pronunciationScore: pct,
        ),
      ],
      characterState:
          pct >= 70 ? IeumCharacterState.cheer : IeumCharacterState.sadSoft,
    );
  }

  Future<void> sendMessage(String prompt) async {
    final trimmed = prompt.trim();
    if (trimmed.isEmpty || state.isStreaming) {
      return;
    }
    final history = _recentHistory();
    state = TutorState(
      messages: [
        ...state.messages,
        TutorMessage(isUser: true, text: trimmed),
        const TutorMessage(isUser: false, text: ''),
      ],
      isStreaming: true,
      isListening: false,
      isLiveMode: state.isLiveMode,
      characterState: IeumCharacterState.think,
      lastPrompt: trimmed,
    );

    await _consumeStream(trimmed, history);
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
      clearNotice: true,
    );
    await _consumeStream(prompt, _recentHistory());
  }

  List<Map<String, String>> _recentHistory() {
    final valid =
        state.messages.where((m) => m.text.trim().isNotEmpty).toList();
    final start = valid.length > 6 ? valid.length - 6 : 0;
    return [
      for (final msg in valid.sublist(start))
        {
          'role': msg.isUser ? 'user' : 'assistant',
          'content': msg.text,
        },
    ];
  }

  Future<void> _consumeStream(
    String prompt,
    List<Map<String, String>> history,
  ) async {
    final auth = ref.read(authProvider);
    final lang = ref.read(profileProvider).preferredLanguage;
    final useRemote = !auth.isOfflineMode && auth.accessToken.isNotEmpty;
    final Stream<String> stream = useRemote
        ? ref.read(ieumApiClientProvider).streamTutor(
              accessToken: auth.accessToken,
              prompt: prompt,
              languageCode: lang.code,
              history: history,
            )
        : _fallbackClient.streamReply(prompt, lang);

    final buffer = StringBuffer();
    try {
      await for (final token in stream) {
        buffer.write(token);
        final parsed = _splitFeedback(buffer.toString());
        final updated = [...state.messages];
        updated[updated.length - 1] = TutorMessage(
          isUser: false,
          text: parsed.main,
          feedbackNote: parsed.feedback,
          isLive: useRemote,
        );
        state = state.copyWith(
          messages: updated,
          isStreaming: true,
          isLiveMode: useRemote,
          characterState: IeumCharacterState.talk,
          amplitude: 0.72,
          clearNotice: true,
        );
      }
      IeumFeedback.play(FeedbackType.tutorMsg);
      state = state.copyWith(
        isStreaming: false,
        canRetry: false,
        amplitude: 0,
        characterState: IeumCharacterState.idle,
      );
    } catch (err) {
      IeumFeedback.play(FeedbackType.error);
      if (buffer.isEmpty) {
        final fallbackBuf = StringBuffer();
        await for (final tok in _fallbackClient.streamReply(prompt, lang)) {
          fallbackBuf.write(tok);
        }
        final parsed = _splitFeedback(fallbackBuf.toString());
        final updated = [...state.messages];
        updated[updated.length - 1] = TutorMessage(
          isUser: false,
          text: parsed.main,
          feedbackNote: parsed.feedback,
          isLive: false,
        );
        state = state.copyWith(
          messages: updated,
          isStreaming: false,
          isLiveMode: false,
          canRetry: true,
          amplitude: 0,
          characterState: IeumCharacterState.sadSoft,
          statusNotice: err.toString(),
        );
      } else {
        state = state.copyWith(
          isStreaming: false,
          canRetry: true,
          amplitude: 0,
          characterState: IeumCharacterState.sadSoft,
          statusNotice: err.toString(),
        );
      }
    }
  }

  ({String main, String? feedback}) _splitFeedback(String raw) {
    final marker = RegExp(r'\n?(Feedback:|Umpan balik:|피드백:)\s*');
    final match = marker.firstMatch(raw);
    if (match == null) {
      return (main: raw.trim(), feedback: null);
    }
    final main = raw.substring(0, match.start).trim();
    final fb = raw.substring(match.end).trim();
    return (
      main: main.isEmpty ? raw.trim() : main,
      feedback: fb.isEmpty ? null : fb
    );
  }
}

final tutorProvider =
    NotifierProvider<TutorController, TutorState>(TutorController.new);
