import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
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
  static const String hangul = '/hangul';
  static const String flashcards = '/flashcards';
  static const String topik = '/topik';
  static const String tutor = '/tutor';
  static const String stats = '/stats';
}

final GoRouter appRouter = GoRouter(
  initialLocation: IeumRoutes.onboarding,
  routes: [
    GoRoute(
      path: IeumRoutes.onboarding,
      builder: (BuildContext context, GoRouterState state) =>
          const OnboardingScreen(),
    ),
    GoRoute(
      path: IeumRoutes.home,
      builder: (BuildContext context, GoRouterState state) =>
          const HomeScreen(),
    ),
    GoRoute(
      path: IeumRoutes.profile,
      builder: (BuildContext context, GoRouterState state) =>
          const ProfileScreen(),
    ),
    GoRoute(
      path: IeumRoutes.hangul,
      builder: (BuildContext context, GoRouterState state) =>
          const HangulScreen(),
    ),
    GoRoute(
      path: IeumRoutes.flashcards,
      builder: (BuildContext context, GoRouterState state) =>
          const FlashcardScreen(),
    ),
    GoRoute(
      path: IeumRoutes.topik,
      builder: (BuildContext context, GoRouterState state) =>
          const TopikScreen(),
    ),
    GoRoute(
      path: IeumRoutes.tutor,
      builder: (BuildContext context, GoRouterState state) =>
          const TutorScreen(),
    ),
    GoRoute(
      path: IeumRoutes.stats,
      builder: (BuildContext context, GoRouterState state) =>
          const StatsScreen(),
    ),
  ],
);
