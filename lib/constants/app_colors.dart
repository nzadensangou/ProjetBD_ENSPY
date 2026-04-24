import 'package:flutter/material.dart';

class AppColors {
  // Primary Colors
  static const Color primary = Color(0xFF00FF99); // Neon green
  static const Color primaryDark = Color(0xFF00CC7A);
  static const Color primaryLight = Color(0xFF33FFAA);

  // Background Colors
  static const Color background = Color(0xFF0D0D0D); // Deep black
  static const Color surface = Color(0xFF111111);
  static const Color surfaceSecondary = Color(
    0xFF1A1A1A,
  ); // Secondary dark grey
  static const Color surfaceTertiary = Color(0xFF252525);

  // Text Colors
  static const Color textPrimary = Color(0xFFE8E8E8); // Light grey
  static const Color textSecondary = Color(0xFF999999);
  static const Color textTertiary = Color(0xFF555555);
  static const Color textDisabled = Color(0xFF444444);

  // Status Colors
  static const Color success = Color(0xFF00FF99);
  static const Color error = Color(0xFFFF4444);
  static const Color warning = Color(0xFFFFD93D);
  static const Color info = Color(0xFF6C63FF);

  // Call Status
  static const Color online = Color(0xFF00FF99);
  static const Color offline = Color(0xFF444444);
  static const Color callMissed = Color(0xFFFF6B6B);

  // Avatar Colors (for random assignment)
  static const List<Color> avatarColors = [
    Color(0xFF00FF99),
    Color(0xFFFF6B6B),
    Color(0xFFFFD93D),
    Color(0xFF6C63FF),
    Color(0xFFFF9F43),
    Color(0xFF48DBFB),
  ];

  // Gradients
  static const LinearGradient callScreenGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF0A1A0A), Color(0xFF0D0D0D)],
  );

  static const LinearGradient settingsGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF111111), Color(0xFF0D0D0D)],
  );

  // Opacity values
  static const double opacity30 = 0.3;
  static const double opacity50 = 0.5;
  static const double opacity70 = 0.7;
}
