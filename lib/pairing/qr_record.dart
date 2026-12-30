import '../identity/validation.dart';
import 'flow.dart' show pairingClockSkewMs, pairingWindowMs;
import 'pairing_exception.dart';
import 'spake2plus.dart';

/// Schema, host e versione del QR di pairing proposto nella specifica C1.
const String pairingQrScheme = 'totum';
const String pairingQrHost = 'pair';
const String pairingQrVersionPath = '/1';

/// Porta minima ammessa dagli indirizzi del computer.
const int pairingMinPort = 1024;
const int pairingMaxPort = 65535;

final RegExp _ipv6 = RegExp(r'^\[[0-9a-fA-F:.]+\]$');
final RegExp _hostname = RegExp(r'^[A-Za-z0-9._-]+$');
final RegExp _control = RegExp(r'[\u0000-\u001f\u007f-\u009f]');

/// Record del QR `totum://pair/1`, già validato.
///
/// La forma `toString` non espone codice, `salt`, `pin` né indirizzi.
final class PairingQr {
  const PairingQr({
    required this.pairingId,
    required this.code,
    required this.salt,
    required this.expiresAtMs,
    required this.certificateSha256,
    required this.hubName,
    required this.addresses,
    this.channelPort,
  });

  final String pairingId;
  final String code;
  final String salt;
  final int expiresAtMs;
  final String certificateSha256;
  final String hubName;
  final List<String> addresses;

  /// Porta del canale TLS dichiarata dal residente (D12 P7); assente quando
  /// il canale non era abilitato alla finestra di pairing.
  final int? channelPort;

  /// Endpoint del canale: ogni host del QR con la porta del canale.
  ///
  /// Vuoto senza [channelPort]; l'IPv6 resta fra parentesi quadre.
  List<String> get channelAddresses {
    final port = channelPort;
    if (port == null) return const <String>[];
    return List<String>.unmodifiable(<String>[
      for (final address in addresses)
        '${address.substring(0, address.lastIndexOf(':'))}:$port',
    ]);
  }

  @override
  String toString() => 'PairingQr(..)';

  /// Decodifica rigorosa del QR; [nowMs] valuta la scadenza.
  static PairingQr parse(String text, {required int nowMs}) {
    final Uri? uri;
    try {
      uri = Uri.parse(text);
    } on FormatException {
      throw _invalid('URI non interpretabile');
    }
    if (uri.scheme != pairingQrScheme ||
        uri.host != pairingQrHost ||
        uri.path != pairingQrVersionPath ||
        uri.hasFragment ||
        uri.hasPort ||
        uri.userInfo.isNotEmpty) {
      throw _invalid('schema, host o versione non ammessi');
    }
    final parameters = uri.queryParametersAll;
    for (final key in parameters.keys) {
      if (!_knownParameters.contains(key)) {
        throw _invalid('parametro non previsto');
      }
      if (key != 'addr' && parameters[key]!.length != 1) {
        throw _invalid('parametro duplicato');
      }
    }
    for (final key in _singleParameters) {
      if (!parameters.containsKey(key)) {
        throw _invalid('parametro $key mancante');
      }
    }
    final pairingId = parameters['id']!.single;
    final code = parameters['code']!.single;
    final salt = parameters['salt']!.single;
    final pin = parameters['pin']!.single;
    final name = parameters['name']!.single;
    final expires = parameters['exp']!.single;
    if (!isLowerHex(pairingId, pairingIdBytes * 2)) {
      throw _invalid('identificativo non canonico');
    }
    if (!isLowerHex(code, challengeBytes * 2)) {
      throw _invalid('codice non canonico');
    }
    if (!isLowerHex(salt, saltBytes * 2)) {
      throw _invalid('sale non canonico');
    }
    if (!isLowerHex(pin, 64)) {
      throw _invalid('impronta del certificato non canonica');
    }
    final expiresAtMs = int.tryParse(expires);
    if (expiresAtMs == null || expiresAtMs <= nowMs) {
      throw _invalid('scadenza non futura');
    }
    if (expiresAtMs - nowMs > pairingWindowMs + pairingClockSkewMs) {
      throw _invalid('scadenza oltre la finestra ammessa');
    }
    if (!isValidDisplayName(name)) {
      throw _invalid('nome del computer non valido');
    }
    final rawAddresses = parameters['addr'] ?? const <String>[];
    if (rawAddresses.isEmpty) {
      throw _invalid('nessun indirizzo del computer');
    }
    final addresses = <String>[];
    for (final address in rawAddresses) {
      validatePairingAddress(address);
      addresses.add(address);
    }
    final rawChannel = parameters['tls']?.single;
    final channelPort =
        rawChannel == null ? null : _parseCanonicalPort(rawChannel);
    return PairingQr(
      pairingId: pairingId,
      code: code,
      salt: salt,
      expiresAtMs: expiresAtMs,
      certificateSha256: pin,
      hubName: name,
      addresses: List.unmodifiable(addresses),
      channelPort: channelPort,
    );
  }

  static int _parseCanonicalPort(String text) {
    final port = int.tryParse(text);
    if (port == null ||
        text.length > 5 ||
        port.toString() != text ||
        port < pairingMinPort ||
        port > pairingMaxPort) {
      throw _invalid('porta del canale non canonica');
    }
    return port;
  }

  static const Set<String> _singleParameters = {
    'id',
    'code',
    'salt',
    'exp',
    'pin',
    'name',
  };

  static const Set<String> _knownParameters = {
    'id',
    'code',
    'salt',
    'exp',
    'pin',
    'name',
    'addr',
    'tls',
  };

  static PairingException _invalid(String detail) => PairingException(
        PairingErrorCode.invalidQr,
        detail,
      );
}

/// Verifica un indirizzo `host:porta` senza riscriverlo.
///
/// L'IPv6 va fra parentesi quadre; la porta è fra 1024 e 65535, senza zeri
/// iniziali. Gli indirizzi sono dati pubblici, ma restano fuori dai messaggi
/// di errore.
void validatePairingAddress(String value) {
  if (value.isEmpty ||
      value.length > 255 ||
      _control.hasMatch(value) ||
      value.contains(' ')) {
    throw _invalidAddress();
  }
  final separator = value.lastIndexOf(':');
  if (separator <= 0 || separator == value.length - 1) {
    throw _invalidAddress();
  }
  final host = value.substring(0, separator);
  final portText = value.substring(separator + 1);
  if (_ipv6.hasMatch(host)) {
    try {
      Uri.parseIPv6Address(host.substring(1, host.length - 1));
    } on FormatException {
      throw _invalidAddress();
    }
  } else if (!_hostname.hasMatch(host) ||
      host.startsWith('.') ||
      host.endsWith('.') ||
      host.contains('..')) {
    throw _invalidAddress();
  }
  final port = int.tryParse(portText);
  if (port == null ||
      portText.length > 5 ||
      port.toString() != portText ||
      port < pairingMinPort ||
      port > pairingMaxPort) {
    throw _invalidAddress();
  }
}

PairingException _invalidAddress() => const PairingException(
      PairingErrorCode.invalidAddress,
      'indirizzo del computer non canonico',
    );
