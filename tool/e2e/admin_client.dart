import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// Client minimo del canale amministrativo del daemon (`admin.sock`): un
/// frame è un prefisso di lunghezza a 32 bit big-endian e un documento JSON.
/// Usato solo dalla prova end-to-end: fa quello che fa la conferma del
/// pairing nell'app del Mac, senza la console su `/dev/tty`.
final class AdminClient {
  AdminClient(this.socketPath);

  final String socketPath;
  int _next = 0;

  Future<Map<String, Object?>> request(
    String type, [
    Map<String, Object?> fields = const {},
  ]) async {
    final socket = await Socket.connect(
      InternetAddress(socketPath, type: InternetAddressType.unix),
      0,
    ).timeout(const Duration(seconds: 5));
    try {
      final body = utf8.encode(jsonEncode(<String, Object?>{
        'surface': 'admin',
        'version': {'major': 1, 'minor': 0},
        'id': 'e2e-${_next++}',
        'type': type,
        ...fields,
      }));
      final header = ByteData(4)..setUint32(0, body.length);
      socket.add(header.buffer.asUint8List());
      socket.add(body);
      await socket.flush();
      final buffer = BytesBuilder();
      await for (final chunk in socket.timeout(const Duration(seconds: 10))) {
        buffer.add(chunk);
        final bytes = buffer.toBytes();
        if (bytes.length >= 4) {
          final length = ByteData.sublistView(bytes, 0, 4).getUint32(0);
          if (bytes.length >= 4 + length) {
            return jsonDecode(utf8.decode(bytes.sublist(4, 4 + length)))
                as Map<String, Object?>;
          }
        }
      }
      throw StateError('admin: connessione chiusa senza risposta a $type');
    } finally {
      socket.destroy();
    }
  }

  Future<List<Map<String, Object?>>> controllers() async {
    final reply = await request('listControllers');
    return (reply['controllers']! as List).cast<Map<String, Object?>>();
  }
}
