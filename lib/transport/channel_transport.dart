import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:pointycastle/digests/sha256.dart';

import '../identity/device_identity.dart';
import '../identity/hub_record.dart';
import 'away_road.dart';
import 'controller_grants.dart';
import 'frame_codec.dart';
import 'totum_transport.dart';
import 'welcome.dart';

/// Motivi chiusi di chiusura del canale TLS (C2).
enum ChannelCloseReason {
  /// Il record dell'hub non porta l'impronta del certificato: serve un nuovo
  /// pairing prima di collegarsi.
  unconfigured,

  /// Nessun indirizzo del record ha risposto con un handshake TLS valido.
  connectionFailed,

  /// Handshake o prima consegna chiusi prima di `ackOk`.
  handshakeClosed,

  /// Il certificato presentato dall'hub non è quello fissato dal pairing.
  pinMismatch,

  /// L'hub ha revocato il controller: nessun tentativo successivo.
  revoked,
}

/// Errore del canale con motivo chiuso e dettaglio privo di segreti.
final class ChannelTransportException implements Exception {
  const ChannelTransportException(this.reason, this.detail);

  final ChannelCloseReason reason;
  final String detail;

  @override
  String toString() => 'ChannelTransportException(${reason.name}): $detail';
}

/// Identificativo del controller presso l'hub, fissato dal pairing.
///
/// Sta accanto a [ChannelGrantSource] senza toccarlo: è la voce di questo
/// telefono nel registro dell'hub (il `controllerId` del `verify`, lo stesso
/// che l'amministrazione locale accetta). È `null` finché il canale non ha
/// risolto un hub.
abstract interface class ChannelControllerIdentity {
  String? get controllerId;
}

