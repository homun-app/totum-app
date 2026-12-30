import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/pairing/flow.dart';
import 'package:totum_flutter/pairing/pairing_coordinator.dart';
import 'package:totum_flutter/pairing/pairing_exception.dart';
import 'package:totum_flutter/pairing/pairing_link.dart';
import 'package:totum_flutter/pairing/pairing_messages.dart';
import 'package:totum_flutter/pairing/pairing_transport.dart';
import 'package:totum_flutter/storage/device_identity_repository.dart';

import '../support/fake_secure_records.dart';
import '../support/language_harness.dart';
import 'support/simulated_hub.dart';
import 'support/tcp_hub_server.dart';

const int _now = 1790000000000;
const String _pairingId = '00112233445566778899aabbccddeeff';
const String _longCode = '0123456789abcdef0123456789abcdef'
    '0123456789abcdef0123456789abcdef';
const String _salt = 'f0e1d2c3b4a5968778695a4b3c2d1e0f';
const int _expiresAt = _now + 60000;
const int _channelPort = 47100;

int _clock() => _now;

DeviceIdentityRepository _repository(FakeSecureRecords records) =>
    DeviceIdentityRepository(
      records: records,
      clock: () => DateTime.fromMillisecondsSinceEpoch(_now),
      random: Random(2),
    );

