import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'pairing_link.dart';

/// Limite di una riga NDJSON, uguale a quello del contratto D12.
const int pairingMaxLineBytes = 64 * 1024;

/// Limite complessivo dell'apertura di un singolo indirizzo.
const Duration pairingConnectTimeout = Duration(seconds: 5);

/// Apre un collegamento TCP NDJSON verso un indirizzo `host:porta`.
PairingLink openTcpPairingLink(String address) => TcpPairingLink(address);

/// Trasporto di produzione della cerimonia D12: TCP NDJSON, un oggetto JSON
/// per riga, senza TLS (la cerimonia è già protetta da SPAKE2+ e dal canale).
///
/// La forma `toString` non espone indirizzi né contenuti.
final class TcpPairingLink implements PairingLink {
  TcpPairingLink(
    String address, {
    this.connectTimeout = pairingConnectTimeout,
  }) : _address = address;

  final Duration connectTimeout;
  final String _address;

  final StreamController<Map<String, Object?>> _incoming =
      StreamController<Map<String, Object?>>();
  final List<int> _buffer = <int>[];
  Socket? _socket;
  StreamSubscription<Uint8List>? _subscription;
  Future<void>? _opening;
  bool _closed = false;

  @override
  Stream<Map<String, Object?>> get incoming => _incoming.stream;

  @override
  String toString() => 'TcpPairingLink(${_closed ? 'closed' : 'open'})';

  @override
  Future<void> open() {
    if (_closed) {
      return Future<void>.error(
        const PairingLinkException(PairingLinkFailure.closed),
      );
    }
    final opening = _opening;
    if (opening != null) return opening;
    final future = _open();
    _opening = future;
    // Un'apertura fallita non resta in cache: il link può ritentare.
    unawaited(future.then<void>((_) {}, onError: (Object _) {
      if (identical(_opening, future)) _opening = null;
    }));
    return future;
  }

  Future<void> _open() async {
    final String host;
    final int port;
    try {
      (host, port) = _split(_address);
    } on Object {
      // Un indirizzo malformato è irraggiungibile, non un errore grezzo.
      throw const PairingLinkException(PairingLinkFailure.unreachable);
    }
    final Socket socket;
    try {
      socket = await Socket.connect(host, port, timeout: connectTimeout);
    } on Object {
      throw const PairingLinkException(PairingLinkFailure.unreachable);
    }
    if (_closed) {
      socket.destroy();
      throw const PairingLinkException(PairingLinkFailure.closed);
    }
    socket.setOption(SocketOption.tcpNoDelay, true);
    _socket = socket;
    // Un errore del socket completa anche `done`: senza gestore diventerebbe
    // un errore non gestito della zona dell'applicazione.
    unawaited(socket.done.then((_) {}, onError: (Object _) {}));
    _subscription = socket.listen(
      _onData,
      onError: (Object _) => _fail(PairingLinkFailure.closed),
      onDone: () => _fail(PairingLinkFailure.closed),
      cancelOnError: true,
    );
  }

  @override
  void send(Map<String, Object?> message) {
    final socket = _socket;
    if (_closed || socket == null) {
      throw const PairingLinkException(PairingLinkFailure.closed);
    }
    final line = <int>[...utf8.encode(jsonEncode(message)), 0x0A];
    if (line.length > pairingMaxLineBytes + 1) {
      throw const PairingLinkException(PairingLinkFailure.lineTooLong);
    }
    try {
      socket.add(line);
    } on Object {
      _fail(PairingLinkFailure.closed);
      throw const PairingLinkException(PairingLinkFailure.closed);
    }
  }

  @override
  Future<void> close() async {
    if (!_closed) {
      _closed = true;
      _socket?.destroy();
      _socket = null;
      final subscription = _subscription;
      _subscription = null;
      await subscription?.cancel();
    }
    if (!_incoming.isClosed) {
      if (_incoming.hasListener) {
        await _incoming.close();
      } else {
        // Senza ascoltatori la chiusura non si completa: non tratteniamo
        // il chiamante, il controller non consegnerà più nulla.
        unawaited(_incoming.close());
      }
    }
  }

  void _onData(Uint8List chunk) {
    if (_closed) return;
    _buffer.addAll(chunk);
    while (true) {
      final newline = _buffer.indexOf(0x0A);
      if (newline < 0) break;
      final line = _buffer.sublist(0, newline);
      _buffer.removeRange(0, newline + 1);
      if (!_deliver(line)) return;
    }
    if (_buffer.length > pairingMaxLineBytes) {
      // Un solo byte in più è ammesso se è il CR di una riga esattamente
      // al limite: il limite si applica dopo lo strip in `_deliver`.
      final pendingCr = _buffer.length == pairingMaxLineBytes + 1 &&
          _buffer.last == 0x0D;
      if (!pendingCr) {
        _fail(PairingLinkFailure.lineTooLong);
      }
    }
  }

  /// Decodifica e consegna una riga; restituisce `false` dopo un rifiuto.
  bool _deliver(List<int> line) {
    if (line.isNotEmpty && line.last == 0x0D) {
      line.removeLast();
    }
    if (line.length > pairingMaxLineBytes) {
      _fail(PairingLinkFailure.lineTooLong);
      return false;
    }
    if (line.isEmpty) {
      _fail(PairingLinkFailure.invalidMessage);
      return false;
    }
    final Object? decoded;
    try {
      decoded = jsonDecode(utf8.decode(line));
    } on FormatException {
      _fail(PairingLinkFailure.invalidMessage);
      return false;
    }
    if (decoded is! Map<String, Object?>) {
      _fail(PairingLinkFailure.invalidMessage);
      return false;
    }
    _incoming.add(decoded);
    return true;
  }

  void _fail(PairingLinkFailure reason) {
    if (_closed) return;
    _closed = true;
    _socket?.destroy();
    _socket = null;
    final subscription = _subscription;
    _subscription = null;
    unawaited(subscription?.cancel());
    if (!_incoming.isClosed) {
      _incoming.addError(PairingLinkException(reason));
      unawaited(_incoming.close());
    }
  }

  static (String, int) _split(String value) {
    final separator = value.lastIndexOf(':');
    final rawHost = value.substring(0, separator);
    final host = rawHost.startsWith('[') && rawHost.endsWith(']')
        ? rawHost.substring(1, rawHost.length - 1)
        : rawHost;
    return (host, int.parse(value.substring(separator + 1)));
  }
}
