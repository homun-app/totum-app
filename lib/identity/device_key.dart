import 'dart:math';
import 'dart:typed_data';

import 'package:pointycastle/asn1.dart';
import 'package:pointycastle/export.dart';

import 'identity_exception.dart';
import 'validation.dart';

const _ecPublicKeyOid = '1.2.840.10045.2.1';
const _prime256v1Oid = '1.2.840.10045.3.1.7';

/// Coppia P-256 generata sul dispositivo.
final class DeviceKey {
  const DeviceKey(this.privateKey, this.publicKey);

  final ECPrivateKey privateKey;
  final ECPublicKey publicKey;

  String get compressedPublicKey => compressPoint(publicKey.Q!);

  Uint8List get pkcs8 => encodePkcs8(privateKey, publicKey);
}

ECCurve_prime256v1 get p256 => ECCurve_prime256v1();

/// Genera la chiave con il CSPRNG di sistema.
DeviceKey generateDeviceKey({Random? random}) {
  final rng = random ?? Random.secure();
  final seed = Uint8List.fromList(
    List<int>.generate(32, (_) => rng.nextInt(256)),
  );
  final generator = ECKeyGenerator()
    ..init(
      ParametersWithRandom(
        ECKeyGeneratorParameters(p256),
        FortunaRandom()..seed(KeyParameter(seed)),
      ),
    );
  final pair = generator.generateKeyPair();
  return DeviceKey(pair.privateKey, pair.publicKey);
}

String compressPoint(ECPoint point) {
  final x = point.x!.toBigInteger()!;
  final y = point.y!.toBigInteger()!;
  final prefix = y.isOdd ? '03' : '02';
  return '$prefix${x.toRadixString(16).padLeft(64, '0')}';
}

ECPublicKey publicKeyFromCompressed(String compressed) {
  if (!isCompressedPublicKey(compressed)) {
    throw const IdentityException(
      IdentityErrorCode.invalidValue,
      'chiave pubblica compressa non valida',
    );
  }
  final x = BigInt.parse(compressed.substring(2), radix: 16);
  final yTilde = compressed.startsWith('02') ? 0 : 1;
  final point = p256.curve.decompressPoint(yTilde, x);
  return ECPublicKey(point, p256);
}

/// PKCS#8 conforme: `PrivateKeyInfo` con gli OID della curva in chiaro e la
/// chiave pubblica nel campo contestuale `[1]`.
Uint8List encodePkcs8(ECPrivateKey privateKey, ECPublicKey publicKey) {
  final d = privateKey.d!;
  final scalar = Uint8List.fromList(
    [
      for (var i = 0; i < 32; i++)
        ((d >> (8 * (31 - i))) & BigInt.from(0xff)).toInt(),
    ],
  );
  final ecPrivateKey = ASN1Sequence(elements: [
    ASN1Integer.fromtInt(1),
    ASN1OctetString(octets: scalar),
    ASN1Object(tag: 0xa1)
      ..valueBytes = ASN1BitString(
        stringValues: publicKey.Q!.getEncoded(false),
      ).encode(),
  ]);
  final info = ASN1Sequence(elements: [
    ASN1Integer.fromtInt(0),
    ASN1Sequence(elements: [
      ASN1ObjectIdentifier.fromIdentifierString(_ecPublicKeyOid),
      ASN1ObjectIdentifier.fromIdentifierString(_prime256v1Oid),
    ]),
    ASN1OctetString(octets: ecPrivateKey.encode()),
  ]);
  return info.encode();
}

/// Decodifica PKCS#8 e restituisce lo scalare, dopo aver verificato gli OID.
BigInt decodePkcs8(Uint8List der) {
  final ASN1Sequence info;
  try {
    final parser = ASN1Parser(der);
    info = parser.nextObject() as ASN1Sequence;
    if (parser.hasNext()) {
      throw const IdentityException(
        IdentityErrorCode.invalidValue,
        'PKCS#8 con dati in eccesso',
      );
    }
  } on IdentityException {
    rethrow;
  } catch (_) {
    throw const IdentityException(
      IdentityErrorCode.invalidValue,
      'PKCS#8 non interpretabile',
    );
  }
  final elements = info.elements;
  if (elements == null || elements.length != 3) {
    throw const IdentityException(
      IdentityErrorCode.invalidValue,
      'PKCS#8 senza i tre campi attesi',
    );
  }
  final version = elements[0];
  final algorithm = elements[1];
  final wrapped = elements[2];
  if (version is! ASN1Integer || version.integer != BigInt.zero) {
    throw const IdentityException(
      IdentityErrorCode.invalidValue,
      'PKCS#8 con versione non nulla',
    );
  }
  if (algorithm is! ASN1Sequence ||
      algorithm.elements?.length != 2 ||
      algorithm.elements![0] is! ASN1ObjectIdentifier ||
      algorithm.elements![1] is! ASN1ObjectIdentifier ||
      (algorithm.elements![0] as ASN1ObjectIdentifier)
              .objectIdentifierAsString !=
          _ecPublicKeyOid ||
      (algorithm.elements![1] as ASN1ObjectIdentifier)
              .objectIdentifierAsString !=
          _prime256v1Oid) {
    throw const IdentityException(
      IdentityErrorCode.invalidValue,
      'PKCS#8 non P-256',
    );
  }
  if (wrapped is! ASN1OctetString) {
    throw const IdentityException(
      IdentityErrorCode.invalidValue,
      'PKCS#8 senza chiave',
    );
  }
  final ASN1Sequence ec;
  try {
    ec = ASN1Parser(wrapped.octets!).nextObject() as ASN1Sequence;
  } catch (_) {
    throw const IdentityException(
      IdentityErrorCode.invalidValue,
      'PKCS#8 con chiave non interpretabile',
    );
  }
  final parts = ec.elements;
  if (parts == null ||
      parts.length < 2 ||
      parts[0] is! ASN1Integer ||
      (parts[0] as ASN1Integer).integer != BigInt.one ||
      parts[1] is! ASN1OctetString) {
    throw const IdentityException(
      IdentityErrorCode.invalidValue,
      'PKCS#8 con scalare non interpretabile',
    );
  }
  final scalar = (parts[1] as ASN1OctetString).octets!;
  if (scalar.length != 32) {
    throw const IdentityException(
      IdentityErrorCode.invalidValue,
      'PKCS#8 con scalare di lunghezza errata',
    );
  }
  final d = BigInt.parse(encodeHex(scalar), radix: 16);
  if (d == BigInt.zero || d >= p256.n) {
    throw const IdentityException(
      IdentityErrorCode.invalidValue,
      'PKCS#8 con scalare fuori intervallo',
    );
  }
  return d;
}

