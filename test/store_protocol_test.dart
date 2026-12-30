import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/logic/session_mapping.dart';
import 'package:totum_flutter/logic/user_messages.dart';
import 'package:totum_flutter/models/models.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/transport/fixture_transport.dart';

import 'support/language_harness.dart';

Future<void> _pumpMicrotasks([int rounds = 8]) async {
  for (var i = 0; i < rounds; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  group('Riverpod TotumStore with FixtureTransport', () {
    test('maps protocol states (including unknown) and semantic states without faking capabilities', () async {
      final transport = FixtureTransport();
      final container = ProviderContainer(
        overrides: [
          totumTransportProvider.overrideWithValue(transport),
        ],
      );
      addTearDown(container.dispose);

      container.read(totumProvider);
      await _pumpMicrotasks();

      final st = container.read(totumProvider);
      expect(st.connectionState, ConnectionLifecycleState.streaming);
      // Nove nel giornale: la conclusa all'apertura non si elenca.
      expect(st.sessions, hasLength(8));
      expect(st.sessions.map((s) => s.id), isNot(contains('totum.session.8')));

      // Sessione 1: observed, approval con decideApproval ma senza reply (sessionNotPrepared)
      final s1 = st.sessions.firstWhere((s) => s.id == 'totum.session.1');
      expect(s1.status, Status.approval);
      expect(s1.semanticState, SemanticSessionState.waitingForUser);
      expect(s1.canApprove, isTrue);
      expect(s1.canReply, isFalse);
      expect(
        s1.replyUnavailableReason?.text(itL10n),
        unavailableCapabilityReasonLabel(itL10n, 
          UnavailableCapabilityReason.sessionNotPrepared,
        ),
      );
      // I riferimenti conversation/execution restano opachi e intatti
      expect(s1.view?.conversation?.conversationId, 'conv.alpha.1');
      expect(s1.view?.execution?.executionId, '4120:1796398500001');

      // Sessione 4: approval SENZA decideApproval -> canApprove falso + motivo esplicito
      final s4 = st.sessions.firstWhere((s) => s.id == 'totum.session.4');
      expect(s4.status, Status.approval);
      expect(s4.canApprove, isFalse);
      expect(
        s4.approveUnavailableReason?.text(itL10n),
        unavailableCapabilityReasonLabel(itL10n, 
          UnavailableCapabilityReason.sessionNotPrepared,
        ),
      );

      // Sessione 9: stato wire `unknown` -> mappato su token visivo neutro senza fingere azioni
      final s9 = st.sessions.firstWhere((s) => s.id == 'totum.session.9');
      expect(s9.view?.state, ProtocolSessionState.unknown);
      expect(s9.semanticState, SemanticSessionState.unknown);
      expect(s9.isStateUnknown, isTrue);
      expect(s9.status, Status.offline);
      expect(s9.displayStatusLabel(itL10n), 'Stato ignoto');
      expect(s9.canApprove, isFalse);
      expect(s9.canReply, isFalse);
      // Il nome dell'agente è quello del prodotto, mai un marchio inventato:
      // per un prodotto sconosciuto l'identificativo così com'è.
      expect(s9.agentName, 'Reference');
      expect(sessionAgentName(s9), 'Reference');
      expect(
        st.sessions.firstWhere((s) => s.id == 'totum.session.1').agentName,
        'Codex',
      );

      // Verifica mappatura esaustiva degli 8 stati del protocollo sui 7 stati visivi
      expect(
        mapProtocolStateToVisualStatus(ProtocolSessionState.working),
        Status.working,
      );
      expect(
        mapProtocolStateToVisualStatus(ProtocolSessionState.approval),
        Status.approval,
      );
      expect(
        mapProtocolStateToVisualStatus(ProtocolSessionState.input),
        Status.input,
      );
      expect(
        mapProtocolStateToVisualStatus(ProtocolSessionState.completed),
        Status.completed,
      );
      expect(
        mapProtocolStateToVisualStatus(ProtocolSessionState.error),
        Status.error,
      );
      expect(
        mapProtocolStateToVisualStatus(ProtocolSessionState.paused),
        Status.paused,
      );
      expect(
        mapProtocolStateToVisualStatus(ProtocolSessionState.offline),
        Status.offline,
      );
      expect(
        mapProtocolStateToVisualStatus(ProtocolSessionState.unknown),
        Status.offline,
      );
    });

    test('deduplicates repeated stream deliveries by event identifier', () async {
      final transport = FixtureTransport();
      final container = ProviderContainer(
        overrides: [
          totumTransportProvider.overrideWithValue(transport),
        ],
      );
      addTearDown(container.dispose);

      container.read(totumProvider);
      await _pumpMicrotasks();

      final before = container
          .read(totumProvider)
          .sessions
          .firstWhere((s) => s.id == 'totum.session.5');
      final initialTimelineLength = before.timeline.length;

      final updateEvent = SessionUpdateMessage(
        envelope: const Envelope(
          surface: ApiSurface.controller,
          version: ProtocolVersion.v1_0,
          id: 'totum.event.dedup.99',
          type: 'sessionUpdate',
        ),
        session: const SessionView(
          sessionId: 'totum.session.5',
          productId: 'claude-code',
          projectId: 'proj.backend',
          revision: 5,
          mode: SessionMode.managed,
          state: ProtocolSessionState.paused,
          capabilities: ['readStatus'],
        ),
      );

      transport.emitProtocolMessage(
        StreamDeliveryMessage(
          envelope: const Envelope(
            surface: ApiSurface.controller,
            version: ProtocolVersion.v1_0,
            id: 'totum.delivery.a',
            type: 'streamDelivery',
          ),
          seq: 10,
          cursor: 'c1.g1.s99',
          message: updateEvent,
        ),
      );
      // Consegna ripetuta con lo stesso event_id `totum.event.dedup.99`
      transport.emitProtocolMessage(
        StreamDeliveryMessage(
          envelope: const Envelope(
            surface: ApiSurface.controller,
            version: ProtocolVersion.v1_0,
            id: 'totum.delivery.b',
            type: 'streamDelivery',
          ),
          seq: 11,
          cursor: 'c1.g1.s99',
          message: updateEvent,
        ),
      );
      await _pumpMicrotasks();

      final st = container.read(totumProvider);
      final after =
          st.sessions.firstWhere((s) => s.id == 'totum.session.5');
      expect(after.status, Status.paused);
      expect(after.timeline.length, initialTimelineLength + 1);
      expect(st.deduplicatedCount, 1);
    });

    test('resumes from valid cursor and handles all four resyncRequired reasons', () async {
      final transport = FixtureTransport();
      final container = ProviderContainer(
        overrides: [
          totumTransportProvider.overrideWithValue(transport),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(totumProvider.notifier);
      await _pumpMicrotasks();

      final savedCursor = container.read(totumProvider).cursor;
      expect(savedCursor, isNotNull);

      // Disconnessione + evento pubblicato mentre offline + ripresa dal cursore valido
      await transport.close();
      transport.publishStreamDocument(
        const SessionUpdateMessage(
          envelope: Envelope(
            surface: ApiSurface.controller,
            version: ProtocolVersion.v1_0,
            id: 'totum.event.while.offline',
            type: 'sessionUpdate',
          ),
          session: SessionView(
            sessionId: 'totum.session.5',
            productId: 'claude-code',
            projectId: 'proj.backend',
            revision: 6,
            mode: SessionMode.managed,
            state: ProtocolSessionState.completed,
            capabilities: [],
            ended: CompletionReason.completed,
          ),
        ),
      );

      await notifier.reconnect(overrideCursor: savedCursor);
      await _pumpMicrotasks();

      expect(
        container
            .read(totumProvider)
            .sessions
            .firstWhere((s) => s.id == 'totum.session.5')
            .status,
        Status.completed,
      );

      // 1) invalidCursor -> resyncRequired -> nuovo snapshot
      await notifier.reconnect(overrideCursor: 'c999.forged.cursor');
      await _pumpMicrotasks();
      expect(
        container.read(totumProvider).lastResyncReason,
        ResyncReason.invalidCursor,
      );
      expect(
        container.read(totumProvider).connectionState,
        ConnectionLifecycleState.streaming,
      );

      // 2) grantsChanged -> restringe al solo progetto proj.alpha
      transport.updateGrants(
        const ControllerGrantConfig(
          destinations: {'project:proj.alpha'},
        ),
      );
      await _pumpMicrotasks();
      expect(
        container.read(totumProvider).lastResyncReason,
        ResyncReason.grantsChanged,
      );
      expect(
        container
            .read(totumProvider)
            .sessions
            .every((s) => s.project == 'proj.alpha'),
        isTrue,
      );

      // Ripristina grant hub
      transport.updateGrants(ControllerGrantConfig.localTest);
      await _pumpMicrotasks();

      // 3) epochChanged
      transport.advanceEpoch();
      await _pumpMicrotasks();
      expect(
        container.read(totumProvider).lastResyncReason,
        ResyncReason.epochChanged,
      );
      expect(
        container.read(totumProvider).connectionState,
        ConnectionLifecycleState.streaming,
      );

      // 4) retentionExpired
      transport.expireRetentionUpToCurrent();
      await _pumpMicrotasks();
      expect(
        container.read(totumProvider).lastResyncReason,
        ResyncReason.retentionExpired,
      );
      expect(
        container.read(totumProvider).connectionState,
        ConnectionLifecycleState.streaming,
      );
    });

    test('enforces explicit confirmation for high risk and surfaces receipts/errors honestly', () async {
      final transport = FixtureTransport();
      final container = ProviderContainer(
        overrides: [
          totumTransportProvider.overrideWithValue(transport),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(totumProvider.notifier);
      await _pumpMicrotasks();

      // 1) Richiesta `high` (totum.session.2) senza conferma apre ConfirmSheet invece di approvare
      await notifier.decide('totum.session.2', 'approve');
      await _pumpMicrotasks();
      expect(container.read(totumProvider).sheet, isA<ConfirmSheet>());
      expect(
        container
            .read(totumProvider)
            .sessions
            .firstWhere((s) => s.id == 'totum.session.2')
            .status,
        Status.approval,
      );

      // Se forzato senza confirmed=true sul filo, l'hub risponde rejected(confirmationRequired)
      notifier.setSheet(null);
      await notifier.decide(
        'totum.session.2',
        'approve',
        forceSubmitWithoutConfirm: true,
      );
      await _pumpMicrotasks();
      final noticeUnconfirmed = container
          .read(totumProvider)
          .sessions
          .firstWhere((s) => s.id == 'totum.session.2')
          .lastCommandNotice;
      expect(noticeUnconfirmed?.state, CommandState.rejected);
      expect(
        noticeUnconfirmed?.errorCode,
        ProtocolErrorCode.confirmationRequired,
      );

      // Con conferma esplicita (`confirmed: true`) il comando passa e la sessione avanza a working
      await notifier.decide('totum.session.2', 'approve', confirmed: true);
      await _pumpMicrotasks();
      final s2After = container
          .read(totumProvider)
          .sessions
          .firstWhere((s) => s.id == 'totum.session.2');
      expect(s2After.status, Status.working);
      expect(s2After.lastCommandNotice?.state, CommandState.succeeded);

      // 2) Test di tutti i rifiuti/esiti sulla sessione 1 (medium risk) e sessione 3 (input)
      final errorCases = <(SimulatedReceiptBehavior, CommandState, String)>[
        (
          SimulatedReceiptBehavior.alreadyResolved,
          CommandState.rejected,
          'alreadyResolved',
        ),
        (
          SimulatedReceiptBehavior.staleRevision,
          CommandState.rejected,
          'staleRevision',
        ),
        (
          SimulatedReceiptBehavior.digestMismatch,
          CommandState.rejected,
          'digestMismatch',
        ),
        (
          SimulatedReceiptBehavior.permissionDenied,
          CommandState.rejected,
          'permissionDenied',
        ),
        (
          SimulatedReceiptBehavior.expired,
          CommandState.expired,
          'expired',
        ),
      ];

      for (final (behavior, expectedState, expectedToken) in errorCases) {
        transport.nextCommandBehavior = behavior;
        await notifier.decide('totum.session.1', 'approve', confirmed: true);
        await _pumpMicrotasks();
        final s1 = container
            .read(totumProvider)
            .sessions
            .firstWhere((s) => s.id == 'totum.session.1');
        // La richiesta non finge mai di essere stata applicata
        expect(s1.status, Status.approval);
        expect(s1.lastCommandNotice?.state, expectedState);
        // Il codice del contratto sta nel campo tecnico, mai nel titolo.
        expect(s1.lastCommandNotice?.message.code, contains(expectedToken));
        expect(
          s1.lastCommandNotice?.message.title(itL10n),
          isNot(contains(expectedToken)),
        );
      }

      // 3) outcomeUnknown: non presenta né successo né fallimento
      transport.nextCommandBehavior = SimulatedReceiptBehavior.outcomeUnknown;
      await notifier.decide('totum.session.1', 'approve', confirmed: true);
      await _pumpMicrotasks();
      final s1Unknown = container
          .read(totumProvider)
          .sessions
          .firstWhere((s) => s.id == 'totum.session.1');
      expect(s1Unknown.lastCommandNotice?.state, CommandState.outcomeUnknown);
      expect(s1Unknown.lastCommandNotice?.isUncertain, isTrue);
      // Il titolo non parla il protocollo: il codice sta a parte.
      expect(s1Unknown.lastCommandNotice?.message.title(itL10n), 'Esito non confermato.');
      expect(
        s1Unknown.lastCommandNotice?.message.code,
        'outcomeUnknown · noAcknowledgement',
      );

      // 4) Reply su richiesta input valida (totum.session.3)
      await notifier.reply('totum.session.3', 'Pagina dedicata');
      await _pumpMicrotasks();
      final s3 = container
          .read(totumProvider)
          .sessions
          .firstWhere((s) => s.id == 'totum.session.3');
      expect(s3.status, Status.working);
      expect(s3.lastCommandNotice?.state, CommandState.succeeded);
    });

    test('un esito che arriva dopo sostituisce «consegnata» (AD-078)', () async {
      final transport = FixtureTransport();
      final container = ProviderContainer(
        overrides: [totumTransportProvider.overrideWithValue(transport)],
      );
      addTearDown(container.dispose);
      final notifier = container.read(totumProvider.notifier);
      await _pumpMicrotasks();
      Session session() => container
          .read(totumProvider)
          .sessions
          .firstWhere((s) => s.id == 'totum.session.3');

      transport.nextCommandBehavior = SimulatedReceiptBehavior.late;
      await notifier.reply('totum.session.3', 'Pagina dedicata');
      await _pumpMicrotasks();
      expect(session().lastCommandNotice?.state, CommandState.dispatched);
      transport.resolveLateDecision();
      await _pumpMicrotasks();
      expect(session().lastCommandNotice?.state, CommandState.succeeded);
    });
  });
}
