import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/identity/device_identity.dart';
import 'package:totum_flutter/identity/hub_record.dart';
import 'package:totum_flutter/pairing/flow.dart';
import 'package:totum_flutter/pairing/pairing_coordinator.dart';
import 'package:totum_flutter/pairing/pairing_exception.dart';
import 'package:totum_flutter/pairing/pairing_link.dart';
import 'package:totum_flutter/state/channel_binding.dart';
import 'package:totum_flutter/storage/device_identity_repository.dart';

import '../support/fake_secure_records.dart';
import 'support/simulated_hub.dart';

const int _now = 1790000000000;
const String _pairingId = '00112233445566778899aabbccddeeff';
const String _longCode = '0123456789abcdef0123456789abcdef'
    '0123456789abcdef0123456789abcdef';
const String _salt = 'f0e1d2c3b4a5968778695a4b3c2d1e0f';
const int _expiresAt = _now + 60000;
const String _address = '192.168.1.10:7777';

int _clock() => _now;

DeviceIdentityRepository _repository(FakeSecureRecords records) =>
    DeviceIdentityRepository(
      records: records,
      clock: () => DateTime.fromMillisecondsSinceEpoch(_now),
      random: Random(2),
    );

SimulatedPairingHub _qrHub({bool autoConfirm = true}) => SimulatedPairingHub.qr(
      pairingId: _pairingId,
      longCode: _longCode,
      salt: _salt,
      expiresAtMs: _expiresAt,
      hubName: 'Mac di prova',
      addresses: const [_address],
      autoConfirm: autoConfirm,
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
  test('C1-P12: il percorso QR associa l\'hub e ne fissa i dati del QR', () async {
    final records = FakeSecureRecords();
    final repository = _repository(records);
    final hub = _qrHub();
    final coordinator = PairingCoordinator(
      repository: repository,
      linkFactory: (_) => hub,
      clock: _clock,
      random: Random(3),
    );
    addTearDown(coordinator.dispose);

    await coordinator.startFromQr(hub.qrText);
    expect(coordinator.startError, isNull);
    expect(coordinator.qr!.channelPort, 47100);
    await _until(() => coordinator.flow?.isTerminal ?? false);

    final flow = coordinator.flow!;
    expect(flow.state, PairingFlowState.confirmed);
    expect(flow.result, isNotNull);

    final registry = await repository.readHubs();
    expect(registry.hubs, hasLength(1));
    final record = registry.hubs.single;
    expect(record.hubPublicKey, flow.result!.hubPublicKey);
    expect(record.certificateSha256, hub.certificateSha256);
    expect(record.name, 'Mac di prova');
    expect(record.addresses, ['192.168.1.10:47100']);
    expect(record.controllerId, hub.controllerId);
    expect(record.pairingId, _pairingId);
    expect(record.pairedAtMs, _now);
  });

  test('il computer associato per ultimo è quello in uso, anche se ce n\'era un altro',
      () async {
    final repository = _repository(FakeSecureRecords());
    // Lo stesso Mac prima di una reinstallazione: aveva un'altra chiave.
    final gone = HubRecord(
      hubPublicKey: DeviceIdentity.generate(random: Random(9)).publicKey,
      certificateSha256: 'cd' * 32,
      name: 'Mac di prova',
      addresses: const ['192.168.1.10:47100'],
      controllerId: 'ef' * 16,
      pairingId: '12' * 16,
      pairedAtMs: _now - 1000,
    );
    await repository.initialize();
    await repository.writeHubs(HubsRegistry([gone]));

    final hub = _qrHub();
    final coordinator = PairingCoordinator(
      repository: repository,
      linkFactory: (_) => hub,
      clock: _clock,
      random: Random(20),
    );
    addTearDown(coordinator.dispose);
    await coordinator.startFromQr(hub.qrText);
    expect(coordinator.startError, isNull);
    await _until(() => coordinator.flow?.isTerminal ?? false);
    expect(coordinator.flow!.state, PairingFlowState.confirmed);

    final container = ProviderContainer(
      overrides: [channelRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    final binding = await container.read(hubBindingProvider.future);
    expect(binding!.record.hubPublicKey, hub.hubPublicKey);
    expect((await repository.readHubs()).hubs, hasLength(2));
  });

  test('C2-P01: un QR senza porta del canale è rifiutato prima della cerimonia',
      () async {
    final records = FakeSecureRecords();
    final repository = _repository(records);
    final hub = SimulatedPairingHub.qr(
      pairingId: _pairingId,
      longCode: _longCode,
      salt: _salt,
      expiresAtMs: _expiresAt,
      addresses: const [_address],
      channelPort: null,
    );
    var links = 0;
    final coordinator = PairingCoordinator(
      repository: repository,
      linkFactory: (_) {
        links += 1;
        return hub;
      },
      clock: _clock,
      random: Random(12),
    );
    addTearDown(coordinator.dispose);

    await coordinator.startFromQr(hub.qrText);
    expect(
      coordinator.startError,
      isA<PairingException>().having(
        (error) => error.code,
        'code',
        PairingErrorCode.channelUnavailable,
      ),
    );
    expect(coordinator.flow, isNull);
    expect(coordinator.qr, isNull);
    expect(links, 0);
    expect(records.values.containsKey(DeviceIdentityRepository.hubsRecordKey),
        isFalse);
  });

  test('C2-P06: ogni indirizzo del QR diventa un endpoint host:tls', () async {
    final records = FakeSecureRecords();
    final repository = _repository(records);
    final hub = SimulatedPairingHub.qr(
      pairingId: _pairingId,
      longCode: _longCode,
      salt: _salt,
      expiresAtMs: _expiresAt,
      addresses: const ['192.168.1.10:7777', '[fe80::1]:9000'],
      channelPort: 47100,
    );
    final coordinator = PairingCoordinator(
      repository: repository,
      linkFactory: (_) => hub,
      clock: _clock,
      random: Random(13),
    );
    addTearDown(coordinator.dispose);

    await coordinator.startFromQr(hub.qrText);
    expect(coordinator.startError, isNull);
    await _until(() => coordinator.flow?.isTerminal ?? false);

    final record = (await repository.readHubs()).hubs.single;
    expect(record.addresses, ['192.168.1.10:47100', '[fe80::1]:47100']);
  });

  test('C1-P12: il percorso manuale riceve la finestra e poi lo stesso canale del QR',
      () async {
    final records = FakeSecureRecords();
    final repository = _repository(records);
    final hub = SimulatedPairingHub.manual(
      pairingId: _pairingId,
      longCode: _longCode,
      salt: _salt,
      expiresAtMs: _expiresAt,
      address: _address,
      autoConfirm: true,
    );
    final coordinator = PairingCoordinator(
      repository: repository,
      linkFactory: (_) => hub,
      clock: _clock,
      random: Random(4),
    );
    addTearDown(coordinator.dispose);

    await coordinator.startManual(address: _address, code: hub.shortCode);
    expect(coordinator.startError, isNull);
    await _until(() => coordinator.flow?.isTerminal ?? false);

    expect(coordinator.flow!.state, PairingFlowState.confirmed);
    final record = (await repository.readHubs()).hubs.single;
    expect(record.name, 'Mac di prova');
    expect(record.certificateSha256, hub.certificateSha256);
    // Prima l'indirizzo scritto, che ha risposto; poi gli altri, senza doppi.
    final typed = _address.substring(0, _address.lastIndexOf(':'));
    expect(record.addresses, <String>[
      '$typed:47100',
      if (typed != '192.168.1.10') '192.168.1.10:47100',
      '[fe80::1]:47100',
    ]);
    expect(record.pairingId, _pairingId);
  });

  group('AD-082: senza un canale valido non si associa nulla', () {
    Map<String, Object?> without(SimulatedPairingHub hub, String key) =>
        hub.channelData..remove(key);
    final broken = <String, Object? Function(SimulatedPairingHub)>{
      'assente': (_) => null,
      'non esadecimale': (_) => 'zz',
      'cifrato male': (_) => 'ab' * 60,
      'versione nuova': (hub) => hub.channelData..['schemaVersion'] = 2,
      'campo in più': (hub) => hub.channelData..['altro'] = 1,
      'senza impronta': (hub) => without(hub, 'certificateSha256'),
      'impronta corta': (hub) => hub.channelData..['certificateSha256'] = 'ab',
      'nome vuoto': (hub) => hub.channelData..['name'] = '',
      'porta fuori posto': (hub) => hub.channelData..['port'] = 80,
      'nessun indirizzo': (hub) => hub.channelData..['hosts'] = <String>[],
      'indirizzo strano': (hub) =>
          hub.channelData..['hosts'] = <String>['mac.local/evil'],
    };
    for (final MapEntry(key: name, value: channelFor) in broken.entries) {
      test(name, () async {
        final repository = _repository(FakeSecureRecords());
        final hub = SimulatedPairingHub.manual(
          pairingId: _pairingId,
          longCode: _longCode,
          salt: _salt,
          expiresAtMs: _expiresAt,
          address: _address,
          channelFor: channelFor,
        );
        final coordinator = PairingCoordinator(
          repository: repository,
          linkFactory: (_) => hub,
          clock: _clock,
          random: Random(4),
        );
        addTearDown(coordinator.dispose);
        await coordinator.startManual(address: _address, code: hub.shortCode);
        await _until(() => coordinator.flow?.isTerminal ?? false);
        expect(coordinator.flow!.state, PairingFlowState.failed);
        expect(
          coordinator.flow!.failure!.code,
          PairingErrorCode.channelUnavailable,
        );
        expect((await repository.readHubs()).hubs, isEmpty);
      });
    }

    for (final (reason, code) in <(String, PairingErrorCode)>[
      ('channelUnavailable', PairingErrorCode.channelUnavailable),
      ('alreadyPaired', PairingErrorCode.alreadyAssociated),
      ('localConfirmation', PairingErrorCode.cancelled),
    ]) {
      test('il computer dice «$reason»', () async {
        final repository = _repository(FakeSecureRecords());
        final hub = SimulatedPairingHub.manual(
          pairingId: _pairingId,
          longCode: _longCode,
          salt: _salt,
          expiresAtMs: _expiresAt,
          address: _address,
          refusal: reason,
        );
        final coordinator = PairingCoordinator(
          repository: repository,
          linkFactory: (_) => hub,
          clock: _clock,
          random: Random(4),
        );
        addTearDown(coordinator.dispose);
        await coordinator.startManual(address: _address, code: hub.shortCode);
        await _until(() => coordinator.flow?.isTerminal ?? false);
        expect(coordinator.flow!.failure!.code, code);
        expect((await repository.readHubs()).hubs, isEmpty);
      });
    }
  });

  test('C1-P12: l\'annullamento locale chiude senza associare', () async {
    final records = FakeSecureRecords();
    final repository = _repository(records);
    final hub = _qrHub(autoConfirm: false);
    final coordinator = PairingCoordinator(
      repository: repository,
      linkFactory: (_) => hub,
      clock: _clock,
      random: Random(5),
    );
    addTearDown(coordinator.dispose);

    await coordinator.startFromQr(hub.qrText);
    await _until(() => coordinator.flow?.pending != null);
    expect(coordinator.flow!.state, PairingFlowState.awaitingConfirmed);

    await coordinator.abort();
    expect(coordinator.flow!.state, PairingFlowState.cancelled);
    expect(records.values.containsKey(DeviceIdentityRepository.hubsRecordKey),
        isFalse);
    expect((await repository.readHubs()).hubs, isEmpty);
  });

  test('C1-P12: un secondo pairing dello stesso hub sostituisce il record',
      () async {
    final records = FakeSecureRecords();
    final repository = _repository(records);
    final first = _qrHub();
    final firstCoordinator = PairingCoordinator(
      repository: repository,
      linkFactory: (_) => first,
      clock: _clock,
      random: Random(6),
    );
    addTearDown(firstCoordinator.dispose);
    await firstCoordinator.startFromQr(first.qrText);
    await _until(() => firstCoordinator.flow?.isTerminal ?? false);

    final second = _qrHub();
    final secondCoordinator = PairingCoordinator(
      repository: repository,
      linkFactory: (_) => second,
      clock: _clock,
      random: Random(7),
    );
    addTearDown(secondCoordinator.dispose);
    await secondCoordinator.startFromQr(second.qrText);
    await _until(() => secondCoordinator.flow?.isTerminal ?? false);

    final registry = await repository.readHubs();
    expect(registry.hubs, hasLength(1));
    expect(
      registry.hubs.single.hubPublicKey,
      secondCoordinator.flow!.result!.hubPublicKey,
    );
  });

  test('C1-P12: un refused riporta il runner a inviare di nuovo share',
      () async {
    final records = FakeSecureRecords();
    final repository = _repository(records);
    final hub = SimulatedPairingHub.qr(
      pairingId: _pairingId,
      longCode: _longCode,
      salt: _salt,
      expiresAtMs: _expiresAt,
      hubName: 'Mac di prova',
      addresses: const [_address],
      refuseFirstConfirm: true,
    );
    final coordinator = PairingCoordinator(
      repository: repository,
      linkFactory: (_) => hub,
      clock: _clock,
      random: Random(10),
    );
    addTearDown(coordinator.dispose);

    await coordinator.startFromQr(hub.qrText);
    await _until(() => coordinator.flow?.isTerminal ?? false);

    expect(coordinator.flow!.state, PairingFlowState.confirmed);
    expect(coordinator.flow!.attempts, 1);
    expect((await repository.readHubs()).hubs, hasLength(1));
  });

  test('C1-P12: il runner chiude alla scadenza anche senza messaggi',
      () async {
    final records = FakeSecureRecords();
    final repository = _repository(records);
    final hub = SimulatedPairingHub.qr(
      pairingId: _pairingId,
      longCode: _longCode,
      salt: _salt,
      expiresAtMs: _now + 200,
      hubName: 'Mac di prova',
      addresses: const [_address],
      autoConfirm: false,
    );
    var now = _now;
    final coordinator = PairingCoordinator(
      repository: repository,
      linkFactory: (_) => hub,
      clock: () => now,
      random: Random(11),
    );
    addTearDown(coordinator.dispose);

    await coordinator.startFromQr(hub.qrText);
    await _until(
      () => coordinator.flow?.state == PairingFlowState.awaitingConfirmed,
    );
    now = _now + 1000;
    await _until(() => coordinator.flow!.state == PairingFlowState.expired);

    expect(coordinator.flow!.failure!.code, PairingErrorCode.expired);
    expect((await repository.readHubs()).hubs, isEmpty);
  });

  test('C1-P19: un collegamento irraggiungibile chiude l\'avvio e non associa',
      () async {
    final records = FakeSecureRecords();
    final repository = _repository(records);
    final hub = _qrHub();
    final coordinator = PairingCoordinator(
      repository: repository,
      linkFactory: (_) =>
          throw const PairingLinkException(PairingLinkFailure.unreachable),
      clock: _clock,
      random: Random(8),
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

  test('C1-P12: un indirizzo manuale non canonico non apre il collegamento',
      () async {
    final records = FakeSecureRecords();
    final repository = _repository(records);
    var links = 0;
    final coordinator = PairingCoordinator(
      repository: repository,
      linkFactory: (_) {
        links += 1;
        throw StateError('nessun collegamento atteso');
      },
      clock: _clock,
      random: Random(9),
    );
    addTearDown(coordinator.dispose);

    await coordinator.startManual(address: 'nope', code: '123456');
    expect(
      coordinator.startError,
      isA<PairingException>().having(
        (error) => error.code,
        'code',
        PairingErrorCode.invalidAddress,
      ),
    );
    expect(links, 0);
    expect(records.values.containsKey(DeviceIdentityRepository.hubsRecordKey),
        isFalse);
  });

  group('il telefono già associato (PR 70 del daemon)', () {
    test('il collegamento che cade dopo il verify dice che il telefono è già associato',
        () async {
      // Il computer accetta la richiesta (verify), la conferma arriva, ma al
      // commit la chiave è già nel registro: chiude senza dire nulla.
      final records = FakeSecureRecords();
      final hub = SimulatedPairingHub.qr(
        pairingId: _pairingId,
        longCode: _longCode,
        salt: _salt,
        expiresAtMs: _expiresAt,
        hubName: 'Mac di prova',
        addresses: const [_address],
        alreadyRegistered: true,
      );
      var sawVerify = false;
      final coordinator = PairingCoordinator(
        repository: _repository(records),
        linkFactory: (_) => hub,
        clock: _clock,
        random: Random(5),
      );
      coordinator.onChanged = () {
        if (coordinator.flow?.state == PairingFlowState.awaitingConfirmed) {
          sawVerify = true;
        }
      };
      addTearDown(coordinator.dispose);

      await coordinator.startFromQr(hub.qrText);
      expect(coordinator.startError, isNull);
      await _until(() => coordinator.flow?.isTerminal ?? false);
      expect(sawVerify, isTrue, reason: 'il computer aveva accettato la richiesta');
      final flow = coordinator.flow!;
      expect(flow.state, PairingFlowState.failed);
      final failure = flow.failure;
      expect(failure, isA<PairingException>());
      expect((failure as PairingException).code, PairingErrorCode.alreadyAssociated);
      // Nessuna associazione salvata.
      expect(records.values.containsKey(DeviceIdentityRepository.hubsRecordKey), isFalse);
    });

    test('una caduta prima del verify resta una caduta del collegamento', () async {
      // Il computer non ha ancora accettato la richiesta: non si può dire
      // che il telefono sia già associato.
      final records = FakeSecureRecords();
      final hub = SimulatedPairingHub.qr(
        pairingId: _pairingId,
        longCode: _longCode,
        salt: _salt,
        expiresAtMs: _expiresAt,
        hubName: 'Mac di prova',
        addresses: const [_address],
        autoConfirm: false,
      );
      final coordinator = PairingCoordinator(
        repository: _repository(records),
        linkFactory: (_) => _DropsBeforeVerify(hub),
        clock: _clock,
        random: Random(5),
      );
      addTearDown(coordinator.dispose);
      await coordinator.startFromQr(hub.qrText);
      await _until(() => coordinator.flow?.isTerminal ?? false);
      final failure = coordinator.flow!.failure as PairingException;
      expect(coordinator.flow!.state, PairingFlowState.failed);
      expect(failure.code, PairingErrorCode.connectionLost);
    });
  });

  group('il nome con cui il telefono si annuncia', () {
    Future<PairingCoordinator> pair(
      FakeSecureRecords records,
      SimulatedPairingHub hub, {
      DeviceNameReader? deviceName,
      bool manual = false,
    }) async {
      final coordinator = PairingCoordinator(
        repository: _repository(records),
        linkFactory: (_) => hub,
        clock: _clock,
        random: Random(5),
        deviceName: deviceName,
      );
      addTearDown(coordinator.dispose);
      if (manual) {
        await coordinator.startManual(address: _address, code: hub.shortCode);
      } else {
        await coordinator.startFromQr(hub.qrText);
      }
      expect(coordinator.startError, isNull);
      await _until(() => coordinator.flow?.isTerminal ?? false);
      expect(coordinator.flow?.state, PairingFlowState.confirmed);
      return coordinator;
    }

    test('è quello del telefono, ripulito, nel percorso QR e in quello manuale',
        () async {
      for (final manual in <bool>[false, true]) {
        final hub = manual
            ? SimulatedPairingHub.manual(
                pairingId: _pairingId,
                longCode: _longCode,
                salt: _salt,
                expiresAtMs: _expiresAt,
                address: _address,
              )
            : _qrHub();
        var reads = 0;
        await pair(
          FakeSecureRecords(),
          hub,
          manual: manual,
          deviceName: () async {
            reads += 1;
            return ' Galaxy\tZ\nFlip6 ';
          },
        );
        // L'hub riceve il nome ripulito, ed è quello che mostra alla conferma.
        expect(hub.announcedName, 'Galaxy Z Flip6', reason: 'manuale: $manual');
        expect(reads, 1, reason: 'il nome si legge a ogni cerimonia');
      }
    });

    test('senza un nome dal telefono vale «Telefono Totum»', () async {
      // Nessuna sorgente del nome.
      final noSource = _qrHub();
      await pair(FakeSecureRecords(), noSource);
      expect(noSource.announcedName, 'Telefono Totum');

      // Una sorgente che non ha un nome.
      final nameless = _qrHub();
      await pair(
        FakeSecureRecords(),
        nameless,
        deviceName: () async => null,
      );
      expect(nameless.announcedName, 'Telefono Totum');

      final blank = _qrHub();
      await pair(
        FakeSecureRecords(),
        blank,
        deviceName: () async => ' \u0000 ',
      );
      expect(blank.announcedName, 'Telefono Totum');
    });

    test('un telefono che non risponde sul nome non ferma il pairing', () async {
      final hub = _qrHub();
      await pair(
        FakeSecureRecords(),
        hub,
        deviceName: () async => throw StateError('canale assente'),
      );
      expect(hub.announcedName, 'Telefono Totum');
    });

    test('un telefono che impiega troppo a dire il nome non ferma il pairing',
        () async {
      final hub = _qrHub();
      // Non risponde mai: dopo l'attesa la cerimonia va avanti lo stesso.
      final never = Completer<String?>().future;
      final records = FakeSecureRecords();
      final coordinator = PairingCoordinator(
        repository: _repository(records),
        linkFactory: (_) => hub,
        clock: _clock,
        random: Random(5),
        deviceName: () => never,
        deviceNameTimeout: const Duration(milliseconds: 50),
      );
      addTearDown(coordinator.dispose);
      await coordinator.startFromQr(hub.qrText);
      expect(coordinator.startError, isNull);
      await _until(() => coordinator.flow?.isTerminal ?? false);
      expect(coordinator.flow?.state, PairingFlowState.confirmed);
      expect(hub.announcedName, 'Telefono Totum');
    });

    test('il nome non entra nella custodia: l\'identità resta com\'era (TB-15)',
        () async {
      final records = FakeSecureRecords();
      final hub = _qrHub();
      await pair(
        records,
        hub,
        deviceName: () async => 'Galaxy Z Flip6',
      );
      final device = records.values[DeviceIdentityRepository.deviceRecordKey]!;
      expect(device, isNot(contains('Galaxy')));
      // Il nome dell'identità è quello del certificato, non quello annunciato.
      expect(device, contains(DeviceIdentity.defaultName));
    });
  });
}

/// Un collegamento che cade appena il telefono invia la sua parte dello
/// scambio, prima che il computer accetti la richiesta.
final class _DropsBeforeVerify implements PairingLink {
  _DropsBeforeVerify(this.inner);

  final SimulatedPairingHub inner;
  bool _dropped = false;

  @override
  Stream<Map<String, Object?>> get incoming => inner.incoming;

  @override
  Future<void> open() => inner.open();

  @override
  Future<void> close() => inner.close();

  @override
  void send(Map<String, Object?> message) {
    if (_dropped) return;
    if (message['kind'] == 'payload') {
      _dropped = true;
      unawaited(inner.close());
      return;
    }
    inner.send(message);
  }
}
