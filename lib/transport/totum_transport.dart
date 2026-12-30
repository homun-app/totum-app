import 'dart:async';

import 'frame_codec.dart';

sealed class TransportStateException implements Exception {
  const TransportStateException(this.message);
  final String message;

  @override
  String toString() => 'TransportStateException: $message';
}

final class NotConnectedException extends TransportStateException {
  const NotConnectedException() : super('transport is not connected');
}

final class TransportClosedException extends TransportStateException {
  const TransportClosedException() : super('transport is closed');
}

/// Interfaccia di trasporto verso l'hub Totum.
///
/// Il livello di trasporto parla esclusivamente tramite frame composti da
/// 4 byte big-endian di lunghezza e un documento JSON UTF-8 entro 64 KiB,
/// con scadenza complessiva di scambio di 5 secondi ([defaultExchangeTimeout]).
abstract interface class TotumTransport {
  bool get isConnected;

  Future<void> connect();

  /// Invia un singolo documento JSON incorniciato entro la scadenza di scambio.
  Future<void> send(Map<String, Object?> document);

  /// Riceve il prossimo documento JSON incorniciato (o `null` a connessione chiusa).
  Future<Map<String, Object?>?> receive();

  Future<void> close();
}

/// Stub documentato per il futuro trasporto su socket reale.
///
/// In questo incremento D12 (pairing SPAKE2+) e D13 (canale di rete cifrato e
/// prova di possesso dell'identità dell'hub) non esistono ancora: questo stub
/// rifiuta esplicitamente ogni connessione con [UnsupportedError] per non
/// fingere sicurezza o trasporto in chiaro su rete.
final class SocketTransport implements TotumTransport {
  SocketTransport({
    required this.host,
    required this.port,
    this.exchangeTimeout = defaultExchangeTimeout,
  });

  final String host;
  final int port;
  final Duration exchangeTimeout;

  @override
  bool get isConnected => false;

  @override
  Future<void> connect() {
    throw UnsupportedError(
      'SocketTransport non disponibile prima di D12 (pairing) e D13 '
      '(canale cifrato con prova di possesso): il client non apre socket '
      'in chiaro.',
    );
  }

  @override
  Future<void> send(Map<String, Object?> document) {
    throw UnsupportedError(
      'SocketTransport non disponibile prima di D12 e D13.',
    );
  }

  @override
  Future<Map<String, Object?>?> receive() {
    throw UnsupportedError(
      'SocketTransport non disponibile prima di D12 e D13.',
    );
  }

  @override
  Future<void> close() async {}
}
