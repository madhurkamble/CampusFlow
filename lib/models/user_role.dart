import 'package:campus_flow/core/constants/app_routes.dart';
import 'package:flutter/material.dart';

/// User roles supported by CampusFlow role-based access control.
enum UserRole {
  student(
    key: 'student',
    label: 'Student',
    description: 'Submit complaints, track progress, and verify resolutions.',
    icon: Icons.school_outlined,
    homeRoute: AppRoutes.studentHome,
  ),
  staff(
    key: 'staff',
    label: 'Staff',
    description: 'Report campus issues and monitor resolution status.',
    icon: Icons.badge_outlined,
    homeRoute: AppRoutes.staffHome,
  ),
  technician(
    key: 'technician',
    label: 'Technician',
    description: 'Manage assigned work, add remarks, and upload proof.',
    icon: Icons.build_outlined,
    homeRoute: AppRoutes.technicianHome,
  ),
  departmentHead(
    key: 'department_head',
    label: 'Department Head',
    description: 'Monitor department workload, delays, and escalations.',
    icon: Icons.supervisor_account_outlined,
    homeRoute: AppRoutes.departmentHeadHome,
  ),
  admin(
    key: 'admin',
    label: 'Administrator',
    description:
        'Manage users, departments, AI priorities, and system settings.',
    icon: Icons.admin_panel_settings_outlined,
    homeRoute: AppRoutes.adminHome,
  );

  const UserRole({
    required this.key,
    required this.label,
    required this.description,
    required this.icon,
    required this.homeRoute,
  });

  final String key;
  final String label;
  final String description;
  final IconData icon;
  final String homeRoute;

  /// Only Student and Staff may self-register through public registration.
  /// Technician, Department Head, and Admin accounts are created by admins.
  static const List<UserRole> selfRegistrableRoles = [
    UserRole.student,
    UserRole.staff,
  ];

  /// Safely parses a Firestore role string into a [UserRole].
  static UserRole? tryParse(String? value) {
    if (value == null) return null;
    final normalized = value.trim().toLowerCase();
    for (final role in UserRole.values) {
      if (role.key == normalized) {
        return role;
      }
    }
    return null;
  }
}
