/// Named route constants for CampusFlow navigation.
class AppRoutes {
  AppRoutes._();

  static const String home = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String designSystem = '/design-system';

  // Role-specific home destinations
  static const String studentHome = '/student';
  static const String staffHome = '/staff';
  static const String technicianHome = '/technician';
  static const String departmentHeadHome = '/department-head';
  static const String adminHome = '/admin';
}