Future<void> _until(bool Function() predicate) async {
  final deadline = DateTime.now().add(const Duration(seconds: 10));
  while (!predicate()) {
    if (DateTime.now().isAfter(deadline)) {
      fail('condizione non raggiunta entro il tempo massimo');
    }
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
}

void main() {
  test('C1-P16: il percorso QR completa la cerimonia su TCP di loopback',
      () async {
    final records = FakeSecureRecords();
    final repository = _repository(records);
    final server = await TcpPairingHubServer.start(
      (address) => SimulatedPairingHub.qr(
        pairingId: _pairingId,
        longCode: _longCode,
        salt: _salt,
        expiresAtMs: _expiresAt,
        hubName: 'Mac di prova',
        addresses: [address],
        channelPort: _channelPort,
      ),
    );
    addTearDown(server.close);
    final hub = server.hub;

    final coordinator = PairingCoordinator(
      repository: repository,
      linkFactory: openTcpPairingLink,
      clock: _clock,
      random: Random(21),
    );
    addTearDown(coordinator.dispose);

    await coordinator.startFromQr(hub.qrText);
    expect(coordinator.startError, isNull);
    await _until(() => coordinator.flow?.isTerminal ?? false);

    final flow = coordinator.flow!;
    expect(flow.state, PairingFlowState.confirmed);
    expect(flow.result, isNotNull);

    final record = (await repository.readHubs()).hubs.single;
    expect(record.hubPublicKey, flow.result!.hubPublicKey);
    expect(record.certificateSha256, hub.certificateSha256);
    expect(record.name, 'Mac di prova');
    expect(record.addresses, ['127.0.0.1:$_channelPort']);
    expect(record.controllerId, hub.controllerId);
    expect(record.pairingId, _pairingId);
  });

  test('C1-P17: il percorso manuale riceve la finestra su TCP di loopback',
      () async {
    final records = FakeSecureRecords();
    final repository = _repository(records);
    final server = await TcpPairingHubServer.start(
      (address) => SimulatedPairingHub.manual(
        pairingId: _pairingId,
        longCode: _longCode,
        salt: _salt,
        expiresAtMs: _expiresAt,
        address: address,
      ),
    );
    addTearDown(server.close);
    final hub = server.hub;

    final coordinator = PairingCoordinator(
      repository: repository,
      linkFactory: openTcpPairingLink,
      clock: _clock,
      random: Random(22),
    );
    addTearDown(coordinator.dispose);

    await coordinator.startManual(address: server.address, code: hub.shortCode);
    expect(coordinator.startError, isNull);
    await _until(() => coordinator.flow?.isTerminal ?? false);

    final flow = coordinator.flow!;
    expect(flow.state, PairingFlowState.confirmed);
    expect(flow.window, isNotNull);

    final record = (await repository.readHubs()).hubs.single;
    expect(record.name, 'Mac di prova');
    expect(record.certificateSha256, hub.certificateSha256);
    expect(record.addresses.first, '127.0.0.1:47100');
  });

  test('C1-P18: la cascata prova gli indirizzi del QR in ordine', () async {
    final dead = await closedLoopbackAddress();
    final server = await TcpPairingHubServer.start(
      (address) => SimulatedPairingHub.qr(
        pairingId: _pairingId,
        longCode: _longCode,
        salt: _salt,
        expiresAtMs: _expiresAt,
        addresses: [dead, address],
        channelPort: _channelPort,
      ),
    );
    addTearDown(server.close);

    final records = FakeSecureRecords();
    final repository = _repository(records);
    final links = <PairingLink>[];
    final coordinator = PairingCoordinator(
      repository: repository,
      linkFactory: (address) {
        final link = TcpPairingLink(address);
        links.add(link);
        return link;
      },
      clock: _clock,
      random: Random(23),
    );
    addTearDown(coordinator.dispose);

    // Il QR porta il primo indirizzo morto e quello del server vivo: la
    // cerimonia si completa sul secondo e il primo tentativo è chiuso.
    await coordinator.startFromQr(server.hub.qrText);

    expect(coordinator.startError, isNull);
    await _until(() => coordinator.flow?.isTerminal ?? false);
    expect(coordinator.flow!.state, PairingFlowState.confirmed);
    expect(links, hasLength(2));
    expect(links.first.toString(), 'TcpPairingLink(closed)');
    expect((await repository.readHubs()).hubs, hasLength(1));
  });

  test('C1-P19: un percorso QR con soli indirizzi morti non associa', () async {
    final dead = await closedLoopbackAddress();
    final hub = SimulatedPairingHub.qr(
      pairingId: _pairingId,
      longCode: _longCode,
      salt: _salt,
      expiresAtMs: _expiresAt,
      addresses: [dead],
      channelPort: _channelPort,
    );
    final records = FakeSecureRecords();
    final repository = _repository(records);
    final coordinator = PairingCoordinator(
      repository: repository,
      linkFactory: openTcpPairingLink,
      clock: _clock,
      random: Random(24),
    );
    addTearDown(coordinator.dispose);

    await coordinator.startFromQr(hub.qrText);
    expect(
      coordinator.startError,
      isA<PairingLinkException>().having(
        (error) => error.reason,
        'reason',
        PairingLinkFailure.unreachable,
      ),
    );
    expect(coordinator.flow, isNull);
    expect(coordinator.qr, isNull);
    expect(records.values.containsKey(DeviceIdentityRepository.hubsRecordKey),
        isFalse);
  });

  test('C1-P20: righe accorpate, spezzate, CRLF e limite di riga', () async {
    final server = await TcpScriptServer.start();
    addTearDown(server.close);
    final link = TcpPairingLink(server.address);
    addTearDown(link.close);
    final received = <Map<String, Object?>>[];
    final errors = <Object>[];
    final done = Completer<void>();
    link.incoming.listen(
      received.add,
      onError: errors.add,
      onDone: done.complete,
    );
    await link.open();
    final socket = await server.connected;

    socket.add(utf8.encode('{"a":1}\n{"b":2}\n'));
    await _until(() => received.length == 2);
    expect(received, [
      {'a': 1},
      {'b': 2},
    ]);

    socket.add(utf8.encode('{"c"'));
    socket.add(utf8.encode(':3}\n'));
    await _until(() => received.length == 3);
    expect(received.last, {'c': 3});

    socket.add(utf8.encode('{"d":4}\r\n'));
    await _until(() => received.length == 4);
    expect(received.last, {'d': 4});

    // Una riga esattamente al limite, con CRLF, è ancora leggibile.
    final padding = pairingMaxLineBytes - 8;
    final boundary = jsonEncode({'a': 'x' * padding});
    expect(utf8.encode(boundary), hasLength(pairingMaxLineBytes));
    socket.add(utf8.encode('$boundary\r\n'));
    await _until(() => received.length == 5);
    expect(received.last, {'a': 'x' * padding});

    // Lo stesso limite con il CR pendente in un chunk separato.
    socket.add(utf8.encode('$boundary\r'));
    await Future<void>.delayed(const Duration(milliseconds: 20));
    socket.add(utf8.encode('\n'));
    await _until(() => received.length == 6);
    expect(received.last, {'a': 'x' * padding});
    expect(errors, isEmpty);
  });

  test('C1-P20: riga vuota, UTF-8 non valido e JSON non oggetto rifiutano',
      () async {
    Future<PairingLinkFailure> failureOf(List<int> bytes) async {
      final server = await TcpScriptServer.start();
      final link = TcpPairingLink(server.address);
      final errors = <Object>[];
      final done = Completer<void>();
      link.incoming.listen(
        (_) {},
        onError: errors.add,
        onDone: done.complete,
      );
      await link.open();
      final socket = await server.connected;
      socket.add(bytes);
      await done.future;
      await link.close();
      await server.close();
      return (errors.single as PairingLinkException).reason;
    }

    expect(await failureOf([0x0A]), PairingLinkFailure.invalidMessage);
    expect(await failureOf([0xFF, 0x0A]), PairingLinkFailure.invalidMessage);
    expect(await failureOf(utf8.encode('[1]\n')),
        PairingLinkFailure.invalidMessage);
  });

  test('C1-P20: riga oltre 64 KiB chiude con lineTooLong', () async {
    Future<PairingLinkFailure> failureOf(List<int> bytes) async {
      final server = await TcpScriptServer.start();
      final link = TcpPairingLink(server.address);
      final errors = <Object>[];
      final done = Completer<void>();
      link.incoming.listen(
        (_) {},
        onError: errors.add,
        onDone: done.complete,
      );
      await link.open();
      final socket = await server.connected;
      socket.add(bytes);
      await done.future;
      await link.close();
      await server.close();
      return (errors.single as PairingLinkException).reason;
    }

    final overLimit = List<int>.filled(pairingMaxLineBytes + 1, 0x78);
    expect(await failureOf([...overLimit, 0x0A]),
        PairingLinkFailure.lineTooLong);
    expect(await failureOf(overLimit), PairingLinkFailure.lineTooLong);
  });

  test('C1-P20: una caduta del collegamento produce closed', () async {
    final server = await TcpScriptServer.start();
    addTearDown(server.close);
    final link = TcpPairingLink(server.address);
    final errors = <Object>[];
    final done = Completer<void>();
    link.incoming.listen(
      (_) {},
      onError: errors.add,
      onDone: done.complete,
    );
    await link.open();
    final socket = await server.connected;
    socket.destroy();
    await done.future;

    expect(
      errors.single,
      isA<PairingLinkException>().having(
        (error) => error.reason,
        'reason',
        PairingLinkFailure.closed,
      ),
    );
    expect(
      () => link.send(const {'kind': 'share'}),
      throwsA(isA<PairingLinkException>()),
    );
    await link.close();
  });

  test('C1-P20: apertura idempotente e invio oltre il limite', () async {
    final server = await TcpScriptServer.start();
    addTearDown(server.close);
    final link = TcpPairingLink(server.address);
    addTearDown(link.close);

    await Future.wait([link.open(), link.open()]);
    await server.connected;
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(server.connections, 1);

    expect(
      () => link.send({'kind': 'payload', 'message': 'x' * pairingMaxLineBytes}),
      throwsA(
        isA<PairingLinkException>().having(
          (error) => error.reason,
          'reason',
          PairingLinkFailure.lineTooLong,
        ),
      ),
    );

    await link.close();
    await expectLater(
      link.open(),
      throwsA(
        isA<PairingLinkException>().having(
          (error) => error.reason,
          'reason',
          PairingLinkFailure.closed,
        ),
      ),
    );
  });

  test('C1-P19: un indirizzo malformato è unreachable, non un errore grezzo',
      () async {
    for (final address in ['noint', 'host:notaport', ':9999']) {
      final link = TcpPairingLink(address);
      addTearDown(link.close);
      await expectLater(
        link.open(),
        throwsA(
          isA<PairingLinkException>().having(
            (error) => error.reason,
            'reason',
            PairingLinkFailure.unreachable,
          ),
        ),
      );
    }
  });

  test('C1-P22: la caduta durante la cerimonia chiude con connectionLost',
      () async {
    final server = await TcpScriptServer.start();
    addTearDown(server.close);
    final records = FakeSecureRecords();
    final repository = _repository(records);
    final hub = SimulatedPairingHub.qr(
      pairingId: _pairingId,
      longCode: _longCode,
      salt: _salt,
      expiresAtMs: _expiresAt,
      addresses: [server.address],
      channelPort: _channelPort,
    );
    final coordinator = PairingCoordinator(
      repository: repository,
      linkFactory: openTcpPairingLink,
      clock: _clock,
      random: Random(25),
    );
    addTearDown(coordinator.dispose);

    await coordinator.startFromQr(hub.qrText);
    expect(coordinator.startError, isNull);
    final socket = await server.connected;
    await _until(
      () => coordinator.flow?.state == PairingFlowState.awaitingShareV,
    );

    socket.destroy();
    await _until(() => coordinator.flow?.isTerminal ?? false);

    final flow = coordinator.flow!;
    expect(flow.state, PairingFlowState.failed);
    expect(flow.failure?.code, PairingErrorCode.connectionLost);
    expect(
      pairingFailureMessage(itL10n, flow.failure),
      'Il collegamento con il computer è caduto: riprova l\'associazione.',
    );
    expect((await repository.readHubs()).hubs, isEmpty);
  });

  test('C1-P22: una riga oltre il limite chiude con lineTooLong', () async {
    final server = await TcpScriptServer.start();
    addTearDown(server.close);
    final records = FakeSecureRecords();
    final repository = _repository(records);
    final hub = SimulatedPairingHub.qr(
      pairingId: _pairingId,
      longCode: _longCode,
      salt: _salt,
      expiresAtMs: _expiresAt,
      addresses: [server.address],
      channelPort: _channelPort,
    );
    final coordinator = PairingCoordinator(
      repository: repository,
      linkFactory: openTcpPairingLink,
      clock: _clock,
      random: Random(26),
    );
    addTearDown(coordinator.dispose);

    await coordinator.startFromQr(hub.qrText);
    await server.connected;
    await _until(
      () => coordinator.flow?.state == PairingFlowState.awaitingShareV,
    );

    server.addBytes(List<int>.filled(pairingMaxLineBytes + 1, 0x78));
    await _until(() => coordinator.flow?.isTerminal ?? false);

    final flow = coordinator.flow!;
    expect(flow.failure?.code, PairingErrorCode.lineTooLong);
    expect(
      pairingFailureMessage(itL10n, flow.failure),
      'Il computer ha inviato un messaggio troppo grande: riprova l\'associazione.',
    );
    expect((await repository.readHubs()).hubs, isEmpty);
  });

  test('C1-P21: collegamento, eccezioni e messaggi non espongono indirizzi',
      () {
    final link = TcpPairingLink('10.20.30.40:5555');
    expect(link.toString(), 'TcpPairingLink(open)');
    expect(link.toString(), isNot(contains('10.20.30.40')));
    expect(link.toString(), isNot(contains('5555')));

    for (final reason in PairingLinkFailure.values) {
      final error = PairingLinkException(reason);
      expect(error.toString(), isNot(contains('10.20.30.40')));
      final message = pairingFailureMessage(itL10n, error);
      expect(message, isNotEmpty);
      expect(message, isNot(contains('10.20.30.40')));
      expect(message, isNot(contains('5555')));
    }
    expect(
      pairingFailureMessage(itL10n, 
        const PairingLinkException(PairingLinkFailure.unreachable),
      ),
      'Il computer non è raggiungibile. Controlla che telefono e computer siano '
      'sulla stessa rete, per esempio lo stesso Wi-Fi, e riprova.',
    );
    expect(
      pairingFailureMessage(itL10n, 
        const PairingLinkException(PairingLinkFailure.closed),
      ),
      'Il collegamento con il computer è caduto: riprova l\'associazione.',
    );
    expect(
      pairingFailureMessage(itL10n, 
        const PairingLinkException(PairingLinkFailure.lineTooLong),
      ),
      'Il computer ha inviato un messaggio troppo grande: riprova l\'associazione.',
    );
    expect(
      pairingFailureMessage(itL10n, 
        const PairingLinkException(PairingLinkFailure.invalidMessage),
      ),
      'Il computer ha inviato un messaggio non valido: riprova l\'associazione.',
    );
  });
}
