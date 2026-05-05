import 'package:flutter/material.dart';

/// Curated color palette for City Explorer.
class AppColors {
  AppColors._();

  // ── Light Theme Colors ──
  static const Color lightPrimary = Color(0xFF1565C0);
  static const Color lightPrimaryVariant = Color(0xFF0D47A1);
  static const Color lightSecondary = Color(0xFF00ACC1);
  static const Color lightSecondaryVariant = Color(0xFF00838F);
  static const Color lightBackground = Color(0xFFF5F7FA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightError = Color(0xFFD32F2F);
  static const Color lightOnPrimary = Color(0xFFFFFFFF);
  static const Color lightOnSecondary = Color(0xFFFFFFFF);
  static const Color lightOnBackground = Color(0xFF1A1A2E);
  static const Color lightOnSurface = Color(0xFF1A1A2E);
  static const Color lightOnError = Color(0xFFFFFFFF);
  static const Color lightDivider = Color(0xFFE0E0E0);
  static const Color lightCardShadow = Color(0x1A000000);
  static const Color lightSubtext = Color(0xFF6B7280);

  // ── Dark Theme Colors ──
  static const Color darkPrimary = Color(0xFF42A5F5);
  static const Color darkPrimaryVariant = Color(0xFF1E88E5);
  static const Color darkSecondary = Color(0xFF26C6DA);
  static const Color darkSecondaryVariant = Color(0xFF00BCD4);
  static const Color darkBackground = Color(0xFF0F0F1A);
  static const Color darkSurface = Color(0xFF1A1A2E);
  static const Color darkError = Color(0xFFEF5350);
  static const Color darkOnPrimary = Color(0xFF0F0F1A);
  static const Color darkOnSecondary = Color(0xFF0F0F1A);
  static const Color darkOnBackground = Color(0xFFE8EAED);
  static const Color darkOnSurface = Color(0xFFE8EAED);
  static const Color darkOnError = Color(0xFF0F0F1A);
  static const Color darkDivider = Color(0xFF2A2A3E);
  static const Color darkCardShadow = Color(0x4D000000);
  static const Color darkSubtext = Color(0xFF9CA3AF);

  // ── Accent / Status Colors ──
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFFA726);
  static const Color info = Color(0xFF29B6F6);

  // ── Gradient Colors ──
  static const List<Color> primaryGradient = [
    Color(0xFF1565C0),
    Color(0xFF00ACC1),
  ];

  static const List<Color> darkGradient = [
    Color(0xFF1A1A2E),
    Color(0xFF16213E),
  ];

  static const List<Color> cardGradientLight = [
    Color(0xFFE3F2FD),
    Color(0xFFE0F7FA),
  ];

  static const List<Color> cardGradientDark = [
    Color(0xFF1A237E),
    Color(0xFF006064),
  ];
}
