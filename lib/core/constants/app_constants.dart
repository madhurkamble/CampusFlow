/// Application-wide constants, breakpoints, spacing, and radii for CampusFlow.
class AppConstants {
  AppConstants._();

  static const String appName = 'CampusFlow';
  static const String appTagline =
      'Smart College Operations & Complaint Management Platform';
  static const String nonEmergencyNotice =
      'CampusFlow is an operations and maintenance management platform, not an emergency response service.';
}

/// Standard Material 3 responsive breakpoints (in logical pixels).
class AppBreakpoints {
  AppBreakpoints._();

  static const double compactMaxWidth = 600;
  static const double mediumMaxWidth = 960;
  static const double maxContentWidth = 1120;
}

/// Consistent spacing scale used across layouts and widgets.
class AppSpacing {
  AppSpacing._();

  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
}

/// Consistent border radii across cards, inputs, and buttons.
class AppRadii {
  AppRadii._();

  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
}
