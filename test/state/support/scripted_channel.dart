import 'dart:async';

import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/transport/channel_transport.dart';
import 'package:totum_flutter/transport/controller_grants.dart';
import 'package:totum_flutter/transport/totum_transport.dart';

/// Grant di un controller che può avviare sessioni (AD-059) sul canale reale.
const ControllerGrantConfig startChannelGrants = ControllerGrantConfig(
  destinations: <String>{'hub'},
  allowedKinds: <RequestKind>{RequestKind.approval, RequestKind.input},
  maxClass: RiskClass.high,
  actions: <ControllerAction>{ControllerAction.startSession},
);

/// Identificatore di progetto dell'elenco locale, per le prove.
const String listedProject = 'prj.5e1d9c4b7a3028f6';

/// Elenco che l'hub scriptato restituisce a `listProjects`.
const List<ProjectSummary> listedProjects = <ProjectSummary>[
  ProjectSummary(
    projectId: 'prj.0f3e8a2c5b7d9146',
    label: 'totum-daemon',
    agents: <String>['claude-code', 'gemini-cli'],
  ),
  ProjectSummary(
    projectId: listedProject,
    label: 'totum-client',
    agents: <String>['gemini-cli'],
  ),
];

int _hubIds = 0;

/// Envelope dell'hub per un documento della superficie B.
Envelope hubEnvelope(String type, {String? correlationId}) {
  _hubIds += 1;
  return Envelope(
    surface: ApiSurface.controller,
    version: ProtocolVersion.v1_0,
    id: 'hub.scripted.$_hubIds',
    type: type,
    correlationId: correlationId,
  );
}

/// Risposta `projectList` correlata alla richiesta.
ProjectListMessage projectListAnswer(
  String requestId, {
  List<ProjectSummary> projects = listedProjects,
  bool truncated = false,
}) =>
    ProjectListMessage(
      envelope: hubEnvelope('projectList', correlationId: requestId),
      projects: projects,
      truncated: truncated,
    );

/// Vista iniziale di una sessione nata da un avvio (AD-059).
SessionUpdateMessage bornSession(
  String sessionId, {
  String productId = 'gemini-cli',
  String projectId = listedProject,
  ProtocolSessionState state = ProtocolSessionState.working,
}) =>
    SessionUpdateMessage(
      envelope: hubEnvelope('sessionUpdate'),
      session: SessionView(
        sessionId: sessionId,
        productId: productId,
        projectId: projectId,
        revision: 0,
        mode: SessionMode.managed,
        state: state,
        capabilities: const <String>[
          'readStatus',
          'receiveApproval',
          'decideApproval',
          'receiveInput',
          'reply',
          'stop',
        ],
      ),
    );

