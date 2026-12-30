import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/identity/hub_record.dart';
import 'package:totum_flutter/identity/identity_exception.dart';

import '../support/identity_testing.dart';

HubRecord _record({bool withCertificate = true}) => HubRecord(
      hubPublicKey: otherCompressedPublicKey,
      certificateSha256: withCertificate ? otherCertificateSha256 : null,
      name: 'Mac di casa',
      addresses: const ['192.168.1.10:47100', 'totum.local:47100'],
      controllerId: '0123456789abcdef0123456789abcdef',
      pairingId: 'fedcba9876543210fedcba9876543210',
      pairedAtMs: 1765537200000,
    );

void main() {
  test('il record torna identico, con e senza impronta', () {
    for (final withCertificate in [true, false]) {
      final record = _record(withCertificate: withCertificate);
      final restored = HubRecord.fromJson(
        Map<String, Object?>.from(jsonDecode(jsonEncode(record.toJson())) as Map),
      );
      expect(restored.toJson(), record.toJson());
      expect(restored.addresses, record.addresses);
    }
  });

  test('il registro torna identico e conserva l ordine', () {
    final registry = HubsRegistry([
      _record(),
      HubRecord(
        hubPublicKey: '03${otherCompressedPublicKey.substring(2)}',
        name: 'Ufficio',
        addresses: const ['10.0.0.2:47100'],
        controllerId: '00112233445566778899aabbccddeeff',
        pairingId: 'ffeeddccbbaa99887766554433221100',
        pairedAtMs: 1765537300000,
      ),
    ]);
    final decoded = jsonDecode(jsonEncode(registry.toJson())) as Map;
    final restored = HubsRegistry.fromJson(Map<String, Object?>.from(decoded));
    expect(restored.toJson(), registry.toJson());
    expect(restored.hubs.length, 2);
  });

  test('due hub con la stessa chiave sono rifiutati', () {
    final json = HubsRegistry([_record()]).toJson();
    final hubs = json['hubs']! as List<Object?>;
    hubs.add((hubs.first as Map).cast<String, Object?>());
    expectIdentityError(
      () => HubsRegistry.fromJson(json),
      IdentityErrorCode.invalidValue,
    );
  });

  test('campi non previsti e schemi futuri sono rifiutati', () {
    final record = _record().toJson()..['extra'] = true;
    expectIdentityError(
      () => HubRecord.fromJson(record),
      IdentityErrorCode.unknownField,
    );
    final future = HubsRegistry.empty.toJson()..['schemaVersion'] = 2;
    expectIdentityError(
      () => HubsRegistry.fromJson(future),
      IdentityErrorCode.unsupportedSchema,
    );
  });

  test('indirizzi, identificativi e istante sono convalidati', () {
    final emptyAddresses = _record().toJson()..['addresses'] = <String>[];
    expectIdentityError(
      () => HubRecord.fromJson(emptyAddresses),
      IdentityErrorCode.invalidValue,
    );
    final controlAddress = _record().toJson()
      ..['addresses'] = <String>['host\nname'];
    expectIdentityError(
      () => HubRecord.fromJson(controlAddress),
      IdentityErrorCode.invalidValue,
    );
    final badController = _record().toJson()..['controllerId'] = 'zz';
    expectIdentityError(
      () => HubRecord.fromJson(badController),
      IdentityErrorCode.invalidValue,
    );
    final badPairing = _record().toJson()..['pairingId'] = '0123';
    expectIdentityError(
      () => HubRecord.fromJson(badPairing),
      IdentityErrorCode.invalidValue,
    );
    final badTime = _record().toJson()..['pairedAtMs'] = 0;
    expectIdentityError(
      () => HubRecord.fromJson(badTime),
      IdentityErrorCode.invalidValue,
    );
    final badCertificate = _record().toJson()..['certificateSha256'] = 'abc';
    expectIdentityError(
      () => HubRecord.fromJson(badCertificate),
      IdentityErrorCode.invalidValue,
    );
  });
}
