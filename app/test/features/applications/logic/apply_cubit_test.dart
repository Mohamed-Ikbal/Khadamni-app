import 'dart:typed_data';

import 'package:bloc_test/bloc_test.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khadamni/core/services/api_client.dart';
import 'package:khadamni/features/applications/data/models/application.dart';
import 'package:khadamni/features/applications/logic/apply_cubit.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/mocks.dart';

PlatformFile _file(String name, {int? size, bool withBytes = true}) {
  final bytes = Uint8List(size ?? 10);
  return PlatformFile(
    name: name,
    size: size ?? 10,
    bytes: withBytes ? bytes : null,
  );
}

const _application = JobApplication(
  id: 'a1',
  opportunityId: 'op1',
  fullName: 'Amira',
  email: 'amira@example.com',
  coverMessage: 'Hello',
  cvFileName: 'cv.pdf',
  status: 'Pending',
);

void main() {
  late MockApplicationRepository repository;
  late MockFilePickerService picker;

  setUpAll(() {
    registerFallbackValue(UploadFile(name: 'x', bytes: Uint8List(0)));
  });

  setUp(() {
    repository = MockApplicationRepository();
    picker = MockFilePickerService();
  });

  ApplyCubit build() => ApplyCubit(opportunityId: 'op1', repository: repository, picker: picker);

  group('pickCv', () {
    test('asks the picker for pdf, doc and docx', () async {
      when(() => picker.pickFile(any())).thenAnswer((_) async => null);
      await build().pickCv();
      verify(() => picker.pickFile(['pdf', 'doc', 'docx'])).called(1);
    });

    blocTest<ApplyCubit, ApplyState>(
      'cancelling changes nothing',
      build: build,
      setUp: () => when(() => picker.pickFile(any())).thenAnswer((_) async => null),
      act: (cubit) async => expect(await cubit.pickCv(), isTrue),
      expect: () => <ApplyState>[],
    );

    blocTest<ApplyCubit, ApplyState>(
      'a valid PDF is kept',
      build: build,
      setUp: () => when(() => picker.pickFile(any())).thenAnswer((_) async => _file('cv.pdf')),
      act: (cubit) => cubit.pickCv(),
      verify: (cubit) {
        expect(cubit.state.cv?.name, 'cv.pdf');
        expect(cubit.state.cvError, isNull);
      },
    );

    blocTest<ApplyCubit, ApplyState>(
      'a file that is not pdf, doc or docx is rejected and the old CV is kept',
      build: build,
      setUp: () {
        final files = [_file('cv.pdf'), _file('virus.exe')];
        when(() => picker.pickFile(any())).thenAnswer((_) async => files.removeAt(0));
      },
      act: (cubit) async {
        await cubit.pickCv();
        await cubit.pickCv();
      },
      verify: (cubit) {
        expect(cubit.state.cvError, CvError.invalidType);
        expect(cubit.state.cv?.name, 'cv.pdf');
      },
    );

    blocTest<ApplyCubit, ApplyState>(
      'a 6 MB file is too large',
      build: build,
      setUp: () => when(() => picker.pickFile(any()))
          .thenAnswer((_) async => _file('cv.pdf', size: 6 * 1024 * 1024)),
      act: (cubit) => cubit.pickCv(),
      verify: (cubit) {
        expect(cubit.state.cvError, CvError.tooLarge);
        expect(cubit.state.cv, isNull);
      },
    );

    blocTest<ApplyCubit, ApplyState>(
      'a file without bytes is unreadable',
      build: build,
      setUp: () => when(() => picker.pickFile(any()))
          .thenAnswer((_) async => _file('cv.pdf', withBytes: false)),
      act: (cubit) => cubit.pickCv(),
      verify: (cubit) {
        expect(cubit.state.cvError, CvError.unreadable);
        expect(cubit.state.cv, isNull);
      },
    );

    test('returns false when the picker throws', () async {
      when(() => picker.pickFile(any())).thenThrow(Exception('no picker'));
      final cubit = build();
      expect(await cubit.pickCv(), isFalse);
      expect(cubit.state.cvError, isNull);
    });

    test('a good file clears an earlier error', () async {
      final files = [_file('a.exe'), _file('b.docx')];
      when(() => picker.pickFile(any())).thenAnswer((_) async => files.removeAt(0));
      final cubit = build();
      await cubit.pickCv();
      expect(cubit.state.cvError, CvError.invalidType);
      await cubit.pickCv();
      expect(cubit.state.cvError, isNull);
      expect(cubit.state.cv?.name, 'b.docx');
    });
  });

  test('removeCv clears the file and its error', () async {
    when(() => picker.pickFile(any())).thenAnswer((_) async => _file('cv.pdf'));
    final cubit = build();
    await cubit.pickCv();
    cubit.removeCv();
    expect(cubit.state.cv, isNull);
    expect(cubit.state.cvError, isNull);
  });

  group('submit', () {
    Future<String?> send(ApplyCubit cubit, {bool formValid = true}) => cubit.submit(
          formValid: formValid,
          fullName: ' Amira ',
          email: ' amira@example.com ',
          coverMessage: ' Hello ',
        );

    Future<ApplyCubit> withCv() async {
      when(() => picker.pickFile(any())).thenAnswer((_) async => _file('cv.pdf'));
      final cubit = build();
      await cubit.pickCv();
      return cubit;
    }

    test('without a CV: cvError is missing and nothing is sent', () async {
      final cubit = build();
      final result = await send(cubit);
      expect(result, ''); // '' = nothing to show; null would mean success
      expect(cubit.state.cvError, CvError.missing);
      verifyNever(() => repository.submit(
            opportunityId: any(named: 'opportunityId'),
            fullName: any(named: 'fullName'),
            email: any(named: 'email'),
            coverMessage: any(named: 'coverMessage'),
            cv: any(named: 'cv'),
          ));
    });

    test('with an invalid form nothing is sent', () async {
      final cubit = await withCv();
      final result = await send(cubit, formValid: false);
      expect(result, '');
      verifyNever(() => repository.submit(
            opportunityId: any(named: 'opportunityId'),
            fullName: any(named: 'fullName'),
            email: any(named: 'email'),
            coverMessage: any(named: 'coverMessage'),
            cv: any(named: 'cv'),
          ));
    });

    test('with a CV error showing nothing is sent', () async {
      final cubit = await withCv();
      when(() => picker.pickFile(any())).thenAnswer((_) async => _file('x.exe'));
      await cubit.pickCv();
      final result = await send(cubit);
      expect(result, '');
      verifyNever(() => repository.submit(
            opportunityId: any(named: 'opportunityId'),
            fullName: any(named: 'fullName'),
            email: any(named: 'email'),
            coverMessage: any(named: 'coverMessage'),
            cv: any(named: 'cv'),
          ));
    });

    test('success returns null, sends trimmed values and ends not submitting', () async {
      when(() => repository.submit(
            opportunityId: 'op1',
            fullName: 'Amira',
            email: 'amira@example.com',
            coverMessage: 'Hello',
            cv: any(named: 'cv'),
          )).thenAnswer((_) async => _application);
      final cubit = await withCv();
      expect(await send(cubit), isNull);
      expect(cubit.state.submitting, isFalse);
    });

    test('an API error returns its message', () async {
      when(() => repository.submit(
            opportunityId: any(named: 'opportunityId'),
            fullName: any(named: 'fullName'),
            email: any(named: 'email'),
            coverMessage: any(named: 'coverMessage'),
            cv: any(named: 'cv'),
          )).thenThrow(ApiException('You have already applied to this opportunity.'));
      final cubit = await withCv();
      expect(await send(cubit), 'You have already applied to this opportunity.');
      expect(cubit.state.submitting, isFalse);
    });
  });
}
