import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/theme/ieum_theme.dart';
import 'package:ieum_app/domain/topik_scoring_engine.dart';
import 'package:ieum_app/features/practice/topik_screen.dart';
import 'package:ieum_app/state/topik_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('TopikSessionController R2 timer and persistence', () {
    test(
        'deadline timer tracks clock jump and supports pause/resume in practice',
        () async {
      var now = DateTime(2026, 12, 18, 10, 0, 0);
      final container = ProviderContainer(
        overrides: [
          topikClockProvider.overrideWithValue(() => now),
        ],
      );
      addTearDown(container.dispose);

      final ctrl = container.read(topikSessionProvider.notifier);
      const config = TopikSessionConfig(
        scheme: TopikExamScheme.pbt,
        tier: TopikExamTier.topik1,
        mode: TopikPracticeMode.practice,
        selectedSection: null,
        bookSlug: TopikSessionConfig.builtInBookSlug,
        questionCount: 5,
        instantFeedback: true,
        timerEnabled: true,
      );

      await ctrl.startConfiguredSession(config);
      expect(container.read(topikSessionProvider).remainingSeconds, 300);

      now = now.add(const Duration(seconds: 75));
      ctrl.tickSecond();
      expect(container.read(topikSessionProvider).remainingSeconds, 225);

      ctrl.togglePause();
      expect(container.read(topikSessionProvider).isPaused, isTrue);

      now = now.add(const Duration(seconds: 120));
      ctrl.tickSecond();
      expect(container.read(topikSessionProvider).remainingSeconds, 225);

      ctrl.togglePause();
      expect(container.read(topikSessionProvider).isPaused, isFalse);

      now = now.add(const Duration(seconds: 25));
      ctrl.tickSecond();
      expect(container.read(topikSessionProvider).remainingSeconds, 200);
    });

    test('saves and recovers session answers and position after exit',
        () async {
      var now = DateTime(2026, 12, 18, 12, 0, 0);
      final container = ProviderContainer(
        overrides: [
          topikClockProvider.overrideWithValue(() => now),
        ],
      );
      addTearDown(container.dispose);

      final ctrl = container.read(topikSessionProvider.notifier);
      const config = TopikSessionConfig(
        scheme: TopikExamScheme.pbt,
        tier: TopikExamTier.topik1,
        mode: TopikPracticeMode.practice,
        selectedSection: null,
        bookSlug: TopikSessionConfig.builtInBookSlug,
        questionCount: 5,
        instantFeedback: true,
        timerEnabled: true,
      );

      await ctrl.startConfiguredSession(config);
      final firstId = container.read(topikSessionProvider).questions.first.id;
      ctrl.selectAnswer(firstId, 1);
      ctrl.goToQuestion(2);
      await ctrl.saveAndExitSession();

      expect(container.read(topikSessionProvider).examStarted, isFalse);
      expect(container.read(topikSessionProvider).hasSavedSession, isTrue);

      final recovered = await ctrl.resumeSavedSession();
      expect(recovered, isTrue);
      final state = container.read(topikSessionProvider);
      expect(state.examStarted, isTrue);
      expect(state.currentIndex, 2);
      expect(state.answers[firstId], 1);
    });
  });

  group('TopikPracticeScreen R2 inline setup & fullscreen UI', () {
    testWidgets(
      'opens inline setup sheet cleanly at 1.6x text scale on small screen',
      (tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              theme: IeumTheme.light(),
              home: MediaQuery(
                data: const MediaQueryData(
                  size: Size(360, 640),
                  textScaler: TextScaler.linear(1.6),
                ),
                child: const TopikPracticeScreen(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.scrollUntilVisible(
          find.text('Atur sendiri: bagian, sumber buku, jumlah'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(
          find.text('Atur sendiri: bagian, sumber buku, jumlah'),
        );
        await tester.pumpAndSettle();

        expect(find.text('Atur Sesi TOPIK'), findsOneWidget);
        expect(find.text('Latihan'), findsOneWidget);
        expect(find.text('Simulasi'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'enters immersiveSticky on session start and restores edgeToEdge on exit',
      (tester) async {
        final recordedModes = <SystemUiMode>[];
        Future<void> fakeSetter(SystemUiMode mode) async {
          recordedModes.add(mode);
        }

        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              theme: IeumTheme.light(),
              home: TopikPracticeScreen(setSystemUiMode: fakeSetter),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.scrollUntilVisible(
          find.text('Atur sendiri: bagian, sumber buku, jumlah'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(
          find.text('Atur sendiri: bagian, sumber buku, jumlah'),
        );
        await tester.pumpAndSettle();

        await tester.scrollUntilVisible(
          find.text('Mulai').last,
          200,
          scrollable: find.byType(Scrollable).last,
        );
        await tester.tap(find.text('Mulai').last);
        await tester.pumpAndSettle();

        expect(recordedModes, contains(SystemUiMode.immersiveSticky));
        expect(find.byTooltip('Keluar sesi'), findsOneWidget);
        expect(find.byTooltip('Navigator soal'), findsOneWidget);

        await tester.tap(find.byTooltip('Keluar sesi'));
        await tester.pumpAndSettle();

        expect(find.text('Keluar dari Sesi?'), findsOneWidget);
        await tester.tap(find.text('Simpan & keluar'));
        await tester.pumpAndSettle();

        expect(recordedModes.last, SystemUiMode.edgeToEdge);
        expect(find.text('Lanjutkan Sesi Tersimpan'), findsOneWidget);
      },
    );
  });
}
