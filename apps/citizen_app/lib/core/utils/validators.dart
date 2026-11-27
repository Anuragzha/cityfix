/// Pure validation helpers for citizen auth, profile, and issue forms.
abstract final class CitizenValidators {
  static final RegExp _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
  static final RegExp _indianPhonePattern = RegExp(r'^(?:\+91)?[6-9]\d{9}$');
  static final RegExp _otpPattern = RegExp(r'^\d{6}$');
  static final RegExp _pinPattern = RegExp(r'^[1-8]\d{5}$');

  static String? requiredField(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  static String? email(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Email address is required';
    }
    if (!_emailPattern.hasMatch(trimmed)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  static String? optionalEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    if (!_emailPattern.hasMatch(trimmed)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  static String? indianPhone(String? value) {
    final normalized = (value ?? '').replaceAll(RegExp(r'[\s-]'), '');
    if (normalized.isEmpty) {
      return 'Indian mobile number is required';
    }
    if (!_indianPhonePattern.hasMatch(normalized)) {
      return 'Enter a valid 10-digit Indian mobile number';
    }
    return null;
  }

  static String? optionalIndianPhone(String? value) {
    final normalized = (value ?? '').replaceAll(RegExp(r'[\s-]'), '');
    if (normalized.isEmpty) return null;
    if (!_indianPhonePattern.hasMatch(normalized)) {
      return 'Enter a valid 10-digit Indian mobile number';
    }
    return null;
  }

  static String? password(String? value) {
    final text = value ?? '';
    if (text.isEmpty) {
      return 'Password is required';
    }
    if (text.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  static String? otpCode(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Enter the 6-digit verification code';
    }
    if (!_otpPattern.hasMatch(trimmed)) {
      return 'Verification code must be 6 digits';
    }
    return null;
  }

  static String? pinCode(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return '6-digit Indian PIN code is required';
    }
    if (!_pinPattern.hasMatch(trimmed)) {
      return 'Enter a valid 6-digit Indian PIN code (starts 1-8)';
    }
    return null;
  }
}
