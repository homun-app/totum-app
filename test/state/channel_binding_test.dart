import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/identity/hub_record.dart';
import 'package:totum_flutter/state/channel_binding.dart';
import 'package:totum_flutter/storage/device_identity_repository.dart';

import '../support/fake_secure_records.dart';

DeviceIdentityRepository _repository(FakeSecureRecords records) =>
    DeviceIdentityRepository(records: records, random: Random(7));

HubRecord _record({String? pin}) => HubRecord(
      hubPublicKey: '02${'11' * 32}',
      certificateSha256: pin,
      name: 'Mac di prova',
      addresses: const ['192.168.1.10:47100'],
      controllerId: '00112233445566778899aabbccddeeff',
      pairingId: 'ffeeddccbbaa99887766554433221100',
      pairedAtMs: 1790000000000,
    );

Future<ChannelBinding?> _binding(DeviceIdentityRepository repository) {
  final container = ProviderContainer(
    overrides: [channelRepositoryProvider.overrideWithValue(repository)],
  );
  addTearDown(container.dispose);
  return container.read(hubBindingProvider.future);
}

void main() {
  test('C2-P06: un hub del pairing da QR, con pin, è collegabile', () async {
    final repository = _repository(FakeSecureRecords());
    await repository.initialize();
    await repository.writeHubs(HubsRegistry([_record(pin: 'ab' * 32)]));

    final binding = await _binding(repository);
    expect(binding, isNotNull);
    expect(binding!.record.addresses, ['192.168.1.10:47100']);
  });

  test('C2-P06: il record del percorso manuale, senza pin, non è collegabile',
      () async {
    final repository = _repository(FakeSecureRecords());
    await repository.initialize();
    await repository.writeHubs(HubsRegistry([_record()]));

    expect(await _binding(repository), isNull);
  });

  test('dopo un pairing scritto a runtime il binding in cache si invalida',
      () async {
    final repository = _repository(FakeSecureRecords());
    await repository.initialize();
    final container = ProviderContainer(
      overrides: [channelRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);

    expect(await container.read(hubBindingProvider.future), isNull);
    await repository.writeHubs(HubsRegistry([_record(pin: 'ab' * 32)]));
    container.invalidate(hubBindingProvider);

    expect(await container.read(hubBindingProvider.future), isNotNull);
  });

  test('C2-P06: una custodia illeggibile produce lo stato vuoto', () async {
    final records = FakeSecureRecords();
    final repository = _repository(records);
    await repository.initialize();
    records.values[DeviceIdentityRepository.hubsRecordKey] = '{registro';

    expect(await _binding(repository), isNull);
  });
}
