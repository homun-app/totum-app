import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:totum_flutter/identity/device_key.dart';
import 'package:totum_flutter/identity/hub_record.dart';
import 'package:totum_flutter/identity/validation.dart';
import 'package:totum_flutter/transport/frame_codec.dart';

import 'test_pki.dart';

/// Hub TLS di prova in loopback: CA sintetica, certificato server, richiesta
/// del certificato client e prima consegna pilotabile dai test.
final class FakeHub {
  FakeHub._(
    this._server,
    this.pki,
    this.port,
    this._welcome,
    this._ack,
    this._onStreamOpen,
  ) {
    _subscription = _server.listen(_handle, onError: (_) {});
  }

  static Future<FakeHub> start({
    TestPki? pki,
    Map<String, Object?>? welcome,
    Map<String, Object?>? ack,
    List<Map<String, Object?>> Function(
      Map<String, Object?> open,
      int connection,
    )? onStreamOpen,
  }) async {
    final pkiInstance = pki ?? TestPki();
    final key = pkiInstance.newKey();
    final certificate = pkiInstance.issueServer(key);
    final context = SecurityContext(withTrustedRoots: false);
    // Come il daemon: il canale presenta il solo certificato dell'hub, così
    // il callback di pin vede esattamente il certificato fissato dal pairing.
    context.useCertificateChainBytes(
      utf8.encode(encodePem('CERTIFICATE', certificate)),
    );
    context.usePrivateKeyBytes(
      utf8.encode(encodePem('PRIVATE KEY', key.pkcs8)),
    );
    context.setTrustedCertificatesBytes(utf8.encode(pkiInstance.caPem));
    final server = await SecureServerSocket.bind(
      InternetAddress.loopbackIPv4,
      0,
      context,
      requestClientCertificate: true,
      requireClientCertificate: true,
    );
    return FakeHub._(
      server,
      pkiInstance,
      server.port,
      welcome ?? defaultWelcome(),
      ack ?? <String, Object?>{'schemaVersion': 1, 'type': 'ackOk'},
      onStreamOpen,
    )..serverCertificateSha256 = certificateSha256(certificate);
  }

  static Map<String, Object?> defaultWelcome() => <String, Object?>{
        'schemaVersion': 1,
        'type': 'welcome',
        'grantRevision': 3,
        'grants': <String, Object?>{
          'maxClass': 'medium',
          'destinations': <Object?>[
            <String, Object?>{'kind': 'hub'},
            <String, Object?>{'kind': 'project', 'id': 'p1'},
          ],
          'kinds': <Object?>['approval', 'input'],
        },
        'relayCredential': 'a' * 64,
        'firstDelivery': false,
      };

  final SecureServerSocket _server;
  final TestPki pki;
  final int port;
  Map<String, Object?> _welcome;
  final Map<String, Object?> _ack;
  final List<Map<String, Object?>> Function(
    Map<String, Object?> open,
    int connection,
  )? _onStreamOpen;
  late final StreamSubscription<SecureSocket> _subscription;
  final List<SecureSocket> _sockets = <SecureSocket>[];
  int _connections = 0;
  late final String serverCertificateSha256;

  /// Documenti ricevuti dal server dopo il `welcome`, in ordine.
  final List<Map<String, Object?>> received = <Map<String, Object?>>[];

  /// Punti non compressi dei certificati client presentati, in ordine.
  final List<Uint8List> clientPoints = <Uint8List>[];

  /// Errori del lato server, raccolti senza interrompere il test.
  final List<Object> errors = <Object>[];

  String get address => '127.0.0.1:$port';

  /// Collegamenti accettati finora, handshake compresi: ogni primo contatto
  /// e ogni rilettura del `welcome` è un collegamento.
  int get connections => _connections;

  /// Cambia il `welcome` delle connessioni successive (grant aggiornati).
  void setWelcome(Map<String, Object?> welcome) {
    _welcome = welcome;
  }

  HubRecord record({String? pin}) => HubRecord(
        hubPublicKey: pki.newKey().compressed,
        certificateSha256: pin ?? serverCertificateSha256,
        name: 'Hub di prova',
        addresses: <String>[address],
        controllerId: '00112233445566778899aabbccddeeff',
        pairingId: 'ffeeddccbbaa99887766554433221100',
        pairedAtMs: 1790000000000,
      );

  Future<void> _handle(SecureSocket socket) async {
    final connection = _connections++;
    _sockets.add(socket);
    final peer = socket.peerCertificate;
    if (peer != null) {
      try {
        clientPoints.add(
          ParsedCertificate.parse(peer.der).uncompressedPoint,
        );
      } on Object catch (error) {
        errors.add(error);
      }
    }
    final reader = FrameStreamReader(socket);
    final welcome = _welcome;
    try {
      socket.add(encodeJsonFrame(welcome));
      await socket.flush();
      final ack = await reader.readNextFrame();
      if (ack == null) return;
      received.add(decodeJsonDocument(ack));
      if (welcome['type'] == 'appError') return;
      socket.add(encodeJsonFrame(_ack));
      await socket.flush();
      while (true) {
        final frame = await reader.readNextFrame();
        if (frame == null) return;
        final document = decodeJsonDocument(frame);
        received.add(document);
        final responder = _onStreamOpen;
        if (responder == null) continue;
        for (final response in responder(document, connection)) {
          socket.add(encodeJsonFrame(response));
          await socket.flush();
        }
      }
    } on Object catch (error) {
      errors.add(error);
    } finally {
      await reader.close();
      socket.destroy();
    }
  }

  /// Invia un documento a tutte le connessioni attive (consegne live).
  void pushDocument(Map<String, Object?> document) {
    final frame = encodeJsonFrame(document);
    for (final socket in _sockets) {
      try {
        socket.add(frame);
      } on Object catch (error) {
        errors.add(error);
      }
    }
  }

  Future<void> close() async {
    await _subscription.cancel();
    await _server.close();
    for (final socket in _sockets) {
      socket.destroy();
    }
    _sockets.clear();
  }
}
