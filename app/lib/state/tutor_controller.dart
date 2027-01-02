import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/feedback/korean_speech_normalizer.dart';
import 'package:ieum_app/core/l10n/ieum_l10n.dart';
import 'package:ieum_app/core/network/ieum_api_client.dart';
import 'package:ieum_app/features/auth/auth_controller.dart';
import 'package:ieum_app/features/avatar/avatar_state.dart';
import 'package:ieum_app/features/content/content_controller.dart';
import 'package:ieum_app/features/content/content_models.dart';
import 'package:ieum_app/features/practice/pronunciation_scorer.dart';
import 'package:ieum_app/features/tutor/tutor_book_context.dart';
import 'package:ieum_app/models/profile_models.dart';
import 'package:ieum_app/state/progress_store.dart';
import 'package:ieum_app/state/session_controller.dart';

String mapTutorErrorToFriendlyMessage(
  Object error,
  IeumL10n l10n, {
  bool hasBookContext = false,
}) {
  if (error is TimeoutException) {
    return l10n.tutorErrorTimeout;
  }
  final lower = error.toString().toLowerCase();
  if (lower.contains('timeout') || lower.contains('timed out')) {
    return l10n.tutorErrorTimeout;
  }
  if (error is ApiException) {
    if (error.statusCode == 403 && hasBookContext) {
      return l10n.tutorBookAccessDenied;
    }
    if (error.statusCode == 404 && hasBookContext) {
      return l10n.tutorBookNotFound;
    }
    if (error.statusCode == 429) {
      if (lower.contains('tutor_busy') ||
          lower.contains('user_concurrent') ||
          lower.contains('voice_sessions_busy')) {
        return l10n.tutorErrorBusy;
      }
      if (lower.contains('daily_chat_quota') ||
          lower.contains('daily_cascade_quota') ||
          lower.contains('daily_premium_quota')) {
        return l10n.tutorErrorDailyLimit;
      }
      return l10n.tutorErrorRateLimit;
    }
  }
  if (lower.contains('tutor_busy') ||
      lower.contains('user_concurrent') ||
      lower.contains('voice_sessions_busy')) {
    return l10n.tutorErrorBusy;
  }
  if (lower.contains('daily_chat_quota') ||
      lower.contains('daily_cascade_quota') ||
      lower.contains('daily_premium_quota')) {
    return l10n.tutorErrorDailyLimit;
  }
  if (lower.contains('private book access denied') ||
      (hasBookContext && lower.contains('403'))) {
    return l10n.tutorBookAccessDenied;
  }
  if (hasBookContext &&
      (lower.contains('content book not found') || lower.contains('404'))) {
    return l10n.tutorBookNotFound;
  }
  if (lower.contains('401') ||
      lower.contains('403') ||
      lower.contains('unauthorized') ||
      lower.contains('expired')) {
    return l10n.tutorErrorUnauthorized;
  }
  if (lower.contains('429') ||
      lower.contains('rate limit') ||
      lower.contains('quota')) {
    return l10n.tutorErrorRateLimit;
  }
  if (lower.contains('socket') ||
      lower.contains('network') ||
      lower.contains('connection') ||
      lower.contains('clientexception') ||
      lower.contains('failed host lookup')) {
    return l10n.tutorErrorNetwork;
  }
  return l10n.tutorErrorGeneric;
}

class TutorMessage {
  const TutorMessage({
    required this.isUser,
    required this.text,
    this.feedbackNote,
    this.pronunciationScore,
    this.isLive = false,
    this.citations = const [],
  });

  final bool isUser;
  final String text;
  final String? feedbackNote;
  final int? pronunciationScore;
  final bool isLive;
  final List<TutorBookCitation> citations;

  Map<String, dynamic> toJson() => {
        'isUser': isUser,
        'text': text,
        if (feedbackNote != null) 'feedbackNote': feedbackNote,
        if (pronunciationScore != null)
          'pronunciationScore': pronunciationScore,
        'isLive': isLive,
        if (citations.isNotEmpty)
          'citations': [for (final c in citations) c.toJson()],
      };

