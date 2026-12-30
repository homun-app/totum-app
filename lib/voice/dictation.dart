// Il confine fra l'app e il motore di dettatura del telefono.
//
// L'app parla soltanto con [DictationEngine]. Il plugin `speech_to_text`
// (`SFSpeechRecognizer` su iOS, `SpeechRecognizer` su Android) sta dietro
// [SpeechDictationEngine] e le prove usano un motore finto: nessuna prova
// tocca il plugin vero. Sul confine passano testo parziale e finale, livello
// sonoro, errori e disponibilità, e nient'altro.
//
// Il testo riconosciuto vive soltanto nella memoria del processo, come la
// bozza di una risposta (TB-15): chi scrive questo confine non registra,
// non stampa e non conserva nulla di ciò che ha sentito.


import 'package:flutter/foundation.dart';

export 'speech_dictation_engine.dart' show dictationEngineProvider;

/// Perché la dettatura non è disponibile su questo telefono.
enum DictationUnavailableReason {
  /// La persona non ha concesso il microfono (su iOS anche il riconoscimento
  /// vocale): si può concedere dalle impostazioni del telefono.
  permissionDenied,

  /// Il telefono non ha un servizio di riconoscimento vocale: le impostazioni
  /// non cambiano nulla, resta la tastiera.
  speechServiceMissing,

  /// Il telefono non sa dettare da solo, e la persona non ha detto sì al
  /// servizio vocale, che può mandare l'audio ad Apple o Google.
  serviceNotChosen,
}

/// Cosa sa fare il motore dopo [`DictationEngine.initialize`].
@immutable
class DictationAvailability {
  const DictationAvailability({
    required this.available,
    this.reason,
    this.supportedLocales = const <String>[],
    this.localeNames = const <String, String>{},
    this.defaultLocale,
  }) : assert(
          available || reason != null,
          'un motore non disponibile dice perché',
        );

  /// Un telefono che non può dettare, con il motivo.
  const DictationAvailability.unavailable(
    DictationUnavailableReason this.reason,
  )   : available = false,
        supportedLocales = const <String>[],
        localeNames = const <String, String>{},
        defaultLocale = null;

  /// Vero quando il motore è pronto a sentire.
  final bool available;

  /// Il motivo quando non lo è.
  final DictationUnavailableReason? reason;

  /// Lingue che il motore dichiara di capire, come le nomina lui
  /// (`it-IT`), nell'ordine in cui le offre.
  final List<String> supportedLocales;

  /// Come il telefono chiama le lingue di [supportedLocales], quando lo dice.
  final Map<String, String> localeNames;

  /// La lingua che il motore userebbe senza indicazioni.
  final String? defaultLocale;
}

/// Un testo riconosciuto: parziale mentre si parla, finale quando
/// l'ascolto si chiude. Sta solo in memoria.
@immutable
class DictationResult {
  const DictationResult(this.text, {required this.isFinal});

  final String text;
  final bool isFinal;

  @override
  bool operator ==(Object other) =>
      other is DictationResult &&
      other.text == text &&
      other.isFinal == isFinal;

  @override
  int get hashCode => Object.hash(text, isFinal);

  @override
  String toString() => 'DictationResult(${isFinal ? 'finale' : 'parziale'})';
}

/// Che genere di problema ha interrotto l'ascolto. Guida il messaggio in
/// parole; il codice del motore resta a parte, per chi diagnostica.
enum DictationFailureKind {
  /// Silenzio: non è arrivata nessuna parola.
  noSpeech,

  /// Il servizio vocale non ha risposto o ha perso la connessione.
  network,

  /// Il microfono non si può usare.
  audio,

  /// Il servizio vocale serve un'altra richiesta.
  busy,

  /// La lingua non è installata o non è supportata.
  languageNotSupported,

  /// Il riconoscimento vocale è spento nelle impostazioni del telefono.
  speechDisabled,

  /// Il permesso è stato tolto mentre si dettava.
  permissionDenied,

  /// L'ascolto non è partito.
  listenFailed,

  /// Un'interruzione che non si sa classificare.
  unknown,
}

/// Un'interruzione dell'ascolto: [kind] dice che cosa è successo in parole,
/// [code] è il codice del motore, solo per la diagnosi.
@immutable
class DictationFailure {
  const DictationFailure(this.kind, {this.code});

  final DictationFailureKind kind;
  final String? code;

  @override
  bool operator ==(Object other) =>
      other is DictationFailure && other.kind == kind && other.code == code;

  @override
  int get hashCode => Object.hash(kind, code);

  @override
  String toString() => 'DictationFailure(${kind.name}, $code)';
}

/// Il motore di dettatura del telefono, dietro un'interfaccia dell'app.
///
/// Il ciclo di un giro è `initialize` → `listen` → (`stop` | `cancel`); gli
/// eventi arrivano sui tre stream. `stop` chiude l'ascolto e fa arrivare un
/// risultato finale (anche vuoto); `cancel` chiude senza finale. Nessun
/// metodo lancia: quello che non riesce passa da [failures] o dal valore di
/// ritorno.
abstract interface class DictationEngine {
  /// Testo riconosciuto: parziale mentre si parla, finale alla fine.
  Stream<DictationResult> get results;

