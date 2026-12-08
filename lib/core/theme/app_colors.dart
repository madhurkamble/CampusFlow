import 'package:flutter/material.dart';

/// Brand and semantic colors for CampusFlow's Material 3 design system.
class AppColors {
  AppColors._();

  // Brand seed & accent colors
  static const Color primarySeed = Color(0xFF1D4ED8); // Deep campus blue
  static const Color secondaryAccent = Color(0xFF0F766E); // Operations teal

  // Semantic status colors
  static const Color success = Color(0xFF15803D);
  static const Color warning = Color(0xFFB45309);
  static const Color error = Color(0xFFB91C1C);
  static const Color info = Color(0xFF0369A1);

  // Complaint priority badge colors
  static const Color highPriority = Color(0xFFDC2626);
  static const Color mediumPriority = Color(0xFFD97706);
  static const Color lowPriority = Color(0xFF2563EB);
}
