import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ieum_app/screens/home_screen.dart';
import 'package:ieum_app/screens/onboarding_screen.dart';
import 'package:ieum_app/screens/profile_screen.dart';

class IeumRoutes {
  IeumRoutes._();

  static const String onboarding = '/';
  static const String home = '/home';
  static const String profile = '/profile';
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
  ],
);
