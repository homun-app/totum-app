import 'dart:async';

import 'package:totum_flutter/voice/dictation.dart';
import 'package:totum_flutter/voice/voice_platform.dart';

/// Il motore di dettatura finto delle prove. Riceve gli stessi comandi del
/// vero (`initialize`, `listen`, `stop`, `cancel`) e fa arrivare ciò che la
/// prova decide: parziali, finale, errori. Nessuna prova
/// costruisce il motore vero, che parlerebbe al plugin.
final class FakeDictationEngine implements DictationEngine {
  FakeDictationEngine({
    this.availability = const DictationAvailability(
      available: true,
      supportedLocales: <String>['de-DE', 'en-US', 'it-IT'],
    ),
    this.onDevice = true,
    this.listenStarts = true,
  });

  /// Cosa dice `initialize`: disponibile, oppure il motivo per cui no.
  DictationAvailability availability;

  /// Cosa dice `supportsOnDeviceRecognition`.
  bool onDevice;

  /// Falso per un telefono che non riesce a mettersi in ascolto.
  bool listenStarts = true;

  /// Trattiene `initialize` finché non si completa: è il prompt dei permessi
  /// del sistema, che resta aperto finché la persona non risponde.
  Completer<void>? initializeGate;

  /// Trattiene `listen`: il telefono ci mette un momento a riascoltare.
  Completer<void>? listenGate;

  int initializations = 0;
  int stops = 0;
  int cancels = 0;

  /// Ogni ascolto richiesto, con la lingua e se sul dispositivo.
  final List<({String? localeId, bool onDevice})> listens =
      <({String? localeId, bool onDevice})>[];

  bool _listening = false;

  /// L'ultimo testo sentito: è quello che `stop` restituisce come finale,
  /// come fa il motore vero.
  String _lastHeard = '';

  final StreamController<DictationResult> _results =
      StreamController<DictationResult>.broadcast();
  final StreamController<DictationFailure> _failures =
      StreamController<DictationFailure>.broadcast();

  @override
  Stream<DictationResult> get results => _results.stream;

  @override
  Stream<DictationFailure> get failures => _failures.stream;

  @override
  bool get isListening => _listening;

  @override
  Future<DictationAvailability> initialize() async {
    initializations += 1;
    await initializeGate?.future;
    return availability;
  }

  @override
  Future<bool> supportsOnDeviceRecognition(String? localeId) async => onDevice;

  @override
  Future<bool> listen({String? localeId, bool onDevice = false}) async {
    listens.add((localeId: localeId, onDevice: onDevice));
    if (!listenStarts) {
      fail(
        const DictationFailure(
          DictationFailureKind.listenFailed,
          code: 'error_listen_failed',
        ),
      );
      return false;
    }
    await listenGate?.future;
    _listening = true;
    _lastHeard = '';
    return true;
  }

  @override
  Future<void> stop() async {
    stops += 1;
    if (!_listening) return;
    // Chiude l'ascolto con un finale: anche vuoto, se non ha sentito nulla.
    emitFinal(_lastHeard);
  }

  @override
  Future<void> cancel() async {
    cancels += 1;
    _listening = false;
  }

  /// Il telefono sente una frase ancora in corso.
  void emitPartial(String text) {
    _listening = true;
    _lastHeard = text;
    _results.add(DictationResult(text, isFinal: false));
  }

  /// L'ascolto si chiude con un testo finale.
  void emitFinal(String text) {
    _listening = false;
    _lastHeard = text;
    _results.add(DictationResult(text, isFinal: true));
  }

  /// L'ascolto si interrompe per il motivo dato.
  void fail(DictationFailure failure) {
    _listening = false;
    _failures.add(failure);
  }

  void dispose() {
    unawaited(_results.close());
    unawaited(_failures.close());
  }
}

/// I servizi del telefono, finti: il canale nativo non esiste in prova.
final class FakeVoicePlatform implements VoicePlatform {
  FakeVoicePlatform({
    this.support = const SpeechServiceSupport(available: true, onDevice: true),
    this.opensSettings = true,
  });

  SpeechServiceSupport support;

  /// Falso per un telefono che non riesce ad aprire le impostazioni.
  bool opensSettings;

  int settingsRequests = 0;

  @override
  Future<SpeechServiceSupport> speechSupport({String? localeId}) async =>
      support;

  @override
  Future<bool> openAppSettings() async {
    settingsRequests += 1;
    return opensSettings;
  }
}
