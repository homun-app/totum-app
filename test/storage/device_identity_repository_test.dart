import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/identity/hub_record.dart';
import 'package:totum_flutter/identity/identity_exception.dart';
import 'package:totum_flutter/storage/device_identity_repository.dart';

import '../support/fake_secure_records.dart';
import '../support/identity_testing.dart';

HubRecord _hubRecord() => const HubRecord(
      hubPublicKey: otherCompressedPublicKey,
      certificateSha256: otherCertificateSha256,
      name: 'Mac di casa',
      addresses: ['192.168.1.10:47100'],
      controllerId: '0123456789abcdef0123456789abcdef',
      pairingId: 'fedcba9876543210fedcba9876543210',
      pairedAtMs: 1765537200000,
    );

void main() {
  late FakeSecureRecords records;
  late DeviceIdentityRepository repository;

  setUp(() {
    records = FakeSecureRecords();
    repository = DeviceIdentityRepository(
      records: records,
      clock: () => DateTime.utc(2026, 12, 12, 12),
      random: Random(13),
    );
  });

  test('prima esecuzione: nessuna scrittura finché non si inizializza', () async {
    final state = await repository.open();
    expect(state, isA<DeviceIdentityNotInitialized>());
    expect(records.writes, 0);

    final identity = await repository.initialize();
    expect(records.writes, 1);
    expect(records.values.keys, [DeviceIdentityRepository.deviceRecordKey]);
    expect(identity.name, 'Totum Controller');
    expect(identity.createdAtMs, DateTime.utc(2026, 12, 12, 12).millisecondsSinceEpoch);
  });

  test('al secondo avvio l identità è la stessa e non si riscrive', () async {
    final first = await repository.initialize();
    final state = await repository.open();
    expect(state, isA<DeviceIdentityReady>());
    expect((state as DeviceIdentityReady).identity.publicKey, first.publicKey);

    final second = await repository.initialize();
    expect(second.publicKey, first.publicKey);
    expect(records.writes, 1);
  });

  test('associazioni senza identità sono uno stato perso senza scritture', () async {
    records.values[DeviceIdentityRepository.hubsRecordKey] =
        jsonEncode(HubsRegistry([_hubRecord()]).toJson());

    final state = await repository.open();
    expect(state, isA<DeviceIdentityLost>());
    expect((state as DeviceIdentityLost).hubs.hubs.single.name, 'Mac di casa');

    await expectLater(
      repository.initialize(),
      throwsA(
        isA<IdentityException>().having(
          (error) => error.code,
          'code',
          IdentityErrorCode.identityLost,
        ),
      ),
    );
    expect(records.writes, 0);
    expect(records.deletes, 0);
    expect(records.values, contains(DeviceIdentityRepository.hubsRecordKey));
  });

  test('l azzeramento esplicito rimuove i pin e crea una nuova identità', () async {
    records.values[DeviceIdentityRepository.hubsRecordKey] =
        jsonEncode(HubsRegistry([_hubRecord()]).toJson());
    expect(await repository.open(), isA<DeviceIdentityLost>());

    final identity = await repository.resetLostIdentity();
    expect(identity.publicKey, isNotEmpty);
    expect(records.deletes, 1);
    expect(records.writes, 1);
    expect(records.values, isNot(contains(DeviceIdentityRepository.hubsRecordKey)));
    final state = await repository.open();
    expect(state, isA<DeviceIdentityReady>());
    expect(
      (state as DeviceIdentityReady).identity.publicKey,
      identity.publicKey,
    );
  });

  test('«Dimentica questo computer» dimentica anche l\'identità: chiave nuova e custodia pulita',
      () async {
    final before = await repository.initialize();
    await repository.writeHubs(HubsRegistry(<HubRecord>[_hubRecord()]));
    final writesBefore = records.writes;
    final deletesBefore = records.deletes;

    final after = await repository.forgetHubsAndResetIdentity();

    // La chiave è nuova: la voce rimasta sul computer, con quella vecchia,
    // non ferma l'associazione successiva.
    expect(after.publicKey, isNot(before.publicKey));
    expect(after.certificateSha256, isNot(before.certificateSha256));
    expect(after.fingerprint, isNot(before.fingerprint));
    // La custodia contiene soltanto i record nuovi: l'identità nuova, e
    // nessun computer.
    expect(records.values.keys, <String>[
      DeviceIdentityRepository.deviceRecordKey,
    ]);
    final stored = await repository.open();
    expect(stored, isA<DeviceIdentityReady>());
    expect(
      (stored as DeviceIdentityReady).identity.publicKey,
      after.publicKey,
    );
    expect((await repository.readHubs()).hubs, isEmpty);
    expect(records.deletes, deletesBefore + 2);
    expect(records.writes, writesBefore + 1);
  });

  test('con un identità valida l azzeramento non distrugge nulla', () async {
    final identity = await repository.initialize();
    final again = await repository.resetLostIdentity();
    expect(again.publicKey, identity.publicKey);
    expect(records.writes, 1);
    expect(records.deletes, 0);
  });

  test('un record corrotto è un errore tipizzato senza scritture', () async {
    records.values[DeviceIdentityRepository.deviceRecordKey] = '{';
    await expectLater(
      repository.open(),
      throwsA(
        isA<IdentityException>().having(
          (error) => error.code,
          'code',
          IdentityErrorCode.malformedDocument,
        ),
      ),
    );
    expect(records.writes, 0);
  });

  test('uno schema futuro è un errore tipizzato', () async {
    records.values[DeviceIdentityRepository.deviceRecordKey] =
        jsonEncode({'schemaVersion': 2});
    await expectLater(
      repository.open(),
      throwsA(
        isA<IdentityException>().having(
          (error) => error.code,
          'code',
          IdentityErrorCode.unsupportedSchema,
        ),
      ),
    );
  });

  test('un registro corrotto interrompe l apertura', () async {
    records.values[DeviceIdentityRepository.hubsRecordKey] = 'null';
    await expectLater(
      repository.open(),
      throwsA(
        isA<IdentityException>().having(
          (error) => error.code,
          'code',
          IdentityErrorCode.malformedDocument,
        ),
      ),
    );
  });

  test('le associazioni si leggono e si scrivono in forma canonica', () async {
    expect((await repository.readHubs()).hubs, isEmpty);
    final registry = HubsRegistry([_hubRecord()]);
    await repository.writeHubs(registry);
    expect(records.writes, 1);
    expect((await repository.readHubs()).toJson(), registry.toJson());
  });
}
