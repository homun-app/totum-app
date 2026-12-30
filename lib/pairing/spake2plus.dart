import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:pointycastle/api.dart';
import 'package:pointycastle/digests/sha256.dart';
import 'package:pointycastle/ecc/api.dart';
import 'package:pointycastle/key_derivators/api.dart';
import 'package:pointycastle/key_derivators/hkdf.dart';
import 'package:pointycastle/key_derivators/pbkdf2.dart';
import 'package:pointycastle/macs/hmac.dart';

import '../identity/device_key.dart' show p256;
import 'pairing_exception.dart';

/// Lunghezze e costanti della cerimonia SPAKE2+ di D12.
const int pairingIdBytes = 16;
const int challengeBytes = 32;
const int saltBytes = 16;
const int fingerprintBytes = 8;
const int publicKeyBytes = 33;
const int outcomeNonceBytes = 16;
const int channelNonceBytes = 12;
const int maxChannelPlaintextBytes = 4096;
const int verificationCodeDigits = 8;
const int shortCodeDigits = 6;
const int pbkdf2Rounds = 1000;

const String contextPrefix = 'totum-e2/v1/pairing;id=';
const String channelKeyLabel = 'totum-e2/v1/pairing-channel/aead-key';
const String recoveryKeyLabel = 'totum-e2/v1/recovery/mac-key';
const String verifyKeyLabel = 'totum-e2/v1/verify/mac-key';
const String recoveryOutcomeLabel = 'totum-e2/v1/recovery/outcome';
const String shortCodeLabel = 'totum-e2/v1/pairing/short-code';
final List<int> proverId = utf8.encode('totum-controller');
final List<int> verifierId = utf8.encode('totum-hub');

/// Costanti SPAKE2+ P-256 di RFC 9382 §4, in codifica SEC1 compressa.
final Uint8List spake2M = Uint8List.fromList(const [
  0x02, 0x88, 0x6e, 0x2f, 0x97, 0xac, 0xe4, 0x6e, 0x55, 0xba, 0x9d, 0xd7,
  0x24, 0x25, 0x79, 0xf2, 0x99, 0x3b, 0x64, 0xe1, 0x6e, 0xf3, 0xdc, 0xab,
  0x95, 0xaf, 0xd4, 0x97, 0x33, 0x3d, 0x8f, 0xa1, 0x2f,
]);

final Uint8List spake2N = Uint8List.fromList(const [
  0x03, 0xd8, 0xbb, 0xd6, 0xc6, 0x39, 0xc6, 0x29, 0x37, 0xb0, 0x4d, 0x99,
  0x7f, 0x38, 0xc3, 0x77, 0x07, 0x19, 0xc6, 0x29, 0xd7, 0x01, 0x4d, 0x49,
  0xa2, 0x4b, 0x4f, 0x98, 0xba, 0xa1, 0x29, 0x2b, 0x49,
]);

final BigInt _fieldPrime = BigInt.parse(
  'ffffffff00000001000000000000000000000000ffffffffffffffffffffffff',
  radix: 16,
);

/// I due codici della finestra, derivati dalla sola challenge.
final class PairingCodes {
  const PairingCodes({required this.long, required this.short});

  /// Challenge in esadecimale minuscolo, per il QR.
  final String long;

  /// Sei cifre decimali, per l'inserimento manuale.
  final String short;
}

/// Deriva i due codici dalla challenge del record.
PairingCodes pairingCodes(String challengeHex) {
  final challenge = _strictHex(challengeHex, challengeBytes);
  final digest = hmacSha256(challenge, utf8.encode(shortCodeLabel));
  final value = _bytesToBigInt(digest.sublist(0, 8)) % BigInt.from(1000000);
  return PairingCodes(
    long: challengeHex,
    short: value.toString().padLeft(shortCodeDigits, '0'),
  );
}

/// Scalari `w0` e `w1` derivati dalla password rafforzata.
final class PasswordScalars {
  const PasswordScalars(this.w0, this.w1);

  final BigInt w0;
  final BigInt w1;

  @override
  String toString() => 'PasswordScalars(..)';
}

/// Deriva `w0` e `w1` da un codice e dal `salt` del record.
///
/// La composizione dell'ingresso segue RFC 9383 §3.2 e le due metà da 40 byte
/// dell'uscita PBKDF2-HMAC-SHA256 sono ridotte modulo l'ordine del gruppo.
PasswordScalars passwordScalars(String code, String saltHex) {
  final salt = _strictHex(saltHex, saltBytes);
  final input = BytesBuilder(copy: false)
    ..add(_le64(code.length))
    ..add(utf8.encode(code))
    ..add(_le64(proverId.length))
    ..add(proverId)
    ..add(_le64(verifierId.length))
    ..add(verifierId);
  final derivator = PBKDF2KeyDerivator(HMac.withDigest(SHA256Digest()))
    ..init(Pbkdf2Parameters(Uint8List.fromList(salt), pbkdf2Rounds, 80));
  final output = derivator.process(input.takeBytes());
  return PasswordScalars(
    _bytesToBigInt(output.sublist(0, 40)) % p256.n,
    _bytesToBigInt(output.sublist(40, 80)) % p256.n,
  );
}

