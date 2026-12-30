import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import '../identity/validation.dart';
import 'pairing_exception.dart';
import 'pairing_session.dart';
import 'payload.dart';
import 'qr_record.dart' show validatePairingAddress;
import 'spake2plus.dart';

/// Durata ammessa della finestra di pairing.
const int pairingWindowMs = 120000;

/// Quanto l'orologio del telefono può essere indietro rispetto al computer
/// senza che una finestra appena aperta sembri troppo lunga. La scadenza vera
/// la fa rispettare il computer.
const int pairingClockSkewMs = 60000;

/// Tentativi ammessi dalla finestra.
const int maxPairingAttempts = 5;

/// Schema dei messaggi del canale di pairing (D12).
const int pairingFlowSchemaVersion = 1;

/// Codice dichiarato dal controller.
enum PairingCodeChoice {
  long('long'),
  short('short');

  const PairingCodeChoice(this.wire);

  final String wire;
}

/// Stati della macchina del pairing vista dal controller.
enum PairingFlowState {
  awaitingWindow,
  readyToShare,
  awaitingShareV,
  awaitingVerify,
  awaitingConfirmed,
  confirmed,
  expired,
  cancelled,
  failed;

  bool get isTerminal =>
      this == confirmed ||
      this == expired ||
      this == cancelled ||
      this == failed;
}

/// Finestra accettata: identificativo, sale e scadenza.
final class PairingWindow {
  const PairingWindow({
    required this.pairingId,
    required this.salt,
    required this.expiresAtMs,
  });

  final String pairingId;
  final String salt;
  final int expiresAtMs;

  @override
  String toString() => 'PairingWindow(..)';
}

/// Dati mostrati all'utente dopo la verifica dell'hub.
final class PairingPending {
  const PairingPending({
    required this.pairingId,
    required this.hubPublicKey,
    required this.code,
    required this.name,
    required this.fingerprint,
    required this.controllerId,
  });

  final String pairingId;
  final String hubPublicKey;
  final String code;
  final String name;
  final String fingerprint;
  final String controllerId;
}

/// Come si raggiunge e si riconosce il computer: i dati che il QR porta con sé
/// e che a chi scrive il codice breve arrivano cifrati, dopo la conferma sul
/// computer (AD-082).
final class PairingChannel {
  const PairingChannel({
    required this.certificateSha256,
    required this.name,
    required this.port,
    required this.hosts,
  });

  /// Legge [plaintext] senza tollerare nulla di diverso da ciò che serve.
  factory PairingChannel.decode(List<int> plaintext) {
    final Object? document;
    try {
      document = jsonDecode(utf8.decode(plaintext));
    } on FormatException {
      throw _unavailable('documento non leggibile');
    }
    if (document
        case {
          'schemaVersion': 1,
          'certificateSha256': final String certificate,
          'name': final String name,
          'port': final int port,
          'hosts': final List<Object?> hosts,
        }
        when document.length == 5 &&
            isLowerHex(certificate, 64) &&
            isValidDisplayName(name) &&
            hosts.isNotEmpty &&
            hosts.length <= maxHosts) {
      final channel = PairingChannel(
        certificateSha256: certificate,
        name: name,
        port: port,
        hosts: List<String>.unmodifiable(hosts.whereType<String>()),
      );
      if (channel.hosts.length != hosts.length) {
        throw _unavailable('indirizzo non leggibile');
      }
      try {
        channel.hosts.map(channel._address).forEach(validatePairingAddress);
      } on PairingException {
        throw _unavailable('indirizzo non canonico');
      }
      return channel;
    }
    throw _unavailable('campi non validi');
  }

  /// Quanti indirizzi si accettano al più.
  static const int maxHosts = 32;

  final String certificateSha256;
  final String name;
  final int port;
  final List<String> hosts;

  String _address(String host) => '$host:$port';

  /// Gli indirizzi del canale: prima l'host di [typed], che ha già risposto.
  List<String> addressesAfter(String typed) => List<String>.unmodifiable(
        <String>{
          typed.substring(0, typed.lastIndexOf(':')),
          ...hosts,
        }.map(_address),
      );

  static PairingException _unavailable(String detail) =>
      PairingException(PairingErrorCode.channelUnavailable, detail);

  @override
  String toString() => 'PairingChannel(..)';
}

/// Associazione da persistire dopo un esito verificato.
final class PairingResult {
  const PairingResult({
    required this.pairingId,
    required this.hubPublicKey,
    required this.name,
    required this.fingerprint,
    required this.controllerId,
    required this.completedAtMs,
    this.channel,
  });

