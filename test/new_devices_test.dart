// Un dispositivo nuovo associato al computer si annuncia sul telefono (AD-098).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/state/new_devices.dart';

import 'support/fake_secure_records.dart';
import 'support/home_harness.dart';
import 'support/scene.dart';

const _own = AssociatedDevice(id: 'aa11', name: 'Questo telefono');
const _known = AssociatedDevice(id: 'bb22', name: 'Tablet');
const _new = AssociatedDevice(id: 'cc33', name: 'Sconosciuto');

DevicesMessage _list(List<AssociatedDevice> devices) => DevicesMessage(
      envelope: sceneEnvelope(ProtocolMessageType.devices),
      devices: devices,
    );

void main() {
  test('l\'elenco si legge com\'è, e uno che inganna è rifiutato', () {
    final message = _list(const <AssociatedDevice>[
      _own,
      AssociatedDevice(id: 'dd44', name: 'Tolto', revoked: true),
    ]);
    final read = decodeProtocolDocument(message.toJson());
    expect((read as SupportedProtocolDocument).message, message);
    for (final devices in const <List<AssociatedDevice>>[
      [_own, _own],
      [AssociatedDevice(id: 'x', name: '')],
      [AssociatedDevice(id: 'x', name: 'Pixel\u202e8')],
    ]) {
      final document = <String, Object?>{
        ..._list(const <AssociatedDevice>[_own]).toJson(),
        'devices': [for (final device in devices) device.toJson()],
      };
      expect(
        () => decodeProtocolDocument(document),
        throwsA(isA<ProtocolDecodeException>()),
      );
    }
  });

  testWidgets('la prima volta non si annuncia nulla, poi chi si aggiunge sì, '
      'anche se si è già tolto', (tester) async {
    final scene = await Scene.open(tester);
    final transport = scene.hub.transport;
    transport.emitProtocolMessage(_list(const [_own, _known]));
    await settle(tester);
    expect(find.byKey(const Key('newDevice.notice')), findsNothing);

    transport.emitProtocolMessage(
      _list(const [
        _own,
        _known,
        AssociatedDevice(id: 'cc33', name: 'Sconosciuto', revoked: true),
      ]),
    );
    await settle(tester);
    expect(find.byKey(const Key('newDevice.notice')), findsOneWidget);
    expect(find.textContaining('Sconosciuto'), findsOneWidget);
    expect(find.textContaining('Tablet'), findsNothing);

    await press(tester, find.byKey(const Key('newDevice.known')));
    expect(find.byKey(const Key('newDevice.notice')), findsNothing);
    transport.emitProtocolMessage(_list(const [_own, _known, _new]));
    await settle(tester);
    expect(find.byKey(const Key('newDevice.notice')), findsNothing);
    await scene.close();
  });

  test('si ricorda da una volta all\'altra, senza nomi, e un\'altra '
      'associazione ricomincia', () async {
    final records = FakeSecureRecords();
    final store = CustodyKnownDevicesStore(records: records);
    Future<ProviderContainer> open() async => ProviderContainer(
          overrides: [knownDevicesStoreProvider.overrideWithValue(store)],
        );
    Future<List<String>> told(
      ProviderContainer container,
      List<AssociatedDevice> devices, {
      String own = 'aa11',
    }) async {
      container.read(newDevicesProvider.notifier).note(devices, own: own);
      await pumpEventQueue();
      return [for (final d in container.read(newDevicesProvider)) d.id];
    }

    final first = await open();
    expect(await told(first, const [_own, _known]), isEmpty);
    first.dispose();
    final second = await open();
    addTearDown(second.dispose);
    expect(await told(second, const [_own, _known, _new]), ['cc33']);
    expect((await store.load())!.ids, {'aa11', 'bb22'});
    expect(
      await records.read(knownDevicesRecordKey),
      isNot(contains('Tablet')),
    );
    expect(
      await told(second, const [_own, _known, _new], own: 'cc33'),
      isEmpty,
    );
  });
}