/// Contesto SPAKE2+ condiviso, legato alla cerimonia.
List<int> pairingContext(String pairingId) =>
    utf8.encode('$contextPrefix$pairingId');

/// Primo messaggio del controller.
final class Spake2PlusExchange {
  Spake2PlusExchange._(
    this.shareP,
    this._x,
    this._password,
    this._context,
  );

  /// Share `shareP = x*G + w0*M` in codifica non compressa.
  final Uint8List shareP;

  final BigInt _x;
  final PasswordScalars _password;
  final List<int> _context;

  @override
  String toString() => 'Spake2PlusExchange(..)';

  /// Verifica `confirmV` e deriva `K_shared` e `confirmP`.
  Spake2PlusOutput finish(Uint8List shareV, Uint8List confirmV) {
    final shareVPoint = _decodeSec1Point(shareV);
    final n = _decodeSec1Point(spake2N);
    final w0N = n * _password.w0;
    if (w0N == null) {
      throw const PairingException(
        PairingErrorCode.confirmationFailed,
        'punto intermedio della cerimonia non valido',
      );
    }
    final tmp = shareVPoint - w0N;
    final z = tmp == null ? null : tmp * _x;
    final v = tmp == null ? null : tmp * _password.w1;
    if (z == null || v == null || z.isInfinity || v.isInfinity) {
      throw const PairingException(
        PairingErrorCode.confirmationFailed,
        'punto intermedio della cerimonia non valido',
      );
    }
    final m = _decodeSec1Point(spake2M);
    final transcript = _transcript(
      context: _context,
      shareP: shareP,
      shareV: shareV,
      z: z.getEncoded(false),
      v: v.getEncoded(false),
      m: m.getEncoded(false),
      n: n.getEncoded(false),
      w0: _scalarBytes(_password.w0),
    );
    final kMain = sha256(transcript);
    final confirmationKeys = _hkdfSha256(
      kMain,
      utf8.encode('ConfirmationKeys'),
      64,
    );
    final shared = _hkdfSha256(kMain, utf8.encode('SharedKey'), 32);
    final expectedConfirmV = hmacSha256(
      confirmationKeys.sublist(32, 64),
      shareP,
    );
    if (!_constantTimeEqual(expectedConfirmV, confirmV)) {
      throw const PairingException(
        PairingErrorCode.confirmationFailed,
        'conferma del verifier non verificata',
      );
    }
    final confirmP = hmacSha256(
      confirmationKeys.sublist(0, 32),
      shareV,
    );
    return Spake2PlusOutput(shared, confirmP);
  }
}

/// Esito dello scambio: `K_shared` e la conferma del controller.
final class Spake2PlusOutput {
  Spake2PlusOutput(this.sessionKey, this.confirmP);

  /// Segreto condiviso `K_shared` di 32 byte.
  final Uint8List sessionKey;

  /// Conferma `confirmP` da inviare al verifier.
  final Uint8List confirmP;

  @override
  String toString() => 'Spake2PlusOutput(..)';
}

/// Avvia il ruolo di prover del controller.
///
/// [ephemeralScalar] esiste soltanto per riprodurre i vettori dorati: con un
/// valore deterministico la cerimonia perde ogni sicurezza e il campo non va
/// usato fuori dalle prove.
Spake2PlusExchange spake2PlusStart({
  required PasswordScalars password,
  required String pairingId,
  Random? random,
  BigInt? ephemeralScalar,
}) {
  final x = ephemeralScalar ?? _randomScalar(random ?? Random.secure());
  if (x <= BigInt.zero || x >= p256.n) {
    throw const PairingException(
      PairingErrorCode.invalidState,
      'scalare ephemero fuori intervallo',
    );
  }
  final xG = p256.G * x;
  final m = _decodeSec1Point(spake2M);
  final w0M = m * password.w0;
  if (xG == null || w0M == null) {
    throw const PairingException(
      PairingErrorCode.invalidState,
      'share del controller non calcolabile',
    );
  }
  final shareP = xG + w0M;
  if (shareP == null || shareP.isInfinity) {
    throw const PairingException(
      PairingErrorCode.invalidState,
      'share del controller non calcolabile',
    );
  }
  return Spake2PlusExchange._(
    shareP.getEncoded(false),
    x,
    password,
    pairingContext(pairingId),
  );
}

Uint8List hmacSha256(List<int> key, List<int> message) {
  final mac = HMac.withDigest(SHA256Digest())
    ..init(KeyParameter(Uint8List.fromList(key)));
  return mac.process(Uint8List.fromList(message));
}

Uint8List sha256(List<int> bytes) =>
    SHA256Digest().process(Uint8List.fromList(bytes));

Uint8List hkdfSha256(List<int> ikm, List<int> info, int length) =>
    _hkdfSha256(ikm, info, length);

String encodeHexLower(List<int> bytes) =>
    bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();