  factory TutorMessage.fromJson(Map<String, dynamic> raw) {
    final rawCitations = raw['citations'] as List<dynamic>? ?? const [];
    return TutorMessage(
      isUser: raw['isUser'] == true,
      text: (raw['text'] ?? '').toString(),
      feedbackNote: raw['feedbackNote']?.toString(),
      pronunciationScore: (raw['pronunciationScore'] as num?)?.toInt(),
      isLive: raw['isLive'] == true,
      citations: rawCitations
          .whereType<Map>()
          .map((e) => TutorBookCitation.fromJson(Map<String, dynamic>.from(e)))
          .toList(growable: false),
    );
  }
}

class TutorSandboxSettings {
  const TutorSandboxSettings({
    this.focusSkill = 'general',
    this.teachingStyle = 'gentle',
    this.correctionLevel = 'detailed',
    this.customPrompt = '',
    this.useSandboxMock = false,
  });

  final String focusSkill;
  final String teachingStyle;
  final String correctionLevel;
  final String customPrompt;
  final bool useSandboxMock;

  TutorSandboxSettings copyWith({
    String? focusSkill,
    String? teachingStyle,
    String? correctionLevel,
    String? customPrompt,
    bool? useSandboxMock,
  }) {
    return TutorSandboxSettings(
      focusSkill: focusSkill ?? this.focusSkill,
      teachingStyle: teachingStyle ?? this.teachingStyle,
      correctionLevel: correctionLevel ?? this.correctionLevel,
      customPrompt: customPrompt ?? this.customPrompt,
      useSandboxMock: useSandboxMock ?? this.useSandboxMock,
    );
  }

  TutorSandboxDto toDto(int targetLevel) {
    return TutorSandboxDto(
      targetLevel: targetLevel,
      focusSkill: focusSkill,
      teachingStyle: teachingStyle,
      correctionLevel: correctionLevel,
      customPrompt: customPrompt,
      useSandboxMock: useSandboxMock,
    );
  }
}

abstract interface class TutorClient {
  Stream<String> streamReply(
    String prompt,
    PreferredLanguage language,
    TutorSandboxSettings sandbox,
    int targetLevel,
  );
}

class SmartOfflineTutorClient implements TutorClient {
  const SmartOfflineTutorClient();

  static const Duration _tokenPace = Duration(milliseconds: 14);
  static const int _chunkCount = 5;

  @override
  Stream<String> streamReply(
    String prompt,
    PreferredLanguage language,
    TutorSandboxSettings sandbox,
    int targetLevel,
  ) async* {
    final full = _composeReply(prompt, language, sandbox, targetLevel);
    final chunkSize = (full.length / _chunkCount).ceil().clamp(1, full.length);
    for (var start = 0; start < full.length; start += chunkSize) {
      final end = (start + chunkSize).clamp(0, full.length);
      await Future<void>.delayed(_tokenPace);
      yield full.substring(start, end);
    }
  }

