import 'package:flutter_test/flutter_test.dart';
import 'package:khadamni/core/database/database_helper.dart';

void main() {
  test('creating a DatabaseHelper without a factory does not open or touch sqflite', () {
    expect(() => DatabaseHelper(), returnsNormally);
  });
}
