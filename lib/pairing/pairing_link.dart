/// Collegamento bidirezionale sui documenti JSON della cerimonia D12.
///
/// Il trasporto di produzione è il TCP NDJSON di [PairingLinkFailure]; nei
/// test un hub simulato implementa la stessa interfaccia senza rete.
abstract interface class PairingLink {
  Stream<Map<String, Object?>> get incoming;

  /// Apre il collegamento verso il computer; è idempotente.
  Future<void> open();

  void send(Map<String, Object?> message);

  Future<void> close();
}

/// Apre un collegamento verso uno degli indirizzi del computer.
typedef PairingLinkFactory = PairingLink Function(String address);

/// Motivo chiuso di un errore del trasporto di pairing.
enum PairingLinkFailure {
  /// Indirizzo non risolvibile, connessione rifiutata o scadenza di apertura.
  unreachable,

  /// Collegamento chiuso o in errore durante la cerimonia.
  closed,

  /// Riga o buffer oltre il limite di 64 KiB.
  lineTooLong,

  /// Riga vuota, UTF-8 non valido o JSON che non è un oggetto.
  invalidMessage,
}

/// Errore del trasporto di pairing, senza indirizzi né contenuti.
final class PairingLinkException implements Exception {
  const PairingLinkException(this.reason);

  final PairingLinkFailure reason;

  @override
  String toString() => 'PairingLinkException(${reason.name})';
}
