import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/identity/device_identity.dart';
import 'package:totum_flutter/identity/device_key.dart';
import 'package:totum_flutter/identity/hub_record.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/transport/channel_transport.dart';
import 'package:totum_flutter/transport/totum_transport.dart';

import 'support/fake_hub.dart';
import 'support/test_pki.dart';

DeviceIdentity _identity(TestPki pki) {
  final key = pki.newKey();
  final certificate = pki.issueClient(key);
  return DeviceIdentity(
    privateKeyDer: key.pkcs8,
    publicKey: key.compressed,
    certificateDer: certificate,
    certificateSha256: certificateSha256(certificate),
    name: DeviceIdentity.defaultName,
    createdAtMs: 1790000000000,
  );
}

ChannelTransport _transport(HubRecord record, DeviceIdentity identity) =>
    ChannelTransport(
      record: record,
      identity: identity,
      connectTimeout: const Duration(seconds: 2),
      exchangeTimeout: const Duration(seconds: 2),
    );

Matcher _closesWith(ChannelCloseReason reason) => throwsA(
      isA<ChannelTransportException>()
          .having((error) => error.reason, 'reason', reason),
    );

Map<String, Object?> _welcomeWith(
  String key,
  Object? value,
) =>
    <String, Object?>{...FakeHub.defaultWelcome(), key: value};

Map<String, Object?> _welcomeWithGrants(Map<String, Object?> grants) =>
    <String, Object?>{...FakeHub.defaultWelcome(), 'grants': grants};

Map<String, Object?> _defaultGrantsWith(String key, Object? value) =>
    <String, Object?>{
      ...(FakeHub.defaultWelcome()['grants']! as Map<String, Object?>),
      key: value,
    };

