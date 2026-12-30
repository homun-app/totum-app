import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/pairing/pairing_exception.dart';
import 'package:totum_flutter/pairing/pairing_session.dart';
import 'package:totum_flutter/pairing/spake2plus.dart';

import 'support/golden.dart';

void main() {
  final vector = loadGoldenVector();
  final pairingId = vectorString(vector, 'inputs/pairingId');
  final sharedKey = vectorBytes(vector, 'ceremony/sharedKey');
  final payload = Uint8List.fromList(
    utf8.encode(vectorString(vector, 'inputs/payload')),
  );
  final ciphertext = vectorBytes(vector, 'channel/ciphertext');
  final channelNonce = vectorBytes(vector, 'inputs/channelNonce');

  test('C1-P03 il canale decifra e ricifra il messaggio noto', () {
    final session = PairingSession.fromSharedKey(sharedKey, pairingId);
    expect(session.decrypt(ciphertext), payload);
    expect(
      hex(session.encrypt(payload, nonce: channelNonce)),
      vectorString(vector, 'channel/ciphertext'),
    );
  });

  test('C1-P03 un messaggio alterato è rifiutato', () {
    final session = PairingSession.fromSharedKey(sharedKey, pairingId);
    final tampered = Uint8List.fromList(ciphertext);
    tampered[tampered.length - 1] ^= 0x01;
    expect(
      pairingErrorCode(() => session.decrypt(tampered)),
      PairingErrorCode.channelRejected,
    );
    expect(
      pairingErrorCode(
        () => session.decrypt(ciphertext.sublist(0, channelNonceBytes)),
      ),
      PairingErrorCode.channelRejected,
    );
  });

  test('C1-P03 l\'AAD di un\'altra finestra è rifiutato', () {
    final other = PairingSession.fromSharedKey(
      sharedKey,
      'aa' * pairingIdBytes,
    );
    expect(
      pairingErrorCode(() => other.decrypt(ciphertext)),
      PairingErrorCode.channelRejected,
    );
  });

  test('C1-P03 nonce e testo oltre i limiti sono rifiutati', () {
    final session = PairingSession.fromSharedKey(sharedKey, pairingId);
    expect(
      pairingErrorCode(
        () => session.encrypt(
          payload,
          nonce: Uint8List(channelNonceBytes - 1),
        ),
      ),
      PairingErrorCode.channelRejected,
    );
    expect(
      pairingErrorCode(
        () => session.encrypt(Uint8List(maxChannelPlaintextBytes + 1)),
      ),
      PairingErrorCode.channelRejected,
    );
    expect(
      pairingErrorCode(
        () => session.decrypt(
          Uint8List(channelNonceBytes + maxChannelPlaintextBytes + 17),
        ),
      ),
      PairingErrorCode.channelRejected,
    );
  });

  test('C1-P03 la chiusura azzera le chiavi e non espone valori', () {
    final session = PairingSession.fromSharedKey(sharedKey, pairingId);
    final text = session.toString();
    expect(text, isNot(contains(vectorString(vector, 'ceremony/sharedKey'))));
    expect(text, isNot(contains(vectorString(vector, 'ceremony/channelKey'))));
    session.close();
    expect(
      pairingErrorCode(() => session.decrypt(ciphertext)),
      PairingErrorCode.channelRejected,
    );
  });
}
