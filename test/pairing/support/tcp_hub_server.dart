import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'simulated_hub.dart';

/// Mette in rete un [SimulatedPairingHub] su un TCP di loopback.
///
/// Accetta un solo client, converte le righe in arrivo in documenti per l'hub
/// e riscrive come righe NDJSON i documenti prodotti dall'hub. La
/// crittografia resta quella scritta per C1: qui si misura il trasporto.
final class TcpPairingHubServer {
  TcpPairingHubServer._(this._server, this.hub);

  final ServerSocket _server;
  final SimulatedPairingHub hub;
  final List<Socket> _sockets = <Socket>[];
  final List<StreamSubscription<Object?>> _subscriptions =
      <StreamSubscription<Object?>>[];
  bool _accepted = false;
  bool _closed = false;

  /// Mette in rete l'hub costruito con l'indirizzo effimero del server: il QR
  /// dell'hub porta proprio quell'indirizzo.
  static Future<TcpPairingHubServer> start(
    SimulatedPairingHub Function(String address) build,
  ) async {
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final hub = build('127.0.0.1:${server.port}');
    final result = TcpPairingHubServer._(server, hub);
    server.listen(result._accept);
    return result;
  }

  String get address => '127.0.0.1:${_server.port}';

  void _accept(Socket socket) {
    if (_accepted || _closed) {
      socket.destroy();
      return;
    }
    _accepted = true;
    _sockets.add(socket);
    _subscriptions.add(
      hub.incoming.listen(
        (message) => socket.add(utf8.encode('${jsonEncode(message)}\n')),
      ),
    );
    _subscriptions.add(
      socket
          .cast<List<int>>()
          .transform(utf8.decoder)
          .transform(const LineSplitter())
          .listen((line) {
        if (line.isEmpty) return;
        final decoded = jsonDecode(line);
        if (decoded is Map<String, Object?>) hub.send(decoded);
      }),
    );
  }

  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    for (final socket in _sockets) {
      socket.destroy();
    }
    await _server.close();
  }
}

/// Server di prova che scrive byte grezzi e non interpreta le righe.
final class TcpScriptServer {
  TcpScriptServer._(this._server);

  final ServerSocket _server;
  final Completer<Socket> _connected = Completer<Socket>();
  final List<Socket> _sockets = <Socket>[];

  static Future<TcpScriptServer> start() async {
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final result = TcpScriptServer._(server);
    server.listen((socket) {
      result._sockets.add(socket);
      // Il server di prova non interpreta i byte in arrivo: li drena, così un
      // reset non diventa un errore non gestito della zona di prova.
      socket.listen((_) {}, onError: (Object _) {});
      if (!result._connected.isCompleted) {
        result._connected.complete(socket);
      }
    });
    return result;
  }

  String get address => '127.0.0.1:${_server.port}';

  Future<Socket> get connected => _connected.future;

  int get connections => _sockets.length;

  Socket get socket => _sockets.single;

  void addBytes(List<int> bytes) => socket.add(bytes);

  void addLine(Map<String, Object?> document) =>
      addBytes(<int>[...utf8.encode(jsonEncode(document)), 0x0A]);

  Future<void> close() async {
    for (final socket in _sockets) {
      socket.destroy();
    }
    await _server.close();
  }
}

/// Indirizzo di loopback su cui nessuno ascolta, per il caso irraggiungibile.
Future<String> closedLoopbackAddress() async {
  final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
  final port = server.port;
  await server.close();
  return '127.0.0.1:$port';
}
