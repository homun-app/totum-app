// La preferenza di lingua: l'unico dato che non è identità a stare nella
// custodia.
//
// È una preferenza dell'interfaccia, non un contenuto (TB-15): il record dice
// soltanto quale lingua la persona ha scelto nelle impostazioni, e sta nella
// custodia esistente perché è l'archivio persistente che l'app già ha —
// niente `shared_preferences` e niente cartella di supporto (che richiederebbe
// `path_provider` o un canale nativo nuovo) per un solo valore. Il record si
// scrive soltanto al cambio di lingua: l'avvio, le sessioni e le decisioni non
// lo toccano.
//
// Come gli altri record è versionato e chiuso ai campi sconosciuti; uno che
// non si lascia leggere non cancella nulla: si segue il telefono.

import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../identity/validation.dart';
import '../l10n/app_language.dart';
import 'secure_records.dart';

/// Chiave del record delle preferenze nella custodia.
const String preferencesRecordKey = 'totum.prefs.v1';

/// L'unico campo del record oltre a `schemaVersion`.
const String _languageField = 'language';

/// Custodia della preferenza di lingua. In produzione l'archivio protetto; in
/// prova un finto.
abstract interface class LanguagePreferenceStore {
  /// La lingua scelta l'ultima volta, oppure `null` se seguiva il telefono.
  /// Non lancia mai: un record illeggibile vale come assente.
  Future<AppLanguage?> load();

  /// Ricorda [language]; con [AppLanguage.system] non resta nulla.
  Future<void> save(AppLanguage language);
}

/// La custodia della preferenza; in produzione l'archivio protetto della
/// piattaforma.
final languagePreferenceStoreProvider = Provider<LanguagePreferenceStore>(
  (ref) => CustodyLanguagePreferenceStore(),
);

/// Il testo del record per [language]: `null` quando non c'è nulla da tenere.
String? encodeLanguagePreference(AppLanguage language) {
  if (language == AppLanguage.system) return null;
  return jsonEncode(<String, Object?>{
    'schemaVersion': 1,
    _languageField: language.name,
  });
}

/// La lingua di un record, oppure `null` se il testo non è un record di questa
/// versione con una lingua nota.
AppLanguage? decodeLanguagePreference(String? raw) {
  if (raw == null) return null;
  try {
    final Object? decoded = jsonDecode(raw);
    if (decoded is! Map<String, Object?>) return null;
    final record = Map<String, Object?>.from(decoded);
    expectOnlyKeys(record, const <String>{'schemaVersion', _languageField});
    requireSchemaVersion(record);
    return AppLanguage.byName(requireString(record, _languageField));
  } on Object {
    return null;
  }
}

/// La preferenza nella custodia dell'identità (`SecureRecords`).
final class CustodyLanguagePreferenceStore implements LanguagePreferenceStore {
  CustodyLanguagePreferenceStore({SecureRecords? records})
    : _records = records ?? PlatformSecureRecords();

  final SecureRecords _records;

  @override
  Future<AppLanguage?> load() async {
    try {
      return decodeLanguagePreference(
        await _records.read(preferencesRecordKey),
      );
    } on Object {
      // La custodia non risponde: vale il telefono, e non si cancella nulla.
      return null;
    }
  }

  @override
  Future<void> save(AppLanguage language) async {
    final record = encodeLanguagePreference(language);
    if (record == null) {
      await _records.delete(preferencesRecordKey);
      return;
    }
    await _records.write(preferencesRecordKey, record);
  }
}
