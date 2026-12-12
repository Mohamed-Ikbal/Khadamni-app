import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khadamni/features/authentication/data/models/user_role.dart';
import 'package:khadamni/features/authentication/data/session.dart';
import 'package:khadamni/features/profile/data/models/user_profile.dart';
import 'package:khadamni/features/profile/presentation/screens/profile_screen.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/mocks.dart';
import '../../../helpers/pump_app.dart';

void main() {
  late MockFilePickerService picker;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Session.instance.signIn(
      't',
      const UserProfile(
        id: 'u1',
        role: UserRole.jobSeeker,
        fullName: 'Amira Ben Salem',
        email: 'amira@example.com',
      ),
    );
    picker = MockFilePickerService();
  });

  tearDown(() async {
    await Session.instance.clear();
  });

  Future<void> tapChangePhoto(WidgetTester tester) async {
    await pumpApp(tester, Scaffold(body: ProfileScreen(picker: picker)));
    await tester.tap(find.text('Change photo'));
    await tester.pump();
    await tester.pump();
  }

  testWidgets('cancelling the picker shows nothing', (tester) async {
    when(() => picker.pickImage()).thenAnswer((_) async => null);
    await tapChangePhoto(tester);
    verify(() => picker.pickImage()).called(1);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('a 6 MB image is refused', (tester) async {
    when(() => picker.pickImage()).thenAnswer(
      (_) async => PlatformFile(
        name: 'big.png',
        size: 6 * 1024 * 1024,
        bytes: Uint8List(6 * 1024 * 1024),
      ),
    );
    await tapChangePhoto(tester);
    expect(find.text('Image is too large (max 5 MB).'), findsOneWidget);
  });

  testWidgets('a picker that throws shows the picker error', (tester) async {
    when(() => picker.pickImage()).thenThrow(Exception('no picker'));
    await tapChangePhoto(tester);
    expect(find.text('Could not open the image picker.'), findsOneWidget);
  });
}
