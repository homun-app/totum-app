import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:pointycastle/asn1.dart';
import 'package:pointycastle/export.dart';
import 'package:totum_flutter/identity/device_key.dart';
import 'package:totum_flutter/identity/validation.dart';

/// PKI sintetica di prova per il canale C2: una CA P-256 in memoria che
/// emette certificati foglia per server e client. Nessuna chiave esce dai test.
final class TestPki {
  TestPki._(this._caKey, this._random) {
    caDer = _certificate(
      subjectKey: _caKey,
      issuerKey: _caKey,
      issuerName: 'Totum Test CA',
      subjectName: 'Totum Test CA',
      isCa: true,
      serverAuth: false,
      clientAuth: false,
      dnsNames: const [],
      ipAddresses: const [],
    );
  }

  factory TestPki({int seed = 7}) {
    final random = Random(seed);
    return TestPki._(_generateKey(random), random);
  }

  final TestKeyPair _caKey;
  final Random _random;
  late final Uint8List caDer;

  String get caPem => encodePem('CERTIFICATE', caDer);

  TestKeyPair newKey() => _generateKey(_random);

  Uint8List issueServer(
    TestKeyPair key, {
    List<String> dnsNames = const ['localhost'],
    List<String> ipAddresses = const ['127.0.0.1'],
  }) =>
      _certificate(
        subjectKey: key,
        issuerKey: _caKey,
        issuerName: 'Totum Test CA',
        subjectName: 'Totum Test Hub',
        isCa: false,
        serverAuth: true,
        clientAuth: false,
        dnsNames: dnsNames,
        ipAddresses: ipAddresses,
      );

  Uint8List issueClient(TestKeyPair key) => _certificate(
        subjectKey: key,
        issuerKey: _caKey,
        issuerName: 'Totum Test CA',
        subjectName: 'Totum Test Controller',
        isCa: false,
        serverAuth: false,
        clientAuth: true,
        dnsNames: const [],
        ipAddresses: const [],
      );

  Uint8List _certificate({
    required TestKeyPair subjectKey,
    required TestKeyPair issuerKey,
    required String issuerName,
    required String subjectName,
    required bool isCa,
    required bool serverAuth,
    required bool clientAuth,
    required List<String> dnsNames,
    required List<String> ipAddresses,
  }) {
    final start = DateTime.now().toUtc().subtract(const Duration(days: 1));
    final end = start.add(const Duration(days: 3650));
    final serial = _randomSerial(_random);

    final extensions = <ASN1Object>[
      _extension(
        _oid('2.5.29.19'),
        true,
        ASN1Sequence(elements: [ASN1Boolean(isCa)]).encode(),
      ),
      _extension(
        _oid('2.5.29.15'),
        true,
        _keyUsage(isCa ? [0, 5, 6] : [0]),
      ),
      if (serverAuth || clientAuth)
        _extension(
          _oid('2.5.29.37'),
          false,
          ASN1Sequence(elements: [
            if (serverAuth) _oid('1.3.6.1.5.5.7.3.1'),
            if (clientAuth) _oid('1.3.6.1.5.5.7.3.2'),
          ]).encode(),
        ),
      if (dnsNames.isNotEmpty || ipAddresses.isNotEmpty)
        _extension(
          _oid('2.5.29.17'),
          false,
          ASN1Sequence(elements: [
            for (final name in dnsNames)
              ASN1Object(tag: 0x82)
                ..valueBytes = Uint8List.fromList(ascii.encode(name)),
            for (final address in ipAddresses)
              ASN1Object(tag: 0x87)
                ..valueBytes = _ipv4Bytes(address),
          ]).encode(),
        ),
    ];

    final tbs = ASN1Sequence(elements: [
      _explicit(0, ASN1Integer.fromtInt(2).encode()),
      ASN1Integer(serial),
      _signatureAlgorithm(),
      _name(issuerName),
      ASN1Sequence(elements: [_time(start), _time(end)]),
      _name(subjectName),
      _subjectPublicKeyInfo(subjectKey.publicKey),
      _explicit(
        3,
        ASN1Sequence(elements: extensions).encode(),
      ),
    ]);
    final signature = _sign(tbs.encode(), issuerKey.privateKey);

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
    return outer.encode();
  }

