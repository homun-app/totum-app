/// Codici chiusi degli errori della cerimonia di pairing (D12).
///
/// I messaggi non contengono mai materiale della cerimonia: né codici, né
/// chiavi, né nonce, né MAC.
enum PairingErrorCode {
  /// Un valore esadecimale non è minuscolo o non ha la lunghezza attesa.
  invalidHex,

  /// Il codice scelto non è utilizzabile.
  invalidCode,

  /// Il QR del pairing non è conforme al formato `totum://pair/1`.
  invalidQr,

  /// L'indirizzo del computer non è un `host:porta` valido.
  invalidAddress,

  /// Il `salt` del record non è utilizzabile.
  invalidSalt,

  /// La finestra dichiarata non è futura o supera la durata ammessa.
  invalidWindow,

  /// La finestra è scaduta.
  expired,

  /// L'hub ha annullato la cerimonia.
  cancelled,

  /// I tentativi della finestra sono esauriti.
  attemptsExhausted,

  /// Il messaggio non è JSON valido o non rispetta il formato atteso.
  invalidMessage,

  /// Lo schema del messaggio è più recente di quello compreso.
  unsupportedSchema,

  /// Il messaggio non è ammesso nello stato corrente.
  unexpectedMessage,

  /// La conferma SPAKE2+ del verifier non verifica.
  confirmationFailed,

  /// Il canale provvisorio ha rifiutato il messaggio.
  channelRejected,

  /// La descrizione del controller non è valida.
  invalidPayload,

  /// La chiave pubblica non è un punto compresso utilizzabile.
  invalidPublicKey,

  /// Il codice di verifica non coincide con quello mostrato dall'hub.
  verificationMismatch,

  /// L'esito confermato non supera la verifica del MAC o dei riferimenti.
  outcomeMismatch,

  /// La transizione richiesta non è ammessa dallo stato corrente.
  invalidState,

  /// Il QR non dichiara la porta del canale TLS dell'hub (C2): senza canale
  /// il computer non è raggiungibile dopo la cerimonia.
  channelUnavailable,

  /// Il collegamento con il computer è caduto durante la cerimonia (C1.5).
  connectionLost,

  /// Il computer ha inviato una riga oltre il limite di 64 KiB (C1.5).
  lineTooLong,

  /// Questo telefono risulta già associato al computer con la stessa chiave:
  /// l'hub chiude il collegamento dopo la conferma, senza dire perché. Va
  /// revocato dall'app di Totum sul computer e si riprova.
  alreadyAssociated,
}

/// Errore tipizzato della cerimonia di pairing.
final class PairingException implements Exception {
  const PairingException(this.code, this.detail);

  final PairingErrorCode code;

  /// Dettaglio privo di segreti, adatto a log e messaggi.
  final String detail;

  @override
  String toString() => 'PairingException(${code.name}): $detail';
}
