import 'dart:async';
import 'dart:convert' show jsonEncode;
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/l10n.dart';
import '../logic/later.dart';
import '../logic/outbox.dart';
import '../logic/conversation.dart';
import '../logic/selection.dart';
import '../logic/agent_looks_sync.dart';
import '../logic/answers.dart';
import '../logic/session_mapping.dart';
import '../logic/start_session.dart';
import '../logic/work_filter.dart';
import '../logic/user_messages.dart';
import '../logic/waiting.dart';
import '../models/models.dart';
import '../notifications/app_lifecycle.dart';
import '../protocol/protocol_models.dart';
import '../storage/later_store.dart';
import '../storage/outbox_store.dart';
import '../storage/replies_seen_store.dart';
import '../identity/device_unlock.dart';
import '../transport/away_road.dart';
import '../transport/bound_channel_transport.dart';
import '../transport/channel_transport.dart';
import '../transport/fixture_transport.dart';
import '../transport/hub_self_revoke.dart';
import '../transport/totum_transport.dart';
import 'app_settings.dart';
import 'away.dart';
import 'channel_binding.dart';
import 'send_confirmation.dart';
import 'network_changes.dart';
import 'new_devices.dart';
import 'phone_alerts.dart';
import 'quiet_line.dart';

enum ConnectionLifecycleState {
  connecting,
  syncingSnapshot,
  streaming,
  resyncing,
  reconnecting,
  disconnected,
  revoked,
  pinMismatch,
  unsupportedProtocol,
}

/// Ritardo prima della ripresa dopo il fallimento numero [attempt] (1-based):
/// 1, 2, 4, 8, 16 secondi e poi il tetto di 30.
Duration reconnectBackoff(int attempt) => Duration(
      seconds: attempt >= 6 ? 30 : 1 << (attempt - 1),
    );

/// Vita di un comando sul canale (ADR-040): una decisione rimasta in coda
/// oltre questo tempo non arriva a destinazione stantia.
const Duration commandTimeToLive = Duration(seconds: 60);

/// Un suggerimento vale poco dopo averlo confermato, e per altrettanto si
/// chiede com'è andata (AD-083): poi si dice che non si sa.
const Duration suggestionTimeToLive = Duration(seconds: 30);

@immutable
class RecentSelection {
  const RecentSelection({
    required this.agent,
    required this.device,
    required this.project,
  });

  final AgentId agent;
  final String device;
  final String project;
}

@immutable
class TotumState {
  const TotumState({
    required this.sessions,
    this.filter = const WorkFilter(),
    this.filtersOpen = false,
    this.searchOpen = false,
    this.sheet,
    this.selectedId,
    this.toast,
    this.haptic = 0,
    this.recent = const RecentSelection(
      agent: AgentId.claude,
      device: 'local-test',
      project: 'proj.alpha',
    ),
    this.connectionState = ConnectionLifecycleState.connecting,
    this.cursor,
    this.lastResyncReason,
    this.unsupportedReason,
    this.hubFingerprintCorrelation,
    this.hubName,
    this.hubMissing = false,
    this.vpnKnown = false,
    this.away = AwayState.off,
    this.rest = HubRest.awake,
    this.restSinceMs = 0,
    this.dataNotSaved,
    this.identityLost = false,
    this.grants = ControllerGrantConfig.localTest,
    this.deduplicatedCount = 0,
    this.streamLiveAtMs,
    this.drafts = const <String, String>{},
    this.choices = const <String, Set<int>>{},
    this.sent = const <String, SentText>{},
    this.conversation,
    this.controllerId,
    this.projects = const ProjectCatalog(),
    this.startDraft = const StartDraft(),
    this.startNotice,
    this.startBusy = false,
    this.channelContacts = 0,
    this.showResting = false,
    this.later = const <String, Later>{},
    this.outbox = const <QueuedText>[],
  });

  final List<Session> sessions;
  /// Quali lavori mostra l'elenco e in che ordine.
  final WorkFilter filter;
  final bool filtersOpen;

  /// Vero mentre si cerca fra i lavori.
  final bool searchOpen;
  final SheetState? sheet;

  /// La sessione su cui agisce la barra dei comandi. La sceglie la persona, o
  /// si sposta da sé su chi aspetta (`logic/selection.dart`).
  final String? selectedId;
  final ToastMessage? toast;
  final int haptic;
  final RecentSelection recent;

  final ConnectionLifecycleState connectionState;
  final String? cursor;
  final ResyncReason? lastResyncReason;
  final String? unsupportedReason;

  /// Prefisso dell'impronta dell'hub solo a scopo di correlazione visiva (D11),
  /// mai chiave privata né registrata nei log.
  final String? hubFingerprintCorrelation;

  /// Nome dell'hub associato, disponibile dopo il collegamento al canale.
  final String? hubName;

  /// Vero quando non esiste alcun hub collegabile: stato vuoto, non fixture.
  final bool hubMissing;

  /// Vero se il computer si raggiunge anche da una VPN (AD-101).
  final bool vpnKnown;

  /// La strada fuori casa (AD-106).
  final AwayState away;

  /// Se il computer sta per dormire, per quanto ha detto l'ultima volta
  /// (AD-132), e da quando. Resta anche a collegamento caduto: è il motivo.
  final HubRest rest;
  final int restSinceMs;

  /// Perché il computer non ha copiato i dati prima di un aggiornamento
  /// (AD-139); `null` se non manca nulla.
  final DataNotSaved? dataNotSaved;

  /// Quando il computer è andato in stop, se è l'ultima cosa che ha detto.
  int? get asleepSinceMs => rest == HubRest.sleeping ? restSinceMs : null;

  /// Vero quando la custodia contiene computer associati ma la chiave del
  /// telefono è andata perduta: l'associazione precedente va rimossa prima
  /// di associare di nuovo.
  final bool identityLost;

  final ControllerGrantConfig grants;
  final int deduplicatedCount;

  /// La conversazione del lavoro aperto, se il computer la sa leggere.
  final Conversation? conversation;

  /// Bozze locali per sessione, solo in memoria e mai persistite: sopravvivono
  /// a chiusura di sheet e cambi di modalità finché non vengono inviate.
  final Map<String, String> drafts;

  /// Le opzioni scelte e non ancora inviate, con le stesse chiavi delle bozze
  /// ([Session.answerKey]); anche queste solo in memoria.
  final Map<String, Set<int>> choices;

  /// L'ultimo testo mandato da qui a ogni sessione: solo in memoria, come le
  /// bozze.
  final Map<String, SentText> sent;

  /// Identificativo di questo telefono nel registro dell'hub, fissato dal
  /// pairing (è il `controllerId` del messaggio `verify`). Lo mostra la
  /// sezione «Dettagli tecnici» delle impostazioni.
  final String? controllerId;

  /// Progetti in cui il controller può avviare una sessione (AD-059): solo in
  /// memoria (TB-15), richiesti all'apertura del foglio e rinnovati dopo ogni
  /// snapshot nuovo, in particolare quando i grant cambiano.
  final ProjectCatalog projects;

  /// Bozza del foglio «Nuova attività»: agente, progetto e istruzione, solo in
  /// memoria (TB-15).
  final StartDraft startDraft;

  /// Ultima ricevuta di un avvio, o il motivo per cui non è partito.
  final StartNotice? startNotice;

  /// Vero mentre un avvio è in corso e il client ne segue l'esito: fino
  /// all'esito non parte un secondo avvio (AD-059, uno per controller).
  final bool startBusy;

  /// Quando lo stream è stato vivo l'ultima volta, in millisecondi
  /// dall'epoca e solo in memoria (TB-15): dice quanto sono vecchi i dati a
  /// schermo durante una riconnessione.
  final int? streamLiveAtMs;

  /// Quante volte in questa esecuzione il computer ha accettato il canale di
  /// questo telefono (prima consegna `welcome`/`ackOk` completata). Cambia a
  /// ogni contatto: è il segnale che il primo contatto dopo il pairing è
  /// avvenuto.
  final int channelContacts;

  /// I lavori messi da parte, per sessione: anche quelli tornati in lista con
  /// il promemoria, finché aspettano.
  final Map<String, Later> later;

  /// I messaggi che attendono il computer (AD-107), dal più vecchio: non
  /// quelli in viaggio in questo momento.
  final List<QueuedText> outbox;

  /// Vero quando la persona ha aperto le sessioni ferme.
  final bool showResting;

  /// Le sessioni ferme tenute a parte. Vuoto con un filtro attivo, che mostra
  /// ciò che chiede, e quando non c'è altro da mostrare.
  List<Session> get resting {
    if (filter.active) return const <Session>[];
    final resting = filter.apply(sessions).where(isResting).toList();
    return resting.length == sessions.length ? const <Session>[] : resting;
  }

  /// Le sessioni in elenco: con un filtro le sue, altrimenti quelle che
  /// chiedono, lavorano o hanno finito da poco, seguite dalle ferme quando
  /// sono aperte.
  List<Session> get visible {
    final filtered = filter.apply(sessions);
    final resting = this.resting;
    if (resting.isEmpty) return filtered;
    final main = filtered.where((s) => !isResting(s)).toList();
    if (showResting) return <Session>[...main, ...resting];
    return main;
  }

  /// La sessione su cui agisce la barra: quella del dettaglio aperto, o la
  /// selezionata dell'elenco. `null` se non c'è nulla su cui agire.
  Session? get focused {
    final id = switch (sheet) {
      DetailSheet(:final id) ||
      RemindSheet(:final id) ||
      InfoSheet(:final id) ||
      ModeSheet(:final id) => id,
      _ => selectedId,
    };
    final open = sheet != null;
    return (open ? sessions : visible).where((s) => s.id == id).firstOrNull;
  }

  TotumState copyWith({
    List<Session>? sessions,
    WorkFilter? filter,
    bool? filtersOpen,
    bool? searchOpen,
    SheetState? sheet,
    bool clearSheet = false,
    String? selectedId,
    bool clearSelectedId = false,
    ToastMessage? toast,
    bool clearToast = false,
    int? haptic,
    RecentSelection? recent,
    ConnectionLifecycleState? connectionState,
    String? cursor,
    bool clearCursor = false,
    ResyncReason? lastResyncReason,
    bool clearLastResyncReason = false,
    String? unsupportedReason,
    bool clearUnsupportedReason = false,
    String? hubFingerprintCorrelation,
    String? hubName,
    bool clearHubName = false,
    bool? hubMissing,
    bool? vpnKnown,
    AwayState? away,
    HubRest? rest,
    int? restSinceMs,
    DataNotSaved? dataNotSaved,
    bool clearDataNotSaved = false,
    ControllerGrantConfig? grants,
    int? deduplicatedCount,
    Map<String, String>? drafts,
    Map<String, Set<int>>? choices,
    Map<String, SentText>? sent,
    Conversation? conversation,
    bool clearConversation = false,
    String? controllerId,
    ProjectCatalog? projects,
    StartDraft? startDraft,
    StartNotice? startNotice,
    bool clearStartNotice = false,
    bool? startBusy,
    bool? identityLost,
    int? streamLiveAtMs,
    bool clearStreamLiveAtMs = false,
    int? channelContacts,
    bool? showResting,
    Map<String, Later>? later,
    List<QueuedText>? outbox,
  }) {
    return TotumState(
      sessions: sessions ?? this.sessions,
      filter: filter ?? this.filter,
      filtersOpen: filtersOpen ?? this.filtersOpen,
      searchOpen: searchOpen ?? this.searchOpen,
      sheet: clearSheet ? null : (sheet ?? this.sheet),
      selectedId: clearSelectedId ? null : (selectedId ?? this.selectedId),
      toast: clearToast ? null : (toast ?? this.toast),
      haptic: haptic ?? this.haptic,
      recent: recent ?? this.recent,
      connectionState: connectionState ?? this.connectionState,
      cursor: clearCursor ? null : (cursor ?? this.cursor),
      lastResyncReason: clearLastResyncReason
          ? null
          : (lastResyncReason ?? this.lastResyncReason),
      unsupportedReason: clearUnsupportedReason
          ? null
          : (unsupportedReason ?? this.unsupportedReason),
      hubFingerprintCorrelation:
          hubFingerprintCorrelation ?? this.hubFingerprintCorrelation,
      hubName: clearHubName ? null : (hubName ?? this.hubName),
      hubMissing: hubMissing ?? this.hubMissing,
      vpnKnown: vpnKnown ?? this.vpnKnown,
      away: away ?? this.away,
      rest: rest ?? this.rest,
      restSinceMs: restSinceMs ?? this.restSinceMs,
      dataNotSaved:
          clearDataNotSaved ? null : (dataNotSaved ?? this.dataNotSaved),
      identityLost: identityLost ?? this.identityLost,
      grants: grants ?? this.grants,
      deduplicatedCount: deduplicatedCount ?? this.deduplicatedCount,
      drafts: drafts ?? this.drafts,
      choices: choices ?? this.choices,
      sent: sent ?? this.sent,
      conversation:
          clearConversation ? null : (conversation ?? this.conversation),
      controllerId: controllerId ?? this.controllerId,
      projects: projects ?? this.projects,
      startDraft: startDraft ?? this.startDraft,
      startNotice: clearStartNotice ? null : (startNotice ?? this.startNotice),
      startBusy: startBusy ?? this.startBusy,
      streamLiveAtMs: clearStreamLiveAtMs
          ? null
          : (streamLiveAtMs ?? this.streamLiveAtMs),
      channelContacts: channelContacts ?? this.channelContacts,
      showResting: showResting ?? this.showResting,
      later: later ?? this.later,
      outbox: outbox ?? this.outbox,
    );
  }
}

/// Provider del trasporto verso l'hub.
///
/// In produzione risolve al primo collegamento l'hub associato da QR e
/// l'identità della custodia C1; nei test può essere sovrascritto con un
/// trasporto di test o con [FixtureTransport].
final totumTransportProvider = Provider<TotumTransport>((ref) {
  final transport = BoundChannelTransport(() async {
    final binding = await ref.read(hubBindingProvider.future);
    if (binding == null) return null;
    return ChannelTransport(
      record: binding.record,
      identity: binding.identity,
      away: ref.read(appSettingsProvider).away
          ? ref.read(awayRoadProvider)
          : null,
    );
  });
  ref.onDispose(() {
    unawaited(transport.close());
  });
  return transport;
});

/// Quanto aspettare il primo contatto col computer appena associato
/// (`TotumNotifier.contactPairedComputer`): l'apertura del canale ha il suo
/// timeout di 5 secondi per indirizzo e lo store riprova con il suo backoff;
/// oltre questo tempo la schermata di pairing lo dice e offre «Riprova»,
/// mentre lo store continua per conto suo. Nei test si sovrascrive.
final firstContactBudgetProvider =
    Provider<Duration>((ref) => const Duration(seconds: 30));

/// Provider dei grant conosciuti dal controller (per `local-test` sono fissi su `hub`).
final controllerGrantsProvider = Provider<ControllerGrantConfig>((ref) {
  final transport = ref.watch(totumTransportProvider);
  if (transport is FixtureTransport) {
    return transport.grants;
  }
  return ControllerGrantConfig.localTest;
});

/// Gate biometrico Q21 (ADR-040); nei test si sovrascrive con un fake.
final deviceUnlockProvider = Provider<DeviceUnlock>((ref) => DeviceUnlock());

/// Orologio della scadenza dei comandi (C3-P09); nei test si sovrascrive.
typedef _Sent = ({
  String commandId,
  String requestId,
  int revision,
  String? answer,
});

final commandClockProvider =
    Provider<int Function()>((ref) => () => DateTime.now().millisecondsSinceEpoch);

/// Intervallo fra due consultazioni dell'esito di un avvio di sessione (C4).
///
/// L'hub risponde `dispatched` e non attende l'esito: arriva più tardi e non
/// entra nello stream, dunque il client lo chiede con `commandLookup` finché
/// la ricevuta non è finale o il comando non scade. Nei test si sovrascrive.
final startLookupIntervalProvider =
    Provider<Duration>((ref) => const Duration(seconds: 2));

/// Attesa massima della risposta intera di una sessione (AD-076): poi resta
/// quella accorciata, e si dice.
const Duration fullReplyTimeout = Duration(seconds: 10);

/// Quanto si attende un pezzo di conversazione: il computer ne dà dieci
/// all'agente.
const Duration conversationTimeout = Duration(seconds: 15);

/// Dopo quanto si rileggono gli ultimi messaggi, quando l'agente ha detto
/// qualcosa.
const Duration conversationSettle = Duration(seconds: 2);

/// Quanti pezzi vuoti di fila si saltano da sé.
const int maxConversationHops = 8;

/// Attesa massima della risposta a `listProjects` (C4): senza risposta
/// l'elenco risulta non disponibile e si può riprovare, invece di restare in
/// carico all'infinito. Nei test si sovrascrive.
final projectsRequestTimeoutProvider =
    Provider<Duration>((ref) => const Duration(seconds: 10));

/// Ogni quanto il telefono rilegge il registro dell'hub finché il computer
/// non gli ha ancora dato accesso (`ChannelGrantsReader`), a stream aperto.
///
/// Sul daemon i grant viaggiano solo nel `welcome` e lo stream viene chiuso
/// con `grantsChanged` solo quando cambiano le destinazioni: se il
/// proprietario concede soltanto l'avvio di sessioni, o alza la classe
/// massima, al telefono non arriva nulla. La rilettura è una seconda
/// connessione che si ferma alla prima consegna, senza toccare lo stream;
/// ogni connessione è una riga nel registro degli eventi del daemon, dunque
/// dura solo finché serve: appena i grant consentono qualcosa, smette.
/// `null` la spegne. Nei test si sovrascrive.
final grantsProbeIntervalProvider =
    Provider<Duration?>((ref) => const Duration(seconds: 10));

/// Dopo quanto silenzio la linea si considera morta e si riapre. Il computer
/// si fa sentire almeno ogni 10 secondi: due battiti persi e un margine. Una
/// linea caduta mentre il telefono dormiva o cambiava rete non lo dice da sé.
/// `null` spegne il controllo, come per l'hub sintetico, che non batte.
final silenceLimitProvider = Provider<Duration?>(
  (ref) => switch (ref.watch(totumTransportProvider)) {
    BoundChannelTransport() || ChannelTransport() => const Duration(seconds: 25),
    _ => null,
  },
);

/// Quanto si attende che un cambio di rete finisca.
const Duration networkSettle = Duration(milliseconds: 300);

/// Per quanto una risposta non ancora aperta resta nell'elenco principale.
const Duration repliedFreshness = Duration(hours: 12);

/// Per quanto resta in elenco una sessione che finisce mentre la si guarda.
const Duration goneFromListAfter = Duration(minutes: 10);

/// Per quanto resta una sessione che il computer dà per ignota all'apertura:
/// il tempo di riconoscerla, se è ancora viva.
const Duration unknownGrace = Duration(seconds: 15);

class TotumNotifier extends Notifier<TotumState> {
  late TotumTransport _transport;
  bool _disposed = false;
  int _loopEpoch = 0;

  /// Quando il computer si è fatto sentire l'ultima volta.
  int _heardAtMs = 0;

  int _reconnectAttempt = 0;
  Timer? _reconnectTimer;

  int _nextMessageCounter = 0;
  int _nextCommandCounter = 0;
  int _nextToastCounter = 0;

  /// Il computer sa far suonare questo telefono con l'app chiusa (AD-155), e
  /// che cosa gli si è detto su questa connessione.
  bool _canAlert = false;
  (AlertWish, bool)? _alertsSaid;

  /// La linea silenziosa (AD-151): se il computer sa tenerla, che cosa gli si è
  /// chiesto e che cosa è in vigore. Vale per una connessione sola.
  bool _canBeQuiet = false;
  bool _quietAsked = false;
  bool _quietOn = false;

  /// Quando la persona ha lasciato l'app.
  int _leftAtMs = 0;
  Timer? _quietSoon;

  /// Chi aspetta che il computer risponda, e fino a quando.
  Completer<void>? _lineAnswer;
  Timer? _lineAnswerDeadline;

  /// Il tentativo di riaprire la linea in corso, e da quando.
  Future<void>? _attempt;
  int _attemptAtMs = 0;

  /// Chi aspetta che la linea si apra, o che si rinunci per ora.
  Completer<void>? _lineSettled;

  String? _pendingOpenCorrelationId;
  bool _accumulatingSnapshot = false;

  /// Insieme degli identificativi di evento già proiettati (D9: deduplica at-least-once).
  final Set<String> _seenEventIds = <String>{};

  final Map<String, SessionView> _sessionViews = <String, SessionView>{};
  final Map<String, Map<String, RequestUpdateMessage>> _requestsBySession =
      <String, Map<String, RequestUpdateMessage>>{};
  final Map<String, List<TimelineItem>> _timelinesBySession =
      <String, List<TimelineItem>>{};
  final Map<String, CommandNotice> _noticesBySession =
      <String, CommandNotice>{};
  final Map<String, String> _commandToSession = <String, String>{};

  /// I testi delle sessioni (AD-073): solo in memoria (TB-15).
  final Map<String, SessionText> _sessionTexts = <String, SessionText>{};

  /// Da quando ogni sessione non ha più un processo vivo, per toglierla
  /// dall'elenco: l'hub la ricorda, la persona non ne ha bisogno.
  final Map<String, int> _goneFromListAt = <String, int>{};

  /// Le risposte già viste su questo telefono: sessione e ora.
  Map<String, int> _repliesSeen = const <String, int>{};

  /// L'ultimo identificatore di ogni esecuzione: quando il computer riparte
  /// ne dà uno nuovo allo stesso lavoro.
  final Map<(OpaqueConversationRef?, OpaqueExecutionRef), String> _idOfWork =
      <(OpaqueConversationRef?, OpaqueExecutionRef), String>{};

  /// Il prossimo momento in cui l'elenco cambia da solo, se c'è.
  int? _listChangesAt;

  /// I lavori messi da parte su questo telefono, per sessione.
  Map<String, Later> _later = const <String, Later>{};
  bool _laterDirty = false;

  /// I promemoria già annunciati nell'app, per quando furono messi.
  final Set<int> _rung = <int>{};

  /// I messaggi che il computer non ha ancora preso (AD-107), nell'ordine in
  /// cui si sono scritti; e i commandId di quelli che si stanno chiedendo.
  List<QueuedText> _outbox = const <QueuedText>[];

  /// I messaggi che il computer tiene in attesa, o che non sono partiti.
  Map<String, SentText> _handed = const <String, SentText>{};

  /// Quelli riletti all'apertura dell'app.
  final Set<String> _reread = <String>{};
  final Set<String> _asking = <String>{};

  /// Scaduti, da dire appena l'elenco c'è.
  final List<QueuedText> _lapsed = <QueuedText>[];

  /// Le sessioni a cui, l'ultima volta che si sapeva, si poteva scrivere.
  final Set<String> _queueable = <String>{};

  /// Ciò che la selezione ricorda, e se la persona sta toccando lo schermo.
  SelectionMemory _selection = const SelectionMemory();

  /// Quando si è aperta l'app, per non annunciare ciò che è di prima.
  int _openedAtMs = 0;

  /// Il numero della domanda aperta di ogni sessione, senza il suo testo.
  final Map<String, int> _askedQuestions = <String, int>{};
  int _questionCounter = 0;

  /// Comandi non ancora risolti, conservati per il reinvio idempotente alla
  /// riconnessione con lo stesso `commandId` e lo stesso payload (C3.3).
  /// Richieste per cui l'hub ha voluto la conferma che un rischio basso non
  /// chiede: da lì in poi servono tutti i passi (AD-077).
  final Set<String> _wantsEveryStep = <String>{};