  final String pairingId;
  final String hubPublicKey;
  final String name;
  final String fingerprint;
  final String controllerId;
  final int completedAtMs;

  /// Presente soltanto per chi è entrato con il codice breve.
  final PairingChannel? channel;

  @override
  String toString() => 'PairingResult(..)';
}

/// Macchina del pairing lato controller, senza trasporto.
///
/// Il chiamante consegna i messaggi decodificati dell'hub e invia quelli
/// restituiti. Nessuna transizione avviene fuori dalla macchina e dopo uno
/// stato terminale i messaggi vengono ignorati.
final class PairingFlow {
  PairingFlow._({
    required int Function() clock,
    required PairingCodeChoice choice,
    required String code,
    required ControllerPayload payload,
    required Random random,
  })  : _clock = clock,
        _choice = choice,
        _code = code,
        _payload = payload,
        _random = random {
    if (!isValidDisplayName(payload.name)) {
      throw const PairingException(
        PairingErrorCode.invalidPayload,
        'nome del controller non valido',
      );
    }
    ensureCompressedPublicKey(payload.publicKey);
    decodeHexLower(payload.recoveryNonce, outcomeNonceBytes);
  }

  /// Percorso QR: la finestra arriva dal codice letto.
  factory PairingFlow.qr({
    required String pairingId,
    required String code,
    required String salt,
    required int expiresAtMs,
    required ControllerPayload payload,
    required int Function() clock,
    Random? random,
  }) {
    if (!isLowerHex(code, challengeBytes * 2)) {
      throw const PairingException(
        PairingErrorCode.invalidCode,
        'codice lungo non canonico',
      );
    }
    final flow = PairingFlow._(
      clock: clock,
      choice: PairingCodeChoice.long,
      code: code,
      payload: payload,
      random: random ?? Random.secure(),
    );
    flow._acceptWindow(
      PairingWindow(
        pairingId: pairingId,
        salt: salt,
        expiresAtMs: expiresAtMs,
      ),
    );
    return flow;
  }

  /// Percorso manuale: la finestra arriva dall'hub, il codice dall'utente.
  factory PairingFlow.manual({
    required String code,
    required ControllerPayload payload,
    required int Function() clock,
    Random? random,
  }) {
    if (!RegExp(r'^[0-9]{6}$').hasMatch(code)) {
      throw const PairingException(
        PairingErrorCode.invalidCode,
        'codice breve non canonico',
      );
    }
    return PairingFlow._(
      clock: clock,
      choice: PairingCodeChoice.short,
      code: code,
      payload: payload,
      random: random ?? Random.secure(),
    );
  }

  final int Function() _clock;
  final PairingCodeChoice _choice;
  final String _code;
  final ControllerPayload _payload;
  final Random _random;

  PairingFlowState _state = PairingFlowState.awaitingWindow;
  PairingWindow? _window;
  Spake2PlusExchange? _exchange;
  PairingSession? _session;
  PairingPending? _pending;
  PairingResult? _result;
  PairingException? _failure;
  int _attempts = 0;

  PairingFlowState get state => _state;
  PairingWindow? get window => _window;
  PairingPending? get pending => _pending;
  PairingResult? get result => _result;
  PairingException? get failure => _failure;
  int get attempts => _attempts;
  bool get isTerminal => _state.isTerminal;

  @override
  String toString() => 'PairingFlow(${_state.name})';

  /// Chiude la finestra se la scadenza è sopraggiunta.
  void checkExpiry() {
    final window = _window;
    if (window == null || _state.isTerminal) return;
    if (_clock() >= window.expiresAtMs) {
      _finish(PairingFlowState.expired, const PairingException(
        PairingErrorCode.expired,
        'finestra scaduta',
      ));
    }
  }

  /// Abbandona la cerimonia senza associare nulla.
  ///
  /// Serve all'abbandono locale dell'interfaccia: azzera la sessione e non
  /// invia messaggi all'hub.
  void abandon() {
    if (_state.isTerminal) return;
    _finish(PairingFlowState.cancelled, const PairingException(
      PairingErrorCode.cancelled,
      'cerimonia abbandonata',
    ));
  }