/// Trasporto TLS 1.3 con autenticazione mutua e pinning del certificato.
///
/// Presenta il certificato e la chiave PKCS#8 della custodia C1, accetta il
/// certificato dell'hub solo se `SHA-256` del DER coincide con il pin del
/// record (caller back e verifica post-handshake), completa la prima consegna
/// `welcome`/`welcomeAck`/`ackOk` e poi espone i frame della superficie B.
/// La credenziale del relay viene validata e scartata.
final class ChannelTransport
    implements TotumTransport, ChannelGrantSource, ChannelControllerIdentity {
  ChannelTransport({
    required HubRecord record,
    required DeviceIdentity identity,
    this.connectTimeout = const Duration(seconds: 5),
    this.exchangeTimeout = defaultExchangeTimeout,
    AwayRoad? away,
    this.awayOnly = false,
    this.awayHeadStart = const Duration(seconds: 3),
    this.awayTimeout = const Duration(seconds: 70),
    this.homeAgain = const Duration(seconds: 10),
  }) : _record = record,
       _away = record.away == null ? null : away {
    final context = SecurityContext(withTrustedRoots: false);
    context.useCertificateChainBytes(utf8.encode(identity.certificatePem));
    context.usePrivateKeyBytes(utf8.encode(identity.privateKeyPem));
    _context = context;
  }

  /// Scadenza complessiva per indirizzo, handshake compreso.
  final Duration connectTimeout;
  final Duration exchangeTimeout;

  /// Quanto vantaggio ha un indirizzo sul successivo.
  static const Duration headStart = Duration(milliseconds: 250);

  /// La strada fuori casa (AD-106), se la persona non l'ha spenta e sul
  /// computer c'è un ponte.
  final AwayRoad? _away;

  /// Prova soltanto quella, per dire se funziona.
  final bool awayOnly;

  /// Quanto vantaggio ha casa prima di provare anche fuori.
  final Duration awayHeadStart;

  /// Scadenza della strada fuori casa: il componente si arrende da sé a 60 s.
  final Duration awayTimeout;

  /// Ogni quanto si riprova casa mentre la ricerca fuori casa va avanti.
  final Duration homeAgain;

  final HubRecord _record;
  late final SecurityContext _context;

  SecureSocket? _socket;
  FrameStreamReader? _reader;
  bool _connected = false;

  /// Il tentativo in corso: chi chiude, o ne comincia un altro, lo abbandona.
  int _attempt = 0;

  ControllerGrantConfig _grants = ControllerGrantConfig.none;
  int _grantRevision = 0;
  bool _firstDelivery = false;

  /// Grant ricevuti nella prima consegna.
  @override
  ControllerGrantConfig get grants => _grants;

  /// Revisione dei grant dichiarata dall'hub.
  @override
  int get grantRevision => _grantRevision;

  /// Nome dell'hub fissato dal pairing.
  @override
  String get hubName => _record.name;

  /// Identificativo di questo telefono nel registro dell'hub.
  @override
  String get controllerId => _record.controllerId;

  /// Vero quando l'hub ha marcato la consegna come primo contatto.
  bool get firstDelivery => _firstDelivery;

  /// Indirizzi del canale fissati dal pairing.
  List<String> get addresses => _record.addresses;

  @override
  bool get isConnected => _connected;

  @override
  Future<void> connect() async {
    if (_connected) return;
    final pin = _record.certificateSha256;
    if (pin == null) {
      throw const ChannelTransportException(
        ChannelCloseReason.unconfigured,
        'record dell\'hub senza impronta del certificato',
      );
    }
    // Gli indirizzi partono uno dopo l'altro, senza attendere che il
    // precedente risponda, e vale il primo che si fa riconoscere: fuori casa
    // quello di casa può tacere a lungo (AD-101).
    final attempt = ++_attempt;
    final waiting = <String>[if (!awayOnly) ..._record.addresses];
    // Casa per prima; fuori casa soltanto se tarda o se non risponde nessuno.
    final road = _away;
    var away = road != null && (awayOnly || road.due) ? road : null;
    var searching = false;
    final tardy = Stopwatch()..start();
    final open = <Future<_Reached>>[];
    ChannelTransportException? failure;
    void abandon() {
      for (final reached in open) {
        unawaited(reached.then((reached) => reached.socket?.destroy()));
      }
    }

    while (waiting.isNotEmpty || open.isNotEmpty || away != null) {
      if (waiting.isNotEmpty) open.add(_reach(waiting.removeAt(0), pin));
      final late = awayHeadStart - tardy.elapsed;
      if (away != null &&
          waiting.isEmpty &&
          (open.isEmpty || late <= Duration.zero)) {
        if (!awayOnly) away.trying();
        open.add(_reachAway(away, pin));
        away = null;
        searching = true;
      }
      final reached = await _first(
        open,
        orAfter: waiting.isNotEmpty
            ? headStart
            : away != null
            ? late
            : searching && open.length == 1 && !awayOnly
            ? homeAgain
            : null,
      );
      if (attempt != _attempt) {
        abandon();
        throw const ChannelTransportException(
          ChannelCloseReason.connectionFailed,
          'tentativo abbandonato',
        );
      }
      if (reached == null) {
        // Il computer può essere tornato a casa nel frattempo.
        if (searching && waiting.isEmpty && open.length == 1) {
          waiting.addAll(_record.addresses);
        }
        continue;
      }
      open.remove(reached.self);
      if (reached.away) searching = false;
      final socket = reached.socket;
      if (socket == null) {
        if (reached.away && !awayOnly) road?.failed();
        failure = _worse(failure, reached.failure!);
        continue;
      }
      try {
        await _greet(socket, attempt);
        abandon();
        if (!awayOnly && road != null) {
          reached.away ? road.reached() : unawaited(road.rest());
        }
        return;
      } on ChannelTransportException catch (error) {
        if (attempt != _attempt || error.reason == ChannelCloseReason.revoked) {
          abandon();
          rethrow;
        }
        failure = _worse(failure, error);
      }
    }
    throw ChannelTransportException(
      failure?.reason ?? ChannelCloseReason.connectionFailed,
      failure == null
          ? 'nessun indirizzo raggiungibile'
          : 'ultimo esito: ${failure.reason.name}',
    );
  }

  /// Ciò che conviene dire quando nessun indirizzo va: chi ha risposto con un
  /// altro certificato conta più di chi tace.
  static ChannelTransportException _worse(
    ChannelTransportException? before,
    ChannelTransportException now,
  ) =>
      before?.reason == ChannelCloseReason.pinMismatch ? before! : now;

  /// Il primo indirizzo che ha finito, o `null` se passa prima [orAfter].
  static Future<_Reached?> _first(
    List<Future<_Reached>> open, {
    required Duration? orAfter,
  }) async {
    final first = Completer<_Reached?>();
    void take(_Reached? reached) {
      if (!first.isCompleted) first.complete(reached);
    }

    final timer = orAfter == null ? null : Timer(orAfter, () => take(null));
    for (final reached in open) {
      unawaited(reached.then(take));
    }
    final done = await first.future;
    timer?.cancel();
    return done;
  }

  /// Prova un indirizzo fino al certificato, senza dire altro.
  Future<_Reached> _reach(String address, String pin) => _tried(() {
    final (host, port) = _parseAddress(address);
    return _open(
      pin,
      connectTimeout,
      (accept) => SecureSocket.connect(
        host,
        port,
        context: _context,
        timeout: connectTimeout,
        onBadCertificate: accept,
      ),
    );
  });

  /// Vero se il computer risponde a uno degli indirizzi di casa. Si ferma al
  /// certificato: non si presenta e non apre il canale.
  Future<bool> homeAnswers() async {
    final pin = _record.certificateSha256;
    if (pin == null) return false;
    final tried = await Future.wait(<Future<_Reached>>[
      for (final address in _record.addresses) _reach(address, pin),
    ]);
    for (final reached in tried) {
      reached.socket?.destroy();
    }
    return tried.any((reached) => reached.socket != null);
  }

  /// Lo stesso, attraverso la strada fuori casa.
  Future<_Reached> _reachAway(AwayRoad road, String pin) => _tried(
    () => _open(pin, awayTimeout, (accept) async {
      final near = await road.enter(_record.away!);
      try {
        return await SecureSocket.secure(
          near,
          host: 'totum',
          context: _context,
          onBadCertificate: accept,
        );
      } on Object {
        near.destroy();
        rethrow;
      }
    }),
    away: true,
  );

  static Future<_Reached> _tried(
    Future<SecureSocket> Function() open, {
    bool away = false,
  }) {
    late final Future<_Reached> self;
    Future<_Reached> run() async {
      // Un giro dopo, quando `self` c'è.
      await null;
      try {
        return _Reached(self, socket: await open(), away: away);
      } on ChannelTransportException catch (error) {
        return _Reached(self, failure: error, away: away);
      }
    }

    return self = run();
  }

  static Future<SecureSocket> _open(
    String pin,
    Duration within,
    Future<SecureSocket> Function(bool Function(X509Certificate)) reach,
  ) async {
    var callbackInvoked = false;
    var callbackAccepted = false;
    final SecureSocket socket;
    try {
      final reaching = reach((certificate) {
        callbackInvoked = true;
        callbackAccepted = _matchesPin(certificate.der, pin);
        return callbackAccepted;
      });
      socket = await reaching.timeout(
        within,
        onTimeout: () {
          // Chi arriva dopo non serve più a nessuno.
          unawaited(
            reaching.then((late) => late.destroy(), onError: (Object _) {}),
          );
          throw TimeoutException('oltre la scadenza', within);
        },
      );
    } on Object catch (error) {
      if (error is HandshakeException || error is TlsException) {
        throw ChannelTransportException(
          callbackInvoked && !callbackAccepted
              ? ChannelCloseReason.pinMismatch
              : ChannelCloseReason.handshakeClosed,
          'handshake TLS non riuscito',
        );
      }
      throw const ChannelTransportException(
        ChannelCloseReason.connectionFailed,
        'indirizzo non raggiungibile',
      );
    }

    final peer = socket.peerCertificate;
    if (peer == null || !_matchesPin(peer.der, pin)) {
      socket.destroy();
      throw const ChannelTransportException(
        ChannelCloseReason.pinMismatch,
        'il certificato dell\'hub non coincide con il pin del pairing',
      );
    }

    return socket;
  }

  /// La prima consegna, con il computer riconosciuto.
  Future<void> _greet(SecureSocket socket, int attempt) async {
    final reader = FrameStreamReader(socket, exchangeTimeout: exchangeTimeout);
    try {
      await _deliver(socket, reader);
      if (attempt != _attempt) {
        throw const ChannelTransportException(
          ChannelCloseReason.connectionFailed,
          'tentativo abbandonato',
        );
      }
    } on Object {
      await reader.close();
      socket.destroy();
      rethrow;
    }
    _socket = socket;
    _reader = reader;
    _connected = true;
  }

  Future<void> _deliver(SecureSocket socket, FrameStreamReader reader) async {
    final Map<String, Object?> welcome;
    try {
      final frame = await reader.readNextFrame().timeout(exchangeTimeout);
      if (frame == null) {
        throw const ChannelTransportException(
          ChannelCloseReason.handshakeClosed,
          'chiusura prima di welcome',
        );
      }
      welcome = decodeJsonDocument(frame);
    } on ChannelTransportException {
      rethrow;
    } on Object {
      throw const ChannelTransportException(
        ChannelCloseReason.handshakeClosed,
        'prima consegna non leggibile',
      );
    }
    if (isRevokedDocument(welcome)) {
      throw const ChannelTransportException(
        ChannelCloseReason.revoked,
        'controller revocato dall\'hub',
      );
    }
    final WelcomeDelivery delivery;
    try {
      delivery = parseWelcome(welcome);
    } on ChannelContactException catch (error) {
      throw ChannelTransportException(
        ChannelCloseReason.handshakeClosed,
        error.detail,
      );
    }

    try {
      socket.add(encodeJsonFrame(<String, Object?>{
        'schemaVersion': channelContactSchemaVersion,
        'type': welcomeAckType,
      }));
      await socket.flush().timeout(exchangeTimeout);
      final ackFrame = await reader.readNextFrame().timeout(exchangeTimeout);
      if (ackFrame == null) {
        throw const ChannelContactException('chiusura prima di ackOk');
      }
      validateAckOk(decodeJsonDocument(ackFrame));
    } on ChannelContactException catch (error) {
      throw ChannelTransportException(
        ChannelCloseReason.handshakeClosed,
        error.detail,
      );
    } on Object {
      throw const ChannelTransportException(
        ChannelCloseReason.handshakeClosed,
        'riscontro della prima consegna non ricevuto',
      );
    }

    _grants = delivery.grants;
    _grantRevision = delivery.grantRevision;
    _firstDelivery = delivery.firstDelivery;
  }

  @override
  Future<void> send(Map<String, Object?> document) async {
    final socket = _socket;
    if (!_connected || socket == null) {
      throw const NotConnectedException();
    }
    socket.add(encodeJsonFrame(document));
    await socket.flush().timeout(exchangeTimeout);
  }

  @override
  Future<Map<String, Object?>?> receive() async {
    final reader = _reader;
    if (!_connected || reader == null) {
      throw const NotConnectedException();
    }
    final frame = await reader.readNextFrame();
    if (frame == null) return null;
    return decodeJsonDocument(frame);
  }

  @override
  Future<void> close() async {
    _attempt += 1;
    if (!_connected && _socket == null && _reader == null) return;
    _connected = false;
    _grants = ControllerGrantConfig.none;
    _grantRevision = 0;
    _firstDelivery = false;
    final reader = _reader;
    final socket = _socket;
    _reader = null;
    _socket = null;
    await reader?.close();
    socket?.destroy();
  }

  @override
  String toString() => 'ChannelTransport(addresses: ${addresses.length}, '
      'connected: $_connected)';

  static (String, int) _parseAddress(String address) {
    final separator = address.lastIndexOf(':');
    if (separator <= 0 || separator == address.length - 1) {
      throw const ChannelTransportException(
        ChannelCloseReason.connectionFailed,
        'indirizzo del canale non canonico',
      );
    }
    var host = address.substring(0, separator);
    if (host.startsWith('[') && host.endsWith(']')) {
      host = host.substring(1, host.length - 1);
    }
    final port = int.tryParse(address.substring(separator + 1));
    if (port == null || port < 1024 || port > 65535) {
      throw const ChannelTransportException(
        ChannelCloseReason.connectionFailed,
        'porta del canale non canonica',
      );
    }
    return (host, port);
  }

  static bool _matchesPin(List<int> der, String pin) =>
      _sha256Hex(der) == pin;

  static String _sha256Hex(List<int> bytes) {
    final digest = SHA256Digest().process(Uint8List.fromList(bytes));
    final buffer = StringBuffer();
    for (final byte in digest) {
      buffer.write(byte.toRadixString(16).padLeft(2, '0'));
    }
    return buffer.toString();
  }
}

/// Com'è finito un indirizzo: un collegamento con il computer giusto, o perché
/// no.
final class _Reached {
  const _Reached(this.self, {this.socket, this.failure, this.away = false});

  final Future<_Reached> self;
  final SecureSocket? socket;
  final ChannelTransportException? failure;

  /// Vero se ci è passato fuori casa.
  final bool away;
}