  /// Quelli di cui il computer non ha ancora detto nulla.
  final Set<String> _unheard = <String>{};

  final Map<String, CommandSubmitMessage> _pendingCommands =
      <String, CommandSubmitMessage>{};

  /// La risposta intera del dettaglio aperto: di quale sessione, per quale
  /// testo accorciato, con quale richiesta. Una sola, e soltanto in memoria.
  ({String sessionId, String? basis, String requestId, FullReply reply})? _full;
  Timer? _fullDeadline;

  /// La lettura della conversazione in corso: una alla volta.
  ({String requestId, bool earlier, int hops})? _reading;
  Timer? _readingDeadline;
  Timer? _readAgain;

  /// Ciò che si sapeva della sessione quando si sono chiesti gli ultimi
  /// messaggi, e se nel frattempo è cambiato.
  (String, String?, int?, int)? _readBasis;
  bool _readStale = false;
  int _readRetries = 0;

  /// L'ultimo stato conosciuto di ogni sessione e il suo numero d'ordine:
  /// resta attraverso le risincronizzazioni.
  final Map<String, (ProtocolSessionState, int)> _episodes =
      <String, (ProtocolSessionState, int)>{};
  int _episodeCounter = 0;

  /// Identificatore della richiesta `listProjects` in attesa di risposta: una
  /// risposta con un'altra correlazione è tardiva e si ignora.
  String? _pendingProjectsRequestId;
  Timer? _projectsDeadline;

  /// Vero dopo la prima richiesta dell'elenco: da lì ogni snapshot nuovo lo
  /// rinnova, perché l'amministrazione locale può cambiarlo (N7).
  bool _projectsRequested = false;

  /// Avvii di sessione non ancora conclusi (C4): dividono con le decisioni lo
  /// spazio degli identificativi e ne seguono scadenza, consultazione e
  /// reinvio idempotente. Vivono solo in memoria (TB-15).
  final Map<String, StartSessionMessage> _pendingStarts =
      <String, StartSessionMessage>{};

  /// Una consultazione programmata per ogni avvio in corso.
  final Map<String, Timer> _startLookupTimers = <String, Timer>{};

  /// I suggerimenti di cui non si conosce l'esito, per comando, con il nome
  /// dell'agente (AD-083). Non si rimandano mai da soli.
  final Map<String, String> _suggestions = <String, String>{};
  final Map<String, Timer> _suggestionTimers = <String, Timer>{};

  /// I comandi consegnati di cui si chiede com'è finita ([_followLate]).
  final Map<String, Timer> _lateTimers = <String, Timer>{};

  /// Avvii già reinviati dopo una consultazione senza esito nella corrente
  /// apertura dello stream: un hub che non registra e non risponde non ottiene
  /// un reinvio a ogni consultazione.
  final Set<String> _startResentInStream = <String>{};

  /// Sessioni nate la cui apertura attende che compaiano nello stream.
  final Set<String> _sessionsToReveal = <String>{};

  /// Quando è arrivato l'ultimo aggiornamento di ogni sessione, in
  /// millisecondi dall'epoca: è l'ora di ricezione, solo in memoria (TB-15),
  /// perché il contratto non porta una data di aggiornamento.
  final Map<String, int> _sessionSeenAt = <String, int>{};

  /// Lo stesso, ma soltanto per ciò che è arrivato dal vivo: l'elenco iniziale
  /// non dice quando una sessione si è mossa.
  final Map<String, int> _sessionMovedAt = <String, int>{};

  /// La prossima rilettura del registro dell'hub, finché il computer non ha
  /// dato accesso a questo telefono.
  Timer? _grantsProbe;

  /// Chi aspetta il prossimo contatto completato col computer
  /// ([contactPairedComputer]).
  final List<Completer<void>> _contactWaiters = <Completer<void>>[];

  /// L'ultimo segno della rete del telefono, e l'attesa che finisca di
  /// cambiare.
  String? _network;
  Timer? _networkSettles;

  @override
  TotumState build() {
    _openedAtMs = _nowMs();
    _disposed = false;
    _sessionSeenAt.clear();
    _sessionMovedAt.clear();
    unawaited(_loadRepliesSeen());
    unawaited(_loadLater());
    unawaited(_loadOutbox());
    unawaited(_loadHanded());
    _transport = ref.watch(totumTransportProvider);
    final grants = ref.watch(controllerGrantsProvider);

    String? correlation;
    if (_transport is FixtureTransport) {
      final fp = (_transport as FixtureTransport).hubFingerprint;
      correlation = fp.length <= 16 ? fp : fp.substring(0, 16);
    }

    // Il nome del computer associato e lo stato della custodia si sanno
    // prima che il canale si apra: è quello che nominano gli stati di
    // connessione e le impostazioni.
    final custody = ref.read(custodyProvider).value;
    ref.listen(custodyProvider, (previous, next) => _applyCustody(next.value));

    ref.listen(wristUntilProvider, (_, _) => _syncQuiet());
    ref.listen(alertWishProvider, (_, _) => _syncAlerts());
    ref.listen(appLifecycleProvider, (previous, next) {
      // Prima di tutto: fra pochi secondi iOS sospende l'app.
      _syncAlerts();
      if (!isForeground(next)) {
        if (previous == null || isForeground(previous)) _leftAtMs = _nowMs();
        _syncQuiet();
        return;
      }
      _markOpenSeen();
      state = state.copyWith(sessions: _buildProjectedSessions(state.grants));
      _onForeground();
    });

    final network = ref
        .watch(networkChangesProvider)
        .listen(_onNetwork, onError: (Object _) {});
    ref.onDispose(() {
      unawaited(network.cancel());
      _networkSettles?.cancel();
      _networkSettles = null;
    });

    final road = ref.watch(awayRoadProvider);
    void onRoad() {
      if (_disposed) return;
      state = state.copyWith(away: road.state.value);
      _homeTimer?.cancel();
      _homeTimer = road.state.value == AwayState.connected
          ? Timer.periodic(homeLook, (_) => unawaited(_lookHome()))
          : null;
    }

    road.state.addListener(onRoad);
    ref.onDispose(() {
      road.state.removeListener(onRoad);
      _homeTimer?.cancel();
    });
    ref.listen(appSettingsProvider.select((settings) => settings.away), (
      _,
      on,
    ) {
      if (_disposed) return;
      final through = state.away == AwayState.connected;
      if (!on) unawaited(road.rest());
      // Accesa mentre il computer non si trova, o spenta mentre si passava da
      // lì: vale da subito.
      if (on ? _reconnectTimer != null : through) unawaited(reconnect());
    });

    ref.listen(
      appSettingsProvider.select((settings) => settings.permissions),
      (_, _) {
        if (_disposed) return;
        state = state.copyWith(sessions: _buildProjectedSessions(state.grants));
      },
    );

    ref.listen(
      appSettingsProvider.select((it) => (it.agentLooks, it.agentLooksAt)),
      (_, _) => _sendLooks(),
    );

    listenSelf((_, next) {
      switch (next.connectionState) {
        case ConnectionLifecycleState.connecting ||
              ConnectionLifecycleState.syncingSnapshot ||
              ConnectionLifecycleState.resyncing ||
              ConnectionLifecycleState.reconnecting:
          break;
        default:
          _settleLine();
      }
    });
    final alarm = ref.read(lineAlarmProvider);
    ref.onDispose(() {
      _settleLine();
      _disposed = true;
      _loopEpoch += 1;
      _forgetQuiet();
      alarm.set(on: false);
      _reconnectTimer?.cancel();
      _reconnectTimer = null;
      _grantsProbe?.cancel();
      _grantsProbe = null;
      for (final waiter in _contactWaiters) {
        if (!waiter.isCompleted) waiter.complete();
      }
      _contactWaiters.clear();
      _projectsDeadline?.cancel();
      _fullDeadline?.cancel();
      _readingDeadline?.cancel();
      _readAgain?.cancel();
      _projectsDeadline = null;
      _endCreating(null);
      for (final timer in _startLookupTimers.values) {
        timer.cancel();
      }
      _startLookupTimers.clear();
      _forgetSuggestions();
      for (final timer in _lateTimers.values) {
        timer.cancel();
      }
      _lateTimers.clear();
    });

    Future<void>.microtask(_startTransportLoop);

    return TotumState(
      sessions: const <Session>[],
      filter: WorkFilter(order: ref.read(appSettingsProvider).order),
      grants: grants,
      hubFingerprintCorrelation: correlation,
      hubName: custody is CustodyPaired ? custody.hub.name : null,
      identityLost: custody is CustodyIdentityLost,
      vpnKnown: _knowsVpn(custody),
      connectionState: ConnectionLifecycleState.connecting,
    );
  }

  /// La custodia cambia dopo un pairing, dopo una rimozione esplicita o
  /// quando torna l'identità: il nome del computer e lo stato di identità
  /// persa seguono, senza toccare il resto.
  void _applyCustody(Custody? custody) {
    if (_disposed) return;
    final lost = custody is CustodyIdentityLost;
    if ((lost || custody is CustodyEmpty) && _later.isNotEmpty) {
      _later = const <String, Later>{};
      _laterChanged();
    }
    if (lost || custody is CustodyEmpty) _clearOutbox();
    final String? name = switch (custody) {
      CustodyPaired(:final hub) => hub.name,
      // Nessun computer associato: il nome precedente non vale più.
      CustodyEmpty() => '',
      _ => null,
    };
    final current = state;
    final vpnKnown = _knowsVpn(custody);
    if (lost == current.identityLost &&
        vpnKnown == current.vpnKnown &&
        (name == null ||
            (name.isEmpty
                ? current.hubName == null
                : name == current.hubName))) {
      return;
    }
    state = current.copyWith(
      hubName: name,
      clearHubName: name != null && name.isEmpty,
      identityLost: lost,
      vpnKnown: vpnKnown,
      // Un altro computer non dorme perché dormiva quello di prima.
      rest: name == null || name == current.hubName ? null : HubRest.awake,
      clearDataNotSaved: name != null && name != current.hubName,
    );
  }

  static bool _knowsVpn(Custody? custody) =>
      custody is CustodyPaired && custody.hub.vpnAddresses.isNotEmpty;

  int _nowMs() => ref.read(commandClockProvider)();

  /// Nome del computer associato come lo mostra l'interfaccia: dal canale
  /// aperto oppure, prima, dalla custodia.
  String _computerName() {
    final transport = _transport;
    if (transport is ChannelGrantSource) {
      final name = (transport as ChannelGrantSource).hubName.trim();
      if (name.isNotEmpty) return name;
    }
    final bound = state.hubName?.trim();
    if (bound != null && bound.isNotEmpty) return bound;
    return ref.read(appLocalizationsProvider).computerFallbackName;
  }

  Future<void> _startTransportLoop() async {
    final epoch = ++_loopEpoch;
    try {
      await _transport.connect();
      if (_disposed || epoch != _loopEpoch) return;
      _onChannelConnected();
      await _sendStreamOpen(cursor: state.cursor);
      await _receiveLoop(epoch);
    } on Object catch (error) {
      if (_disposed || epoch != _loopEpoch) return;
      _onConnectionFailure(error);
    }
  }

  /// Grant correnti: dal canale reale, dalle fixture nei test o dallo stato.
  ControllerGrantConfig get _activeGrants {
    final transport = _transport;
    if (transport is ChannelGrantSource) {
      return (transport as ChannelGrantSource).grants;
    }
    if (transport is FixtureTransport) return transport.grants;
    return state.grants;
  }

  /// Armare o spegnere la rilettura del registro: serve soltanto a stream
  /// aperto, finché i grant non consentono nulla, e con un canale che la sa
  /// fare.
  void _syncGrantsProbe() {
    final wanted = !_disposed &&
        _streamOpen &&
        state.grants.allowsNothing &&
        _transport is ChannelGrantsReader;
    if (!wanted) {
      _grantsProbe?.cancel();
      _grantsProbe = null;
      return;
    }
    if (_grantsProbe != null) return;
    final interval = ref.read(grantsProbeIntervalProvider);
    if (interval == null || interval <= Duration.zero) return;
    _grantsProbe = Timer(interval, () {
      _grantsProbe = null;
      unawaited(_probeGrants());
    });
  }

  /// Rilegge il registro dell'hub. Se i grant sono diversi da quelli del
  /// `welcome` in corso, il canale si riapre come dopo un
  /// `resyncRequired(grantsChanged)`: un `welcome` nuovo e uno snapshot
  /// nuovo, perché destinazioni più larghe richiedono l'elenco intero.
  Future<void> _probeGrants() async {
    if (_disposed) return;
    if (!_streamOpen) {
      // Lo stream si è chiuso nel frattempo: la rilettura aspetta il nuovo.
      _syncGrantsProbe();
      return;
    }
    final reader = _transport;
    if (reader is! ChannelGrantsReader) return;
    final ControllerGrantConfig? fresh;
    try {
      fresh = await (reader as ChannelGrantsReader).readCurrentGrants();
    } on Object {
      // Il computer non ha risposto: si ritenta al prossimo giro.
      return;
    }
    if (_disposed || !identical(reader, _transport)) return;
    final current = _activeGrants;
    if (fresh != null && !fresh.sameAs(current)) {
      await _refreshConnectionForGrantsChanged();
      return;
    }
    _syncGrantsProbe();
  }

  /// Il primo contatto col computer appena associato (22 dicembre 2026): apre
  /// il canale rileggendo l'associazione dalla custodia e attende che il
  /// computer accetti il collegamento (la prima consegna, `welcome`) per al
  /// più [budget]. Vero se ha risposto.
  ///
  /// Non si attende la chiusura del canale precedente (in una prova dei
  /// widget può non completare): la riapertura parte da sé, e se il computer
  /// non risponde lo store riprova col suo backoff — entro il budget per
  /// conto di chi chiama, e oltre per conto proprio. Sul daemon la voce del
  /// telefono resta in attesa del primo contatto autenticato sul canale: è
  /// questo, e finché dura, l'associazione non è detta riuscita.
  Future<bool> contactPairedComputer({required Duration budget}) async {
    if (_disposed) return false;
    final waiter = Completer<void>();
    _contactWaiters.add(waiter);
    ref.invalidate(hubBindingProvider);
    ref.invalidate(custodyProvider);
    unawaited(reconnect());
    final expired = Completer<void>();
    final deadline = Timer(budget, () {
      if (!expired.isCompleted) expired.complete();
    });
    await Future.any<void>(<Future<void>>[waiter.future, expired.future]);
    deadline.cancel();
    _contactWaiters.remove(waiter);
    return !_disposed && waiter.isCompleted;
  }

  void _onChannelConnected() {
    _reconnectAttempt = 0;
    state = state.copyWith(channelContacts: state.channelContacts + 1);
    for (final waiter in List<Completer<void>>.of(_contactWaiters)) {
      if (!waiter.isCompleted) waiter.complete();
    }
    _contactWaiters.clear();
    final transport = _transport;
    if (transport is ChannelGrantSource) {
      final source = transport as ChannelGrantSource;
      final controllerId = transport is ChannelControllerIdentity
          ? (transport as ChannelControllerIdentity).controllerId
          : null;
      state = state.copyWith(
        grants: source.grants,
        hubName: source.hubName,
        hubMissing: false,
        identityLost: false,
        controllerId: controllerId,
      );
    } else {
      state = state.copyWith(hubMissing: false);
    }
  }

  /// Vero quando lo stream è aperto e le richieste possono viaggiare: dopo la
  /// parte finale dello snapshot oppure dopo la conferma di ripresa.
  bool get _streamOpen =>
      !_disposed &&
      _transport.isConnected &&
      state.connectionState == ConnectionLifecycleState.streaming;

  /// Motivo chiuso della caduta: `revoked` e `pinMismatch` fermano i tentativi,
  /// l'assenza di hub non ritenta, la caduta di rete riprogramma la ripresa.
  /// In Dart 3 ogni `case` esce da solo: nessun `break` e nessuna ricaduta.
  void _onConnectionFailure(Object error) {
    final reason =
        error is ChannelTransportException ? error.reason : null;
    switch (reason) {
      case ChannelCloseReason.revoked:
        _setConnection(ConnectionLifecycleState.revoked);
      case ChannelCloseReason.pinMismatch:
        _setConnection(ConnectionLifecycleState.pinMismatch);
      case ChannelCloseReason.unconfigured:
        final transport = _transport;
        final missing =
            transport is BoundChannelTransport && transport.bindingMissing;
        _setConnection(ConnectionLifecycleState.disconnected);
        state = state.copyWith(hubMissing: missing);
      default:
        _scheduleReconnect();
    }
  }

  /// La persona è tornata sull'app e vuole vedere com'è adesso: un tentativo
  /// già in programma parte subito, e una linea che tace da più di un battito
  /// si riapre senza aspettare di scoprire se è morta.
  void _onForeground() {
    final limit = ref.read(silenceLimitProvider);
    if (_disposed || limit == null) return;
    ref.read(awayRoadProvider).eager();
    ref.read(lineAlarmProvider).set(on: false);
    final waiting = _reconnectTimer != null;
    // Da una linea silenziosa ci si aspetta poco: si chiede e si ascolta.
    final old = _streamOpen &&
        _nowMs() - _heardAtMs >
            (_quietOn
                ? quietSilenceLimit.inMilliseconds
                : limit.inMilliseconds ~/ 2);
    if (!waiting && !old) {
      _syncQuiet();
      // La linea può essersi aperta dal ponte mentre nessuno guardava.
      if (state.away == AwayState.connected) unawaited(_lookHome());
      return;
    }
    unawaited(ref.read(awayRoadProvider).woke());
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _reconnectAttempt = 0;
    _setConnection(ConnectionLifecycleState.connecting);
    unawaited(_reconnectAfterBackoff());
  }

  /// Chiede il silenzio quando nessuno guarda, né qui né dal polso, da
  /// [quietAfter], e lo toglie appena qualcuno torna.
  void _syncQuiet() {
    _quietSoon?.cancel();
    _quietSoon = null;
    if (_disposed || !_canBeQuiet) return;
    var wait = 0;
    final watched = isForeground(ref.read(appLifecycleProvider));
    if (!watched) {
      final from = math.max(
        _leftAtMs + quietAfter.inMilliseconds,
        ref.read(wristUntilProvider),
      );
      wait = from - _nowMs();
      if (wait > 0) {
        _quietSoon = Timer(Duration(milliseconds: wait), _syncQuiet);
      }
    }
    final wanted = !watched && wait <= 0;
    // Già adesso: se il telefono si addormenta, dorme anche l'attesa qui sopra.
    ref.read(lineAlarmProvider).set(on: !watched, check: _checkLine);
    if (wanted != _quietAsked) unawaited(_askQuiet(wanted));
  }

  /// Dice al computer dove suonare con l'app chiusa, e se qualcuno la guarda.
  /// La domanda del volto o il Centro notifiche davanti all'app non contano
  /// come averla lasciata.
  void _syncAlerts() {
    final wish = ref.read(alertWishProvider);
    if (_disposed || !_canAlert || wish == null) return;
    final watched = switch (ref.read(appLifecycleProvider)) {
      AppLifecycleState.resumed || AppLifecycleState.inactive => true,
      _ => false,
    };
    final said = (wish, watched);
    if (said == _alertsSaid) return;
    _alertsSaid = said;
    _nextMessageCounter += 1;
    unawaited(
      _transport
          .send(
            PhoneAlertsMessage(
              envelope: Envelope(
                surface: ApiSurface.controller,
                version: ProtocolVersion.v1_0,
                id: 'client.alerts.$_nextMessageCounter',
                type: ProtocolMessageType.phoneAlerts.wireName,
              ),
              phone: wish.phone,
              watched: watched,
            ).toJson(),
          )
          // La linea è caduta: alla prossima si ridice.
          .catchError((Object _) {}),
    );
  }

  /// Chiede [quiet] al computer. Finisce quando risponde; se in
  /// [lineAnswerWait] non si fa sentire, quando si è provato a riaprire.
  Future<void> _askQuiet(bool quiet) async {
    _quietAsked = quiet;
    final epoch = _loopEpoch;
    final answer = _lineAnswer ??= Completer<void>();
    _lineAnswerDeadline?.cancel();
    _lineAnswerDeadline = Timer(lineAnswerWait, () async {
      if (_disposed || epoch != _loopEpoch) return;
      _reconnectTimer?.cancel();
      _reconnectTimer = null;
      _reconnectAttempt = 0;
      _setConnection(ConnectionLifecycleState.connecting);
      await _reconnectAfterBackoff();
      if (!answer.isCompleted) answer.complete();
    });
    _nextMessageCounter += 1;
    try {
      await _transport.send(
        QuietLineMessage(
          envelope: Envelope(
            surface: ApiSurface.controller,
            version: ProtocolVersion.v1_0,
            id: 'client.quiet.$_nextMessageCounter',
            type: ProtocolMessageType.quietLine.wireName,
          ),
          quiet: quiet,
        ).toJson(),
      );
    } on Object {
      // La linea è caduta: se ne accorge chi ascolta, o l'attesa qui sopra.
    }
    await answer.future;
  }

  /// Il computer si è fatto sentire: chi aspettava una risposta ce l'ha.
  void _lineAnswered() {
    _lineAnswerDeadline?.cancel();
    _lineAnswerDeadline = null;
    final answer = _lineAnswer;
    _lineAnswer = null;
    if (answer != null && !answer.isCompleted) answer.complete();
  }

  /// Una connessione nuova comincia sveglia, e sarà il computer a dire se sa
  /// tacere.
  void _forgetQuiet() {
    _canAlert = false;
    _alertsSaid = null;
    _canBeQuiet = false;
    _quietAsked = false;
    _quietOn = false;
    _quietSoon?.cancel();
    _quietSoon = null;
    _lineAnswered();
  }

  /// La sveglia, mentre il telefono dorme: se la linea è caduta senza dirlo si
  /// riapre adesso, un tentativo in programma non aspetta e uno rimasto a metà
  /// si finisce. Dura finché la linea è aperta o si rinuncia per ora.
  Future<void> _checkLine() async {
    if (_disposed) return;
    if (_networkSettles != null) {
      _networkSettles!.cancel();
      _networkSettles = null;
      await _networkSettled();
    } else if (_reconnectTimer != null) {
      _reconnectTimer!.cancel();
      _reconnectTimer = null;
      await _reconnectAfterBackoff();
    } else if (_streamOpen) {
      if (!_canBeQuiet) return;
      _syncQuiet();
      await (_lineAnswer?.future ?? _askQuiet(_quietAsked));
      return;
    } else if (!_reopening) {
      return;
    } else if (_nowMs() - _attemptAtMs > lineAttemptLimit.inMilliseconds) {
      // Il telefono si è addormentato a metà: di là non aspetta più nessuno.
      await _reconnectAfterBackoff();
    } else {
      await _attempt;
    }
    if (_disposed || _streamOpen || _reconnectTimer != null || !_reopening) {
      return;
    }
    await (_lineSettled ??= Completer<void>()).future;
  }

  /// Vero mentre la linea si sta aprendo.
  bool get _reopening => switch (state.connectionState) {
    ConnectionLifecycleState.connecting ||
    ConnectionLifecycleState.syncingSnapshot ||
    ConnectionLifecycleState.resyncing ||
    ConnectionLifecycleState.reconnecting =>
      true,
    _ => false,
  };

  void _settleLine() {
    final settled = _lineSettled;
    _lineSettled = null;
    if (settled != null && !settled.isCompleted) settled.complete();
  }

