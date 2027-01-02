import 'dart:ui' show Locale;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/domain/exp_policy.dart';
import 'package:ieum_app/features/practice/flashcard_screen.dart';
import 'package:ieum_app/state/session_controller.dart';
import 'package:ieum_app/state/srs_controller.dart';
import 'package:ieum_app/theme/ieum_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  tearDown(() {
    TestWidgetsFlutterBinding.instance.platformDispatcher
        .clearLocaleTestValue();
  });

  setUp(() {
    TestWidgetsFlutterBinding.instance.platformDispatcher.localeTestValue =
        const Locale('id', 'ID');
    SharedPreferences.setMockInitialValues({});
  });

  group('ExpPolicy', () {
    test(
        'defines single source of truth for EXP awards and hides practice popup EXP',
        () {
      expect(ExpPolicy.expFor(ExpAwardEvent.srsReviewGood), 10);
      expect(ExpPolicy.expFor(ExpAwardEvent.quizCorrect), 0);
      expect(ExpPolicy.expFor(ExpAwardEvent.grammarDrillCorrect), 5);
      expect(ExpPolicy.expFor(ExpAwardEvent.hangulStrokeComplete), 5);
      expect(ExpPolicy.expFor(ExpAwardEvent.dailyQuestClaim), 25);
      expect(
        ExpPolicy.showExpInPracticePopup(ExpAwardEvent.quizCorrect),
        isFalse,
      );
      expect(
        ExpPolicy.showExpInPracticePopup(ExpAwardEvent.srsReviewGood),
        isFalse,
      );
    });
  });

  group('LessonPracticeScreen quiz EXP fix', () {
    testWidgets(
      'hides +10 EXP in quiz popup and awards EXP exactly once after continuing',
      (tester) async {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        final firstCard = container.read(srsProvider).cards.first;
        final correctMeaning = firstCard.meaningId;

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: TickerMode(
              enabled: false,
              child: MaterialApp(
                theme: IeumTheme.light(),
                home: const LessonPracticeScreen(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(container.read(profileProvider).stats.exp, 0);

        await tester.tap(find.text('Latihan'));
        await tester.pumpAndSettle();

        await tester.scrollUntilVisible(
          find.text(correctMeaning),
          150,
          scrollable: find.byType(Scrollable).last,
        );
        await tester.tap(find.text(correctMeaning));
        await tester.pumpAndSettle();

        expect(find.text('Jawaban Benar'), findsOneWidget);
        expect(find.textContaining('EXP'), findsNothing);
        expect(container.read(profileProvider).stats.exp, 0);

        await tester.tap(find.text('Lanjut'));
        await tester.pumpAndSettle();

        expect(container.read(profileProvider).stats.exp, 10);
      },
    );
  });
}