Uint8List decodeHexLower(String value, int expectedBytes) =>
    Uint8List.fromList(_strictHex(value, expectedBytes));

bool constantTimeEqual(List<int> left, List<int> right) =>
    _constantTimeEqual(left, right);

/// Verifica che [value] sia un punto compresso valido e non identità.
Uint8List ensureCompressedPublicKey(String value) {
  final bytes = Uint8List.fromList(_strictHex(value, publicKeyBytes));
  final point = _decodeSec1Point(bytes);
  if (point.isInfinity) {
    throw const PairingException(
      PairingErrorCode.invalidPublicKey,
      'chiave pubblica identità',
    );
  }
  return bytes;
}

Uint8List _hkdfSha256(List<int> ikm, List<int> info, int length) {
  final derivator = HKDFKeyDerivator(SHA256Digest())
    ..init(
      HkdfParameters(
        Uint8List.fromList(ikm),
        length,
        null,
        Uint8List.fromList(info),
      ),
    );
  final output = Uint8List(length);
  final written = derivator.deriveKey(null, 0, output, 0);
  if (written != length) {
    throw const PairingException(
      PairingErrorCode.invalidState,
      'derivazione HKDF di lunghezza inattesa',
    );
  }
  return output;
}

List<int> _transcript({
  required List<int> context,
  required List<int> shareP,
  required List<int> shareV,
  required List<int> z,
  required List<int> v,
  required List<int> m,
  required List<int> n,
  required List<int> w0,
}) {
  final builder = BytesBuilder(copy: false);
  for (final field in [context, proverId, verifierId, m, n, shareP, shareV, z, v, w0]) {
    builder
      ..add(_le64(field.length))
      ..add(field);
  }
  return builder.takeBytes();
}

Uint8List _scalarBytes(BigInt value) {
  final hex = value.toRadixString(16).padLeft(64, '0');
  return decodeHexLower(hex, 32);
}

BigInt _bytesToBigInt(List<int> bytes) {
  if (bytes.isEmpty) return BigInt.zero;
  return BigInt.parse(encodeHexLower(bytes), radix: 16);
}

Uint8List _le64(int value) {
  final bytes = Uint8List(8);
  ByteData.sublistView(bytes).setUint64(0, value, Endian.little);
  return bytes;
}

BigInt _randomScalar(Random random) {
  while (true) {
    final bytes = Uint8List.fromList(
      List<int>.generate(32, (_) => random.nextInt(256)),
    );
    final candidate = _bytesToBigInt(bytes);
    if (candidate > BigInt.zero && candidate < p256.n) {
      bytes.fillRange(0, bytes.length, 0);
      return candidate;
    }
  }
}

ECPoint _decodeSec1Point(List<int> bytes) {
  if (bytes.length == 33 && (bytes[0] == 0x02 || bytes[0] == 0x03)) {
    final x = _bytesToBigInt(bytes.sublist(1));
    if (x >= _fieldPrime) {
      throw const PairingException(
        PairingErrorCode.invalidPublicKey,
        'coordinata fuori dal campo',
      );
    }
    try {
      return p256.curve.decompressPoint(bytes[0] & 1, x);
    } on ArgumentError {
      throw const PairingException(
        PairingErrorCode.invalidPublicKey,
        'punto compresso non sulla curva',
      );
    }
  }
  if (bytes.length == 65 && bytes[0] == 0x04) {
    final x = _bytesToBigInt(bytes.sublist(1, 33));
    final y = _bytesToBigInt(bytes.sublist(33, 65));
    if (x >= _fieldPrime || y >= _fieldPrime || !_isOnCurve(x, y)) {
      throw const PairingException(
        PairingErrorCode.invalidPublicKey,
        'punto non compresso non sulla curva',
      );
    }
    return p256.curve.createPoint(x, y);
  }
  throw const PairingException(
    PairingErrorCode.invalidPublicKey,
    'codifica SEC1 non ammessa',
  );
}

bool _isOnCurve(BigInt x, BigInt y) {
  final a = p256.curve.a!.toBigInteger()!;
  final b = p256.curve.b!.toBigInteger()!;
  final left = (y * y) % _fieldPrime;
  final right =
      (((x * x) % _fieldPrime * x) + a * x + b) % _fieldPrime;
  return left == right;
}

bool _constantTimeEqual(List<int> left, List<int> right) {
  if (left.length != right.length) return false;
  var difference = 0;
  for (var i = 0; i < left.length; i++) {
    difference |= left[i] ^ right[i];
  }
  return difference == 0;
}

List<int> _strictHex(String value, int expectedBytes) {
  if (value.length != expectedBytes * 2 ||
      !RegExp(r'^[0-9a-f]+$').hasMatch(value)) {
    throw PairingException(
      PairingErrorCode.invalidHex,
      'esadecimale minuscolo atteso di ${expectedBytes * 2} cifre',
    );
  }
  final bytes = Uint8List(expectedBytes);
  for (var i = 0; i < expectedBytes; i++) {
    bytes[i] = int.parse(value.substring(i * 2, i * 2 + 2), radix: 16);
  }
  return bytes;
}