  /// Chiude la cerimonia per un errore del trasporto, con il motivo reale.
  ///
  /// L'esito è `failed` come per gli altri errori: nessuna associazione, ma
  /// il messaggio mostrato è quello del collegamento, non un annullamento.
  void transportFailed(PairingErrorCode code) {
    if (_state.isTerminal) return;
    _finish(
      PairingFlowState.failed,
      PairingException(code, 'errore del trasporto'),
    );
  }

  /// Primo messaggio del controller.
  Map<String, Object?> shareMessage() {
    if (_state != PairingFlowState.readyToShare) {
      throw PairingException(
        PairingErrorCode.invalidState,
        'share non ammesso nello stato ${_state.name}',
      );
    }
    checkExpiry();
    if (_state != PairingFlowState.readyToShare) {
      throw const PairingException(
        PairingErrorCode.expired,
        'finestra scaduta',
      );
    }
    final window = _window!;
    final password = passwordScalars(_code, window.salt);
    final exchange = spake2PlusStart(
      password: password,
      pairingId: window.pairingId,
      random: _random,
    );
    _exchange = exchange;
    _state = PairingFlowState.awaitingShareV;
    return {
      'schemaVersion': pairingFlowSchemaVersion,
      'kind': 'share',
      'code': _choice.wire,
      'shareP': encodeHexLower(exchange.shareP),
    };
  }

  /// Consegna un messaggio dell'hub in forma JSON già decodificata.
  List<Map<String, Object?>> handle(Map<String, Object?> message) {
    if (_state.isTerminal) return const [];
    checkExpiry();
    if (_state.isTerminal) return const [];
    try {
      return _dispatch(message);
    } on PairingException catch (error) {
      return _fail(PairingFlowState.failed, error);
    }
  }

  List<Map<String, Object?>> _dispatch(Map<String, Object?> message) {
    final version = message['schemaVersion'];
    if (version is! int) {
      return _failInvalidMessage('schemaVersion mancante o non intero');
    }
    if (version > pairingFlowSchemaVersion) {
      return _fail(
        PairingFlowState.failed,
        PairingException(
          PairingErrorCode.unsupportedSchema,
          'schema $version non compreso',
        ),
      );
    }
    if (version != pairingFlowSchemaVersion) {
      return _failInvalidMessage('schemaVersion non ammesso');
    }
    final kind = message['kind'];
    if (kind is! String) {
      return _failInvalidMessage('kind mancante o non stringa');
    }
    switch (kind) {
      case 'window':
        return _handleWindow(message);
      case 'shareV':
        return _handleShareV(message);
      case 'refused':
        return _handleRefused(message);
      case 'verify':
        return _handleVerify(message);
      case 'confirmed':
        return _handleConfirmed(message);
      case 'cancelled':
        return _handleCancelled(message);
      case 'error':
        return _handleError(message);
      default:
        return _failInvalidMessage('tipo di messaggio sconosciuto');
    }
  }

  /// Consegna un messaggio JSON dell'hub.
  List<Map<String, Object?>> handleJson(String text) {
    Object? decoded;
    try {
      decoded = jsonDecode(text);
    } on FormatException {
      return _failInvalidMessage('messaggio non JSON');
    }
    if (decoded is! Map<String, Object?>) {
      return _failInvalidMessage('atteso un oggetto JSON');
    }
    return handle(decoded);
  }

  List<Map<String, Object?>> _handleWindow(Map<String, Object?> message) {
    if (_state != PairingFlowState.awaitingWindow) {
      return _unexpected('window');
    }
    _expectOnly(
      message,
      const {
        'schemaVersion',
        'kind',
        'pairingId',
        'salt',
        'expiresAtMs',
      },
    );
    final pairingId = _requireHex(message, 'pairingId', pairingIdBytes);
    final salt = _requireHex(message, 'salt', saltBytes);
    final expiresAtMs = message['expiresAtMs'];
    if (expiresAtMs is! int) {
      return _failInvalidMessage('expiresAtMs non intero');
    }
    try {
      _acceptWindow(
        PairingWindow(
          pairingId: pairingId,
          salt: salt,
          expiresAtMs: expiresAtMs,
        ),
      );
    } on PairingException catch (error) {
      _finish(PairingFlowState.failed, error);
    }
    return const [];
  }

