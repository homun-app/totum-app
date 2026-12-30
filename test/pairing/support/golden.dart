import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as crypto;
import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/pairing/pairing_exception.dart';

/// Percorso dei vettori dorati rispetto alla radice del pacchetto.
const String goldenVectorPath =
    'test/pairing/vectors/d12-pairing-vectors-v1.json';

const String goldenSourcePath = 'test/pairing/vectors/source.json';

/// Carica il vettore dorato e ne verifica la provenienza dichiarata.
Map<String, Object?> loadGoldenVector() {
  final bytes = File(goldenVectorPath).readAsBytesSync();
  final source =
      jsonDecode(File(goldenSourcePath).readAsStringSync()) as Map<String, Object?>;
  final digest = crypto.sha256.convert(bytes).toString();
  if (digest != source['sha256']) {
    throw StateError('hash dei vettori diverso da quello dichiarato');
  }
  final decoded = jsonDecode(utf8.decode(bytes));
  if (decoded is! Map<String, Object?>) {
    throw StateError('vettore non è un oggetto JSON');
  }
  return decoded;
}

/// Copia esadecimale minuscola dei byte.
String hex(List<int> bytes) =>
    bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();

/// Legge un campo annidato del vettore, separando i livelli con `/`.
Object? field(Map<String, Object?> vector, String path) {
  Object? current = vector;
  for (final part in path.split('/')) {
    if (current is! Map<String, Object?>) {
      throw StateError('percorso $path non presente');
    }
    current = current[part];
  }
  return current;
}

/// Decodifica esadecimale minuscola di lunghezza pari.
Uint8List fromHex(String value) {
  if (value.length.isOdd) {
    throw StateError('esadecimale di lunghezza dispari');
  }
  return Uint8List.fromList([
    for (var i = 0; i < value.length; i += 2)
      int.parse(value.substring(i, i + 2), radix: 16),
  ]);
}

/// Legge un campo esadecimale del vettore come byte.
Uint8List vectorBytes(Map<String, Object?> vector, String path) {
  final value = field(vector, path);
  if (value is! String) {
    throw StateError('campo $path non esadecimale');
  }
  return fromHex(value);
}

/// Legge un campo stringa del vettore.
String vectorString(Map<String, Object?> vector, String path) {
  final value = field(vector, path);
  if (value is! String) {
    throw StateError('campo $path non stringa');
  }
  return value;
}

/// Esegue [action] e restituisce il codice dell'eccezione di pairing.
PairingErrorCode pairingErrorCode(void Function() action) {
  try {
    action();
  } on PairingException catch (error) {
    return error.code;
  }
  fail('attesa PairingException');
}
