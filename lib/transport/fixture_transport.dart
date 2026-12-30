import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../protocol/protocol_models.dart';
import 'controller_grants.dart';
import 'frame_codec.dart';
import 'totum_transport.dart';

export 'controller_grants.dart';

/// Esito programmabile per un comando successivo in [FixtureTransport] (per test).
enum SimulatedReceiptBehavior {
  normal,

  /// `dispatched`, e l'esito arriva dopo con [FixtureTransport.resolveLateDecision].
  late,
  alreadyResolved,
  staleRevision,
  digestMismatch,
  confirmationRequired,
  permissionDenied,
  expired,
  outcomeUnknown,
}

/// Esito programmabile del prossimo avvio di sessione in [FixtureTransport]
/// (AD-059). L'hub risponde sempre `dispatched`; l'esito arriva più tardi e
/// il client lo apprende con `commandLookup`.
enum SimulatedStartOutcome {
  /// `succeeded` con l'identificatore della sessione nuova, in `working`.
  started,

  /// `rejected` subito, con l'errore dell'adapter (`operationRejected`).
  rejectedByAdapter,

  /// `failed` senza sessione.
  failed,

  /// `failed` con la sessione che l'agente aveva creato, dichiarata in `error`.
  failedWithSession,

  /// `outcomeUnknown` senza sessione.
  outcomeUnknown,

  /// `outcomeUnknown` con la sessione dichiarata in `unknown`.
  outcomeUnknownWithSession,

  /// L'adapter accetta e non conclude mai: il comando resta `dispatched`.
  neverResolves,
}

/// Consegna della ricevuta di un avvio in [FixtureTransport]: serve a
/// simulare la caduta del canale fra l'invio e la ricevuta.
enum SimulatedStartDelivery {
  /// La ricevuta arriva: è il corso normale.
  receipt,

  /// Il canale cade prima che l'hub registri l'avvio: alla consultazione
  /// successiva il comando risulta sconosciuto.
  dropBeforeReceipt,

  /// L'hub registra l'avvio come `dispatched`, poi il canale cade: alla
  /// consultazione successiva la ricevuta corrente dice `dispatched`.
  dropAfterRegistering,
}

/// Capability della sessione nata da un avvio (AD-059): dichiara ciò che
/// serve a seguirla e a deciderla, e non dichiara `startTask`.
const List<String> _startedSessionCapabilities = <String>[
  'readStatus',
  'receiveApproval',
  'decideApproval',
  'receiveInput',
  'reply',
  'stop',
];

/// Elenco locale predefinito dell'hub sintetico: identificativi opachi, mai
/// percorsi, in ordine di identificativo con agenti distinti e in ordine.
const List<ProjectSummary> defaultFixtureProjects = <ProjectSummary>[
  ProjectSummary(
    projectId: 'prj.0f3e8a2c5b7d9146',
    label: 'totum-daemon',
    agents: <String>['claude-code', 'gemini-cli'],
  ),
  ProjectSummary(
    projectId: 'prj.5e1d9c4b7a3028f6',
    label: 'totum-client',
    agents: <String>['gemini-cli'],
  ),
  ProjectSummary(
    projectId: 'prj.9c4b7a3028f6e1d5',
    agents: <String>['zcode'],
  ),
];

/// Trasporto che può pubblicare una richiesta di prova, per gli strumenti di
/// sviluppo. Lo espone l'hub sintetico, anche visto attraverso un canale.
abstract interface class SyntheticRequestSource {
  /// Pubblica una richiesta di approvazione su una sessione in lavorazione.
  bool pushSyntheticApprovalRequest();
}

/// Trasporto loopback che parla attraverso il framing reale a 4 byte big-endian + JSON.
///
/// Consuma e riproduce documenti conformi al contratto della superficie B,
/// gestendo `streamOpen` (con e senza cursore), `streamSnapshot` a parti,
/// `streamResumed`, `resyncRequired`, `streamDelivery`, `heartbeat`,
/// `commandSubmit` e `commandReceipt` senza rete e senza fingere crittografia.
/// Dall'AD-059 serve anche `listProjects`, `startSession` e la consultazione
/// degli avvii, con gli stessi rifiuti nell'ordine dell'hub vero.
final class FixtureTransport implements TotumTransport, SyntheticRequestSource {
  FixtureTransport({
    List<ProtocolMessage>? initialJournal,
    ControllerGrantConfig grants = ControllerGrantConfig.localTest,
    this.hubFingerprint =
        '0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef',
    this.exchangeTimeout = defaultExchangeTimeout,
    this.nowUnixMs,
    this.snapshotChunkSize = maxSnapshotEvents,
    this.projects = defaultFixtureProjects,
  })  : assert(snapshotChunkSize > 0),
        _grants = grants,
        _journal = <_JournalRecord>[] {
    final seed = initialJournal ?? buildDefaultFixtureJournal();
    for (final msg in seed) {
      _appendJournalDocument(msg);
    }
  }

  final Duration exchangeTimeout;
  final String hubFingerprint;
  final int Function()? nowUnixMs;

  /// Numero massimo di eventi per frame `streamSnapshot`. Il valore
  /// predefinito coincide col limite del contratto; valori più bassi rendono
  /// deterministico lo scenario «snapshot a parti».
  final int snapshotChunkSize;

  /// Elenco locale dei progetti in cui il controller può avviare una sessione
  /// (AD-059): l'hub sintetico lo filtra per grant come fa quello vero.
  List<ProjectSummary> projects;

  ControllerGrantConfig _grants;
  ControllerGrantConfig get grants => _grants;

  final List<_JournalRecord> _journal;
  final Map<String, SessionView> _catalogSessions = <String, SessionView>{};
  final Map<String, RequestUpdateMessage> _catalogRequests =
      <String, RequestUpdateMessage>{};
  final Map<String, CommandReceiptBody> _receiptsByCommandId =
      <String, CommandReceiptBody>{};

  /// Avvii registrati e non ancora conclusi: al più uno per controller.
  final Map<String, _StartInCourse> _startsInCourse = <String, _StartInCourse>{};

  int _epoch = 1;
  int _grantRevision = 1;
  int _retentionFloorSeq = 0;
  int _nextJournalSeq = 0;
  int _nextWireId = 0;
  int _nextDeliverySeq = 1;
  int _nextStartedSession = 0;

  bool _connected = false;
  bool _streamActive = false;

  StreamController<List<int>>? _inboundWire;
  FrameStreamReader? _inboundReader;

  SimulatedReceiptBehavior nextCommandBehavior =
      SimulatedReceiptBehavior.normal;

  /// La ricevuta della prossima azione cominciata dalla persona; senza,
  /// riesce subito.
  CommandReceiptBody Function(String commandId)? nextActionReceipt;

  /// L'esito che la prossima consultazione troverà.
  void settleAction(CommandReceiptBody receipt) =>
      _receiptsByCommandId[receipt.commandId] = receipt;

  /// Esito del prossimo avvio registrato dall'hub sintetico.
  SimulatedStartOutcome nextStartOutcome = SimulatedStartOutcome.started;

  /// A quale consultazione l'avvio in corso si conclude (1: la prima). Con un
  /// valore che non viene mai raggiunto il comando resta `dispatched`.
  int startResolvesOnLookup = 1;

  /// Come viaggia la ricevuta del prossimo avvio.
  SimulatedStartDelivery nextStartDelivery = SimulatedStartDelivery.receipt;

