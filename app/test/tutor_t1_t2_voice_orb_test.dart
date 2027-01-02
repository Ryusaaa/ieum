import 'dart:ui' show Locale;
import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ieum_app/core/feedback/voice_service.dart';
import 'package:ieum_app/core/network/auth_refresh_interceptor.dart';
import 'package:ieum_app/core/network/ieum_api_client.dart';
import 'package:ieum_app/features/auth/auth_controller.dart';
import 'package:ieum_app/features/tutor/tutor_screen.dart';
import 'package:ieum_app/features/tutor/voice/audio_level_source.dart';
import 'package:ieum_app/features/tutor/voice/clause_speaker.dart';
import 'package:ieum_app/features/tutor/voice/signal_orb.dart';
import 'package:ieum_app/features/tutor/voice/signal_orb_painter.dart';
import 'package:ieum_app/features/tutor/voice/tutor_turns_client.dart';
import 'package:ieum_app/features/tutor/voice/voice_session_controller.dart';
import 'package:ieum_app/state/tutor_controller.dart';
import 'package:ieum_app/theme/ieum_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAuthController extends AuthController {
  @override
  AuthSessionState build() => const AuthSessionState(
        isSignedIn: true,
        isOfflineMode: false,
        email: 'user@ieum.id',
        accessToken: 'token-1',
        refreshToken: 'refresh-1',
        isLoading: false,
      );
}

class _FakeVoiceOver implements VoiceOverService {
  final List<String> spoken = [];
  int stopCalls = 0;
  Completer<void>? gate;

  @override
  Future<void> speakKorean(String text, {double rate = 1.0}) async {
    spoken.add(text);
    final currentGate = gate;
    if (currentGate != null && !currentGate.isCompleted) {
      await currentGate.future;
    }
  }

  @override
  Future<void> stop() async {
    stopCalls++;
    final currentGate = gate;
    if (currentGate != null && !currentGate.isCompleted) {
      currentGate.complete();
    }
  }
}

class _FakeSpeechCapture implements SpeechCaptureService {
  @override
  Future<bool> startListening({
    required void Function(String recognized) onResult,
    required void Function(double level) onSoundLevel,
  }) async {
    onSoundLevel(0.6);
    onResult('안녕하세요');
    return true;
  }

  @override
  Future<void> stopListening() async {}
}

class _StubTutorTurnsClient implements TutorTurnsClient {
  @override
  Future<TutorQuotaStatus> fetchQuota({required String accessToken}) async {
    return const TutorQuotaStatus(
      chatRemainingToday: 199,
      chatLimitToday: 200,
      cascadeMinutesRemaining: 29,
      cascadeMinutesLimit: 30,
      premiumMinutesRemaining: 5,
      premiumMinutesLimit: 5,
      premiumEnabled: true,
      fallbackOnly: false,
    );
  }