  /// Fuori casa è la strada lenta: se casa risponde, si torna lì. Soltanto
  /// mentre la persona guarda, e non mentre un comando attende l'esito.
  Future<void> _lookHome() async {
    if (!isForeground(ref.read(appLifecycleProvider)) || !_streamOpen) return;
    final epoch = _loopEpoch;
    bool answers;
    try {
      answers = await ref.read(homeAnswersProvider)();
    } on Object {
      return;
    }
    if (!answers ||
        _disposed ||
        epoch != _loopEpoch ||
        !_streamOpen ||
        _unheard.isNotEmpty) {
      return;
    }
    _reconnectAttempt = 0;
    _setConnection(ConnectionLifecycleState.connecting);
    await _reconnectAfterBackoff();
  }

  Timer? _homeTimer;

  /// La rete del telefono è cambiata: la linea di prima non porta più da
  /// nessuna parte, e il computer può essere raggiungibile adesso.
  void _onNetwork(String network) {
    final before = _network;
    _network = network;
    if (before == null || before == network) return;
    _networkSettles?.cancel();
    _networkSettles = null;
    if (network.isEmpty) return;
    if (!isForeground(ref.read(appLifecycleProvider))) {
      ref.read(lineAlarmProvider).awake(lineAttemptLimit);
    }
    // Un cambio arriva in più pezzi: si prova all'ultimo.
    _networkSettles = Timer(networkSettle, () {
      _networkSettles = null;
      unawaited(_networkSettled());
    });
  }

  Future<void> _networkSettled() async {
    if (_disposed ||
        state.hubMissing ||
        state.identityLost ||
        state.connectionState == ConnectionLifecycleState.revoked ||
        state.connectionState == ConnectionLifecycleState.unsupportedProtocol) {
      return;
    }
    ref.read(awayRoadProvider).networkChanged();
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _reconnectAttempt = 0;
    _setConnection(ConnectionLifecycleState.connecting);
    await _reconnectAfterBackoff();
  }

  /// Il computer dice dove si trova (AD-101): lo ricorda la custodia, per il
  /// prossimo collegamento.
  Future<void> _noteAddresses(
    List<HubAddress> addresses,
    AwayPlace? away,
  ) async {
    final controllerId = state.controllerId;
    if (controllerId == null) return;
    try {
      final changed = await ref
          .read(channelRepositoryProvider)
          .noteAddresses(controllerId, addresses, away: away);
      if (!changed || _disposed) return;
      ref.invalidate(hubBindingProvider);
      ref.invalidate(custodyProvider);
    } on Object {
      // Custodia illeggibile: restano gli indirizzi di prima.
    }
  }

  void _scheduleReconnect() {
    if (_disposed || _reconnectTimer != null) return;
    _reconnectAttempt += 1;
    _setConnection(ConnectionLifecycleState.reconnecting);
    _reconnectTimer = Timer(reconnectBackoff(_reconnectAttempt), () {
      _reconnectTimer = null;
      unawaited(_reconnectAfterBackoff());
    });
    _settleLine();
  }

  Future<void> _reconnectAfterBackoff() {
    _attemptAtMs = _nowMs();
    return _attempt = _reopen();
  }

  Future<void> _reopen({bool fresh = false}) async {
    if (_disposed) return;
    final epoch = ++_loopEpoch;
    await _transport.close();
    if (_disposed || epoch != _loopEpoch) return;
    try {
      await _transport.connect();
      if (_disposed || epoch != _loopEpoch) return;
      _onChannelConnected();
      await _sendStreamOpen(cursor: fresh ? null : state.cursor);
      unawaited(_receiveLoop(epoch));
    } on Object catch (error) {
      if (_disposed || epoch != _loopEpoch) return;
      _onConnectionFailure(error);
    }
  }

  /// Su un trasporto di connessione i grant aggiornati arrivano soltanto con
  /// `welcome`: riapre l'handshake e riparte da uno snapshot senza cursore.
  Future<void> _refreshConnectionForGrantsChanged() {
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _attemptAtMs = _nowMs();
    return _attempt = _reopen(fresh: true);
  }

  /// Riconnette il trasporto tentando la ripresa dal cursore conservato (se presente).
  Future<void> reconnect({String? overrideCursor}) async {
    ref.read(awayRoadProvider).eager();
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _loopEpoch += 1;
    final epoch = _loopEpoch;
    await _transport.close();
    if (_disposed || epoch != _loopEpoch) return;

    if (overrideCursor != null) {
      state = state.copyWith(cursor: overrideCursor);
    }
    try {
      await _transport.connect();
    } on Object catch (error) {
      if (_disposed || epoch != _loopEpoch) return;
      _onConnectionFailure(error);
      return;
    }
    if (_disposed || epoch != _loopEpoch) return;
    _onChannelConnected();

    await _sendStreamOpen(cursor: overrideCursor ?? state.cursor);
    unawaited(_receiveLoop(epoch));
  }

  Future<void> _sendStreamOpen({String? cursor}) async {
    _forgetQuiet();
    _nextMessageCounter += 1;
    final openId = 'client.open.$_nextMessageCounter';
    _pendingOpenCorrelationId = openId;
    _accumulatingSnapshot = false;

    if (cursor == null) {
      _resetProjectionForFreshSnapshot();
      // Un elenco che ricomincia da capo non ha più nulla di vecchio da
      // mostrare: l'età dei dati si conta dal prossimo snapshot.
      state = state.copyWith(clearStreamLiveAtMs: true);
      _setConnection(ConnectionLifecycleState.syncingSnapshot, clearSessions: true);
    } else {
      // Ripresa dal cursore: l'elenco resta, ma con lo stream non ancora
      // aperto le decisioni sono sospese.
      _setConnection(ConnectionLifecycleState.connecting);
    }

    // La chiave per arrivare fuori casa sale sul canale già riconosciuto
    // (AD-106): così basta accenderlo, senza associare di nuovo.
    final road = ref.read(awayRoadProvider);
    final epoch = _loopEpoch;
    final awayKey = road.available ? await road.publicKey() : null;
    if (_disposed || epoch != _loopEpoch) return;

    // Se il computer ricorda i simboli lo dice a ogni apertura.
    _heldLooks = null;
    final open = StreamOpenMessage(
      envelope: Envelope(
        surface: ApiSurface.controller,
        version: ProtocolVersion.v1_0,
        id: openId,
        type: ProtocolMessageType.streamOpen.wireName,
      ),
      cursor: cursor,
      sessionTexts: true,
      devices: true,
      hubAddresses: true,
      hubRest: true,
      hubNotices: true,
      agentLooks: true,
      quietLine: ref.read(silenceLimitProvider) != null,
      phoneAlerts: ref.read(alertAddressProvider) != null,
      awayKey: awayKey,
    );
    await _transport.send(open.toJson());
  }

  void _resetProjectionForFreshSnapshot() {
    _seenEventIds.clear();
    _sessionViews.clear();
    _requestsBySession.clear();
    _timelinesBySession.clear();
    _noticesBySession.clear();
    _commandToSession.clear();
    _sessionTexts.clear();
    _goneFromListAt.clear();
    // Dopo una risincronizzazione lo snapshot è la verità: nessun reinvio
    // cieco di una decisione che potrebbe essere già risolta (C3-P10).
    _pendingCommands.clear();
    _unheard.clear();
    _asking.clear();
    _forgetSuggestions();
  }

  Future<void> _receiveLoop(int epoch) async {
    final limit = ref.read(silenceLimitProvider);
    while (!_disposed && epoch == _loopEpoch && _transport.isConnected) {
      final Map<String, Object?>? rawDoc;
      try {
        final next = _transport.receive();
        rawDoc = await (limit == null
            ? next
            : next.timeout(_quietOn ? quietSilenceLimit : limit));
        _heardAtMs = _nowMs();
      } on Object {
        if (_disposed || epoch != _loopEpoch) return;
        _scheduleReconnect();
        return;
      }
      if (_disposed || epoch != _loopEpoch) return;
      if (rawDoc == null) {
        _scheduleReconnect();
        return;
      }

      final DecodedProtocolDocument decoded;
      try {
        decoded = decodeProtocolDocument(rawDoc);
      } on ProtocolDecodeException {
        // I testi sono un di più: senza, l'elenco resta giusto.
        if (rawDoc['type'] == ProtocolMessageType.sessionTexts.wireName ||
            rawDoc['type'] == ProtocolMessageType.sessionMessage.wireName ||
            rawDoc['type'] == ProtocolMessageType.devices.wireName ||
            rawDoc['type'] == ProtocolMessageType.hubAddresses.wireName ||
            rawDoc['type'] == ProtocolMessageType.hubRest.wireName ||
            rawDoc['type'] == ProtocolMessageType.hubNotices.wireName ||
            rawDoc['type'] == ProtocolMessageType.agentLooks.wireName ||
            rawDoc['type'] == ProtocolMessageType.quietLine.wireName ||
            rawDoc['type'] == ProtocolMessageType.phoneAlerts.wireName ||
            rawDoc['type'] ==
                ProtocolMessageType.sessionConversation.wireName) {
          continue;
        }
        // Documento malformato dal canale: interrompi senza panici né stati inventati.
        await _transport.close();
        if (_disposed || epoch != _loopEpoch) return;
        _setConnection(ConnectionLifecycleState.disconnected);
        return;
      }

      switch (decoded) {
        case UnsupportedSchemaResult(:final reason):
          await _transport.close();
          if (_disposed || epoch != _loopEpoch) return;
          _setConnection(ConnectionLifecycleState.unsupportedProtocol);
          state = state.copyWith(unsupportedReason: reason);
          return;
        case SupportedProtocolDocument(:final message):
          await _applyInboundMessage(message);
          // A elenco incompleto non si sceglie nulla.
          if (state.connectionState == ConnectionLifecycleState.streaming) {
            _syncSelection();
            _drainOutbox();
          }
      }
    }
  }

  Future<void> _applyInboundMessage(ProtocolMessage message) async {
    final activeGrants = _activeGrants;

    switch (message) {
      case StreamSnapshotMessage():
        if (_pendingOpenCorrelationId != null &&
            message.envelope.correlationId != _pendingOpenCorrelationId) {
          return;
        }
        if (!_accumulatingSnapshot) {
          _accumulatingSnapshot = true;
          _resetProjectionForFreshSnapshot();
        }
        for (final doc in message.events) {
          _projectStreamDocument(doc, fromLiveDelivery: false);
        }
        if (message.isFinal) {
          _accumulatingSnapshot = false;
          _pendingOpenCorrelationId = null;
          state = state.copyWith(
            grants: activeGrants,
            sessions: _buildProjectedSessions(
              activeGrants,
              asOf: ConnectionLifecycleState.streaming,
            ),
            cursor: message.cursor,
            connectionState: ConnectionLifecycleState.streaming,
            streamLiveAtMs: _nowMs(),
          );
          // Snapshot nuovo: l'elenco e gli avvii in corso si riallineano
          // all'hub così com'è adesso (C4).
          _onStreamOpen();
        } else {
          state = state.copyWith(
            grants: activeGrants,
            sessions: _buildProjectedSessions(activeGrants),
            connectionState: ConnectionLifecycleState.syncingSnapshot,
            streamLiveAtMs: _nowMs(),
          );
        }

      case StreamResumedMessage():
        if (_pendingOpenCorrelationId != null &&
            message.envelope.correlationId != _pendingOpenCorrelationId) {
          return;
        }
        _pendingOpenCorrelationId = null;
        // A ogni apertura l'hub rimanda i testi da capo: quelli di prima
        // potrebbero non valere più.
        _sessionTexts.clear();
        state = state.copyWith(
          grants: activeGrants,
          cursor: message.cursor,
          streamLiveAtMs: _nowMs(),
        );
        _setConnection(ConnectionLifecycleState.streaming);
        // Solo dopo la conferma della ripresa la coda può ripartire: su un
        // cursore non valido la risincronizzazione azzera i pending.
        unawaited(_resendPendingCommands());
        _onStreamOpen();

      case ResyncRequiredMessage(:final reason):
        _pendingOpenCorrelationId = null;
        _accumulatingSnapshot = false;
        final refreshGrants =
            reason == ResyncReason.grantsChanged &&
            _transport is! FixtureTransport;
        _resetProjectionForFreshSnapshot();
        state = state.copyWith(
          grants: refreshGrants ? ControllerGrantConfig.none : activeGrants,
          sessions: const <Session>[],
          // I grant stanno cambiando: l'elenco vecchio può mostrare progetti
          // che il telefono non vede più. Si chiede di nuovo appena lo stream
          // si riapre (C4).
          projects: reason == ResyncReason.grantsChanged
              ? const ProjectCatalog()
              : state.projects,
          lastResyncReason: reason,
          clearCursor: true,
          connectionState: ConnectionLifecycleState.resyncing,
        );
        if (refreshGrants) {
          await _refreshConnectionForGrantsChanged();
        } else if (_transport.isConnected) {
          // Sulla stessa connessione aperta, dopo resyncRequired invia un nuovo streamOpen senza cursore.
          await _sendStreamOpen(cursor: null);
        }

      case StreamDeliveryMessage(:final cursor, message: final embedded):
        if (embedded is RequestUpdateMessage) _dropOldNotice(embedded);
        final changed = _projectStreamDocument(embedded, fromLiveDelivery: true);
        if (embedded is RequestUpdateMessage) _askLateOutcome(embedded);
        state = state.copyWith(
          grants: activeGrants,
          cursor: cursor,
          sessions: changed
              ? _buildProjectedSessions(
                  activeGrants,
                  asOf: ConnectionLifecycleState.streaming,
                )
              : state.sessions,
          connectionState: ConnectionLifecycleState.streaming,
          streamLiveAtMs: _nowMs(),
        );

      case HeartbeatMessage(:final cursor):
        state = state.copyWith(
          cursor: cursor ?? state.cursor,
          connectionState: ConnectionLifecycleState.streaming,
          streamLiveAtMs: _nowMs(),
        );

      case ProjectCreatedMessage(:final envelope):
        // Tardiva, o di una richiesta che non si aspetta più: non avvia nulla.
        if (envelope.correlationId == _creatingRequestId) {
          _endCreating(message);
        }

      case ProjectListMessage(
          :final envelope,
          :final projects,
          :final truncated,
          :final newProjects
        ):
        // Solo la risposta alla richiesta in corso vale: una correlazione
        // diversa è tardiva o di un altro client e si ignora.
        if (_pendingProjectsRequestId == null ||
            envelope.correlationId != _pendingProjectsRequestId) {
          return;
        }
        _pendingProjectsRequestId = null;
        _projectsDeadline?.cancel();
        _projectsDeadline = null;
        state = state.copyWith(
          projects: ProjectCatalog(
            status: ProjectCatalogStatus.ready,
            projects: projects,
            truncated: truncated,
            newProjects: newProjects,
          ),
        );

      case CommandReceiptMessage(:final receipt):
        if (_isStartCommand(receipt.commandId)) {
          _applyStartReceipt(receipt);
        } else {
          _applyCommandReceipt(receipt, activeGrants);
        }

      case CommandLookupResultMessage(:final commandId, :final foundReceipt):
        if (_isStartCommand(commandId)) {
          if (foundReceipt == null) {
            unawaited(_onStartNotFound(commandId));
          } else {
            _applyStartReceipt(foundReceipt);
          }
        } else if (foundReceipt != null) {
          _applyCommandReceipt(foundReceipt, activeGrants);
        } else if (_suggestions[commandId] case final agent?) {
          // Il computer non l'ha mai visto.
          _closeSuggestion(
            commandId,
            state: CommandState.failed,
            message: suggestionNotDeliveredMessage(agent),
          );
        } else {
          _onCommandNotFound(commandId);
        }

      case StatusReportMessage(:final identity):
        if (identity is HubIdentityPresent) {
          state = state.copyWith(
            hubFingerprintCorrelation: identity.shortCorrelationId,
          );
        }

      case ErrorProtocolMessage(:final error):
        // Un errore non dice di quale comando parla: di un messaggio in
        // viaggio si chiede, perché un invio di prima può essere arrivato.
        for (final entry in _outbox) {
          if (_pendingCommands.containsKey(entry.commandId)) {
            unawaited(_sendLookup(entry.commandId));
          }
        }
        // L'avviso in alto porta il titolo; il resto del messaggio, con il
        // codice tecnico, sta nella ricevuta della sessione.
        _showGlobalToast(
          sessionId: state.sessions.isNotEmpty ? state.sessions.first.id : '',
          text: rejectionMessage(error).title,
          isError: true,
        );

      case DevicesMessage(:final devices):
        ref
            .read(newDevicesProvider.notifier)
            .note(devices, own: state.controllerId ?? '');

      case HubAddressesMessage(:final addresses, :final away):
        unawaited(_noteAddresses(addresses, away));

      case HubRestMessage(:final rest):
        // Un risveglio di pochi secondi non cambia da quando dorme.
        if (rest != state.rest) {
          state = state.copyWith(rest: rest, restSinceMs: _nowMs());
        }

      case QuietLineMessage(:final quiet):
        _quietOn = quiet;
        _lineAnswered();
        if (!_canBeQuiet) {
          _canBeQuiet = true;
          _syncQuiet();
        }

      case PhoneAlertsMessage():
        _canAlert = true;
        ref.read(computerRingsProvider.notifier).note();
        _syncAlerts();

      case HubNoticesMessage(:final dataNotSaved):
        if (dataNotSaved != state.dataNotSaved) {
          state = state.copyWith(
            dataNotSaved: dataNotSaved,
            clearDataNotSaved: dataNotSaved == null,
          );
        }

      case AgentLooksMessage(:final looks):
        // Si manda alla prima risposta e quando la persona sceglie, mai per
        // rispondere a un altro telefono: due orologi avanti si
        // rincorrerebbero.
        final first = _heldLooks == null;
        _heldLooks = <String, HeldLook>{
          for (final look in looks) look.productId: look,
        };
        if (first) _sendLooks();

      case SessionTextsMessage():
        message.sessions.forEach(_applySessionText);
        message.sessions.forEach(_noteHanded);
        _markOpenSeen();
        _syncFullReply();
        _syncConversation();
        state = state.copyWith(
          sessions: _buildProjectedSessions(activeGrants),
        );

      case SessionMessageMessage(:final envelope, message: final full):
        if (envelope.correlationId == _full?.requestId) _settleFullReply(full);

      case SessionConversationMessage(:final envelope, :final page):
        if (envelope.correlationId == _reading?.requestId) _conversed(page);

      default:
        break;
    }
  }

  /// I simboli degli agenti che il computer ricorda, per prodotto; `null` se
  /// non ha detto di ricordarli, e allora non gli si mandano.
  Map<String, HeldLook>? _heldLooks;

  /// Manda al computer i simboli scelti qui che non ha ancora (AD-150).
  void _sendLooks() {
    final held = _heldLooks;
    if (_disposed || held == null || !_transport.isConnected) return;
    final settings = ref.read(appSettingsProvider);
    final fresh = looksToSend(
      looks: settings.agentLooks,
      chosenAt: settings.agentLooksAt,
      held: held,
      seen: <String>{
        for (final view in _sessionViews.values) view.productId,
        ...startableAgents(state.projects),
      },
    );
    if (fresh.isEmpty) return;
    for (final look in fresh) {
      held[look.productId] = look;
    }
    _nextMessageCounter += 1;
    final message = SetAgentLooksMessage(
      envelope: Envelope(
        surface: ApiSurface.controller,
        version: ProtocolVersion.v1_0,
        id: 'client.looks.$_nextMessageCounter',
        type: ProtocolMessageType.setAgentLooks.wireName,
      ),
      looks: fresh,
    );
    unawaited(
      _transport.send(message.toJson()).catchError((Object _) {
        // Si rimandano al prossimo collegamento.
      }),
    );
  }

  /// Chiede la risposta intera della sessione aperta, se quella che c'è è
  /// accorciata e non è già stata chiesta. A dettaglio chiuso la dimentica.
  void _syncFullReply() {
    final sheet = state.sheet;
    if (sheet == null) {
      _fullDeadline?.cancel();
      _full = null;
      return;
    }
    if (sheet is! DetailSheet) return;
    final texts = _sessionTexts[sheet.id];
    final current = _full;
    if (current != null &&
        current.sessionId == sheet.id &&
        (texts == null || current.basis == texts.lastMessage)) {
      return;
    }
    _fullDeadline?.cancel();
    _full = null;
    if (texts == null || !texts.hasFullMessage || !_streamOpen) return;
    _nextMessageCounter += 1;
    final requestId = 'client.message.$_nextMessageCounter';
    _full = (
      sessionId: sheet.id,
      basis: texts.lastMessage,
      requestId: requestId,
      reply: const FullReply.loading(),
    );
    _fullDeadline = Timer(fullReplyTimeout, () {
      if (_full?.requestId == requestId) _settleFullReply(null);
    });
    final request = ReadMessageMessage(
      envelope: Envelope(
        surface: ApiSurface.controller,
        version: ProtocolVersion.v1_0,
        id: requestId,
        type: ProtocolMessageType.readMessage.wireName,
      ),
      sessionId: sheet.id,
    );
    unawaited(
      _transport.send(request.toJson()).catchError((Object _) {
        if (_full?.requestId == requestId) _settleFullReply(null);
      }),
    );
  }

  /// Tiene la conversazione del lavoro aperto al passo con ciò che l'agente
  /// dice. A lavoro chiuso la dimentica.
  void _syncConversation() {
    final sheet = state.sheet;
    if (sheet != null && sheet is! DetailSheet) return;
    final id = sheet is DetailSheet ? sheet.id : null;
    if (_readBasis != null && _readBasis!.$1 != id) _stopReading();
    if (state.conversation != null && state.conversation!.sessionId != id) {
      state = state.copyWith(clearConversation: true);
    }
    final texts = id == null ? null : _sessionTexts[id];
    if (texts == null || !texts.hasConversation || !_streamOpen) return;
    final basis = (
      id!,
      texts.lastMessage,
      texts.repliedAtUnixMs,
      texts.questions.length,
    );
    final before = _readBasis;
    if (basis == before) return;
    _readBasis = basis;
    _readLatest();
    _readRetries = 0;
    if (before != null) _readSoon();
  }

  /// L'agente può scrivere un messaggio un attimo dopo averlo detto.
  void _readSoon() {
    _readAgain?.cancel();
    _readAgain = Timer(conversationSettle, _readLatest);
  }

  void _stopReading() {
    _readingDeadline?.cancel();
    _readAgain?.cancel();
    _reading = null;
    _readBasis = null;
    _readStale = false;
    final conversation = state.conversation;
    if (conversation != null && conversation.loadingEarlier) {
      state = state.copyWith(conversation: conversation.notRead);
    }
  }

  void _readLatest() {
    if (_disposed || _readBasis == null) return;
    if (_reading != null) {
      _readStale = true;
      return;
    }
    _readStale = false;
    _read(earlier: false, before: null, hops: 0);
  }

  /// Chiede i messaggi che vengono prima di quelli che si leggono, o riprova
  /// ciò che non è riuscito.
  void readEarlier() {
    final conversation = state.conversation;
    if (conversation == null || _reading != null || !_streamOpen) return;
    if (conversation.messages.isEmpty) return _readLatest();
    final before = conversation.before;
    if (before == null) return;
    state = state.copyWith(conversation: conversation.askingEarlier);
    _read(earlier: true, before: before, hops: 0);
  }

  void _read({
    required bool earlier,
    required String? before,
    required int hops,
  }) {
    final id = _readBasis?.$1;
    if (id == null) return;
    _nextMessageCounter += 1;
    final requestId = 'client.message.$_nextMessageCounter';
    _reading = (requestId: requestId, earlier: earlier, hops: hops);
    void missed() {
      if (!_disposed && _reading?.requestId == requestId) _conversed(null);
    }

    _readingDeadline?.cancel();
    _readingDeadline = Timer(conversationTimeout, missed);
    final request = ReadConversationMessage(
      envelope: Envelope(
        surface: ApiSurface.controller,
        version: ProtocolVersion.v1_0,
        id: requestId,
        type: ProtocolMessageType.readConversation.wireName,
      ),
      sessionId: id,
      before: before,
    );
    unawaited(
      _transport.send(request.toJson()).catchError((Object _) => missed()),
    );
  }