  /// Documenti `startSession` ricevuti, in ordine: servono alle prove per
  /// confrontare identificativo e payload di un reinvio.
  final List<StartSessionMessage> startSessions = <StartSessionMessage>[];

  /// Le sessioni di cui si è chiesta la risposta intera, in ordine, che cosa si
  /// risponde e se si risponde (AD-076).
  final List<String> readMessageRequests = <String>[];
  SessionFullMessage? fullMessage;
  bool answersReadMessage = true;

  /// Le letture della conversazione, in ordine, e che cosa si risponde a
  /// ciascuna; senza [conversation] non si risponde (AD-090).
  final List<ReadConversationMessage> readConversations =
      <ReadConversationMessage>[];
  ConversationPage? Function(String sessionId, String? before)? conversation;

  /// Che cosa si dice dei progetti nuovi (AD-093), il rifiuto del prossimo e i
  /// nomi di quelli nati.
  NewProjects? newProjects;
  NewProjectRefusal? nextNewProjectRefusal;
  final List<String> createdProjects = <String>[];

  /// Identificativi delle richieste `listProjects` ricevute, in ordine.
  final List<String> projectListRequests = <String>[];

  /// Identificativi dei comandi consultati con `commandLookup`, in ordine.
  final List<String> lookups = <String>[];

  /// Sessioni nate dagli avvii, in ordine di nascita.
  final List<SessionView> startedSessions = <SessionView>[];

  /// Vero se un avvio è registrato e non ancora concluso.
  bool get hasStartInCourse => _startsInCourse.isNotEmpty;

  /// Quando vero, la prossima risposta `projectList` dichiara l'elenco
  /// troncato: l'hub accorcia l'elenco se non sta in un messaggio.
  bool projectListTruncated = false;

  @override
  bool get isConnected => _connected;

  /// Vero soltanto quando lo snapshot iniziale è stato emesso e lo stream
  /// consegna gli eventi successivi; utile agli scenari deterministici.
  bool get isStreamActive => _connected && _streamActive;

  String get currentCursor =>
      'c$_epoch.g$_grantRevision.s$_nextJournalSeq';

  @override
  Future<void> connect() async {
    if (_connected) return;
    _inboundWire = StreamController<List<int>>();
    _inboundReader = FrameStreamReader(
      _inboundWire!.stream,
      exchangeTimeout: exchangeTimeout,
    );
    _connected = true;
    _streamActive = false;
    _nextDeliverySeq = 1;
  }

  @override
  Future<void> send(Map<String, Object?> document) async {
    if (!_connected) {
      throw const NotConnectedException();
    }
    // Passa dal codec reale: 4 byte big-endian + UTF-8 JSON con limite 64 KiB.
    final framed = encodeJsonFrame(document);
    final payloadLength = parseDeclaredFrameLength(
      Uint8List.sublistView(framed, 0, frameHeaderBytes),
    );
    final payload = Uint8List.sublistView(
      framed,
      frameHeaderBytes,
      frameHeaderBytes + payloadLength,
    );
    final decodedJson = decodeJsonDocument(payload);
    final decoded = decodeProtocolDocument(decodedJson);
    if (decoded is! SupportedProtocolDocument) {
      await close();
      return;
    }
    await _handleClientMessage(decoded.message);
  }

  @override
  Future<Map<String, Object?>?> receive() async {
    if (!_connected || _inboundReader == null) {
      throw const NotConnectedException();
    }
    final framePayload = await _inboundReader!.readNextFrame();
    if (framePayload == null) return null;
    return decodeJsonDocument(framePayload);
  }

  @override
  Future<void> close() async {
    if (!_connected) return;
    _connected = false;
    _streamActive = false;
    await _inboundReader?.close();
    await _inboundWire?.close();
    _inboundReader = null;
    _inboundWire = null;
  }

  /// Inietta un frame grezzo (incluso header a 4 byte, anche a spezzoni) sul lato ricezione.
  void injectRawInboundChunk(List<int> bytes) {
    final wire = _inboundWire;
    if (!_connected || wire == null || wire.isClosed) return;
    wire.add(bytes);
  }

  /// Emette un documento JSON completo incorniciandolo con 4 byte big-endian.
  void emitRawDocument(Map<String, Object?> document) {
    final framed = encodeJsonFrame(document);
    injectRawInboundChunk(framed);
  }

  void emitProtocolMessage(ProtocolMessage message) {
    emitRawDocument(message.toJson());
  }

  /// Pubblica un evento `sessionUpdate` o `requestUpdate` nel journal e, se lo
  /// stream è aperto e coperto dai grant, lo consegna come `streamDelivery`.
  void publishStreamDocument(ProtocolMessage document) {
    final record = _appendJournalDocument(document);
    if (_connected && _streamActive && _coversRecord(record)) {
      _emitDelivery(record);
    }
  }

  /// Emette un `heartbeat` sullo stream aperto.
  void emitHeartbeat({bool upToDate = true}) {
    if (!_connected || !_streamActive) return;
    final hb = HeartbeatMessage(
      envelope: _newControllerEnvelope(ProtocolMessageType.heartbeat),
      cursor: _nextJournalSeq > 0 ? currentCursor : null,
      upToDate: upToDate,
    );
    emitProtocolMessage(hb);
  }

  /// Cambia i grant del controller, avanza la revisione e notifica `resyncRequired(grantsChanged)`.
  void updateGrants(ControllerGrantConfig nextGrants) {
    _grants = nextGrants;
    _grantRevision += 1;
    if (_connected && _streamActive) {
      _streamActive = false;
      emitProtocolMessage(
        ResyncRequiredMessage(
          envelope: _newControllerEnvelope(ProtocolMessageType.resyncRequired),
          reason: ResyncReason.grantsChanged,
        ),
      );
    }
  }

  /// Simula un azzeramento dell'epoca del journal (`epochChanged`).
  void advanceEpoch() {
    _epoch += 1;
    if (_connected && _streamActive) {
      _streamActive = false;
      emitProtocolMessage(
        ResyncRequiredMessage(
          envelope: _newControllerEnvelope(ProtocolMessageType.resyncRequired),
          reason: ResyncReason.epochChanged,
        ),
      );
    }
  }

  /// Simula l'avanzamento della retention oltre `floorSeq` (`retentionExpired`).
  void expireRetentionUpToCurrent() {
    _retentionFloorSeq = _nextJournalSeq;
    if (_connected && _streamActive) {
      _streamActive = false;
      emitProtocolMessage(
        ResyncRequiredMessage(
          envelope: _newControllerEnvelope(ProtocolMessageType.resyncRequired),
          reason: ResyncReason.retentionExpired,
        ),
      );
    }
  }