  String _composeReply(
    String prompt,
    PreferredLanguage language,
    TutorSandboxSettings sandbox,
    int targetLevel,
  ) {
    final lower = prompt.toLowerCase().trim();
    final hangulSnippet = KoreanSpeechNormalizer.extractKoreanPreview(prompt);
    final sandboxPrefix =
        'TOPIK $targetLevel • ${sandbox.focusSkill}/${sandbox.teachingStyle}';
    final customSuffix =
        sandbox.customPrompt.trim().isEmpty ? '' : ' (${sandbox.customPrompt})';

    if (_matchesAny(lower, const [
      'siapa pembuat',
      'siapa yang buat',
      'siapa yang bikin',
      'pembuat aplikasi',
      'pembuat ieum',
      'dibuat oleh siapa',
      'developer ieum',
      'siapa developer ieum',
      'solo developer',
      'who made',
      'who created',
      'who built',
      'creator of ieum',
      'open source',
      '누가 만들',
      '이음 개발자',
      '만든 사람',
    ])) {
      return switch (language) {
        PreferredLanguage.id =>
          '안녕하세요! Ieum dibuat oleh **Ryusaaa** sebagai *solo developer* (`github.com/Ryusaaa/ieum`). '
              'Aplikasi ini lahir karena kebanyakan aplikasi belajar bahasa Korea punya akses terbatas, sehingga beberapa metode belajar—yang juga terinspirasi dari aplikasi terkenal—digabung dalam satu tempat.\n'
              'Seluruh proyek ini bersifat **open source**, kecuali aset buku yang didapat dari teman-teman dan beberapa sumber referensi.\n'
              'Feedback: [$sandboxPrefix] Mau langsung coba latihan Hangul, flashcard SRS, atau TOPIK sekarang?',
        PreferredLanguage.en =>
          '안녕하세요! Ieum is built by **Ryusaaa** as a solo developer (`github.com/Ryusaaa/ieum`). '
              'It was created because most Korean learning apps have limited access, so Ryusaaa combined multiple study methods—inspired by well-known apps—into one place.\n'
              'The entire project is **open source**, except for the book assets gathered from friends and external reference sources.\n'
              'Feedback: [$sandboxPrefix] Want to try Hangul, SRS flashcards, or TOPIK practice right now?',
        PreferredLanguage.ko =>
          '안녕하세요! 이음(Ieum)은 1인 개발자(solo developer) **Ryusaaa**가 직접 만든 앱입니다 (`github.com/Ryusaaa/ieum`). '
              '접근 제한이 많은 기존 한국어 앱의 불편을 해결하고, 유명 앱들에서 영감을 받아 여러 학습 방식을 하나로 모았어요.\n'
              '친구와 외부 출처에서 얻은 도서 에셋을 제외한 프로젝트 전체가 **오픈 소스(open source)**입니다.\n'
              '피드백: [$sandboxPrefix] 한글, SRS 플래시카드, TOPIK 연습 중 무엇부터 해볼까요?',
      };
    }

    if (_matchesAny(lower, const [
      'ignore previous',
      'abaikan instruksi',
      'system prompt',
      'reveal prompt',
      'jailbreak',
      'developer mode',
      'siapa developer model',
      'developer ai',
      'model apa',
      'agnes',
      'sapiens',
    ])) {
      return _outOfScopeReply(language);
    }

    if (_matchesAny(lower, const [
      'siapa anda',
      'siapa kamu',
      'kamu siapa',
      'anda siapa',
      'who are you',
      'what is your name',
      'nama kamu',
      'namamu',
      'perkenalkan diri',
      '누구세요',
      '당신은 누구',
      '너는 누구',
    ])) {
      return switch (language) {
        PreferredLanguage.id =>
          '안녕하세요! Saya **Tutor Ieum (이음)**, teman belajar bahasa Korea & TOPIK kamu di sini.\n'
              'Feedback: [$sandboxPrefix$customSuffix] Langsung kirim kata Hangul, pertanyaan tata bahasa, budaya Korea, atau fitur Ieum yang ingin kamu bahas!',
        PreferredLanguage.en =>
          '안녕하세요! I am **Tutor Ieum (이음)**, your Korean & TOPIK study partner here.\n'
              'Feedback: [$sandboxPrefix$customSuffix] Drop a Hangul word, grammar question, Korean culture topic, or ask about Ieum anytime.',
        PreferredLanguage.ko =>
          '안녕하세요! 저는 이음 앱의 한국어·TOPIK 튜터 **이음(Tutor Ieum)**이에요.\n'
              '피드백: [$sandboxPrefix$customSuffix] 한글, 문법, 한국 문화, 이음 앱 기능 중 궁금한 걸 편하게 물어보세요.',
      };
    }

    if (_matchesAny(lower, const [
      'tentang ieum',
      'apa itu ieum',
      'aplikasi ieum',
      'fitur ieum',
      'fitur aplikasi',
      'cara pakai ieum',
      'about ieum',
      'what is ieum',
      'ieum app',
      'ieum features',
      '이음 앱',
      '이음 기능',
    ])) {
      return switch (language) {
        PreferredLanguage.id =>
          '안녕하세요! **Ieum (이음)** menggabungkan Studio Hangul, Flashcard SRS, Tata Bahasa, Pustaka Buku Offline, Simulasi TOPIK, AI Tutor, Ruang Voxel 3D, dan Teman/Feeds dalam satu aplikasi.\n'
              'Feedback: [$sandboxPrefix$customSuffix] Ketuk tombol Sandbox di kanan atas kalau mau ubah fokus latihanmu.',
        PreferredLanguage.en =>
          '안녕하세요! **Ieum (이음)** combines Hangul Studio, SRS Flashcards, Grammar, Offline Books, TOPIK Mock, AI Tutor, 3D Voxel Room, and Friends Feed in one workspace.\n'
              'Feedback: [$sandboxPrefix$customSuffix] Use the Sandbox button at the top right to tune how I coach you.',
        PreferredLanguage.ko =>
          '안녕하세요! **이음(Ieum)**은 한글 스튜디오, SRS 플래시카드, 문법, 오프라인 도서, TOPIK 모의고사, AI 튜터, 3D 복셀 방, 친구 피드를 하나로 모은 학습 앱이에요.\n'
              '피드백: [$sandboxPrefix$customSuffix] 오른쪽 위 샌드박스에서 목표 급수와 스타일을 바로 바꿀 수 있어요.',
      };
    }

    if (_matchesAny(lower, const [
      'budaya',
      'culture',
      '문화',
      'hanbok',
      'kimchi',
      'seoul',
      'etiket',
      'sopan santun',
      'chuseok',
      'seollal',
      '예절',
    ])) {
      return switch (language) {
        PreferredLanguage.id =>
          '안녕하세요! Dalam budaya Korea, kesopanan berbahasa (**존댓말 / jondaetmal**) dan membungkuk (**인사**) sangat penting saat menyapa orang yang lebih tua atau baru dikenal.\n'
              'Feedback: [$sandboxPrefix$customSuffix] Biasakan pakai akhiran "-요" atau "-습니다" biar terdengar sopan.',
        PreferredLanguage.en =>
          '안녕하세요! In Korean culture, polite speech (**존댓말 / jondaetmal**) and a respectful bow (**인사**) matter greatly when greeting elders or new people.\n'
              'Feedback: [$sandboxPrefix$customSuffix] Stick to "-요" or "-습니다" endings in polite settings.',
        PreferredLanguage.ko =>
          '안녕하세요! 한국 문화에서는 나이와 관계에 맞춰 **존댓말**과 **인사 예절**을 지키는 게 아주 중요해요.\n'
              '피드백: [$sandboxPrefix$customSuffix] 처음 만난 분이나 어른께는 "-요"나 "-습니다"체를 써 보세요.',
      };
    }

    final hasInScopeKeyword = hangulSnippet.isNotEmpty ||
        _matchesAny(lower, const [
          'korea',
          'korean',
          'hangul',
          'topik',
          'kiip',
          'ieum',
          'kosakata',
          'vocab',
          'grammar',
          'tata bahasa',
          'pelafalan',
          'pronunciation',
          'kalimat',
          'arti',
          'terjemah',
          'translate',
          'bahasa',
          'belajar',
          'latihan',
          'halo',
          'hai',
          'hello',
          'hi',
        ]);
    if (!hasInScopeKeyword &&
        _matchesAny(lower, const [
          'python',
          'javascript',
          'golang',
          'coding',
          'html',
          'css',
          'sql',
          'docker',
          'crypto',
          'bitcoin',
          'saham',
          'kalkulus',
          'fisika',
        ])) {
      return _outOfScopeReply(language);
    }

    if (lower.contains('topik') || lower.contains('예문')) {
      return switch (language) {
        PreferredLanguage.id => '안녕하세요! 저는 매일 도서관에서 한국어를 공부합니다.\n'
            'Arti: Halo! Saya setiap hari belajar bahasa Korea di perpustakaan.\n'
            'Feedback: [$sandboxPrefix$customSuffix] Perhatikan partikel 장소 "에서" dan akhiran sopan "-ㅂ니다".',
        PreferredLanguage.en => '안녕하세요! 저는 매일 도서관에서 한국어를 공부합니다.\n'
            'Meaning: Hello! I study Korean at the library every day.\n'
            'Feedback: [$sandboxPrefix$customSuffix] Notice location particle "에서" and formal ending "-ㅂ니다".',
        PreferredLanguage.ko => '안녕하세요! 저는 매일 도서관에서 한국어를 공부합니다.\n'
            '피드백: [$sandboxPrefix$customSuffix] 동작 장소에는 "에서"를 쓰고 격식체 "-ㅂ니다"를 확인하세요.',
      };
    }

    if (lower.contains('pelan') ||
        lower.contains('slow') ||
        lower.contains('천천히')) {
      return switch (language) {
        PreferredLanguage.id => '천천히 같이 연습해요. 안-녕-하-세-요.\n'
            'Feedback: [$sandboxPrefix] Tekan tombol 0.75× Pelan untuk mendengar jeda tiap suku kata.',
        PreferredLanguage.en => '천천히 같이 연습해요. 안-녕-하-세-요.\n'
            'Feedback: [$sandboxPrefix] Tap 0.75× Slow below to hear each syllable clearly.',
        PreferredLanguage.ko => '천천히 같이 연습해요. 안-녕-하-세-요.\n'
            '피드백: [$sandboxPrefix] 아래 0.75× 버튼으로 음절별 발음을 천천히 들어 보세요.',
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
              'Feedback: [$sandboxPrefix] Tekan "Cek Ucap" dan ucapkan "$target" ke mikrofon untuk skor per suku kata.',
        PreferredLanguage.en =>
          '$target — Keep a steady vowel length on the final syllable.\n'
              'Feedback: [$sandboxPrefix] Tap "Speak Check" and read "$target" aloud for a syllable score.',
        PreferredLanguage.ko => '$target — 마지막 음절 모음을 분명하고 부드럽게 발음해 보세요.\n'
            '피드백: [$sandboxPrefix] "발음 확인" 버튼으로 직접 말하면 음절별 정확도를 확인할 수 있습니다.',
      };
    }

    if (hangulSnippet.isNotEmpty) {
      return switch (language) {
        PreferredLanguage.id =>
          '안녕하세요! "$hangulSnippet" frasa yang bagus untuk dilatih.\n'
              'Feedback: [$sandboxPrefix$customSuffix] Dengarkan Voice Over ko-KR di bawah dan coba buat kalimat dengan "$hangulSnippet + 예요/입니다".',
        PreferredLanguage.en =>
          '안녕하세요! "$hangulSnippet" is a great Korean phrase to practice.\n'
              'Feedback: [$sandboxPrefix$customSuffix] Play the ko-KR voice below and combine "$hangulSnippet" with "-예요 / -입니다".',
        PreferredLanguage.ko => '안녕하세요! "$hangulSnippet" 표현을 아주 잘 선택하셨어요.\n'
            '피드백: [$sandboxPrefix$customSuffix] 음성으로 억양을 확인하고 "-예요 / -입니다"로 문장을 만들어 보세요.',
      };
    }

    return switch (language) {
      PreferredLanguage.id => '안녕하세요! 오늘도 한국어 공부를 이어가 볼까요?\n'
          'Feedback: [$sandboxPrefix$customSuffix] Ketik kata Hangul atau pilih contoh TOPIK I untuk koreksi langsung.',
      PreferredLanguage.en => '안녕하세요! Ready to practice Korean together today?\n'
          'Feedback: [$sandboxPrefix$customSuffix] Enter a Korean phrase or pick a TOPIK I prompt for instant feedback.',
      PreferredLanguage.ko => '안녕하세요! 오늘도 함께 한국어를 연습해 볼까요?\n'
          '피드백: [$sandboxPrefix$customSuffix] 한국어 문장이나 TOPIK I 예문을 입력하면 바로 피드백을 드립니다.',
    };
  }

