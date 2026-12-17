import 'package:firebase_notes_application/core/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AuthValidators', () {
    test('validateFullName enforces non-empty and length bounds', () {
      expect(AuthValidators.validateFullName(''), isNotNull);
      expect(AuthValidators.validateFullName('   '), isNotNull);
      expect(AuthValidators.validateFullName('A'), isNotNull);
      expect(AuthValidators.validateFullName('Alex Rivera'), isNull);
    });

    test('validateEmail validates format accurately', () {
      expect(AuthValidators.validateEmail(''), isNotNull);
      expect(AuthValidators.validateEmail('not-an-email'), isNotNull);
      expect(AuthValidators.validateEmail('user@domain'), isNotNull);
      expect(AuthValidators.validateEmail('alex@noteflow.app'), isNull);
      expect(AuthValidators.validateEmail(' alex@noteflow.app '), isNull);
    });

    test('validateLoginPassword requires non-empty password', () {
      expect(AuthValidators.validateLoginPassword(''), isNotNull);
      expect(AuthValidators.validateLoginPassword('secret123'), isNull);
    });

    test('validateNewPassword requires 8+ chars with letters and numbers', () {
      expect(AuthValidators.validateNewPassword(''), isNotNull);
      expect(AuthValidators.validateNewPassword('abc123'), isNotNull);
      expect(AuthValidators.validateNewPassword('abcdefgh'), isNotNull);
      expect(AuthValidators.validateNewPassword('12345678'), isNotNull);
      expect(AuthValidators.validateNewPassword('NoteFlow8'), isNull);
    });

    test('validateConfirmPassword checks exact match', () {
      expect(
        AuthValidators.validateConfirmPassword('', 'NoteFlow8'),
        isNotNull,
      );
      expect(
        AuthValidators.validateConfirmPassword('NoteFlow9', 'NoteFlow8'),
        'Passwords do not match.',
      );
      expect(
        AuthValidators.validateConfirmPassword('NoteFlow8', 'NoteFlow8'),
        isNull,
      );
    });

    test('evaluatePasswordStrength returns expected tiers', () {
      expect(
        AuthValidators.evaluatePasswordStrength(''),
        PasswordStrength.empty,
      );
      expect(
        AuthValidators.evaluatePasswordStrength('short1'),
        PasswordStrength.weak,
      );
      expect(
        AuthValidators.evaluatePasswordStrength('password1'),
        PasswordStrength.weak,
      );
      expect(
        AuthValidators.evaluatePasswordStrength('Password1'),
        PasswordStrength.fair,
      );
      expect(
        AuthValidators.evaluatePasswordStrength('NoteFlow#2026'),
        PasswordStrength.strong,
      );
    });
  });
}
