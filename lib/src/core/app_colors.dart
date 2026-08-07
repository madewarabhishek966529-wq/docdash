import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // 2026 Primary Palette
  static const Color primary = Color(0xFF2563EB); // Royal / Electric Blue
  static const Color primaryLight = Color(0xFF60A5FA);
  static const Color primaryDark = Color(0xFF1D4ED8);
  static const Color primaryContainer = Color(0xFFDBEAFE);

  // Secondary
  static const Color secondary = Color(0xFF06B6D4); // Cyan
  static const Color secondaryLight = Color(0xFF67E8F9);
  static const Color secondaryDark = Color(0xFF0891B2);
  static const Color secondaryContainer = Color(0xFFCFFAFE);

  // Accent
  static const Color accent = Color(0xFF22C55E); // Emerald Green
  static const Color accentLight = Color(0xFF86EFAC);
  static const Color accentContainer = Color(0xFFDCFCE7);

  // Status & System
  static const Color error = Color(0xFFEF4444);
  static const Color errorContainer = Color(0xFFFEE2E2);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningContainer = Color(0xFFFEF3C7);
  static const Color info = Color(0xFF3B82F6);
  static const Color star = Color(0xFFF59E0B);

  // Light Mode Colors
  static const Color lightBackground = Color(0xFFF8FAFC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFE2E8F0);
  static const Color lightDivider = Color(0xFFF1F5F9);
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF475569);
  static const Color lightTextMuted = Color(0xFF94A3B8);

  // Dark Mode Colors
  static const Color darkBackground = Color(0xFF0F172A); // Slate 900
  static const Color darkSurface = Color(0xFF1E293B); // Slate 800
  static const Color darkCard = Color(0xFF1E293B);
  static const Color darkBorder = Color(0xFF334155); // Slate 700
  static const Color darkDivider = Color(0xFF334155);
  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFFCBD5E1);
  static const Color darkTextMuted = Color(0xFF64748B);

  // Backward-compatibility aliases
  static const Color background = lightBackground;
  static const Color surface = lightSurface;
  static const Color cardBackground = lightCard;
  static const Color textDark = lightTextPrimary;
  static const Color textMedium = lightTextSecondary;
  static const Color textLight = lightTextMuted;
  static const Color textHint = lightTextMuted;
  static const Color border = lightBorder;
  static const Color divider = lightDivider;
  static const Color blue = primary;
  static const Color orange = warning;

  // Gradients
  static const List<Color> primaryGradient = [
    Color(0xFF2563EB),
    Color(0xFF06B6D4),
  ];

  static const List<Color> authGradient = [
    Color(0xFF1E3A8A),
    Color(0xFF2563EB),
    Color(0xFF06B6D4),
  ];

  static const List<Color> emergencyGradient = [
    Color(0xFFEF4444),
    Color(0xFFF97316),
  ];

  static const List<Color> accentGradient = [
    Color(0xFF22C55E),
    Color(0xFF06B6D4),
  ];

  static const List<Color> featuredCardGradient = [
    Color(0xFF2563EB),
    Color(0xFF3B82F6),
  ];
}
