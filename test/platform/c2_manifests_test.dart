import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../support/language_harness.dart';

String _read(String path) => File(path).readAsStringSync();

void main() {
  test('C2-P09: iOS dichiara l\'uso della rete locale per il canale', () {
    final plist = _read('ios/Runner/Info.plist');
    expect(plist, contains('<key>NSLocalNetworkUsageDescription</key>'));
    // In `Info.plist` la domanda è in inglese, la lingua di sviluppo; nelle
    // altre lingue sta in `<lingua>.lproj/InfoPlist.strings`, e le prova
    // `l10n_platform_test.dart`.
    expect(plist, contains('<string>${enL10n.permissionLocalNetwork}</string>'));
    expect(
      _read('ios/Runner/it.lproj/InfoPlist.strings'),
      contains('"${itL10n.permissionLocalNetwork}"'),
    );
  });

  test('C2-P09: Android chiede INTERNET e conserva il divieto di backup', () {
    final manifest = _read('android/app/src/main/AndroidManifest.xml');
    expect(
      manifest,
      contains(
        '<uses-permission android:name="android.permission.INTERNET"/>',
      ),
    );
    expect(manifest, contains('android:allowBackup="false"'));
  });

  test('C2-P09: il canale non aggiunge dipendenze di rete al client', () {
    final pubspec = _read('pubspec.yaml');
    final start = pubspec.indexOf('\ndependencies:');
    final end = pubspec.indexOf('\ndev_dependencies:');
    expect(start, isNonNegative);
    expect(end, greaterThan(start));
    final dependencies = pubspec.substring(start, end);
    for (final forbidden in const [
      'http:',
      'dio:',
      'web_socket_channel:',
      'grpc:',
    ]) {
      expect(
        dependencies,
        isNot(contains(forbidden)),
        reason: 'C2 usa il canale nativo dart:io, non $forbidden',
      );
    }
    // Il canale riusa il `pointycastle` già fissato dal pairing.
    expect(dependencies, contains('pointycastle: 4.0.0'));
  });
}