  /// Simula l'arrivo di una nuova richiesta di approvazione su una sessione in `working`.
  @override
  bool pushSyntheticApprovalRequest() {
    SessionView? target;
    for (final s in _catalogSessions.values) {
      if (s.state == ProtocolSessionState.working &&
          s.hasCapability('receiveApproval')) {
        target = s;
        break;
      }
    }
    if (target == null) return false;

    final nextRev = target.revision + 1;
    final updatedSession = SessionView(
      sessionId: target.sessionId,
      productId: target.productId,
      projectId: target.projectId,
      revision: nextRev,
      mode: target.mode,
      state: ProtocolSessionState.approval,
      capabilities: target.capabilities,
      unavailableCapabilities: target.unavailableCapabilities,
      conversation: target.conversation,
      execution: target.execution,
    );
    publishStreamDocument(
      SessionUpdateMessage(
        envelope: Envelope(
          surface: ApiSurface.controller,
          version: ProtocolVersion.v1_0,
          id: 'totum.event.${_nextJournalSeq + 1}',
          type: ProtocolMessageType.sessionUpdate.wireName,
        ),
        session: updatedSession,
      ),
    );

    final reqId = 'req.sim.$nextRev';
    publishStreamDocument(
      RequestUpdateMessage(
        envelope: Envelope(
          surface: ApiSurface.controller,
          version: ProtocolVersion.v1_0,
          id: 'totum.event.${_nextJournalSeq + 1}',
          type: ProtocolMessageType.requestUpdate.wireName,
        ),
        request: RequestDescriptor(
          requestId: reqId,
          sessionId: target.sessionId,
          sessionRevision: nextRev,
          kind: RequestKind.approval,
          action: const StructuredAction(
            description: 'Installare dipendenza yaml@2.6 nel workspace',
            digest:
                'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855',
          ),
          explanation:
              'Il runtime richiede il permesso per aggiornare le dipendenze del progetto.',
          risk: RiskClass.medium,
          riskBasis: RiskBasis.reported,
          reportedRisk: RiskClass.medium,
        ),
        state: RequestState.pending,
        revision: nextRev,
      ),
    );
    return true;
  }

  Future<void> _handleClientMessage(ProtocolMessage message) async {
    if (!_streamActive) {
      if (message is! StreamOpenMessage) {
        await close();
        return;
      }
      _handleStreamOpen(message);
      return;
    }

    switch (message) {
      case StreamOpenMessage():
        // Un secondo streamOpen a stream già aperto chiude la connessione (M3.2).
        await close();
      case CommandSubmitMessage():
        _handleCommandSubmit(message);
      case CommandLookupMessage():
        _handleCommandLookup(message);
      case StartSessionMessage():
        await _handleStartSession(message);
      case ListProjectsMessage():
        _handleListProjects(message);
      case CreateProjectMessage():
        _handleCreateProject(message);
      case ReadMessageMessage(:final envelope, :final sessionId):
        readMessageRequests.add(sessionId);
        if (!answersReadMessage) return;
        emitProtocolMessage(
          SessionMessageMessage(
            envelope: _newControllerEnvelope(
              ProtocolMessageType.sessionMessage,
              correlationId: envelope.id,
            ),
            sessionId: sessionId,
            message: fullMessage,
          ),
        );
      case ReadConversationMessage(
          :final envelope,
          :final sessionId,
          :final before
        ):
        readConversations.add(message);
        final conversation = this.conversation;
        if (conversation == null) return;
        emitProtocolMessage(
          SessionConversationMessage(
            envelope: _newControllerEnvelope(
              ProtocolMessageType.sessionConversation,
              correlationId: envelope.id,
            ),
            sessionId: sessionId,
            page: conversation(sessionId, before),
          ),
        );
      default:
        await close();
    }
  }

  /// Dove il controller può avviare una sessione (AD-059), con la stessa regola
  /// dell'hub: una voce per progetto coperto dal grant — `hub` oppure
  /// `project:<id>` — se il grant comprende l'azione e la classe `high`;
  /// altrimenti un elenco vuoto. È una lettura: nulla si journala.
  void _handleListProjects(ListProjectsMessage list) {
    projectListRequests.add(list.envelope.id);
    final visible = <ProjectSummary>[];
    if (_grants.canStartSession) {
      for (final project in projects) {
        if (_grants.coversProject(project.projectId)) visible.add(project);
      }
    }
    final truncated = projectListTruncated;
    projectListTruncated = false;
    emitProtocolMessage(
      ProjectListMessage(
        envelope: _newControllerEnvelope(
          ProtocolMessageType.projectList,
          correlationId: list.envelope.id,
        ),
        projects: visible,
        truncated: truncated,
        newProjects: newProjects,
      ),
    );
  }

  void _handleCreateProject(CreateProjectMessage create) {
    final refusal = newProjects?.approved ?? false
        ? nextNewProjectRefusal
        : NewProjectRefusal.notApproved;
    nextNewProjectRefusal = null;
    String? projectId;
    if (refusal == null) {
      createdProjects.add(create.name);
      projectId =
          'prj.${createdProjects.length.toRadixString(16).padLeft(16, 'f')}';
      projects = <ProjectSummary>[
        ...projects,
        ProjectSummary(
          projectId: projectId,
          label: create.name,
          agents: newProjects!.agents,
        ),
      ]..sort((a, b) => a.projectId.compareTo(b.projectId));
    }
    emitProtocolMessage(
      ProjectCreatedMessage(
        envelope: _newControllerEnvelope(
          ProtocolMessageType.projectCreated,
          correlationId: create.envelope.id,
        ),
        projectId: projectId,
        refusal: refusal,
      ),
    );
  }

  /// Avvio di una sessione a nome del controller (AD-059), nell'ordine
  /// dell'hub vero: i grant precedono ogni altra informazione sul progetto;
  /// poi un comando già registrato restituisce la ricevuta corrente; poi i
  /// rifiuti non registrati, la conferma, la scadenza e il limite di un avvio
  /// in corso. La ricevuta è `dispatched`: l'esito arriva con la consultazione.
  Future<void> _handleStartSession(StartSessionMessage start) async {
    startSessions.add(start);
    final commandId = start.commandId;

    if (!_grants.coversProject(start.projectId)) {
      _replyRejected(
        commandId,
        code: ProtocolErrorCode.permissionDenied,
        retryable: false,
        detail: 'projectNotGranted',
      );
      return;
    }
    if (!_grants.permits(ControllerAction.startSession)) {
      _replyRejected(
        commandId,
        code: ProtocolErrorCode.permissionDenied,
        retryable: false,
        detail: 'actionNotGranted',
      );
      return;
    }
    if (!_grants.allowsRisk(RiskClass.high)) {
      _replyRejected(
        commandId,
        code: ProtocolErrorCode.permissionDenied,
        retryable: false,
        detail: 'classAboveGrant',
      );
      return;
    }

    final existing = _receiptsByCommandId[commandId];
    if (existing != null) {
      emitProtocolMessage(
        CommandReceiptMessage(
          envelope: _newControllerEnvelope(ProtocolMessageType.commandReceipt),
          receipt: existing,
        ),
      );
      return;
    }

    if (!projects.any((p) => p.projectId == start.projectId)) {
      _replyRejected(
        commandId,
        code: ProtocolErrorCode.invalidPayload,
        retryable: false,
        detail: 'projectNotListed',
      );
      return;
    }
    final served = projects.any((p) => p.agents.contains(start.productId));
    if (!served) {
      _replyRejected(
        commandId,
        code: ProtocolErrorCode.targetUnavailable,
        retryable: true,
        detail: 'productUnavailable',
      );
      return;
    }
    if (!start.confirmed) {
      _replyRejected(
        commandId,
        code: ProtocolErrorCode.confirmationRequired,
        retryable: true,
        detail: 'confirmationRequired',
      );
      return;
    }
    final now = nowUnixMs?.call() ?? DateTime.now().millisecondsSinceEpoch;
    if (start.expiresAtUnixMs != null && start.expiresAtUnixMs! <= now) {
      _replyExpired(commandId, persist: true);
      return;
    }
    if (_startsInCourse.isNotEmpty) {
      _replyRejected(
        commandId,
        code: ProtocolErrorCode.rateLimited,
        retryable: true,
        detail: 'startInProgress',
      );
      return;
    }

    final delivery = nextStartDelivery;
    nextStartDelivery = SimulatedStartDelivery.receipt;
    if (delivery == SimulatedStartDelivery.dropBeforeReceipt) {
      await close();
      return;
    }

    final outcome = nextStartOutcome;
    nextStartOutcome = SimulatedStartOutcome.started;
    if (outcome == SimulatedStartOutcome.rejectedByAdapter) {
      final receipt = CommandReceiptBody(
        commandId: commandId,
        state: CommandState.rejected,
        error: const ProtocolError(
          code: ProtocolErrorCode.invalidPayload,
          retryable: false,
          detail: 'operationRejected',
        ),
      );
      _receiptsByCommandId[commandId] = receipt;
      emitProtocolMessage(
        CommandReceiptMessage(
          envelope: _newControllerEnvelope(ProtocolMessageType.commandReceipt),
          receipt: receipt,
        ),
      );
      return;
    }

    // `accepted` poi `dispatched`: il primo è un passaggio interno dell'hub,
    // al controller arriva `dispatched`, senza sessione.
    final dispatched =
        CommandReceiptBody(commandId: commandId, state: CommandState.dispatched);
    _receiptsByCommandId[commandId] = dispatched;
    _startsInCourse[commandId] = _StartInCourse(start: start, outcome: outcome);
    if (delivery == SimulatedStartDelivery.dropAfterRegistering) {
      await close();
      return;
    }
    emitProtocolMessage(
      CommandReceiptMessage(
        envelope: _newControllerEnvelope(ProtocolMessageType.commandReceipt),
        receipt: dispatched,
      ),
    );
  }