/// Canale scriptato in-process che parla come il canale reale ai fini dello
/// store: espone i grant del `welcome` (dunque il gate biometrico vale) e
/// risponde a ogni `streamOpen`. Nessuna rete, nessun daemon.
///
/// I documenti del client che non sono `streamOpen` passano a [onClient],
/// che decide cosa consegnare; senza hook vengono soltanto registrati.
final class ScriptedChannel
    implements TotumTransport, ChannelGrantSource, ChannelControllerIdentity {
  ScriptedChannel({
    this.snapshotEvents = const <ProtocolMessage>[],
    ControllerGrantConfig grants = startChannelGrants,
    this.hubName = 'Hub di prova',
    this.controllerId = '00112233445566778899aabbccddeeff',
  }) : _grants = grants;

  final List<ProtocolMessage> snapshotEvents;

  ControllerGrantConfig _grants;

  /// Come sul canale vero: senza collegamento non c'è alcun permesso.
  @override
  ControllerGrantConfig get grants =>
      _connected ? _grants : ControllerGrantConfig.none;
  set grants(ControllerGrantConfig value) => _grants = value;

  @override
  final String hubName;

  @override
  final String? controllerId;

  /// Risposte ai documenti del client che non sono `streamOpen`.
  void Function(Map<String, Object?> document)? onClient;

  /// Documenti inviati dal client, in ordine.
  final List<Map<String, Object?>> sent = <Map<String, Object?>>[];

  final List<Map<String, Object?>> _buffer = <Map<String, Object?>>[];
  Completer<Map<String, Object?>?>? _pendingReceiver;
  bool _connected = false;
  int _connections = 0;

  /// Conteggio delle connessioni riuscite: 1 dopo il primo `connect()`.
  int get connections => _connections;

  /// Se vero, lo `streamOpen` resta senza risposta finché non si chiama
  /// [releaseSnapshot]: simula uno stream che non si apre.
  bool holdSnapshot = false;
  Completer<void>? _snapshotGate;

  /// Tipi di documento il cui invio fallisce sul trasporto.
  final Set<String> failSendTypes = <String>{};

  @override
  bool get isConnected => _connected;

  @override
  int get grantRevision => 4;

  Iterable<Map<String, Object?>> ofType(String type) =>
      sent.where((doc) => doc['type'] == type);

  /// Se vero, il computer non si raggiunge.
  bool failConnect = false;

  /// Se c'è, chi si collega aspetta che finisca.
  Completer<void>? connectGate;

  /// Tentativi di connessione, riusciti o no.
  int attempts = 0;

  @override
  Future<void> connect() async {
    attempts += 1;
    if (failConnect) throw StateError('computer non raggiungibile');
    await connectGate?.future;
    _connected = true;
    _connections += 1;
  }

  @override
  Future<void> send(Map<String, Object?> document) async {
    sent.add(document);
    if (failSendTypes.contains(document['type'])) {
      throw StateError('invio fallito: ${document['type']}');
    }
    if (document['type'] != 'streamOpen') {
      onClient?.call(document);
      return;
    }
    final correlationId = document['id'] as String?;
    final cursor = document['cursor'] as String?;
    if (holdSnapshot) {
      _snapshotGate ??= Completer<void>();
      unawaited(
        _snapshotGate!.future.then((_) => _answerOpen(correlationId, cursor)),
      );
      return;
    }
    _answerOpen(correlationId, cursor);
  }

  /// Apre lo stream trattenuto da [holdSnapshot].
  void releaseSnapshot() {
    final gate = _snapshotGate;
    _snapshotGate = null;
    if (gate != null && !gate.isCompleted) gate.complete();
  }

  void _answerOpen(String? correlationId, String? cursor) {
    if (cursor == null) {
      _deliver(
        StreamSnapshotMessage(
          envelope: Envelope(
            surface: ApiSurface.controller,
            version: ProtocolVersion.v1_0,
            id: 'hub.scripted.snapshot.$_connections',
            type: 'streamSnapshot',
            correlationId: correlationId,
          ),
          events: snapshotEvents,
          isFinal: true,
          cursor: 'c1.g1.s9',
        ).toJson(),
      );
      return;
    }
    _deliver(
      StreamResumedMessage(
        envelope: Envelope(
          surface: ApiSurface.controller,
          version: ProtocolVersion.v1_0,
          id: 'hub.scripted.resumed.$_connections',
          type: 'streamResumed',
          correlationId: correlationId,
        ),
        cursor: cursor,
        upToDate: true,
      ).toJson(),
    );
  }

  @override
  Future<Map<String, Object?>?> receive() {
    if (_buffer.isNotEmpty) {
      return Future<Map<String, Object?>?>.value(_buffer.removeAt(0));
    }
    final receiver = Completer<Map<String, Object?>?>();
    _pendingReceiver = receiver;
    return receiver.future;
  }

  @override
  Future<void> close() async {
    _connected = false;
    final receiver = _pendingReceiver;
    _pendingReceiver = null;
    if (receiver != null && !receiver.isCompleted) receiver.complete(null);
  }

  /// Consegna un documento che non viene dal contratto di questa versione.
  void pushRaw(Map<String, Object?> document) => _deliver(document);

  /// La rete cade.
  void drop() => unawaited(close());

  /// Consegna un documento dell'hub sul canale aperto: ricevute, esiti di
  /// consultazione, `resyncRequired`.
  void push(ProtocolMessage message) => _deliver(message.toJson());

  int _deliveries = 0;

  /// Consegna dal vivo un documento dello stream (`sessionUpdate` oppure
  /// `requestUpdate`), come fa l'hub: dentro un `streamDelivery`.
  void deliver(ProtocolMessage document) {
    _deliveries += 1;
    _deliver(
      StreamDeliveryMessage(
        envelope: hubEnvelope('streamDelivery'),
        seq: _deliveries,
        cursor: 'c1.g1.s${9 + _deliveries}',
        message: document,
      ).toJson(),
    );
  }

  /// Simula una caduta del trasporto durante la ricezione: il client
  /// programma la riconnessione automatica con il backoff.
  void failPendingReceive() {
    final receiver = _pendingReceiver;
    if (receiver != null && !receiver.isCompleted) {
      _pendingReceiver = null;
      // Il canale vero, caduto, non è più collegato.
      _connected = false;
      receiver.completeError(Exception('caduta simulata'));
    }
  }

  void _deliver(Map<String, Object?> document) {
    final receiver = _pendingReceiver;
    if (receiver != null && !receiver.isCompleted) {
      _pendingReceiver = null;
      receiver.complete(document);
      return;
    }
    _buffer.add(document);
  }
}
