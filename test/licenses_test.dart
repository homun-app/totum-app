// Dall'app si leggono le licenze: gli avvisi di altri viaggiano con lei.

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/data/licenses.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('ogni testo registrato è nell\'app e non è vuoto', () async {
    LicenseRegistry.reset();
    registerLicenses();
    final found = <String, String>{};
    await for (final entry in LicenseRegistry.licenses) {
      found[entry.packages.single] = entry.paragraphs
          .map((paragraph) => paragraph.text)
          .join('\n');
    }
    expect(found.keys, licenseFiles.values.map((names) => names.single));
    expect(found.values.every((text) => text.length > 200), isTrue);
    expect(found['Android libraries'], contains('Google Play services'));
    expect(found['Rust libraries'], contains('iroh'));
  });

  test('nessun file di licenza resta fuori dalla pagina', () {
    final present = Directory('assets/licenses')
        .listSync()
        .map((file) => file.path);
    expect(licenseFiles.keys, containsAll(present));
  });

  test('il testo di AGPL sta dove Flutter lo raccoglie', () {
    expect(
      File('LICENSE').readAsStringSync(),
      contains('GNU AFFERO GENERAL PUBLIC LICENSE'),
    );
  });
}
