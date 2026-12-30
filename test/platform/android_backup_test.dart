import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Android esclude identità e chiave dai backup', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    expect(manifest, contains('android:allowBackup="false"'));
  });
}
