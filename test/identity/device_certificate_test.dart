import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/identity/device_certificate.dart';
import 'package:totum_flutter/identity/device_key.dart';
import 'package:totum_flutter/identity/validation.dart';

void main() {
  late DeviceKey key;
  late DeviceCertificate certificate;

  setUp(() {
    key = generateDeviceKey();
    certificate = DeviceCertificate.create(
      privateKey: key.privateKey,
      publicKey: key.publicKey,
      name: 'Telefono di prova',
      serialNumber: BigInt.parse('0123456789abcdef', radix: 16),
      notBefore: DateTime.utc(2026, 12, 12, 10, 30),
    );
  });

  test('SPKI e firma coincidono con la chiave generata', () {
    final parsed = ParsedCertificate.parse(certificate.der);
    expect(parsed.uncompressedPoint, key.publicKey.Q!.getEncoded(false));
    expect(parsed.verify(key.publicKey), isTrue);
    expect(parsed.verify(generateDeviceKey().publicKey), isFalse);
  });

  test('il PEM è canonico e conserva i byte DER', () {
    final pem = certificate.pem;
    expect(pem, startsWith('-----BEGIN CERTIFICATE-----\n'));
    expect(pem, endsWith('-----END CERTIFICATE-----\n'));
    expect(DeviceCertificate.derFromPem(pem), certificate.der);
  });

  test('un PEM non valido è rifiutato', () {
    expect(
      () => DeviceCertificate.derFromPem('non un pem'),
      throwsFormatException,
    );
  });

  test('dart:io accetta certificato e chiave PKCS#8', () {
    expect(
      () => SecurityContext(withTrustedRoots: false)
        ..useCertificateChainBytes(utf8.encode(certificate.pem))
        ..usePrivateKeyBytes(utf8.encode(encodePem('PRIVATE KEY', key.pkcs8))),
      returnsNormally,
    );
  });
}