  List<Map<String, Object?>> _handleShareV(Map<String, Object?> message) {
    if (_state != PairingFlowState.awaitingShareV) {
      return _unexpected('shareV');
    }
    if (_exchange == null || _session != null) {
      return _failInvalidMessage('scambio non avviato');
    }
    _expectOnly(
      message,
      const {'schemaVersion', 'kind', 'shareV', 'confirmV'},
    );
    final shareVHex = message['shareV'];
    final confirmVHex = message['confirmV'];
    if (shareVHex is! String || confirmVHex is! String) {
      return _failInvalidMessage('shareV o confirmV mancante');
    }
    final Uint8List shareV;
    final Uint8List confirmV;
    try {
      shareV = _decodePointHex(shareVHex);
      confirmV = decodeHexLower(confirmVHex, 32);
    } on PairingException catch (error) {
      _finish(PairingFlowState.failed, error);
      return const [];
    }
    final Spake2PlusOutput output;
    try {
      output = _exchange!.finish(shareV, confirmV);
      _exchange = null;
    } on PairingException catch (error) {
      _finish(PairingFlowState.failed, error);
      return const [];
    }
    final window = _window!;
    final session = PairingSession.fromSharedKey(
      output.sessionKey,
      window.pairingId,
    );
    output.sessionKey.fillRange(0, output.sessionKey.length, 0);
    _session = session;
    _state = PairingFlowState.awaitingVerify;
    return [
      {
        'schemaVersion': pairingFlowSchemaVersion,
        'kind': 'confirm',
        'confirmP': encodeHexLower(output.confirmP),
      },
      {
        'schemaVersion': pairingFlowSchemaVersion,
        'kind': 'payload',
        'message': encodeHexLower(session.encrypt(
          _payload.encode(),
          random: _random,
        )),
      },
    ];
  }

  List<Map<String, Object?>> _handleRefused(Map<String, Object?> message) {
    if (_state != PairingFlowState.awaitingShareV &&
        _state != PairingFlowState.awaitingVerify) {
      return _unexpected('refused');
    }
    _expectOnly(
      message,
      const {'schemaVersion', 'kind', 'attempts', 'maxAttempts'},
    );
    final attempts = message['attempts'];
    final maxAttempts = message['maxAttempts'];
    // Il protocollo D12 fissa il tetto a 5: un valore diverso non è conforme.
    if (attempts is! int ||
        maxAttempts is! int ||
        maxAttempts != maxPairingAttempts ||
        attempts < 0 ||
        attempts > maxAttempts) {
      return _failInvalidMessage('conteggio dei tentativi non valido');
    }
    _attempts = attempts;
    _exchange = null;
    _pending = null;
    _session?.close();
    _session = null;
    if (attempts >= maxPairingAttempts) {
      _finish(PairingFlowState.cancelled, const PairingException(
        PairingErrorCode.attemptsExhausted,
        'tentativi esauriti',
      ));
      return const [];
    }
    _state = PairingFlowState.readyToShare;
    return const [];
  }

  List<Map<String, Object?>> _handleVerify(Map<String, Object?> message) {
    if (_state != PairingFlowState.awaitingVerify) {
      return _unexpected('verify');
    }
    final session = _session;
    if (session == null) {
      return _failInvalidMessage('canale non stabilito');
    }
    _expectOnly(
      message,
      const {
        'schemaVersion',
        'kind',
        'pairingId',
        'hubPublicKey',
        'code',
        'name',
        'fingerprint',
        'controllerId',
      },
    );
    final pairingId = message['pairingId'];
    final hubPublicKey = message['hubPublicKey'];
    final code = message['code'];
    final name = message['name'];
    final fingerprint = message['fingerprint'];
    final controllerId = message['controllerId'];
    if (pairingId is! String ||
        hubPublicKey is! String ||
        code is! String ||
        name is! String ||
        fingerprint is! String ||
        controllerId is! String) {
      return _failInvalidMessage('messaggio verify incompleto');
    }
    if (pairingId != _window!.pairingId) {
      return _fail(
        PairingFlowState.failed,
        const PairingException(
          PairingErrorCode.verificationMismatch,
          'identificativo della cerimonia diverso',
        ),
      );
    }
    try {
      ensureCompressedPublicKey(hubPublicKey);
      if (!RegExp(r'^[0-9]{8}$').hasMatch(code) ||
          !isLowerHex(fingerprint, fingerprintBytes * 2) ||
          !isLowerHex(controllerId, pairingIdBytes * 2) ||
          !isValidDisplayName(name)) {
        throw const PairingException(
          PairingErrorCode.invalidMessage,
          'campi di verify non canonici',
        );
      }
      if (fingerprint != _payload.fingerprint) {
        throw const PairingException(
          PairingErrorCode.verificationMismatch,
          'impronta del controller diversa',
        );
      }
      final expected = session.verificationCode(
        hubPublicKey: decodeHexLower(hubPublicKey, publicKeyBytes),
        controllerPublicKey: decodeHexLower(_payload.publicKey, publicKeyBytes),
      );
      if (!constantTimeEqual(utf8.encode(expected), utf8.encode(code))) {
        throw const PairingException(
          PairingErrorCode.verificationMismatch,
          'codice di verifica diverso',
        );
      }
    } on PairingException catch (error) {
      _finish(PairingFlowState.failed, error);
      return const [];
    }
    _pending = PairingPending(
      pairingId: pairingId,
      hubPublicKey: hubPublicKey,
      code: code,
      name: name,
      fingerprint: fingerprint,
      controllerId: controllerId,
    );
    _state = PairingFlowState.awaitingConfirmed;
    return const [];
  }