  static TestKeyPair _generateKey(Random random) {
    final seed = Uint8List.fromList(
      List<int>.generate(32, (_) => random.nextInt(256)),
    );
    final generator = ECKeyGenerator()
      ..init(
        ParametersWithRandom(
          ECKeyGeneratorParameters(p256),
          FortunaRandom()..seed(KeyParameter(seed)),
        ),
      );
    final pair = generator.generateKeyPair();
    return TestKeyPair(pair.privateKey, pair.publicKey);
  }

  static ASN1ObjectIdentifier _oid(String value) =>
      ASN1ObjectIdentifier.fromIdentifierString(value);

  static ASN1Sequence _signatureAlgorithm() => ASN1Sequence(
        elements: [_oid('1.2.840.10045.4.3.2')],
      );

  static ASN1Object _explicit(int tag, Uint8List value) =>
      ASN1Object(tag: 0xa0 + tag)..valueBytes = value;

  static ASN1Sequence _name(String commonName) => ASN1Sequence(elements: [
        ASN1Set(elements: [
          ASN1Sequence(elements: [
            _oid('2.5.4.3'),
            ASN1UTF8String(utf8StringValue: commonName),
          ]),
        ]),
        ASN1Set(elements: [
          ASN1Sequence(elements: [
            _oid('2.5.4.10'),
            ASN1UTF8String(utf8StringValue: 'Totum'),
          ]),
        ]),
      ]);

  static ASN1Object _time(DateTime time) =>
      ASN1UtcTime(time);

  static ASN1Sequence _subjectPublicKeyInfo(ECPublicKey publicKey) =>
      ASN1Sequence(elements: [
        ASN1Sequence(elements: [
          _oid('1.2.840.10045.2.1'),
          _oid('1.2.840.10045.3.1.7'),
        ]),
        ASN1BitString(stringValues: publicKey.Q!.getEncoded(false)),
      ]);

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

  static Uint8List _keyUsage(List<int> bits) {
    final highest = bits.reduce(max);
    final bytes = Uint8List((highest ~/ 8) + 1);
    for (final bit in bits) {
      bytes[bit ~/ 8] |= 1 << (7 - (bit % 8));
    }
    return (ASN1BitString(stringValues: bytes)
          ..unusedbits = 7 - (highest % 8))
        .encode();
  }

  static Uint8List _ipv4Bytes(String address) {
    final parts = address.split('.');
    if (parts.length != 4) {
      throw ArgumentError.value(address, 'address', 'atteso IPv4');
    }
    return Uint8List.fromList([
      for (final part in parts) int.parse(part),
    ]);
  }

  static BigInt _randomSerial(Random random) {
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    bytes[0] &= 0x7f;
    if (bytes.every((b) => b == 0)) bytes[15] = 1;
    return BigInt.parse(encodeHex(bytes), radix: 16);
  }

  static ECSignature _sign(Uint8List message, ECPrivateKey privateKey) {
    final seed = Uint8List.fromList(
      List<int>.generate(32, (_) => Random.secure().nextInt(256)),
    );
    final signer = Signer('SHA-256/ECDSA')
      ..init(
        true,
        ParametersWithRandom(
          PrivateKeyParameter<ECPrivateKey>(privateKey),
          FortunaRandom()..seed(KeyParameter(seed)),
        ),
      );
    return signer.generateSignature(message) as ECSignature;
  }
}

final class TestKeyPair {
  const TestKeyPair(this.privateKey, this.publicKey);

  final ECPrivateKey privateKey;
  final ECPublicKey publicKey;

  Uint8List get pkcs8 => encodePkcs8(privateKey, publicKey);
  String get compressed => compressPoint(publicKey.Q!);
  Uint8List get uncompressed => publicKey.Q!.getEncoded(false);
}

/// SHA-256 esadecimale minuscolo del DER, come nel record dell'hub.
String certificateSha256(Uint8List der) => encodeHex(sha256(der));
