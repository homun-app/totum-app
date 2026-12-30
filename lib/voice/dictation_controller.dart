// La dettatura come stato dell'app: dove va il testo, in che fase è e che
// cosa non ha funzionato. Vive in un provider, non nella pagina, così
// sopravvive ai cambi di postura (UX-12): la pagina si rifà, l'ascolto no.
//
// Il testo dettato non si conserva qui: è la bozza dello store, quella di una
// risposta o dell'istruzione di un avvio, e si scrive man mano che cresce.
// Qui restano la fase, il livello sonoro e ciò che non ha funzionato.
//
// Nulla parte da sé alla fine della dettatura: il testo va confermato con
// «Invia», che passa dalla stessa strada di conferma e biometria di sempre.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/l10n.dart';
import '../models/models.dart';
import '../logic/work_filter.dart';
import '../state/app_settings.dart';
import '../state/totum_store.dart';
import 'dictation.dart';
import 'voice_command.dart';
import 'voice_platform.dart';

enum DictationPhase {
  /// Non si detta nulla.
  idle,

  /// Il motore si prepara e chiede i permessi che mancano.
  preparing,

  /// Il telefono ascolta e il testo cresce.
  listening,

  /// Il telefono non ascolta più: si corregge, si detta di nuovo o si invia.
  edit,

  /// Il telefono non può dettare: dice perché.
  blocked,
}

/// Dove va il testo dettato.
sealed class DictationTarget {
  const DictationTarget();
}

/// La risposta alla richiesta di input di una sessione.
final class ReplyTarget extends DictationTarget {
  const ReplyTarget(this.sessionId, {this.question, this.requestId});

  final String sessionId;

  /// Fra le domande della richiesta [requestId], quella a cui il testo
  /// risponde. Assente se il testo è una risposta libera o un'istruzione.
  final int? question;
  final String? requestId;

  /// Dove sta la bozza ([Session.answerKey]).
  String get draftKey => question == null ? sessionId : '$requestId#$question';

  @override
  bool operator ==(Object other) =>
      other is ReplyTarget &&
      other.sessionId == sessionId &&
      other.question == question &&
      other.requestId == requestId;

  @override
  int get hashCode => Object.hash(sessionId, question, requestId);
}

/// L'istruzione di un lavoro nuovo: a chi va, e dove, si sceglie a parte e
/// può cambiare anche mentre si detta.
final class StartTarget extends DictationTarget {
  const StartTarget();

  @override
  bool operator ==(Object other) => other is StartTarget;

  @override
  int get hashCode => (StartTarget).hashCode;
}

@immutable
class DictationState {
  const DictationState({
    this.phase = DictationPhase.idle,
    this.target,
    this.stopping = false,
    this.onDevice = true,
    this.localeId,
    this.failure,
    this.blockedBy,
    this.settingsFailed = false,
  });

  final DictationPhase phase;

  /// La destinazione del testo dettato.
  final DictationTarget? target;

  /// L'ascolto si sta chiudendo e si attende il testo finale.
  final bool stopping;

  /// Falso quando l'audio può lasciare il telefono: il foglio lo dice.
  final bool onDevice;

  /// La lingua con cui il telefono ascolta.
  final String? localeId;

  /// Perché l'ascolto si è interrotto senza un testo finale.
  final DictationFailure? failure;

  /// Perché il telefono non può dettare, quando non può.
  final DictationUnavailableReason? blockedBy;

  /// Le impostazioni del telefono non si sono aperte all'ultimo tentativo.
  final bool settingsFailed;

  bool get isListening => phase == DictationPhase.listening;

  /// Le impostazioni del telefono possono cambiare qualcosa.
  bool get settingsCanHelp =>
      blockedBy == DictationUnavailableReason.permissionDenied ||
      (failure != null &&
          switch (failure!.kind) {
            DictationFailureKind.permissionDenied ||
            DictationFailureKind.speechDisabled =>
              true,
            _ => false,
          });

  DictationState copyWith({
    DictationPhase? phase,
    DictationTarget? target,
    bool? stopping,
    bool? onDevice,
    String? localeId,
    DictationFailure? failure,
    bool clearFailure = false,
    DictationUnavailableReason? blockedBy,
    bool clearBlockedBy = false,
    bool? settingsFailed,
  }) {
    return DictationState(
      phase: phase ?? this.phase,
      target: target ?? this.target,
      stopping: stopping ?? this.stopping,
      onDevice: onDevice ?? this.onDevice,
      localeId: localeId ?? this.localeId,
      failure: clearFailure ? null : (failure ?? this.failure),
      blockedBy: clearBlockedBy ? null : (blockedBy ?? this.blockedBy),
      settingsFailed: settingsFailed ?? this.settingsFailed,
    );
  }
}

