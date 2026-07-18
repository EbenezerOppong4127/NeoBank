import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color ink = Color(0xFF0B1220);
  static const Color charcoal = Color(0xFF1C2430);
  static const Color gold = Color(0xFFC6A15B);
  static const Color goldLight = Color(0xFFE4CE9C);
  static const Color cream = Color(0xFFF7F3EC);
  static const Color ivory = Color(0xFFFFFDF9);
  static const Color hairline = Color(0xFFE1D9C6);
  static const Color muted = Color(0xFF6B7280);
  static const Color success = Color(0xFF1E7A4C);
  static const Color danger = Color(0xFFB3261E);

  static const LinearGradient goldGradient = LinearGradient(
    colors: [Color(0xFFD9BE85), Color(0xFFB9954C)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient inkGradient = LinearGradient(
    colors: [Color(0xFF0B1220), Color(0xFF1C2430)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}