  /// Consultazione di un comando (D8 P4): risponde soltanto con la ricevuta
  /// corrente. Per un avvio in corso è la consultazione che ritira l'esito
  /// dall'adapter: conclude il comando e, se l'agente ha creato la sessione,
  /// la dichiara con un `sessionUpdate` prima di rispondere, come l'hub.
  void _handleCommandLookup(CommandLookupMessage lookup) {
    lookups.add(lookup.commandId);
    final inCourse = _startsInCourse[lookup.commandId];
    if (inCourse != null) {
      inCourse.lookups += 1;
      if (inCourse.lookups >= startResolvesOnLookup) {
        _resolveStart(lookup.commandId, inCourse);
      }
    }
    final existing = _receiptsByCommandId[lookup.commandId];
    emitProtocolMessage(
      CommandLookupResultMessage(
        envelope:
            _newControllerEnvelope(ProtocolMessageType.commandLookupResult),
        commandId: lookup.commandId,
        foundReceipt: existing,
      ),
    );
  }

  /// Conclude subito ogni avvio in corso, qualunque sia lo script: serve a
  /// provare un esito che arriva molto più tardi della consultazione.
  void resolveStarts() {
    for (final entry in _startsInCourse.entries.toList(growable: false)) {
      _resolveStart(entry.key, entry.value);
    }
  }

  void _resolveStart(String commandId, _StartInCourse inCourse) {
    _startsInCourse.remove(commandId);
    final start = inCourse.start;
    final CommandReceiptBody receipt;
    switch (inCourse.outcome) {
      case SimulatedStartOutcome.started:
        receipt = CommandReceiptBody(
          commandId: commandId,
          state: CommandState.succeeded,
          outcome: const OperationSucceeded(),
          sessionId: _publishStartedSession(
            start,
            ProtocolSessionState.working,
          ),
        );
      case SimulatedStartOutcome.failedWithSession:
        receipt = CommandReceiptBody(
          commandId: commandId,
          state: CommandState.failed,
          outcome: OperationFailed(
            error: const ProtocolError(
              code: ProtocolErrorCode.adapterFailure,
              retryable: false,
              detail: 'authRequired',
            ),
          ),
          sessionId: _publishStartedSession(start, ProtocolSessionState.error),
        );
      case SimulatedStartOutcome.failed:
        receipt = CommandReceiptBody(
          commandId: commandId,
          state: CommandState.failed,
          outcome: OperationFailed(
            error: const ProtocolError(
              code: ProtocolErrorCode.adapterFailure,
              retryable: false,
              detail: 'authRequired',
            ),
          ),
        );
      case SimulatedStartOutcome.outcomeUnknownWithSession:
        receipt = CommandReceiptBody(
          commandId: commandId,
          state: CommandState.outcomeUnknown,
          outcome: const OperationOutcomeUnknown(
            reason: UnknownOutcomeReason.runtimeUnobservable,
          ),
          sessionId: _publishStartedSession(
            start,
            ProtocolSessionState.unknown,
          ),
        );
      case SimulatedStartOutcome.outcomeUnknown:
        receipt = CommandReceiptBody(
          commandId: commandId,
          state: CommandState.outcomeUnknown,
          outcome: const OperationOutcomeUnknown(
            reason: UnknownOutcomeReason.noAcknowledgement,
          ),
        );
      case SimulatedStartOutcome.neverResolves:
      case SimulatedStartOutcome.rejectedByAdapter:
        return;
    }
    _receiptsByCommandId[commandId] = receipt;
  }

  /// Pubblica la vista della sessione nata (AD-059): revisione zero, modalità
  /// `managed`, il progetto scelto dal telefono — lo stesso identificativo
  /// dell'elenco — e lo stato che l'agente le ha dato.
  String _publishStartedSession(
    StartSessionMessage start,
    ProtocolSessionState state,
  ) {
    _nextStartedSession += 1;
    final sessionId = 'totum.session.started.$_nextStartedSession';
    final view = SessionView(
      sessionId: sessionId,
      productId: start.productId,
      projectId: start.projectId,
      revision: 0,
      mode: SessionMode.managed,
      state: state,
      capabilities: _startedSessionCapabilities,
    );
    startedSessions.add(view);
    publishStreamDocument(
      SessionUpdateMessage(
        envelope: Envelope(
          surface: ApiSurface.controller,
          version: ProtocolVersion.v1_0,
          id: 'totum.event.${_nextJournalSeq + 1}',
          type: ProtocolMessageType.sessionUpdate.wireName,
        ),
        session: view,
      ),
    );
    return sessionId;
  }