void main() {
  test('C2-P02: il pin esatto completa handshake e prima consegna', () async {
    final pki = TestPki();
    final hub = await FakeHub.start(pki: pki);
    addTearDown(hub.close);

    final transport = _transport(hub.record(), _identity(pki));
    await transport.connect();

    expect(transport.isConnected, isTrue);
    expect(transport.grantRevision, 3);
    expect(transport.firstDelivery, isFalse);
    expect(transport.grants.maxClass, RiskClass.medium);
    expect(transport.grants.destinations, {'hub', 'project:p1'});
    expect(transport.grants.allowedKinds, {
      RequestKind.approval,
      RequestKind.input,
    });
    expect(hub.received, [
      <String, Object?>{'schemaVersion': 1, 'type': 'welcomeAck'},
    ]);

    await transport.close();
    expect(transport.isConnected, isFalse);
    await expectLater(
      transport.send(<String, Object?>{'schemaVersion': 1, 'type': 'noop'}),
      throwsA(isA<NotConnectedException>()),
    );
  });

  test(
    'AD-059: un welcome con grants.actions completa l\'handshake e arriva ai '
    'grant',
    () async {
    // Il daemon scrive `actions` soltanto per un controller che ha l'azione
    // (N2): il client deve leggerlo invece di rifiutare il campo.
    final pki = TestPki();
    final hub = await FakeHub.start(
      pki: pki,
      welcome: _welcomeWithGrants(
        _defaultGrantsWith('actions', <Object?>['startSession']),
      ),
    );
    addTearDown(hub.close);

    final transport = _transport(hub.record(), _identity(pki));
    await transport.connect();

    expect(transport.isConnected, isTrue);
    expect(transport.grants.actions, {ControllerAction.startSession});
    expect(
      transport.grants.canStartSession,
      isFalse,
      reason: 'il grant di prova ha classe medium',
    );
    expect(transport.grants.destinations, {'hub', 'project:p1'});
    expect(transport.controllerId, '00112233445566778899aabbccddeeff');
    expect(hub.received, [
      <String, Object?>{'schemaVersion': 1, 'type': 'welcomeAck'},
    ]);
    await transport.close();
    expect(transport.controllerId, '00112233445566778899aabbccddeeff');
  });

  test(
    'AD-059: un\'azione che il client non conosce non chiude il canale',
    () async {
      final pki = TestPki();
      final hub = await FakeHub.start(
        pki: pki,
        welcome: _welcomeWithGrants(
          _defaultGrantsWith('actions', <Object?>['futureAction']),
        ),
      );
      addTearDown(hub.close);

      final transport = _transport(hub.record(), _identity(pki));
      await transport.connect();
      expect(transport.grants.actions, isEmpty);
      await transport.close();
    },
  );

  test('C2-P02: un indirizzo con handshake fallito non blocca il successivo',
      () async {
    final pki = TestPki();
    final hub = await FakeHub.start(pki: pki);
    addTearDown(hub.close);

    final broken = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final accepted = <Socket>[];
    broken.listen((socket) {
      accepted.add(socket);
      socket.add('non-tls\n'.codeUnits);
    });
    addTearDown(() async {
      for (final socket in accepted) {
        socket.destroy();
      }
      await broken.close();
    });

    final base = hub.record();
    final record = HubRecord(
      hubPublicKey: base.hubPublicKey,
      certificateSha256: base.certificateSha256,
      name: base.name,
      addresses: <String>['127.0.0.1:${broken.port}', hub.address],
      controllerId: base.controllerId,
      pairingId: base.pairingId,
      pairedAtMs: base.pairedAtMs,
    );
    final transport = _transport(record, _identity(pki));
    await transport.connect();

    expect(transport.isConnected, isTrue);
    await transport.close();
  });

  test('C2-P02: pin diverso chiude con pinMismatch senza byte applicativi',
      () async {
    final pki = TestPki();
    final hub = await FakeHub.start(pki: pki);
    addTearDown(hub.close);

    final transport = _transport(hub.record(pin: '0' * 64), _identity(pki));
    await expectLater(
      transport.connect(),
      _closesWith(ChannelCloseReason.pinMismatch),
    );
    expect(hub.received, isEmpty);
    expect(hub.clientPoints, isEmpty);
  });

  test('C2-P02: il certificato di un altro hub chiude con pinMismatch',
      () async {
    final pki = TestPki();
    final hub = await FakeHub.start(pki: pki);
    addTearDown(hub.close);

    final otherPki = TestPki(seed: 99);
    final otherPin = certificateSha256(
      otherPki.issueServer(otherPki.newKey()),
    );
    final transport = _transport(hub.record(pin: otherPin), _identity(pki));
    await expectLater(
      transport.connect(),
      _closesWith(ChannelCloseReason.pinMismatch),
    );
    expect(hub.received, isEmpty);
  });

  group('AD-101: più indirizzi per lo stesso computer', () {
    HubRecord at(FakeHub hub, List<String> addresses) => HubRecord.fromJson(
          <String, Object?>{...hub.record().toJson(), 'addresses': addresses},
        );

    test('un indirizzo che tace non fa aspettare gli altri', () async {
      final pki = TestPki();
      final hub = await FakeHub.start(pki: pki);
      addTearDown(hub.close);
      // Accetta e non dice nulla, come un altro apparecchio in un'altra rete.
      final mute = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(mute.close);
      final transport = _transport(
        at(hub, <String>['127.0.0.1:${mute.port}', hub.address]),
        _identity(pki),
      );
      final watch = Stopwatch()..start();
      await transport.connect();
      expect(watch.elapsed, lessThan(const Duration(milliseconds: 1500)));
      expect(transport.isConnected, isTrue);
      await transport.close();
    });

    test('un altro computer allo stesso indirizzo non ferma la ricerca',
        () async {
      final pki = TestPki();
      final hub = await FakeHub.start(pki: pki);
      final other = await FakeHub.start(pki: TestPki(seed: 99));
      addTearDown(hub.close);
      addTearDown(other.close);
      final transport = _transport(
        at(hub, <String>[other.address, hub.address]),
        _identity(pki),
      );
      await transport.connect();
      expect(transport.isConnected, isTrue);
      expect(other.received, isEmpty);
      expect(other.clientPoints, isEmpty);
      await transport.close();

      // Se il computer non è da nessuna parte, si dice chi ha risposto.
      final lost = _transport(
        at(hub, <String>[other.address, '127.0.0.1:1024']),
        _identity(pki),
      );
      await expectLater(
        lost.connect(),
        _closesWith(ChannelCloseReason.pinMismatch),
      );
    });

    test('chi chiude mentre si cerca non resta collegato', () async {
      final pki = TestPki();
      final hub = await FakeHub.start(pki: pki);
      addTearDown(hub.close);
      final transport = _transport(hub.record(), _identity(pki));
      final connecting = expectLater(
        transport.connect(),
        throwsA(isA<ChannelTransportException>()),
      );
      await transport.close();
      await connecting;
      expect(transport.isConnected, isFalse);
    });
  });

  test('C2-P02: l\'errore di pin non espone indirizzi né impronte', () async {
    final pki = TestPki();
    final hub = await FakeHub.start(pki: pki);
    addTearDown(hub.close);

    final pin = '0' * 64;
    final transport = _transport(hub.record(pin: pin), _identity(pki));
    try {
      await transport.connect();
      fail('la connessione doveva fallire');
    } on ChannelTransportException catch (error) {
      expect(error.toString(), isNot(contains('127.0.0.1')));
      expect(error.toString(), isNot(contains('${hub.port}')));
      expect(error.toString(), isNot(contains(pin)));
    }
  });

  test('C2-P03: il certificato presentato è quello della custodia C1',
      () async {
    final pki = TestPki();
    final hub = await FakeHub.start(pki: pki);
    addTearDown(hub.close);

    final identity = _identity(pki);
    final transport = _transport(hub.record(), identity);
    await transport.connect();

    expect(hub.clientPoints, hasLength(1));
    final expected =
        ParsedCertificate.parse(identity.certificateDer).uncompressedPoint;
    expect(hub.clientPoints.single, expected);

    await transport.close();
  });

  test('C2-P03: una chiave fuori dalla CA è rifiutata dall\'hub', () async {
    final pki = TestPki();
    final hub = await FakeHub.start(pki: pki);
    addTearDown(hub.close);

    final foreign = DeviceIdentity.generate();
    final transport = _transport(hub.record(), foreign);
    await expectLater(
      transport.connect(),
      _closesWith(ChannelCloseReason.handshakeClosed),
    );
    expect(hub.received, isEmpty);
    expect(hub.clientPoints, isEmpty);
  });

  group('C2-P04: la prima consegna è validata prima di qualunque uso', () {
    Future<void> expectWelcomeRejected(
      Map<String, Object?> welcome,
    ) async {
      final pki = TestPki();
      final hub = await FakeHub.start(pki: pki, welcome: welcome);
      addTearDown(hub.close);

      final transport = _transport(hub.record(), _identity(pki));
      await expectLater(
        transport.connect(),
        _closesWith(ChannelCloseReason.handshakeClosed),
      );
      expect(hub.received, isEmpty);
    }

    test('campo sconosciuto nel welcome', () async {
      await expectWelcomeRejected(_welcomeWith('extra', 1));
    });

    test('tipo del welcome errato', () async {
      await expectWelcomeRejected(_welcomeWith('type', 'hello'));
    });

    test('credenziale del relay malformata', () async {
      await expectWelcomeRejected(_welcomeWith('relayCredential', 'abc'));
    });

    test('firstDelivery non booleano', () async {
      await expectWelcomeRejected(_welcomeWith('firstDelivery', 'no'));
    });

    test('revisione negativa', () async {
      await expectWelcomeRejected(_welcomeWith('grantRevision', -1));
    });

    test('maxClass fuori formato', () async {
      await expectWelcomeRejected(_welcomeWith('grants', <String, Object?>{
        'maxClass': 'critical',
        'destinations': <Object?>[
          <String, Object?>{'kind': 'hub'},
        ],
        'kinds': <Object?>['approval'],
      }));
    });

    test('tipo di destinazione sconosciuto', () async {
      await expectWelcomeRejected(_welcomeWith('grants', <String, Object?>{
        'maxClass': 'low',
        'destinations': <Object?>[
          <String, Object?>{'kind': 'other'},
        ],
        'kinds': <Object?>['approval'],
      }));
    });

    test('grant di tipo sconosciuto', () async {
      await expectWelcomeRejected(_welcomeWith('grants', <String, Object?>{
        'maxClass': 'low',
        'destinations': <Object?>[
          <String, Object?>{'kind': 'hub'},
        ],
        'kinds': <Object?>['admin'],
      }));
    });

    test('ackOk inatteso chiude dopo il welcomeAck', () async {
      final pki = TestPki();
      final hub = await FakeHub.start(
        pki: pki,
        ack: <String, Object?>{'schemaVersion': 2, 'type': 'ackOk'},
      );
      addTearDown(hub.close);

      final transport = _transport(hub.record(), _identity(pki));
      await expectLater(
        transport.connect(),
        _closesWith(ChannelCloseReason.handshakeClosed),
      );
      expect(hub.received, [
        <String, Object?>{'schemaVersion': 1, 'type': 'welcomeAck'},
      ]);
    });

    test('revoked resta terminale anche con indirizzi successivi', () async {
      final pki = TestPki();
      final hub = await FakeHub.start(
        pki: pki,
        welcome: <String, Object?>{
          'schemaVersion': 1,
          'type': 'appError',
          'code': 'revoked',
        },
      );
      addTearDown(hub.close);

      final closed = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      final closedPort = closed.port;
      await closed.close();

      final base = hub.record();
      final record = HubRecord(
        hubPublicKey: base.hubPublicKey,
        certificateSha256: base.certificateSha256,
        name: base.name,
        addresses: <String>[
          '127.0.0.1:${hub.port}',
          '127.0.0.1:$closedPort',
        ],
        controllerId: base.controllerId,
        pairingId: base.pairingId,
        pairedAtMs: base.pairedAtMs,
      );
      final transport = _transport(record, _identity(pki));
      await expectLater(
        transport.connect(),
        _closesWith(ChannelCloseReason.revoked),
      );
    });

    test('revoked chiude senza tentativi successivi', () async {
      final pki = TestPki();
      final hub = await FakeHub.start(
        pki: pki,
        welcome: <String, Object?>{
          'schemaVersion': 1,
          'type': 'appError',
          'code': 'revoked',
        },
      );
      addTearDown(hub.close);

      final transport = _transport(hub.record(), _identity(pki));
      await expectLater(
        transport.connect(),
        _closesWith(ChannelCloseReason.revoked),
      );
      expect(hub.received, isEmpty);
    });
  });

  test('C2-P02: un record senza impronta non apre il canale', () async {
    final pki = TestPki();
    final record = HubRecord(
      hubPublicKey: pki.newKey().compressed,
      name: 'Hub senza pin',
      addresses: const <String>['127.0.0.1:47100'],
      controllerId: '00112233445566778899aabbccddeeff',
      pairingId: 'ffeeddccbbaa99887766554433221100',
      pairedAtMs: 1790000000000,
    );
    final transport = _transport(record, _identity(pki));
    await expectLater(
      transport.connect(),
      _closesWith(ChannelCloseReason.unconfigured),
    );
  });
}
