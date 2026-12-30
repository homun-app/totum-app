import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:totum_flutter/identity/device_key.dart'
    show compressPoint, publicKeyFromScalar;
import 'package:totum_flutter/identity/validation.dart' show encodeHex;
import 'package:totum_flutter/pairing/flow.dart'
    show maxPairingAttempts, pairingFlowSchemaVersion;
import 'package:totum_flutter/pairing/pairing_exception.dart';
import 'package:totum_flutter/pairing/pairing_link.dart';
import 'package:totum_flutter/pairing/pairing_session.dart';
import 'package:totum_flutter/pairing/payload.dart';
import 'package:totum_flutter/pairing/qr_record.dart'
    show pairingQrHost, pairingQrScheme, pairingQrVersionPath;
import 'package:totum_flutter/pairing/spake2plus.dart';

import 'hub_verifier.dart';

/// Hub simulato che parla i documenti di D12 senza rete.
///
/// Ripete il lato hub con le stesse primitive del client, come
/// [HubVerifier]: serve a esercitare macchina, runner e interfaccia, non a
/// validare i vettori dorati.
final class SimulatedPairingHub implements PairingLink {
  SimulatedPairingHub._({
    required this.pairingId,
    required this.longCode,
    required this.salt,
    required this.expiresAtMs,
    required this.hubName,
    required this.addresses,
    required this.certificateSha256,
    required this.controllerId,
    required this.channelPort,
    required bool manualWindow,
    required bool autoConfirm,
    required bool refuseFirstConfirm,
    required bool alreadyRegistered,
    this.channelFor = _channelOf,
    this.refusal,
  })  : _manualWindow = manualWindow,
        _autoConfirm = autoConfirm,
        _refuseFirstConfirm = refuseFirstConfirm,
        _alreadyRegistered = alreadyRegistered,
        hubPublicKey = _hubKey {
    if (_manualWindow) {
      _out.add(_windowMessage());
    }
  }

  factory SimulatedPairingHub.qr({
    required String pairingId,
    required String longCode,
    required String salt,
    required int expiresAtMs,
    String hubName = 'Mac di prova',
    List<String> addresses = const ['192.168.1.10:7777'],
    String? certificateSha256,
    String? controllerId,
    int? channelPort = 47100,
    bool autoConfirm = true,
    bool refuseFirstConfirm = false,
    bool alreadyRegistered = false,
  }) {
    return SimulatedPairingHub._(
      pairingId: pairingId,
      longCode: longCode,
      salt: salt,
      expiresAtMs: expiresAtMs,
      hubName: hubName,
      addresses: List.unmodifiable(addresses),
      certificateSha256: certificateSha256 ?? _derivedCertificateSha256(),
      controllerId: controllerId ?? _derivedControllerId(pairingId),
      channelPort: channelPort,
      manualWindow: false,
      autoConfirm: autoConfirm,
      refuseFirstConfirm: refuseFirstConfirm,
      alreadyRegistered: alreadyRegistered,
    );
  }

  factory SimulatedPairingHub.manual({
    required String pairingId,
    required String longCode,
    required String salt,
    required int expiresAtMs,
    required String address,
    String hubName = 'Mac di prova',
    String? certificateSha256,
    String? controllerId,
    bool autoConfirm = true,
    int? channelPort = 47100,
    Object? Function(SimulatedPairingHub hub) channelFor = _channelOf,
    String? refusal,
  }) {
    return SimulatedPairingHub._(
      pairingId: pairingId,
      longCode: longCode,
      salt: salt,
      expiresAtMs: expiresAtMs,
      hubName: hubName,
      addresses: List.unmodifiable(<String>[address]),
      certificateSha256: certificateSha256 ?? _derivedCertificateSha256(),
      controllerId: controllerId ?? _derivedControllerId(pairingId),
      channelPort: channelPort,
      channelFor: channelFor,
      refusal: refusal,
      manualWindow: true,
      autoConfirm: autoConfirm,
      refuseFirstConfirm: false,
      alreadyRegistered: false,
    );
  }

  final String pairingId;
  final String longCode;
  final String salt;
  final int expiresAtMs;
  final String hubName;
  final List<String> addresses;
  final String certificateSha256;
  final String controllerId;
  final String hubPublicKey;

