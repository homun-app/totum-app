import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/identity/device_identity.dart';
import 'package:totum_flutter/identity/hub_record.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/transport/bound_channel_transport.dart';
import 'package:totum_flutter/transport/channel_transport.dart';
import 'package:totum_flutter/transport/controller_grants.dart';
import 'package:totum_flutter/transport/totum_transport.dart';

import '../support/language_harness.dart';
import '../transport/support/fake_hub.dart';
import '../transport/support/test_pki.dart';

const String _snapshotCursor = 'c1.g1.s20';

DeviceIdentity _identity(TestPki pki) {
  final key = pki.newKey();
  final certificate = pki.issueClient(key);
  return DeviceIdentity(
    privateKeyDer: key.pkcs8,
    publicKey: key.compressed,
    certificateDer: certificate,
    certificateSha256: certificateSha256(certificate),
    name: DeviceIdentity.defaultName,
    createdAtMs: 1790000000000,
  );
}

ChannelTransport _transport(HubRecord record, DeviceIdentity identity) =>
    ChannelTransport(
      record: record,
      identity: identity,
      connectTimeout: const Duration(seconds: 2),
      exchangeTimeout: const Duration(seconds: 2),
    );

SessionUpdateMessage _sessionEvent(
  String id,
  SessionView view,
) =>
    SessionUpdateMessage(
      envelope: Envelope(
        surface: ApiSurface.controller,
        version: ProtocolVersion.v1_0,
        id: id,
        type: 'sessionUpdate',
      ),
      session: view,
    );

SessionView _workingSession() => const SessionView(
      sessionId: 'totum.session.ch.1',
      productId: 'claude-code',
      projectId: 'p1',
      revision: 1,
      mode: SessionMode.managed,
      state: ProtocolSessionState.working,
      capabilities: ['readStatus'],
    );

SessionView _approvalSession() => const SessionView(
      sessionId: 'totum.session.ch.2',
      productId: 'claude-code',
      projectId: 'p1',
      revision: 2,
      mode: SessionMode.managed,
      state: ProtocolSessionState.approval,
      capabilities: ['readStatus', 'decideApproval', 'reply'],
    );

RequestUpdateMessage _pendingApproval() => const RequestUpdateMessage(
      envelope: Envelope(
        surface: ApiSurface.controller,
        version: ProtocolVersion.v1_0,
        id: 'totum.event.req.ch.1',
        type: 'requestUpdate',
      ),
      request: RequestDescriptor(
        requestId: 'req.ch.1',
        sessionId: 'totum.session.ch.2',
        sessionRevision: 2,
        kind: RequestKind.approval,
        action: StructuredAction(
          description: 'Applica la modifica proposta',
          digest: '0123456789abcdef',
        ),
        risk: RiskClass.low,
        riskBasis: RiskBasis.reported,
        reportedRisk: RiskClass.low,
      ),
      state: RequestState.pending,
      revision: 1,
    );

Map<String, Object?> _snapshotPart({
  required String correlationId,
  required String id,
  required List<ProtocolMessage> events,
  required bool isFinal,
  String? cursor,
}) =>
    StreamSnapshotMessage(
      envelope: Envelope(
        surface: ApiSurface.controller,
        version: ProtocolVersion.v1_0,
        id: id,
        type: 'streamSnapshot',
        correlationId: correlationId,
      ),
      events: events,
      isFinal: isFinal,
      cursor: cursor,
    ).toJson();

/// Hub scriptato: snapshot in due parti alla prima apertura, ripresa sul
/// cursore valido, `resyncRequired(invalidCursor)` sul cursore ignoto.
List<Map<String, Object?>> _respond(Map<String, Object?> open, int connection) {
  if (open['type'] != 'streamOpen') return const [];
  final correlationId = open['id'] as String;
  final cursor = open['cursor'] as String?;
  if (cursor == null) {
    return [
      _snapshotPart(
        correlationId: correlationId,
        id: 'hub.snapshot.$connection.a',
        events: [_sessionEvent('totum.event.ch.snap.1', _workingSession())],
        isFinal: false,
      ),
      _snapshotPart(
        correlationId: correlationId,
        id: 'hub.snapshot.$connection.b',
        events: [
          _sessionEvent('totum.event.ch.snap.2', _approvalSession()),
          _pendingApproval(),
        ],
        isFinal: true,
        cursor: _snapshotCursor,
      ),
    ];
  }
  if (cursor == 'c1.bad.cursor') {
    return [
      ResyncRequiredMessage(
        envelope: Envelope(
          surface: ApiSurface.controller,
          version: ProtocolVersion.v1_0,
          id: 'hub.resync.$connection',
          type: 'resyncRequired',
          correlationId: correlationId,
        ),
        reason: ResyncReason.invalidCursor,
      ).toJson(),
    ];
  }
  return [
    StreamResumedMessage(
      envelope: Envelope(
        surface: ApiSurface.controller,
        version: ProtocolVersion.v1_0,
        id: 'hub.resumed.$connection',
        type: 'streamResumed',
        correlationId: correlationId,
      ),
      cursor: cursor,
      upToDate: true,
    ).toJson(),
  ];
}

