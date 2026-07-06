import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary Medical Green Palette
  static const Color primary = Color(0xFF2D6A4F);
  static const Color primaryLight = Color(0xFF52B788);
  static const Color primaryDark = Color(0xFF1B4332);
  static const Color primaryContainer = Color(0xFFD8F3DC);

  // Blue palette (used in auth screens)
  static const Color blue = Color(0xFF1565C0);
  static const Color blueLight = Color(0xFF1E88E5);
  static const Color blueDark = Color(0xFF0D47A1);
  static const Color blueAccent = Color(0xFF2979FF);

  // Accent
  static const Color orange = Color(0xFFFF9800);
  static const Color orangeDark = Color(0xFFE65100);

  // Neutral
  static const Color background = Color(0xFFF8F9FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color cardBackground = Color(0xFFFFFFFF);

  // Text
  static const Color textDark = Color(0xFF212529);
  static const Color textMedium = Color(0xFF495057);
  static const Color textLight = Color(0xFF6C757D);
  static const Color textHint = Color(0xFFADB5BD);

  // Status
  static const Color error = Color(0xFFE63946);
  static const Color success = Color(0xFF2D6A4F);
  static const Color warning = Color(0xFFFF9800);
  static const Color info = Color(0xFF1E88E5);

  // Border & Divider
  static const Color border = Color(0xFFDEE2E6);
  static const Color divider = Color(0xFFE9ECEF);

  // Star rating
  static const Color star = Color(0xFFFFC107);

  // Gradient stops
  static const List<Color> authGradient = [
    Color(0xFF1565C0),
    Color(0xFF1E40AF),
    Color(0xFF1D4ED8),
  ];

  static const List<Color> primaryGradient = [
    Color(0xFF2D6A4F),
    Color(0xFF52B788),
  ];

  static const List<Color> featuredCardGradient = [
    Color(0xFF1565C0),
    Color(0xFF1E88E5),
  ];
}
