import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:pointycastle/ecc/api.dart';
import 'package:totum_flutter/identity/device_key.dart' show p256;
import 'package:totum_flutter/pairing/spake2plus.dart';

/// Verifier SPAKE2+ P-256 usato dalle prove del flusso.
///
/// Ripete il lato hub di D12 con le stesse primitive del client: serve a
/// esercitare la macchina del pairing, non a validare i vettori dorati, che
/// sono già fissati dai test del repository pubblico.
final class HubVerifier {
  HubVerifier({
    required this.w0,
    required this.w1,
    required this.pairingId,
  });

  final BigInt w0;
  final BigInt w1;
  final String pairingId;

  HubExchange start(
    Uint8List sharePBytes, {
    BigInt? ephemeralScalar,
    Random? random,
  }) {
    final shareP = _decodePoint(sharePBytes).point;
    if (shareP.isInfinity) {
      throw StateError('shareP identità');
    }
    final y = ephemeralScalar ?? _randomScalar(random ?? Random.secure());
    final yG = p256.G * y;
    final w0N = _decodePoint(spake2N).point * w0;
    if (yG == null || w0N == null) {
      throw StateError('shareV non calcolabile');
    }
    final shareV = yG + w0N;
    final w0M = _decodePoint(spake2M).point * w0;
    if (shareV == null || w0M == null) {
      throw StateError('punto intermedio non calcolabile');
    }
    final tmp = shareP - w0M;
    final z = tmp == null ? null : tmp * y;
    final l = p256.G * w1;
    final v = l == null ? null : l * y;
    if (z == null || v == null || z.isInfinity || v.isInfinity) {
      throw StateError('punto intermedio non valido');
    }
    final shareVBytes = shareV.getEncoded(false);
    final m = _decodePoint(spake2M).point;
    final n = _decodePoint(spake2N).point;
    final transcript = _transcript(
      context: pairingContext(pairingId),
      shareP: sharePBytes,
      shareV: shareVBytes,
      z: z.getEncoded(false),
      v: v.getEncoded(false),
      m: m.getEncoded(false),
      n: n.getEncoded(false),
      w0: _scalarBytes(w0),
    );
    final kMain = sha256(transcript);
    final confirmationKeys = hkdfSha256(
      kMain,
      utf8.encode('ConfirmationKeys'),
      64,
    );
    final sessionKey = hkdfSha256(kMain, utf8.encode('SharedKey'), 32);
    return HubExchange(
      shareV: shareVBytes,
      confirmV: hmacSha256(confirmationKeys.sublist(32, 64), sharePBytes),
      expectedConfirmP:
          hmacSha256(confirmationKeys.sublist(0, 32), shareVBytes),
      sessionKey: sessionKey,
    );
  }
}

/// Risposta e attesa del verifier per una cerimonia.
final class HubExchange {
  HubExchange({
    required this.shareV,
    required this.confirmV,
    required this.expectedConfirmP,
    required this.sessionKey,
  });

  final Uint8List shareV;
  final Uint8List confirmV;
  final Uint8List expectedConfirmP;
  final Uint8List sessionKey;

  bool accepts(Uint8List confirmP) =>
      constantTimeEqual(expectedConfirmP, confirmP);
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
  return Uint8List.fromList([
    for (var i = 0; i < 32; i++)
      int.parse(hex.substring(i * 2, i * 2 + 2), radix: 16),
  ]);
}

Uint8List _le64(int value) {
  final bytes = Uint8List(8);
  ByteData.sublistView(bytes).setUint64(0, value, Endian.little);
  return bytes;
}

BigInt _bytesToBigInt(List<int> bytes) =>
    bytes.isEmpty ? BigInt.zero : BigInt.parse(
        bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join(),
        radix: 16,
      );

({ECPoint point}) _decodePoint(List<int> bytes) {
  if (bytes.length == 33 && (bytes[0] == 0x02 || bytes[0] == 0x03)) {
    final x = _bytesToBigInt(bytes.sublist(1));
    return (point: p256.curve.decompressPoint(bytes[0] & 1, x));
  }
  if (bytes.length == 65 && bytes[0] == 0x04) {
    return (
      point: p256.curve.createPoint(
        _bytesToBigInt(bytes.sublist(1, 33)),
        _bytesToBigInt(bytes.sublist(33)),
      ),
    );
  }
  throw StateError('codifica SEC1 non ammessa');
}

BigInt _randomScalar(Random random) {
  while (true) {
    final candidate = _bytesToBigInt(
      List<int>.generate(32, (_) => random.nextInt(256)),
    );
    if (candidate > BigInt.zero && candidate < p256.n) {
      return candidate;
    }
  }
}
