import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:pointycastle/asn1.dart';
import 'package:pointycastle/export.dart';

import 'validation.dart';

/// Certificato X.509 v3 autofirmato del controller.
///
/// È costruito qui invece che con `basic_utils` perché il generatore della
/// libreria emette `NULL` nei parametri di `ecdsa-with-SHA256`, una forma che
/// i parser DER rigorosi rifiutano. Il certificato qui prodotto usa la forma
/// conforme: algoritmo con parametri assenti, `keyUsage = digitalSignature`,
/// `extKeyUsage = clientAuth` e nessun SAN.
final class DeviceCertificate {
  const DeviceCertificate(this.der);

  /// Giorni di validità: la chiave non scade (ADR-034) e il pinning è per SPKI.
  static const int validityDays = 3650;

  final Uint8List der;

  static final _ecdsaWithSha256 =
      ASN1ObjectIdentifier.fromIdentifierString('1.2.840.10045.4.3.2');
  static final _ecPublicKey =
      ASN1ObjectIdentifier.fromIdentifierString('1.2.840.10045.2.1');
  static final _prime256v1 =
      ASN1ObjectIdentifier.fromIdentifierString('1.2.840.10045.3.1.7');
  static final _commonName = ASN1ObjectIdentifier.fromIdentifierString('2.5.4.3');
  static final _organization =
      ASN1ObjectIdentifier.fromIdentifierString('2.5.4.10');
  static final _basicConstraints =
      ASN1ObjectIdentifier.fromIdentifierString('2.5.29.19');
  static final _keyUsage = ASN1ObjectIdentifier.fromIdentifierString('2.5.29.15');
  static final _extKeyUsage =
      ASN1ObjectIdentifier.fromIdentifierString('2.5.29.37');
  static final _clientAuth =
      ASN1ObjectIdentifier.fromIdentifierString('1.3.6.1.5.5.7.3.2');

  /// Costruisce e firma il certificato. [name] è il CN già convalidato.
  static DeviceCertificate create({
    required ECPrivateKey privateKey,
    required ECPublicKey publicKey,
    required String name,
    BigInt? serialNumber,
    DateTime? notBefore,
    Random? random,
  }) {
    if (!isValidDisplayName(name)) {
      throw ArgumentError.value(name, 'name', 'nome non stampabile');
    }
    final rng = random ?? Random.secure();
    final start = (notBefore ?? DateTime.now()).toUtc();
    final end = start.add(const Duration(days: validityDays));
    final serial = serialNumber ?? _randomSerial(rng);

    final tbs = ASN1Sequence(elements: [
      _explicit(0, ASN1Integer.fromtInt(2).encode()),
      ASN1Integer(serial),
      _signatureAlgorithm(),
      _name(name, 'Totum'),
      ASN1Sequence(elements: [_time(start), _time(end)]),
      _name(name, 'Totum'),
      _subjectPublicKeyInfo(publicKey),
      _extensions(),
    ]);
    final tbsBytes = tbs.encode();
    final signature = _sign(tbsBytes, privateKey, rng);

    final outer = ASN1Sequence(elements: [
      tbs,
      _signatureAlgorithm(),
      ASN1BitString(
        stringValues: ASN1Sequence(elements: [
          ASN1Integer(signature.r),
          ASN1Integer(signature.s),
        ]).encode(),
      ),
    ]);
    return DeviceCertificate(outer.encode());
  }

  String get pem => encodePem('CERTIFICATE', der);

  static Uint8List derFromPem(String pem) {
    final match = RegExp(
      r'-----BEGIN CERTIFICATE-----\s*([A-Za-z0-9+/=\s]+?)-----END CERTIFICATE-----',
    ).firstMatch(pem);
    if (match == null) {
      throw const FormatException('PEM non valido');
    }
    return base64.decode(match.group(1)!.replaceAll(RegExp(r'\s'), ''));
  }

  /// Serial positivo di 128 bit con il bit più alto a zero (ITU-T X.509).
  static BigInt _randomSerial(Random random) {
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    bytes[0] &= 0x7f;
    if (bytes.every((b) => b == 0)) bytes[15] = 1;
    return BigInt.parse(encodeHex(bytes), radix: 16);
  }

  static ASN1Sequence _signatureAlgorithm() =>
      ASN1Sequence(elements: [_ecdsaWithSha256]);

  static ASN1Object _explicit(int tag, Uint8List value) =>
      ASN1Object(tag: 0xa0 + tag)..valueBytes = value;

  static ASN1Sequence _name(String commonName, String organization) =>
      ASN1Sequence(elements: [
        _rdn(_commonName, commonName),
        _rdn(_organization, organization),
      ]);

  static ASN1Set _rdn(ASN1ObjectIdentifier type, String value) =>
      ASN1Set(elements: [
        ASN1Sequence(elements: [
          type,
          ASN1UTF8String(utf8StringValue: value),
        ]),
      ]);

  static ASN1Object _time(DateTime time) => time.year < 2050
      ? ASN1UtcTime(time)
      : ASN1GeneralizedTime(time);

  static ASN1Sequence _subjectPublicKeyInfo(ECPublicKey publicKey) =>
      ASN1Sequence(elements: [
        ASN1Sequence(elements: [_ecPublicKey, _prime256v1]),
        ASN1BitString(stringValues: publicKey.Q!.getEncoded(false)),
      ]);

  static ASN1Object _extensions() {
    final basicConstraints = ASN1Sequence(elements: [ASN1Boolean(false)]);
    final keyUsage = ASN1BitString(
      stringValues: Uint8List.fromList([0x80]),
    )..unusedbits = 7;
    final extKeyUsage = ASN1Sequence(elements: [_clientAuth]);
    final list = ASN1Sequence(elements: [
      _extension(_basicConstraints, true, basicConstraints.encode()),
      _extension(_keyUsage, true, keyUsage.encode()),
      _extension(_extKeyUsage, false, extKeyUsage.encode()),
    ]);
    return _explicit(3, list.encode());
  }

  static ASN1Sequence _extension(
    ASN1ObjectIdentifier oid,
    bool critical,
    Uint8List value,
  ) =>
      ASN1Sequence(elements: [
        oid,
        ASN1Boolean(critical),
        ASN1OctetString(octets: value),
      ]);

  static ECSignature _sign(
    Uint8List message,
    ECPrivateKey privateKey,
    Random random,
  ) {
    final seeds = Uint8List.fromList(
      List<int>.generate(32, (_) => random.nextInt(256)),
    );
    final signer = Signer('SHA-256/ECDSA')
      ..init(
        true,
        ParametersWithRandom(
          PrivateKeyParameter<ECPrivateKey>(privateKey),
          FortunaRandom()..seed(KeyParameter(seeds)),
        ),
      );
    return signer.generateSignature(message) as ECSignature;
  }
}
