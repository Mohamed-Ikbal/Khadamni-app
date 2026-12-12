import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khadamni/core/widgets/offline_banner.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('English', (tester) async {
    await pumpApp(tester, const Scaffold(body: OfflineBanner()));
    expect(find.text("You're offline. Showing saved results."), findsOneWidget);
  });

  testWidgets('French', (tester) async {
    await pumpApp(tester, const Scaffold(body: OfflineBanner()), locale: const Locale('fr'));
    expect(
      find.text('Vous êtes hors ligne. Affichage des résultats enregistrés.'),
      findsOneWidget,
    );
  });

  testWidgets('Arabic', (tester) async {
    await pumpApp(tester, const Scaffold(body: OfflineBanner()), locale: const Locale('ar'));
    expect(find.text('أنت غير متصل بالإنترنت. يتم عرض النتائج المحفوظة.'), findsOneWidget);
  });
}
