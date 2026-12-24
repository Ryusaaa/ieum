import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/core/motion/motion_scope.dart';
import 'package:ieum_app/core/network/ieum_api_client.dart';
import 'package:ieum_app/features/auth/auth_controller.dart';
import 'package:ieum_app/features/auth/auth_screen.dart';
import 'package:ieum_app/features/dashboard/dashboard_screen.dart';
import 'package:ieum_app/features/practice/flashcard_screen.dart';
import 'package:ieum_app/features/profile/profile_screen.dart';
import 'package:ieum_app/features/social/social_controller.dart';
import 'package:ieum_app/features/social/social_socket_client.dart';
import 'package:ieum_app/state/srs_controller.dart';
import 'package:ieum_app/theme/ieum_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeSocialSocketClient implements SocialSocketClient {
  final StreamController<Map<String, dynamic>> _controller =
      StreamController<Map<String, dynamic>>.broadcast();
  bool disconnected = false;

  void emit(Map<String, dynamic> event) {
    _controller.add(event);
  }

  @override
  Stream<Map<String, dynamic>> connect({
    required String baseUrl,
    required String accessToken,
  }) {
    return _controller.stream;
  }

  @override
  Future<void> disconnect() async {
    disconnected = true;
  }
}

class _OnlineAuthController extends AuthController {
  @override
  AuthSessionState build() {
    return const AuthSessionState(
      isSignedIn: true,
      isOfflineMode: false,
      email: 'user@ieum.test',
      accessToken: 'test-token',
      refreshToken: 'refresh-token',
      isLoading: false,
    );
  }
}

class _StubSocialApiClient extends HttpIeumApiClient {
  _StubSocialApiClient() : super(baseUrl: 'http://127.0.0.1:8080');

  @override
  Future<List<FriendDto>> listFriends(String accessToken) async => const [];

  @override
  Future<List<FeedPostDto>> listFeeds(String accessToken) async => const [];
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('AuthScreen starts empty and toggles password visibility',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MotionScope(
          reduceMotionOverride: true,
          child: MaterialApp(
            theme: IeumTheme.light(),
            home: const AuthScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('learner@ieum.id'), findsNothing);
    expect(find.text('password123'), findsNothing);

    final fields =
        tester.widgetList<TextField>(find.byType(TextField)).toList();
    expect(fields.length, 2);
    expect(fields[0].controller?.text, isEmpty);
    expect(fields[1].controller?.text, isEmpty);
    expect(fields[1].obscureText, isTrue);

    await tester.tap(find.byIcon(Icons.visibility_outlined));
    await tester.pumpAndSettle();

    final updatedFields =
        tester.widgetList<TextField>(find.byType(TextField)).toList();
    expect(updatedFields[1].obscureText, isFalse);
    expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);
  });

  testWidgets('Quiz mode shows popup only and hides inline validation banner',
      (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final firstCard = container.read(srsProvider).cards.first;
    final correctMeaning = firstCard.meaningId;

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MotionScope(
          reduceMotionOverride: true,
          child: MaterialApp(
            theme: IeumTheme.light(),
            home: const LessonPracticeScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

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
    expect(find.text('Benar!'), findsNothing);
    expect(find.text('LANJUTKAN'), findsNothing);

    await tester.tap(find.text('Lanjut'));
    await tester.pumpAndSettle();
  });

  testWidgets('Dashboard and Profile display Pengaturan label next to icon',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MotionScope(
          reduceMotionOverride: true,
          child: MaterialApp(
            theme: IeumTheme.light(),
            home: const DashboardScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Pengaturan'), findsOneWidget);
    expect(find.bySemanticsLabel('Pengaturan Aplikasi'), findsOneWidget);

    await tester.pumpWidget(
      ProviderScope(
        child: MotionScope(
          reduceMotionOverride: true,
          child: MaterialApp(
            theme: IeumTheme.light(),
            home: const UserProfileScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Pengaturan'), findsOneWidget);
    expect(find.bySemanticsLabel('Pengaturan Aplikasi'), findsOneWidget);
  });

  test('SocialController handles live WebSocket events without duplicates',
      () async {
    final fakeSocket = _FakeSocialSocketClient();
    final container = ProviderContainer(
      overrides: [
        authProvider.overrideWith(_OnlineAuthController.new),
        ieumApiClientProvider.overrideWithValue(_StubSocialApiClient()),
        socialSocketClientProvider.overrideWithValue(fakeSocket),
      ],
    );
    addTearDown(container.dispose);

    final notifier = container.read(socialProvider.notifier);
    await notifier.connectRealtime();

    fakeSocket.emit({'type': 'connected'});
    await Future<void>.delayed(Duration.zero);
    expect(container.read(socialProvider).isLiveConnected, isTrue);

    fakeSocket.emit({
      'type': 'feed_created',
      'post': {
        'id': 'ws-post-1',
        'username': 'seojun_kr',
        'display_name': 'Seojun',
        'body': 'Live feed via WebSocket!',
      },
    });
    fakeSocket.emit({
      'type': 'feed_created',
      'post': {
        'id': 'ws-post-1',
        'username': 'seojun_kr',
        'display_name': 'Seojun',
        'body': 'Live feed via WebSocket!',
      },
    });
    fakeSocket.emit({
      'type': 'friend_added',
      'friend': {
        'username': 'seojun_kr',
        'display_name': 'Seojun',
        'level': 5,
        'streak_days': 12,
      },
    });
    await Future<void>.delayed(Duration.zero);

    final state = container.read(socialProvider);
    expect(state.posts.where((p) => p.id == 'ws-post-1').length, 1);
    expect(state.friends.where((f) => f.username == 'seojun_kr').length, 1);

    await notifier.disconnectRealtime();
    expect(fakeSocket.disconnected, isTrue);
    expect(container.read(socialProvider).isLiveConnected, isFalse);
  });
}
