import 'package:campus_flow/models/user_role.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// User profile stored in Cloud Firestore under `users/{uid}`.
class UserProfile {
  const UserProfile({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    this.phone = '',
    this.departmentId = '',
    this.profileImage = '',
    this.isActive = true,
    this.createdAt,
    this.updatedAt,
  });

  final String uid;
  final String name;
  final String email;
  final UserRole role;
  final String phone;
  final String departmentId;
  final String profileImage;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// Parses a Firestore `users/{uid}` document map into a [UserProfile].
  /// Throws a [FormatException] if required fields or `role` are invalid.
  factory UserProfile.fromMap(Map<String, dynamic> map, {required String uid}) {
    final rawRole = map['role'] as String?;
    final parsedRole = UserRole.tryParse(rawRole);
    if (parsedRole == null) {
      throw FormatException('Invalid or missing user role: $rawRole');
    }

    final email = (map['email'] as String?)?.trim() ?? '';
    if (email.isEmpty) {
      throw const FormatException('User profile is missing email.');
    }

    return UserProfile(
      uid: (map['uid'] as String?)?.trim().isNotEmpty == true
          ? (map['uid'] as String).trim()
          : uid,
      name: (map['name'] as String?)?.trim() ?? '',
      email: email,
      role: parsedRole,
      phone: (map['phone'] as String?)?.trim() ?? '',
      departmentId: (map['departmentId'] as String?)?.trim() ?? '',
      profileImage: (map['profileImage'] as String?)?.trim() ?? '',
      isActive: map['isActive'] as bool? ?? true,
      createdAt: _parseDateTime(map['createdAt']),
      updatedAt: _parseDateTime(map['updatedAt']),
    );
  }

  /// Serializes the profile to a plain map suitable for Firestore writes or tests.
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'uid': uid,
      'name': name,
      'email': email,
      'phone': phone,
      'role': role.key,
      'departmentId': departmentId,
      'profileImage': profileImage,
      'isActive': isActive,
      if (createdAt != null) 'createdAt': Timestamp.fromDate(createdAt!),
      if (updatedAt != null) 'updatedAt': Timestamp.fromDate(updatedAt!),
    };
  }

  UserProfile copyWith({
    String? uid,
    String? name,
    String? email,
    UserRole? role,
    String? phone,
    String? departmentId,
    String? profileImage,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserProfile(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      phone: phone ?? this.phone,
      departmentId: departmentId ?? this.departmentId,
      profileImage: profileImage ?? this.profileImage,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  static DateTime? _parseDateTime(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    return null;
  }
}
