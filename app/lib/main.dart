import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ieum_app/core/motion/motion_scope.dart';
import 'package:ieum_app/routing/app_router.dart';
import 'package:ieum_app/theme/ieum_theme.dart';

void main() {
  runApp(const ProviderScope(child: IeumApp()));
}

class IeumApp extends StatelessWidget {
  const IeumApp({super.key, this.reduceMotion});

  final bool? reduceMotion;

  @override
  Widget build(BuildContext context) {
    return MotionScope(
      reduceMotionOverride: reduceMotion,
      child: MaterialApp.router(
        title: 'Ieum',
        theme: IeumTheme.light(),
        routerConfig: appRouter,
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
