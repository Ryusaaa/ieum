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
import 'package:ieum_app/features/social/social_feeds_screen.dart';
import 'package:ieum_app/features/social/social_socket_client.dart';
import 'package:ieum_app/main.dart';
import 'package:ieum_app/models/profile_models.dart';
import 'package:ieum_app/state/session_controller.dart';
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

class _StubAuthApiClient extends HttpIeumApiClient {
  _StubAuthApiClient() : super(baseUrl: 'http://127.0.0.1:8080');

  @override
  Future<AuthResultDto> login({
    required String email,
    required String password,
  }) async {
    return const AuthResultDto(
      tokens: AuthTokensDto(
        accessToken: 'access-1',
        refreshToken: 'refresh-1',
      ),
      profile: UserProfile(
        userId: 'user-1',
        username: 'minji_kr',
        displayName: 'Minji',
        targetTopikLevel: 2,
        preferredLanguage: PreferredLanguage.id,
        avatarConfig: AvatarConfig(
          base: 'default',
          preset: 'preset_01',
          palette: {'background': '#26346E', 'accent': '#F7D46E'},
        ),
        stats: ProfileStats(
          level: 3,
          exp: 240,
          streakDays: 5,
          longestStreakDays: 7,
        ),
      ),
    );
  }

  @override
  Future<AuthTokensDto> refreshTokens(String refreshToken) async {
    return const AuthTokensDto(
      accessToken: 'access-2',
      refreshToken: 'refresh-2',
    );
  }

  @override
  Future<UserProfile> getProfile(String accessToken) async {
    return const UserProfile(
      userId: 'user-1',
      username: 'minji_kr',
      displayName: 'Minji',
      targetTopikLevel: 2,
      preferredLanguage: PreferredLanguage.id,
      avatarConfig: AvatarConfig(
        base: 'default',
        preset: 'preset_01',
        palette: {'background': '#26346E', 'accent': '#F7D46E'},
      ),
      stats: ProfileStats(
        level: 3,
        exp: 240,
        streakDays: 5,
        longestStreakDays: 7,
      ),
    );
  }

  @override
  Future<void> logout(String refreshToken) async {}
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

  testWidgets('SocialFeedsScreen supports accept and decline friend requests',
      (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MotionScope(
          reduceMotionOverride: true,
          child: MaterialApp(
            theme: IeumTheme.light(),
            home: const SocialFeedsScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final notifier = container.read(socialProvider.notifier);
    notifier.state = notifier.state.copyWith(
      friends: [
        const SocialFriend(
          username: 'jisu_req',
          displayName: 'Jisu',
          level: 3,
          streakDays: 5,
          status: 'pending',
          direction: 'incoming',
        ),
        const SocialFriend(
          username: 'tae_req',
          displayName: 'Taehyung',
          level: 2,
          streakDays: 2,
          status: 'pending',
          direction: 'incoming',
        ),
      ],
    );
    await tester.pumpAndSettle();

    expect(find.text('Permintaan Pertemanan'), findsOneWidget);
    expect(find.text('Terima'), findsNWidgets(2));
    expect(find.text('Tolak'), findsNWidgets(2));

    await tester.tap(find.text('Terima').first);
    await tester.pumpAndSettle();
    expect(
      container
          .read(socialProvider)
          .acceptedFriends
          .any((f) => f.username == 'jisu_req'),
      isTrue,
    );

    await tester.tap(find.text('Tolak').first);
    await tester.pumpAndSettle();
    expect(container.read(socialProvider).incomingRequests, isEmpty);
  });

  testWidgets('MotionScope defaults to full motion when not overridden',
      (tester) async {
    late bool reduced;
    await tester.pumpWidget(
      MotionScope(
        child: Builder(
          builder: (context) {
            reduced = MotionScope.of(context).reduceMotion;
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    expect(reduced, isFalse);
  });

  test(
      'AuthController persists signed-in session across restarts and clears on logout',
      () async {
    final api = _StubAuthApiClient();
    final firstContainer = ProviderContainer(
      overrides: [ieumApiClientProvider.overrideWithValue(api)],
    );
    addTearDown(firstContainer.dispose);

    final ok = await firstContainer.read(authProvider.notifier).login(
          email: 'minji@ieum.test',
          password: 'password123',
        );
    expect(ok, isTrue);
    expect(firstContainer.read(authProvider).isSignedIn, isTrue);

    final restoredContainer = ProviderContainer(
      overrides: [ieumApiClientProvider.overrideWithValue(api)],
    );
    addTearDown(restoredContainer.dispose);
    restoredContainer.read(authProvider);
    await Future<void>.delayed(const Duration(milliseconds: 20));

    final restoredAuth = restoredContainer.read(authProvider);
    expect(restoredAuth.isSignedIn, isTrue);
    expect(restoredAuth.email, 'minji@ieum.test');
    expect(restoredAuth.accessToken, 'access-2');
    expect(restoredContainer.read(profileProvider).displayName, 'Minji');

    await restoredContainer.read(authProvider.notifier).logout();
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(restoredContainer.read(authProvider).isSignedIn, isFalse);

    final afterLogoutContainer = ProviderContainer(
      overrides: [ieumApiClientProvider.overrideWithValue(api)],
    );
    addTearDown(afterLogoutContainer.dispose);
    afterLogoutContainer.read(authProvider);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(afterLogoutContainer.read(authProvider).isSignedIn, isFalse);
  });

  testWidgets('IeumApp skips AuthScreen when persisted login session exists',
      (tester) async {
    final api = _StubAuthApiClient();
    final seed = ProviderContainer(
      overrides: [ieumApiClientProvider.overrideWithValue(api)],
    );
    await seed.read(authProvider.notifier).login(
          email: 'minji@ieum.test',
          password: 'password123',
        );
    seed.dispose();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [ieumApiClientProvider.overrideWithValue(api)],
        child: const IeumApp(reduceMotion: true),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tahap 1 • Hangul Dasar'), findsOneWidget);
    expect(find.text('MASUK & MULAI BELAJAR'), findsNothing);
  });
}