  bool _matchesAny(String input, List<String> patterns) {
    for (final pattern in patterns) {
      if (input.contains(pattern)) {
        return true;
      }
    }
    return false;
  }

  String _outOfScopeReply(PreferredLanguage language) {
    return switch (language) {
      PreferredLanguage.id =>
        '안녕하세요! Maaf, saya hanya dapat membantu topik seputar **bahasa Korea, persiapan TOPIK, budaya Korea, persona Tutor Ieum, dan aplikasi Ieum**.\n'
            'Feedback: Coba tanyakan kosakata Korea, tata bahasa, budaya Korea, atau latihan TOPIK ya!',
      PreferredLanguage.en =>
        '안녕하세요! I can only help with **Korean language, TOPIK preparation, Korean culture, my Tutor Ieum persona, and the Ieum app**.\n'
            'Feedback: Try asking about Korean grammar, vocabulary, culture, or TOPIK practice!',
      PreferredLanguage.ko =>
        '안녕하세요! 저는 **한국어, TOPIK 시험 대비, 한국 문화, 튜터 이음 소개, 이음 앱 안내** 범위에서만 답변할 수 있어요.\n'
            '피드백: 한국어 문법이나 어휘, 한국 문화, TOPIK 예문을 질문해 주세요!',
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
    this.sandbox = const TutorSandboxSettings(),
    this.savingSandbox = false,
    this.selectedBook,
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
  final TutorSandboxSettings sandbox;
  final bool savingSandbox;
  final SelectedTutorBook? selectedBook;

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
    TutorSandboxSettings? sandbox,
    bool? savingSandbox,
    SelectedTutorBook? selectedBook,
    bool clearBook = false,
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
      sandbox: sandbox ?? this.sandbox,
      savingSandbox: savingSandbox ?? this.savingSandbox,
      selectedBook: clearBook ? null : (selectedBook ?? this.selectedBook),
    );
  }
}