  void _handleStreamOpen(StreamOpenMessage open) {
    final correlationId = open.envelope.id;
    final cursor = open.cursor;
    if (cursor == null) {
      _emitSnapshot(correlationId);
      _streamActive = true;
      _nextDeliverySeq = 1;
      return;
    }

    final parsed = _ParsedCursor.tryParse(cursor);
    if (parsed == null) {
      emitProtocolMessage(
        ResyncRequiredMessage(
          envelope: _newControllerEnvelope(
            ProtocolMessageType.resyncRequired,
            correlationId: correlationId,
          ),
          reason: ResyncReason.invalidCursor,
        ),
      );
      return;
    }
    if (parsed.grantRevision != _grantRevision) {
      emitProtocolMessage(
        ResyncRequiredMessage(
          envelope: _newControllerEnvelope(
            ProtocolMessageType.resyncRequired,
            correlationId: correlationId,
          ),
          reason: ResyncReason.grantsChanged,
        ),
      );
      return;
    }
    if (parsed.epoch != _epoch) {
      emitProtocolMessage(
        ResyncRequiredMessage(
          envelope: _newControllerEnvelope(
            ProtocolMessageType.resyncRequired,
            correlationId: correlationId,
          ),
          reason: ResyncReason.epochChanged,
        ),
      );
      return;
    }
    if (parsed.seq > _nextJournalSeq) {
      emitProtocolMessage(
        ResyncRequiredMessage(
          envelope: _newControllerEnvelope(
            ProtocolMessageType.resyncRequired,
            correlationId: correlationId,
          ),
          reason: ResyncReason.invalidCursor,
        ),
      );
      return;
    }
    if (parsed.seq < _retentionFloorSeq) {
      emitProtocolMessage(
        ResyncRequiredMessage(
          envelope: _newControllerEnvelope(
            ProtocolMessageType.resyncRequired,
            correlationId: correlationId,
          ),
          reason: ResyncReason.retentionExpired,
        ),
      );
      return;
    }

    final missed = _journal
        .where((r) => r.seq > parsed.seq && _coversRecord(r))
        .toList(growable: false);

    _streamActive = true;
    _nextDeliverySeq = 1;
    emitProtocolMessage(
      StreamResumedMessage(
        envelope: _newControllerEnvelope(
          ProtocolMessageType.streamResumed,
          correlationId: correlationId,
        ),
        cursor: cursor,
        upToDate: missed.isEmpty,
      ),
    );
    for (final record in missed) {
      _emitDelivery(record);
    }
  }

  void _emitSnapshot(String correlationId) {
    final visible =
        _journal.where(_coversRecord).map((r) => r.document).toList();
    if (visible.isEmpty) {
      emitProtocolMessage(
        StreamSnapshotMessage(
          envelope: _newControllerEnvelope(
            ProtocolMessageType.streamSnapshot,
            correlationId: correlationId,
          ),
          events: const <ProtocolMessage>[],
          isFinal: true,
          cursor: currentCursor,
        ),
      );
      return;
    }

    for (var offset = 0; offset < visible.length; offset += snapshotChunkSize) {
      final end = (offset + snapshotChunkSize < visible.length)
          ? offset + snapshotChunkSize
          : visible.length;
      final isFinal = end == visible.length;
      final chunk = visible.sublist(offset, end);
      emitProtocolMessage(
        StreamSnapshotMessage(
          envelope: _newControllerEnvelope(
            ProtocolMessageType.streamSnapshot,
            correlationId: correlationId,
          ),
          events: chunk,
          isFinal: isFinal,
          cursor: isFinal ? currentCursor : null,
        ),
      );
    }
  }

  void _emitDelivery(_JournalRecord record) {
    final seq = _nextDeliverySeq++;
    emitProtocolMessage(
      StreamDeliveryMessage(
        envelope: _newControllerEnvelope(ProtocolMessageType.streamDelivery),
        seq: seq,
        cursor: 'c$_epoch.g$_grantRevision.s${record.seq}',
        message: record.document,
      ),
    );
  }

  void Function()? _lateDecision;

  /// L'esito tardivo di una decisione `late`: l'hub non lo manda come
  /// ricevuta, chiude la richiesta (AD-078).
  void resolveLateDecision() {
    _lateDecision?.call();
    _lateDecision = null;
  }

