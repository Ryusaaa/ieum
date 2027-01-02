import 'package:go_router/go_router.dart';
import 'package:ieum_app/core/routing/ieum_page_route.dart';
import 'package:ieum_app/features/content/content_book_study_screen.dart';
import 'package:ieum_app/features/content/content_library_screen.dart';
import 'package:ieum_app/features/debug/avatar_debug_screen.dart';
import 'package:ieum_app/features/debug/widget_gallery_screen.dart';
import 'package:ieum_app/features/practice/grammar_screen.dart';
import 'package:ieum_app/features/practice/hangul_reinforcement_screen.dart';
import 'package:ieum_app/features/practice/today_session_screen.dart';
import 'package:ieum_app/features/profile/avatar_cosmetics_screen.dart';
import 'package:ieum_app/features/room/voxel_room_screen.dart';
import 'package:ieum_app/features/settings/settings_screen.dart';
import 'package:ieum_app/features/social/add_friend_screen.dart';
import 'package:ieum_app/features/social/friend_profile_screen.dart';
import 'package:ieum_app/features/social/social_controller.dart';
import 'package:ieum_app/features/social/social_feeds_screen.dart';
import 'package:ieum_app/screens/flashcard_screen.dart';
import 'package:ieum_app/screens/hangul_screen.dart';
import 'package:ieum_app/screens/home_screen.dart';
import 'package:ieum_app/screens/onboarding_screen.dart';
import 'package:ieum_app/screens/profile_screen.dart';
import 'package:ieum_app/screens/stats_screen.dart';
import 'package:ieum_app/screens/topik_screen.dart';
import 'package:ieum_app/screens/tutor_screen.dart';

class IeumRoutes {
  IeumRoutes._();

  static const String onboarding = '/';
  static const String home = '/home';
  static const String profile = '/profile';
  static const String avatarCosmetics = '/profile/cosmetics';
  static const String hangul = '/hangul';
  static const String hangulReinforcement = '/hangul/reinforcement';
  static const String todaySession = '/today';
  static const String grammar = '/grammar';
  static const String flashcards = '/flashcards';
  static const String topik = '/topik';
  static const String tutor = '/tutor';
  static const String stats = '/stats';
  static const String settings = '/settings';
  static const String socialFeeds = '/social/feeds';
  static const String addFriend = '/social/add';
  static const String friendProfile = '/social/friends/:username';
  static const String voxelRoom = '/room';
  static const String contentLibrary = '/library';
  static const String contentBookStudy = '/library/:slug';
  static const String widgetGallery = '/debug/gallery';
  static const String widgetGalleryDetail = '/debug/gallery/detail';
  static const String avatarDebug = '/debug/avatar';

  static String contentBookStudyPath(String slug) => '/library/$slug';
  static String friendProfilePath(String username) =>
      '/social/friends/${Uri.encodeComponent(username)}';
}