  @override
  Stream<TutorTurnEvent> streamTurn({
    required String accessToken,
    required String prompt,
    required String languageCode,
    List<Map<String, String>> history = const [],
    TutorSandboxDto? sandbox,
    String mode = 'cascade',
  }) async* {
    yield const TutorTurnEvent(
      type: TutorTurnEventType.token,
      token: '안녕하세요! 잘 지내요.',
    );
    yield const TutorTurnEvent(
      type: TutorTurnEventType.clause,
      seq: 1,
      text: '안녕하세요!',
      lang: 'ko',
    );
    yield const TutorTurnEvent(
      type: TutorTurnEventType.clause,
      seq: 2,
      text: '잘 지내요.',
      lang: 'ko',
    );
    yield const TutorTurnEvent(
      type: TutorTurnEventType.correction,
      correction: TutorCorrectionCard(
        original: '안녕',
        corrected: '안녕하세요!',
        explanationId: 'Gunakan bentuk sopan.',
        pattern: '-아요/어요',
        topikLevel: 1,
        exampleKo: '안녕하세요!',
        exampleId: 'Gunakan bentuk sopan.',
      ),
    );
    yield const TutorTurnEvent(type: TutorTurnEventType.done);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    TestWidgetsFlutterBinding.instance.platformDispatcher
        .clearLocaleTestValue();
  });

  setUp(() {
    TestWidgetsFlutterBinding.instance.platformDispatcher.localeTestValue =
        const Locale('id', 'ID');
    SharedPreferences.setMockInitialValues({});
  });

  test('AudioLevelSource clamps 0..1 and smooths attack/decay', () {
    final source = AudioLevelSource();
    addTearDown(source.dispose);

    source.pushRawLevel(2.5);
    expect(source.level.value, closeTo(0.55, 0.001));
    expect(source.level.value, inInclusiveRange(0.0, 1.0));

    final afterAttack = source.level.value;
    source.pushRawLevel(0.0);
    expect(source.level.value, greaterThan(0.4));
    expect(source.level.value, lessThan(afterAttack));
  });

  test('ClauseSpeaker plays sequentially and clears queue on interrupt',
      () async {
    final voice = _FakeVoiceOver()..gate = Completer<void>();
    final levels = AudioLevelSource();
    final speaker = ClauseSpeaker(voiceOver: voice, levelSource: levels);

    speaker.enqueue(const VoiceClause(seq: 1, text: '안녕하세요!', lang: 'ko'));
    speaker.enqueue(const VoiceClause(seq: 2, text: '반갑습니다.', lang: 'ko'));
    await Future<void>.delayed(const Duration(milliseconds: 10));

    expect(voice.spoken, ['안녕하세요!']);
    expect(speaker.pendingCount, 1);

    await speaker.interrupt();
    expect(speaker.pendingCount, 0);
    expect(voice.stopCalls, 1);
    expect(voice.spoken.length, 1);
    levels.dispose();
  });

  test('HttpTutorTurnsClient parses typed SSE events and retries 401',
      () async {
    var attempts = 0;
    final mockHttp = MockClient.streaming((request, bodyStream) async {
      attempts++;
      if (attempts == 1) {
        return http.StreamedResponse(
          Stream.value(utf8.encode('{"error":"expired"}')),
          401,
        );
      }
      expect(request.headers['Authorization'], 'Bearer fresh-token');
      const sse = 'event: token\ndata: {"token":"안녕하세요!"}\n\n'
          'event: clause\ndata: {"seq":1,"text":"안녕하세요!","lang":"ko"}\n\n'
          'event: correction\ndata: {"original":"안녕","corrected":"안녕하세요!","explanation_id":"Sopan","pattern":"-요","topik_level":1,"example_ko":"안녕하세요!","example_id":"Sopan"}\n\n'
          'event: usage\ndata: {"quota":{"chat_remaining_today":198,"chat_limit_today":200,"cascade_minutes_remaining":29,"cascade_minutes_limit":30,"premium_minutes_remaining":5,"premium_minutes_limit":5,"premium_enabled":true,"fallback_only":false}}\n\n'
          'event: done\ndata: {"ok":true}\n\n';
      return http.StreamedResponse(Stream.value(utf8.encode(sse)), 200);
    });

    var current = 'old-token';
    final refresher = SingleFlightTokenRefresher(
      readCurrentAccessToken: () => current,
      performRefresh: () async {
        current = 'fresh-token';
        return const TokenRefreshOutcome(
          status: TokenRefreshStatus.refreshed,
          accessToken: 'fresh-token',
        );
      },
    );

    final client = HttpTutorTurnsClient(
      baseUrl: 'https://api.example.test',
      httpClient: mockHttp,
      tokenRefresher: refresher,
    );

    final events = await client
        .streamTurn(
          accessToken: 'old-token',
          prompt: '안녕',
          languageCode: 'id',
        )
        .toList();

    expect(attempts, 2);
    expect(
      events.map((e) => e.type).toList(),
      [
        TutorTurnEventType.token,
        TutorTurnEventType.clause,
        TutorTurnEventType.correction,
        TutorTurnEventType.usage,
        TutorTurnEventType.done,
      ],
    );
    expect(events[1].text, '안녕하세요!');
    expect(events[2].correction?.explanationId, 'Sopan');
  });

  testWidgets('SignalOrb uses RepaintBoundary, Semantics, and Reduce Motion',
      (tester) async {
    final level = ValueNotifier<double>(0.4);
    addTearDown(level.dispose);

    await tester.pumpWidget(
      MaterialApp(
        theme: IeumTheme.light(),
        home: TickerMode(
          enabled: false,
          child: Scaffold(
            body: SignalOrb(
              orbState: OrbState.listening,
              level: level,
              stateLabel: 'Mendengarkan',
              hintLabel: 'Ketuk orb saat selesai bicara',
              onTap: () {},
            ),
          ),
        ),
      ),
    );

    expect(find.byType(RepaintBoundary), findsWidgets);
    expect(find.text('Mendengarkan'), findsOneWidget);
    expect(find.bySemanticsLabel('Mendengarkan. Ketuk orb saat selesai bicara'),
        findsOneWidget);
  });

  test('VoiceSessionController runs cascade turn and shares history', () async {
    final voice = _FakeVoiceOver();
    final container = ProviderContainer(
      overrides: [
        authProvider.overrideWith(_FakeAuthController.new),
        voiceOverProvider.overrideWithValue(voice),
        speechCaptureProvider.overrideWithValue(_FakeSpeechCapture()),
        tutorTurnsClientProvider.overrideWithValue(_StubTutorTurnsClient()),
      ],
    );
    addTearDown(container.dispose);

    await container
        .read(voiceSessionControllerProvider.notifier)
        .submitTextTurn('안녕');
    await Future<void>.delayed(const Duration(milliseconds: 20));

    final tutorMessages = container.read(tutorProvider).messages;
    expect(tutorMessages.length, 2);
    expect(tutorMessages.first.text, '안녕');
    expect(tutorMessages.last.text, '안녕하세요! 잘 지내요.');
    expect(voice.spoken, ['안녕하세요!', '잘 지내요.']);
    expect(
      container
          .read(voiceSessionControllerProvider)
          .lastCorrection
          ?.explanationId,
      'Gunakan bentuk sopan.',
    );
  });

  testWidgets('TutorChatScreen toggles between Chat and Ngobrol mode',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authProvider.overrideWith(_FakeAuthController.new),
          voiceOverProvider.overrideWithValue(_FakeVoiceOver()),
          speechCaptureProvider.overrideWithValue(_FakeSpeechCapture()),
          tutorTurnsClientProvider.overrideWithValue(_StubTutorTurnsClient()),
        ],
        child: MaterialApp(
          theme: IeumTheme.light(),
          home: const TutorChatScreen(),
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(find.text('Ngobrol'));
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byType(SignalOrb), findsOneWidget);
    expect(find.text('Siap'), findsOneWidget);
  });
}
