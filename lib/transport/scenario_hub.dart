import '../protocol/protocol_models.dart';
import 'fixture_transport.dart';

const _scenarioDigest =
    'abcdef0123456789abcdef0123456789abcdef0123456789abcdef0123456789';

/// Journal deterministico per gli scenari UI: una sessione `unknown` (M1) e una
/// sessione in approvazione con `decideApproval` assente e motivata.
List<ProtocolMessage> buildCapabilityGapJournal() {
  return <ProtocolMessage>[
    SessionUpdateMessage(
      envelope: _eventEnvelope('gap.1', ProtocolMessageType.sessionUpdate),
      session: const SessionView(
        sessionId: 'totum.session.unknown',
        productId: 'reference',
        projectId: 'proj.lab',
        revision: 3,
        mode: SessionMode.observed,
        state: ProtocolSessionState.unknown,
        capabilities: <String>['readStatus'],
        unavailableCapabilities: <UnavailableCapability>[
          UnavailableCapability(
            capability: 'reply',
            reason: UnavailableCapabilityReason.sessionNotPrepared,
          ),
        ],
        conversation: OpaqueConversationRef('conv.lab.1'),
        execution: OpaqueExecutionRef('8110:1796398750000'),
      ),
    ),
    SessionUpdateMessage(
      envelope: _eventEnvelope('gap.2', ProtocolMessageType.sessionUpdate),
      session: const SessionView(
        sessionId: 'totum.session.readonly',
        productId: 'gemini',
        projectId: 'proj.docs',
        revision: 1,
        mode: SessionMode.observed,
        state: ProtocolSessionState.approval,
        capabilities: <String>['readStatus', 'receiveApproval'],
        unavailableCapabilities: <UnavailableCapability>[
          UnavailableCapability(
            capability: 'decideApproval',
            reason: UnavailableCapabilityReason.notImplemented,
          ),
          UnavailableCapability(
            capability: 'reply',
            reason: UnavailableCapabilityReason.notImplemented,
          ),
        ],
        conversation: OpaqueConversationRef('conv.docs.1'),
        execution: OpaqueExecutionRef('6012:1796398610000'),
      ),
    ),
    RequestUpdateMessage(
      envelope: _eventEnvelope('gap.3', ProtocolMessageType.requestUpdate),
      request: const RequestDescriptor(
        requestId: 'req.readonly.1',
        sessionId: 'totum.session.readonly',
        sessionRevision: 1,
        kind: RequestKind.approval,
        action: StructuredAction(
          description: 'Write generated API reference files',
          digest: _scenarioDigest,
        ),
        explanation: 'Observed terminal session: decide directly in terminal',
        risk: RiskClass.low,
        riskBasis: RiskBasis.reported,
        reportedRisk: RiskClass.low,
      ),
      state: RequestState.pending,
      revision: 1,
    ),
  ];
}

Envelope _eventEnvelope(String id, ProtocolMessageType type) {
  return Envelope(
    surface: ApiSurface.controller,
    version: ProtocolVersion.v1_0,
    id: 'totum.event.$id',
    type: type.wireName,
  );
}

/// Hub sintetico a scenari sopra [FixtureTransport].
///
/// Il trasporto resta quello vero (framing a 4 byte, journal e cursori); questo
/// oggetto aggiunge script deterministici della superficie B: snapshot a parti
/// tramite `snapshotChunkSize`, consegna di eventi vivi, heartbeat, i quattro
/// motivi di `resyncRequired`, capability assenti con motivo, ciclo di vita di
/// una richiesta e la gara con `alreadyResolved`. Gli identificativi degli
/// eventi sono stabili per tutta la vita dell'istanza.
final class ScenarioHub {
  ScenarioHub({
    List<ProtocolMessage>? journal,
    ControllerGrantConfig grants = ControllerGrantConfig.localTest,
    int snapshotChunkSize = maxSnapshotEvents,
    List<ProjectSummary> projects = defaultFixtureProjects,
  }) : transport = FixtureTransport(
          initialJournal: journal,
          grants: grants,
          snapshotChunkSize: snapshotChunkSize,
          projects: projects,
        );

