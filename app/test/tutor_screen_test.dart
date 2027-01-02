import 'dart:async';
import 'dart:io';
import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/core/feedback/voice_service.dart';
import 'package:ieum_app/core/network/ieum_api_client.dart';
import 'package:ieum_app/core/widgets/ieum_formatted_text.dart';
import 'package:ieum_app/features/auth/auth_controller.dart';
import 'package:ieum_app/features/tutor/tutor_screen.dart';
import 'package:ieum_app/features/tutor/voice/signal_orb.dart';
import 'package:ieum_app/main.dart';
import 'package:ieum_app/state/progress_store.dart';
import 'package:ieum_app/state/tutor_controller.dart';
import 'package:ieum_app/theme/ieum_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _SpyTutorVoiceOver implements VoiceOverService {
  final List<String> spoken = [];
  int stopCount = 0;

  @override
  Future<void> speakKorean(String text, {double rate = 1.0}) async {
    spoken.add(text);
  }

  @override
  Future<void> stop() async {
    stopCount++;
  }
}

class _OnlineAuthController extends AuthController {
  @override
  AuthSessionState build() => const AuthSessionState(
        isSignedIn: true,
        isOfflineMode: false,
        userId: 'user-tutor-test',
        email: 'tutor@ieum.test',
        accessToken: 'token-tutor',
        refreshToken: 'refresh-tutor',
        isLoading: false,
      );
}

class _FailingTutorApiClient extends HttpIeumApiClient {
  _FailingTutorApiClient() : super(baseUrl: 'https://api.example.test');

  @override
  Stream<String> streamTutor({
    required String accessToken,
    required String prompt,
    required String languageCode,
    List<Map<String, String>> history = const [],
    TutorSandboxDto? sandbox,
    String? mode,
  }) async* {
    throw const SocketException('Failed host lookup: internal.host:8443');
  }
}

class _ControlledTutorApiClient extends HttpIeumApiClient {
  _ControlledTutorApiClient(this._streamFactory)
      : super(baseUrl: 'https://api.example.test');

  final Stream<String> Function() _streamFactory;

