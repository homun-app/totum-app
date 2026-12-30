import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/pairing/pairing_exception.dart';
import 'package:totum_flutter/pairing/payload.dart';
import 'package:totum_flutter/pairing/spake2plus.dart';

import 'support/golden.dart';

void main() {
  final vector = loadGoldenVector();
  final canonical = vectorString(vector, 'inputs/payload');
  final base = jsonDecode(canonical) as Map<String, Object?>;

  Map<String, Object?> withField(String key, Object? value) =>
      Map<String, Object?>.from(base)..[key] = value;

  Uint8List bytes(Map<String, Object?> value) =>
      Uint8List.fromList(utf8.encode(jsonEncode(value)));

  test('C1-P04 il payload canonico viene accettato e riscritto identico', () {
    final payload = ControllerPayload.decode(bytes(base));
    expect(payload.name, vectorString(vector, 'inputs/controllerName'));
    expect(payload.publicKey, vectorString(vector, 'inputs/controllerPublicKey'));
    expect(payload.recoveryNonce, vectorString(vector, 'inputs/recoveryNonce'));
    expect(payload.fingerprint,
        vectorString(vector, 'ceremony/controllerFingerprint'));
    expect(utf8.decode(payload.encode()), canonical);
  });

  test('C1-P04 schema futuro e schema non ammesso sono distinti', () {
    expect(
      pairingErrorCode(
        () => ControllerPayload.decode(bytes(withField('schemaVersion', 2))),
      ),
      PairingErrorCode.unsupportedSchema,
    );
    expect(
      pairingErrorCode(
        () => ControllerPayload.decode(bytes(withField('schemaVersion', 0))),
      ),
      PairingErrorCode.invalidPayload,
    );
    expect(
      pairingErrorCode(
        () => ControllerPayload.decode(bytes(withField('schemaVersion', '1'))),
      ),
      PairingErrorCode.invalidPayload,
    );
  });

  test('C1-P04 un campo sconosciuto è rifiutato', () {
    expect(
      pairingErrorCode(
        () => ControllerPayload.decode(bytes(withField('extra', 1))),
      ),
      PairingErrorCode.invalidPayload,
    );
  });

  test('C1-P04 nome vuoto, di controllo o troppo lungo è rifiutato', () {
    for (final name in ['', 'a\u0001b', 'x' * 65, 7]) {
      expect(
        pairingErrorCode(
          () => ControllerPayload.decode(bytes(withField('name', name))),
        ),
        PairingErrorCode.invalidPayload,
        reason: 'nome rifiutato: $name',
      );
    }
    final longest = ControllerPayload.decode(bytes(withField('name', 'x' * 64)));
    expect(longest.name.length, 64);
  });

  test('C1-P04 chiavi malformate o non di curva sono rifiutate', () {
    expect(
      pairingErrorCode(
        () => ControllerPayload.decode(
          bytes(withField('publicKey', 'zz' * publicKeyBytes)),
        ),
      ),
      PairingErrorCode.invalidHex,
    );
    expect(
      pairingErrorCode(
        () => ControllerPayload.decode(
          bytes(withField('publicKey', '00' * publicKeyBytes)),
        ),
      ),
      PairingErrorCode.invalidPublicKey,
    );
    expect(
      pairingErrorCode(
        () => ControllerPayload.decode(
          bytes(withField('publicKey', '02${'ff' * 32}')),
        ),
      ),
      PairingErrorCode.invalidPublicKey,
    );
  });

  test('C1-P04 una nonce malformata è rifiutata', () {
    expect(
      pairingErrorCode(
        () => ControllerPayload.decode(
          bytes(withField('recoveryNonce', '5c' * (outcomeNonceBytes - 1))),
        ),
      ),
      PairingErrorCode.invalidHex,
    );
    expect(
      pairingErrorCode(
        () => ControllerPayload.decode(
          bytes(withField('recoveryNonce', '5C' * outcomeNonceBytes)),
        ),
      ),
      PairingErrorCode.invalidHex,
    );
    expect(
      pairingErrorCode(
        () => ControllerPayload.decode(bytes(withField('recoveryNonce', 12))),
      ),
      PairingErrorCode.invalidPayload,
    );
  });

  test('C1-P04 la rappresentazione non espone la nonce', () {
    final payload = ControllerPayload.decode(bytes(base));
    expect(payload.toString(), contains(payload.name));
    expect(payload.toString(), isNot(contains(payload.recoveryNonce)));
  });
}
