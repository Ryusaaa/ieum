import 'package:flutter/material.dart';

class MotionSettings {
  const MotionSettings({required this.reduceMotion});

  final bool reduceMotion;

  Duration duration(Duration normal, {Duration fallback = Duration.zero}) {
    return reduceMotion ? fallback : normal;
  }

  Curve curve(Curve normal) {
    return reduceMotion ? Curves.linear : normal;
  }
}

class MotionScope extends InheritedWidget {
  const MotionScope({
    super.key,
    this.reduceMotionOverride,
    required super.child,
  });

  final bool? reduceMotionOverride;

  static MotionSettings of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<MotionScope>();
    final systemDisabled =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final reduced = (scope?.reduceMotionOverride ?? false) || systemDisabled;
    return MotionSettings(reduceMotion: reduced);
  }

  @override
  bool updateShouldNotify(MotionScope oldWidget) {
    return reduceMotionOverride != oldWidget.reduceMotionOverride;
  }
}
