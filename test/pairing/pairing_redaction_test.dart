import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/pairing/flow.dart';
import 'package:totum_flutter/pairing/pairing_coordinator.dart';
import 'package:totum_flutter/pairing/pairing_exception.dart';
import 'package:totum_flutter/pairing/pairing_link.dart';
import 'package:totum_flutter/pairing/pairing_messages.dart';
import 'package:totum_flutter/pairing/pairing_runner.dart';
import 'package:totum_flutter/pairing/pairing_session.dart';
import 'package:totum_flutter/pairing/payload.dart';
import 'package:totum_flutter/storage/device_identity_repository.dart';

import '../support/fake_secure_records.dart';
import '../support/language_harness.dart';
import 'support/golden.dart';

const int _now = 1790000000000;

void main() {
  final vector = loadGoldenVector();
  final pairingId = vectorString(vector, 'inputs/pairingId');
  final salt = vectorString(vector, 'inputs/salt');
  final longCode = vectorString(vector, 'inputs/codes/long');
  final shortCode = vectorString(vector, 'inputs/codes/short');
  final hubPublicKey = vectorString(vector, 'inputs/hubPublicKey');
  final controllerPublicKey =
      vectorString(vector, 'inputs/controllerPublicKey');
  final controllerName = vectorString(vector, 'inputs/controllerName');
  final fingerprint = vectorString(vector, 'ceremony/controllerFingerprint');
  final recoveryNonce = vectorString(vector, 'inputs/recoveryNonce');
  final controllerId = '77' * 16;

  final sensitive = <String>[
    pairingId,
    salt,
    longCode,
    shortCode,
    hubPublicKey,
    controllerPublicKey,
    fingerprint,
    recoveryNonce,
    controllerId,
  ];

  ControllerPayload payload() => ControllerPayload(
        name: controllerName,
        publicKey: controllerPublicKey,
        recoveryNonce: recoveryNonce,
      );

  void expectRedacted(String text, {Iterable<String>? except}) {
    final values = sensitive.where((value) => !(except ?? const []).contains(value));
    for (final value in values) {
      expect(text, isNot(contains(value)));
    }
  }

  test('C1-P14: window, result e flow non espongono valori della cerimonia',
      () {
    final window = PairingWindow(
      pairingId: pairingId,
      salt: salt,
      expiresAtMs: _now + 60000,
    );
    expect(window.toString(), 'PairingWindow(..)');
    expectRedacted(window.toString());

    final result = PairingResult(
      pairingId: pairingId,
      hubPublicKey: hubPublicKey,
      name: controllerName,
      fingerprint: fingerprint,
      controllerId: controllerId,
      completedAtMs: _now,
    );
    expect(result.toString(), 'PairingResult(..)');
    expectRedacted(result.toString());

    final flow = PairingFlow.qr(
      pairingId: pairingId,
      code: longCode,
      salt: salt,
      expiresAtMs: _now + 60000,
      payload: payload(),
      clock: () => _now,
      random: Random(1),
    );
    expect(flow.toString(), 'PairingFlow(readyToShare)');
    expectRedacted(flow.toString());
  });

  test('C1-P14: il payload non ripete la nonce; la sessione non espone nulla',
      () {
    final description = payload();
    expect(description.toString(), contains(controllerName));
    expect(description.toString(), contains(controllerPublicKey));
    expect(description.toString(), isNot(contains(recoveryNonce)));

    final session = PairingSession.fromSharedKey(
      Uint8List.fromList(List.filled(32, 7)),
      pairingId,
    );
    expect(session.toString(), 'PairingSession(..)');
    expectRedacted(session.toString());
  });

  test('C1-P14: runner e coordinator non espongono valori della cerimonia',
      () async {
    final flow = PairingFlow.qr(
      pairingId: pairingId,
      code: longCode,
      salt: salt,
      expiresAtMs: _now + 60000,
      payload: payload(),
      clock: () => _now,
      random: Random(2),
    );
    final link = _IdleLink();
    final runner = PairingRunner(
      flow: flow,
      link: link,
      clock: () => _now,
      onConfirmed: (_) async {},
    );
    expect(runner.toString(), 'PairingRunner(readyToShare)');
    expectRedacted(runner.toString());
    await runner.dispose();

    final coordinator = PairingCoordinator(
      repository: DeviceIdentityRepository(
        records: FakeSecureRecords(),
        clock: () => DateTime.fromMillisecondsSinceEpoch(_now),
        random: Random(3),
      ),
      linkFactory: (_) =>
          throw const PairingLinkException(PairingLinkFailure.unreachable),
      clock: () => _now,
      random: Random(4),
    );
    expect(coordinator.toString(), 'PairingCoordinator(idle)');
    expectRedacted(coordinator.toString());
    await coordinator.dispose();
  });

  test('C1-P14: i motivi chiusi non riportano valori anche con dettagli grezzi',
      () {
    for (final code in PairingErrorCode.values) {
      final message = pairingFailureMessage(itL10n, PairingException(code, sensitive.join(' ')));
      expect(message, isNotEmpty);
      expectRedacted(message);
    }
    for (final reason in PairingLinkFailure.values) {
      final message = pairingFailureMessage(itL10n, PairingLinkException(reason));
      expect(message, isNotEmpty);
      expectRedacted(message);
    }
    expectRedacted(pairingFailureMessage(itL10n, Object()));
  });
}

final class _IdleLink implements PairingLink {
  final StreamController<Map<String, Object?>> _out = StreamController(
    sync: true,
  );

  @override
  Stream<Map<String, Object?>> get incoming => _out.stream;

  @override
  Future<void> open() async {}

  @override
  void send(Map<String, Object?> message) {}

  @override
  Future<void> close() async {
    // Senza ascoltatore la chiusura del controller non si completa.
    if (!_out.isClosed) unawaited(_out.close());
  }
}
