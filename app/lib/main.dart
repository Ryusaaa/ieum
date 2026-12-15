import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ieum_app/core/feedback/audio_feedback_service.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/motion/motion_scope.dart';
import 'package:ieum_app/features/settings/settings_controller.dart';
import 'package:ieum_app/routing/app_router.dart';
import 'package:ieum_app/theme/ieum_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final feedback = AudioFeedbackService();
  IeumFeedback.install(feedback);
  unawaited(feedback.init());
  runApp(const ProviderScope(child: IeumApp()));
}

class IeumApp extends ConsumerWidget {
  const IeumApp({super.key, this.reduceMotion});

  final bool? reduceMotion;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    return MotionScope(
      reduceMotionOverride: reduceMotion ?? settings.reduceMotion,
      child: MaterialApp.router(
        title: 'Ieum',
        theme: IeumTheme.light(),
        routerConfig: appRouter,
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
