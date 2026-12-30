import 'dart:math';


import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/pairing/flow.dart';
import 'package:totum_flutter/pairing/pairing_exception.dart';
import 'package:totum_flutter/pairing/pairing_session.dart';
import 'package:totum_flutter/pairing/payload.dart';
import 'package:totum_flutter/pairing/spake2plus.dart';

import 'support/golden.dart';
import 'support/hub_verifier.dart';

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
  final controllerId = '77' * pairingIdBytes;

  ControllerPayload payload() => ControllerPayload(
        name: controllerName,
        publicKey: controllerPublicKey,
        recoveryNonce: recoveryNonce,
      );

  ({PairingFlow flow, _Clock clock}) qrFlow({int seed = 1}) {
    final clock = _Clock(1000);
    return (
      flow: PairingFlow.qr(
        pairingId: pairingId,
        code: longCode,
        salt: salt,
        expiresAtMs: clock.nowMs + pairingWindowMs,
        payload: payload(),
        clock: () => clock.nowMs,
        random: Random(seed),
      ),
      clock: clock,
    );
  }

  ({PairingFlow flow, _Clock clock}) manualFlow({int seed = 2}) {
    final clock = _Clock(1000);
    return (
      flow: PairingFlow.manual(
        code: shortCode,
        payload: payload(),
        clock: () => clock.nowMs,
        random: Random(seed),
      ),
      clock: clock,
    );
  }

  _Handshake share(PairingFlow flow) {
    final message = flow.shareMessage();
    expect(message['kind'], 'share');
    expect(message['code'], 'long');
    final scalars = passwordScalars(longCode, salt);
    final verifier = HubVerifier(
      w0: scalars.w0,
      w1: scalars.w1,
      pairingId: pairingId,
    );
    final exchange = verifier.start(
      fromHex(message['shareP']! as String),
      ephemeralScalar:
          BigInt.parse(vectorString(vector, 'inputs/verifierEphemeral'), radix: 16),
    );
    final replies = flow.handle({
      'schemaVersion': pairingFlowSchemaVersion,
      'kind': 'shareV',
      'shareV': hex(exchange.shareV),
      'confirmV': hex(exchange.confirmV),
    });
    expect(replies, hasLength(2));
    expect(replies[0]['kind'], 'confirm');
    expect(replies[1]['kind'], 'payload');
    expect(exchange.accepts(fromHex(replies[0]['confirmP']! as String)), isTrue);
    final session =
        PairingSession.fromSharedKey(exchange.sessionKey, pairingId);
    final payloadBytes = fromHex(replies[1]['message']! as String);
    final description = session.open(payloadBytes);
    expect(description.name, controllerName);
    return _Handshake(session);
  }

  Map<String, Object?> verifyMessage(_Handshake handshake, {String? code}) => {
        'schemaVersion': pairingFlowSchemaVersion,
        'kind': 'verify',
        'pairingId': pairingId,
        'hubPublicKey': hubPublicKey,
        'code': code ??
            handshake.session.verificationCode(
              hubPublicKey: fromHex(hubPublicKey),
              controllerPublicKey: fromHex(controllerPublicKey),
            ),
        'name': controllerName,
        'fingerprint': fingerprint,
        'controllerId': controllerId,
      };

  Map<String, Object?> confirmedMessage(
    _Handshake handshake, {
    String? pairing,
    String? nonce,
    String? mac,
  }) =>
      {
        'schemaVersion': pairingFlowSchemaVersion,
        'kind': 'confirmed',
        'pairingId': pairing ?? pairingId,
        'nonce': nonce ?? recoveryNonce,
        'state': 'confirmed',
        'mac': mac ??
            handshake.session.outcomeMac(
              pairingId: pairingId,
              nonce: fromHex(recoveryNonce),
              fingerprint: fromHex(fingerprint),
            ),
      };

  test('C1-P05 il codice di verifica è uguale sui due lati', () {
    final session = PairingSession.fromSharedKey(
      vectorBytes(vector, 'ceremony/sharedKey'),
      pairingId,
    );
    final code = session.verificationCode(
      hubPublicKey: fromHex(hubPublicKey),
      controllerPublicKey: fromHex(controllerPublicKey),
    );
    expect(code, vectorString(vector, 'ceremony/verificationCode'));
    expect(RegExp(r'^[0-9]{8}$').hasMatch(code), isTrue);
  });

  test('C1-P05 una chiave diversa cambia il codice', () {
    final session = PairingSession.fromSharedKey(
      vectorBytes(vector, 'ceremony/sharedKey'),
      pairingId,
    );
    final otherHub = hex(spake2M);
    expect(
      session.verificationCode(
        hubPublicKey: fromHex(otherHub),
        controllerPublicKey: fromHex(controllerPublicKey),
      ),
      isNot(vectorString(vector, 'ceremony/verificationCode')),
    );
  });

  test('C1-P05 un codice diverso chiude senza associazione', () {
    final f = qrFlow();
    final handshake = share(f.flow);
    final wrong = _flipDigit(
      handshake.session.verificationCode(
        hubPublicKey: fromHex(hubPublicKey),
        controllerPublicKey: fromHex(controllerPublicKey),
      ),
    );
    expect(f.flow.handle(verifyMessage(handshake, code: wrong)), isEmpty);
    expect(f.flow.state, PairingFlowState.failed);
    expect(f.flow.failure!.code, PairingErrorCode.verificationMismatch);
    expect(f.flow.result, isNull);
  });

  test('C1-P05 un\'impronta diversa chiude senza associazione', () {
    final f = qrFlow();
    final handshake = share(f.flow);
    final message = verifyMessage(handshake)..['fingerprint'] = '00' * 8;
    expect(f.flow.handle(message), isEmpty);
    expect(f.flow.state, PairingFlowState.failed);
    expect(f.flow.failure!.code, PairingErrorCode.verificationMismatch);
    expect(f.flow.result, isNull);
  });

  test('C1-P06 il MAC valido associa', () {
    final f = qrFlow();
    final handshake = share(f.flow);
    f.flow.handle(verifyMessage(handshake));
    expect(f.flow.state, PairingFlowState.awaitingConfirmed);
    expect(f.flow.pending!.controllerId, controllerId);
    f.flow.handle(confirmedMessage(handshake));
    expect(f.flow.state, PairingFlowState.confirmed);
    expect(f.flow.failure, isNull);
    expect(f.flow.result!.pairingId, pairingId);
    expect(f.flow.result!.hubPublicKey, hubPublicKey);
    expect(f.flow.result!.name, controllerName);
    expect(f.flow.result!.fingerprint, fingerprint);
    expect(f.flow.result!.controllerId, controllerId);
    expect(f.flow.result!.completedAtMs, f.clock.nowMs);
  });

  test('C1-P06 un MAC alterato non associa', () {
    final f = qrFlow();
    final handshake = share(f.flow);
    f.flow.handle(verifyMessage(handshake));
    final mac = confirmedMessage(handshake)['mac']! as String;
    final altered = '${mac.substring(0, mac.length - 1)}'
        '${mac.endsWith('0') ? '1' : '0'}';
    f.flow.handle(confirmedMessage(handshake, mac: altered));
    expect(f.flow.state, PairingFlowState.failed);
    expect(f.flow.failure!.code, PairingErrorCode.outcomeMismatch);
    expect(f.flow.result, isNull);
  });

  test('C1-P06 nonce o pairingId diversi non associano', () {
    for (final message in [
      {'nonce': '00' * 16},
      {'pairing': '22' * pairingIdBytes},
    ]) {
      final f = qrFlow();
      final handshake = share(f.flow);
      f.flow.handle(verifyMessage(handshake));
      f.flow.handle(confirmedMessage(
        handshake,
        nonce: message['nonce'],
        pairing: message['pairing'],
      ));
      expect(f.flow.state, PairingFlowState.failed);
      expect(f.flow.failure!.code, PairingErrorCode.outcomeMismatch);
      expect(f.flow.result, isNull);
    }
  });

  test('C1-P07 la finestra scaduta chiude e non transisce più', () {
    final f = qrFlow();
    f.clock.nowMs += pairingWindowMs;
    f.flow.checkExpiry();
    expect(f.flow.state, PairingFlowState.expired);
    expect(f.flow.failure!.code, PairingErrorCode.expired);
    expect(
      f.flow.handle({'schemaVersion': 1, 'kind': 'cancelled', 'reason': 'x'}),
      isEmpty,
    );
    expect(f.flow.state, PairingFlowState.expired);
    expect(f.flow.result, isNull);
  });

  test('C1-P07 l\'annullamento dell\'hub chiude', () {
    final f = qrFlow();
    f.flow.handle({'schemaVersion': 1, 'kind': 'cancelled', 'reason': 'user'});
    expect(f.flow.state, PairingFlowState.cancelled);
    expect(f.flow.failure!.code, PairingErrorCode.cancelled);

    final empty = qrFlow();
    empty.flow.handle({'schemaVersion': 1, 'kind': 'cancelled', 'reason': ''});
    expect(empty.flow.state, PairingFlowState.failed);
    expect(empty.flow.failure!.code, PairingErrorCode.invalidMessage);
  });

  test('C1-P07 i rifiuti contano e il quinto chiude', () {
    final f = qrFlow();
    for (var attempt = 1; attempt <= maxPairingAttempts; attempt++) {
      f.flow.shareMessage();
      expect(f.flow.state, PairingFlowState.awaitingShareV);
      final replies = f.flow.handle({
        'schemaVersion': pairingFlowSchemaVersion,
        'kind': 'refused',
        'attempts': attempt,
        'maxAttempts': maxPairingAttempts,
      });
      expect(replies, isEmpty);
      expect(f.flow.attempts, attempt);
      if (attempt < maxPairingAttempts) {
        expect(f.flow.state, PairingFlowState.readyToShare);
      } else {
        expect(f.flow.state, PairingFlowState.cancelled);
        expect(f.flow.failure!.code, PairingErrorCode.attemptsExhausted);
      }
    }
    final bad = qrFlow();
    bad.flow.shareMessage();
    bad.flow.handle({
      'schemaVersion': 1,
      'kind': 'refused',
      'attempts': 1,
      'maxAttempts': maxPairingAttempts - 1,
    });
    expect(bad.flow.state, PairingFlowState.failed);
    expect(bad.flow.failure!.code, PairingErrorCode.invalidMessage);
  });

  test('C1-P07 schema futuro e messaggi invalidi chiudono', () {
    final future = qrFlow();
    expect(future.flow.handleJson('{"schemaVersion":2}'), isEmpty);
    expect(future.flow.state, PairingFlowState.failed);
    expect(future.flow.failure!.code, PairingErrorCode.unsupportedSchema);

    for (final text in ['{', '[1]', '{"kind":"cancelled"}', '{}']) {
      final f = qrFlow();
      f.flow.handleJson(text);
      expect(f.flow.state, PairingFlowState.failed);
      expect(f.flow.failure!.code, PairingErrorCode.invalidMessage);
    }

    final unknown = qrFlow();
    unknown.flow.handle({'schemaVersion': 1, 'kind': 'mystery'});
    expect(unknown.flow.state, PairingFlowState.failed);
    expect(unknown.flow.failure!.code, PairingErrorCode.invalidMessage);

    final extra = qrFlow();
    extra.flow.handle({
      'schemaVersion': 1,
      'kind': 'cancelled',
      'reason': 'x',
      'extra': 1,
    });
    expect(extra.flow.state, PairingFlowState.failed);
    expect(extra.flow.failure!.code, PairingErrorCode.invalidMessage);

    for (final window in [
      {
        'longCode': longCode,
      },
      {
        'shortCode': shortCode,
      },
    ]) {
      final manual = manualFlow();
      manual.flow.handle({
        'schemaVersion': pairingFlowSchemaVersion,
        'kind': 'window',
        'pairingId': pairingId,
        ...window,
        'salt': salt,
        'expiresAtMs': manual.clock.nowMs + pairingWindowMs,
      });
      expect(manual.flow.state, PairingFlowState.failed);
      expect(manual.flow.failure!.code, PairingErrorCode.invalidMessage);
    }
  });

  test('C1-P07 un messaggio inatteso chiude', () {
    final f = qrFlow();
    final hub = HubVerifier(
      w0: passwordScalars(longCode, salt).w0,
      w1: passwordScalars(longCode, salt).w1,
      pairingId: pairingId,
    );
    final exchange = hub.start(
      fromHex((f.flow.shareMessage())['shareP']! as String),
    );
    final wrongOrder = qrFlow();
    wrongOrder.flow.handle(verifyMessage(
      _Handshake(PairingSession.fromSharedKey(exchange.sessionKey, pairingId)),
    ));
    expect(wrongOrder.flow.state, PairingFlowState.failed);
    expect(wrongOrder.flow.failure!.code, PairingErrorCode.unexpectedMessage);
  });

  test('C1-P07 nessuna transizione avviene fuori macchina', () {
    final f = qrFlow();
    f.flow.handle({'schemaVersion': 1, 'kind': 'nope'});
    expect(f.flow.state, PairingFlowState.failed);
    expect(f.flow.handleJson('{"schemaVersion":1,"kind":"cancelled","reason":"x"}'),
        isEmpty);
    expect(f.flow.state, PairingFlowState.failed);
    expect(f.flow.result, isNull);
    expect(
      pairingErrorCode(() => f.flow.shareMessage()),
      PairingErrorCode.invalidState,
    );
    expect(f.flow.isTerminal, isTrue);
  });

  test('C1-P07 il percorso manuale attende la finestra', () {
    final f = manualFlow();
    expect(f.flow.state, PairingFlowState.awaitingWindow);
    expect(
      pairingErrorCode(() => f.flow.shareMessage()),
      PairingErrorCode.invalidState,
    );
    expect(
      f.flow.handle({
        'schemaVersion': pairingFlowSchemaVersion,
        'kind': 'window',
        'pairingId': pairingId,
        'salt': salt,
        'expiresAtMs': f.clock.nowMs + pairingWindowMs,
      }),
      isEmpty,
    );
    expect(f.flow.state, PairingFlowState.readyToShare);
    final shareMessage = f.flow.shareMessage();
    expect(shareMessage['code'], 'short');
    expect(shareMessage['shareP'], isA<String>());
  });

  test('C1-P07 finestra e codice non canonici sono rifiutati', () {
    expect(
      pairingErrorCode(
        () => PairingFlow.qr(
          pairingId: pairingId,
          code: 'AB${longCode.substring(2)}',
          salt: salt,
          expiresAtMs: 1000 + pairingWindowMs,
          payload: payload(),
          clock: () => 1000,
        ),
      ),
      PairingErrorCode.invalidCode,
    );
    expect(
      pairingErrorCode(
        () => PairingFlow.manual(
          code: '12345',
          payload: payload(),
          clock: () => 1000,
        ),
      ),
      PairingErrorCode.invalidCode,
    );
    expect(
      pairingErrorCode(
        () => PairingFlow.qr(
          pairingId: pairingId,
          code: longCode,
          salt: salt,
          expiresAtMs: 1000,
          payload: payload(),
          clock: () => 1000,
        ),
      ),
      PairingErrorCode.invalidWindow,
    );
    expect(
      pairingErrorCode(
        () => PairingFlow.qr(
          pairingId: pairingId,
          code: longCode,
          salt: salt,
          expiresAtMs: 1000 + pairingWindowMs + pairingClockSkewMs + 1,
          payload: payload(),
          clock: () => 1000,
        ),
      ),
      PairingErrorCode.invalidWindow,
    );
    final f = qrFlow();
    f.flow.handle({
      'schemaVersion': 1,
      'kind': 'cancelled',
      'reason': 'x',
      'extra': 1,
    });
    expect(f.flow.failure!.code, PairingErrorCode.invalidMessage);
  });

  test('C1-P07 un payload non valido non costruisce il flusso', () {
    expect(
      pairingErrorCode(
        () => PairingFlow.manual(
          code: shortCode,
          payload: ControllerPayload(
            name: '',
            publicKey: controllerPublicKey,
            recoveryNonce: recoveryNonce,
          ),
          clock: () => 1000,
        ),
      ),
      PairingErrorCode.invalidPayload,
    );
  });
}

final class _Clock {
  _Clock(this.nowMs);

  int nowMs;
}

final class _Handshake {
  _Handshake(this.session);

  final PairingSession session;
}

String _flipDigit(String code) {
  final last = code.substring(code.length - 1);
  return '${code.substring(0, code.length - 1)}${last == '0' ? '1' : '0'}';
}
