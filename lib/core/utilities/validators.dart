import 'package:personal_vault/core/constants/app_constants.dart';

/// Input validators used across the app.
///
/// These return null on success or an error message string on failure,
/// compatible with Flutter's Form/TextFormField validation pattern.
abstract final class Validators {
  /// Validates a master password meets minimum requirements.
  static String? masterPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Master password is required';
    }
    if (value.length < AppConstants.minMasterPasswordLength) {
      return 'Password must be at least ${AppConstants.minMasterPasswordLength} characters';
    }
    if (value.length > AppConstants.maxMasterPasswordLength) {
      return 'Password must be less than ${AppConstants.maxMasterPasswordLength} characters';
    }
    // Check for at least some complexity
    final hasUpper = value.contains(RegExp('[A-Z]'));
    final hasLower = value.contains(RegExp('[a-z]'));
    final hasDigit = value.contains(RegExp('[0-9]'));
    final hasSpecial = value.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));

    final categories = [hasUpper, hasLower, hasDigit, hasSpecial]
        .where((b) => b)
        .length;

    if (categories < 3) {
      return 'Use at least 3 of: uppercase, lowercase, numbers, symbols';
    }
    return null;
  }

  /// Validates a folder name.
  static String? folderName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Folder name is required';
    }
    if (value.trim().length > AppConstants.maxFolderNameLength) {
      return 'Folder name is too long';
    }
    return null;
  }

  /// Validates a record title.
  static String? recordTitle(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Title is required';
    }
    if (value.trim().length > AppConstants.maxRecordTitleLength) {
      return 'Title is too long';
    }
    return null;
  }

  /// Validates an optional URL.
  static String? url(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final uri = Uri.tryParse(value.trim());
    if (uri == null || (!uri.hasScheme && !value.contains('.'))) {
      return 'Enter a valid URL';
    }
    return null;
  }

  /// Validates an optional email.
  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailRegex.hasMatch(value.trim())) {
      return 'Enter a valid email address';
    }
    return null;
  }

  /// Validates a tag name.
  static String? tagName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Tag name is required';
    }
    if (value.trim().length > AppConstants.maxTagNameLength) {
      return 'Tag name is too long';
    }
    return null;
  }
}