  void _handleCommandSubmit(CommandSubmitMessage submit) {
    final existing = _receiptsByCommandId[submit.commandId];
    if (existing != null) {
      emitProtocolMessage(
        CommandReceiptMessage(
          envelope: _newControllerEnvelope(ProtocolMessageType.commandReceipt),
          receipt: existing,
        ),
      );
      return;
    }

    final behavior = nextCommandBehavior;
    nextCommandBehavior = SimulatedReceiptBehavior.normal;

    final session = _catalogSessions[submit.sessionId];
    if (!_grants.coversSession(submit.sessionId, session?.projectId)) {
      _replyRejected(
        submit.commandId,
        code: ProtocolErrorCode.permissionDenied,
        retryable: false,
        detail: 'sessionNotGranted',
      );
      return;
    }

    switch (behavior) {
      case SimulatedReceiptBehavior.alreadyResolved:
        _replyRejected(
          submit.commandId,
          code: ProtocolErrorCode.alreadyResolved,
          retryable: false,
        );
        return;
      case SimulatedReceiptBehavior.staleRevision:
        _replyRejected(
          submit.commandId,
          code: ProtocolErrorCode.staleRevision,
          retryable: false,
        );
        return;
      case SimulatedReceiptBehavior.digestMismatch:
        _replyRejected(
          submit.commandId,
          code: ProtocolErrorCode.staleRevision,
          retryable: false,
          detail: 'digestMismatch',
        );
        return;
      case SimulatedReceiptBehavior.confirmationRequired:
        _replyRejected(
          submit.commandId,
          code: ProtocolErrorCode.confirmationRequired,
          retryable: true,
          detail: 'confirmationRequired',
        );
        return;
      case SimulatedReceiptBehavior.permissionDenied:
        _replyRejected(
          submit.commandId,
          code: ProtocolErrorCode.permissionDenied,
          retryable: false,
          detail: 'classAboveGrant',
        );
        return;
      case SimulatedReceiptBehavior.expired:
        _replyExpired(submit.commandId);
        return;
      case SimulatedReceiptBehavior.outcomeUnknown:
      case SimulatedReceiptBehavior.late:
      case SimulatedReceiptBehavior.normal:
        break;
    }

    final cmd = submit.command;
    // Un'azione che la persona comincia non ha una richiesta (AD-079).
    final action = switch (cmd) {
      InstructCommand(:final confirmed) => ('instruct', confirmed),
      TakeOverCommand(:final confirmed) => ('takeOver', confirmed),
      StopCommand(:final confirmed) => ('stop', confirmed),
      SetAutonomyCommand(:final confirmed) => ('setAutonomy', confirmed),
      WithdrawCommand() => ('withdrawInstruction', true),
      // Non passano dall'agente: nessuna capacità da dichiarare.
      LeaveUnansweredCommand() || AwaitAnswerCommand() => (null, true),
      _ => null,
    };
    if (action case (final capability, final confirmed)?) {
      if (session == null ||
          capability != null && !session.hasCapability(capability)) {
        _replyRejected(
          submit.commandId,
          code: ProtocolErrorCode.unsupportedCapability,
          retryable: false,
        );
        return;
      }
      if (!confirmed) {
        _replyRejected(
          submit.commandId,
          code: ProtocolErrorCode.confirmationRequired,
          retryable: true,
          detail: 'confirmationRequired',
        );
        return;
      }
      final receipt = nextActionReceipt?.call(submit.commandId) ??
          CommandReceiptBody(
            commandId: submit.commandId,
            state: CommandState.succeeded,
            outcome: const OperationSucceeded(),
          );
      nextActionReceipt = null;
      _receiptsByCommandId[submit.commandId] = receipt;
      emitProtocolMessage(
        CommandReceiptMessage(
          envelope: _newControllerEnvelope(ProtocolMessageType.commandReceipt),
          receipt: receipt,
        ),
      );
      return;
    }

    final (
      String requestId,
      int requestRevision,
      String actionDigest,
      bool confirmed,
      RequestKind expectedKind,
    ) = switch (cmd) {
      ApproveCommand() => (
          cmd.requestId,
          cmd.requestRevision,
          cmd.actionDigest,
          cmd.confirmed,
          RequestKind.approval,
        ),
      ApproveAlwaysCommand() => (
          cmd.requestId,
          cmd.requestRevision,
          cmd.actionDigest,
          cmd.confirmed,
          RequestKind.approval,
        ),
      ApproveReadCommand() => (
          cmd.requestId,
          cmd.requestRevision,
          cmd.actionDigest,
          cmd.confirmed,
          RequestKind.approval,
        ),
      RejectCommand() => (
          cmd.requestId,
          cmd.requestRevision,
          cmd.actionDigest,
          cmd.confirmed,
          RequestKind.approval,
        ),
      ReplyCommand() => (
          cmd.requestId,
          cmd.requestRevision,
          cmd.actionDigest,
          cmd.confirmed,
          RequestKind.input,
        ),
      AnswerCommand() => (
          cmd.requestId,
          cmd.requestRevision,
          cmd.actionDigest,
          cmd.confirmed,
          RequestKind.input,
        ),
      InstructCommand() ||
      TakeOverCommand() ||
      StopCommand() ||
      SetAutonomyCommand() ||
      WithdrawCommand() ||
      LeaveUnansweredCommand() ||
      AwaitAnswerCommand() =>
        throw StateError('unreachable'),
    };

    final reqKey = '${submit.sessionId}::$requestId';
    final record = _catalogRequests[reqKey];
    if (record == null) {
      _replyRejected(
        submit.commandId,
        code: ProtocolErrorCode.targetUnavailable,
        retryable: true,
      );
      return;
    }

    if (!record.state.isDecidable) {
      final code = record.state == RequestState.expired
          ? ProtocolErrorCode.requestExpired
          : ProtocolErrorCode.alreadyResolved;
      _replyRejected(submit.commandId, code: code, retryable: false);
      return;
    }

    final now = nowUnixMs?.call() ?? DateTime.now().millisecondsSinceEpoch;
    if (record.request.expiresAtUnixMs != null &&
        record.request.expiresAtUnixMs! <= now) {
      _replyRejected(
        submit.commandId,
        code: ProtocolErrorCode.requestExpired,
        retryable: false,
      );
      return;
    }

    if (requestRevision != record.revision) {
      _replyRejected(
        submit.commandId,
        code: ProtocolErrorCode.staleRevision,
        retryable: false,
      );
      return;
    }
    if (actionDigest != record.request.action.digest) {
      _replyRejected(
        submit.commandId,
        code: ProtocolErrorCode.staleRevision,
        retryable: false,
        detail: 'digestMismatch',
      );
      return;
    }

    if (record.request.kind != expectedKind) {
      _replyRejected(
        submit.commandId,
        code: ProtocolErrorCode.invalidPayload,
        retryable: false,
      );
      return;
    }

    if (session == null) {
      _replyRejected(
        submit.commandId,
        code: ProtocolErrorCode.targetUnavailable,
        retryable: true,
      );
      return;
    }

    final requiredCapability = expectedKind == RequestKind.approval
        ? 'decideApproval'
        : (cmd is AnswerCommand ? 'answerQuestion' : 'reply');
    if (!session.hasCapability(requiredCapability)) {
      _replyRejected(
        submit.commandId,
        code: ProtocolErrorCode.unsupportedCapability,
        retryable: false,
      );
      return;
    }

    if (!_grants.allowsKind(record.request.kind)) {
      _replyRejected(
        submit.commandId,
        code: ProtocolErrorCode.permissionDenied,
        retryable: false,
        detail: 'kindNotGranted',
      );
      return;
    }

    if (!_grants.allowsRisk(record.request.risk)) {
      _replyRejected(
        submit.commandId,
        code: ProtocolErrorCode.permissionDenied,
        retryable: false,
        detail: 'classAboveGrant',
      );
      return;
    }

    if (record.request.risk == RiskClass.high && !confirmed) {
      _replyRejected(
        submit.commandId,
        code: ProtocolErrorCode.confirmationRequired,
        retryable: true,
        detail: 'confirmationRequired',
      );
      return;
    }

    if (submit.expiresAtUnixMs != null && submit.expiresAtUnixMs! <= now) {
      _replyExpired(submit.commandId, persist: true);
      return;
    }

    // 1) Transizione richiesta -> decided
    publishStreamDocument(
      RequestUpdateMessage(
        envelope: Envelope(
          surface: ApiSurface.controller,
          version: ProtocolVersion.v1_0,
          id: 'totum.event.${_nextJournalSeq + 1}',
          type: ProtocolMessageType.requestUpdate.wireName,
        ),
        request: record.request,
        state: RequestState.decided,
        revision: record.revision,
      ),
    );

    if (behavior == SimulatedReceiptBehavior.outcomeUnknown) {
      final unknownReceipt = CommandReceiptBody(
        commandId: submit.commandId,
        state: CommandState.outcomeUnknown,
        outcome: const OperationOutcomeUnknown(
          reason: UnknownOutcomeReason.noAcknowledgement,
        ),
      );
      _receiptsByCommandId[submit.commandId] = unknownReceipt;
      emitProtocolMessage(
        CommandReceiptMessage(
          envelope: _newControllerEnvelope(ProtocolMessageType.commandReceipt),
          receipt: unknownReceipt,
        ),
      );
      publishStreamDocument(
        RequestUpdateMessage(
          envelope: Envelope(
            surface: ApiSurface.controller,
            version: ProtocolVersion.v1_0,
            id: 'totum.event.${_nextJournalSeq + 1}',
            type: ProtocolMessageType.requestUpdate.wireName,
          ),
          request: record.request,
          state: RequestState.outcomeUnknown,
          revision: record.revision,
        ),
      );
      return;
    }

    // 2) Ricevuta succeeded e chiusura richiesta -> applied, più aggiornamento sessione
    final summary = switch (cmd) {
      ApproveCommand() ||
      ApproveAlwaysCommand() ||
      ApproveReadCommand() => 'approval applied',
      RejectCommand() => 'rejection applied',
      ReplyCommand() => 'reply delivered',
      AnswerCommand() => 'answer delivered',
      InstructCommand() ||
      TakeOverCommand() ||
      StopCommand() ||
      SetAutonomyCommand() ||
      WithdrawCommand() ||
      LeaveUnansweredCommand() ||
      AwaitAnswerCommand() => null,
    };
    final receipt = CommandReceiptBody(
      commandId: submit.commandId,
      state: CommandState.succeeded,
      outcome: OperationSucceeded(summary: summary),
    );
    final late = behavior == SimulatedReceiptBehavior.late;
    final first = late
        ? CommandReceiptBody(
            commandId: submit.commandId,
            state: CommandState.dispatched,
          )
        : receipt;
    _receiptsByCommandId[submit.commandId] = first;
    emitProtocolMessage(
      CommandReceiptMessage(
        envelope: _newControllerEnvelope(ProtocolMessageType.commandReceipt),
        receipt: first,
      ),
    );

    void apply() => publishStreamDocument(
          RequestUpdateMessage(
            envelope: Envelope(
              surface: ApiSurface.controller,
              version: ProtocolVersion.v1_0,
              id: 'totum.event.${_nextJournalSeq + 1}',
              type: ProtocolMessageType.requestUpdate.wireName,
            ),
            request: record.request,
            state: RequestState.applied,
            revision: record.revision,
          ),
        );
    if (late) {
      _lateDecision = () {
        _receiptsByCommandId[submit.commandId] = receipt;
        apply();
      };
      return;
    }
    apply();

    final nextState = cmd is RejectCommand
        ? ProtocolSessionState.paused
        : ProtocolSessionState.working;
    publishStreamDocument(
      SessionUpdateMessage(
        envelope: Envelope(
          surface: ApiSurface.controller,
          version: ProtocolVersion.v1_0,
          id: 'totum.event.${_nextJournalSeq + 1}',
          type: ProtocolMessageType.sessionUpdate.wireName,
        ),
        session: SessionView(
          sessionId: session.sessionId,
          productId: session.productId,
          projectId: session.projectId,
          projectLabel: session.projectLabel,
          revision: session.revision + 1,
          mode: session.mode,
          state: nextState,
          capabilities: session.capabilities,
          unavailableCapabilities: session.unavailableCapabilities,
          conversation: session.conversation,
          execution: session.execution,
          ended: session.ended,
        ),
      ),
    );
  }

