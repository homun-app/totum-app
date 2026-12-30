// Il motore di dettatura vero: `speech_to_text` dietro [DictationEngine].
//
// È l'unico punto dell'app che conosce il plugin. Le scelte che riguardano la
// privacy stanno qui:
//
// - l'audio non lascia mai il telefono se il telefono può farne a meno
//   (`onDevice`), e lo si chiede soltanto quando il telefono lo supporta;
// - il logging del plugin resta spento e il testo riconosciuto passa solo
//   sugli stream: niente log, niente stampa (TB-15);
// - su Android il plugin non chiede il permesso dei dispositivi vicini per
//   gli auricolari Bluetooth, che qui non servono.

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_to_text.dart';

import 'dictation.dart';
import 'voice_platform.dart';

/// Silenzio, dopo l'ultima parola, che chiude l'ascolto da sé.
const Duration dictationPauseFor = Duration(seconds: 3);

/// Durata massima di un giro di dettatura: il telefono lo può chiudere prima.
const Duration dictationListenFor = Duration(seconds: 60);

/// Attesa massima del risultato finale dopo `stop`: il telefono può non
/// mandarlo (per esempio dopo un silenzio), e l'ascolto deve comunque chiudersi.
const Duration dictationFinalGrace = Duration(seconds: 3);

/// Parole che conviene riconoscere bene: i nomi che si dicono parlando a un
/// agente. Su iOS orienta il riconoscimento (`contextualStrings`), su Android
/// dal 13 in poi; prima vengono ignorate.
const List<String> dictationContextualPhrases = <String>[
  'Totum',
  'Claude',
  'Codex',
  'Gemini',
  'OpenCode',
  'Cursor',
  'Copilot',
  'Grok',
  'Homun',
];

/// Il motore del telefono. In prova si sostituisce con un finto.
final dictationEngineProvider = Provider<DictationEngine>((ref) {
  final engine = SpeechDictationEngine(
    platform: ref.watch(voicePlatformProvider),
  );
  ref.onDispose(engine.dispose);
  return engine;
});

/// `speech_to_text` visto dall'app. Nessuna prova lo costruisce: il canale
/// nativo del plugin non esiste in prova.
final class SpeechDictationEngine implements DictationEngine {
  SpeechDictationEngine({SpeechToText? speech, required VoicePlatform platform})
      : _speech = speech ?? SpeechToText(),
        _platform = platform;

  final SpeechToText _speech;
  final VoicePlatform _platform;

  final StreamController<DictationResult> _results =
      StreamController<DictationResult>.broadcast();
  final StreamController<DictationFailure> _failures =
      StreamController<DictationFailure>.broadcast();

  /// Vero quando il risultato finale di questo giro è già passato.
  bool _finalSeen = false;

  /// Chiude l'ascolto se il telefono non manda né un finale né un errore.
  Timer? _finalWatchdog;

  @override
  Stream<DictationResult> get results => _results.stream;

  @override
  Stream<DictationFailure> get failures => _failures.stream;

  @override
  bool get isListening => _speech.isListening;

  @override
  Future<DictationAvailability> initialize() async {
    // Il telefono dice per primo se ha un servizio vocale: senza, non si
    // chiede nessun permesso.
    try {
      final support = await _platform.speechSupport();
      if (!support.available) {
        return const DictationAvailability.unavailable(
          DictationUnavailableReason.speechServiceMissing,
        );
      }
    } on Object {
      // Il telefono non ha risposto: lo dice il plugin qui sotto.
    }

    final bool granted;
    try {
      granted = await _speech.initialize(
        onError: _onEngineError,
        onStatus: _onEngineStatus,
        options: <SpeechConfigOption>[SpeechToText.androidNoBluetooth],
      );
    } on MissingPluginException {
      return const DictationAvailability.unavailable(
        DictationUnavailableReason.speechServiceMissing,
      );
    } on PlatformException catch (error) {
      return DictationAvailability.unavailable(switch (error.code) {
        'recognizerNotAvailable' ||
        'missingContext' ||
        'sdkTooLow' =>
          DictationUnavailableReason.speechServiceMissing,
        _ => DictationUnavailableReason.permissionDenied,
      });
    } on Object {
      return const DictationAvailability.unavailable(
        DictationUnavailableReason.speechServiceMissing,
      );
    }
    if (!granted) {
      return const DictationAvailability.unavailable(
        DictationUnavailableReason.permissionDenied,
      );
    }
    final locales = await _supportedLocales();
    return DictationAvailability(
      available: true,
      supportedLocales: locales.keys.toList(),
      localeNames: locales,
    );
  }

