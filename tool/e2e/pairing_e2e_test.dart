// Prova end-to-end: il client Dart vero (cerimonia SPAKE2+ e canale mTLS)
// contro un daemon vero, in un'istanza isolata avviata da tool/e2e/run.sh.
// Non fa parte della suite normale: senza TOTUM_E2E_ADMIN_SOCK si salta.
//
// Ripete i passi del proprietario: il Mac apre il pairing, il telefono legge
// il QR, il Mac conferma con i permessi predefiniti, il telefono si collega e
// deve poter vedere le sessioni senza altri passi.
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/pairing/flow.dart';
import 'package:totum_flutter/pairing/pairing_coordinator.dart';
import 'package:totum_flutter/pairing/pairing_transport.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/storage/device_identity_repository.dart';
import 'package:totum_flutter/transport/channel_transport.dart';

import '../../test/support/fake_secure_records.dart';
import 'admin_client.dart';

const String _phoneName = 'Pixel E2E';

/// I permessi che la conferma del pairing sul Mac propone di base.
const Map<String, Object?> _defaultGrants = {
  'maxClass': 'high',
  'destinations': ['hub'],
  'kinds': ['approval', 'input'],
  'actions': ['startSession'],
};

int _clock() => DateTime.now().millisecondsSinceEpoch;

Future<T> _until<T>(
  Future<T?> Function() probe, {
  Duration timeout = const Duration(seconds: 30),
  required String what,
}) async {
  final deadline = DateTime.now().add(timeout);
  while (true) {
    final value = await probe();
    if (value != null) return value;
    if (DateTime.now().isAfter(deadline)) {
      fail('non raggiunto entro ${timeout.inSeconds} s: $what');
    }
    await Future<void>.delayed(const Duration(milliseconds: 200));
  }
}

