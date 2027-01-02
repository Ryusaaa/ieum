import 'dart:ui' show Locale;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/features/profile/profile_screen.dart';
import 'package:ieum_app/features/room/voxel_room_screen.dart';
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

  testWidgets('UserProfileScreen displays compact 5-menu hub', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: TickerMode(
          enabled: false,
          child: MaterialApp(
            theme: IeumTheme.light(),
            home: const UserProfileScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
        find.byKey(const ValueKey('profile_menu_cosmetics')), findsOneWidget);
    expect(find.byKey(const ValueKey('profile_menu_stats')), findsOneWidget);
    expect(find.byKey(const ValueKey('profile_menu_friends')), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('profile_menu_settings')),
      200,
    );
    expect(find.byKey(const ValueKey('profile_menu_room')), findsOneWidget);
    expect(find.byKey(const ValueKey('profile_menu_settings')), findsOneWidget);
  });

  testWidgets('VoxelRoomScreen switches between Atur, Inventori, and Misi',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: TickerMode(
          enabled: false,
          child: MaterialApp(
            theme: IeumTheme.light(),
            home: const VoxelRoomScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('room_mode_arrange')), findsOneWidget);
    expect(find.byKey(const ValueKey('room_mode_inventory')), findsOneWidget);
    expect(find.byKey(const ValueKey('room_mode_missions')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('room_mode_inventory')));
    await tester.pumpAndSettle();
    expect(find.text('Terbuka'), findsWidgets);

    await tester.tap(find.byKey(const ValueKey('room_mode_missions')));
    await tester.pumpAndSettle();
    expect(find.textContaining('HANGUL'), findsOneWidget);
  });
}