final class DictationNotifier extends Notifier<DictationState> {
  late DictationEngine _engine;
  final List<StreamSubscription<Object?>> _subscriptions =
      <StreamSubscription<Object?>>[];

  /// Ogni giro e ogni preparazione portano il numero di sessione in corso:
  /// ciò che arriva dopo la fine di una sessione non vale più.
  int _session = 0;

  /// Le chiamate al motore una dopo l'altra: un ascolto che parte tardi non
  /// si sovrappone a quello successivo.
  Future<void> _tail = Future<void>.value();

  /// Vero dal momento in cui il telefono ascolta al risultato finale.
  bool _roundOpen = false;

  /// Vero da quando il telefono ha detto di ascoltare: ciò che arriva prima è
  /// la coda del giro precedente, e quel testo è già stato corretto.
  bool _hearing = false;

  /// La bozza com'era prima del giro in corso: se il giro non finisce, è
  /// quella che resta.
  String _roundBase = '';

  /// Ciò che il telefono ha riconosciuto in questo giro.
  String _recognized = '';

  /// Cosa ha detto il motore l'ultima volta che si è preparato.
  DictationAvailability? _availability;

  /// Le lingue per cui il telefono ha rifiutato il riconoscimento sul posto.
  final Set<String> _onDeviceRefused = <String>{};


  /// Si ascolta da sé, aprendo la pagina: se non si può, si tace.
  bool _quiet = false;

  /// Un comando è breve: detto tutto, non si aspetta il silenzio lungo di chi
  /// detta.
  Timer? _said;

  @override
  DictationState build() {
    _engine = ref.watch(dictationEngineProvider);
    _subscriptions.addAll(<StreamSubscription<Object?>>[
      _engine.results.listen(_onResult),
      _engine.failures.listen(_onFailure),
    ]);
    // Si detta nella pagina aperta: se cambia, l'ascolto finisce lì.
    ref.listen(totumProvider.select((st) => st.sheet), (_, _) => end());
    ref.onDispose(() {
      _said?.cancel();
      _session += 1;
      _roundOpen = false;
      for (final subscription in _subscriptions) {
        unawaited(subscription.cancel());
      }
      _subscriptions.clear();
      unawaited(_engine.cancel());
    });
    return const DictationState();
  }

  Future<T> _ordered<T>(Future<T> Function() action) {
    final run = _tail.then((_) => action());
    _tail = run.then<void>((_) {}, onError: (Object _) {});
    return run;
  }

  // --- Lettura e scrittura della bozza ------------------------------------------

  TotumState get _store => ref.read(totumProvider);

  String _draftOf(DictationTarget? target) => dictationDraftOf(_store, target);

  /// Scrive la bozza della destinazione: è il testo dettato, e vive nello
  /// store soltanto in memoria (TB-15).
  void _writeDraft(String text) {
    final target = state.target;
    if (target == null) return;
    final notifier = ref.read(totumProvider.notifier);
    switch (target) {
      case ReplyTarget(:final draftKey):
        notifier.updateDraft(draftKey, text);
      case StartTarget():
        notifier.setStartDraft(_store.startDraft.copyWith(prompt: text));
    }
  }

  // --- Vita di una sessione di dettatura ---------------------------------------

  /// Il microfono dell'elenco: apre «Affida» già in ascolto. Una frase che
  /// chiede di vedere dei lavori filtra l'elenco; ogni altra è il testo del
  /// lavoro nuovo, che parte solo con il suo tasto.
  void handOff() {
    ref.read(totumProvider.notifier).setSheet(const NewTaskSheet());
    // Ciò che si era scritto, o l'esito di un avvio, si guarda prima.
    if (_draftOf(const StartTarget()).trim().isNotEmpty ||
        _store.startBusy ||
        _store.startNotice != null) {
      return;
    }
    unawaited(dictate(const StartTarget(), quiet: true));
  }

  /// Che cosa si è chiesto di vedere, se il campo era vuoto.
  WorkFilter? _command() =>
      state.target is! StartTarget || _roundBase.trim().isNotEmpty
      ? null
      : spokenFilter(
          _recognized,
          localeId: state.localeId,
          sessions: _store.sessions,
        );

  void _obey(WorkFilter filter) {
    _writeDraft('');
    _roundOpen = false;
    end();
    ref.read(totumProvider.notifier).closeSheet();
    ref.read(askedProvider.notifier).ask(filter);
  }

