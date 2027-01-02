import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ieum_app/core/feedback/audio_feedback_service.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/feedback/voice_service.dart';
import 'package:ieum_app/features/auth/auth_controller.dart';
import 'package:ieum_app/features/settings/settings_controller.dart';
import 'package:ieum_app/routing/app_router.dart';
import 'package:ieum_app/state/session_controller.dart';
import 'package:ieum_app/theme/ieum_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final feedback = AudioFeedbackService();
  IeumFeedback.install(feedback);
  unawaited(feedback.init());
  runApp(const ProviderScope(child: IeumApp()));
}

class IeumApp extends ConsumerStatefulWidget {
  const IeumApp({super.key});

  @override
  ConsumerState<IeumApp> createState() => _IeumAppState();
}

class _IeumAppState extends ConsumerState<IeumApp> with WidgetsBindingObserver {
  late final GoRouter _router;
  late final VoiceOverService _voiceOver;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _router = buildAppRouter();
    _voiceOver = ref.read(voiceOverProvider);
    if (_voiceOver is TtsVoiceOverService) {
      unawaited(_voiceOver.init());
    }
  }

  @override
  void didChangeLocales(List<Locale>? locales) {
    final primary = locales != null && locales.isNotEmpty
        ? locales.first
        : WidgetsBinding.instance.platformDispatcher.locale;
    ref.read(profileProvider.notifier).syncDeviceLocale(primary);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      IeumFeedback.instance.duckFor(Duration.zero);
      unawaited(_voiceOver.stop());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<bool>(
      authProvider.select((s) => s.isSignedIn),
      (prev, next) {
        if (prev == true && !next) {
          _router.go(IeumRoutes.onboarding);
        }
      },
    );
    final themePreference = ref.watch(
      settingsProvider.select((s) => s.themePreference),
    );
    final lightTheme = switch (themePreference) {
      IeumThemePreference.sky => IeumTheme.sky(),
      IeumThemePreference.sakura => IeumTheme.sakura(),
      IeumThemePreference.matcha => IeumTheme.matcha(),
      IeumThemePreference.lavender => IeumTheme.lavender(),
      IeumThemePreference.hanji => IeumTheme.hanji(),
      IeumThemePreference.system ||
      IeumThemePreference.light ||
      IeumThemePreference.dark =>
        IeumTheme.light(),
    };
    final themeMode = switch (themePreference) {
      IeumThemePreference.system => ThemeMode.system,
      IeumThemePreference.dark => ThemeMode.dark,
      IeumThemePreference.light ||
      IeumThemePreference.sky ||
      IeumThemePreference.sakura ||
      IeumThemePreference.matcha ||
      IeumThemePreference.lavender ||
      IeumThemePreference.hanji =>
        ThemeMode.light,
    };
    return MaterialApp.router(
      title: 'Ieum 이음',
      theme: lightTheme,
      darkTheme: IeumTheme.dark(),
      themeMode: themeMode,
      themeAnimationDuration: Duration.zero,
      routerConfig: _router,
      debugShowCheckedModeBanner: false,
    );
  }
}
