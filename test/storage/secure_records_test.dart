import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/storage/secure_records.dart';

void main() {
  test('la custodia usa Keychain ThisDeviceOnly e non azzera su errore', () {
    final storage = defaultSecureStorage();
    expect(storage.iOptions.accessibility,
        KeychainAccessibility.unlocked_this_device);
    expect(storage.iOptions.toMap()['accessibility'], 'unlocked_this_device');
    expect(storage.aOptions.toMap()['resetOnError'], 'false');
  });
}
