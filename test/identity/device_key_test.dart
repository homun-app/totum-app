import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:pointycastle/asn1.dart';
import 'package:totum_flutter/identity/device_key.dart';
import 'package:totum_flutter/identity/identity_exception.dart';
import 'package:totum_flutter/identity/validation.dart';

import '../support/identity_testing.dart';

void main() {
  late DeviceKey key;

  setUp(() {
    key = generateDeviceKey();
  });

  test('PKCS#8 torna allo stesso scalare e allo stesso punto', () {
    final scalar = decodePkcs8(key.pkcs8);
    expect(scalar, key.privateKey.d);
    expect(
      compressPoint(publicKeyFromScalar(scalar).Q!),
      key.compressedPublicKey,
    );
  });

  test('la chiave compressa si decomprime nello stesso punto', () {
    final restored = publicKeyFromCompressed(key.compressedPublicKey);
    expect(compressPoint(restored.Q!), key.compressedPublicKey);
    expect(isCompressedPublicKey(key.compressedPublicKey), isTrue);
  });

  test('un punto compresso malformato è rifiutato', () {
    expectIdentityError(
      () => publicKeyFromCompressed('04${key.compressedPublicKey.substring(2)}'),
      IdentityErrorCode.invalidValue,
    );
    expectIdentityError(
      () => publicKeyFromCompressed('02abcd'),
      IdentityErrorCode.invalidValue,
    );
  });

  test('dati in eccesso dopo il PKCS#8 sono rifiutati', () {
    final extra = Uint8List.fromList([...key.pkcs8, 0x00]);
    expectIdentityError(
      () => decodePkcs8(extra),
      IdentityErrorCode.invalidValue,
    );
  });

  test('un documento vuoto non è interpretabile', () {
    expectIdentityError(
      () => decodePkcs8(Uint8List(0)),
      IdentityErrorCode.invalidValue,
    );
  });

  test('una curva diversa da P-256 è rifiutata', () {
    expectIdentityError(
      () => decodePkcs8(_pkcs8(curveOid: '1.2.840.10045.3.1.1')),
      IdentityErrorCode.invalidValue,
    );
  });

  test('uno scalare nullo è rifiutato', () {
    expectIdentityError(
      () => decodePkcs8(_pkcs8(scalar: Uint8List(32))),
      IdentityErrorCode.invalidValue,
    );
  });
}

Uint8List _pkcs8({
  String curveOid = '1.2.840.10045.3.1.7',
  Uint8List? scalar,
}) {
  final ec = ASN1Sequence(elements: [
    ASN1Integer.fromtInt(1),
    ASN1OctetString(octets: scalar ?? (Uint8List(32)..[31] = 1)),
  ]);
  final info = ASN1Sequence(elements: [
    ASN1Integer.fromtInt(0),
    ASN1Sequence(elements: [
      ASN1ObjectIdentifier.fromIdentifierString('1.2.840.10045.2.1'),
      ASN1ObjectIdentifier.fromIdentifierString(curveOid),
    ]),
    ASN1OctetString(octets: ec.encode()),
  ]);
  return info.encode();
}
