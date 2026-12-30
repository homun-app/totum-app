// Ciò che Apple legge nel pacchetto, e che nessuna prova di schermo vede.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  String read(String path) => File(path).readAsStringSync();

  test('la dichiarazione sulla privacy nomina solo gli avvisi', () {
    final manifest = read('ios/Runner/PrivacyInfo.xcprivacy');
    expect(
      manifest,
      matches(RegExp(r'<key>NSPrivacyTracking</key>\s*<false/>')),
    );
    expect(
      manifest,
      matches(
        RegExp(
          // Soltanto l'indirizzo per gli avvisi con l'app chiusa (AD-155).
          r'<key>NSPrivacyCollectedDataTypes</key>\s*<array>\s*<dict>\s*'
          r'<key>NSPrivacyCollectedDataType</key>\s*'
          r'<string>NSPrivacyCollectedDataTypeDeviceID</string>\s*'
          r'<key>NSPrivacyCollectedDataTypeLinked</key>\s*<false/>\s*'
          r'<key>NSPrivacyCollectedDataTypeTracking</key>\s*<false/>\s*'
          r'<key>NSPrivacyCollectedDataTypePurposes</key>\s*<array>\s*'
          r'<string>NSPrivacyCollectedDataTypePurposeAppFunctionality</string>\s*'
          r'</array>\s*</dict>\s*</array>',
        ),
      ),
    );
    expect(
      read('ios/Runner.xcodeproj/project.pbxproj'),
      contains('/* PrivacyInfo.xcprivacy in Resources */,'),
    );
  });

  test('si parte solo da iPhone: un iPad aggiunto non si toglie più', () {
    final families = RegExp(r'TARGETED_DEVICE_FAMILY = ([^;]+);')
        .allMatches(read('ios/Runner.xcodeproj/project.pbxproj'))
        .map((match) => match.group(1))
        .toSet();
    expect(families, <String>{'1'});
  });

  test('il fuori casa ha la sua cartella e il suo componente', () {
    expect(
      read('ios/Runner/AppDelegate.swift'),
      contains('case "privateFolder":'),
    );
    expect(read('ios/Podfile'), contains("pod 'TotumTunnel'"));
  });
}