  /// Un pezzo della conversazione è arrivato, o con `null` non si legge.
  void _conversed(ConversationPage? page) {
    final reading = _reading;
    final id = _readBasis?.$1;
    _readingDeadline?.cancel();
    _reading = null;
    if (reading == null || id == null) return;
    final conversation = state.conversation ?? Conversation(id);
    final next = page?.before;
    if (page != null &&
        page.messages.isEmpty &&
        next != null &&
        reading.hops < maxConversationHops) {
      // Fra un messaggio e l'altro c'è molto lavoro dell'agente: si continua.
      _read(earlier: reading.earlier, before: next, hops: reading.hops + 1);
      return;
    }
    state = state.copyWith(
      conversation: page == null
          ? conversation.notRead
          : reading.earlier
          ? conversation.withEarlier(page)
          : conversation.withLatest(page),
    );
    if (_readStale) return _readLatest();
    final last = _sessionTexts[id]?.lastMessage;
    if (page != null &&
        !reading.earlier &&
        last != null &&
        !state.conversation!.agentSaid(last) &&
        _readRetries < 3) {
      _readRetries += 1;
      _readSoon();
    }
  }

  /// La risposta intera è arrivata, o con `null` non arriverà.
  void _settleFullReply(SessionFullMessage? message) {
    final current = _full;
    if (_disposed || current == null || !current.reply.loading) return;
    _fullDeadline?.cancel();
    _full = (
      sessionId: current.sessionId,
      basis: current.basis,
      requestId: current.requestId,
      reply: FullReply.settled(message),
    );
    state = state.copyWith(sessions: _buildProjectedSessions(_activeGrants));
  }

  /// Il numero dello stato in cui la sessione si trova. Vale soltanto a elenco
  /// intero: uno snapshot a metà racconta stati già passati.
  int _episodeOf(SessionView view, {required bool settled}) {
    final known = _episodes[view.sessionId];
    if (known != null && (!settled || known.$1 == view.state)) return known.$2;
    if (!settled) return 0;
    _episodes[view.sessionId] = (view.state, ++_episodeCounter);
    return _episodeCounter;
  }

  /// I testi di una sessione sostituiscono i precedenti. Una domanda nuova
  /// prende un numero, che resta suo quando l'hub la rimanda dopo una
  /// riapertura: le notifiche la contano una volta sola.
  void _applySessionText(SessionText text) {
    final id = text.sessionId;
    final previous = _sessionTexts[id];
    _sessionTexts[id] = text;
    if (text.questions.isEmpty) {
      _askedQuestions.remove(id);
    } else if (!_askedQuestions.containsKey(id) ||
        (previous != null &&
            !listEquals(previous.questions, text.questions))) {
      _askedQuestions[id] = ++_questionCounter;
    }
  }

  /// Toglie dall'elenco ciò che è scaduto. Lo chiede la schermata finché è
  /// aperta: da chiusa non c'è nulla da aggiornare.
  void refreshExpired() {
    final at = _listChangesAt;
    if (at != null && at <= _nowMs()) _refreshList();
  }

  /// Ricostruisce l'elenco senza un messaggio del computer: è passato del
  /// tempo, o la persona ha visto una risposta.
  void _refreshList() {
    if (_disposed) return;
    state = state.copyWith(sessions: _buildProjectedSessions(_activeGrants));
    _syncSelection();
  }

  /// Segna quando una sessione senza processo vivo esce dall'elenco: subito se
  /// lo era già all'apertura, più tardi se finisce mentre la si guarda.
  void _noteLiveness(SessionView view, int nowMs, {required bool live}) {
    final unknown = view.state == ProtocolSessionState.unknown;
    if (!unknown &&
        view.ended == null &&
        view.state != ProtocolSessionState.offline) {
      _goneFromListAt.remove(view.sessionId);
      return;
    }
    final Duration stays = live
        ? goneFromListAfter
        : unknown
            ? unknownGrace
            : Duration.zero;
    _goneFromListAt.putIfAbsent(
      view.sessionId,
      () => nowMs + stays.inMilliseconds,
    );
  }

  Future<void> _loadRepliesSeen() async {
    final stored = await ref.read(repliesSeenStoreProvider).load();
    if (_disposed || stored.isEmpty) return;
    _repliesSeen = <String, int>{...stored, ..._repliesSeen};
    _refreshList();
  }

  // --- I messaggi in attesa (AD-107) -----------------------------------------

  Future<void> _loadOutbox() async {
    final stored = await ref.read(outboxStoreProvider).load();
    if (_disposed || stored.isEmpty) return;
    final known = <String>{for (final it in _outbox) it.commandId};
    _setOutbox(<QueuedText>[
      for (final it in stored)
        if (!known.contains(it.commandId)) it,
      ..._outbox,
    ]);
    _drainOutbox();
  }

  Future<void> _loadHanded() async {
    final stored = await ref.read(outboxStoreProvider).loadHanded();
    if (_disposed || stored.isEmpty) return;
    _handed = <String, SentText>{...stored, ..._handed};
    _reread.addAll(stored.keys);
    state = state.copyWith(
      sent: <String, SentText>{...stored, ...state.sent},
    );
    // Il computer può aver già detto che fine ha fatto.
    for (final id in stored.keys) {
      if (_sessionTexts[id] case final text?) _noteHanded(text);
    }
  }

  void _setHanded(Map<String, SentText> next) {
    _handed = next;
    unawaited(
      ref.read(outboxStoreProvider).saveHanded(next).catchError((Object _) {}),
    );
  }

  /// Un messaggio che attende sul computer si tiene finché non si sa se è
  /// partito; quando l'agente lo ha preso non serve più.
  void _noteHanded(SessionText text) {
    final id = text.sessionId;
    final kept = _handed[id];
    if (text.queued == null) {
      if (kept == null) return;
      _setHanded(<String, SentText>{..._handed}..remove(id));
      // Partito ad app chiusa: si legge già nella conversazione.
      if (_reread.remove(id) && identical(state.sent[id], kept)) {
        state = state.copyWith(
          sent: <String, SentText>{...state.sent}..remove(id),
        );
      }
      return;
    }
    final sent = state.sent[id];
    if (sent == null || identical(sent, kept)) return;
    _setHanded(<String, SentText>{..._handed, id: sent});
  }

  /// Rimette nel campo un messaggio che non è partito, dopo ciò che vi si sta
  /// già scrivendo.
  void recoverLost(String sessionId) {
    final sent = state.sent[sessionId];
    if (sent == null) return;
    buzz();
    final draft = (state.drafts[sessionId] ?? '').trimRight();
    state = state.copyWith(
      sent: <String, SentText>{...state.sent}..remove(sessionId),
    );
    if (_handed.containsKey(sessionId)) {
      _setHanded(<String, SentText>{..._handed}..remove(sessionId));
    }
    updateDraft(sessionId, draft.isEmpty ? sent.text : '$draft\n${sent.text}');
  }

  void _setOutbox(List<QueuedText> next) {
    _outbox = List<QueuedText>.unmodifiable(next);
    // Se la custodia non risponde, valgono fino alla chiusura dell'app.
    unawaited(
      ref.read(outboxStoreProvider).save(_outbox).catchError((Object _) {}),
    );
    _publishOutbox();
  }

  void _publishOutbox() {
    final waiting = <QueuedText>[
      for (final it in _outbox)
        if (!_streamOpen || !_pendingCommands.containsKey(it.commandId)) it,
    ];
    if (!listEquals(waiting, state.outbox)) {
      state = state.copyWith(outbox: waiting);
    }
  }

  QueuedText? _queued(String commandId) =>
      _outbox.where((it) => it.commandId == commandId).firstOrNull;

  void _replaceQueued(QueuedText entry) => _setOutbox(<QueuedText>[
    for (final it in _outbox) it.commandId == entry.commandId ? entry : it,
  ]);

  void _dropQueued(String commandId) {
    _asking.remove(commandId);
    if (_queued(commandId) == null) return;
    _setOutbox(<QueuedText>[
      for (final it in _outbox)
        if (it.commandId != commandId) it,
    ]);
  }

  void _clearOutbox() {
    _lapsed.clear();
    _asking.clear();
    _queueable.clear();
    if (_outbox.isNotEmpty) _setOutbox(const <QueuedText>[]);
    _setHanded(const <String, SentText>{});
  }

  /// Annulla un messaggio che attende: torna nel campo, se lì non si sta già
  /// scrivendo altro. Uno già mandato no: il computer può averlo preso.
  void cancelQueued(String commandId) {
    final entry = _queued(commandId);
    if (entry == null || entry.triedUntilMs != null) return;
    buzz();
    _dropQueued(commandId);
    _giveBack(entry.sessionId, entry.text);
  }

  void _giveBack(String sessionId, String text) {
    if ((state.drafts[sessionId] ?? '').trim().isEmpty) {
      updateDraft(sessionId, text);
    }
  }

  QueuedText _toQueue(Session session, String text, {int? triedUntilMs}) =>
      QueuedText(
        commandId: _newCommandId(),
        sessionId: session.id,
        conversationId: session.view?.conversation?.conversationId,
        text: text,
        atMs: _nowMs(),
        suggested: session.suggestion != null,
        hadTexts: session.hasTexts,
        triedUntilMs: triedUntilMs,
      );

  /// Manda ciò che può partire: di ogni sessione il più vecchio, e soltanto se
  /// adesso sarebbe letto come quando la persona l'ha scritto.
  void _drainOutbox() {
    if (_disposed) return;
    final now = _nowMs();
    final old = _outbox.where((it) => it.expiredAt(now)).toList();
    if (old.isNotEmpty) {
      _setOutbox(<QueuedText>[
        for (final it in _outbox)
          if (!it.expiredAt(now)) it,
      ]);
      _lapsed.addAll(old);
    }
    if (!_streamOpen || _accumulatingSnapshot) return;
    _sayLapsed();
    final seen = <String>{};
    for (var entry in _outbox) {
      entry = _retarget(entry);
      if (!seen.add(entry.sessionId)) continue;
      if (_pendingCommands.containsKey(entry.commandId)) continue;
      if (entry.triedUntilMs case final until?) {
        _askAbout(entry, until);
        continue;
      }
      final session = _sessionOf(entry.sessionId);
      if (session == null ||
          !session.canReply ||
          session.textUse != TextUse.instruct ||
          (session.suggestion != null) != entry.suggested ||
          entry.hadTexts && !session.hasTexts ||
          _sending.contains(session.id) ||
          _pendingCommands.values.any(
            (it) => it.sessionId == session.id && !_hasExpired(it),
          )) {
        continue;
      }
      unawaited(_sendQueued(session, entry));
    }
  }

  /// Il computer ripartito dà un nome nuovo alla sessione della stessa chat.
  QueuedText _retarget(QueuedText entry) {
    final view = _sessionViews[entry.sessionId];
    if (entry.conversationId == null ||
        view != null && view.state != ProtocolSessionState.unknown) {
      return entry;
    }
    final now = _sessionViews.values
        .where(
          (it) =>
              it.state != ProtocolSessionState.unknown &&
              it.conversation?.conversationId == entry.conversationId,
        )
        .firstOrNull;
    if (now == null) return entry;
    final moved = entry.forSession(now.sessionId);
    _replaceQueued(moved);
    return moved;
  }

  CommandSubmitMessage _submitOf(QueuedText entry, int expiresAtMs) {
    _nextMessageCounter += 1;
    return CommandSubmitMessage(
      envelope: Envelope(
        surface: ApiSurface.controller,
        version: ProtocolVersion.v1_0,
        id: 'client.submit.$_nextMessageCounter',
        type: ProtocolMessageType.commandSubmit.wireName,
      ),
      commandId: entry.commandId,
      sessionId: entry.sessionId,
      expiresAtUnixMs: expiresAtMs,
      command: InstructCommand(text: entry.text, confirmed: true),
    );
  }

  /// Era già stato mandato: prima di rimandarlo si chiede se è arrivato.
  void _askAbout(QueuedText entry, int until) {
    if (!_asking.add(entry.commandId)) return;
    _commandToSession[entry.commandId] = entry.sessionId;
    _pendingCommands[entry.commandId] = _submitOf(entry, until);
    _publishOutbox();
    unawaited(_sendLookup(entry.commandId));
  }

  Future<void> _sendQueued(Session session, QueuedText entry) async {
    _sending.add(session.id);
    try {
      if (entry.suggested) {
        // Un suggerimento non si rimanda mai: da qui in poi non attende più.
        _dropQueued(entry.commandId);
      } else {
        _replaceQueued(
          entry.tried(_nowMs() + commandTimeToLive.inMilliseconds),
        );
      }
      final sent = await _submitCommand(
        sessionId: session.id,
        body: InstructCommand(text: entry.text, confirmed: true),
        suggestedTo: entry.suggested ? sessionAgentName(session) : null,
        commandId: entry.commandId,
      );
      if (_disposed) return;
      if (sent) {
        _afterSending(session.id, entry.text);
      } else {
        _giveBack(session.id, entry.text);
      }
    } finally {
      _sending.remove(session.id);
    }
  }

  void _sayLapsed() {
    if (_lapsed.isEmpty) return;
    for (final entry in _lapsed) {
      final id = _retarget(entry).sessionId;
      _giveBack(id, entry.text);
      _noticesBySession[id] = CommandNotice(
        commandId: entry.commandId,
        state: CommandState.expired,
        message: expiredInOutboxMessage,
        isError: true,
      );
      _showGlobalToast(
        sessionId: id,
        text: expiredInOutboxMessage.title,
        isError: true,
      );
    }
    _lapsed.clear();
    state = state.copyWith(sessions: _buildProjectedSessions(state.grants));
  }

  // --- «Più tardi» -----------------------------------------------------------

  Future<void> _loadLater() async {
    final stored = await ref.read(laterStoreProvider).load();
    if (_disposed || stored.isEmpty) return;
    final oldest = _nowMs() - laterKept.inMilliseconds;
    _later = <String, Later>{
      for (final MapEntry(:key, :value) in stored.entries)
        if ((value.remindAtMs ?? value.setAtMs) > oldest) key: value,
      ..._later,
    };
    _laterChanged();
    _refreshList();
  }

  /// [_later] è cambiato: lo si salva e lo si pubblica, una volta sola anche
  /// se cambia mentre si ricostruisce l'elenco.
  void _laterChanged() {
    if (_laterDirty) return;
    _laterDirty = true;
    scheduleMicrotask(() {
      _laterDirty = false;
      if (_disposed) return;
      state = state.copyWith(later: Map<String, Later>.unmodifiable(_later));
      // Se la custodia non risponde, vale fino alla chiusura dell'app.
      unawaited(
        ref.read(laterStoreProvider).save(_later).catchError((Object _) {}),
      );
    });
  }

  void _dropLater(String sessionId) {
    if (!_later.containsKey(sessionId)) return;
    _later = <String, Later>{..._later}..remove(sessionId);
    _laterChanged();
  }

  /// Il lavoro messo da parte che adesso chiede [ask], se lo è ancora.
  Later? _setAside(
    String sessionId, {
    required String? ask,
    required String? digest,
    required SessionText? texts,
    required bool live,
  }) {
    final later = _later[sessionId];
    if (later == null) return null;
    // Senza lo stream l'elenco può essere a metà: non si decide nulla.
    if (live) {
      final still = stillLater(
        later,
        ask: ask,
        digest: digest,
        hasTexts: texts != null,
        activeAtMs: texts?.activeAtUnixMs,
      );
      if (still == null) {
        _dropLater(sessionId);
        return null;
      }
      if (still != later) {
        _later = <String, Later>{..._later, sessionId: still};
        _laterChanged();
      }
    }
    if (ask == null) return null;
    if (!later.dueAt(_nowMs())) return later;
    if (live && later.remindAtMs! > _openedAtMs && _rung.add(later.setAtMs)) {
      scheduleMicrotask(() => _sayBack(sessionId));
    }
    return null;
  }

  /// Il promemoria è suonato con l'app aperta: lo si dice anche qui.
  void _sayBack(String sessionId) {
    if (_disposed) return;
    final session = _sessionOf(sessionId);
    if (session == null || !session.needsPerson) return;
    _showGlobalToast(
      sessionId: sessionId,
      text: (l10n) => l10n.agentWaits(session.sessionName),
    );
  }

  /// Mette da parte un lavoro che aspetta, fino a [until] se c'è. È solo sul
  /// telefono: all'agente non arriva nulla. Dalla sua pagina si passa al
  /// prossimo che aspetta.
  void setAside(String sessionId, {DateTime? until}) {
    buzz();
    final session = _sessionOf(sessionId);
    if (session == null || !session.asks) {
      _openSheet(null, refreshCatalog: false);
      return;
    }
    final now = _nowMs();
    final used = <int>{for (final later in _later.values) later.slot};
    var slot = firstReminderSlot;
    while (used.contains(slot)) {
      slot += 1;
    }
    final at = until?.millisecondsSinceEpoch;
    final ask = _askOf(session);
    _later = <String, Later>{
      ..._later,
      sessionId: Later(
        setAtMs: now,
        slot: slot,
        ask: ask,
        digest: _digestOf(sessionId, ask),
        remindAtMs: at,
        activeAtMs: _sessionTexts[sessionId]?.activeAtUnixMs,
      ),
    };
    _laterChanged();
    if (_selection.chosen == sessionId) {
      _selection = SelectionMemory(known: _selection.known);
    }
    final from = switch (state.sheet) {
      final DetailSheet open => open,
      RemindSheet(:final returnTo) => returnTo,
      _ => null,
    };
    _refreshList();
    final SheetState? next;
    if (from?.id == sessionId) {
      final waiting = state.visible.where(waitsHere).firstOrNull;
      next = waiting == null ? null : DetailSheet(waiting.id);
    } else {
      next = from;
    }
    _openSheet(next, refreshCatalog: false);
    _showGlobalToast(
      sessionId: sessionId,
      text: (l10n) => at == null
          ? l10n.statusSetAside
          : reminderSaid(l10n, at, nowMs: now),
      action: at == null ? ToastAction.remind : ToastAction.none,
    );
  }

  /// Rimette in lista un lavoro messo da parte.
  void bringBack(String sessionId) {
    buzz();
    _dropLater(sessionId);
    _refreshList();
    _showGlobalToast(
      sessionId: sessionId,
      text: (l10n) => l10n.backWaiting,
      action: ToastAction.none,
    );
  }

  /// «Quando te lo ricordo?»
  void askWhen(String sessionId) {
    if (!(_sessionOf(sessionId)?.asks ?? false)) return;
    buzz();
    _openSheet(
      RemindSheet(
        sessionId,
        returnTo: switch (state.sheet) {
          final DetailSheet open => open,
          _ => null,
        },
      ),
      refreshCatalog: false,
    );
  }

  /// Le modalità fra cui scegliere.
  void askMode(String sessionId) {
    if (!(_sessionOf(sessionId)?.canSetAutonomy ?? false)) return;
    buzz();
    _openSheet(
      ModeSheet(
        sessionId,
        returnTo: switch (state.sheet) {
          final DetailSheet open => open,
          _ => null,
        },
      ),
      refreshCatalog: false,
    );
  }

  /// I dettagli di un lavoro.
  void showInfo(String sessionId) => _openSheet(
    InfoSheet(
      sessionId,
      returnTo: switch (state.sheet) {
        final DetailSheet open => open,
        _ => null,
      },
    ),
    refreshCatalog: false,
  );

  /// Che cosa chiede una sessione adesso, come identificativo.
  static String? _askOf(Session session) => !session.asks
      ? null
      : session.request?.requestId ??
            session.awaiting.lastOrNull?.requestId ??
            'state.${session.stateEpisode}';

  /// L'impronta della richiesta [ask], se aspetta un messaggio: due permessi
  /// uguali sono invece due permessi.
  String? _digestOf(String sessionId, String? ask) =>
      switch (_requestsBySession[sessionId]?[ask]?.request) {
        final request? when request.kind == RequestKind.input =>
          request.action.digest,
        _ => null,
      };

  /// La pagina aperta si dà per vista soltanto con l'app davanti: a telefono in
  /// tasca non la guarda nessuno, e chi finisce deve poterlo dire.
  void _markOpenSeen() {
    if (!isForeground(ref.read(appLifecycleProvider))) return;
    if (state.sheet case DetailSheet(:final id)) _markReplySeen(id);
  }

  /// La persona ha aperto la sessione: la sua risposta, o il suo errore, non
  /// è più una novità.
  void _markReplySeen(String sessionId) {
    final texts = _sessionTexts[sessionId];
    final failed = (texts?.interrupted ?? false) ||
        _sessionViews[sessionId]?.state == ProtocolSessionState.error;
    final repliedAt =
        texts?.repliedAtUnixMs ?? (failed ? texts?.activeAtUnixMs : null);
    if (repliedAt == null || repliedAt <= (_repliesSeen[sessionId] ?? 0)) {
      return;
    }
    _saveSeen(sessionId, repliedAt);
  }

  void _saveSeen(String sessionId, int repliedAt) {
    final oldest = _nowMs() - repliedFreshness.inMilliseconds;
    _repliesSeen = <String, int>{
      for (final MapEntry(:key, :value) in _repliesSeen.entries)
        if (value > oldest) key: value,
      sessionId: repliedAt,
    };
    // Se la custodia non risponde, il segno vale fino alla chiusura dell'app.
    unawaited(
      ref.read(repliesSeenStoreProvider).save(_repliesSeen).catchError(
            (Object _) {},
          ),
    );
  }

  /// Lo stesso lavoro con un identificatore nuovo: la pagina aperta, la scelta
  /// e ciò che si è già visto lo seguono.
  void _keepTrackOf(SessionView view) {
    final execution = view.execution;
    if (execution == null) return;
    final work = (view.conversation, execution);
    final before = _idOfWork[work];
    final now = view.sessionId;
    if (before == now) return;
    if (before == null) {
      _idOfWork[work] = now;
      return;
    }
    // Quella di prima torna in uno snapshot, ma ignota: non ha preso il posto.
    if (view.state == ProtocolSessionState.unknown) return;
    _idOfWork[work] = now;
    if (_repliesSeen[before] case final seen?
        when seen > (_repliesSeen[now] ?? 0)) {
      _saveSeen(now, seen);
    }
    if (_later[before] case final later?) {
      // Il computer è ripartito, e ha ridato un nome anche a ciò che chiede.
      _later = <String, Later>{..._later, now: later.about(null)}
        ..remove(before);
      _laterChanged();
    }
    if (_renamed(_handed, before, now) case final handed?) {
      _setHanded(handed);
    }
    if (_outbox.any((it) => it.sessionId == before)) {
      _setOutbox(<QueuedText>[
        for (final it in _outbox)
          it.sessionId == before ? it.forSession(now) : it,
      ]);
    }
    if (_selection.chosen == before) {
      _selection = SelectionMemory(known: _selection.known, chosen: now);
    }
    final open = switch (state.sheet) {
      DetailSheet(:final id) => id == before,
      _ => false,
    };
    state = state.copyWith(
      sheet: open ? DetailSheet(now) : null,
      selectedId: state.selectedId == before ? now : null,
      drafts: _renamed(state.drafts, before, now),
      sent: _renamed(state.sent, before, now),
    );
  }

