import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khadamni/core/widgets/state_views.dart';
import 'package:khadamni/l10n/app_localizations.dart';
import 'package:khadamni/l10n/locale_resolution.dart';

import '../helpers/pump_app.dart';

Map<String, dynamic> _arb(String lang) =>
    jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync()) as Map<String, dynamic>;

Set<String> _keys(Map<String, dynamic> arb) => arb.keys.where((k) => !k.startsWith('@')).toSet();

Set<String> _placeholders(Map<String, dynamic> arb, String key) {
  final meta = arb['@$key'] as Map<String, dynamic>?;
  final placeholders = meta?['placeholders'] as Map<String, dynamic>?;
  return placeholders?.keys.toSet() ?? <String>{};
}

void main() {
  group('ARB files', () {
    final en = _arb('en');

    for (final lang in ['fr', 'ar']) {
      test('$lang has the same keys as en', () {
        expect(_keys(_arb(lang)), _keys(en));
      });

      test('$lang has the same placeholders as en', () {
        final other = _arb(lang);
        for (final key in _keys(en)) {
          expect(_placeholders(other, key), _placeholders(en, key), reason: key);
        }
      });
    }

    test('no value is empty', () {
      for (final lang in ['en', 'fr', 'ar']) {
        final arb = _arb(lang);
        for (final key in _keys(arb)) {
          expect((arb[key] as String).trim(), isNotEmpty, reason: '$lang/$key');
        }
      }
    });
  });

  test('English "is required" messages are the original texts', () {
    final en = lookupAppLocalizations(const Locale('en'));
    expect(en.fullNameRequired, 'Full name is required');
    expect(en.companyNameRequired, 'Company name is required');
    expect(en.titleRequired, 'Title is required');
    expect(en.locationRequired, 'Location is required');
    expect(en.descriptionRequired, 'Description is required');
    expect(en.requiredSkillsRequired, 'Required skills is required');
  });

  group('resolveAppLocale', () {
    const supported = [Locale('en'), Locale('fr'), Locale('ar')];

    test('fr_FR -> fr', () {
      expect(resolveAppLocale([const Locale('fr', 'FR')], supported), const Locale('fr'));
    });

    test('ar_TN -> ar', () {
      expect(resolveAppLocale([const Locale('ar', 'TN')], supported), const Locale('ar'));
    });

    test('de_DE -> en', () {
      expect(resolveAppLocale([const Locale('de', 'DE')], supported), const Locale('en'));
    });

    test('null -> en', () {
      expect(resolveAppLocale(null, supported), const Locale('en'));
    });

    test('skips unsupported locales and uses the first supported one', () {
      final result = resolveAppLocale([const Locale('de'), const Locale('fr')], supported);
      expect(result, const Locale('fr'));
    });
  });

  group('ErrorView translations', () {
    testWidgets('English', (tester) async {
      await pumpApp(tester, ErrorView(message: 'Oops', onRetry: () {}));
      expect(find.text('Try again'), findsOneWidget);
    });

    testWidgets('French', (tester) async {
      await pumpApp(tester, ErrorView(message: 'Oops', onRetry: () {}), locale: const Locale('fr'));
      expect(find.text('Réessayer'), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
    });
  });
}