  void _replyRejected(
    String commandId, {
    required ProtocolErrorCode code,
    required bool retryable,
    String? detail,
  }) {
    final receipt = CommandReceiptBody(
      commandId: commandId,
      state: CommandState.rejected,
      error: ProtocolError(code: code, retryable: retryable, detail: detail),
    );
    emitProtocolMessage(
      CommandReceiptMessage(
        envelope: _newControllerEnvelope(ProtocolMessageType.commandReceipt),
        receipt: receipt,
      ),
    );
  }

  void _replyExpired(String commandId, {bool persist = false}) {
    final receipt = CommandReceiptBody(
      commandId: commandId,
      state: CommandState.expired,
      error: const ProtocolError(
        code: ProtocolErrorCode.requestExpired,
        retryable: false,
      ),
    );
    if (persist) {
      _receiptsByCommandId[commandId] = receipt;
    }
    emitProtocolMessage(
      CommandReceiptMessage(
        envelope: _newControllerEnvelope(ProtocolMessageType.commandReceipt),
        receipt: receipt,
      ),
    );
  }

  _JournalRecord _appendJournalDocument(ProtocolMessage document) {
    if (!document.messageType.isStreamDocument) {
      throw ArgumentError('Only stream documents can enter journal');
    }
    _nextJournalSeq += 1;
    String sessionId;
    String? projectId;
    if (document is SessionUpdateMessage) {
      sessionId = document.session.sessionId;
      projectId = document.session.projectId;
      _catalogSessions[sessionId] = document.session;
    } else if (document is RequestUpdateMessage) {
      sessionId = document.request.sessionId;
      projectId = _catalogSessions[sessionId]?.projectId;
      _catalogRequests['$sessionId::${document.request.requestId}'] = document;
    } else {
      throw ArgumentError('Unsupported stream document');
    }
    final record = _JournalRecord(
      seq: _nextJournalSeq,
      sessionId: sessionId,
      projectId: projectId,
      document: document,
    );
    _journal.add(record);
    return record;
  }

  bool _coversRecord(_JournalRecord record) {
    return _grants.coversSession(record.sessionId, record.projectId);
  }

  Envelope _newControllerEnvelope(
    ProtocolMessageType type, {
    String? correlationId,
  }) {
    _nextWireId += 1;
    return Envelope(
      surface: ApiSurface.controller,
      version: ProtocolVersion.v1_0,
      id: 'totum.${type.wireName}.$_nextWireId',
      type: type.wireName,
      correlationId: correlationId,
    );
  }
}

final class _JournalRecord {
  const _JournalRecord({
    required this.seq,
    required this.sessionId,
    required this.projectId,
    required this.document,
  });

  final int seq;
  final String sessionId;
  final String? projectId;
  final ProtocolMessage document;
}

/// Un avvio registrato dall'hub sintetico e non ancora concluso.
final class _StartInCourse {
  _StartInCourse({required this.start, required this.outcome});

  final StartSessionMessage start;
  final SimulatedStartOutcome outcome;
  int lookups = 0;
}

final class _ParsedCursor {
  const _ParsedCursor({
    required this.epoch,
    required this.grantRevision,
    required this.seq,
  });

  final int epoch;
  final int grantRevision;
  final int seq;

  static final RegExp _pattern = RegExp(r'^c(\d+)\.g(\d+)\.s(\d+)$');

  static _ParsedCursor? tryParse(String token) {
    final m = _pattern.firstMatch(token);
    if (m == null) return null;
    final epoch = int.tryParse(m.group(1)!);
    final grantRev = int.tryParse(m.group(2)!);
    final seq = int.tryParse(m.group(3)!);
    if (epoch == null || grantRev == null || seq == null) return null;
    return _ParsedCursor(epoch: epoch, grantRevision: grantRev, seq: seq);
  }
}