  @override
  Stream<String> streamTutor({
    required String accessToken,
    required String prompt,
    required String languageCode,
    List<Map<String, String>> history = const [],
    TutorSandboxDto? sandbox,
    String? mode,
  }) {
    return _streamFactory();
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
      'streams AI tutor reply, avoids looping voice-over, and stops audio on exit',
      (WidgetTester tester) async {
    final spyVoice = _SpyTutorVoiceOver();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [voiceOverProvider.overrideWithValue(spyVoice)],
        child: const IeumApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.ensureVisible(find.text('Lanjut Mode Offline'));
    await tester.tap(find.text('Lanjut Mode Offline'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    await tester.tap(find.text('Tutor'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Tutor 이음'), findsOneWidget);
    expect(find.bySemanticsLabel('Pengaturan tutor'), findsOneWidget);
    expect(find.text('Latihan percakapan'), findsOneWidget);
    expect(find.text('Contoh kalimat TOPIK I'), findsOneWidget);
    expect(find.text('Ulangi pelan'), findsNothing);

    await tester.enterText(find.byType(TextField), 'Apa arti 이음?');
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Kirim'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('안녕하세요!'), findsOneWidget);
    expect(find.bySemanticsLabel('Putar suara'), findsOneWidget);
    final spokenAfterFirst = spyVoice.spoken.length;
    expect(spokenAfterFirst, 1);

    await tester.tap(find.bySemanticsLabel('Kirim'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(spyVoice.spoken.length, spokenAfterFirst);

    await tester.enterText(find.byType(TextField), 'siapa anda?');
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Kirim'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('Tutor Ieum'), findsOneWidget);
    expect(find.textContaining('Agnes-3.0'), findsNothing);
    expect(find.textContaining('Sapiens'), findsNothing);

    await tester.enterText(find.byType(TextField), 'buatkan kode python');
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Kirim'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('hanya dapat membantu'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'budaya hanbok Korea');
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Kirim'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('jondaetmal'), findsOneWidget);

    await tester.enterText(
      find.byType(TextField),
      'siapa pembuat aplikasi ieum ini?',
    );
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Kirim'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('Ryusaaa'), findsOneWidget);
    expect(find.textContaining('solo developer'), findsOneWidget);
    expect(find.textContaining('open source'), findsOneWidget);

    final stopsBeforeExit = spyVoice.stopCount;
    await tester.tap(find.text('Beranda'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(spyVoice.stopCount, greaterThan(stopsBeforeExit));
  });

  testWidgets('Header mode button switches between Chat and Ngobrol cleanly',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: IeumTheme.light(),
          home: const TutorChatScreen(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Ngobrol'), findsOneWidget);
    await tester.tap(find.text('Ngobrol'));
    await tester.pump(const Duration(milliseconds: 150));

    expect(find.byType(SignalOrb), findsOneWidget);
    expect(find.text('Chat'), findsOneWidget);

    await tester.tap(find.text('Chat'));
    await tester.pump(const Duration(milliseconds: 150));

    expect(find.byType(SignalOrb), findsNothing);
    expect(find.text('Ngobrol'), findsOneWidget);
  });

  testWidgets('Send button is disabled when empty and enabled when non-empty',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: IeumTheme.light(),
          home: const TutorChatScreen(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    final emptySend = tester.getSemantics(find.bySemanticsLabel('Kirim'));
    expect(emptySend.flagsCollection.isEnabled, Tristate.isFalse);

    await tester.enterText(find.byType(TextField), '안녕하세요');
    await tester.pump();

    final activeSend = tester.getSemantics(find.bySemanticsLabel('Kirim'));
    expect(activeSend.flagsCollection.isEnabled, Tristate.isTrue);
  });

  testWidgets('Online stream failure shows friendly error and Coba lagi button',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authProvider.overrideWith(_OnlineAuthController.new),
          ieumApiClientProvider.overrideWithValue(_FailingTutorApiClient()),
        ],
        child: MaterialApp(
          theme: IeumTheme.light(),
          home: const TutorChatScreen(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    await tester.enterText(find.byType(TextField), '안녕하세요');
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Kirim'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));

    expect(find.text('Coba lagi'), findsOneWidget);
    expect(find.textContaining('SocketException'), findsNothing);
    expect(find.textContaining('internal.host'), findsNothing);
  });

  testWidgets(
      'Does not auto-scroll when user scrolled up and shows Ke bawah button',
      (WidgetTester tester) async {
    final seed = ProviderContainer();
    final store = seed.read(progressStoreProvider);
    await store.saveTutorMessages('local', [
      for (var i = 0; i < 24; i++)
        TutorMessage(
          isUser: i.isEven,
          text: i.isEven
              ? 'Pesan latihan pengguna nomor $i untuk menguji scroll panjang'
              : '안녕하세요! Pesan balasan tutor nomor $i dengan penjelasan panjang agar daftar bisa digulir ke atas.',
        ).toJson(),
    ]);
    seed.dispose();

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: IeumTheme.light(),
          home: const TutorChatScreen(),
        ),
      ),
    );
    await tester.pump(Duration.zero);
    await tester.pump(const Duration(milliseconds: 300));

    final scrollable = find.byType(Scrollable).first;
    final state = tester.state<ScrollableState>(scrollable);
    state.position.jumpTo(state.position.maxScrollExtent);
    await tester.pump();

    state.position.jumpTo(0);
    await tester.pump();

    expect(find.text('Ke bawah'), findsOneWidget);
    final beforeOffset = state.position.pixels;

    await tester.enterText(find.byType(TextField), 'halo tutor');
    await tester.pump();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(TutorChatScreen)),
    );
    unawaited(container.read(tutorProvider.notifier).sendMessage('halo tutor'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(seconds: 2));

    expect(state.position.pixels, lessThan(state.position.maxScrollExtent));
    expect(beforeOffset, 0);
  });

  test(
      'TutorController persists up to 50 messages per account and restores them',
      () async {
    final c1 = ProviderContainer();
    final ctrl1 = c1.read(tutorProvider.notifier);
    for (var i = 0; i < 30; i++) {
      ctrl1.appendExternalExchange(
        userText: 'User $i',
        assistantText: 'Tutor $i',
      );
    }
    await Future<void>.delayed(const Duration(milliseconds: 40));
    expect(
        c1.read(tutorProvider).messages.length, ProgressStore.maxTutorMessages);
    c1.dispose();

    final c2 = ProviderContainer();
    addTearDown(c2.dispose);
    c2.read(tutorProvider);
    await Future<void>.delayed(const Duration(milliseconds: 40));
    final restored = c2.read(tutorProvider).messages;
    expect(restored.length, ProgressStore.maxTutorMessages);
    expect(restored.last.text, 'Tutor 29');

    c2.read(tutorProvider.notifier).clearConversation();
    await Future<void>.delayed(const Duration(milliseconds: 40));
    expect(c2.read(tutorProvider).messages, isEmpty);
  });

  testWidgets('New chat clears history only after confirmation dialog',
      (WidgetTester tester) async {
    final seed = ProviderContainer();
    await seed.read(progressStoreProvider).saveTutorMessages('local', [
      const TutorMessage(isUser: true, text: '안녕하세요').toJson(),
      const TutorMessage(isUser: false, text: '네, 반가워요!').toJson(),
    ]);
    seed.dispose();

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: IeumTheme.light(),
          home: const TutorChatScreen(),
        ),
      ),
    );
    await tester.pump(Duration.zero);
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.textContaining('네, 반가워요!'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Pengaturan tutor'));
    await tester.pump(const Duration(milliseconds: 400));

    await tester.scrollUntilVisible(
      find.text('Mulai Chat Baru'),
      150,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Mulai Chat Baru'));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Mulai chat baru?'), findsOneWidget);
    await tester.tap(find.text('Hapus & Mulai Baru'));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.textContaining('네, 반가워요!'), findsNothing);
    expect(find.text('오늘 뭐 했어요?'), findsOneWidget);
  });