GoRouter buildAppRouter() {
  return GoRouter(
    initialLocation: IeumRoutes.onboarding,
    routes: [
      GoRoute(
        path: IeumRoutes.onboarding,
        pageBuilder: (_, state) => buildIeumTransitionPage(
          state: state,
          enableSwipeBack: false,
          child: const OnboardingScreen(),
        ),
      ),
      GoRoute(
        path: IeumRoutes.home,
        pageBuilder: (_, state) => buildIeumTransitionPage(
          state: state,
          transitionKind: IeumTransitionKind.fadeThrough,
          child: const HomeScreen(),
        ),
      ),
      GoRoute(
        path: IeumRoutes.profile,
        pageBuilder: (_, state) => buildIeumTransitionPage(
          state: state,
          transitionKind: IeumTransitionKind.fadeThrough,
          child: const ProfileScreen(),
        ),
      ),
      GoRoute(
        path: IeumRoutes.avatarCosmetics,
        pageBuilder: (_, state) => buildIeumTransitionPage(
          state: state,
          child: const AvatarCosmeticsScreen(),
        ),
      ),
      GoRoute(
        path: IeumRoutes.hangul,
        pageBuilder: (_, state) => buildIeumTransitionPage(
          state: state,
          child: const HangulScreen(),
        ),
      ),
      GoRoute(
        path: IeumRoutes.hangulReinforcement,
        pageBuilder: (_, state) => buildIeumTransitionPage(
          state: state,
          child: const HangulReinforcementScreen(),
        ),
      ),
      GoRoute(
        path: IeumRoutes.todaySession,
        pageBuilder: (_, state) => buildIeumTransitionPage(
          state: state,
          child: const TodaySessionScreen(),
        ),
      ),
      GoRoute(
        path: IeumRoutes.grammar,
        pageBuilder: (_, state) => buildIeumTransitionPage(
          state: state,
          child: const GrammarStudioScreen(),
        ),
      ),
      GoRoute(
        path: IeumRoutes.flashcards,
        pageBuilder: (_, state) => buildIeumTransitionPage(
          state: state,
          transitionKind: IeumTransitionKind.fadeThrough,
          child: const FlashcardScreen(),
        ),
      ),
      GoRoute(
        path: IeumRoutes.topik,
        pageBuilder: (_, state) => buildIeumTransitionPage(
          state: state,
          transitionKind: IeumTransitionKind.fadeThrough,
          child: const TopikScreen(),
        ),
      ),
      GoRoute(
        path: IeumRoutes.tutor,
        pageBuilder: (_, state) => buildIeumTransitionPage(
          state: state,
          transitionKind: IeumTransitionKind.fadeThrough,
          child: const TutorScreen(),
        ),
      ),
      GoRoute(
        path: IeumRoutes.stats,
        pageBuilder: (_, state) => buildIeumTransitionPage(
          state: state,
          child: const StatsScreen(),
        ),
      ),
      GoRoute(
        path: IeumRoutes.settings,
        pageBuilder: (_, state) => buildIeumTransitionPage(
          state: state,
          child: const SettingsScreen(),
        ),
      ),
      GoRoute(
        path: IeumRoutes.socialFeeds,
        pageBuilder: (_, state) => buildIeumTransitionPage(
          state: state,
          child: const SocialFeedsScreen(),
        ),
      ),
      GoRoute(
        path: IeumRoutes.addFriend,
        pageBuilder: (_, state) => buildIeumTransitionPage(
          state: state,
          child: const AddFriendScreen(),
        ),
      ),
      GoRoute(
        path: IeumRoutes.friendProfile,
        pageBuilder: (_, state) => buildIeumTransitionPage(
          state: state,
          child: FriendProfileScreen(
            username: state.pathParameters['username'] ?? '',
            summary: state.extra is SocialFriend
                ? state.extra as SocialFriend
                : null,
          ),
        ),
      ),
      GoRoute(
        path: IeumRoutes.voxelRoom,
        pageBuilder: (_, state) => buildIeumTransitionPage(
          state: state,
          child: const VoxelRoomScreen(),
        ),
      ),
      GoRoute(
        path: IeumRoutes.contentLibrary,
        pageBuilder: (_, state) => buildIeumTransitionPage(
          state: state,
          child: const ContentLibraryScreen(),
        ),
      ),
      GoRoute(
        path: IeumRoutes.contentBookStudy,
        pageBuilder: (_, state) => buildIeumTransitionPage(
          state: state,
          child: ContentBookStudyScreen(
            slug: state.pathParameters['slug'] ?? '',
          ),
        ),
      ),
      GoRoute(
        path: IeumRoutes.widgetGallery,
        pageBuilder: (_, state) => buildIeumTransitionPage(
          state: state,
          child: const WidgetGalleryScreen(),
        ),
      ),
      GoRoute(
        path: IeumRoutes.widgetGalleryDetail,
        pageBuilder: (_, state) => buildIeumTransitionPage(
          state: state,
          child: const WidgetGalleryDetailScreen(),
        ),
      ),
      GoRoute(
        path: IeumRoutes.avatarDebug,
        pageBuilder: (_, state) => buildIeumTransitionPage(
          state: state,
          child: const AvatarDebugScreen(),
        ),
      ),
    ],
  );
}

final GoRouter appRouter = buildAppRouter();