/// Il `welcome` di un telefono a cui il computer non ha dato accesso: nessuna
/// destinazione, e facoltativmente la sola azione di avvio.
Map<String, Object?> _noAccessWelcome({List<Object?> actions = const []}) =>
    <String, Object?>{
      ...FakeHub.defaultWelcome(),
      'grants': <String, Object?>{
        'maxClass': 'high',
        'destinations': <Object?>[],
        'kinds': <Object?>[],
        if (actions.isNotEmpty) 'actions': actions,
      },
      'relayCredential': 'c' * 64,
    };

/// Uno snapshot finale vuoto: il telefono non vede alcuna sessione.
List<Map<String, Object?>> _emptySnapshot(
  Map<String, Object?> open,
  int connection,
) {
  if (open['type'] != 'streamOpen') return const [];
  return [
    _snapshotPart(
      correlationId: open['id'] as String,
      id: 'hub.snapshot.$connection.empty',
      events: const <ProtocolMessage>[],
      isFinal: true,
      cursor: 'c1.g3.s0',
    ),
  ];
}

Future<void> _waitFor(
  ProviderContainer container,
  bool Function(TotumState) predicate, {
  String? because,
}) async {
  final watch = Stopwatch()..start();
  while (!predicate(container.read(totumProvider))) {
    if (watch.elapsed > const Duration(seconds: 8)) {
      fail(
        'condizione non raggiunta${because == null ? '' : ' ($because)'}: '
        'stato=${container.read(totumProvider).connectionState}',
      );
    }
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
}

void main() {
  test('C2-P05: snapshot, consegne deduplicate, heartbeat e ripresa dal cursore',
      () async {
    final pki = TestPki();
    final hub = await FakeHub.start(pki: pki, onStreamOpen: _respond);
    addTearDown(hub.close);

    final transport = _transport(hub.record(), _identity(pki));
    final container = ProviderContainer(
      overrides: [
        totumTransportProvider.overrideWithValue(transport),
      ],
    );
    addTearDown(container.dispose);

    container.read(totumProvider);
    await _waitFor(
      container,
      (st) => st.connectionState == ConnectionLifecycleState.streaming,
      because: 'snapshot iniziale',
    );

    final connected = container.read(totumProvider);
    expect(connected.hubName, 'Hub di prova');
    expect(connected.hubMissing, isFalse);
    expect(connected.cursor, _snapshotCursor);
    expect(connected.grants.maxClass, RiskClass.medium);
    expect(connected.grants.destinations, {'hub', 'project:p1'});
    expect(connected.sessions, hasLength(2));

    // C3.1: sul canale reale l'abilitazione segue capability e grant, non la
    // modalità in sola lettura di C2.
    final approval = connected.sessions
        .firstWhere((s) => s.id == 'totum.session.ch.2');
    expect(approval.canApprove, isTrue);
    expect(approval.canReply, isFalse);
    expect(approval.approveUnavailableReason, isNull);
    expect(approval.replyUnavailableReason, isNull);

    // Consegna ripetuta dello stesso evento già proiettato dallo snapshot.
    final duplicated = _sessionEvent(
      'totum.event.ch.snap.1',
      _workingSession(),
    );
    hub.pushDocument(
      StreamDeliveryMessage(
        envelope: const Envelope(
          surface: ApiSurface.controller,
          version: ProtocolVersion.v1_0,
          id: 'hub.delivery.1',
          type: 'streamDelivery',
        ),
        seq: 1,
        cursor: 'c1.g1.s21',
        message: duplicated,
      ).toJson(),
    );
    await _waitFor(
      container,
      (st) => st.deduplicatedCount == 1,
      because: 'deduplica consegna',
    );
    expect(container.read(totumProvider).sessions, hasLength(2));

    hub.pushDocument(
      const HeartbeatMessage(
        envelope: Envelope(
          surface: ApiSurface.controller,
          version: ProtocolVersion.v1_0,
          id: 'hub.heartbeat.1',
          type: 'heartbeat',
        ),
        upToDate: true,
        cursor: 'c1.g1.s30',
      ).toJson(),
    );
    await _waitFor(
      container,
      (st) => st.cursor == 'c1.g1.s30',
      because: 'heartbeat',
    );

    // Riconnessione manuale: riprende dal cursore conservato.
    await container.read(totumProvider.notifier).reconnect();
    await _waitFor(
      container,
      (st) => st.connectionState == ConnectionLifecycleState.streaming,
      because: 'ripresa',
    );
    final opens = hub.received
        .where((doc) => doc['type'] == 'streamOpen')
        .map((doc) => doc['cursor'])
        .toList();
    expect(opens, [null, 'c1.g1.s30']);

    // Cursore ignoto: resyncRequired, nuovo snapshot senza cursore.
    await container.read(totumProvider.notifier).reconnect(
          overrideCursor: 'c1.bad.cursor',
        );
    await _waitFor(
      container,
      (st) =>
          st.lastResyncReason == ResyncReason.invalidCursor &&
          st.connectionState == ConnectionLifecycleState.streaming,
      because: 'resync invalidCursor',
    );
    final finalOpens = hub.received
        .where((doc) => doc['type'] == 'streamOpen')
        .map((doc) => doc['cursor'])
        .toList();
    expect(finalOpens, [null, 'c1.g1.s30', 'c1.bad.cursor', null]);
    final resynced = container.read(totumProvider);
    expect(resynced.cursor, _snapshotCursor);
    expect(resynced.sessions, hasLength(2));
  });

  test('TB-24: sul canale reale grantsChanged riapre l\'handshake e toglie subito le sessioni',
      () async {
    final pki = TestPki();
    var reduced = false;
    const reducedCursor = 'c1.g4.s1';
    final hub = await FakeHub.start(
      pki: pki,
      onStreamOpen: (open, connection) {
        if (open['type'] != 'streamOpen') {
          return const <Map<String, Object?>>[];
        }
        if (!reduced) return _respond(open, connection);
        final correlationId = open['id'] as String;
        return [
          _snapshotPart(
            correlationId: correlationId,
            id: 'hub.snapshot.$connection.reduced',
            events: const <ProtocolMessage>[],
            isFinal: true,
            cursor: reducedCursor,
          ),
        ];
      },
    );
    addTearDown(hub.close);

    final gated = _GatedConnect(_transport(hub.record(), _identity(pki)));
    final container = ProviderContainer(
      overrides: [totumTransportProvider.overrideWithValue(gated)],
    );
    addTearDown(container.dispose);
    container.read(totumProvider);
    await _waitFor(
      container,
      (st) => st.connectionState == ConnectionLifecycleState.streaming,
      because: 'snapshot iniziale',
    );
    final initial = container.read(totumProvider);
    expect(initial.sessions, hasLength(2));
    expect(initial.grants.destinations, {'hub', 'project:p1'});
    expect(gated.grantRevision, 3);

    reduced = true;
    gated.arm();
    hub.setWelcome(<String, Object?>{
      ...FakeHub.defaultWelcome(),
      'grantRevision': 4,
      'grants': <String, Object?>{
        'maxClass': 'low',
        'destinations': <Object?>[
          <String, Object?>{'kind': 'project', 'id': 'p2'},
        ],
        'kinds': <Object?>['input'],
      },
      'relayCredential': 'b' * 64,
    });
    hub.pushDocument(
      const ResyncRequiredMessage(
        envelope: Envelope(
          surface: ApiSurface.controller,
          version: ProtocolVersion.v1_0,
          id: 'hub.resync.tb24',
          type: 'resyncRequired',
        ),
        reason: ResyncReason.grantsChanged,
      ).toJson(),
    );

    await _waitFor(
      container,
      (st) =>
          st.lastResyncReason == ResyncReason.grantsChanged &&
          st.connectionState == ConnectionLifecycleState.resyncing &&
          st.sessions.isEmpty,
      because: 'sessioni rimosse subito',
    );
    final resyncing = container.read(totumProvider);
    expect(resyncing.cursor, isNull);
    expect(resyncing.grants.destinations, isEmpty);
    expect(resyncing.grants.allowedKinds, isEmpty);
    expect(resyncing.grants.maxClass, RiskClass.low);

    final notifier = container.read(totumProvider.notifier);
    expect(notifier.activeRequestForSession('totum.session.ch.2'), isNull);
    await notifier.decide('totum.session.ch.2', 'approve', confirmed: true);
    expect(
      hub.received.where((doc) => doc['type'] == 'commandSubmit'),
      isEmpty,
    );

    gated.release();
    await _waitFor(
      container,
      (st) =>
          st.connectionState == ConnectionLifecycleState.streaming &&
          st.cursor == reducedCursor &&
          st.grants.destinations.contains('project:p2'),
      because: 'snapshot con grant ridotti',
    );
    final finalState = container.read(totumProvider);
    expect(finalState.lastResyncReason, ResyncReason.grantsChanged);
    expect(finalState.sessions, isEmpty);
    expect(finalState.grants.destinations, {'project:p2'});
    expect(finalState.grants.allowedKinds, {RequestKind.input});
    expect(finalState.grants.maxClass, RiskClass.low);
    expect(gated.grants.destinations, {'project:p2'});
    expect(gated.grantRevision, 4);
    expect(
      hub.received
          .where((doc) => doc['type'] == 'streamOpen')
          .map((doc) => doc['cursor'])
          .toList(),
      [null, null],
    );
    expect(
      hub.received.where((doc) => doc['type'] == 'welcomeAck'),
      hasLength(2),
    );
  });

  test(
      'senza accesso il telefono rilegge il registro da solo: i grant che l\'hub '
      'non annuncia arrivano lo stesso', () async {
    // Sul daemon i grant viaggiano solo nel `welcome`, e lo stream si chiude
    // con `grantsChanged` solo se cambiano le destinazioni. Un telefono con
    // nessun accesso che riceve soltanto l'avvio di sessioni non lo saprebbe
    // mai: finché è così, rilegge il registro con un secondo collegamento.
    final pki = TestPki();
    final hub = await FakeHub.start(
      pki: pki,
      welcome: _noAccessWelcome(),
      onStreamOpen: _emptySnapshot,
    );
    addTearDown(hub.close);
    final identity = _identity(pki);
    final record = hub.record();
    // Il trasporto di produzione: ogni collegamento, anche la rilettura,
    // riparte dalla custodia.
    final transport = BoundChannelTransport(
      () async => _transport(record, identity),
    );
    final container = ProviderContainer(
      overrides: [
        totumTransportProvider.overrideWithValue(transport),
        grantsProbeIntervalProvider.overrideWithValue(
          const Duration(milliseconds: 40),
        ),
      ],
    );
    addTearDown(container.dispose);
    int acks() =>
        hub.received.where((doc) => doc['type'] == 'welcomeAck').length;
    int opens() =>
        hub.received.where((doc) => doc['type'] == 'streamOpen').length;

    container.read(totumProvider);
    await _waitFor(
      container,
      (st) =>
          st.connectionState == ConnectionLifecycleState.streaming &&
          st.grants.allowsNothing,
      because: 'stream aperto senza accesso',
    );
    expect(opens(), 1);
    expect(acks(), 1);

    // Finché il registro non cambia, la rilettura non tocca lo stream.
    for (var i = 0; i < 250 && acks() <= 2; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    expect(acks(), greaterThan(2), reason: 'il registro si rilegge');
    expect(opens(), 1, reason: 'lo stream aperto resta quello');
    expect(
      container.read(totumProvider).connectionState,
      ConnectionLifecycleState.streaming,
    );

    // Dal computer si concede soltanto l'avvio di sessioni: le destinazioni
    // restano vuote e l'hub non manda nulla. La rilettura lo vede.
    hub.setWelcome(_noAccessWelcome(actions: <Object?>['startSession']));
    await _waitFor(
      container,
      (st) =>
          st.connectionState == ConnectionLifecycleState.streaming &&
          st.grants.permits(ControllerAction.startSession),
      because: 'avvio concesso, letto dal registro',
    );
    expect(opens(), 2, reason: 'un solo snapshot nuovo');
    final granted = container.read(totumProvider);
    expect(granted.grants.destinations, isEmpty);
    expect(granted.grants.canStartSession, isTrue);

    // Con l'accesso concesso la rilettura smette: nessun altro collegamento.
    hub.setWelcome(<String, Object?>{
      ...FakeHub.defaultWelcome(),
      'grantRevision': 5,
      'relayCredential': 'd' * 64,
    });
    await _waitFor(
      container,
      (st) =>
          st.connectionState == ConnectionLifecycleState.streaming &&
          !st.grants.allowsNothing,
      because: 'accesso concesso',
    );
    final settled = acks();
    await Future<void>.delayed(const Duration(milliseconds: 220));
    expect(acks(), settled);
    expect(
      container.read(totumProvider).grants.destinations,
      {'hub', 'project:p1'},
    );
  });

  test('C2-P08: stato e trasporto non espongono indirizzi né credenziali',
      () async {
    final pki = TestPki();
    final hub = await FakeHub.start(pki: pki, onStreamOpen: _respond);
    addTearDown(hub.close);

    final transport = _transport(hub.record(), _identity(pki));
    final container = ProviderContainer(
      overrides: [totumTransportProvider.overrideWithValue(transport)],
    );
    addTearDown(container.dispose);

    container.read(totumProvider);
    await _waitFor(
      container,
      (st) => st.connectionState == ConnectionLifecycleState.streaming,
      because: 'prima consegna',
    );

    final state = container.read(totumProvider);
    final surfaces = <String>[
      transport.toString(),
      transport.grants.toString(),
      state.hubName ?? '',
      state.cursor ?? '',
      for (final session in state.sessions)
        [
          session.id,
          session.device,
          session.project,
          session.task,
          session.question ?? '',
          session.request?.title ?? '',
          session.request?.command ?? '',
          for (final item in session.timeline) item.text(itL10n),
        ].join('|'),
    ];
    for (final text in surfaces) {
      expect(text, isNot(contains('127.0.0.1')));
      expect(text, isNot(contains(':${hub.port}')));
      expect(text, isNot(contains('a' * 64)));
      expect(text, isNot(contains(hub.serverCertificateSha256)));
    }
    // La credenziale del relay non viene mai rispedita all'hub.
    expect(
      hub.received.where((doc) => doc['type'] == 'welcomeAck'),
      hasLength(1),
    );
  });

  test('C2-P05: il backoff cresce 1, 2, 4, 8, 16 e poi resta a 30 secondi', () {
    expect(
      [for (var attempt = 1; attempt <= 8; attempt++) reconnectBackoff(attempt)],
      const [
        Duration(seconds: 1),
        Duration(seconds: 2),
        Duration(seconds: 4),
        Duration(seconds: 8),
        Duration(seconds: 16),
        Duration(seconds: 30),
        Duration(seconds: 30),
        Duration(seconds: 30),
      ],
    );
  });

  test('C2-P05: una rete che cade riprogramma la ripresa e riprende il flusso',
      () async {
    final pki = TestPki();
    final hub = await FakeHub.start(pki: pki, onStreamOpen: _respond);
    addTearDown(hub.close);

    final inner = _transport(hub.record(), _identity(pki));
    final flaky = _FirstConnectFails(inner);
    final container = ProviderContainer(
      overrides: [
        totumTransportProvider.overrideWithValue(flaky),
      ],
    );
    addTearDown(container.dispose);

    container.read(totumProvider);
    await _waitFor(
      container,
      (st) => st.connectionState == ConnectionLifecycleState.reconnecting,
      because: 'prima caduta',
    );

    // Il primo ritardo reale è 1 secondo e ritenta la connessione.
    await _waitFor(
      container,
      (st) => st.connectionState == ConnectionLifecycleState.streaming,
      because: 'ripresa dopo backoff',
    );
    expect(flaky.connects, 2);
    expect(container.read(totumProvider).hubName, 'Hub di prova');
    expect(container.read(totumProvider).sessions, hasLength(2));

    // Chiusura del canale durante lo stream: nuova caduta, stato di ripresa.
    await inner.close();
    await _waitFor(
      container,
      (st) => st.connectionState == ConnectionLifecycleState.reconnecting,
      because: 'caduta durante lo stream',
    );
  });

  test('C2-P05: revoca e pin diverso sono stati terminali senza ritentativi',
      () async {
    final revoked = _FailingTransport(
      const ChannelTransportException(ChannelCloseReason.revoked, 'revocato'),
    );
    final container = ProviderContainer(
      overrides: [totumTransportProvider.overrideWithValue(revoked)],
    );
    addTearDown(container.dispose);
    container.read(totumProvider);
    await _waitFor(
      container,
      (st) => st.connectionState == ConnectionLifecycleState.revoked,
      because: 'revoca',
    );
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    expect(container.read(totumProvider).connectionState,
        ConnectionLifecycleState.revoked);
    expect(revoked.connects, 1);

    final mismatch = _FailingTransport(
      const ChannelTransportException(
        ChannelCloseReason.pinMismatch,
        'pin diverso',
      ),
    );
    final pinContainer = ProviderContainer(
      overrides: [totumTransportProvider.overrideWithValue(mismatch)],
    );
    addTearDown(pinContainer.dispose);
    pinContainer.read(totumProvider);
    await _waitFor(
      pinContainer,
      (st) => st.connectionState == ConnectionLifecycleState.pinMismatch,
      because: 'pin diverso',
    );
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    expect(pinContainer.read(totumProvider).connectionState,
        ConnectionLifecycleState.pinMismatch);
    expect(mismatch.connects, 1);
  });

  test('C2-P05: senza hub associato lo stato è vuoto e non ritenta', () async {
    final transport = BoundChannelTransport(() async => null);
    final container = ProviderContainer(
      overrides: [totumTransportProvider.overrideWithValue(transport)],
    );
    addTearDown(container.dispose);

    container.read(totumProvider);
    await _waitFor(
      container,
      (st) => st.connectionState == ConnectionLifecycleState.disconnected,
      because: 'nessun hub',
    );
    final state = container.read(totumProvider);
    expect(state.hubMissing, isTrue);
    expect(state.hubName, isNull);
    expect(state.sessions, isEmpty);
    expect(transport.bindingMissing, isTrue);
  });
}

/// Trasporto che può sospendere la connessione successiva al primo snapshot.
final class _GatedConnect implements TotumTransport, ChannelGrantSource {
  _GatedConnect(this._inner);

  final TotumTransport _inner;
  Completer<void>? _gate;

  ChannelGrantSource get _source => _inner as ChannelGrantSource;

  void arm() {
    _gate = Completer<void>();
  }

  void release() {
    final gate = _gate;
    _gate = null;
    gate?.complete();
  }

  @override
  ControllerGrantConfig get grants => _source.grants;

  @override
  int get grantRevision => _source.grantRevision;

  @override
  String get hubName => _source.hubName;

  @override
  bool get isConnected => _inner.isConnected;

  @override
  Future<void> connect() async {
    final gate = _gate;
    if (gate != null) await gate.future;
    await _inner.connect();
  }

  @override
  Future<Map<String, Object?>?> receive() => _inner.receive();

  @override
  Future<void> send(Map<String, Object?> document) => _inner.send(document);

  @override
  Future<void> close() => _inner.close();
}

/// Trasporto che fallisce la prima connessione e poi delega al canale reale.
final class _FirstConnectFails
    implements TotumTransport, ChannelGrantSource {
  _FirstConnectFails(this._inner);

  final TotumTransport _inner;
  int connects = 0;

  ChannelGrantSource get _source => _inner as ChannelGrantSource;

  @override
  ControllerGrantConfig get grants => _source.grants;

  @override
  int get grantRevision => _source.grantRevision;

  @override
  String get hubName => _source.hubName;

  @override
  bool get isConnected => _inner.isConnected;

  @override
  Future<void> connect() async {
    connects += 1;
    if (connects == 1) {
      throw const ChannelTransportException(
        ChannelCloseReason.connectionFailed,
        'prima connessione fallita',
      );
    }
    await _inner.connect();
  }

  @override
  Future<Map<String, Object?>?> receive() => _inner.receive();

  @override
  Future<void> send(Map<String, Object?> document) => _inner.send(document);

  @override
  Future<void> close() => _inner.close();
}

/// Trasporto che rifiuta ogni connessione con un motivo chiuso.
final class _FailingTransport implements TotumTransport {
  _FailingTransport(this.error);

  final ChannelTransportException error;
  int connects = 0;

  @override
  bool get isConnected => false;

  @override
  Future<void> connect() async {
    connects += 1;
    throw error;
  }

  @override
  Future<Map<String, Object?>?> receive() async => throw error;

  @override
  Future<void> send(Map<String, Object?> document) async => throw error;

  @override
  Future<void> close() async {}
}