ECPublicKey publicKeyFromScalar(BigInt d) {
  final point = p256.G * d;
  if (point == null) {
    throw const IdentityException(
      IdentityErrorCode.invalidValue,
      'scalare non valido',
    );
  }
  return ECPublicKey(point, p256);
}

/// Estrae il punto non compresso e la firma dal certificato DER.
///
/// La funzione non si fida dei campi nominali: verifica che gli algoritmi
/// siano `id-ecPublicKey`/`prime256v1` e che la firma sia `ecdsa-with-SHA256`.
final class ParsedCertificate {
  const ParsedCertificate({
    required this.uncompressedPoint,
    required this.tbs,
    required this.signature,
  });

  final Uint8List uncompressedPoint;
  final Uint8List tbs;
  final ECSignature signature;

  static ParsedCertificate parse(Uint8List der) {
    try {
      final top = ASN1Parser(der).nextObject() as ASN1Sequence;
      final elements = top.elements!;
      final tbs = elements[0] as ASN1Sequence;
      final outerAlgorithm = elements[1] as ASN1Sequence;
      final signatureBits = elements[2] as ASN1BitString;
      if (outerAlgorithm.elements?.length != 1 ||
          (outerAlgorithm.elements![0] as ASN1ObjectIdentifier)
                  .objectIdentifierAsString !=
              '1.2.840.10045.4.3.2') {
        throw const IdentityException(
          IdentityErrorCode.invalidValue,
          'firma del certificato non ecdsa-with-SHA256',
        );
      }
      final tbsElements = tbs.elements!;
      var offset = 0;
      final versionTag = tbsElements[0].tag;
      if (versionTag != null && (versionTag & 0xe0) == 0xa0) {
        offset = 1;
      }
      final spki = tbsElements[offset + 5] as ASN1Sequence;
      final algorithm = spki.elements![0] as ASN1Sequence;
      if (algorithm.elements?.length != 2 ||
          (algorithm.elements![0] as ASN1ObjectIdentifier)
                  .objectIdentifierAsString !=
              _ecPublicKeyOid ||
          (algorithm.elements![1] as ASN1ObjectIdentifier)
                  .objectIdentifierAsString !=
              _prime256v1Oid) {
        throw const IdentityException(
          IdentityErrorCode.invalidValue,
          'SPKI del certificato non P-256',
        );
      }
      final point = (spki.elements![1] as ASN1BitString).stringValues!;
      if (point.length != 65 || point[0] != 0x04) {
        throw const IdentityException(
          IdentityErrorCode.invalidValue,
          'SPKI del certificato non e un punto non compresso',
        );
      }
      final signatureSequence = ASN1Parser(
        Uint8List.fromList(signatureBits.stringValues!),
      ).nextObject() as ASN1Sequence;
      final r = (signatureSequence.elements![0] as ASN1Integer).integer!;
      final s = (signatureSequence.elements![1] as ASN1Integer).integer!;
      return ParsedCertificate(
        uncompressedPoint: Uint8List.fromList(point),
        tbs: tbs.encode(),
        signature: ECSignature(r, s),
      );
    } on IdentityException {
      rethrow;
    } catch (_) {
      throw const IdentityException(
        IdentityErrorCode.invalidValue,
        'certificato non interpretabile',
      );
    }
  }

  bool verify(ECPublicKey publicKey) {
    final verifier = Signer('SHA-256/ECDSA')
      ..init(false, PublicKeyParameter<ECPublicKey>(publicKey));
    return verifier.verifySignature(tbs, signature);
  }
}
