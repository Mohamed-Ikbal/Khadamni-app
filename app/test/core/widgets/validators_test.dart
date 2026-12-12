import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khadamni/core/widgets/labeled_text_field.dart';
import 'package:khadamni/l10n/app_localizations.dart';

void main() {
  final l = lookupAppLocalizations(const Locale('en'));

  group('Validators.required', () {
    final validate = Validators.required('Full name is required');

    test('empty, blank and null give the message', () {
      expect(validate(''), 'Full name is required');
      expect(validate('   '), 'Full name is required');
      expect(validate(null), 'Full name is required');
    });

    test('text is valid', () => expect(validate('Amira'), isNull));
  });

  group('Validators.email', () {
    final validate = Validators.email(l);

    test('required', () {
      expect(validate(''), 'Email address is required');
      expect(validate(null), 'Email address is required');
    });

    test('invalid', () {
      expect(validate('not-an-email'), 'Enter a valid email address');
      expect(validate('a@b'), 'Enter a valid email address');
    });

    test('valid, trimmed', () => expect(validate(' amira@example.com '), isNull));
  });

  group('Validators.password', () {
    final validate = Validators.password(l);

    test('required', () {
      expect(validate(''), 'Password is required');
      expect(validate(null), 'Password is required');
    });

    test('too short', () => expect(validate('1234567'), 'Use at least 8 characters'));

    test('valid', () => expect(validate('12345678'), isNull));
  });

  group('Validators.phone', () {
    final validate = Validators.phone(l);

    test('optional', () {
      expect(validate(''), isNull);
      expect(validate(null), isNull);
    });

    test('invalid', () => expect(validate('abc'), 'Enter a valid phone number'));

    test('valid', () => expect(validate('+216 12 345 678'), isNull));
  });

  test('validators use the language of the AppLocalizations they are given', () {
    final fr = lookupAppLocalizations(const Locale('fr'));
    expect(Validators.password(fr)(''), isNot('Password is required'));
  });
}
