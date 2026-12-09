import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const primary = Color(0xFFE6007E);
  static const primaryDark = Color(0xFFC4006B);
  static const primaryLight = Color(0xFFFF2E9A);
  static const plum = Color(0xFF6A0F3E);
  static const plumDeep = Color(0xFF45082A);
  static const pinkSoft = Color(0xFFFFE6F2);
  static const pinkTint = Color(0xFFFFF4F9);
  static const teal = Color(0xFF00BFA6);
  static const tealSoft = Color(0xFFDFF8F4);
  static const amber = Color(0xFFFFC21A);
  static const amberSoft = Color(0xFFFFF3D3);
  static const purple = Color(0xFF8B5CF6);
  static const purpleSoft = Color(0xFFF0EAFF);
  static const blue = Color(0xFF3B9BFF);
  static const blueSoft = Color(0xFFE6F2FF);
  static const orange = Color(0xFFFF7A2F);
  static const ink = Color(0xFF1B1B2B);
  static const gray = Color(0xFF8B8FA3);
  static const grayLight = Color(0xFFF1F2F7);
  static const line = Color(0xFFECEDF3);
  static const bg = Color(0xFFF7F7FB);
  static const danger = Color(0xFFE5484D);
  static const dangerSoft = Color(0xFFFFECEC);

  static const headerGradient = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: [Color(0xFFFF1F94), Color(0xFFE6007E), Color(0xFFC4006B)],
  );

  static const plumGradient = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: [Color(0xFF8A1450), Color(0xFF5A0B33)],
  );

  static List<BoxShadow> softShadow([Color? c, double a = .08]) => [
        BoxShadow(
          color: (c ?? primary).withValues(alpha: a),
          blurRadius: 24,
          offset: const Offset(0, 10),
        ),
      ];

  static List<BoxShadow> cardShadow = [
    BoxShadow(
      color: const Color(0xFF1B1B2B).withValues(alpha: .05),
      blurRadius: 20,
      offset: const Offset(0, 6),
    ),
  ];
}