  /// Detta nel campo della pagina aperta: il testo cresce nella bozza di
  /// [target], dopo quello che c'è già.
  Future<void> dictate(DictationTarget target, {bool quiet = false}) async {
    end();
    _quiet = quiet;
    state = DictationState(phase: DictationPhase.preparing, target: target);
    await _prepareAndListen();
  }

  /// Le lingue che il telefono sa ascoltare. La prima volta può chiedere il
  /// microfono: si legge quando la persona vuole scegliere.
  Future<DictationAvailability> languages() => _ordered(_engine.initialize);

  /// La pagina non c'è più: l'ascolto finisce e resta ciò che si era
  /// visto fin lì.
  void end() {
    _said?.cancel();
    _session += 1;
    if (_roundOpen) {
      _roundOpen = false;
      unawaited(_ordered(_engine.cancel));
    }
    _availability = null;
    _roundBase = '';
    _recognized = '';
    if (state.phase != DictationPhase.idle) state = const DictationState();
  }

  Future<void> _prepareAndListen() async {
    final session = _session;
    state = state.copyWith(
      phase: DictationPhase.preparing,
      stopping: false,
      clearFailure: true,
      clearBlockedBy: true,
    );
    final availability = _availability ?? await _engine.initialize();
    if (session != _session) return;
    _availability = availability;
    if (!availability.available) {
      if (_quiet) return end();
      state = state.copyWith(
        phase: DictationPhase.blocked,
        blockedBy: availability.reason,
      );
      return;
    }
    await _startRound();
  }

  /// Un giro di ascolto per la destinazione corrente.
  Future<void> _startRound() async {
    final target = state.target;
    final availability = _availability;
    if (target == null || availability == null || !availability.available) {
      return;
    }
    final session = _session;
    _roundBase = _draftOf(target);
    _recognized = '';
    _roundOpen = true;
    _hearing = false;
    state = state.copyWith(
      phase: DictationPhase.listening,
      stopping: false,
      clearFailure: true,
    );
    // Il telefono ascolta nella lingua scelta, o in quella dell'app: la sua regione se il motore
    // la ha, altrimenti la stessa lingua di un'altra regione, altrimenti la
    // prima che il motore offre.
    final language = ref.read(resolvedAppLanguageProvider);
    final localeId = chooseDictationLocale(
          preferredLanguageTags: <String>[
            ?ref.read(appSettingsProvider).dictationLanguage,
            ?language.dictationTag,
          ],
          supportedLocales: availability.supportedLocales,
        ) ??
        availability.defaultLocale;
    final onDevice = !_onDeviceRefused.contains(localeId ?? '') &&
        await _engine.supportsOnDeviceRecognition(localeId);
    if (session != _session || !_roundOpen) return;
    state = state.copyWith(onDevice: onDevice, localeId: localeId);
    if (!onDevice && !_serviceChosen) return _askForService();
    final started = await _ordered(
      () => _engine.listen(localeId: localeId, onDevice: onDevice),
    );
    if (session != _session) {
      unawaited(_ordered(_engine.cancel));
      return;
    }
    _hearing = started;
    // Il motore che non parte lo dice su `failures`; se l'avesse detto prima
    // di restituire il controllo, il giro è già chiuso.
    if (!started && _roundOpen) {
      _closeRound(
        failure: const DictationFailure(
          DictationFailureKind.listenFailed,
          code: 'listen',
        ),
      );
    }
  }

  void _closeRound({DictationFailure? failure, bool? onDevice}) {
    _said?.cancel();
    _roundOpen = false;
    if (_quiet && failure != null) return end();
    state = state.copyWith(
      phase: DictationPhase.edit,
      stopping: false,
      onDevice: onDevice,
      failure: failure,
      clearFailure: failure == null,
    );
  }

  // --- Eventi del motore ---------------------------------------------------------

  void _onResult(DictationResult result) {
    if (!_roundOpen || !_hearing) return;
    final more = _recognized != result.text;
    _recognized = result.text;
    _writeDraft(joinDictationText(_roundBase, _recognized));
    final command = _command();
    if (result.isFinal && command != null) return _obey(command);
    if (more) {
      _said?.cancel();
      if (command != null) _said = Timer(commandPause, stopListening);
    }
    if (result.isFinal) {
      // Un giro senza parole non è un errore del telefono: lo si dice e si
      // può riprovare.
      _closeRound(
        failure: _recognized.trim().isEmpty
            ? const DictationFailure(DictationFailureKind.noSpeech)
            : null,
      );
    }
  }

