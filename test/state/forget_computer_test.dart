// «Dimentica questo computer»: la revoca che il telefono chiede al computer
// (il punto d'aggancio, oggi vuoto), l'azzeramento dell'identità e la custodia
// che resta pulita.

import 'dart:convert';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/identity/device_identity.dart';
import 'package:totum_flutter/identity/hub_record.dart';
import 'package:totum_flutter/state/channel_binding.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/storage/device_identity_repository.dart';
import 'package:totum_flutter/transport/channel_transport.dart' show ChannelCloseReason;
import 'package:totum_flutter/transport/hub_self_revoke.dart';

import '../support/fake_secure_records.dart';
import '../support/custody_channel.dart';
import '../support/home_harness.dart' show FailingChannel;

/// La revoca chiesta al computer, com'è andata davvero, quante volte.
final class _RevokeSpy implements HubSelfRevoke {
  int calls = 0;

  @override
  Future<HubSelfRevokeResult> revokeSelf() async {
    calls += 1;
    return HubSelfRevokeResult.unsupported;
  }
}

HubRecord _record() => HubRecord(
      hubPublicKey: '02${List<String>.filled(32, 'ab').join()}',
      certificateSha256: List<String>.filled(32, 'cd').join(),
      name: 'Mac di casa',
      addresses: const <String>['192.168.1.10:7777'],
      controllerId: '00112233445566778899aabbccddeeff',
      pairingId: 'ffeeddccbbaa99887766554433221100',
      pairedAtMs: 1790000000000,
    );

/// Una custodia con un telefono associato a un computer.
FakeSecureRecords _pairedRecords(DeviceIdentity identity) => FakeSecureRecords()
  ..values[DeviceIdentityRepository.deviceRecordKey] =
      jsonEncode(identity.toJson())
  ..values[DeviceIdentityRepository.hubsRecordKey] =
      jsonEncode(HubsRegistry(<HubRecord>[_record()]).toJson());

Future<void> _waitFor(
  ProviderContainer container,
  bool Function(TotumState) predicate,
  String because,
) async {
  final watch = Stopwatch()..start();
  while (!predicate(container.read(totumProvider))) {
    if (watch.elapsed > const Duration(seconds: 8)) {
      fail('condizione non raggiunta ($because): '
          'stato=${container.read(totumProvider).connectionState}');
    }
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
}

void main() {
  test('col canale aperto chiede la revoca, poi dimentica il computer e cambia identità',
      () async {
    final identity = DeviceIdentity.generate(random: Random(17));
    final records = _pairedRecords(identity);
    final repository =
        DeviceIdentityRepository(records: records, random: Random(21));
    final revoke = _RevokeSpy();
    final channel = CustodyChannel(repository);
    final container = ProviderContainer(
      overrides: <Override>[
        totumTransportProvider.overrideWithValue(channel),
        channelRepositoryProvider.overrideWithValue(repository),
        hubSelfRevokeProvider.overrideWithValue(revoke),
      ],
    );
    addTearDown(container.dispose);
    container.read(totumProvider);
    await _waitFor(
      container,
      (st) => st.connectionState == ConnectionLifecycleState.streaming,
      'stream aperto',
    );
    expect(revoke.calls, 0);

    await container.read(totumProvider.notifier).forgetComputer();

    // Il computer è stato pregato di revocare questo telefono.
    expect(revoke.calls, 1);
    // La custodia contiene soltanto i record nuovi: identità con una chiave
    // nuova, e nessun computer.
    final custody = await repository.open();
    expect(custody, isA<DeviceIdentityReady>());
    final fresh = (custody as DeviceIdentityReady).identity;
    expect(fresh.publicKey, isNot(identity.publicKey));
    expect((await repository.readHubs()).hubs, isEmpty);
    expect(records.values.keys, <String>[
      DeviceIdentityRepository.deviceRecordKey,
    ]);
    // L'app è tornata al benvenuto: nessuna sessione, nessun computer.
    final state = container.read(totumProvider);
    expect(state.sessions, isEmpty);
    expect(state.connectionState, ConnectionLifecycleState.disconnected);
    expect(channel.isConnected, isFalse);
    expect(await container.read(custodyProvider.future), isA<CustodyEmpty>());
    expect(await container.read(hubBindingProvider.future), isNull);
  });

  test('col canale chiuso non chiede la revoca: il computer non si raggiunge',
      () async {
    final identity = DeviceIdentity.generate(random: Random(5));
    final records = _pairedRecords(identity);
    final repository =
        DeviceIdentityRepository(records: records, random: Random(8));
    final revoke = _RevokeSpy();
    final container = ProviderContainer(
      overrides: <Override>[
        totumTransportProvider.overrideWithValue(
          FailingChannel(ChannelCloseReason.connectionFailed),
        ),
        channelRepositoryProvider.overrideWithValue(repository),
        hubSelfRevokeProvider.overrideWithValue(revoke),
      ],
    );
    addTearDown(container.dispose);
    container.read(totumProvider);

    await container.read(totumProvider.notifier).forgetComputer();

    expect(revoke.calls, 0);
    final custody = await repository.open();
    expect(custody, isA<DeviceIdentityReady>());
    expect(
      (custody as DeviceIdentityReady).identity.publicKey,
      isNot(identity.publicKey),
    );
    expect(
      records.values.containsKey(DeviceIdentityRepository.hubsRecordKey),
      isFalse,
    );
  });
}