  /// Porta del canale TLS nel QR (D12 P7); `null` la omette come un residente
  /// con il canale spento.
  final int? channelPort;

  /// Ciò che il computer cifra per chi entra col codice breve (AD-082): un
  /// documento, oppure testo già pronto per il campo; `null` lo omette, come
  /// un computer di prima.
  final Object? Function(SimulatedPairingHub hub) channelFor;

  /// Il motivo con cui il computer chiude dopo la conferma, invece di
  /// associare.
  final String? refusal;
  final bool _manualWindow;
  final bool _autoConfirm;
  final bool _refuseFirstConfirm;

  /// Il registro ha già una voce attiva e contattata con la chiave di questo
  /// telefono (PR 70 del daemon): il commit viene rifiutato e il collegamento
  /// si chiude senza che il computer dica perché.
  final bool _alreadyRegistered;
  int _refusals = 0;

  final StreamController<Map<String, Object?>> _out =
      StreamController<Map<String, Object?>>();

  HubExchange? _exchange;
  PairingSession? _session;
  ControllerPayload? _payload;
  bool _closed = false;

  String get shortCode => pairingCodes(longCode).short;

  String get address => addresses.first;

  /// Il nome con cui il controller si è annunciato nella descrizione ricevuta,
  /// oppure `null` se non è ancora arrivata.
  String? get announcedName => _payload?.name;

  /// URI `totum://pair/1` della cerimonia, come lo genererebbe il computer.
  String get qrText {
    final parameters = <String>[
      'id=$pairingId',
      'code=$longCode',
      'salt=$salt',
      'exp=$expiresAtMs',
      'pin=$certificateSha256',
      'name=${Uri.encodeQueryComponent(hubName)}',
      if (channelPort != null) 'tls=$channelPort',
      for (final value in addresses) 'addr=${Uri.encodeQueryComponent(value)}',
    ];
    return '$pairingQrScheme://$pairingQrHost$pairingQrVersionPath'
        '?${parameters.join('&')}';
  }

  @override
  Stream<Map<String, Object?>> get incoming => _out.stream;

  @override
  Future<void> open() async {}

  @override
  void send(Map<String, Object?> message) {
    scheduleMicrotask(() => _handle(message));
  }

