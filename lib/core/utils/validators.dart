/// Strength tiers for user password feedback during registration.
enum PasswordStrength { empty, weak, fair, strong }

/// Form validation helpers for NoteFlow authentication workflows.
abstract final class AuthValidators {
  static final RegExp _emailRegex = RegExp(
    r"^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9-]+(?:\.[a-zA-Z0-9-]+)+$",
  );

  static String? validateFullName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter your full name.';
    }
    if (trimmed.length < 2) {
      return 'Full name must be at least 2 characters.';
    }
    if (trimmed.length > 80) {
      return 'Full name must be 80 characters or fewer.';
    }
    return null;
  }

  static String? validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter your email address.';
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return 'Please enter a valid email address.';
    }
    return null;
  }

  static String? validateLoginPassword(String? value) {
    final raw = value ?? '';
    if (raw.isEmpty) {
      return 'Please enter your password.';
    }
    return null;
  }

  static String? validateNewPassword(String? value) {
    final raw = value ?? '';
    if (raw.isEmpty) {
      return 'Please enter a password.';
    }
    if (raw.length < 8) {
      return 'Password must be at least 8 characters.';
    }
    final hasLetter = RegExp(r'[A-Za-z]').hasMatch(raw);
    final hasDigit = RegExp(r'\d').hasMatch(raw);
    if (!hasLetter || !hasDigit) {
      return 'Include at least one letter and one number.';
    }
    return null;
  }

  static String? validateConfirmPassword(String? value, String original) {
    final raw = value ?? '';
    if (raw.isEmpty) {
      return 'Please confirm your password.';
    }
    if (raw != original) {
      return 'Passwords do not match.';
    }
    return null;
  }

  static PasswordStrength evaluatePasswordStrength(String password) {
    if (password.isEmpty) {
      return PasswordStrength.empty;
    }

    var score = 0;
    if (password.length >= 8) score++;
    if (password.length >= 12) score++;
    if (RegExp(r'[A-Z]').hasMatch(password) &&
        RegExp(r'[a-z]').hasMatch(password)) {
      score++;
    }
    if (RegExp(r'\d').hasMatch(password)) score++;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(password)) score++;

    if (password.length < 8 || score <= 2) {
      return PasswordStrength.weak;
    }
    if (score == 3) {
      return PasswordStrength.fair;
    }
    return PasswordStrength.strong;
  }
}

/// Validation helpers for creating and editing NoteFlow notes.
abstract final class NoteValidators {
  static String? validateTitle(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter a note title.';
    }
    if (trimmed.length > 120) {
      return 'Title must be 120 characters or fewer.';
    }
    return null;
  }

  static String? validateContent(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please write some content for your note.';
    }
    return null;
  }

  static String? validateOptionalImageUrl(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return null;
    }
    final uri = Uri.tryParse(trimmed);
    if (uri == null ||
        !uri.hasScheme ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.isEmpty) {
      return 'Enter a valid http:// or https:// image URL, or leave it blank.';
    }
    return null;
  }
}
