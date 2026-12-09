/// Reusable form validation helpers for authentication and profile forms.
class FormValidators {
  FormValidators._();

  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );

  static final RegExp _digitsRegex = RegExp(r'\d');

  /// Validates that a text field is not empty after trimming.
  static String? requiredField(
    String? value, {
    String fieldName = 'This field',
  }) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  /// Validates a user's full name (at least 2 non-space characters).
  static String? fullName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Full name is required';
    }
    if (trimmed.length < 2) {
      return 'Enter at least 2 characters';
    }
    return null;
  }

  /// Validates an email address format.
  static String? email(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Email address is required';
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  /// Validates a phone number (10 to 15 digits when provided or required).
  static String? phone(String? value, {bool isRequired = false}) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return isRequired ? 'Phone number is required' : null;
    }
    final digitsCount = _digitsRegex.allMatches(trimmed).length;
    if (digitsCount < 10 || digitsCount > 15) {
      return 'Enter a valid 10–15 digit phone number';
    }
    return null;
  }

  /// Validates password strength (minimum 6 characters for Firebase Auth).
  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  /// Validates that confirmation matches [originalPassword].
  static String? confirmPassword(String? value, String originalPassword) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    if (value != originalPassword) {
      return 'Passwords do not match';
    }
    return null;
  }
}
