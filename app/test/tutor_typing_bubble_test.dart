import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/core/l10n/ieum_l10n.dart';
import 'package:ieum_app/features/tutor/widgets/tutor_message.dart';
import 'package:ieum_app/features/tutor/widgets/tutor_typing_bubble.dart';
import 'package:ieum_app/models/profile_models.dart';
import 'package:ieum_app/state/tutor_controller.dart';
import 'package:ieum_app/theme/ieum_theme.dart';

void main() {
  final l10n = IeumL10n.of(PreferredLanguage.id);

  testWidgets(
      'TutorTypingBubble appears only while waiting, shows slow label after 6s, and disappears on first token',
      (WidgetTester tester) async {
    Widget buildBubble(TutorMessage msg, {required bool isStreamingTail}) {
      return MaterialApp(
        theme: IeumTheme.light(),
        home: Scaffold(
          body: TutorMessageBubble(
            message: msg,
            l10n: l10n,
            isStreamingTail: isStreamingTail,
            isSpeakingThis: false,
            onPlayVoice: () {},
            onPlaySlow: () {},
            onStopVoice: () {},
            onCheckSpeech: (_) {},
          ),
        ),
      );
    }

    await tester.pumpWidget(
      buildBubble(
        const TutorMessage(isUser: false, text: ''),
        isStreamingTail: true,
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.byType(TutorTypingBubble), findsOneWidget);
    expect(
        find.bySemanticsLabel('Tutor sedang menyusun jawaban'), findsOneWidget);
    expect(find.text('Masih menyusun jawaban…'), findsNothing);

    await tester.pump(const Duration(seconds: 6));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Masih menyusun jawaban…'), findsOneWidget);

    await tester.pumpWidget(
      buildBubble(
        const TutorMessage(isUser: false, text: '안녕하세요!'),
        isStreamingTail: true,
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(TutorTypingBubble), findsNothing);
    expect(find.textContaining('안녕하세요!'), findsOneWidget);
  });

  testWidgets('TutorTypingBubble does not appear when not streaming',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: IeumTheme.light(),
        home: Scaffold(
          body: TutorMessageBubble(
            message: const TutorMessage(isUser: false, text: '네, 알겠습니다.'),
            l10n: l10n,
            isStreamingTail: false,
            isSpeakingThis: false,
            onPlayVoice: () {},
            onPlaySlow: () {},
            onStopVoice: () {},
            onCheckSpeech: (_) {},
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byType(TutorTypingBubble), findsNothing);
    expect(find.textContaining('네, 알겠습니다.'), findsOneWidget);
  });
}
