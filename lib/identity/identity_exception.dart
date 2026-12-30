/// Codici chiusi degli errori di identità e dei formati locali.
///
/// I messaggi non contengono mai materiale crittografico: né chiavi, né
/// certificati, né impronte.
enum IdentityErrorCode {
  /// Lo schema del record è più recente di quello compreso.
  unsupportedSchema,

  /// Il documento non è JSON valido o non è un oggetto.
  malformedDocument,

  /// Un campo non previsto compare nel documento.
  unknownField,

  /// Un campo obbligatorio manca.
  missingField,

  /// Un campo ha un tipo o un valore non ammessi.
  invalidValue,

  /// La chiave privata, la chiave pubblica e il certificato non coincidono.
  identityMismatch,

  /// Manca l'identità locale ma esistono associazioni: serve una conferma.
  identityLost,
}

/// Errore tipizzato di identità o di formato locale.
final class IdentityException implements Exception {
  const IdentityException(this.code, this.detail);

  final IdentityErrorCode code;

  /// Dettaglio privo di segreti, adatto a log e messaggi.
  final String detail;

  @override
  String toString() => 'IdentityException(${code.name}): $detail';
}