  /// [all] con ciò che era di [before] sotto [now]; `null` se non c'è nulla.
  static Map<String, T>? _renamed<T>(
    Map<String, T> all,
    String before,
    String now,
  ) {
    final value = all[before];
    if (value == null) return null;
    return Map<String, T>.unmodifiable(<String, T>{
      for (final MapEntry(:key, value: other) in all.entries)
        if (key != before) key: other,
      now: value,
    });
  }

  /// Proietta un documento `sessionUpdate` o `requestUpdate` deduplicando
  /// sull'`id` dell'envelope (che coincide con `event_id` dello stream, M2.2/D9).
  bool _projectStreamDocument(
    ProtocolMessage document, {
    required bool fromLiveDelivery,
  }) {
    final eventId = document.envelope.id;
    if (!_seenEventIds.add(eventId)) {
      state = state.copyWith(deduplicatedCount: state.deduplicatedCount + 1);
      return false;
    }

    final receivedAt = _nowMs();
    final happenedAt = fromLiveDelivery ? receivedAt : null;
    if (document is SessionUpdateMessage) {
      final view = document.session;
      final previous = _sessionViews[view.sessionId];
      _sessionViews[view.sessionId] = view;
      if (previous == null) _sendLooks();
      _keepTrackOf(view);
      _noteLiveness(view, receivedAt, live: fromLiveDelivery);
      _sessionSeenAt[view.sessionId] = receivedAt;
      if (fromLiveDelivery) _sessionMovedAt[view.sessionId] = receivedAt;
      // Una sessione nata da un avvio si apre quando compare nello stream,
      // dal vivo o in uno snapshot (C4).
      if (_sessionsToReveal.remove(view.sessionId)) {
        _revealStartedSession(view.sessionId);
      }
      final timeline = _timelinesBySession.putIfAbsent(
        view.sessionId,
        () => <TimelineItem>[],
      );
      if (previous == null) {
        timeline.add(
          TimelineItem(
            atMs: happenedAt,
            kind: view.state == ProtocolSessionState.error
                ? TimelineItemKind.error
                : TimelineItemKind.agent,
            text: _describeSessionViewTransition(view),
          ),
        );
      } else if (previous.state != view.state ||
          previous.revision != view.revision) {
        timeline.add(
          TimelineItem(
            atMs: happenedAt,
            kind: view.state == ProtocolSessionState.error
                ? TimelineItemKind.error
                : (view.state == ProtocolSessionState.completed
                    ? TimelineItemKind.result
                    : TimelineItemKind.agent),
            text: _describeSessionViewTransition(view),
          ),
        );
      }
      return true;
    }

    if (document is RequestUpdateMessage) {
      final sessionId = document.request.sessionId;
      _sessionSeenAt[sessionId] = receivedAt;
      if (fromLiveDelivery) _sessionMovedAt[sessionId] = receivedAt;
      final sessionRequests = _requestsBySession.putIfAbsent(
        sessionId,
        () => <String, RequestUpdateMessage>{},
      );
      final prevReq = sessionRequests[document.request.requestId];
      sessionRequests[document.request.requestId] = document;

      final timeline = _timelinesBySession.putIfAbsent(
        sessionId,
        () => <TimelineItem>[],
      );
      if (prevReq == null || prevReq.state != document.state) {
        timeline.add(
          TimelineItem(
            atMs: happenedAt,
            kind: _timelineKindForRequestState(document.state),
            text: _describeRequestTransition(document),
          ),
        );
      }

      return true;
    }

    return false;
  }

  /// Una richiesta nuova chiude ciò che è andato bene prima: «Consegnata»
  /// accanto a lei sembrerebbe la sua risposta. Gli errori restano.
  void _dropOldNotice(RequestUpdateMessage update) {
    if (update.state != RequestState.pending) return;
    final RequestDescriptor(:sessionId, :requestId) = update.request;
    final notice = _noticesBySession[sessionId];
    if (notice == null || notice.isError || notice.isUncertain) return;
    final known = state.sessions.any(
      (s) =>
          s.id == sessionId && s.awaiting.any((r) => r.requestId == requestId),
    );
    if (!known) _noticesBySession.remove(sessionId);
  }

  /// L'esito di un comando `dispatched` arriva dopo la sua ricevuta: quando la
  /// richiesta si chiude, si chiede com'è finita (AD-078).
  void _askLateOutcome(RequestUpdateMessage update) {
    if (update.state == RequestState.pending ||
        update.state == RequestState.decided) {
      return;
    }
    for (final MapEntry(key: commandId, value: submit)
        in _pendingCommands.entries) {
      final requestId = switch (submit.command) {
        ApproveCommand(:final requestId) ||
        ApproveAlwaysCommand(:final requestId) ||
        ApproveReadCommand(:final requestId) ||
        RejectCommand(:final requestId) ||
        ReplyCommand(:final requestId) ||
        AnswerCommand(:final requestId) =>
          requestId,
        InstructCommand() ||
        TakeOverCommand() ||
        StopCommand() ||
        SetAutonomyCommand() ||
        WithdrawCommand() ||
        LeaveUnansweredCommand() ||
        AwaitAnswerCommand() => null,
      };
      final notice = _noticesBySession[submit.sessionId];
      if (submit.sessionId == update.request.sessionId &&
          requestId == update.request.requestId &&
          notice?.commandId == commandId &&
          notice?.state == CommandState.dispatched) {
        unawaited(_sendLookup(commandId));
      }
    }
  }

  void _applyCommandReceipt(
    CommandReceiptBody receipt,
    ControllerGrantConfig activeGrants,
  ) {
    _dropQueued(receipt.commandId);
    _unheard.remove(receipt.commandId);
    final sessionId = _commandToSession[receipt.commandId];
    final suggestedTo = _suggestions[receipt.commandId];
    final command = _pendingCommands[receipt.commandId]?.command;
    final view = _sessionViews[sessionId];
    final withdrawn = command is WithdrawCommand && view != null
        ? withdrawReceiptMessage(
            receipt,
            sessionProductDisplayName(view.productId),
          )
        : null;
    final notPassed = command is TakeOverCommand &&
        (receipt.state == CommandState.failed ||
            receipt.state == CommandState.rejected &&
                receipt.error?.code == ProtocolErrorCode.targetUnavailable);
    final noMode = modeStopped(receipt);
    final target = _sessionOf(sessionId ?? '');
    final message = noMode
        ? modeStoppedMessage(
            choosesHere: target?.canSetAutonomy ?? false,
            // Anche l'accesso completo del computer si ferma qui (AD-131).
            fullAccessOf: fullAccess(receipt) && target != null
                ? sessionAgentName(target)
                : null,
          )
        : withdrawn ?? (notPassed && !needsSignIn(receipt.error) ? notPassedMessage : suggestedTo != null
        ? suggestionReceiptMessage(receipt, suggestedTo)
        : decisionReceiptMessage(
            receipt,
            said: switch (command) {
              AnswerCommand() ||
              InstructCommand() ||
              TakeOverCommand() ||
              StopCommand() => true,
              _ => false,
            },
            productId: view?.productId,
            busy: command is InstructCommand &&
                    view?.state == ProtocolSessionState.working
                ? sessionProductDisplayName(view!.productId)
                : null,
            // Chi accoda i messaggi divide la chat con il computer.
            instructed: command is InstructCommand &&
                    view != null &&
                    !view.hasCapability('queueInstructions')
                ? sessionProductDisplayName(view.productId)
                : null,
          ));
    final isUncertain = receipt.state == CommandState.outcomeUnknown &&
        (suggestedTo != null || !decisionReachedAgent(receipt));
    // Q21/C3: `alreadyResolved` è una spiegazione (la prima decisione valida
    // vince), non un errore del comando.
    final alreadyResolved = command is WithdrawCommand
        ? alreadyTaken(receipt)
        : receipt.error?.code == ProtocolErrorCode.alreadyResolved;
    final isError = !alreadyResolved &&
        (receipt.state == CommandState.rejected ||
            receipt.state == CommandState.failed ||
            receipt.state == CommandState.expired);
    // `CommandState.isTerminal` esclude `cancelled`, ma il contratto lo
    // descrive come annullamento confermato: per il reinvio è finale.
    // `outcomeUnknown` è terminale per contratto e non si ritenta: l'esito
    // resta incerto e nessun esito viene inventato.
    final isFinal = switch (receipt.state) {
      CommandState.submitted ||
      CommandState.accepted ||
      CommandState.dispatched =>
        false,
      _ => true,
    };
    // Già dichiarato incerto: soltanto un esito vero lo cambia.
    if (suggestedTo != null &&
        !isFinal &&
        !_pendingCommands.containsKey(receipt.commandId)) {
      return;
    }
    if (isFinal) {
      _dropSuggestion(receipt.commandId);
      _lateTimers.remove(receipt.commandId)?.cancel();
    } else if (receipt.state == CommandState.dispatched &&
        suggestedTo == null) {
      if (_lateTimers.containsKey(receipt.commandId)) return;
      if (command is InstructCommand ||
          command is TakeOverCommand ||
          command is StopCommand) {
        _followLate(receipt.commandId);
      }
    }
    if (receipt.error?.code == ProtocolErrorCode.confirmationRequired) {
      if (_pendingCommands[receipt.commandId]?.command
          case ApproveCommand(:final requestId)) {
        _wantsEveryStep.add(requestId);
      }
    }
    if (isFinal) {
      _pendingCommands.remove(receipt.commandId);
    }
    // Rifiutato, il testo è ancora della persona.
    final returns = command is InstructCommand && isError;

    final notice = CommandNotice(
      commandId: receipt.commandId,
      state: receipt.state,
      message: message,
      errorCode: receipt.error?.code,
      isUncertain: isUncertain,
      isError: isError,
      modeUnreadable: noMode,
    );

    if (sessionId != null) {
      // Ciò che non è partito torna nel campo.
      if (notPassed ||
          returns ||
          command is WithdrawCommand &&
              receipt.state == CommandState.succeeded) {
        _takeBack(
          sessionId,
          text: command is InstructCommand ? command.text : null,
        );
      }
      // Una modalità cambiata si legge dove sta: detta qui sembrerebbe una
      // risposta al permesso ancora aperto.
      final leaves =
          command is LeaveUnansweredCommand || command is AwaitAnswerCommand;
      if ((command is SetAutonomyCommand || leaves) &&
          !isError &&
          !isUncertain) {
        _noticesBySession.remove(sessionId);
      } else {
        _noticesBySession[sessionId] = notice;
      }
      final receivedAt = _nowMs();
      _sessionSeenAt[sessionId] = receivedAt;
      final timeline = _timelinesBySession.putIfAbsent(
        sessionId,
        () => <TimelineItem>[],
      );
      // Di una domanda lasciata all'agente non è arrivato nulla.
      if (!leaves) {
        timeline.add(
          TimelineItem(
            atMs: receivedAt,
            kind: isError
                ? TimelineItemKind.error
                : (receipt.state == CommandState.succeeded
                    ? TimelineItemKind.result
                    : TimelineItemKind.action),
            // La cronologia porta il titolo; cosa fare e il codice tecnico
            // stanno nella scheda della ricevuta.
            text: message.title,
          ),
        );
      }
    }

    state = state.copyWith(
      sessions: _buildProjectedSessions(activeGrants),
    );

    if (isError || isUncertain) {
      _showGlobalToast(
        sessionId: sessionId ??
            (state.sessions.isNotEmpty ? state.sessions.first.id : ''),
        text: message.title,
        isError: true,
      );
    } else if (receipt.state == CommandState.succeeded && sessionId != null) {
      if (command is LeaveUnansweredCommand) _sayLeft(sessionId);
      if (command is AwaitAnswerCommand) {
        _showGlobalToast(
          sessionId: sessionId,
          text: (l10n) => l10n.backWaiting,
          action: ToastAction.none,
        );
      }
    }
  }

  /// Una domanda non avrà risposta: dalla sua pagina si passa al prossimo che
  /// aspetta, come con «Più tardi».
  void _sayLeft(String sessionId) {
    if (state.sheet case DetailSheet(:final id) when id == sessionId) {
      final next = state.visible
          .where((s) => s.id != sessionId && waitsHere(s))
          .firstOrNull;
      _openSheet(
        next == null ? null : DetailSheet(next.id),
        refreshCatalog: false,
      );
    }
    _showGlobalToast(
      sessionId: sessionId,
      text: (l10n) => l10n.leftUnanswered,
      action: ToastAction.undoLeave,
    );
  }

  /// Cambia lo stato del collegamento e riporta le decisioni delle sessioni
  /// alla condizione nuova dello stream: i tasti si spengono appena lo stream
  /// non è più aperto e tornano quando lo è.
  void _setConnection(
    ConnectionLifecycleState next, {
    bool project = true,
    bool clearSessions = false,
  }) {
    state = state.copyWith(
      connectionState: next,
      sessions: clearSessions
          ? const <Session>[]
          : (project ? _buildProjectedSessions(_activeGrants, asOf: next) : null),
    );
    _publishOutbox();
    _syncGrantsProbe();
  }

  /// [asOf] è lo stato del collegamento per cui si proietta: chi cambia lo
  /// stato e l'elenco nella stessa mossa lo passa, perché lo stream risulta
  /// aperto (o chiuso) già per le sessioni che sta per mostrare.
  List<Session> _buildProjectedSessions(
    ControllerGrantConfig activeGrants, {
    ConnectionLifecycleState? asOf,
  }) {
    final result = <Session>[];

    // Le decisioni viaggiano soltanto a stream aperto: finché non lo è, i
    // tasti restano spenti con il loro motivo invece di rifiutare al tocco.
    final lifecycle = asOf ?? state.connectionState;
    final live = !_disposed &&
        _transport.isConnected &&
        lifecycle == ConnectionLifecycleState.streaming;
    final retrying = switch (lifecycle) {
      ConnectionLifecycleState.connecting ||
      ConnectionLifecycleState.syncingSnapshot ||
      ConnectionLifecycleState.resyncing ||
      ConnectionLifecycleState.reconnecting =>
        true,
      _ => false,
    };
    final computer = _computerName();
    UnavailableReason pausedReason() =>
        decisionsPausedReason(computer: computer, retrying: retrying);

    final now = _nowMs();
    int? nextChange;
    void changesAt(int at) {
      if (at > now && (nextChange == null || at < nextChange!)) nextChange = at;
    }

    // Una sessione che il computer ha ritrovato dopo un riavvio ha una vista
    // nuova: quella di prima, ignota, è la stessa esecuzione.
    final alive = <(OpaqueConversationRef?, OpaqueExecutionRef)>{
      for (final view in _sessionViews.values)
        if (view.state != ProtocolSessionState.unknown)
          if (view.execution case final execution?)
            (view.conversation, execution),
    };
    for (final view in _sessionViews.values) {
      final gone = _goneFromListAt[view.sessionId];
      // Chi fa o chiede qualcosa è vivo, anche se il computer non sa dirne lo
      // stato: quando il processo si perde, il computer toglie le due cose.
      final doing = _sessionTexts[view.sessionId];
      final speaks = view.ended == null &&
          (doing?.activity != null || (doing?.questions.isNotEmpty ?? false));
      if (gone != null && !speaks) {
        final twin = view.state == ProtocolSessionState.unknown &&
            view.execution != null &&
            alive.contains((view.conversation, view.execution!));
        if (twin || gone <= now) continue;
        changesAt(gone);
      }
      // Un lavoro interrotto a metà si è fermato, e aspetta la persona: non è
      // in pausa perché l'ha voluto qualcuno.
      final interrupted = view.state == ProtocolSessionState.paused &&
          (_sessionTexts[view.sessionId]?.interrupted ?? false);
      final visualStatus = interrupted
          ? Status.error
          : mapProtocolStateToVisualStatus(view.state);
      final agentId = mapProductIdToAgentId(view.productId);
      final sessionRequests = _requestsBySession[view.sessionId];

      RequestUpdateMessage? activeApproval;
      RequestUpdateMessage? activeInput;
      RequestUpdateMessage? latestRequest;
      final awaiting = <AwaitingRequest>[];

      if (sessionRequests != null && sessionRequests.isNotEmpty) {
        for (final req in sessionRequests.values) {
          if (latestRequest == null ||
              req.revision >= latestRequest.revision) {
            latestRequest = req;
          }
          if (req.state.isDecidable) {
            awaiting.add(
              AwaitingRequest(
                requestId: req.request.requestId,
                sessionId: view.sessionId,
                kind: req.request.kind,
              ),
            );
            if (req.request.kind == RequestKind.approval) {
              activeApproval = req;
            } else if (req.request.kind == RequestKind.input) {
              activeInput = req;
            }
          }
        }
      }

      // Una domanda non è una richiesta del contratto, ma aspetta la persona
      // come una richiesta: di lei le notifiche sanno solo che c'è.
      final texts = _sessionTexts[view.sessionId];
      final questions = texts?.questions ?? const <SessionQuestion>[];
      final left =
          visualStatus == Status.input && (texts?.unanswered ?? false);
      final repliedAt = texts?.repliedAtUnixMs;
      final background = texts?.background ?? const SessionBackground();
      final fresh = repliedAt != null &&
          visualStatus == Status.completed &&
          // Finché ha lavori in corso non ha finito.
          background.jobs == 0 &&
          repliedAt > (_repliesSeen[view.sessionId] ?? 0) &&
          repliedAt + repliedFreshness.inMilliseconds > now;
      if (fresh) changesAt(repliedAt + repliedFreshness.inMilliseconds);
      // Un orologio avanti non promette il futuro.
      final activeAt = switch (texts?.activeAtUnixMs) {
        final at? => at < now ? at : now,
        null => null,
      };
      final recentUntil =
          activeAt == null ? 0 : activeAt + repliedFreshness.inMilliseconds;
      changesAt(recentUntil);
      final failedAt = visualStatus == Status.error ? activeAt : null;
      final oldFailure = failedAt != null &&
          (failedAt <= (_repliesSeen[view.sessionId] ?? 0) ||
              failedAt + repliedFreshness.inMilliseconds <= now);
      if (failedAt != null && !oldFailure) {
        changesAt(failedAt + repliedFreshness.inMilliseconds);
      }
      final asked = _askedQuestions[view.sessionId];
      if (asked != null &&
          activeInput == null &&
          view.state == ProtocolSessionState.input) {
        awaiting.add(
          AwaitingRequest(
            requestId: 'question.$asked',
            sessionId: view.sessionId,
            kind: RequestKind.input,
          ),
        );
      }

      // Una domanda lasciata non chiama nessuno.
      if (left) awaiting.clear();

      final approvalAllowed = canDecideApproval(
        view: view,
        activeRequest: activeApproval,
        grants: activeGrants,
      );
      final suggestion = texts?.suggestion;
      final use = textUseOf(
        view: view,
        activeInput: activeInput,
        questionRequestId: texts?.questionRequestId,
        asked: activeApproval != null || questions.isNotEmpty,
        suggestion: _suggesting(view.sessionId)
            ? const SuggestionStatus(ready: false)
            : suggestion,
        queued: texts?.queued == QueuedInstruction.waiting,
        passage: texts?.passage,
        grants: activeGrants,
      );
      final replyAllowed = use != null;
      if (live) {
        final takes = canQueueText(
          view: view,
          asked: activeInput != null ||
              activeApproval != null ||
              questions.isNotEmpty,
          passage: texts?.passage,
          grants: activeGrants,
        );
        takes
            ? _queueable.add(view.sessionId)
            : _queueable.remove(view.sessionId);
      }
      // Senza collegamento si scrive lo stesso, dove si poteva: il messaggio
      // attende qui (AD-107).
      final waits = !live && _queueable.contains(view.sessionId);

      final approveEnabled = approvalAllowed && live;
      final replyEnabled = replyAllowed && live;

      UnavailableReason? approveUnavailable =
          activeApproval != null && !approvalAllowed
              ? explainActionUnavailable(
                  view: view,
                  capability: 'decideApproval',
                  kind: RequestKind.approval,
                  risk: activeApproval.request.risk,
                  grants: activeGrants,
                )
              : (!view.hasCapability('decideApproval')
                    ? explainActionUnavailable(
                        view: view,
                        capability: 'decideApproval',
                        kind: RequestKind.approval,
                        risk: null,
                        grants: activeGrants,
                      )
                    : null);
      // Senza collegamento i permessi del telefono non si conoscono: il motivo
      // è il collegamento, non un permesso che manca.
      if (!live &&
          (approveUnavailable?.missingPermission ?? activeApproval != null)) {
        approveUnavailable = pausedReason();
      }

      UnavailableReason? replyUnavailable = !replyAllowed
          ? _whyNoText(
              view,
              activeGrants,
              input: activeInput,
              approval: activeApproval != null,
              questions: texts,
            )
          : null;
      if (waits) {
        replyUnavailable = null;
      } else if (!live &&
          (replyUnavailable?.missingPermission ?? replyAllowed)) {
        replyUnavailable = pausedReason();
      }

      AgentRequest? uiRequest;
      if (activeApproval != null) {
        uiRequest = _toAgentRequest(
          activeApproval,
          texts?.requestTexts[activeApproval.request.requestId],
        );
      }

      String? question;
      if (activeInput != null) {
        question = activeInput.request.action.description;
        // Se la richiesta di input è di classe high, teniamone i metadati in request
        // solo se non c'è una richiesta di approvazione, oppure gestiamola in submitReply.
      }

      // Il compito è quello che ha detto l'hub; senza, lo stato della
      // sessione parla al suo posto, nella lingua di quando lo si mostra.
      // Una richiesta di input chiusa non è un compito: direbbe che l'agente
      // aspetta anche mentre lavora.
      final task = switch (latestRequest?.request) {
        final request? when request.kind == RequestKind.approval =>
          shownAction(request.action.description),
        _ => '',
      };

      // L'ora dell'agente; un computer che non la dice lascia quella di
      // ricezione, che sta solo in memoria (TB-15).
      final seenAt = activeAt ?? _sessionSeenAt[view.sessionId];
      final asks = visualStatus == Status.approval ||
          visualStatus == Status.input && !left;
      final ask = asks
          ? activeApproval?.request.requestId ??
              awaiting.lastOrNull?.requestId ??
              'state.${_episodeOf(view, settled: live)}'
          : null;
      final setAside = _setAside(
        view.sessionId,
        ask: ask,
        digest: _digestOf(view.sessionId, ask),
        texts: texts,
        live: live,
      );
      if (setAside?.remindAtMs case final at?) changesAt(at);
      final timeline = List<TimelineItem>.unmodifiable(
        _timelinesBySession[view.sessionId] ?? const <TimelineItem>[],
      );

      final sentTo = _sentTo(view.sessionId, activeApproval ?? activeInput);

      result.add(
        Session(
          id: view.sessionId,
          agent: agentId,
          agentName: sessionProductDisplayName(view.productId),
          device: computer,
          project: projectLabel(view, state.projects),
          task: uiRequest != null || question != null ? '' : task,
          taskFallback: uiRequest != null || question != null || task.isNotEmpty
              ? null
              : _fallbackTaskLabel(view),
          status: visualStatus,
          updatedAtMs: seenAt,
          movedAtMs: activeAt ?? _sessionMovedAt[view.sessionId],
          request: uiRequest,
          question: question,
          timeline: timeline,
          view: view,
          canApprove: approveEnabled,
          canReply: replyEnabled || waits,
          textUse: waits ? TextUse.instruct : use,
          waitsForComputer: waits,
          questionRequestId: texts?.questionRequestId,
          requestSent: sentTo != null,
          sentAnswer: sentTo?.answer,
          suggestion: use == TextUse.takeOver ? null : suggestion,
          reopenToSee: texts?.reopenToSee ?? false,
          background: background,
          nextStep: texts?.nextStep,
          passage: texts?.passage,
          linked: texts?.linked,
          autonomy: texts?.autonomy,
          lasting: texts?.lasting,
          // Un messaggio che attende parte con la modalità con cui è stato
          // mandato (AD-123).
          canSetAutonomy: live &&
              texts?.queued != QueuedInstruction.waiting &&
              canSetAutonomyOf(view: view, grants: activeGrants),
          canStop: live && canStopSession(view: view, grants: activeGrants),
          approveUnavailableReason: approveUnavailable,
          replyUnavailableReason: replyUnavailable,
          lastCommandNotice: _noticesBySession[view.sessionId],
          awaiting: List<AwaitingRequest>.unmodifiable(awaiting),
          title: texts?.title,
          activity: texts?.activity,
          lastMessage: texts?.lastMessage,
          hasTexts: texts != null,
          fullReply: _full?.sessionId == view.sessionId ? _full?.reply : null,
          failure: texts?.failure,
          interrupted: interrupted,
          queued: texts?.queued,
          queuedFor: texts?.queuedFor,
          // Se chiede qualcosa qui, è quello.
          mayNeedYou: live &&
              (texts?.mayNeedYou ?? false) &&
              activeApproval == null &&
              activeInput == null &&
              questions.isEmpty,
          left: left,
          canLeave: live &&
              visualStatus == Status.input &&
              texts?.unanswered != null &&
              canLeaveOf(view: view, grants: activeGrants),
          canWithdraw: live &&
              texts?.queued == QueuedInstruction.waiting &&
              canWithdrawFrom(view: view, grants: activeGrants),
          stateEpisode: _episodeOf(view, settled: live),
          questions: questions,
          repliedAtMs: repliedAt,
          unseenReply: fresh,
          recent: recentUntil > now,
          oldFailure: oldFailure,
          setAside: setAside,
          reminded: asks && setAside == null &&
              (_later[view.sessionId]?.dueAt(now) ?? false),
        ),
      );
    }

    _listChangesAt = nextChange;
    return result;
  }

