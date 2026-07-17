import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Brand teal
  static const Color primary = Color(0xFF0FB8A0);
  static const Color primaryDark = Color(0xFF0A8C79);
  static const Color primaryLight = Color(0xFFE0F7F4);
  static const Color primaryMid = Color(0xFF13A38E);

  // Gradient
  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0FB8A0), Color(0xFF0A6B5E)],
  );
  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0A8C79), Color(0xFF064F45)],
  );

  // Surfaces
  static const Color background = Color(0xFFF2F8F7);
  static const Color card = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE0ECEB);
  static const Color inputFill = Color(0xFFF7FAFA);

  // Text
  static const Color textPrimary = Color(0xFF1A2B29);
  static const Color textSecondary = Color(0xFF6B8080);
  static const Color textOnPrimary = Colors.white;

  // Status
  static const Color critical = Color(0xFFE5484D);
  static const Color criticalSoft = Color(0xFFFFF0F0);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningSoft = Color(0xFFFFFBEB);
  static const Color safeGreen = Color(0xFF22C55E);
  static const Color safeGreenSoft = Color(0xFFEFFEF4);
  static const Color infoBlue = Color(0xFF3B82F6);
  static const Color infoBlueSoft = Color(0xFFEFF6FF);

  // PIN dots
  static const Color pinFilled = Color(0xFF0FB8A0);
  static const Color pinEmpty = Color(0xFFDDE8E7);
}
