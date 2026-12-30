import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/identity/device_key.dart' show p256;
import 'package:totum_flutter/pairing/pairing_exception.dart';
import 'package:totum_flutter/pairing/pairing_session.dart';
import 'package:totum_flutter/pairing/spake2plus.dart';

import 'support/golden.dart';

void main() {
  final vector = loadGoldenVector();
  final pairingId = vectorString(vector, 'inputs/pairingId');
  final salt = vectorString(vector, 'inputs/salt');
  final longCode = vectorString(vector, 'inputs/codes/long');
  final shortCode = vectorString(vector, 'inputs/codes/short');

  test('C1-P01 codici e scalari coincidono con i vettori Rust', () {
    final codes = pairingCodes(vectorString(vector, 'inputs/challenge'));
    expect(codes.long, longCode);
    expect(codes.short, shortCode);

    for (final choice in const ['long', 'short']) {
      final code = vectorString(vector, 'passwords/$choice/code');
      expect(
        code,
        choice == 'long' ? longCode : shortCode,
        reason: 'il codice del vettore $choice deve corrispondere alla scelta',
      );
      final password = passwordScalars(code, salt);
      expect(
        hex(_scalar(password.w0)),
        vectorString(vector, 'passwords/$choice/w0'),
      );
      expect(
        hex(_scalar(password.w1)),
        vectorString(vector, 'passwords/$choice/w1'),
      );
      final verifierPoint = p256.G * password.w1;
      expect(verifierPoint, isNotNull);
      expect(
        hex(verifierPoint!.getEncoded(false)),
        vectorString(vector, 'passwords/$choice/verifierRecord'),
      );
    }
  });

  test('C1-P02 cerimonia completa identica ai vettori Rust', () {
    final password = passwordScalars(longCode, salt);
    final exchange = spake2PlusStart(
      password: password,
      pairingId: pairingId,
      ephemeralScalar: _scalarFromHex(vectorString(vector, 'inputs/proverEphemeral')),
    );
    expect(hex(exchange.shareP), vectorString(vector, 'ceremony/shareP'));

    final output = exchange.finish(
      vectorBytes(vector, 'ceremony/shareV'),
      vectorBytes(vector, 'ceremony/confirmV'),
    );
    expect(hex(output.confirmP), vectorString(vector, 'ceremony/confirmP'));
    expect(hex(output.sessionKey), vectorString(vector, 'ceremony/sharedKey'));

    final session = PairingSession.fromSharedKey(output.sessionKey, pairingId);
    final hubPublicKey = vectorBytes(vector, 'inputs/hubPublicKey');
    final controllerPublicKey =
        vectorBytes(vector, 'inputs/controllerPublicKey');
    expect(
      session.verificationCode(
        hubPublicKey: hubPublicKey,
        controllerPublicKey: controllerPublicKey,
      ),
      vectorString(vector, 'ceremony/verificationCode'),
    );
    expect(
      session.outcomeMac(
        pairingId: pairingId,
        nonce: vectorBytes(vector, 'inputs/recoveryNonce'),
        fingerprint: vectorBytes(vector, 'ceremony/controllerFingerprint'),
      ),
      vectorString(vector, 'ceremony/recoveryMac'),
    );
    expect(
      hex(session.encrypt(
        Uint8List.fromList(
          utf8.encode(vectorString(vector, 'inputs/payload')),
        ),
        nonce: vectorBytes(vector, 'inputs/channelNonce'),
      )),
      vectorString(vector, 'channel/ciphertext'),
    );
  });

  test('C1-P02 una conferma alterata non produce il segreto', () {
    final password = passwordScalars(longCode, salt);
    final exchange = spake2PlusStart(
      password: password,
      pairingId: pairingId,
      ephemeralScalar: _scalarFromHex(vectorString(vector, 'inputs/proverEphemeral')),
    );
    final confirmV = vectorBytes(vector, 'ceremony/confirmV');
    confirmV[0] ^= 0x01;
    expect(
      pairingErrorCode(
        () => exchange.finish(vectorBytes(vector, 'ceremony/shareV'), confirmV),
      ),
      PairingErrorCode.confirmationFailed,
    );
  });
}

BigInt _scalarFromHex(String value) => BigInt.parse(value, radix: 16);

Uint8List _scalar(BigInt value) => fromHex(
      value.toRadixString(16).padLeft(64, '0'),
    );