  /// Grant di un controller che può avviare sessioni (AD-059): copre tutto con
  /// classe `high` e ha l'azione `startSession`. Il `local-test` del daemon non
  /// ce l'ha, dunque resta [ControllerGrantConfig.localTest] senza azioni.
  static const startGrants = ControllerGrantConfig(
    actions: <ControllerAction>{ControllerAction.startSession},
  );

  /// Journal ristretto con una sessione `unknown` e una sessione in
  /// approvazione senza `decideApproval`: utile alla copertura UI.
  factory ScenarioHub.capabilityGaps({int snapshotChunkSize = maxSnapshotEvents}) {
    return ScenarioHub(
      journal: buildCapabilityGapJournal(),
      snapshotChunkSize: snapshotChunkSize,
    );
  }

  /// Hub il cui controller può avviare sessioni (AD-059): l'elenco dei
  /// progetti non è vuoto e un avvio confermato nasce una sessione nuova.
  factory ScenarioHub.sessionStart({
    List<ProtocolMessage>? journal,
    int snapshotChunkSize = maxSnapshotEvents,
    ControllerGrantConfig grants = startGrants,
    List<ProjectSummary> projects = defaultFixtureProjects,
  }) {
    return ScenarioHub(
      journal: journal,
      grants: grants,
      snapshotChunkSize: snapshotChunkSize,
      projects: projects,
    );
  }

  final FixtureTransport transport;

  final Map<String, SessionView> _sessions = <String, SessionView>{};
  /// Quante richieste sono nate: un identificativo non si riusa, come sul
  /// computer vero.
  int _raised = 0;

  final Map<String, (RequestDescriptor, int)> _pendingApprovals =
      <String, (RequestDescriptor, int)>{};
  int _eventCounter = 0;

  ControllerGrantConfig get grants => transport.grants;
  String get cursor => transport.currentCursor;
  bool get isStreaming => transport.isStreamActive;

  /// Pubblica un `sessionUpdate` nel journal; se lo stream è aperto e coperto
  /// dai grant viene consegnato come `streamDelivery`.
  void publishSession(SessionView view) {
    _sessions[view.sessionId] = view;
    transport.publishStreamDocument(
      SessionUpdateMessage(
        envelope: _nextEnvelope(ProtocolMessageType.sessionUpdate),
        session: view,
      ),
    );
  }

  void publishRequest(RequestUpdateMessage update) {
    transport.publishStreamDocument(
      RequestUpdateMessage(
        envelope: _nextEnvelope(ProtocolMessageType.requestUpdate),
        request: update.request,
        state: update.state,
        revision: update.revision,
      ),
    );
  }

  void emitHeartbeat({bool upToDate = true}) {
    transport.emitHeartbeat(upToDate: upToDate);
  }

  /// Apre una richiesta di approvazione pendente su [sessionId], pubblicando
  /// prima la sessione in `approval` e poi la richiesta. Restituisce
  /// l'identificativo della richiesta.
  String raiseApprovalRequest({
    required String sessionId,
    required String action,
    String productId = 'claude-code',
    String projectId = 'proj.alpha',
    RiskClass risk = RiskClass.low,
    RiskBasis riskBasis = RiskBasis.reported,
    int sessionRevision = 1,
  }) {
    publishSession(
      SessionView(
        sessionId: sessionId,
        productId: productId,
        projectId: projectId,
        revision: sessionRevision,
        mode: SessionMode.managed,
        state: ProtocolSessionState.approval,
        capabilities: const <String>[
          'readStatus',
          'receiveApproval',
          'decideApproval',
          'receiveInput',
          'reply',
        ],
      ),
    );

    final request = RequestDescriptor(
      requestId: 'req.scenario.${++_raised}',
      sessionId: sessionId,
      sessionRevision: sessionRevision,
      kind: RequestKind.approval,
      action: StructuredAction(description: action, digest: _scenarioDigest),
      explanation: 'Scenario deterministico dell\'hub sintetico.',
      risk: risk,
      riskBasis: riskBasis,
      reportedRisk: riskBasis == RiskBasis.reported ? risk : null,
    );
    publishRequest(
      RequestUpdateMessage(
        envelope: _nextEnvelope(ProtocolMessageType.requestUpdate),
        request: request,
        state: RequestState.pending,
        revision: 1,
      ),
    );
    _pendingApprovals[sessionId] = (request, 1);
    return request.requestId;
  }