  /// A quale richiesta, e a quale sua revisione, rispondeva l'ultimo comando di
  /// una sessione.
  final Map<String, _Sent> _lastDecision = <String, _Sent>{};

  /// Che cosa si è già risposto da qui a [open], se l'esito non dice che non è
  /// arrivato.
  _Sent? _sentTo(String sessionId, RequestUpdateMessage? open) {
    final last = _lastDecision[sessionId];
    final notice = _noticesBySession[sessionId];
    if (open == null || last == null || notice == null) return null;
    final stands = last.requestId == open.request.requestId &&
        last.revision == open.revision &&
        last.commandId == notice.commandId &&
        !notice.isError &&
        !notice.isUncertain &&
        switch (notice.state) {
          CommandState.submitted ||
          CommandState.accepted ||
          CommandState.dispatched ||
          CommandState.succeeded => true,
          _ => false,
        };
    return stands ? last : null;
  }

  /// La richiesta a cui risponde [command]; `null` se non risponde a nessuna.
  _Sent? _sentWith(String sessionId, String commandId, CommandBody command) {
    final (String, int, String?)? of = switch (command) {
      ApproveCommand(:final requestId, :final requestRevision) ||
      ApproveReadCommand(:final requestId, :final requestRevision) ||
      ApproveAlwaysCommand(:final requestId, :final requestRevision) ||
      RejectCommand(:final requestId, :final requestRevision) => (
        requestId,
        requestRevision,
        null,
      ),
      ReplyCommand(:final requestId, :final requestRevision, :final text) => (
        requestId,
        requestRevision,
        text,
      ),
      AnswerCommand(:final requestId, :final requestRevision, :final answers) =>
        (
          requestId,
          requestRevision,
          switch (_sessionOf(sessionId)) {
            final s? when s.questions.length == answers.length => answersText(
              s.questions,
              answers,
            ),
            _ => null,
          },
        ),
      _ => null,
    };
    return of == null
        ? null
        : (
            commandId: commandId,
            requestId: of.$1,
            revision: of.$2,
            answer: of.$3,
          );
  }

  /// Perché adesso non si può mandare un testo alla sessione.
  UnavailableReason? _whyNoText(
    SessionView view,
    ControllerGrantConfig grants, {
    required RequestUpdateMessage? input,
    required bool approval,
    required SessionText? questions,
  }) {
    final passes =
        questions?.passage != null && view.hasCapability('takeOver');
    final instructs = passes || view.hasCapability('instruct');
    final suggests =
        instructs && !passes && questions?.suggestion != null;
    // Il permesso può essere aperto soltanto sul computer.
    if (instructs &&
        (approval ||
            (suggests || passes) && view.state == ProtocolSessionState.approval)) {
      return UnavailableReason.decideFirst;
    }
    final answerable = input != null &&
        input.request.requestId == questions?.questionRequestId;
    if ((questions?.questions.isNotEmpty ?? false) && !answerable) {
      return UnavailableReason.question;
    }
    if (suggests && input == null) {
      if (view.state
          case ProtocolSessionState.unknown || ProtocolSessionState.offline) {
        return UnavailableReason.sessionGone;
      }
      final agent = sessionProductDisplayName(view.productId);
      if (_suggesting(view.sessionId)) {
        return UnavailableReason.suggestOnItsWay(agent);
      }
      if (!questions!.suggestion!.ready) {
        return UnavailableReason.suggestLater(agent);
      }
    }
    if (questions?.queued == QueuedInstruction.waiting) {
      return UnavailableReason.queued(
        sessionProductDisplayName(view.productId),
        waitsFor: questions?.queuedFor,
        passage: questions?.passage,
      );
    }
    if (questions?.passage == Passage.followed) {
      return UnavailableReason.followed(agentAppName(view.productId));
    }
    if (instructs &&
        !suggests &&
        !passes &&
        input == null &&
        view.state == ProtocolSessionState.working &&
        !view.hasCapability('queueInstructions') &&
        grants.coversSession(view.sessionId, view.projectId) &&
        grants.allowsKind(RequestKind.input) &&
        grants.allowsRisk(RiskClass.high)) {
      return UnavailableReason.writeLater(
        sessionProductDisplayName(view.productId),
      );
    }
    final starts = input == null &&
        (instructs || view.unavailableReasonFor('instruct') != null) &&
        !view.hasCapability('reply');
    return explainActionUnavailable(
      view: view,
      capability: answerable
          ? 'answerQuestion'
          : starts
              ? (passes ? 'takeOver' : 'instruct')
              : 'reply',
      kind: RequestKind.input,
      risk: starts ? RiskClass.high : input?.request.risk,
      grants: grants,
    );
  }

  /// Un tocco basta soltanto per il rischio basso deciso dall'hub (AD-077);
  /// tutto il resto chiede conferma prolungata e sblocco. Ciò che dichiara
  /// l'agente non conta.
  bool _needsEveryStep(RequestDescriptor request) =>
      ref.read(appSettingsProvider).permissions ==
          PermissionConfirmation.always ||
      request.risk != RiskClass.low ||
      _wantsEveryStep.contains(request.requestId);

  AgentRequest _toAgentRequest(
    RequestUpdateMessage update,
    WholeText? whole,
  ) {
    final desc = update.request;
    return AgentRequest(
      title: shownAction(desc.action.description),
      why: desc.explanation,
      command: shownAction(desc.action.description),
      saysAll: saysAll(desc.action.description),
      whole: whole,
      sensitive: _needsEveryStep(desc),
      requestId: desc.requestId,
      revision: update.revision,
      actionDigest: desc.action.digest,
      kind: desc.kind,
      risk: desc.risk,
      riskBasis: desc.riskBasis,
      reportedRisk: desc.reportedRisk,
      state: update.state,
      expiresAtUnixMs: desc.expiresAtUnixMs,
    );
  }

  /// Cosa dire del compito quando l'hub non ne ha detto nessuna: lo stato
  /// della sessione, in parole.
  LocalizedText _fallbackTaskLabel(SessionView view) {
    return switch (view.state) {
      ProtocolSessionState.unknown => (l10n) => l10n.taskStateUnverifiable,
      ProtocolSessionState.offline => (l10n) => l10n.taskSessionUnreachable,
      ProtocolSessionState.completed => switch (view.ended) {
          CompletionReason.cancelled => (l10n) => l10n.taskSessionCancelled,
          CompletionReason.failed => (l10n) => l10n.taskSessionFailed,
          CompletionReason.completed ||
          CompletionReason.unknown ||
          null =>
            (l10n) => l10n.taskSessionEnded,
        },
      ProtocolSessionState.error => (l10n) => l10n.taskAgentReportedError,
      ProtocolSessionState.paused => (l10n) => l10n.taskSessionPaused,
      ProtocolSessionState.working => (l10n) => l10n.taskRunning,
      ProtocolSessionState.approval => (l10n) => l10n.taskAwaitingApproval,
      ProtocolSessionState.input => (l10n) => l10n.taskAwaitingReply,
    };
  }

  LocalizedText _describeSessionViewTransition(SessionView view) {
    return switch (view.state) {
      ProtocolSessionState.unknown =>
        (l10n) => l10n.timelineStateUnverifiable,
      ProtocolSessionState.offline => (l10n) => l10n.taskSessionUnreachable,
      ProtocolSessionState.working => (l10n) => l10n.timelineSessionRunning,
      ProtocolSessionState.approval => (l10n) => l10n.timelineAwaitingDecision,
      ProtocolSessionState.input => (l10n) => l10n.timelineAwaitingReply,
      ProtocolSessionState.completed => (l10n) => l10n.taskSessionEnded,
      ProtocolSessionState.paused => (l10n) => l10n.taskSessionPaused,
      ProtocolSessionState.error => (l10n) => l10n.taskAgentReportedError,
    };
  }

  TimelineItemKind _timelineKindForRequestState(RequestState st) {
    return switch (st) {
      RequestState.pending => TimelineItemKind.action,
      RequestState.decided => TimelineItemKind.you,
      RequestState.applied => TimelineItemKind.result,
      RequestState.deliveryFailed ||
      RequestState.expired ||
      RequestState.outcomeUnknown =>
        TimelineItemKind.error,
    };
  }

  LocalizedText _describeRequestTransition(RequestUpdateMessage update) {
    final action = shownAction(update.request.action.description);
    return switch (update.state) {
      RequestState.pending => (l10n) =>
          l10n.timelineRequestEntry(riskLabel(l10n, update.request.risk), action),
      RequestState.decided => (l10n) => l10n.timelineDecisionRecorded(action),
      RequestState.applied => (l10n) => l10n.timelineDecisionApplied(action),
      RequestState.deliveryFailed => (l10n) =>
          l10n.timelineDecisionNotDelivered(action),
      RequestState.outcomeUnknown => (l10n) =>
          l10n.timelineOutcomeUnconfirmed(action),
      RequestState.expired => (l10n) => l10n.timelineRequestExpired(action),
    };
  }

  RequestUpdateMessage? activeRequestForSession(
    String sessionId, {
    RequestKind? kind,
  }) {
    final map = _requestsBySession[sessionId];
    if (map == null) return null;
    for (final req in map.values) {
      if (req.state.isDecidable &&
          (kind == null || req.request.kind == kind)) {
        return req;
      }
    }
    return null;
  }

  String _newCommandId() {
    _nextCommandCounter += 1;
    final ms = ref.read(commandClockProvider)();
    return 'cmd-$ms-$_nextCommandCounter';
  }

  void _showGlobalToast({
    required String sessionId,
    required LocalizedText text,
    bool isError = false,
    ToastAction action = ToastAction.open,
  }) {
    _nextToastCounter += 1;
    state = state.copyWith(
      toast: ToastMessage(
        id: _nextToastCounter,
        sessionId: sessionId,
        text: text,
        isError: isError,
        action: action,
      ),
    );
  }

  void buzz() {
    if (ServicesBinding.rootIsolateToken != null) {
      unawaited(
        HapticFeedback.lightImpact().catchError((Object _) {}),
      );
    }
    state = state.copyWith(haptic: state.haptic + 1);
  }

  void setSheet(SheetState? sheet) => _openSheet(sheet, refreshCatalog: true);

  /// Apre un foglio. Quelli da cui si può avviare una sessione chiedono
  /// dove si può avviare ogni volta: l'amministrazione locale può aver
  /// cambiato l'elenco (N7).
  void _openSheet(SheetState? sheet, {required bool refreshCatalog}) {
    state = state.copyWith(
      // Un lavoro nuovo non comincia dall'esito di quello di prima.
      clearStartNotice: switch (state.startNotice) {
        final notice? when notice.isSettled => switch (sheet) {
          NewTaskSheet() => notice.state == CommandState.succeeded,
          _ => false,
        },
        _ => false,
      },
      sheet: sheet,
      clearSheet: sheet == null,
      selectedId: sheet is DetailSheet ? sheet.id : null,
    );
    if (sheet is DetailSheet) {
      _markReplySeen(sheet.id);
      // Il promemoria ha fatto il suo.
      if (_later[sheet.id]?.dueAt(_nowMs()) ?? false) _dropLater(sheet.id);
    }
    final full = _full;
    _syncFullReply();
    _syncConversation();
    if (sheet is DetailSheet || full != _full) _refreshList();
    _syncSelection();
    if (refreshCatalog && _catalogWanted(sheet)) {
      unawaited(refreshProjects(force: true));
    }
  }

  bool _catalogWanted(SheetState? sheet) => sheet is NewTaskSheet;

  /// Chiude ciò che è aperto; una conferma torna al lavoro da cui viene.
  void closeSheet() => _openSheet(
    switch (state.sheet) {
      ConfirmSheet(:final returnTo) ||
      ModeSheet(:final returnTo) ||
      InfoSheet(:final returnTo) ||
      RemindSheet(:final returnTo) => returnTo,
      _ => null,
    },
    refreshCatalog: false,
  );

  /// La persona sceglie la sessione su cui agire.
  void selectSession(String id) {
    if (!state.sessions.any((s) => s.id == id)) return;
    _selection = SelectionMemory(known: _selection.known, chosen: id);
    state = state.copyWith(selectedId: id);
    _syncSelection();
  }

  /// Riporta la selezione alla regola di `logic/selection.dart` dopo un
  /// cambiamento dell'elenco o del foglio.
  void _syncSelection() {
    if (_disposed) return;
    final sheet = state.sheet;
    final visible = state.visible;
    final selected = state.selectedId;
    // Aprire una sessione, o agire su di essa, è sceglierla.
    if (sheet != null && selected != null) {
      _selection = SelectionMemory(known: _selection.known, chosen: selected);
    }
    final step = decideSelection(
      _selection,
      sessions: <Session>[
        ...visible,
        // Il dettaglio di una sessione ferma resta aperto anche se in elenco
        // non si vede.
        if (sheet != null && !visible.any((s) => s.id == selected))
          ...state.sessions.where((s) => s.id == selected),
      ],
      selectedId: selected,
      since: _openedAtMs,
    );
    _selection = step.memory;
    if (step.selectedId != selected) {
      state = state.copyWith(
        selectedId: step.selectedId,
        clearSelectedId: step.selectedId == null,
      );
    }
    if (step.notice case final session?) {
      _showGlobalToast(sessionId: session.id, text: noticeFor(session));
    }
  }

  /// Apre la sessione [sessionId] che ha chiamato la persona, come quando si
  /// tocca una notifica. Se nel frattempo non c'è più, si resta dov'era l'app.
  void openRequest(String sessionId) {
    if (_disposed) return;
    if (!state.sessions.any((s) => s.id == sessionId)) return;
    // Un filtro può tenerla fuori dall'elenco: viene prima lei.
    final hidden = !state.visible.any((s) => s.id == sessionId);
    if (hidden) state = state.copyWith(filter: state.filter.open);
    setSheet(DetailSheet(sessionId));
  }

  void setFilter(WorkFilter filter) {
    buzz();
    state = state.copyWith(filter: filter);
    unawaited(
      ref
          .read(appSettingsProvider.notifier)
          .change((settings) => settings.copyWith(order: filter.order)),
    );
    _syncSelection();
  }

  /// Apre o chiude le sessioni ferme.
  void toggleResting() {
    buzz();
    state = state.copyWith(showResting: !state.showResting);
    _syncSelection();
  }

  void toggleFilters() {
    buzz();
    state = state.copyWith(filtersOpen: !state.filtersOpen);
  }

  /// Apre o chiude la ricerca fra i lavori.
  void toggleSearch() {
    buzz();
    state = state.copyWith(searchOpen: !state.searchOpen);
  }

  /// L'avviso di elenco ricaricato è stato letto.
  void dismissResyncNotice() {
    state = state.copyWith(clearLastResyncReason: true);
  }

  void dismissToast() {
    state = state.copyWith(clearToast: true);
  }

  void updateDraft(String sessionId, String text) {
    if ((state.drafts[sessionId] ?? '') == text) return;
    final next = Map<String, String>.of(state.drafts);
    if (text.isEmpty) {
      next.remove(sessionId);
    } else {
      next[sessionId] = text;
    }
    state = state.copyWith(drafts: next);
  }

  void clearDraft(String sessionId) {
    if (!state.drafts.containsKey(sessionId)) return;
    final next = Map<String, String>.of(state.drafts)..remove(sessionId);
    state = state.copyWith(drafts: next);
  }

  Session? _sessionOf(String? id) =>
      state.sessions.where((s) => s.id == id).firstOrNull;

  /// Sceglie l'opzione [option] della domanda [question], o la toglie dove se
  /// ne può scegliere più di una. Dove ne vale una sola toglie ciò che era
  /// scritto.
  void chooseOption(String sessionId, int question, int option) {
    final session = _sessionOf(sessionId);
    if (session == null || session.textUse != TextUse.answer) return;
    buzz();
    final key = session.answerKey(question);
    final chosen = state.choices[key] ?? const <int>{};
    final Set<int> next;
    if (session.questions[question].multiSelect ?? false) {
      next = chosen.contains(option)
          ? chosen.difference(<int>{option})
          : <int>{...chosen, option};
    } else {
      next = <int>{option};
      clearDraft(key);
    }
    final choices = Map<String, Set<int>>.of(state.choices)..remove(key);
    if (next.isNotEmpty) choices[key] = next;
    state = state.copyWith(choices: choices);
  }

  /// Risponde dall'elenco con l'opzione [option] di [question], la domanda che
  /// si vedeva: se nel frattempo è un'altra, o si è già risposto, non parte
  /// nulla.
  Future<void> answerOption(
    String sessionId, {
    required String? requestId,
    required SessionQuestion question,
    required int option,
  }) async {
    final session = _sessionOf(sessionId);
    if (session == null ||
        session.questionRequestId != requestId ||
        !answersInList(session) ||
        !sameQuestion(question, session.questions.single)) {
      buzz();
      _sayChanged(sessionId);
      return;
    }
    if (session.requestSent) return;
    await answer(
      sessionId,
      requestId: requestId,
      answers: <QuestionAnswer>[
        QuestionAnswer(options: <int>[option]),
      ],
    );
  }

  /// Manda le risposte alle domande della richiesta [requestId], quella che
  /// si vedeva: prima si rileggono e si confermano. [answers] sono quelle già
  /// confermate.
  Future<void> answer(
    String sessionId, {
    required String? requestId,
    List<QuestionAnswer>? answers,
    bool confirmed = false,
  }) async {
    final session = _sessionOf(sessionId);
    final active = activeRequestForSession(sessionId, kind: RequestKind.input);
    buzz();
    if (session == null ||
        active == null ||
        session.textUse != TextUse.answer ||
        requestId != active.request.requestId) {
      _sayChanged(sessionId);
      return;
    }
    final given =
        answers ?? answersOf(state, session).nonNulls.toList(growable: false);
    if (given.length != session.questions.length) return;
    if (_answering(sessionId, active.request.requestId)) return;
    if (!confirmed && _confirmsReplies) {
      state = state.copyWith(
        sheet: ConfirmSheet(
          sessionId,
          decision: 'answer',
          requestId: requestId,
          answers: given,
          returnTo: _openWork(sessionId),
        ),
      );
      return;
    }
    if (_confirmsReplies && !await _decisionUnlock(sessionId)) return;
    final sent = await _submitCommand(
      sessionId: sessionId,
      body: AnswerCommand(
        requestId: active.request.requestId,
        requestRevision: active.revision,
        actionDigest: active.request.action.digest,
        confirmed: true,
        answers: given,
      ),
    );
    if (sent) {
      for (var i = 0; i < given.length; i++) {
        clearDraft('$requestId#$i');
      }
      state = state.copyWith(
        choices: Map<String, Set<int>>.of(state.choices)
          ..removeWhere((key, _) => key.startsWith('$requestId#')),
      );
      _afterSending(sessionId, answersText(session.questions, given));
    }
  }