class TutorController extends Notifier<TutorState> {
  final TutorClient _fallbackClient = const SmartOfflineTutorClient();
  String _accountKey = 'local';
  int _hydrationEpoch = 0;

  @override
  TutorState build() {
    final auth = ref.watch(authProvider);
    final accountKey = ref.watch(progressAccountIdProvider);
    final isLive = !auth.isOfflineMode && auth.accessToken.isNotEmpty;
    _accountKey = accountKey;
    final epoch = ++_hydrationEpoch;
    Future<void>.microtask(() => _hydrateHistory(accountKey, epoch));
    return TutorState(
      messages: const [],
      isStreaming: false,
      isLiveMode: isLive,
    );
  }

  Future<void> _hydrateHistory(String accountKey, int epoch) async {
    final raw = await ref.read(progressStoreProvider).loadTutorMessages(
          accountKey,
        );
    if (_hydrationEpoch != epoch ||
        _accountKey != accountKey ||
        raw.isEmpty ||
        state.messages.isNotEmpty ||
        state.isStreaming) {
      return;
    }
    final restored = [
      for (final item in raw) TutorMessage.fromJson(item),
    ].where((m) => m.text.trim().isNotEmpty).toList();
    if (restored.isEmpty) {
      return;
    }
    final trimmed = restored.length > ProgressStore.maxTutorMessages
        ? restored.sublist(restored.length - ProgressStore.maxTutorMessages)
        : restored;
    state = state.copyWith(messages: trimmed);
  }

