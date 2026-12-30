import 'dart:convert';
import 'dart:typed_data';

import 'package:pointycastle/digests/sha256.dart';

import 'identity_exception.dart';

final _lowerHex = RegExp(r'^[0-9a-f]+$');
final _compressedPoint = RegExp(r'^0[23][0-9a-f]{64}$');
final _control = RegExp(r'[\u0000-\u001f\u007f-\u009f]');

const maxDisplayNameChars = 64;

bool isLowerHex(String value, int length) =>
    value.length == length && _lowerHex.hasMatch(value);

bool isCompressedPublicKey(String value) => _compressedPoint.hasMatch(value);

bool isValidDisplayName(String value) {
  if (value.isEmpty) return false;
  if (value.runes.length > maxDisplayNameChars) return false;
  return !_control.hasMatch(value);
}

String encodeHex(List<int> bytes) =>
    bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

Uint8List decodeHex(String value) {
  if (value.isEmpty || value.length.isOdd || !_lowerHex.hasMatch(value)) {
    throw const IdentityException(
      IdentityErrorCode.invalidValue,
      'esadecimale non canonico',
    );
  }
  final bytes = Uint8List(value.length ~/ 2);
  for (var i = 0; i < bytes.length; i++) {
    bytes[i] = int.parse(value.substring(i * 2, i * 2 + 2), radix: 16);
  }
  return bytes;
}

/// Decodifica base64 standard e pretende la forma canonica, così un record
/// riscritto è identico a quello letto.
Uint8List decodeCanonicalBase64(String value) {
  Uint8List bytes;
  try {
    bytes = base64.decode(value);
  } on FormatException {
    throw const IdentityException(
      IdentityErrorCode.invalidValue,
      'base64 non valido',
    );
  }
  if (bytes.isEmpty || base64.encode(bytes) != value) {
    throw const IdentityException(
      IdentityErrorCode.invalidValue,
      'base64 non canonico',
    );
  }
  return bytes;
}

Uint8List sha256(List<int> bytes) =>
    SHA256Digest().process(Uint8List.fromList(bytes));

/// PEM canonico a 64 colonne con terminazione a capo.
String encodePem(String label, Uint8List der) {
  final text = base64.encode(der);
  final buffer = StringBuffer('-----BEGIN $label-----\n');
  for (var i = 0; i < text.length; i += 64) {
    final end = i + 64 < text.length ? i + 64 : text.length;
    buffer.writeln(text.substring(i, end));
  }
  buffer.writeln('-----END $label-----');
  return buffer.toString();
}

/// Impronta breve `SHA-256[..8]` in esadecimale minuscolo, come in D12.
String shortFingerprint(List<int> bytes) =>
    encodeHex(sha256(bytes).sublist(0, 8));

void expectOnlyKeys(Map<String, Object?> json, Set<String> allowed) {
  for (final key in json.keys) {
    if (!allowed.contains(key)) {
      throw IdentityException(
        IdentityErrorCode.unknownField,
        'campo non previsto: $key',
      );
    }
  }
}

String requireString(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is! String) {
    throw IdentityException(
      IdentityErrorCode.invalidValue,
      'campo $key: stringa attesa',
    );
  }
  return value;
}

int requireInt(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is! int) {
    throw IdentityException(
      IdentityErrorCode.invalidValue,
      'campo $key: intero atteso',
    );
  }
  return value;
}

int requireSchemaVersion(Map<String, Object?> json) {
  final version = requireInt(json, 'schemaVersion');
  if (version == 1) return version;
  if (version > 1) {
    throw IdentityException(
      IdentityErrorCode.unsupportedSchema,
      'schema $version non compreso',
    );
  }
  throw const IdentityException(
    IdentityErrorCode.invalidValue,
    'schemaVersion non ammesso',
  );
}

Map<String, Object?> requireObject(Object? value, String key) {
  if (value is! Map<String, Object?>) {
    throw IdentityException(
      IdentityErrorCode.invalidValue,
      'campo $key: oggetto atteso',
    );
  }
  return value;
}

List<Object?> requireList(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is! List<Object?>) {
    throw IdentityException(
      IdentityErrorCode.invalidValue,
      'campo $key: lista attesa',
    );
  }
  return value;
}