  /// Perché l'ascolto si è interrotto prima di un risultato finale.
  Stream<DictationFailure> get failures;

  /// Vero fra `listen` riuscito e la fine dell'ascolto.
  bool get isListening;

  /// Prepara il motore e chiede i permessi che mancano. Non lancia mai:
  /// un telefono che non può dettare risponde con il motivo.
  Future<DictationAvailability> initialize();

  /// Vero se per [localeId] (`null` per la lingua predefinita) il telefono
  /// riconosce la voce senza mandare l'audio altrove.
  Future<bool> supportsOnDeviceRecognition(String? localeId);

  /// Mette in ascolto. Vero se l'ascolto è partito; altrimenti il motivo è
  /// arrivato su [failures]. Con [onDevice] l'audio non lascia il telefono:
  /// se il telefono non può, l'ascolto non parte.
  Future<bool> listen({String? localeId, bool onDevice = false});

  /// Chiude l'ascolto facendo arrivare un risultato finale.
  Future<void> stop();

  /// Chiude l'ascolto senza risultato finale.
  Future<void> cancel();
}

String _normalizeTag(String tag) =>
    tag.trim().replaceAll('_', '-').toLowerCase();

String _languageOf(String tag) => _normalizeTag(tag).split('-').first;

/// La lingua con cui dettare: la prima fra [preferredLanguageTags] che il
/// motore dichiara di capire, esattamente; altrimenti la prima disponibile
/// nella stessa lingua (un telefono in italiano usa l'italiano che il motore
/// ha, anche se di un'altra regione); altrimenti la prima che il motore
/// offre. Senza lingue offerte è `null`: decide il motore.
///
/// Il risultato è sempre una delle [supportedLocales], nella forma in cui il
/// motore la scrive, oppure `null`.
String? chooseDictationLocale({
  required List<String> preferredLanguageTags,
  required List<String> supportedLocales,
}) {
  if (supportedLocales.isEmpty) return null;
  for (final preferred in preferredLanguageTags) {
    for (final supported in supportedLocales) {
      if (_normalizeTag(preferred) == _normalizeTag(supported)) {
        return supported;
      }
    }
  }
  for (final preferred in preferredLanguageTags) {
    final language = _languageOf(preferred);
    if (language.isEmpty) {
      continue;
    }
    for (final supported in supportedLocales) {
      if (_languageOf(supported) == language) return supported;
    }
  }
  return supportedLocales.first;
}

/// Traduce il codice di un errore del plugin nel genere di problema.
///
/// I codici sono quelli di `speech_to_text`: su Android quelli documentati
/// di `SpeechRecognizer`, su iOS quelli osservati da `SFSpeechRecognizer`.
/// `null` per un errore che non deve fermare l'ascolto (un annullamento che
/// l'app ha chiesto lei).
DictationFailure? dictationFailureForEngineCode(String code) {
  const byCode = <String, DictationFailureKind>{
    // Silenzio.
    'error_no_match': DictationFailureKind.noSpeech,
    'error_speech_timeout': DictationFailureKind.noSpeech,
    // Rete e servizio.
    'error_network': DictationFailureKind.network,
    'error_network_timeout': DictationFailureKind.network,
    'error_server': DictationFailureKind.network,
    'error_server_disconnected': DictationFailureKind.network,
    'error_too_many_requests': DictationFailureKind.network,
    'error_retry': DictationFailureKind.network,
    'error_speech_recognizer_connection_invalidated':
        DictationFailureKind.network,
    'error_speech_recognizer_connection_interrupted':
        DictationFailureKind.network,
    // Microfono.
    'error_audio_error': DictationFailureKind.audio,
    // Servizio occupato.
    'error_busy': DictationFailureKind.busy,
    'error_speech_recognizer_already_active': DictationFailureKind.busy,
    // Lingua.
    'error_language_not_supported': DictationFailureKind.languageNotSupported,
    'error_language_unavailable': DictationFailureKind.languageNotSupported,
    'error_assets_not_installed': DictationFailureKind.languageNotSupported,
    // Impostazioni del telefono.
    'error_speech_recognizer_disabled': DictationFailureKind.speechDisabled,
    // Permessi.
    'error_permission': DictationFailureKind.permissionDenied,
    'error_speech_recognizer_request_not_authorized':
        DictationFailureKind.permissionDenied,
  };
  if (code == 'error_request_cancelled') return null;
  return DictationFailure(
    byCode[code] ?? DictationFailureKind.unknown,
    code: code,
  );
}

/// Unisce la bozza di prima del giro con ciò che è stato riconosciuto dopo.
String joinDictationText(String base, String recognized) {
  final head = base.replaceFirst(RegExp(r'\s+$'), '');
  final tail = recognized.replaceFirst(RegExp(r'^\s+'), '');
  if (head.isEmpty) return tail;
  if (tail.isEmpty) return head;
  return '$head $tail';
}