/// Costruisce il journal sintetico predefinito a partire da messaggi conformi
/// alle fixture del contratto della superficie B, coprendo tutti gli stati
/// (inclusi `unknown`, sessioni `observed` con capability assenti e richieste
/// `low`/`medium`/`high`).
List<ProtocolMessage> buildDefaultFixtureJournal() {
  const digestSuite =
      'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855';
  const digestDeploy =
      '0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef';
  const digestInput =
      'abcdef0123456789abcdef0123456789abcdef0123456789abcdef0123456789';

  final rawJsonEvents = <String>[
    // 1. Sessione observed con approvazione medium e reply assente con motivo (come fixture session-update.json)
    jsonEncode({
      'surface': 'controller',
      'version': {'major': 1, 'minor': 0},
      'id': 'totum.event.1',
      'type': 'sessionUpdate',
      'session': {
        'sessionId': 'totum.session.1',
        'productId': 'codex',
        'projectId': 'proj.alpha',
        'revision': 2,
        'mode': 'observed',
        'state': 'approval',
        'conversation': {'conversationId': 'conv.alpha.1'},
        'execution': {'executionId': '4120:1796398500001'},
        'capabilities': ['readStatus', 'receiveApproval', 'decideApproval'],
        'unavailableCapabilities': [
          {'capability': 'reply', 'reason': 'sessionNotPrepared'},
        ],
      },
    }),
    jsonEncode({
      'surface': 'controller',
      'version': {'major': 1, 'minor': 0},
      'id': 'totum.event.2',
      'type': 'requestUpdate',
      'request': {
        'requestId': 'req.approval.1',
        'sessionId': 'totum.session.1',
        'sessionRevision': 2,
        'kind': 'approval',
        'action': {
          'description': 'Run the project test suite',
          'digest': digestSuite,
        },
        'explanation':
            'The runtime needs permission to execute the test command',
        'expiresAtUnixMs': 1893456000000,
        'risk': 'medium',
        'riskBasis': 'reported',
        'reportedRisk': 'medium',
      },
      'state': 'pending',
      'revision': 1,
    }),
    // 2. Sessione Claude Code con richiesta high (policy) -> richiede conferma esplicita
    jsonEncode({
      'surface': 'controller',
      'version': {'major': 1, 'minor': 0},
      'id': 'totum.event.3',
      'type': 'sessionUpdate',
      'session': {
        'sessionId': 'totum.session.2',
        'productId': 'claude-code',
        'projectId': 'proj.infra',
        'revision': 3,
        'mode': 'managed',
        'state': 'approval',
        'conversation': {'conversationId': 'conv.shared'},
        'execution': {'executionId': '4242:1796398588002'},
        'capabilities': [
          'readStatus',
          'receiveApproval',
          'decideApproval',
          'receiveInput',
          'reply',
        ],
      },
    }),
    jsonEncode({
      'surface': 'controller',
      'version': {'major': 1, 'minor': 0},
      'id': 'totum.event.4',
      'type': 'requestUpdate',
      'request': {
        'requestId': 'req.approval.high',
        'sessionId': 'totum.session.2',
        'sessionRevision': 3,
        'kind': 'approval',
        'action': {
          'description': 'Reload production reverse proxy configuration',
          'digest': digestDeploy,
        },
        'explanation':
            'Policy classified this system operation as high risk (explicit confirmation required)',
        'expiresAtUnixMs': 1893456000000,
        'risk': 'high',
        'riskBasis': 'policy',
        'reportedRisk': 'medium',
      },
      'state': 'pending',
      'revision': 1,
    }),
    // 3. Sessione in attesa di risposta (input, risk absent -> high)
    jsonEncode({
      'surface': 'controller',
      'version': {'major': 1, 'minor': 0},
      'id': 'totum.event.5',
      'type': 'sessionUpdate',
      'session': {
        'sessionId': 'totum.session.3',
        'productId': 'cursor',
        'projectId': 'proj.frontend',
        'revision': 1,
        'mode': 'prepared',
        'state': 'input',
        'conversation': {'conversationId': 'conv.front.1'},
        'execution': {'executionId': '5104:1796398600010'},
        'capabilities': ['readStatus', 'receiveInput', 'reply'],
      },
    }),
    jsonEncode({
      'surface': 'controller',
      'version': {'major': 1, 'minor': 0},
      'id': 'totum.event.6',
      'type': 'requestUpdate',
      'request': {
        'requestId': 'req.input.1',
        'sessionId': 'totum.session.3',
        'sessionRevision': 1,
        'kind': 'input',
        'action': {
          'description':
              'Use a modal sheet or a dedicated settings screen?',
          'digest': digestInput,
        },
        'explanation': 'Waiting for user layout choice before generating routes',
        'risk': 'low',
        'riskBasis': 'reported',
        'reportedRisk': 'low',
      },
      'state': 'pending',
      'revision': 1,
    }),
    // 4. Sessione in approval SENZA decideApproval (sola osservazione: pulsante approva nascosto con motivo)
    jsonEncode({
      'surface': 'controller',
      'version': {'major': 1, 'minor': 0},
      'id': 'totum.event.7',
      'type': 'sessionUpdate',
      'session': {
        'sessionId': 'totum.session.4',
        'productId': 'gemini',
        'projectId': 'proj.docs',
        'revision': 1,
        'mode': 'observed',
        'state': 'approval',
        'conversation': {'conversationId': 'conv.docs.1'},
        'execution': {'executionId': '6012:1796398610000'},
        'capabilities': ['readStatus', 'receiveApproval'],
        'unavailableCapabilities': [
          {'capability': 'decideApproval', 'reason': 'sessionNotPrepared'},
          {'capability': 'reply', 'reason': 'notImplemented'},
        ],
      },
    }),
    jsonEncode({
      'surface': 'controller',
      'version': {'major': 1, 'minor': 0},
      'id': 'totum.event.8',
      'type': 'requestUpdate',
      'request': {
        'requestId': 'req.approval.readonly',
        'sessionId': 'totum.session.4',
        'sessionRevision': 1,
        'kind': 'approval',
        'action': {
          'description': 'Write generated API reference files',
          'digest': digestSuite,
        },
        'explanation':
            'Observed terminal session: decide directly in terminal',
        'risk': 'low',
        'riskBasis': 'reported',
        'reportedRisk': 'low',
      },
      'state': 'pending',
      'revision': 1,
    }),
    // 5. Sessione in working (seconda esecuzione della stessa conversazione conv.shared)
    jsonEncode({
      'surface': 'controller',
      'version': {'major': 1, 'minor': 0},
      'id': 'totum.event.9',
      'type': 'sessionUpdate',
      'session': {
        'sessionId': 'totum.session.5',
        'productId': 'claude-code',
        'projectId': 'proj.backend',
        'revision': 4,
        'mode': 'managed',
        'state': 'working',
        'conversation': {'conversationId': 'conv.shared'},
        'execution': {'executionId': '4990:1796398700000'},
        'capabilities': [
          'readStatus',
          'receiveApproval',
          'decideApproval',
          'receiveInput',
          'reply',
        ],
      },
    }),
    // 6. Sessione in error
    jsonEncode({
      'surface': 'controller',
      'version': {'major': 1, 'minor': 0},
      'id': 'totum.event.10',
      'type': 'sessionUpdate',
      'session': {
        'sessionId': 'totum.session.6',
        'productId': 'opencode',
        'projectId': 'proj.api',
        'revision': 2,
        'mode': 'observed',
        'state': 'error',
        'conversation': {'conversationId': 'conv.api.1'},
        'execution': {'executionId': '7100:1796398710000'},
        'capabilities': ['readStatus'],
        'unavailableCapabilities': [
          {'capability': 'reply', 'reason': 'runtimeVersionUnsupported'},
        ],
      },
    }),
    // 7. Sessione in paused
    jsonEncode({
      'surface': 'controller',
      'version': {'major': 1, 'minor': 0},
      'id': 'totum.event.11',
      'type': 'sessionUpdate',
      'session': {
        'sessionId': 'totum.session.7',
        'productId': 'copilot',
        'projectId': 'proj.sdk',
        'revision': 2,
        'mode': 'prepared',
        'state': 'paused',
        'conversation': {'conversationId': 'conv.sdk.1'},
        'execution': {'executionId': '7220:1796398720000'},
        'capabilities': ['readStatus'],
        'unavailableCapabilities': [
          {'capability': 'resume', 'reason': 'previewNotEnabled'},
        ],
      },
    }),
    // 8. Sessione conclusa (come fixture session-update-ended.json)
    jsonEncode({
      'surface': 'controller',
      'version': {'major': 1, 'minor': 0},
      'id': 'totum.event.12',
      'type': 'sessionUpdate',
      'session': {
        'sessionId': 'totum.session.8',
        'productId': 'reference',
        'projectId': 'proj.alpha',
        'revision': 5,
        'mode': 'ended',
        'state': 'completed',
        'capabilities': <String>[],
        'ended': 'completed',
      },
    }),
    // 9. Sessione in stato unknown (M1, AD-027): non finge capacità assenti, mappata sul settimo stato visivo senza confonderla con offline nel testo
    jsonEncode({
      'surface': 'controller',
      'version': {'major': 1, 'minor': 0},
      'id': 'totum.event.13',
      'type': 'sessionUpdate',
      'session': {
        'sessionId': 'totum.session.9',
        'productId': 'reference',
        'projectId': 'proj.lab',
        'revision': 3,
        'mode': 'observed',
        'state': 'unknown',
        'conversation': {'conversationId': 'conv.lab.1'},
        'execution': {'executionId': '8110:1796398750000'},
        'capabilities': ['readStatus'],
        'unavailableCapabilities': [
          {'capability': 'reply', 'reason': 'sessionNotPrepared'},
        ],
      },
    }),
  ];

  return rawJsonEvents.map((raw) {
    final decoded = decodeProtocolJson(raw);
    if (decoded is! SupportedProtocolDocument) {
      throw StateError('Invalid synthetic fixture event');
    }
    return decoded.message;
  }).toList(growable: false);
}
