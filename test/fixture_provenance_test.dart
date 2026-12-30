import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';

const _manifestPath = 'test/fixtures/source.json';
const _vendoredRoot = 'test/fixtures';

void main() {
  test('le fixture vendute corrispondono al commit registrato del daemon', () {
    final manifest =
        jsonDecode(File(_manifestPath).readAsStringSync())
            as Map<String, dynamic>;

    expect(
      manifest['repository'],
      'https://github.com/homun-app/totum-daemon',
    );
    expect(manifest['commit'], matches(RegExp(r'^[0-9a-f]{40}$')));
    expect(manifest['root'], 'crates/totum-contract/tests/fixtures');

    final files = (manifest['files'] as Map<String, dynamic>).cast<String, String>();
    expect(files, isNotEmpty);

    final vendored = Directory(_vendoredRoot)
        .listSync(recursive: true)
        .whereType<File>()
        .map((file) => file.path.split(Platform.pathSeparator).join('/'))
        .where((path) => path != _manifestPath && path.endsWith('.json'))
        .map((path) => path.substring('$_vendoredRoot/'.length))
        .toSet();

    expect(
      vendored,
      equals(files.keys.toSet()),
      reason:
          'ogni fixture presente deve essere registrata in source.json e '
          'viceversa; usare tool/fixtures.dart sync per aggiornarle',
    );

    for (final entry in files.entries) {
      final bytes = File('$_vendoredRoot/${entry.key}').readAsBytesSync();
      expect(
        sha256.convert(bytes).toString(),
        entry.value,
        reason: '${entry.key} differisce dalla fixture del commit registrato',
      );
    }
  });
}