  List<Map<String, Object?>> _handleConfirmed(Map<String, Object?> message) {
    if (_state != PairingFlowState.awaitingConfirmed) {
      return _unexpected('confirmed');
    }
    final session = _session;
    final pending = _pending;
    if (session == null || pending == null) {
      return _failInvalidMessage('esito senza verifica');
    }
    _expectOnly(
      message,
      {
        'schemaVersion',
        'kind',
        'pairingId',
        'nonce',
        'state',
        'mac',
        if (_choice == PairingCodeChoice.short) 'channel',
      },
    );
    final pairingId = message['pairingId'];
    final nonce = message['nonce'];
    final state = message['state'];
    final mac = message['mac'];
    if (pairingId is! String ||
        nonce is! String ||
        state is! String ||
        mac is! String) {
      return _failInvalidMessage('messaggio confirmed incompleto');
    }
    PairingChannel? channel;
    try {
      if (state != 'confirmed') {
        throw const PairingException(
          PairingErrorCode.outcomeMismatch,
          'stato dell\'esito diverso da confirmed',
        );
      }
      if (pairingId != _window!.pairingId) {
        throw const PairingException(
          PairingErrorCode.outcomeMismatch,
          'identificativo dell\'esito diverso',
        );
      }
      final nonceBytes = decodeHexLower(nonce, outcomeNonceBytes);
      if (!constantTimeEqual(
        nonceBytes,
        decodeHexLower(_payload.recoveryNonce, outcomeNonceBytes),
      )) {
        throw const PairingException(
          PairingErrorCode.outcomeMismatch,
          'nonce dell\'esito diversa',
        );
      }
      final expected = session.outcomeMac(
        pairingId: pairingId,
        nonce: nonceBytes,
        fingerprint: decodeHexLower(pending.fingerprint, fingerprintBytes),
      );
      if (!constantTimeEqual(utf8.encode(expected), utf8.encode(mac))) {
        throw const PairingException(
          PairingErrorCode.outcomeMismatch,
          'MAC dell\'esito non verificato',
        );
      }
      if (_choice == PairingCodeChoice.short) {
        channel = _openChannel(session, message['channel']);
      }
    } on PairingException catch (error) {
      _finish(PairingFlowState.failed, error);
      return const [];
    }
    _result = PairingResult(
      pairingId: pending.pairingId,
      hubPublicKey: pending.hubPublicKey,
      name: pending.name,
      fingerprint: pending.fingerprint,
      controllerId: pending.controllerId,
      completedAtMs: _clock(),
      channel: channel,
    );
    _finish(PairingFlowState.confirmed, null);
    return const [];
  }

  /// I dati del canale di chi ha scritto il codice breve. Senza, il computer
  /// sarebbe associato e irraggiungibile: l'associazione non si salva.
  PairingChannel _openChannel(PairingSession session, Object? sealed) {
    if (sealed is! String ||
        sealed.length.isOdd ||
        !isLowerHex(sealed, sealed.length)) {
      throw const PairingException(
        PairingErrorCode.channelUnavailable,
        'dati del canale mancanti',
      );
    }
    final List<int> plaintext;
    try {
      plaintext = session.decrypt(
        decodeHexLower(sealed, sealed.length ~/ 2),
        label: hubChannelLabel,
      );
    } on PairingException {
      throw const PairingException(
        PairingErrorCode.channelUnavailable,
        'dati del canale non autentici',
      );
    }
    return PairingChannel.decode(plaintext);
  }

