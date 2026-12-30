import 'dart:math';
import 'dart:typed_data';

import 'package:pointycastle/api.dart';
import 'package:pointycastle/block/aes.dart';
import 'package:pointycastle/block/modes/gcm.dart';

import 'pairing_exception.dart';
import 'payload.dart';
import 'spake2plus.dart';

/// Ciò che il computer cifra per il telefono (AD-082).
const String hubChannelLabel = ';hub-channel';

/// Chiavi della sessione stabilita e canale provvisorio AES-256-GCM.
///
/// Il segreto e le chiavi derivate vivono solo in memoria: [`close`] azzera i
/// buffer nel modo migliore consentito da Dart. La rappresentazione di
/// [`toString`] non espone alcun valore.
final class PairingSession {
  PairingSession._(
    this._shared,
    this._channelKey,
    this._recoveryKey,
    this._verifyKey,
    this._aad,
  );

  /// Deriva le chiavi da `K_shared` con le etichette di D12.
  factory PairingSession.fromSharedKey(
    Uint8List sessionKey,
    String pairingId,
  ) {
    if (sessionKey.length != 32) {
      throw const PairingException(
        PairingErrorCode.invalidState,
        'segreto condiviso di lunghezza inattesa',
      );
    }
    final shared = Uint8List.fromList(sessionKey);
    final channelKey = hkdfSha256(shared, utf8Bytes(channelKeyLabel), 32);
    final recoveryKey = hkdfSha256(shared, utf8Bytes(recoveryKeyLabel), 32);
    final verifyKey = hkdfSha256(shared, utf8Bytes(verifyKeyLabel), 32);
    return PairingSession._(
      shared,
      channelKey,
      recoveryKey,
      verifyKey,
      Uint8List.fromList(pairingContext(pairingId)),
    );
  }

  final Uint8List _shared;
  final Uint8List _channelKey;
  final Uint8List _recoveryKey;
  final Uint8List _verifyKey;
  final Uint8List _aad;

  @override
  String toString() => 'PairingSession(..)';

  /// Cifra un messaggio del canale; la nonce è in testa al risultato.
  ///
  /// [label] separa ciò che manda il computer da ciò che manda il telefono:
  /// la chiave è la stessa, i dati autenticati no.
  Uint8List encrypt(
    Uint8List plaintext, {
    Uint8List? nonce,
    Random? random,
    String label = '',
  }) {
    if (plaintext.length > maxChannelPlaintextBytes) {
      throw const PairingException(
        PairingErrorCode.channelRejected,
        'testo oltre il limite del canale',
      );
    }
    final value = nonce ?? _randomNonce(random ?? Random.secure());
    if (value.length != channelNonceBytes) {
      throw const PairingException(
        PairingErrorCode.channelRejected,
        'nonce del canale di lunghezza errata',
      );
    }
    final cipher = GCMBlockCipher(AESEngine())
      ..init(
        true,
        AEADParameters(
          KeyParameter(_channelKey),
          128,
          value,
          _aadFor(label),
        ),
      );
    final sealed = cipher.process(plaintext);
    final message = Uint8List(channelNonceBytes + sealed.length)
      ..setRange(0, channelNonceBytes, value)
      ..setRange(channelNonceBytes, channelNonceBytes + sealed.length, sealed);
    return message;
  }

  /// Decifra un messaggio del canale.
  Uint8List decrypt(Uint8List message, {String label = ''}) {
    if (message.length <= channelNonceBytes) {
      throw const PairingException(
        PairingErrorCode.channelRejected,
        'messaggio troppo corto',
      );
    }
    if (message.length >
        channelNonceBytes + maxChannelPlaintextBytes + 16) {
      throw const PairingException(
        PairingErrorCode.channelRejected,
        'messaggio oltre il limite del canale',
      );
    }
    final nonce = message.sublist(0, channelNonceBytes);
    final sealed = message.sublist(channelNonceBytes);
    final cipher = GCMBlockCipher(AESEngine())
      ..init(
        false,
        AEADParameters(
          KeyParameter(_channelKey),
          128,
          nonce,
          _aadFor(label),
        ),
      );
    try {
      return cipher.process(sealed);
    } on InvalidCipherTextException {
      throw const PairingException(
        PairingErrorCode.channelRejected,
        'decifratura rifiutata',
      );
    }
  }

  Uint8List _aadFor(String label) =>
      Uint8List.fromList(<int>[..._aad, ...utf8Bytes(label)]);

  /// Apre e convalida la descrizione del controller dal canale.
  ControllerPayload open(Uint8List message) =>
      ControllerPayload.decode(decrypt(message));

  /// Codice di verifica di 8 cifre sulle due chiavi pubbliche.
  ///
  /// L'offset del troncamento è `digest[19]`, come nel daemon: una deviazione
  /// condivisa da RFC 4226 §5.3, che su SHA-256 userebbe l'ultimo byte.
  String verificationCode({
    required List<int> hubPublicKey,
    required List<int> controllerPublicKey,
  }) {
    if (hubPublicKey.length != publicKeyBytes ||
        controllerPublicKey.length != publicKeyBytes) {
      throw const PairingException(
        PairingErrorCode.invalidPublicKey,
        'chiave pubblica fuori formato',
      );
    }
    final message = BytesBuilder(copy: false)
      ..add(hubPublicKey)
      ..add(controllerPublicKey)
      ..add(_shared);
    final digest = hmacSha256(_verifyKey, message.takeBytes());
    final offset = digest[19] & 0x0f;
    final value = ((digest[offset] << 24) |
            (digest[offset + 1] << 16) |
            (digest[offset + 2] << 8) |
            digest[offset + 3]) &
        0x7fffffff;
    return (value % 100000000).toString().padLeft(verificationCodeDigits, '0');
  }

  /// MAC dell'esito legato a pairing, nonce e impronta del controller.
  String outcomeMac({
    required String pairingId,
    required List<int> nonce,
    required List<int> fingerprint,
  }) {
    if (nonce.length != outcomeNonceBytes ||
        fingerprint.length != fingerprintBytes) {
      throw const PairingException(
        PairingErrorCode.invalidState,
        'materiale dell\'esito fuori formato',
      );
    }
    final message = BytesBuilder(copy: false)
      ..add(utf8Bytes(recoveryOutcomeLabel))
      ..add(utf8Bytes(pairingId))
      ..add(utf8Bytes(encodeHexLower(nonce)))
      ..add(utf8Bytes(encodeHexLower(fingerprint)));
    return encodeHexLower(hmacSha256(_recoveryKey, message.takeBytes()));
  }

  /// Azzera i buffer della sessione nel modo migliore consentito da Dart.
  void close() {
    _shared.fillRange(0, _shared.length, 0);
    _channelKey.fillRange(0, _channelKey.length, 0);
    _recoveryKey.fillRange(0, _recoveryKey.length, 0);
    _verifyKey.fillRange(0, _verifyKey.length, 0);
  }
}

Uint8List _randomNonce(Random random) => Uint8List.fromList(
      List<int>.generate(channelNonceBytes, (_) => random.nextInt(256)),
    );

List<int> utf8Bytes(String value) => value.codeUnits;