  /// Le lingue che il telefono dichiara, con il nome che dà loro.
  Future<Map<String, String>> _supportedLocales() async {
    try {
      final locales = await _speech.locales();
      return <String, String>{
        for (final locale in locales) locale.localeId: locale.name,
      };
    } on Object {
      // Senza l'elenco decide il motore.
      return const <String, String>{};
    }
  }

  @override
  Future<bool> supportsOnDeviceRecognition(String? localeId) async {
    try {
      return (await _platform.speechSupport(localeId: localeId)).onDevice;
    } on Object {
      // Non lo si sa: vale la riga onesta sulla privacy.
      return false;
    }
  }

  @override
  Future<bool> listen({String? localeId, bool onDevice = false}) async {
    _finalWatchdog?.cancel();
    _finalWatchdog = null;
    // Finché il telefono non ascolta, un «fatto» è del giro precedente.
    _finalSeen = true;
    try {
      await _speech.listen(
        onResult: (result) {
          final isFinal = result.finalResult;
          if (isFinal) _finalSeen = true;
          _results.add(
            DictationResult(result.recognizedWords, isFinal: isFinal),
          );
        },
        listenOptions: SpeechListenOptions(
          onDevice: onDevice,
          localeId: localeId,
          partialResults: true,
          cancelOnError: true,
          listenMode: ListenMode.dictation,
          autoPunctuation: true,
          pauseFor: dictationPauseFor,
          listenFor: dictationListenFor,
          contextualPhrases: dictationContextualPhrases,
        ),
      );
      _finalSeen = false;
      return true;
    } on ListenFailedException catch (error) {
      // Se il telefono ha comunque iniziato ad ascoltare (su iOS il plugin
      // risponde con errore e va avanti), il microfono si lascia subito.
      unawaited(_speech.cancel().catchError((Object _) {}));
      _failures.add(
        DictationFailure(
          DictationFailureKind.listenFailed,
          code: error.message ?? 'error_listen_failed',
        ),
      );
      return false;
    } on Object {
      unawaited(_speech.cancel().catchError((Object _) {}));
      _failures.add(
        const DictationFailure(DictationFailureKind.unknown, code: 'listen'),
      );
      return false;
    }
  }

  @override
  Future<void> stop() async {
    if (!_speech.isListening) return;
    unawaited(_speech.stop().catchError((Object _) {}));
    // Il telefono può chiudere senza un finale (per esempio dopo un silenzio):
    // l'ascolto si chiude comunque.
    _finalWatchdog?.cancel();
    _finalWatchdog = Timer(dictationFinalGrace, () {
      if (_finalSeen) return;
      _finalSeen = true;
      _results.add(DictationResult(_speech.lastRecognizedWords, isFinal: true));
    });
  }

  @override
  Future<void> cancel() async {
    _finalWatchdog?.cancel();
    _finalWatchdog = null;
    _finalSeen = true;
    // Chi riprende subito a parlare parte quando questo giro è chiuso.
    await _speech
        .cancel()
        .timeout(const Duration(seconds: 1), onTimeout: () {})
        .catchError((Object _) {});
  }

  void _onEngineError(SpeechRecognitionError error) {
    final failure = dictationFailureForEngineCode(error.errorMsg);
    if (failure == null) return;
    _closeRound();
    _failures.add(failure);
  }

  void _onEngineStatus(String status) {
    if (status != SpeechToText.doneStatus || _finalSeen) return;
    // L'ascolto è finito senza un risultato finale: vale l'ultimo testo.
    _closeRound();
    _results.add(DictationResult(_speech.lastRecognizedWords, isFinal: true));
  }

  void _closeRound() {
    _finalWatchdog?.cancel();
    _finalWatchdog = null;
    _finalSeen = true;
  }

  /// Chiude gli stream: il testo smette di circolare.
  void dispose() {
    _closeRound();
    unawaited(_results.close());
    unawaited(_failures.close());
  }
}
