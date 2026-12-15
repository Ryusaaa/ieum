import 'package:flutter/material.dart';

class IeumMotion {
  IeumMotion._();

  static const Duration instant = Duration(milliseconds: 90);
  static const Duration quick = Duration(milliseconds: 180);
  static const Duration base = Duration(milliseconds: 320);
  static const Duration slow = Duration(milliseconds: 520);
  static const Duration stagger = Duration(milliseconds: 45);
  static const Duration wrongShake = Duration(milliseconds: 280);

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

  static const Cubic easeOutExpo = Cubic(0.16, 1, 0.3, 1);
  static const Cubic iosStandard = Cubic(0.25, 0.1, 0.25, 1);
}
