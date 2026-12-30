import 'dart:convert';
import 'dart:typed_data';

import '../identity/validation.dart';
import 'pairing_exception.dart';
import 'spake2plus.dart';

/// Descrizione del controller che viaggia nel canale provvisorio.
///
/// I campi sono già validati: nome stampabile, punto compresso non identità e
/// nonce di 16 byte. La rappresentazione di [`toString`] non espone mai la
/// nonce.
final class ControllerPayload {
  const ControllerPayload({
    required this.name,
    required this.publicKey,
    required this.recoveryNonce,
  });

  static const int schemaVersion = 1;
  static const Set<String> _fields = {
    'schemaVersion',
    'name',
    'publicKey',
    'recoveryNonce',
  };

  final String name;
  final String publicKey;
  final String recoveryNonce;

  /// Documento canonico: stesso ordine di campi del tipo Rust di D12.
  Uint8List encode() => Uint8List.fromList(
        utf8.encode(
          jsonEncode({
            'schemaVersion': schemaVersion,
            'name': name,
            'publicKey': publicKey,
            'recoveryNonce': recoveryNonce,
          }),
        ),
      );

  /// Impronta breve `SHA-256[..8]` della chiave pubblica.
  String get fingerprint =>
      shortFingerprint(decodeHexLower(publicKey, publicKeyBytes));

  static ControllerPayload decode(Uint8List bytes) {
    Object? decoded;
    try {
      decoded = jsonDecode(utf8.decode(bytes));
    } on FormatException {
      throw const PairingException(
        PairingErrorCode.invalidPayload,
        'descrizione del controller non interpretabile',
      );
    }
    if (decoded is! Map<String, Object?>) {
      throw const PairingException(
        PairingErrorCode.invalidPayload,
        'descrizione del controller non è un oggetto',
      );
    }
    for (final key in decoded.keys) {
      if (!_fields.contains(key)) {
        throw PairingException(
          PairingErrorCode.invalidPayload,
          'campo non previsto: $key',
        );
      }
    }
    final version = decoded['schemaVersion'];
    if (version is! int) {
      throw const PairingException(
        PairingErrorCode.invalidPayload,
        'schemaVersion mancante o non intero',
      );
    }
    if (version > schemaVersion) {
      throw PairingException(
        PairingErrorCode.unsupportedSchema,
        'schema $version non compreso',
      );
    }
    if (version != schemaVersion) {
      throw const PairingException(
        PairingErrorCode.invalidPayload,
        'schemaVersion non ammesso',
      );
    }
    final name = decoded['name'];
    if (name is! String || !isValidDisplayName(name)) {
      throw const PairingException(
        PairingErrorCode.invalidPayload,
        'nome vuoto, oltre 64 caratteri o con caratteri di controllo',
      );
    }
    final publicKey = decoded['publicKey'];
    if (publicKey is! String) {
      throw const PairingException(
        PairingErrorCode.invalidPayload,
        'chiave pubblica assente',
      );
    }
    ensureCompressedPublicKey(publicKey);
    final recoveryNonce = decoded['recoveryNonce'];
    if (recoveryNonce is! String) {
      throw const PairingException(
        PairingErrorCode.invalidPayload,
        'nonce di recupero assente',
      );
    }
    decodeHexLower(recoveryNonce, outcomeNonceBytes);
    return ControllerPayload(
      name: name,
      publicKey: publicKey,
      recoveryNonce: recoveryNonce,
    );
  }

  @override
  String toString() =>
      'ControllerPayload(name: $name, publicKey: $publicKey, recoveryNonce: ..)';
}