  @override
  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    await _out.close();
  }

  /// Conferma dal computer; serve quando `autoConfirm` è disattivato.
  void confirm() {
    if (_payload == null || _session == null) {
      throw StateError('nessun payload da confermare');
    }
    _sendConfirmed();
  }

  /// Annulla la cerimonia dal lato del computer.
  void cancel() {
    _send({
      'schemaVersion': pairingFlowSchemaVersion,
      'kind': 'cancelled',
      'reason': 'annullato dal computer',
    });
  }

  void _handle(Map<String, Object?> message) {
    if (_closed) return;
    switch (message['kind']) {
      case 'share':
        _handleShare(message);
      case 'confirm':
        _handleConfirm(message);
      case 'payload':
        _handlePayload(message);
    }
  }

  void _handleShare(Map<String, Object?> message) {
    if (_exchange != null) return;
    final code = message['code'];
    final shareP = message['shareP'];
    if (code is! String || shareP is! String) return;
    final typed = code == 'short' ? shortCode : longCode;
    final scalars = passwordScalars(typed, salt);
    _exchange = HubVerifier(
      w0: scalars.w0,
      w1: scalars.w1,
      pairingId: pairingId,
    ).start(_decodePoint(shareP), ephemeralScalar: _hubEphemeralScalar);
    final exchange = _exchange!;
    _send({
      'schemaVersion': pairingFlowSchemaVersion,
      'kind': 'shareV',
      'shareV': encodeHex(exchange.shareV),
      'confirmV': encodeHex(exchange.confirmV),
    });
  }

  void _handleConfirm(Map<String, Object?> message) {
    final exchange = _exchange;
    final confirmP = message['confirmP'];
    if (exchange == null || _session != null || confirmP is! String) return;
    final accepted = exchange.accepts(decodeHexLower(confirmP, 32));
    _refusals += 1;
    if (!accepted || (_refuseFirstConfirm && _refusals == 1)) {
      _exchange = null;
      _send({
        'schemaVersion': pairingFlowSchemaVersion,
        'kind': 'refused',
        'attempts': 1,
        'maxAttempts': maxPairingAttempts,
      });
      return;
    }
    _session = PairingSession.fromSharedKey(exchange.sessionKey, pairingId);
  }

  void _handlePayload(Map<String, Object?> message) {
    final session = _session;
    final text = message['message'];
    if (session == null || _payload != null || text is! String) return;
    try {
      _payload = session.open(decodeHexLower(text, text.length ~/ 2));
    } on PairingException {
      _send({
        'schemaVersion': pairingFlowSchemaVersion,
        'kind': 'error',
        'code': 'invalidMessage',
        'detail': 'descrizione del controller non interpretabile',
      });
      return;
    }
    _sendVerify();
    if (refusal case final reason?) {
      _send({
        'schemaVersion': pairingFlowSchemaVersion,
        'kind': 'cancelled',
        'reason': reason,
      });
    } else if (_autoConfirm && !_alreadyRegistered) {
      _sendConfirmed();
    } else if (_autoConfirm && _alreadyRegistered) {
      // La conferma c'è stata, il commit no: il computer chiude e basta.
      unawaited(close());
    }
  }

  void _sendVerify() {
    final session = _session!;
    final payload = _payload!;
    _send({
      'schemaVersion': pairingFlowSchemaVersion,
      'kind': 'verify',
      'pairingId': pairingId,
      'hubPublicKey': hubPublicKey,
      'code': session.verificationCode(
        hubPublicKey: decodeHexLower(hubPublicKey, publicKeyBytes),
        controllerPublicKey: decodeHexLower(payload.publicKey, publicKeyBytes),
      ),
      'name': payload.name,
      'fingerprint': payload.fingerprint,
      'controllerId': controllerId,
    });
  }

  void _sendConfirmed() {
    final session = _session!;
    final payload = _payload!;
    _send({
      'schemaVersion': pairingFlowSchemaVersion,
      'kind': 'confirmed',
      'pairingId': pairingId,
      'nonce': payload.recoveryNonce,
      'state': 'confirmed',
      'mac': session.outcomeMac(
        pairingId: pairingId,
        nonce: decodeHexLower(payload.recoveryNonce, outcomeNonceBytes),
        fingerprint: decodeHexLower(payload.fingerprint, fingerprintBytes),
      ),
      if (_manualWindow)
        if (channelFor(this) case final channel?)
          'channel': channel is String
              ? channel
              : encodeHex(
                  session.encrypt(
                    utf8.encode(jsonEncode(channel)),
                    label: hubChannelLabel,
                  ),
                ),
    });
  }

  static Object? _channelOf(SimulatedPairingHub hub) => hub.channelData;

  Map<String, Object?> get channelData => <String, Object?>{
        'schemaVersion': 1,
        'certificateSha256': certificateSha256,
        'name': hubName,
        'port': channelPort,
        'hosts': <String>['192.168.1.10', '[fe80::1]'],
      };

  Map<String, Object?> _windowMessage() => {
        'schemaVersion': pairingFlowSchemaVersion,
        'kind': 'window',
        'pairingId': pairingId,
        'salt': salt,
        'expiresAtMs': expiresAtMs,
      };

  void _send(Map<String, Object?> message) {
    if (!_closed) _out.add(message);
  }

  static Uint8List _decodePoint(String value) {
    if (value.length == publicKeyBytes * 2) {
      return decodeHexLower(value, publicKeyBytes);
    }
    return decodeHexLower(value, 65);
  }

  static final BigInt _hubEphemeralScalar = BigInt.from(9);
  static final BigInt _hubKeyScalar = BigInt.from(7);
  static final String _hubKey =
      compressPoint(publicKeyFromScalar(_hubKeyScalar).Q!);

  static String _derivedCertificateSha256() =>
      encodeHex(sha256(utf8.encode('hub-certificate')));

  static String _derivedControllerId(String pairingId) =>
      encodeHex(sha256(utf8.encode(pairingId)).sublist(0, 16));
}
