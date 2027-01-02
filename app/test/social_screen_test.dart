import 'dart:ui' show Locale;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/features/social/add_friend_screen.dart';
import 'package:ieum_app/features/social/social_controller.dart';
import 'package:ieum_app/features/social/social_feeds_screen.dart';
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

  testWidgets('SocialFeedsScreen switches between Feed, Friends, and Weekly',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: TickerMode(
          enabled: false,
          child: MaterialApp(
            theme: IeumTheme.light(),
            home: const SocialFeedsScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('social_tab_feed')), findsOneWidget);
    expect(find.byKey(const ValueKey('social_tab_friends')), findsOneWidget);
    expect(find.byKey(const ValueKey('social_tab_weekly')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('social_tab_friends')));
    await tester.pumpAndSettle();
    expect(
        find.byKey(const ValueKey('social_open_add_friend')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('social_tab_weekly')));
    await tester.pumpAndSettle();
    expect(find.text('#1'), findsOneWidget);
  });

  testWidgets('AddFriendScreen shows incoming and outgoing requests',
      (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: TickerMode(
          enabled: false,
          child: MaterialApp(
            theme: IeumTheme.light(),
            home: const AddFriendScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final notifier = container.read(socialProvider.notifier);
    notifier.state = notifier.state.copyWith(
      friends: const [
        SocialFriend(
          username: 'minsu_out',
          displayName: 'Minsu',
          level: 2,
          streakDays: 3,
          status: 'pending',
          direction: 'outgoing',
        ),
      ],
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('add_friend_username_input')),
        findsOneWidget);
    expect(find.byKey(const ValueKey('add_friend_send_btn')), findsOneWidget);
    expect(find.text('Menunggu'), findsOneWidget);
  });
}
