import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'device_certificate.dart';
import 'device_key.dart';
import 'identity_exception.dart';
import 'validation.dart';

/// Identità del controller: chiave P-256, certificato autofirmato e impronta.
///
/// La forma `Debug` non espone mai la chiave privata; il record JSON è
/// versionato e chiuso a campi sconosciuti.
final class DeviceIdentity {
  const DeviceIdentity({
    required this.privateKeyDer,
    required this.publicKey,
    required this.certificateDer,
    required this.certificateSha256,
    required this.name,
    required this.createdAtMs,
  });

  static const int schemaVersion = 1;
  static const String defaultName = 'Totum Controller';

  static const Set<String> _fields = {
    'schemaVersion',
    'privateKey',
    'publicKey',
    'certificate',
    'certificateSha256',
    'name',
    'createdAtMs',
  };

  /// Chiave privata PKCS#8 in DER. Non esportabile dal record.
  final Uint8List privateKeyDer;

  /// Punto compresso P-256 in esadecimale minuscolo (66 caratteri).
  final String publicKey;

  /// Certificato X.509 v3 autofirmato in DER.
  final Uint8List certificateDer;

  /// `SHA-256` del certificato in esadecimale minuscolo.
  final String certificateSha256;

  final String name;
  final int createdAtMs;

  /// Impronta breve `SHA-256[..8]` della chiave, come in D12.
  String get fingerprint =>
      shortFingerprint(decodeHex(publicKey));

  String get certificatePem => DeviceCertificate(certificateDer).pem;

  String get privateKeyPem => encodePem('PRIVATE KEY', privateKeyDer);

  static DeviceIdentity generate({
    String name = defaultName,
    DateTime? now,
    BigInt? serialNumber,
    Random? random,
  }) {
    if (!isValidDisplayName(name)) {
      throw ArgumentError.value(name, 'name', 'nome non stampabile');
    }
    final key = generateDeviceKey(random: random);
    final certificate = DeviceCertificate.create(
      privateKey: key.privateKey,
      publicKey: key.publicKey,
      name: name,
      serialNumber: serialNumber,
      random: random,
    );
    return DeviceIdentity(
      privateKeyDer: key.pkcs8,
      publicKey: key.compressedPublicKey,
      certificateDer: certificate.der,
      certificateSha256: encodeHex(sha256(certificate.der)),
      name: name,
      createdAtMs: (now ?? DateTime.now()).millisecondsSinceEpoch,
    );
  }

  Map<String, Object?> toJson() => {
        'schemaVersion': schemaVersion,
        'privateKey': base64.encode(privateKeyDer),
        'publicKey': publicKey,
        'certificate': base64.encode(certificateDer),
        'certificateSha256': certificateSha256,
        'name': name,
        'createdAtMs': createdAtMs,
      };

  static DeviceIdentity fromJson(Map<String, Object?> json) {
    expectOnlyKeys(json, _fields);
    requireSchemaVersion(json);
    final privateKeyDer = decodeCanonicalBase64(
      requireString(json, 'privateKey'),
    );
    final publicKey = requireString(json, 'publicKey');
    if (!isCompressedPublicKey(publicKey)) {
      throw const IdentityException(
        IdentityErrorCode.invalidValue,
        'campo publicKey: punto compresso non valido',
      );
    }
    final certificateDer = decodeCanonicalBase64(
      requireString(json, 'certificate'),
    );
    final certificateSha256 = requireString(json, 'certificateSha256');
    if (!isLowerHex(certificateSha256, 64)) {
      throw const IdentityException(
        IdentityErrorCode.invalidValue,
        'campo certificateSha256: impronta non valida',
      );
    }
    final name = requireString(json, 'name');
    if (!isValidDisplayName(name)) {
      throw const IdentityException(
        IdentityErrorCode.invalidValue,
        'campo name: nome non stampabile',
      );
    }
    final createdAtMs = requireInt(json, 'createdAtMs');
    if (createdAtMs <= 0) {
      throw const IdentityException(
        IdentityErrorCode.invalidValue,
        'campo createdAtMs: istante non valido',
      );
    }
    final identity = DeviceIdentity(
      privateKeyDer: privateKeyDer,
      publicKey: publicKey,
      certificateDer: certificateDer,
      certificateSha256: certificateSha256,
      name: name,
      createdAtMs: createdAtMs,
    );
    identity._validateCoherence();
    return identity;
  }

  /// Verifica che chiave privata, chiave pubblica e certificato coincidano e
  /// che il certificato sia firmato dalla stessa chiave.
  void _validateCoherence() {
    if (encodeHex(sha256(certificateDer)) != certificateSha256) {
      throw const IdentityException(
        IdentityErrorCode.identityMismatch,
        'impronta del certificato diversa',
      );
    }
    final certificate = ParsedCertificate.parse(certificateDer);
    final scalar = decodePkcs8(privateKeyDer);
    final derived = publicKeyFromScalar(scalar);
    if (compressPoint(derived.Q!) != publicKey) {
      throw const IdentityException(
        IdentityErrorCode.identityMismatch,
        'chiave privata e chiave pubblica non coincidono',
      );
    }
    if (encodeHex(derived.Q!.getEncoded(false)) !=
        encodeHex(certificate.uncompressedPoint)) {
      throw const IdentityException(
        IdentityErrorCode.identityMismatch,
        'certificato e chiave non coincidono',
      );
    }
    if (!certificate.verify(derived)) {
      throw const IdentityException(
        IdentityErrorCode.identityMismatch,
        'firma del certificato non valida',
      );
    }
  }

  @override
  String toString() => 'DeviceIdentity(name: $name, fingerprint: $fingerprint, '
      'createdAtMs: $createdAtMs)';
}
