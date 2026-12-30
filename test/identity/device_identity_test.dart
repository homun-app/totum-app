import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/identity/device_certificate.dart';
import 'package:totum_flutter/identity/device_identity.dart';
import 'package:totum_flutter/identity/device_key.dart';
import 'package:totum_flutter/identity/identity_exception.dart';
import 'package:totum_flutter/identity/validation.dart';

import '../support/identity_testing.dart';

void main() {
  late DeviceIdentity identity;

  setUp(() {
    identity = DeviceIdentity.generate(
      name: 'Telefono di prova',
      now: DateTime.utc(2026, 12, 12, 11, 0),
      random: Random(7),
    );
  });

  test('il record è canonico e torna identico', () {
    final json = identity.toJson();
    final restored = DeviceIdentity.fromJson(json);
    expect(restored.toJson(), json);
    expect(restored.publicKey, identity.publicKey);
    expect(isLowerHex(identity.certificateSha256, 64), isTrue);
    expect(
      identity.certificateSha256,
      encodeHex(sha256(identity.certificateDer)),
    );
    expect(identity.fingerprint, shortFingerprint(decodeHex(identity.publicKey)));
  });

  test('toString non espone la chiave privata', () {
    final text = identity.toString();
    expect(text, contains('Telefono di prova'));
    expect(text, contains(identity.fingerprint));
    expect(text, isNot(contains(base64.encode(identity.privateKeyDer))));
    expect(text, isNot(contains(identity.publicKey)));
  });

  test('un campo sconosciuto è rifiutato', () {
    final json = identity.toJson()..['extra'] = 1;
    expectIdentityError(
      () => DeviceIdentity.fromJson(json),
      IdentityErrorCode.unknownField,
    );
  });

  test('uno schema futuro è distinto da un valore invalido', () {
    final future = identity.toJson()..['schemaVersion'] = 2;
    expectIdentityError(
      () => DeviceIdentity.fromJson(future),
      IdentityErrorCode.unsupportedSchema,
    );
    final fractional = identity.toJson()..['schemaVersion'] = '1';
    expectIdentityError(
      () => DeviceIdentity.fromJson(fractional),
      IdentityErrorCode.invalidValue,
    );
  });

  test('chiave pubblica e privata incoerenti sono rifiutate', () {
    final json = identity.toJson()..['publicKey'] = otherCompressedPublicKey;
    expectIdentityError(
      () => DeviceIdentity.fromJson(json),
      IdentityErrorCode.identityMismatch,
    );
  });

  test('una chiave privata diversa è rifiutata', () {
    final other = DeviceIdentity.generate(random: Random(9));
    final json = identity.toJson()
      ..['privateKey'] = base64.encode(other.privateKeyDer);
    expectIdentityError(
      () => DeviceIdentity.fromJson(json),
      IdentityErrorCode.identityMismatch,
    );
  });

  test('un certificato diverso è rifiutato', () {
    final other = DeviceIdentity.generate(random: Random(11));
    final json = identity.toJson()
      ..['certificate'] = base64.encode(other.certificateDer);
    expectIdentityError(
      () => DeviceIdentity.fromJson(json),
      IdentityErrorCode.identityMismatch,
    );
  });

  test('un impronta del certificato alterata è rifiutata', () {
    final json = identity.toJson()..['certificateSha256'] = otherCertificateSha256;
    expectIdentityError(
      () => DeviceIdentity.fromJson(json),
      IdentityErrorCode.identityMismatch,
    );
  });

  test('un base64 non canonico è rifiutato', () {
    final json = identity.toJson()
      ..['privateKey'] = '${base64.encode(identity.privateKeyDer)}\n';
    expectIdentityError(
      () => DeviceIdentity.fromJson(json),
      IdentityErrorCode.invalidValue,
    );
  });

  test('nome e istante sono convalidati', () {
    expect(
      () => DeviceIdentity.generate(name: 'con\u0007controllo'),
      throwsArgumentError,
    );
    final badName = identity.toJson()..['name'] = 'con\u0007controllo';
    expectIdentityError(
      () => DeviceIdentity.fromJson(badName),
      IdentityErrorCode.invalidValue,
    );
    final badTime = identity.toJson()..['createdAtMs'] = 0;
    expectIdentityError(
      () => DeviceIdentity.fromJson(badTime),
      IdentityErrorCode.invalidValue,
    );
  });

  test('il certificato generato è coerente con il record', () {
    final parsed = ParsedCertificate.parse(identity.certificateDer);
    final derived = publicKeyFromCompressed(identity.publicKey);
    expect(parsed.uncompressedPoint, derived.Q!.getEncoded(false));
    expect(
      DeviceCertificate(identity.certificateDer).pem,
      identity.certificatePem,
    );
  });
}