  /// Manda un'istruzione a una sessione che non chiede nulla, dopo che la
  /// persona l'ha riletta e confermata.
  Future<void> instruct(
    String sessionId,
    String text, {
    bool confirmed = false,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    buzz();
    if (!_takesInstructions(_sessionOf(sessionId))) {
      _sayChanged(sessionId);
      return;
    }
    if (!_sending.add(sessionId)) return;
    try {
      await _instruct(sessionId, trimmed, confirmed: confirmed);
    } finally {
      _sending.remove(sessionId);
    }
  }

  static bool _takesInstructions(Session? session) => switch (session
      ?.textUse) {
    TextUse.instruct || TextUse.takeOver => true,
    _ => false,
  };

  Future<void> _instruct(
    String sessionId,
    String trimmed, {
    required bool confirmed,
  }) async {
    if (!confirmed && _confirmsReplies) {
      state = state.copyWith(
        sheet: ConfirmSheet(
          sessionId,
          decision: 'instruct',
          replyText: trimmed,
          returnTo: _openWork(sessionId),
        ),
      );
      return;
    }
    final before = _sessionOf(sessionId);
    final seen = before?.suggestion;
    if (_confirmsReplies && !await _decisionUnlock(sessionId)) return;
    // Durante lo sblocco la sessione può essere ripartita, o l'agente fare da
    // solo più di quanto diceva la conferma.
    final now = _sessionOf(sessionId);
    if (!_takesInstructions(now) ||
        now?.textUse != before?.textUse ||
        now?.suggestion != seen) {
      _sayChanged(sessionId);
      return;
    }
    final passes = now!.textUse == TextUse.takeOver;
    if (now.waitsForComputer ||
        !passes && _outbox.any((it) => it.sessionId == sessionId)) {
      if (_outbox.length >= outboxSize) {
        _recordLocalRefusal(sessionId, outboxFullMessage);
        return;
      }
      _setOutbox(<QueuedText>[..._outbox, _toQueue(now, trimmed)]);
      clearDraft(sessionId);
      return;
    }
    // Finché il computer non dice di averlo preso resta anche qui: la linea
    // può essere già morta, e l'app chiudersi prima di saperlo.
    final entry = passes || seen != null
        ? null
        : _toQueue(
            now,
            trimmed,
            triedUntilMs: _nowMs() + commandTimeToLive.inMilliseconds,
          );
    final sending = _submitCommand(
      sessionId: sessionId,
      body: passes
          ? TakeOverCommand(text: trimmed, confirmed: true)
          : InstructCommand(text: trimmed, confirmed: true),
      suggestedTo: seen == null ? null : sessionAgentName(now),
      commandId: entry?.commandId,
      keep: entry,
    );
    final sent = await sending;
    // Il computer può averlo già rifiutato: allora il testo resta nel campo.
    if (sent && !(_noticesBySession[sessionId]?.isError ?? false)) {
      if (now.textUse == TextUse.takeOver && now.passage != Passage.open) {
        unawaited(ref.read(appSettingsProvider.notifier).explainPassage());
      }
      clearDraft(sessionId);
      _afterSending(sessionId, trimmed);
    }
  }

  /// Interrompe una sessione che lavora, dopo la conferma.
  Future<void> stop(String sessionId, {bool confirmed = false}) async {
    buzz();
    if (!(_sessionOf(sessionId)?.canStop ?? false)) {
      _sayChanged(sessionId);
      return;
    }
    if (!confirmed) {
      state = state.copyWith(
        sheet: ConfirmSheet(
          sessionId,
          decision: 'stop',
          returnTo: _openWork(sessionId),
        ),
      );
      return;
    }
    if (!await _decisionUnlock(sessionId)) return;
    await _submitCommand(
      sessionId: sessionId,
      body: const StopCommand(confirmed: true),
    );
  }

  /// Cambia quanto la sessione fa senza chiedere (AD-112). Per lasciarle fare
  /// di più serve lo sblocco; per farle chiedere di più basta il tocco.
  Future<void> setAutonomy(String sessionId, Autonomy wanted) async {
    buzz();
    SessionAutonomy? offered() {
      final s = _sessionOf(sessionId);
      final autonomy = s?.autonomy;
      return (s?.canSetAutonomy ?? false) &&
              (autonomy?.choices.contains(wanted) ?? false)
          ? autonomy
          : null;
    }

    final seen = offered();
    if (seen == null) {
      _sayChanged(sessionId);
      return;
    }
    // Una modalità incerta è un'ipotesi: sceglierla la conferma.
    if (seen.now == wanted && !seen.uncertain || !_sending.add(sessionId)) {
      return;
    }
    try {
      var unlocked = false;
      if (seen.widens(wanted)) {
        if (!await _decisionUnlock(sessionId)) return;
        unlocked = true;
      }
      // Intanto la chat può aver cambiato: senza sblocco non si allarga.
      final now = offered();
      if (now == null || (now.widens(wanted) && !unlocked)) {
        _sayChanged(sessionId);
        return;
      }
      await _submitCommand(
        sessionId: sessionId,
        body: SetAutonomyCommand(autonomy: wanted, confirmed: true),
      );
    } finally {
      _sending.remove(sessionId);
    }
  }

  /// Annulla il messaggio che attende la fine del lavoro (AD-092).
  Future<void> withdraw(String sessionId) async {
    buzz();
    if (!(_sessionOf(sessionId)?.canWithdraw ?? false)) {
      _sayChanged(sessionId);
      return;
    }
    if (!_sending.add(sessionId)) return;
    try {
      await _submitCommand(
        sessionId: sessionId,
        body: const WithdrawCommand(),
      );
    } finally {
      _sending.remove(sessionId);
    }
  }

  /// Non risponde a ciò che la sessione chiede, o ci ripensa (AD-148). Vale su
  /// ogni dispositivo, e all'agente non arriva nulla.
  Future<void> leave(String sessionId, {bool undo = false}) async {
    buzz();
    final session = _sessionOf(sessionId);
    final view = session?.view;
    if (view == null || !session!.canLeave) {
      _sayChanged(sessionId);
      return;
    }
    if (!_sending.add(sessionId)) return;
    try {
      await _submitCommand(
        sessionId: sessionId,
        body: undo
            ? const AwaitAnswerCommand()
            : LeaveUnansweredCommand(sessionRevision: view.revision),
      );
    } finally {
      _sending.remove(sessionId);
    }
  }

  /// Un messaggio annullato torna nel campo, se lì non si sta già scrivendo
  /// altro.
  void _takeBack(String sessionId, {String? text}) {
    text ??= state.sent[sessionId]?.text;
    state = state.copyWith(
      sent: <String, SentText>{...state.sent}..remove(sessionId),
    );
    if (text != null && (state.drafts[sessionId] ?? '').trim().isEmpty) {
      updateDraft(sessionId, text);
    }
  }

  void clearSessionNotice(String sessionId) {
    _noticesBySession.remove(sessionId);
    state = state.copyWith(
      sessions: _buildProjectedSessions(state.grants),
    );
  }

  /// Invia `commandSubmit` di approvazione o rifiuto per la richiesta attiva
  /// della sessione, legando `requestId`, `requestRevision` e `actionDigest`.
  ///
  /// Se si approva qualcosa che non è a rischio basso e [confirmed] è `false`, apre
  /// [ConfirmSheet] invece di inviare un comando privo di conferma esplicita
  /// (a meno che [forceSubmitWithoutConfirm] sia vero, usato nei test del
  /// rifiuto `confirmationRequired` dell'hub).
  Future<void> decide(
    String sessionId,
    String decision, {
    bool confirmed = false,
    String? reason,
    bool forceSubmitWithoutConfirm = false,
    String? requestId,
  }) async {
    buzz();
    final activeReq = activeRequestForSession(
      sessionId,
      kind: RequestKind.approval,
    );
    if (_requestChanged(sessionId, requestId, activeReq)) return;
    if (activeReq == null) {
      _recordLocalRefusal(sessionId, noDecidableApprovalMessage);
      return;
    }

    // Rifiutare non fa succedere nulla: il tocco su «Rifiuta» è già la
    // conferma che l'hub chiede (AD-077).
    final isAlways = decision == 'approveAlways';
    final isApprove = decision == 'approve' || isAlways;
    // Ciò che vale anche dopo si conferma sempre, e soltanto se si è letto
    // (AD-113).
    final everyStep =
        isAlways || isApprove && _needsEveryStep(activeReq.request);
    if (isAlways &&
        _sessionOf(sessionId)?.lasting?.requestId !=
            activeReq.request.requestId) {
      _sayChanged(sessionId);
      return;
    }
    // Ciò che la riga non dice tutto si approva soltanto dal testo intero
    // (AD-118): senza, resta il no.
    final reads = isApprove && !saysAll(activeReq.request.action.description);
    if (reads && _sessionOf(sessionId)?.request?.whole == null) {
      _recordLocalRefusal(sessionId, onlyRefuseMessage);
      return;
    }
    if ((everyStep || reads) && !confirmed && !forceSubmitWithoutConfirm) {
      state = state.copyWith(
        sheet: ConfirmSheet(
          sessionId,
          decision: decision,
          requestId: activeReq.request.requestId,
          returnTo: _openWork(sessionId),
        ),
      );
      return;
    }

    final commandBody = isAlways
        ? ApproveAlwaysCommand(
            requestId: activeReq.request.requestId,
            requestRevision: activeReq.revision,
            actionDigest: activeReq.request.action.digest,
            confirmed: confirmed,
            read: reads,
          )
        : reads
        ? ApproveReadCommand(
            requestId: activeReq.request.requestId,
            requestRevision: activeReq.revision,
            actionDigest: activeReq.request.action.digest,
            confirmed: confirmed,
          )
        : isApprove
        ? ApproveCommand(
            requestId: activeReq.request.requestId,
            requestRevision: activeReq.revision,
            actionDigest: activeReq.request.action.digest,
            confirmed: confirmed,
          )
        : RejectCommand(
            requestId: activeReq.request.requestId,
            requestRevision: activeReq.revision,
            actionDigest: activeReq.request.action.digest,
            confirmed: true,
            reason: reason,
          );

    if (everyStep && !await _decisionUnlock(sessionId)) return;

    final sent = await _submitCommand(
      sessionId: sessionId,
      body: commandBody,
    );
    if (sent) _sayWhoWaits(sessionId);
  }

  /// Le sessioni a cui un'istruzione sta partendo: un secondo tocco non ne
  /// manda un'altra.
  final Set<String> _sending = <String>{};

  /// Vero se la persona vuole pressione e impronta anche per rispondere.
  bool get _confirmsReplies =>
      ref.read(sendConfirmationProvider) == SendConfirmation.all;

  /// Vero se una risposta alla richiesta [requestId] è già partita e se ne
  /// attende l'esito.
  bool _answering(String sessionId, String requestId) =>
      _pendingCommands.values.any(
        (submit) =>
            submit.sessionId == sessionId &&
            switch (submit.command) {
              AnswerCommand(requestId: final sent) => sent == requestId,
              ReplyCommand(requestId: final sent) => sent == requestId,
              _ => false,
            },
      );

  /// Il lavoro [sessionId], se la sua pagina è aperta.
  DetailSheet? _openWork(String sessionId) => switch (state.sheet) {
        final DetailSheet sheet when sheet.id == sessionId => sheet,
        _ => null,
      };

  void _afterSending(String sessionId, String text) {
    state = state.copyWith(
      sent: <String, SentText>{
        ...state.sent,
        sessionId: SentText(text, atMs: ref.read(commandClockProvider)()),
      },
    );
    _sayWhoWaits(sessionId);
  }

  /// Finito con un lavoro si resta nella sua pagina: se un altro aspetta la
  /// persona glielo si dice, senza portarcela.
  void _sayWhoWaits(String sessionId) {
    if (_openWork(sessionId) == null) return;
    final next = state.visible
        .where((s) => s.id != sessionId && waitsHere(s))
        .firstOrNull;
    if (next == null) return;
    _showGlobalToast(
      sessionId: next.id,
      text: (l10n) => l10n.agentWaits(next.sessionName),
    );
  }

  /// Invia `commandSubmit` di risposta (`reply`) legando revisione, impronta
  /// e conferma esplicita se la richiesta di input è di classe `high`.
  Future<void> reply(
    String sessionId,
    String text, {
    bool confirmed = false,
    bool forceSubmitWithoutConfirm = false,
    String? requestId,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    buzz();

    final activeReq = activeRequestForSession(
      sessionId,
      kind: RequestKind.input,
    );
    if (_requestChanged(sessionId, requestId, activeReq)) return;
    if (activeReq == null) {
      final view = _sessionViews[sessionId];
      final reason = view != null
          ? explainActionUnavailable(
              view: view,
              capability: 'reply',
              kind: RequestKind.input,
              risk: null,
              grants: state.grants,
            )
          : null;
      _recordLocalRefusal(
        sessionId,
        reason == null
            ? noActiveInputMessage
            : replyUnavailableMessage(reason),
      );
      return;
    }

    if (_answering(sessionId, activeReq.request.requestId)) return;

    if (_confirmsReplies &&
        !confirmed &&
        !forceSubmitWithoutConfirm) {
      state = state.copyWith(
        sheet: ConfirmSheet(
          sessionId,
          decision: 'reply',
          replyText: trimmed,
          requestId: activeReq.request.requestId,
          returnTo: _openWork(sessionId),
        ),
      );
      return;
    }

    final commandBody = ReplyCommand(
      requestId: activeReq.request.requestId,
      requestRevision: activeReq.revision,
      actionDigest: activeReq.request.action.digest,
      // Il tocco su «Invia», con il testo in vista, è la conferma.
      confirmed: !forceSubmitWithoutConfirm,
      text: trimmed,
    );

    if (_confirmsReplies && !await _decisionUnlock(sessionId)) return;

    final sent = await _submitCommand(
      sessionId: sessionId,
      body: commandBody,
    );
    if (sent) {
      clearDraft(sessionId);
      _afterSending(sessionId, trimmed);
    }
  }

  /// Vero, e lo dice, se la richiesta aperta non è più quella che la persona
  /// aveva davanti quando ha premuto: niente parte su un'altra.
  bool _requestChanged(
    String sessionId,
    String? seen,
    RequestUpdateMessage? active,
  ) {
    if (seen == null || seen == active?.request.requestId) return false;
    _sayChanged(sessionId);
    return true;
  }

  void _sayChanged(String sessionId) => _showGlobalToast(
        sessionId: sessionId,
        text: (l10n) => l10n.requestChanged,
        isError: true,
      );

  Future<bool> _submitCommand({
    required String sessionId,
    required CommandBody body,

    /// L'agente a cui il testo arriva come un suggerimento (AD-083).
    String? suggestedTo,

    /// Il nome di un messaggio che attende o che si tiene finché il computer
    /// non risponde.
    String? commandId,
    QueuedText? keep,
  }) async {
    if (!_transport.isConnected) {
      _recordLocalRefusal(sessionId, notConnectedMessage);
      return false;
    }

    // La linea può essere caduta durante l'invio: chi preme ancora rimanda lo
    // stesso comando, che il computer esegue una volta sola (AD-104).
    final again = suggestedTo == null && commandId == null
        ? _unheardLike(sessionId, body)
        : null;
    commandId ??= again?.commandId ?? _newCommandId();
    _nextMessageCounter += 1;
    final submit = again ?? CommandSubmitMessage(
      envelope: Envelope(
        surface: ApiSurface.controller,
        version: ProtocolVersion.v1_0,
        id: 'client.submit.$_nextMessageCounter',
        type: ProtocolMessageType.commandSubmit.wireName,
      ),
      commandId: commandId,
      sessionId: sessionId,
      expiresAtUnixMs:
          ref.read(commandClockProvider)() +
          (suggestedTo == null ? commandTimeToLive : suggestionTimeToLive)
              .inMilliseconds,
      command: body,
    );

    _commandToSession[commandId] = sessionId;
    _pendingCommands[commandId] = submit;
    if (_sentWith(sessionId, commandId, submit.command) case final sent?) {
      _lastDecision[sessionId] = sent;
    }
    _unheard.add(commandId);
    if (keep != null) _setOutbox(<QueuedText>[..._outbox, keep]);
    _noticesBySession[sessionId] = CommandNotice(
      commandId: commandId,
      state: CommandState.submitted,
      message: suggestedTo == null
          ? progressMessage(CommandState.submitted)
          : suggestionSentMessage,
    );
    if (suggestedTo != null) _followSuggestion(commandId, suggestedTo);
    state = state.copyWith(
      sessions: _buildProjectedSessions(state.grants),
    );

    try {
      await _transport.send(submit.toJson());
      return true;
    } on ProtocolDecodeException {
      _pendingCommands.remove(commandId);
      _dropQueued(commandId);
      _recordLocalRefusal(sessionId, malformedCommandMessage);
      return false;
    } on Object {
      if (suggestedTo != null) {
        // Può essere partito o no: al rientro si chiede, e non si rimanda.
        _closeSuggestion(
          commandId,
          state: CommandState.outcomeUnknown,
          message: suggestionUnsureMessage(suggestedTo),
          uncertain: true,
        );
        return false;
      }
      // Un messaggio attende con gli altri.
      if (_queued(commandId) != null) return true;
      // Il comando resta in coda: al rientro viene reinviato con lo stesso
      // `commandId`, che il daemon deduplica (C3.3).
      _recordLocalRefusal(sessionId, sendFailedMessage);
      return false;
    }
  }

  /// Vero se un suggerimento a questa sessione è partito e se ne attende
  /// l'esito.
  bool _suggesting(String sessionId) => _suggestions.keys
      .any((commandId) => _pendingCommands[commandId]?.sessionId == sessionId);

  /// Chiede com'è andata finché si sa o passa [suggestionTimeToLive]: la
  /// ripresa può arrivare dopo la ricevuta, e l'hub non la manda (AD-078).
  void _followSuggestion(String commandId, String agent) {
    // Di quelli prima, alla stessa sessione, non si chiede più.
    final sessionId = _commandToSession[commandId];
    for (final old in _suggestions.keys
        .where((id) => _commandToSession[id] == sessionId)
        .toList(growable: false)) {
      _dropSuggestion(old);
    }
    _suggestions[commandId] = agent;
    final interval = ref.read(startLookupIntervalProvider);
    var asked = 0;
    _suggestionTimers[commandId] = Timer.periodic(interval, (_) {
      asked += 1;
      if (interval * asked < suggestionTimeToLive) {
        if (_streamOpen) unawaited(_sendLookup(commandId));
        return;
      }
      _closeSuggestion(
        commandId,
        state: CommandState.outcomeUnknown,
        message: suggestionUnsureMessage(agent),
        uncertain: true,
      );
    });
  }

  /// Chiede com'è finita ciò che l'agente ha preso in carico, per il tempo in
  /// cui può ancora non riuscirci: l'hub non lo manda da sé, e un messaggio
  /// non partito deve tornare nel campo.
  void _followLate(String commandId) {
    final interval = ref.read(startLookupIntervalProvider);
    var asked = 0;
    _lateTimers[commandId] = Timer.periodic(interval, (timer) {
      asked += 1;
      if (interval * asked > commandTimeToLive ||
          !_pendingCommands.containsKey(commandId)) {
        timer.cancel();
        _lateTimers.remove(commandId);
        _drainOutbox();
        return;
      }
      if (_streamOpen) unawaited(_sendLookup(commandId));
    });
  }

  /// Dice com'è andato un suggerimento senza una ricevuta. Se resta
  /// [uncertain], al prossimo rientro si chiede ancora una volta.
  void _closeSuggestion(
    String commandId, {
    required CommandState state,
    required UserMessage message,
    bool uncertain = false,
  }) {
    _suggestionTimers.remove(commandId)?.cancel();
    if (!uncertain) _suggestions.remove(commandId);
    _pendingCommands.remove(commandId);
    final sessionId = _commandToSession[commandId];
    if (sessionId == null) return;
    _noticesBySession[sessionId] = CommandNotice(
      commandId: commandId,
      state: state,
      message: message,
      isUncertain: uncertain,
      isError: !uncertain,
    );
    this.state = this.state.copyWith(
          sessions: _buildProjectedSessions(this.state.grants),
        );
  }

  void _dropSuggestion(String commandId) {
    _suggestionTimers.remove(commandId)?.cancel();
    _suggestions.remove(commandId);
  }

  void _forgetSuggestions() =>
      _suggestions.keys.toList(growable: false).forEach(_dropSuggestion);

  /// Reinvio idempotente dei comandi non risolti dopo una riconnessione sul
  /// cursore: stesso `commandId` e stesso payload; uno scaduto non parte e
  /// riceve un avviso (C3-P09).
  Future<void> _resendPendingCommands() async {
    if (_disposed) return;
    for (final commandId in _suggestions.keys.toList(growable: false)) {
      await _sendLookup(commandId);
    }
    if (_pendingCommands.isEmpty) return;
    final expired = <String>[];
    final pending = <CommandSubmitMessage>[];

    for (final entry in _pendingCommands.entries) {
      if (_suggestions.containsKey(entry.key)) continue;
      if (_hasExpired(entry.value)) {
        expired.add(entry.key);
      } else {
        pending.add(entry.value);
      }
    }

    // Scaduto non vuol dire mai arrivato: la linea può essere caduta dopo
    // l'invio, e lo sa soltanto il computer (AD-104).
    for (final commandId in expired) {
      await _sendLookup(commandId);
    }

    for (final submit in pending) {
      try {
        await _transport.send(submit.toJson());
      } on Object {
        // Resta in coda per il prossimo rientro.
      }
    }
  }

  /// Il computer non ha mai visto [commandId]: se è scaduto non parte più.
  void _onCommandNotFound(String commandId) {
    final submit = _pendingCommands[commandId];
    final asked = _asking.remove(commandId);
    if (submit == null || !asked && !_hasExpired(submit)) return;
    if (_queued(commandId) case final entry?) {
      // Mai arrivato: riparte, con lo stesso nome.
      _pendingCommands.remove(commandId);
      _unheard.remove(commandId);
      _noticesBySession.remove(entry.sessionId);
      _replaceQueued(entry.tried(null));
      _drainOutbox();
      return;
    }
    _pendingCommands.remove(commandId);
    _unheard.remove(commandId);
    _noticesBySession[submit.sessionId] = CommandNotice(
      commandId: commandId,
      state: CommandState.expired,
      message: expiredInQueueMessage,
      isError: true,
    );
    state = state.copyWith(sessions: _buildProjectedSessions(state.grants));
  }

  bool _hasExpired(CommandSubmitMessage submit) {
    final expires = submit.expiresAtUnixMs;
    return expires != null && expires <= ref.read(commandClockProvider)();
  }

  /// Lo stesso comando, già partito e senza risposta.
  CommandSubmitMessage? _unheardLike(String sessionId, CommandBody body) {
    final wanted = jsonEncode(body.toJson());
    for (final commandId in _unheard) {
      final submit = _pendingCommands[commandId];
      if (submit != null &&
          submit.sessionId == sessionId &&
          !_hasExpired(submit) &&
          !_suggestions.containsKey(commandId) &&
          jsonEncode(submit.command.toJson()) == wanted) {
        return submit;
      }
    }
    return null;
  }

  void _recordLocalRefusal(String sessionId, UserMessage message) {
    _noticesBySession[sessionId] = CommandNotice(
      commandId: 'local',
      state: CommandState.rejected,
      message: message,
      isError: true,
    );
    state = state.copyWith(
      sessions: _buildProjectedSessions(state.grants),
    );
    _showGlobalToast(sessionId: sessionId, text: message.title, isError: true);
  }

  /// Gate Q21-A/B (ADR-040, ristretto da AD-077): sull'unico canale reale,
  /// un'approvazione che non sia a rischio basso richiede uno
  /// sblocco biometrico riuscito prima dell'invio. Annullamento = rinuncia
  /// silenziosa; non disponibile o errore = blocco con messaggio; mai accodato.
  Future<bool> _decisionUnlock(String sessionId) async {
    if (_transport is! ChannelGrantSource) return true;

    final outcome = await ref.read(deviceUnlockProvider).unlock(
          reason: ref.read(appLocalizationsProvider).biometricConfirmReason,
        );
    switch (outcome) {
      case UnlockOutcome.success:
        return true;
      case UnlockOutcome.cancelled:
        return false;
      case UnlockOutcome.unavailable:
      case UnlockOutcome.error:
        _recordLocalRefusal(sessionId, decisionUnlockUnavailableMessage);
        return false;
    }
  }

  // --- Avvio di una sessione dal telefono (C4, AD-059) ---------------------

  /// Chiede all'hub l'elenco dei progetti in cui avviare (`listProjects`).
  ///
  /// Viaggia soltanto a stream aperto: senza stream l'elenco risulta
  /// [ProjectCatalogStatus.offline] e si chiede da sé appena lo stream si
  /// apre, se il foglio è aperto. L'elenco vive solo in memoria (TB-15).
  /// Con [quiet] ciò che si vede resta fermo finché non arriva la risposta.
  Future<void> refreshProjects({bool force = false, bool quiet = false}) async {
    if (_disposed) return;
    final current = state.projects;
    if (!force && current.status == ProjectCatalogStatus.ready) return;
    if (current.status == ProjectCatalogStatus.loading &&
        _pendingProjectsRequestId != null) {
      return;
    }
    if (quiet && (!_streamOpen || _pendingProjectsRequestId != null)) return;
    if (!_streamOpen) {
      if (current.status != ProjectCatalogStatus.offline) {
        state = state.copyWith(
          projects: current.copyWith(status: ProjectCatalogStatus.offline),
        );
      }
      return;
    }

    _nextMessageCounter += 1;
    final requestId = 'client.projects.$_nextMessageCounter';
    _pendingProjectsRequestId = requestId;
    _projectsRequested = true;
    if (!quiet) {
      state = state.copyWith(
        projects: ProjectCatalog(status: ProjectCatalogStatus.loading),
      );
    }
    try {
      await _transport.send(
        ListProjectsMessage(
          envelope: Envelope(
            surface: ApiSurface.controller,
            version: ProtocolVersion.v1_0,
            id: requestId,
            type: ProtocolMessageType.listProjects.wireName,
          ),
        ).toJson(),
      );
    } on Object {
      if (_pendingProjectsRequestId != requestId) return;
      _pendingProjectsRequestId = null;
      if (quiet) return;
      state = state.copyWith(
        projects: const ProjectCatalog(status: ProjectCatalogStatus.failed),
      );
      return;
    }
    if (_pendingProjectsRequestId != requestId) return;
    _projectsDeadline?.cancel();
    _projectsDeadline = Timer(ref.read(projectsRequestTimeoutProvider), () {
      if (_disposed || _pendingProjectsRequestId != requestId) return;
      _pendingProjectsRequestId = null;
      if (quiet) return;
      state = state.copyWith(
        projects: const ProjectCatalog(status: ProjectCatalogStatus.failed),
      );
    });
  }

  /// A ogni apertura dello stream — snapshot finale o ripresa confermata —
  /// l'elenco si rinnova se era stato chiesto e gli avvii in corso si
  /// riallineano all'hub (C4).
  void _onStreamOpen() {
    if (_disposed) return;
    _startResentInStream.clear();
    _endCreating(null);
    // La richiesta della connessione di prima non avrà risposta: si rifà
    // quando arrivano i testi.
    if (_full?.reply.loading ?? false) {
      _fullDeadline?.cancel();
      _full = null;
    }
    _stopReading();
    if (_projectsRequested || _catalogWanted(state.sheet)) {
      unawaited(refreshProjects(force: true));
    }
    unawaited(_recoverPendingStarts());
    _syncGrantsProbe();
  }

  /// Aggiorna la bozza del foglio «Nuova attività»: solo in memoria (TB-15).
  void setStartDraft(StartDraft draft) {
    if (state.startDraft == draft) return;
    state = state.copyWith(startDraft: draft);
  }

  /// Avvia una nuova sessione di un agente in un progetto dell'elenco
  /// (`startSession`, AD-059), con il testo che la persona ha davanti.
  ///
  /// Un avvio è sempre di classe `high`: sul canale reale vuole l'impronta
  /// (AD-089), a meno che la persona abbia scelto «Un tocco per tutto».
  /// L'annullamento è una rinuncia silenziosa; se l'impronta non si può usare
  /// non parte nulla e lo si dice.
  Future<void> startSession({
    required String productId,
    required String projectId,
    required String prompt,
  }) => _start(prompt, (text) => _sendStart(productId, projectId, text));

  /// Come [startSession], in un progetto che non c'è ancora (AD-093): il
  /// computer crea la cartella [name] in quella approvata, e l'avvio parte
  /// solo se è nata. L'impronta è una sola, prima di creare.
  Future<void> startInNewProject({
    required String productId,
    required String name,
    required String prompt,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    await _start(prompt, (text) async {
      final projectId = await _createProject(trimmed);
      if (projectId != null) await _sendStart(productId, projectId, text);
    });
  }

  Future<void> _start(
    String prompt,
    Future<void> Function(String prompt) send,
  ) async {
    final trimmed = prompt.trim();
    if (trimmed.isEmpty) return;
    buzz();

    // La cartella sta già nascendo: un secondo tocco non ne chiede due.
    if (_creating != null) return;
    // Un solo avvio in corso per controller: l'hub risponderebbe rateLimited.
    if (_pendingStarts.isNotEmpty) {
      _recordStartRefusal(startAlreadyInProgressMessage);
      return;
    }
    // Senza stream aperto i grant non sono attuali: lo si dice prima di
    // attribuire il rifiuto ai permessi, e senza chiedere la biometria.
    if (!_streamOpen) {
      _recordStartRefusal(startNotConnectedMessage);
      return;
    }
    final unavailable = explainStartUnavailable(_activeGrants);
    if (unavailable != null) {
      _recordStartRefusal(startUnavailableMessage(unavailable));
      return;
    }

    // Un secondo tocco mentre il telefono chiede l'impronta non ne manda due.
    if (_unlockingStart) return;
    _unlockingStart = true;
    try {
      if (ref.read(sendConfirmationProvider) != SendConfirmation.none &&
          !await _startUnlock()) {
        return;
      }
    } finally {
      _unlockingStart = false;
    }
    await send(trimmed);
  }

  /// La creazione in corso (AD-093): una sola, correlata alla sua richiesta.
  Completer<ProjectCreatedMessage?>? _creating;
  String? _creatingRequestId;

  /// Chiude l'attesa; `null` se la risposta non arriverà più.
  void _endCreating(ProjectCreatedMessage? reply) {
    _creatingRequestId = null;
    _creating?.complete(reply);
    _creating = null;
  }

  /// Chiede al computer un progetto di nome [name]. Restituisce il suo
  /// identificativo, oppure `null` dopo aver detto perché non c'è.
  Future<String?> _createProject(String name) async {
    if (!_streamOpen) {
      _recordStartRefusal(startNotConnectedMessage);
      return null;
    }
    _nextMessageCounter += 1;
    final requestId = 'client.create.$_nextMessageCounter';
    final waiting = _creating = Completer<ProjectCreatedMessage?>();
    _creatingRequestId = requestId;
    state = state.copyWith(
      startNotice: StartNotice(
        commandId: 'local',
        state: CommandState.submitted,
        message: creatingProjectMessage,
        productId: '',
        projectId: '',
      ),
      startBusy: true,
      sheet: const NewTaskSheet(),
    );
    final deadline = Timer(ref.read(projectsRequestTimeoutProvider), () {
      if (identical(_creating, waiting)) _endCreating(null);
    });
    try {
      await _transport.send(
        CreateProjectMessage(
          envelope: Envelope(
            surface: ApiSurface.controller,
            version: ProtocolVersion.v1_0,
            id: requestId,
            type: ProtocolMessageType.createProject.wireName,
          ),
          name: name,
          confirmed: true,
        ).toJson(),
      );
    } on ProtocolDecodeException {
      // Il nome non sta in un messaggio: non è partito nulla.
      deadline.cancel();
      _endCreating(null);
      _recordStartRefusal(
        newProjectRefusedMessage(NewProjectRefusal.invalidName),
      );
      return null;
    } on Object {
      if (identical(_creating, waiting)) _endCreating(null);
    }
    final reply = await waiting.future;
    deadline.cancel();
    if (_disposed) return null;
    final projectId = reply?.projectId;
    if (projectId == null) {
      _recordStartRefusal(
        reply == null
            ? newProjectUnknownMessage
            : newProjectRefusedMessage(reply.refusal!),
        isUncertain: reply == null,
      );
      // Può essere nato lo stesso, o la cartella può non essere più approvata.
      unawaited(refreshProjects(force: true));
      return null;
    }
    final catalog = state.projects;
    state = state.copyWith(
      projects: catalog.copyWith(
        projects: <ProjectSummary>[
          ...catalog.projects,
          ProjectSummary(
            projectId: projectId,
            label: name,
            agents: catalog.newProjects?.agents ?? const <String>[],
          ),
        ]..sort((a, b) => a.projectId.compareTo(b.projectId)),
      ),
    );
    return projectId;
  }

  /// Il telefono sta chiedendo l'impronta per un avvio.
  bool _unlockingStart = false;

  /// Il foglio da cui è partito un avvio, dove se ne legge l'esito.
  static bool _isStartSheet(SheetState? sheet) =>
      sheet is NewTaskSheet;

  /// Tocca una delle scelte che l'agente propone per dopo (AD-095): diventa un
  /// messaggio da rileggere, e da qui non parte nulla.
  void pickNextStep(String sessionId, String choice) {
    final session = _sessionOf(sessionId);
    if (session == null) return;
    buzz();
    final written = (state.drafts[sessionId] ?? '').trim();
    final options = session.nextStep?.options ?? const <QuestionOption>[];
    // Una scelta prende il posto di quella di prima, non di ciò che si è
    // scritto.
    final replaces =
        written.isEmpty || options.any((option) => option.label == written);
    updateDraft(sessionId, replaces ? choice : _fit('$written\n$choice'));
  }

  /// Apre «Affida» con la risposta [text] di [from] già dentro, per un altro
  /// agente. Ciò che si era già scritto resta, sopra.
  void passOn(Session from, String text) {
    buzz();
    final l10n = ref.read(appLocalizationsProvider);
    final written = state.startDraft.prompt.trim();
    final whole = <String>[
      if (written.isNotEmpty) written,
      '${l10n.passOnIntro(sessionAgentName(from))}\n${text.trim()}',
    ].join('\n\n');
    setStartDraft(StartDraft(prompt: _fit(whole), passedFrom: from.view?.productId));
    setSheet(const NewTaskSheet());
  }

  /// [text] entro ciò che si può mandare; se si taglia, si vede.
  static String _fit(String text) {
    final runes = text.runes;
    return runes.length <= maxReplyTextChars
        ? text
        : '${String.fromCharCodes(runes.take(maxReplyTextChars - 1))}…';
  }

  /// Chiede all'hub la ricevuta di un avvio non concluso (`commandLookup`).
  Future<void> consultStart() async {
    final notice = state.startNotice;
    if (notice == null || notice.isSettled || notice.commandId == 'local') {
      return;
    }
    if (!_streamOpen) return;
    await _sendLookup(notice.commandId);
  }

  /// Nasconde la ricevuta di un avvio concluso. Un avvio in corso resta
  /// visibile finché l'hub non ne dà l'esito.
  void dismissStartNotice() {
    final notice = state.startNotice;
    if (notice == null || !notice.isSettled) return;
    state = state.copyWith(clearStartNotice: true);
  }

  Future<bool> _sendStart(
    String productId,
    String projectId,
    String prompt,
  ) async {
    if (!_streamOpen) {
      _recordStartRefusal(startNotConnectedMessage);
      return false;
    }

    final commandId = _newCommandId();
    _nextMessageCounter += 1;
    final start = StartSessionMessage(
      envelope: Envelope(
        surface: ApiSurface.controller,
        version: ProtocolVersion.v1_0,
        id: 'client.start.$_nextMessageCounter',
        type: ProtocolMessageType.startSession.wireName,
      ),
      commandId: commandId,
      productId: productId,
      projectId: projectId,
      prompt: prompt,
      confirmed: true,
      expiresAtUnixMs:
          ref.read(commandClockProvider)() + commandTimeToLive.inMilliseconds,
    );

    _pendingStarts[commandId] = start;
    state = state.copyWith(
      startNotice: StartNotice(
        commandId: commandId,
        state: CommandState.submitted,
        message: progressMessage(CommandState.submitted, start: true),
        productId: productId,
        projectId: projectId,
      ),
      startBusy: true,
      startDraft: StartDraft(
        productId: productId,
        projectId: projectId,
        prompt: prompt,
      ),
      // Il foglio mostra lo stato della ricevuta, come il dettaglio per le
      // decisioni.
      sheet: const NewTaskSheet(),
    );

    try {
      await _transport.send(start.toJson());
    } on ProtocolDecodeException {
      _pendingStarts.remove(commandId);
      _recordStartRefusal(malformedCommandMessage);
      return false;
    } on Object {
      // Il comando resta in coda: alla prossima apertura dello stream il
      // client chiede all'hub e lo reinvia soltanto se non lo ha registrato.
      state = state.copyWith(
        startNotice: StartNotice(
          commandId: commandId,
          state: CommandState.submitted,
          message: sendFailedMessage,
          productId: productId,
          projectId: projectId,
          isUncertain: true,
        ),
      );
      // Se lo stream è ancora aperto la consultazione riparte da qui; se è
      // caduto, riprende alla prossima apertura.
      _armStartLookup(commandId);
      return false;
    }
    _armStartLookup(commandId);
    return true;
  }

  bool _isStartCommand(String commandId) =>
      _pendingStarts.containsKey(commandId) ||
      state.startNotice?.commandId == commandId;

  static bool _isStartTerminal(CommandState state) => switch (state) {
        CommandState.submitted ||
        CommandState.accepted ||
        CommandState.dispatched =>
          false,
        _ => true,
      };

  bool _startExpired(StartSessionMessage start, int nowMs) {
    final expires = start.expiresAtUnixMs;
    return expires != null && expires <= nowMs;
  }

  /// Applica una ricevuta di avvio, dall'hub o da una consultazione: lo stato
  /// è quello dell'hub, parola per parola. Gli stati in corso si seguono con
  /// la consultazione; con `succeeded` la sessione si apre appena compare.
  void _applyStartReceipt(CommandReceiptBody receipt) {
    final request = _pendingStarts[receipt.commandId];
    final previous = state.startNotice;
    final presentation = describeStartReceipt(
      receipt,
      productId: request?.productId,
    );
    final terminal = _isStartTerminal(receipt.state);
    if (terminal) {
      _pendingStarts.remove(receipt.commandId);
      _cancelStartLookup(receipt.commandId);
      _startResentInStream.remove(receipt.commandId);
    }
    final draft = state.startDraft;
    state = state.copyWith(
      startNotice: StartNotice(
        commandId: receipt.commandId,
        state: receipt.state,
        message: presentation.message,
        productId: request?.productId ?? previous?.productId ?? '',
        projectId: request?.projectId ?? previous?.projectId ?? '',
        errorCode: receipt.error?.code,
        errorDetail: receipt.error?.detail,
        sessionId: receipt.sessionId,
        isUncertain: presentation.isUncertain,
        isError: presentation.isError,
      ),
      startBusy: _pendingStarts.isNotEmpty,
      // L'istruzione è consumata da un avvio riuscito; agente e progetto
      // restano selezionati per il successivo.
      startDraft:
          receipt.state == CommandState.succeeded
          ? StartDraft(productId: draft.productId, projectId: draft.projectId)
          : draft,
    );
    // Con «Affida» aperta il motivo si legge già lì.
    if ((presentation.isError || presentation.isUncertain) &&
        !_isStartSheet(state.sheet)) {
      _showGlobalToast(
        sessionId: receipt.sessionId ?? '',
        text: presentation.message.title,
        isError: true,
      );
    }
    if (receipt.state == CommandState.succeeded && receipt.sessionId != null) {
      final sessionId = receipt.sessionId!;
      if (_sessionViews.containsKey(sessionId)) {
        _revealStartedSession(sessionId);
      } else {
        _sessionsToReveal.add(sessionId);
      }
      return;
    }
    if (!terminal) _armStartLookup(receipt.commandId);
  }

  /// L'hub non ha traccia di un avvio inviato: o non è mai arrivato, o è
  /// stato rifiutato senza registrazione e la ricevuta si è perduta con la
  /// connessione. Il reinvio con lo stesso `commandId` e lo stesso payload è
  /// idempotente (D8 P4): riporta la ricevuta corrente, o il rifiuto, senza
  /// una seconda sessione.
  Future<void> _onStartNotFound(String commandId) async {
    final start = _pendingStarts[commandId];
    if (start == null) return;
    if (_startExpired(start, ref.read(commandClockProvider)())) {
      _pendingStarts.remove(commandId);
      _cancelStartLookup(commandId);
      final previous = state.startNotice;
      if (previous != null && previous.commandId == commandId) {
        final notice = StartNotice(
          commandId: commandId,
          state: CommandState.expired,
          message: startExpiredUnregisteredMessage,
          productId: start.productId,
          projectId: start.projectId,
          isError: true,
        );
        state = state.copyWith(
          startNotice: notice,
          startBusy: _pendingStarts.isNotEmpty,
        );
        _showGlobalToast(
          sessionId: '',
          text: notice.message.title,
          isError: true,
        );
      } else {
        state = state.copyWith(startBusy: _pendingStarts.isNotEmpty);
      }
      return;
    }

    if (_startResentInStream.add(commandId)) {
      try {
        await _transport.send(start.toJson());
      } on Object {
        // Resta in coda: alla prossima apertura dello stream si torna a
        // consultare.
      }
    }
    _armStartLookup(commandId);
  }

  /// Programma la prossima consultazione di un avvio in corso, o lo chiude se
  /// la scadenza del comando è passata. Il client segue l'esito finché la
  /// ricevuta non è finale, senza oltrepassare la vita del comando.
  void _armStartLookup(String commandId) {
    _cancelStartLookup(commandId);
    final start = _pendingStarts[commandId];
    if (_disposed || start == null) return;
    final nowMs = ref.read(commandClockProvider)();
    if (_startExpired(start, nowMs)) {
      _expireStart(commandId);
      return;
    }
    final interval = ref.read(startLookupIntervalProvider).inMilliseconds;
    final expires = start.expiresAtUnixMs;
    final remaining = expires == null ? interval : expires - nowMs;
    final delayMs = remaining < interval ? remaining : interval;
    _startLookupTimers[commandId] = Timer(
      Duration(milliseconds: delayMs < 0 ? 0 : delayMs),
      () {
        _startLookupTimers.remove(commandId);
        _onStartLookupTick(commandId);
      },
    );
  }

  void _onStartLookupTick(String commandId) {
    if (_disposed) return;
    final start = _pendingStarts[commandId];
    if (start == null) return;
    if (_startExpired(start, ref.read(commandClockProvider)())) {
      _expireStart(commandId);
      return;
    }
    // Senza stream aperto la consultazione attende la prossima apertura.
    if (!_streamOpen) return;
    unawaited(_sendLookup(commandId));
    // Senza risposta la consultazione si ripete: la ricevuta non definitiva
    // riprogramma da capo, quella finale la ferma.
    _armStartLookup(commandId);
  }

  Future<void> _sendLookup(String commandId) async {
    _nextMessageCounter += 1;
    try {
      await _transport.send(
        CommandLookupMessage(
          envelope: Envelope(
            surface: ApiSurface.controller,
            version: ProtocolVersion.v1_0,
            id: 'client.lookup.$_nextMessageCounter',
            type: ProtocolMessageType.commandLookup.wireName,
          ),
          commandId: commandId,
        ).toJson(),
      );
    } on Object {
      // Il canale è caduto: si riprende alla prossima apertura dello stream.
    }
  }

  void _cancelStartLookup(String commandId) {
    _startLookupTimers.remove(commandId)?.cancel();
  }

  /// Ogni apertura dello stream riallinea gli avvii in corso all'hub (C4):
  /// nessun reinvio alla cieca, prima la consultazione; chi è già scaduto in
  /// coda non riparte, come per le decisioni (C3-P09).
  Future<void> _recoverPendingStarts() async {
    if (_disposed || _pendingStarts.isEmpty) return;
    final nowMs = ref.read(commandClockProvider)();
    for (final commandId in _pendingStarts.keys.toList(growable: false)) {
      final start = _pendingStarts[commandId];
      if (start == null) continue;
      if (_startExpired(start, nowMs)) {
        _expireStart(commandId);
        continue;
      }
      if (!_streamOpen) return;
      await _sendLookup(commandId);
      _armStartLookup(commandId);
    }
  }

  /// La scadenza del comando è passata senza esito: il client smette di
  /// seguirlo senza cambiare lo stato dell'hub in un fallimento o in un
  /// successo, e lascia partire un avvio nuovo.
  void _expireStart(String commandId) {
    final start = _pendingStarts.remove(commandId);
    _cancelStartLookup(commandId);
    _startResentInStream.remove(commandId);
    final previous = state.startNotice;
    if (start == null ||
        previous == null ||
        previous.commandId != commandId) {
      state = state.copyWith(startBusy: _pendingStarts.isNotEmpty);
      return;
    }
    final StartNotice notice;
    if (previous.state == CommandState.submitted) {
      notice = StartNotice(
        commandId: commandId,
        state: CommandState.expired,
        message: startExpiredInQueueMessage,
        productId: start.productId,
        projectId: start.projectId,
        isError: true,
      );
    } else {
      // Lo stato dell'hub resta quello conosciuto: il client ha smesso di
      // seguirlo e lo dice, senza cambiarlo in un fallimento.
      notice = StartNotice(
        commandId: commandId,
        state: previous.state,
        message: startOutcomeLateMessage(
          previous.state,
          ttlSeconds: commandTimeToLive.inSeconds,
        ),
        productId: start.productId,
        projectId: start.projectId,
        isUncertain: true,
      );
    }
    state = state.copyWith(
      startNotice: notice,
      startBusy: _pendingStarts.isNotEmpty,
    );
  }

  /// Apre la sessione nata come fa la UI per una sessione toccata: dettaglio
  /// e, in Full, riga selezionata. Se l'utente ha aperto un altro foglio
  /// mentre attendeva, l'avviso lo chiama senza sostituirlo.
  void _revealStartedSession(String sessionId) {
    final sheet = state.sheet;
    if (sheet != null && !_isStartSheet(sheet)) {
      _showGlobalToast(
        sessionId: sessionId,
        text: (l10n) => l10n.sessionStartedToast,
      );
      return;
    }
    state = state.copyWith(
      selectedId: sessionId,
      sheet: DetailSheet(sessionId),
    );
  }

  void _recordStartRefusal(UserMessage message, {bool isUncertain = false}) {
    final draft = state.startDraft;
    state = state.copyWith(
      startNotice: StartNotice(
        commandId: 'local',
        state: CommandState.rejected,
        message: message,
        productId: draft.productId ?? '',
        projectId: draft.projectId ?? '',
        isUncertain: isUncertain,
        isError: !isUncertain,
      ),
      startBusy: _pendingStarts.isNotEmpty,
    );
    if (!_isStartSheet(state.sheet)) {
      _showGlobalToast(sessionId: '', text: message.title, isError: true);
    }
  }

  /// Gate Q21 (ADR-040) per un avvio, sempre di classe `high`: sul canale
  /// reale chiede lo sblocco biometrico prima dell'invio. Annullamento =
  /// rinuncia silenziosa; non disponibile o errore = blocco con messaggio;
  /// mai accodato. Sull'hub sintetico non c'è nulla da sbloccare.
  Future<bool> _startUnlock() async {
    if (_transport is! ChannelGrantSource) return true;
    final outcome = await ref.read(deviceUnlockProvider).unlock(
          reason: ref.read(appLocalizationsProvider).biometricConfirmReason,
        );
    switch (outcome) {
      case UnlockOutcome.success:
        return true;
      case UnlockOutcome.cancelled:
        return false;
      case UnlockOutcome.unavailable:
      case UnlockOutcome.error:
        _recordStartRefusal(startUnlockUnavailableMessage);
        return false;
    }
  }

  /// Dimentica il computer, dopo la conferma esplicita della persona
  /// («Dimentica questo computer»).
  ///
  /// Se il canale è aperto, prima chiede al computer di revocare questo
  /// telefono (`hubSelfRevokeProvider`: oggi un'implementazione nulla, perché
  /// il contratto non ha il messaggio; la persona revoca da Totum →
  /// Connessioni). Poi azzera tutto ciò che il telefono sa di quel computer
  /// **e la propria identità**: chiave e certificato nuovi, così la voce
  /// rimasta sul computer, con la chiave vecchia, non ferma l'associazione
  /// successiva. Subito dopo il canale ritenta e trova la custodia senza
  /// computer.
  Future<void> forgetComputer() async {
    if (_transport.isConnected) {
      await ref.read(hubSelfRevokeProvider).revokeSelf();
    }
    await ref
        .read(channelRepositoryProvider)
        .forgetHubsAndResetIdentity();
    try {
      await ref.read(awayRoadProvider).forget();
    } on Object {
      // Senza il computer la chiave non apre nulla.
    }
    _clearOutbox();
    ref.invalidate(hubBindingProvider);
    ref.invalidate(custodyProvider);
    state = state.copyWith(
      sessions: const <Session>[],
      clearSelectedId: true,
      clearSheet: true,
    );
    _resetProjectionForFreshSnapshot();
    _askedQuestions.clear();
    state = state.copyWith(
      drafts: const <String, String>{},
      choices: const <String, Set<int>>{},
    );
    await reconnect();
  }

  /// Simula un nuovo evento dal trasporto fixture (per il menu di ispezione UI).
  void simulateEvent() {
    final source = _transport;
    if (source is SyntheticRequestSource &&
        (source as SyntheticRequestSource).pushSyntheticApprovalRequest()) {
      buzz();
    }
  }
}

final totumProvider =
    NotifierProvider<TotumNotifier, TotumState>(TotumNotifier.new);