  List<Map<String, Object?>> _handleCancelled(Map<String, Object?> message) {
    _expectOnly(message, const {'schemaVersion', 'kind', 'reason'});
    final reason = message['reason'];
    if (reason is! String || reason.isEmpty) {
      return _failInvalidMessage('motivo di annullamento mancante');
    }
    _finish(PairingFlowState.cancelled, PairingException(
      switch (reason) {
        'channelUnavailable' => PairingErrorCode.channelUnavailable,
        'alreadyPaired' => PairingErrorCode.alreadyAssociated,
        _ => PairingErrorCode.cancelled,
      },
      'annullato dall\'hub',
    ));
    return const [];
  }

  List<Map<String, Object?>> _handleError(Map<String, Object?> message) {
    _expectOnly(message, const {'schemaVersion', 'kind', 'code', 'detail'});
    final code = message['code'];
    if (code is! String) {
      return _failInvalidMessage('codice di errore mancante');
    }
    switch (code) {
      case 'expired':
        _finish(PairingFlowState.expired, const PairingException(
          PairingErrorCode.expired,
          'finestra scaduta',
        ));
        return const [];
      case 'unsupportedSchema':
        return _fail(
          PairingFlowState.failed,
          const PairingException(
            PairingErrorCode.unsupportedSchema,
            'schema del messaggio non compreso',
          ),
        );
      case 'invalidMessage':
      case 'invalidCode':
        return _fail(
          PairingFlowState.failed,
          const PairingException(
            PairingErrorCode.invalidMessage,
            'messaggio rifiutato dall\'hub',
          ),
        );
      case 'noExchange':
      case 'noSession':
        return _unexpected(code);
      default:
        return _failInvalidMessage('codice di errore sconosciuto');
    }
  }

  void _acceptWindow(PairingWindow window) {
    if (!isLowerHex(window.pairingId, pairingIdBytes * 2)) {
      throw const PairingException(
        PairingErrorCode.invalidWindow,
        'identificativo della finestra non canonico',
      );
    }
    if (!isLowerHex(window.salt, saltBytes * 2)) {
      throw const PairingException(
        PairingErrorCode.invalidSalt,
        'sale della finestra non canonico',
      );
    }
    final now = _clock();
    if (window.expiresAtMs <= now) {
      throw const PairingException(
        PairingErrorCode.invalidWindow,
        'scadenza non futura',
      );
    }
    if (window.expiresAtMs - now > pairingWindowMs + pairingClockSkewMs) {
      throw const PairingException(
        PairingErrorCode.invalidWindow,
        'scadenza oltre la finestra ammessa',
      );
    }
    _window = window;
    _state = PairingFlowState.readyToShare;
  }

  void _expectOnly(Map<String, Object?> message, Set<String> allowed) {
    for (final key in message.keys) {
      if (!allowed.contains(key)) {
        throw PairingException(
          PairingErrorCode.invalidMessage,
          'campo non previsto: $key',
        );
      }
    }
  }

  String _requireHex(
    Map<String, Object?> message,
    String key,
    int bytes,
  ) {
    final value = message[key];
    if (value is! String || !isLowerHex(value, bytes * 2)) {
      throw PairingException(
        PairingErrorCode.invalidMessage,
        'campo $key non canonico',
      );
    }
    return value;
  }

  Uint8List _decodePointHex(String value) {
    if (isLowerHex(value, publicKeyBytes * 2) &&
        (value.startsWith('02') || value.startsWith('03'))) {
      ensureCompressedPublicKey(value);
      return decodeHexLower(value, publicKeyBytes);
    }
    if (isLowerHex(value, 65 * 2) && value.startsWith('04')) {
      return decodeHexLower(value, 65);
    }
    throw const PairingException(
      PairingErrorCode.invalidMessage,
      'shareV non canonica',
    );
  }

  List<Map<String, Object?>> _unexpected(String kind) {
    final error = PairingException(
      PairingErrorCode.unexpectedMessage,
      'messaggio $kind non ammesso nello stato ${_state.name}',
    );
    return _fail(PairingFlowState.failed, error);
  }

  List<Map<String, Object?>> _failInvalidMessage(String detail) => _fail(
        PairingFlowState.failed,
        PairingException(PairingErrorCode.invalidMessage, detail),
      );

  List<Map<String, Object?>> _fail(
    PairingFlowState state,
    PairingException error,
  ) {
    _finish(state, error);
    return const [];
  }

  void _finish(PairingFlowState state, PairingException? error) {
    _state = state;
    _failure = error;
    _exchange = null;
    _session?.close();
    _session = null;
  }
}
