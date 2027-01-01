import 'package:flutter/material.dart';

class IeumMotion {
  IeumMotion._();

  static const Duration micro = Duration(milliseconds: 120);
  static const Duration small = Duration(milliseconds: 220);
  static const Duration medium = Duration(milliseconds: 320);
  static const Duration large = Duration(milliseconds: 450);
  static const Duration reward = Duration(milliseconds: 700);
  static const Duration exitMicro = Duration(milliseconds: 90);
  static const Duration exitMedium = Duration(milliseconds: 220);

  static const Duration instant = exitMicro;
  static const Duration quick = Duration(milliseconds: 180);
  static const Duration base = medium;
  static const Duration slow = Duration(milliseconds: 520);
  static const Duration stagger = Duration(milliseconds: 40);
  static const Duration wrongShake = Duration(milliseconds: 280);
  static const Duration typingCycle = Duration(milliseconds: 900);
  static const Duration typingStagger = Duration(milliseconds: 150);
  static const Duration typingFadeOut = Duration(milliseconds: 150);
  static const Duration typingExpand = Duration(milliseconds: 220);
  static const Duration typingSlowThreshold = Duration(seconds: 6);

  static const Curve enter = Easing.emphasizedDecelerate;
  static const Curve exit = Easing.emphasizedAccelerate;
  static const Curve standard = Easing.standard;
  static const Cubic click = Cubic(0.2, 0.9, 0.25, 1.0);
  static const Cubic easeOutExpo = Cubic(0.16, 1, 0.3, 1);
  static const Cubic iosStandard = Cubic(0.25, 0.1, 0.25, 1);

  static const SpringDescription smooth = SpringDescription(
    mass: 1,
    stiffness: 170,
    damping: 26,
  );

  static const SpringDescription snappy = SpringDescription(
    mass: 1,
    stiffness: 300,
    damping: 30,
  );

  static const SpringDescription bouncy = SpringDescription(
    mass: 1,
    stiffness: 220,
    damping: 14,
  );
}