void main() {
  final adminSock = Platform.environment['TOTUM_E2E_ADMIN_SOCK'];
  final skip = adminSock == null ? 'TOTUM_E2E_ADMIN_SOCK assente: lancia tool/e2e/run.sh' : null;
  final admin = AdminClient(adminSock ?? '');
  final records = FakeSecureRecords();
  final repository = DeviceIdentityRepository(
    records: records,
    clock: DateTime.now,
    random: Random.secure(),
  );

  /// Una cerimonia completa: finestra aperta dal Mac, QR letto dal telefono,
  /// conferma sul Mac con [grants]. Torna l'id del controller.
  Future<String> pairOnce({Map<String, Object?> grants = _defaultGrants}) async {
    final opened = await admin.request('openPairing');
    expect(opened['type'], 'pairingOpened', reason: '$opened');
    final coordinator = PairingCoordinator(
      repository: repository,
      linkFactory: openTcpPairingLink,
      clock: _clock,
      deviceName: () async => _phoneName,
    );
    addTearDown(coordinator.dispose);
    await coordinator.startFromQr(opened['qr']! as String);
    expect(coordinator.startError, isNull, reason: '${coordinator.startError}');

    final pending = await _until(() async {
      final status = await admin.request('pairingStatus');
      final p = status['pending'];
      return p is Map<String, Object?> ? p : null;
    }, what: 'il Mac riceve la richiesta del telefono');
    expect(pending['name'], _phoneName,
        reason: 'il Mac deve mostrare il nome vero del telefono');

    final decision = await admin.request('pairingConfirm', {
      'pairingId': opened['pairingId'],
      'accepted': true,
      'grants': grants,
    });
    expect(decision['accepted'], isTrue, reason: '$decision');

    await _until(
      () async => (coordinator.flow?.isTerminal ?? false) ? true : null,
      what: 'il telefono chiude la cerimonia',
    );
    expect(coordinator.flow!.state, PairingFlowState.confirmed,
        reason: 'esito sul telefono: ${coordinator.flow!.state} '
            '${coordinator.persistenceError ?? ''}');
    return pending['controllerId']! as String;
  }

  Future<ChannelTransport> channel() async {
    final state = await repository.open();
    final identity = (state as DeviceIdentityReady).identity;
    final hub = (await repository.readHubs()).hubs.single;
    return ChannelTransport(record: hub, identity: identity);
  }

  Future<Map<String, Object?>> entry(String id) async =>
      (await admin.controllers()).firstWhere((c) => c['controllerId'] == id);

  late String firstId;

  test('S1 pairing confermato sul Mac: il telefono si associa col suo nome',
      () async {
    firstId = await pairOnce();
    final e = await entry(firstId);
    expect(e['name'], _phoneName);
    expect(e['state'], 'pending',
        reason: 'la voce resta in attesa fino al primo contatto');
    expect(e['destinations'], ['hub']);
    expect(e['kinds'], containsAll(<String>['approval', 'input']));
    expect(e['actions'], ['startSession']);
  }, skip: skip);

  test('S2 primo contatto: il telefono riceve i permessi, la voce diventa attiva',
      () async {
    final transport = await channel();
    addTearDown(transport.close);
    await transport.connect();
    final grants = transport.grants;
    expect(grants.destinations, contains('hub'),
        reason: 'senza destinazione il telefono non vede nessuna sessione');
    expect(grants.allowedKinds, isNotEmpty);
    expect(grants.actions, isNotEmpty);
    await _until(() async => (await entry(firstId))['state'] == 'active' ? true : null,
        what: 'la voce passa da pending ad active');
  }, skip: skip);

  test('S3 riconnessione: stessi permessi, nessun passo in più', () async {
    final transport = await channel();
    addTearDown(transport.close);
    await transport.connect();
    expect(transport.grants.destinations, contains('hub'));
    // Dopo il collegamento arriva lo stato delle sessioni (vuoto in questa
    // istanza): un rifiuto qui è il «non vedo nessuna sessione» del telefono.
    await transport.send(StreamOpenMessage(
      envelope: const Envelope(
        surface: ApiSurface.controller,
        version: ProtocolVersion.v1_0,
        id: 'e2e.open.1',
        type: 'streamOpen',
      ),
    ).toJson());
    final first = await transport.receive().timeout(const Duration(seconds: 5));
    expect(first, isNotNull);
    // ignore: avoid_print
    print('E2E primo frame dopo il collegamento: ${first!['type']}');
    expect(first['type'], isNot(anyOf('error', 'commandRejected')),
        reason: 'tipo ${first['type']}');
  }, skip: skip);

  test('S4 revoca dal Mac: il telefono non entra più', () async {
    final reply = await admin.request('revokeController', {'controllerId': firstId});
    expect(reply['type'], isNot('controllerError'), reason: '$reply');
    final transport = await channel();
    addTearDown(transport.close);
    Object? error;
    try {
      await transport.connect();
    } on Object catch (e) {
      error = e;
    }
    expect(error, isA<ChannelTransportException>(),
        reason: 'un telefono revocato non deve collegarsi');
  }, skip: skip);

  test('S5 «Dimentica» e nuovo pairing: chiave nuova, voce nuova attiva',
      () async {
    await repository.forgetHubsAndResetIdentity();
    final secondId = await pairOnce();
    expect(secondId, isNot(firstId));
    final transport = await channel();
    addTearDown(transport.close);
    await transport.connect();
    expect(transport.grants.destinations, contains('hub'));
    await _until(() async => (await entry(secondId))['state'] == 'active' ? true : null,
        what: 'la seconda voce diventa attiva');
  }, skip: skip);

  test('S6 pairing rifiutato sul Mac: il telefono lo sa e non salva nulla',
      () async {
    await repository.forgetHubsAndResetIdentity();
    final before = (await admin.controllers()).length;
    final opened = await admin.request('openPairing');
    final coordinator = PairingCoordinator(
      repository: repository,
      linkFactory: openTcpPairingLink,
      clock: _clock,
      deviceName: () async => _phoneName,
    );
    addTearDown(coordinator.dispose);
    await coordinator.startFromQr(opened['qr']! as String);
    await _until(() async {
      final s = await admin.request('pairingStatus');
      return s['pending'] is Map ? true : null;
    }, what: 'richiesta del telefono');
    await admin.request('pairingConfirm',
        {'pairingId': opened['pairingId'], 'accepted': false});
    await _until(
      () async => (coordinator.flow?.isTerminal ?? false) ? true : null,
      what: 'il telefono chiude la cerimonia',
    );
    expect(coordinator.flow!.state, isNot(PairingFlowState.confirmed));
    expect((await repository.readHubs()).hubs, isEmpty);
    expect((await admin.controllers()).length, before);
  }, skip: skip);
}