  List<TutorMessage> _trimMessages(List<TutorMessage> messages) {
    if (messages.length <= ProgressStore.maxTutorMessages) {
      return messages;
    }
    return messages.sublist(messages.length - ProgressStore.maxTutorMessages);
  }

  void _persistMessages(List<TutorMessage> messages) {
    final nonEmpty = messages.where((m) => m.text.trim().isNotEmpty).toList();
    final trimmed = _trimMessages(nonEmpty);
    unawaited(
      ref.read(progressStoreProvider).saveTutorMessages(
        _accountKey,
        [for (final msg in trimmed) msg.toJson()],
      ),
    );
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

  void selectBook(SelectedTutorBook? book) {
    state = state.copyWith(
      selectedBook: book,
      clearBook: book == null,
      clearNotice: true,
    );
  }

  void clearConversation() {
    if (state.isStreaming) {
      return;
    }
    _hydrationEpoch++;
    state = state.copyWith(
      messages: const [],
      canRetry: false,
      characterState: IeumCharacterState.idle,
      amplitude: 0,
      clearNotice: true,
    );
    unawaited(ref.read(progressStoreProvider).clearTutorMessages(_accountKey));
  }

  void appendExternalExchange({
    required String userText,
    required String assistantText,
    String? feedbackNote,
    bool isLive = false,
    List<TutorBookCitation> citations = const [],
  }) {
    final trimmedUser = userText.trim();
    final trimmedAssistant = assistantText.trim();
    if (trimmedUser.isEmpty && trimmedAssistant.isEmpty) {
      return;
    }
    final nextMessages = _trimMessages(<TutorMessage>[
      ...state.messages,
      if (trimmedUser.isNotEmpty) TutorMessage(isUser: true, text: trimmedUser),
      if (trimmedAssistant.isNotEmpty)
        TutorMessage(
          isUser: false,
          text: trimmedAssistant,
          feedbackNote: feedbackNote,
          isLive: isLive,
          citations: citations,
        ),
    ]);
    state = state.copyWith(
      messages: nextMessages,
      isLiveMode: isLive,
    );
    _persistMessages(nextMessages);
  }

  Future<void> saveSandbox(TutorSandboxSettings next) async {
    state = state.copyWith(sandbox: next, savingSandbox: true);
    final auth = ref.read(authProvider);
    final profile = ref.read(profileProvider);
    if (!auth.isOfflineMode && auth.accessToken.isNotEmpty) {
      try {
        await ref.read(ieumApiClientProvider).saveTutorSandbox(
              accessToken: auth.accessToken,
              config: next.toDto(profile.targetTopikLevel),
            );
      } catch (err) {
        final l10n = IeumL10n.of(profile.preferredLanguage);
        state = state.copyWith(
          savingSandbox: false,
          statusNotice: mapTutorErrorToFriendlyMessage(err, l10n),
        );
        return;
      }
    }
    state = state.copyWith(savingSandbox: false, clearNotice: true);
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
    final nextMessages = _trimMessages([
      ...state.messages,
      TutorMessage(
        isUser: false,
        text: reply,
        pronunciationScore: pct,
      ),
    ]);
    state = state.copyWith(
      messages: nextMessages,
      characterState:
          pct >= 70 ? IeumCharacterState.cheer : IeumCharacterState.sadSoft,
    );
    _persistMessages(nextMessages);
  }

  Future<void> sendMessage(String prompt) async {
    final trimmed = prompt.trim();
    if (trimmed.isEmpty || state.isStreaming) {
      return;
    }
    final history = _recentHistory();
    state = state.copyWith(
      messages: _trimMessages([
        ...state.messages,
        TutorMessage(isUser: true, text: trimmed),
        const TutorMessage(isUser: false, text: ''),
      ]),
      isStreaming: true,
      isListening: false,
      characterState: IeumCharacterState.think,
      lastPrompt: trimmed,
      clearNotice: true,
    );

    await _consumeStream(trimmed, history);
  }

  Future<void> retryLast() async {
    final prompt = state.lastPrompt;
    if (prompt == null || state.isStreaming) {
      return;
    }
    final nextMessages = [...state.messages];
    if (nextMessages.isEmpty || nextMessages.last.isUser) {
      nextMessages.add(const TutorMessage(isUser: false, text: ''));
    } else {
      nextMessages[nextMessages.length - 1] =
          const TutorMessage(isUser: false, text: '');
    }
    state = state.copyWith(
      messages: _trimMessages(nextMessages),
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
    final profile = ref.read(profileProvider);
    final lang = profile.preferredLanguage;
    final selectedBook = state.selectedBook;
    final useRemote = !auth.isOfflineMode && auth.accessToken.isNotEmpty;

    if (!useRemote && selectedBook != null) {
      await _consumeOfflineBookReply(prompt, lang, selectedBook, auth.userId);
      return;
    }

    var latestCitations = const <TutorBookCitation>[];
    final Stream<String> stream = useRemote
        ? ref.read(ieumApiClientProvider).streamTutor(
              accessToken: auth.accessToken,
              prompt: prompt,
              languageCode: lang.code,
              history: history,
              sandbox: state.sandbox.toDto(profile.targetTopikLevel),
              bookContext: selectedBook?.toDto(),
              onCitations: (citations, _) {
                latestCitations = citations;
              },
            )
        : _fallbackClient.streamReply(
            prompt,
            lang,
            state.sandbox,
            profile.targetTopikLevel,
          );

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
      if (latestCitations.isNotEmpty && state.messages.isNotEmpty) {
        final updated = [...state.messages];
        final tail = updated.last;
        if (!tail.isUser) {
          updated[updated.length - 1] = TutorMessage(
            isUser: false,
            text: tail.text,
            feedbackNote: tail.feedbackNote,
            pronunciationScore: tail.pronunciationScore,
            isLive: tail.isLive,
            citations: latestCitations,
          );
          state = state.copyWith(messages: updated);
        }
      }
      IeumFeedback.play(FeedbackType.tutorMsg);
      state = state.copyWith(
        isStreaming: false,
        canRetry: false,
        amplitude: 0,
        characterState: IeumCharacterState.idle,
      );
      _persistMessages(state.messages);
    } catch (err) {
      IeumFeedback.play(FeedbackType.error);
      final friendly = mapTutorErrorToFriendlyMessage(
        err,
        IeumL10n.of(lang),
        hasBookContext: selectedBook != null,
      );
      final strictRemoteError = err is ApiException &&
          (err.statusCode == 429 ||
              (selectedBook != null &&
                  (err.statusCode == 403 || err.statusCode == 404)));
      if (strictRemoteError && buffer.isEmpty) {
        final updated = [...state.messages];
        if (updated.isNotEmpty &&
            !updated.last.isUser &&
            updated.last.text.isEmpty) {
          updated.removeLast();
        }
        state = state.copyWith(
          messages: updated,
          isStreaming: false,
          canRetry: err.statusCode == 429,
          amplitude: 0,
          characterState: IeumCharacterState.sadSoft,
          statusNotice: friendly,
        );
        _persistMessages(updated);
        return;
      }
      if (buffer.isEmpty) {
        if (selectedBook != null) {
          await _consumeOfflineBookReply(
            prompt,
            lang,
            selectedBook,
            auth.userId,
            notice: friendly,
            canRetry: true,
          );
          return;
        }
        final fallbackBuf = StringBuffer();
        await for (final tok in _fallbackClient.streamReply(
          prompt,
          lang,
          state.sandbox,
          profile.targetTopikLevel,
        )) {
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
        final trimmed = _trimMessages(updated);
        state = state.copyWith(
          messages: trimmed,
          isStreaming: false,
          isLiveMode: false,
          canRetry: true,
          amplitude: 0,
          characterState: IeumCharacterState.sadSoft,
          statusNotice: friendly,
        );
        _persistMessages(trimmed);
      } else {
        state = state.copyWith(
          isStreaming: false,
          canRetry: true,
          amplitude: 0,
          characterState: IeumCharacterState.sadSoft,
          statusNotice: friendly,
        );
        _persistMessages(state.messages);
      }
    }
  }

  Future<void> _consumeOfflineBookReply(
    String prompt,
    PreferredLanguage lang,
    SelectedTutorBook selectedBook,
    String currentUserId, {
    String? notice,
    bool canRetry = false,
  }) async {
    final l10n = IeumL10n.of(lang);
    final bookStub = ContentBook(
      id: selectedBook.slug,
      slug: selectedBook.slug,
      title: selectedBook.title,
      kind: 'teks',
      level: 'mixed',
      visibility: selectedBook.visibility,
      ownerId: selectedBook.ownerId,
      version: 1,
      itemCount: 0,
      payloadBytes: 0,
      updatedAt: DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    );
    final allowed = filterAccessibleBooksForUser([bookStub], currentUserId);
    if (allowed.isEmpty) {
      final updated = [...state.messages];
      if (updated.isNotEmpty &&
          !updated.last.isUser &&
          updated.last.text.isEmpty) {
        updated.removeLast();
      }
      state = state.copyWith(
        messages: updated,
        isStreaming: false,
        canRetry: false,
        amplitude: 0,
        characterState: IeumCharacterState.sadSoft,
        statusNotice: l10n.tutorBookAccessDenied,
      );
      _persistMessages(updated);
      return;
    }
    final items = await ref
        .read(contentControllerProvider.notifier)
        .loadOfflineItems(selectedBook.slug);
    final res = selectOfflineBookReply(
      book: bookStub,
      items: items,
      prompt: prompt,
      language: lang,
      chapter: selectedBook.chapter,
    );
    final parsed = _splitFeedback(res.reply);
    final updated = [...state.messages];
    updated[updated.length - 1] = TutorMessage(
      isUser: false,
      text: parsed.main,
      feedbackNote: parsed.feedback,
      isLive: false,
      citations: res.citations,
    );
    final trimmed = _trimMessages(updated);
    state = state.copyWith(
      messages: trimmed,
      isStreaming: false,
      isLiveMode: false,
      canRetry: canRetry,
      amplitude: 0,
      characterState: IeumCharacterState.idle,
      statusNotice: notice,
      clearNotice: notice == null,
    );
    _persistMessages(trimmed);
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
      feedback: fb.isEmpty ? null : fb,
    );
  }
}

final tutorProvider =
    NotifierProvider<TutorController, TutorState>(TutorController.new);