  void _onFailure(DictationFailure failure) {
    if (!_roundOpen) return;
    if (failure.kind == DictationFailureKind.permissionDenied) {
      _roundOpen = false;
      unawaited(_ordered(_engine.cancel));
      if (_quiet) return end();
      state = state.copyWith(
        phase: DictationPhase.blocked,
        blockedBy: DictationUnavailableReason.permissionDenied,
        stopping: false,
        clearFailure: true,
      );
      return;
    }
    // Il telefono ha rifiutato il riconoscimento sul posto che pur diceva di
    // poter fare: resta il servizio standard, se la persona lo ha scelto.
    final refusedOnDevice = failure.code?.contains('on device') ?? false;
    if (refusedOnDevice) {
      _onDeviceRefused.add(state.localeId ?? '');
      if (!_serviceChosen) {
        unawaited(_ordered(_engine.cancel));
        return _askForService();
      }
    }
    _closeRound(failure: failure, onDevice: refusedOnDevice ? false : null);
  }

  bool get _serviceChosen => ref.read(appSettingsProvider).dictationService;

  void _askForService() {
    _roundOpen = false;
    if (_quiet) return end();
    state = state.copyWith(
      phase: DictationPhase.blocked,
      blockedBy: DictationUnavailableReason.serviceNotChosen,
      stopping: false,
      clearFailure: true,
    );
  }

  // --- Azioni della pagina ----------------------------------------------------------

  /// La persona dice sì al servizio vocale di Apple o Google, e detta.
  Future<void> useService() async {
    final target = state.target;
    await ref
        .read(appSettingsProvider.notifier)
        .change((now) => now.copyWith(dictationService: true));
    if (target != null && _serviceChosen) await dictate(target);
  }

  /// Chiude l'ascolto: il telefono manda il testo finale.
  Future<void> stopListening() async {
    if (state.phase == DictationPhase.preparing) return finishRound();
    if (!_roundOpen || state.stopping) return;
    state = state.copyWith(stopping: true);
    await _ordered(_engine.stop);
  }

  /// L'ascolto finisce qui e il testo resta com'è, senza aspettare un finale:
  /// è chi si mette a scrivere, e l'app che va in background (il microfono si
  /// lascia, la dettatura non continua di nascosto).
  void finishRound() {
    if (!_roundOpen && state.phase != DictationPhase.preparing) return;
    _said?.cancel();
    _session += 1;
    _roundOpen = false;
    unawaited(_ordered(_engine.cancel));
    if (state.phase == DictationPhase.listening ||
        state.phase == DictationPhase.preparing) {
      state = state.copyWith(
        phase: DictationPhase.edit,
        stopping: false,
      );
    }
  }

  /// Si tocca o si scrive il testo: chi corregge ha smesso di dettare, e ha
  /// già rimediato a un ascolto andato a vuoto.
  void typed() {
    finishRound();
    if (state.failure?.kind == DictationFailureKind.noSpeech) {
      state = state.copyWith(clearFailure: true);
    }
  }

  /// «Apri impostazioni»: apre la pagina dell'app nelle impostazioni del
  /// telefono. Se non si aprono lo si dice, invece di restare in silenzio.
  Future<void> openSettings() async {
    var opened = false;
    try {
      opened = await ref.read(voicePlatformProvider).openAppSettings();
    } on Object {
      opened = false;
    }
    if (!opened) state = state.copyWith(settingsFailed: true);
  }
}

/// Quanto si aspetta, dopo un comando, che la frase continui.
const Duration commandPause = Duration(milliseconds: 1200);

/// Una richiesta a voce di vedere dei lavori. Ogni volta è nuova, anche uguale
/// a quella di prima.
final class Asked {
  Asked(this.filter);

  final WorkFilter filter;
}

class AskedNotifier extends Notifier<Asked?> {
  @override
  Asked? build() => null;

  void ask(WorkFilter filter) => state = Asked(filter);
}

final askedProvider = NotifierProvider<AskedNotifier, Asked?>(
  AskedNotifier.new,
);

/// Il testo dettato finora per [target]: è la bozza dello store, quella della
/// risposta o dell'istruzione di un avvio.
String dictationDraftOf(TotumState store, DictationTarget? target) {
  if (target == null) return '';
  return switch (target) {
    ReplyTarget(:final draftKey) => store.drafts[draftKey] ?? '',
    StartTarget() => store.startDraft.prompt,
  };
}

final dictationProvider = NotifierProvider<DictationNotifier, DictationState>(
  DictationNotifier.new,
);