  testWidgets(
      'TutorChatScreen renders cleanly at 360px width and 1.5x text scale',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MediaQuery(
          data: const MediaQueryData(
            size: Size(360, 640),
            textScaler: TextScaler.linear(1.5),
          ),
          child: MaterialApp(
            theme: IeumTheme.light(),
            home: const TutorChatScreen(),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Ngobrol'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'IeumFormattedText strips literal ** and renders headings and bullets',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: IeumFormattedText(
            text: '# Ringkasan\n- Poin **penting** untuk `이음`',
          ),
        ),
      ),
    );
    await tester.pump();
    final rich = tester.widget<Text>(find.byType(Text));
    final plain = rich.textSpan?.toPlainText() ?? '';
    expect(plain, contains('Ringkasan'));
    expect(plain, contains('• Poin penting untuk 이음'));
    expect(plain, isNot(contains('**')));
    expect(plain, isNot(contains('`')));
  });

  testWidgets(
      'User can drag up slightly while streaming without being snapped back to bottom',
      (WidgetTester tester) async {
    final controller = StreamController<String>();
    addTearDown(() async {
      if (!controller.isClosed) {
        await controller.close();
      }
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authProvider.overrideWith(_OnlineAuthController.new),
          ieumApiClientProvider.overrideWithValue(
            _ControlledTutorApiClient(() => controller.stream),
          ),
        ],
        child: MaterialApp(
          theme: IeumTheme.light(),
          home: const TutorChatScreen(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    final container = ProviderScope.containerOf(
      tester.element(find.byType(TutorChatScreen)),
    );
    final notifier = container.read(tutorProvider.notifier);
    for (var i = 0; i < 12; i++) {
      notifier.appendExternalExchange(
        userText: 'Pertanyaan latihan nomor $i untuk scroll panjang',
        assistantText:
            '안녕하세요! Penjelasan tutor nomor $i yang cukup panjang agar daftar chat bisa digulir ke atas.',
        isLive: true,
      );
    }
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    await tester.enterText(find.byType(TextField), 'Jelaskan partikel 은/는');
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Kirim'));
    await tester.pump();

    controller.add('안녕하세요!\nPenjelasan awal partikel 은/는 ');
    await tester.pump(const Duration(milliseconds: 50));

    final scrollable = find.byType(Scrollable).first;
    final state = tester.state<ScrollableState>(scrollable);
    expect(state.position.pixels, closeTo(state.position.maxScrollExtent, 1.0));

    await tester.drag(find.byType(ListView), const Offset(0, 50));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    final offsetAfterDrag = state.position.pixels;
    expect(offsetAfterDrag, lessThan(state.position.maxScrollExtent));

    for (var chunk = 0; chunk < 4; chunk++) {
      controller.add(
        '\nContoh kalimat tambahan $chunk: 저는 학생입니다. 이 책은 재미있어요.',
      );
      await tester.pump(const Duration(milliseconds: 50));
    }

    expect(state.position.pixels, lessThanOrEqualTo(offsetAfterDrag + 1.0));
    expect(state.position.pixels, lessThan(state.position.maxScrollExtent));
    expect(find.text('Ke bawah'), findsOneWidget);

    await controller.close();
    await tester.pump(const Duration(milliseconds: 200));

    await tester.tap(find.text('Ke bawah'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();

    expect(state.position.pixels, closeTo(state.position.maxScrollExtent, 1.0));
    expect(find.text('Ke bawah'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'Chat keeps bottom visible when keyboard opens and preserves scrolled-up offset',
      (WidgetTester tester) async {
    final insetNotifier = ValueNotifier<double>(0);
    addTearDown(insetNotifier.dispose);

    await tester.pumpWidget(
      ProviderScope(
        child: ValueListenableBuilder<double>(
          valueListenable: insetNotifier,
          builder: (_, inset, child) => MediaQuery(
            data: MediaQueryData(
              size: const Size(390, 844),
              viewInsets: EdgeInsets.only(bottom: inset),
            ),
            child: child!,
          ),
          child: MaterialApp(
            useInheritedMediaQuery: true,
            theme: IeumTheme.light(),
            home: const TutorChatScreen(),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    final container = ProviderScope.containerOf(
      tester.element(find.byType(TutorChatScreen)),
    );
    final notifier = container.read(tutorProvider.notifier);
    for (var i = 0; i < 12; i++) {
      notifier.appendExternalExchange(
        userText: 'Pesan pengguna $i untuk uji keyboard dan scroll',
        assistantText:
            '안녕하세요! Balasan tutor nomor $i yang cukup panjang untuk menguji perilaku keyboard.',
      );
    }
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    final scrollable = find.byType(Scrollable).first;
    final state = tester.state<ScrollableState>(scrollable);
    expect(state.position.pixels, closeTo(state.position.maxScrollExtent, 1.0));
    expect(find.text('Ke bawah'), findsNothing);

    insetNotifier.value = 300;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(state.position.pixels, closeTo(state.position.maxScrollExtent, 1.0));
    expect(find.text('Ke bawah'), findsNothing);
    expect(tester.takeException(), isNull);

    await tester.drag(find.byType(ListView), const Offset(0, 220));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(state.position.pixels, lessThan(state.position.maxScrollExtent));
    expect(find.text('Ke bawah'), findsOneWidget);

    insetNotifier.value = 0;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    insetNotifier.value = 280;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(state.position.pixels, lessThan(state.position.maxScrollExtent));
    expect(tester.takeException(), isNull);
  });
}