  /// Chiude il ciclo di vita della richiesta aperta su [sessionId]:
  /// `decided` → `applied` e sessione di nuovo in `working`.
  void resolveApprovalRequest(String sessionId) {
    final pending = _pendingApprovals.remove(sessionId);
    final session = _sessions[sessionId];
    if (pending == null || session == null) {
      throw StateError('nessuna richiesta di approvazione aperta su $sessionId');
    }
    final (request, revision) = pending;
    publishRequest(
      RequestUpdateMessage(
        envelope: _nextEnvelope(ProtocolMessageType.requestUpdate),
        request: request,
        state: RequestState.decided,
        revision: revision,
      ),
    );
    publishRequest(
      RequestUpdateMessage(
        envelope: _nextEnvelope(ProtocolMessageType.requestUpdate),
        request: request,
        state: RequestState.applied,
        revision: revision,
      ),
    );
    publishSession(
      SessionView(
        sessionId: session.sessionId,
        productId: session.productId,
        projectId: session.projectId,
        revision: session.revision + 1,
        mode: session.mode,
        state: ProtocolSessionState.working,
        capabilities: session.capabilities,
        unavailableCapabilities: session.unavailableCapabilities,
        conversation: session.conversation,
        execution: session.execution,
      ),
    );
  }

  /// Prepara la gara: il prossimo comando riceve `alreadyResolved`.
  void armAlreadyResolvedRace() {
    transport.nextCommandBehavior = SimulatedReceiptBehavior.alreadyResolved;
  }

  /// Avvii `startSession` ricevuti dall'hub, in ordine.
  List<StartSessionMessage> get startSessions => transport.startSessions;

  /// Sessioni nate dagli avvii, in ordine di nascita.
  List<SessionView> get startedSessions => transport.startedSessions;

  /// Prepara il prossimo avvio (AD-059): [outcome] è l'esito che la
  /// consultazione ritira, [delivery] decide se la ricevuta arriva o il canale
  /// cade, [resolvesOnLookup] a quale consultazione si conclude.
  void armStart({
    SimulatedStartOutcome outcome = SimulatedStartOutcome.started,
    SimulatedStartDelivery delivery = SimulatedStartDelivery.receipt,
    int resolvesOnLookup = 1,
  }) {
    transport.nextStartOutcome = outcome;
    transport.nextStartDelivery = delivery;
    transport.startResolvesOnLookup = resolvesOnLookup;
  }

  /// Conclude subito ogni avvio in corso, qualunque sia lo script.
  void resolveStarts() => transport.resolveStarts();

  /// `resyncRequired(grantsChanged)`: i grant cambiano e lo stream si chiude.
  void updateGrants(ControllerGrantConfig nextGrants) {
    transport.updateGrants(nextGrants);
  }

  /// `resyncRequired(epochChanged)`: nuova epoca del journal.
  void advanceEpoch() {
    transport.advanceEpoch();
  }

  /// `resyncRequired(retentionExpired)`: cursore oltre la finestra di retention.
  void expireRetention() {
    transport.expireRetentionUpToCurrent();
  }

  Envelope _nextEnvelope(ProtocolMessageType type) {
    _eventCounter += 1;
    return Envelope(
      surface: ApiSurface.controller,
      version: ProtocolVersion.v1_0,
      id: 'totum.scenario.${type.wireName}.$_eventCounter',
      type: type.wireName,
    );
  }
}
