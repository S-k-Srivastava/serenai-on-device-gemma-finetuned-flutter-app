// theme/app_theme.dart
import 'package:flutter/material.dart';

class AppTheme {
  // Primary Colors - Deeper soothing greens
  static const Color accentGreen = Color(0xFF00A085);
  static const Color primaryGreen = accentGreen;
  static const Color secondaryGreen = accentGreen;
  static const Color lightGreen = accentGreen;

  // Background Colors
  static const Color backgroundDark = Color(0xFF0F0F0F);
  static const Color cardDark = Color(0xFF1A1A1A);
  static const Color surfaceDark = Color(0xFF2D2D2D);

  // Text Colors
  static const Color textPrimary = Color(0xFFE1E1E1);
  static const Color textSecondary = Color(0xFFB0B0B0);
  static const Color textMuted = Color(0xFF666666);

  // Status Colors
  static const Color successGreen = Color(0xFF00A085);
  static const Color warningOrange = Color(0xFFFF9F43);
  static const Color errorRed = Color(0xFFFF6B6B);

  static ThemeData get darkTheme {
    return ThemeData.dark().copyWith(
      scaffoldBackgroundColor: backgroundDark,
      primaryColor: primaryGreen,
      cardColor: cardDark,
      dividerColor: surfaceDark,
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: textPrimary),
        bodyMedium: TextStyle(color: textSecondary),
      ),
    );
  }
}
