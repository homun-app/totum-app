import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/logic/user_messages.dart';
import 'package:totum_flutter/models/models.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/transport/fixture_transport.dart';
import 'package:totum_flutter/transport/scenario_hub.dart';

import 'support/language_harness.dart';

Future<void> _pumpMicrotasks([int rounds = 16]) async {
  for (var i = 0; i < rounds; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

ProviderContainer _containerFor(ScenarioHub hub) {
  return ProviderContainer(
    overrides: [
      totumTransportProvider.overrideWithValue(hub.transport),
    ],
  );
}

void main() {
  group('ScenarioHub', () {
    test('consegna lo snapshot iniziale a parti con cursore solo sull\'ultima',
        () async {
      final hub = ScenarioHub(snapshotChunkSize: 2);
      addTearDown(hub.transport.close);
      await hub.transport.connect();
      await hub.transport.send(
        const StreamOpenMessage(
          envelope: Envelope(
            surface: ApiSurface.controller,
            version: ProtocolVersion.v1_0,
            id: 'client.open.scenario',
            type: 'streamOpen',
          ),
        ).toJson(),
      );

      final frames = <StreamSnapshotMessage>[];
      while (true) {
        final raw = await hub.transport.receive();
        final decoded = decodeProtocolDocument(raw!);
        final message = (decoded as SupportedProtocolDocument).message;
        expect(message, isA<StreamSnapshotMessage>());
        frames.add(message as StreamSnapshotMessage);
        if (message.isFinal) break;
      }

      // Journal predefinito: 13 eventi, 2 per frame -> 7 parti.
      expect(frames, hasLength(7));
      for (final frame in frames.take(frames.length - 1)) {
        expect(frame.isFinal, isFalse);
        expect(frame.cursor, isNull);
      }
      expect(frames.last.isFinal, isTrue);
      expect(frames.last.cursor, isNotNull);
      expect(
        frames.expand((frame) => frame.events).length,
        buildDefaultFixtureJournal().length,
      );
      expect(hub.isStreaming, isTrue);
    });

    test('lo store proietta uno snapshot a parti solo al frame finale', () async {
      final hub = ScenarioHub.capabilityGaps(snapshotChunkSize: 2);
      final container = _containerFor(hub);
      addTearDown(container.dispose);
      addTearDown(hub.transport.close);

      container.read(totumProvider);
      await _pumpMicrotasks();

      final state = container.read(totumProvider);
      expect(state.connectionState, ConnectionLifecycleState.streaming);
      expect(state.sessions, hasLength(2));
      expect(state.cursor, hub.cursor);
    });

    test('consegna eventi vivi, heartbeat e ciclo richiesta pendente -> risolta',
        () async {
      final hub = ScenarioHub.capabilityGaps();
      final container = _containerFor(hub);
      addTearDown(container.dispose);
      addTearDown(hub.transport.close);

      container.read(totumProvider);
      await _pumpMicrotasks();

      final requestId = hub.raiseApprovalRequest(
        sessionId: 'totum.session.live',
        action: 'Apply migration 0042',
      );
      await _pumpMicrotasks();

      var session = container
          .read(totumProvider)
          .sessions
          .firstWhere((s) => s.id == 'totum.session.live');
      expect(session.status, Status.approval);
      expect(session.canApprove, isTrue);
      expect(session.request?.requestId, requestId);

      hub.emitHeartbeat();
      await _pumpMicrotasks();
      expect(
        container.read(totumProvider).connectionState,
        ConnectionLifecycleState.streaming,
      );
      expect(container.read(totumProvider).cursor, hub.cursor);

      hub.resolveApprovalRequest('totum.session.live');
      await _pumpMicrotasks();

      session = container
          .read(totumProvider)
          .sessions
          .firstWhere((s) => s.id == 'totum.session.live');
      expect(session.status, Status.working);
      expect(session.canApprove, isFalse);
      expect(session.request, isNull);
      expect(
        session.timeline.map((item) => item.text(itL10n)).join(' '),
        contains('Decisione applicata'),
      );
    });

    test('la gara con alreadyResolved non applica mai la decisione', () async {
      final hub = ScenarioHub.capabilityGaps();
      final container = _containerFor(hub);
      addTearDown(container.dispose);
      addTearDown(hub.transport.close);

      final notifier = container.read(totumProvider.notifier);
      await _pumpMicrotasks();

      hub.raiseApprovalRequest(
        sessionId: 'totum.session.race',
        action: 'Rotate deploy key',
      );
      await _pumpMicrotasks();

      hub.armAlreadyResolvedRace();
      await notifier.decide('totum.session.race', 'approve');
      await _pumpMicrotasks();

      final session = container
          .read(totumProvider)
          .sessions
          .firstWhere((s) => s.id == 'totum.session.race');
      expect(session.status, Status.approval);
      expect(session.canApprove, isTrue);
      expect(session.lastCommandNotice?.state, CommandState.rejected);
      expect(
        session.lastCommandNotice?.errorCode,
        ProtocolErrorCode.alreadyResolved,
      );
    });

    test('riproduce i quattro motivi di resyncRequired', () async {
      final hub = ScenarioHub.capabilityGaps();
      final container = _containerFor(hub);
      addTearDown(container.dispose);
      addTearDown(hub.transport.close);

      final notifier = container.read(totumProvider.notifier);
      await _pumpMicrotasks();

      hub.updateGrants(
        const ControllerGrantConfig(destinations: {'project:proj.docs'}),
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
            .every((s) => s.project == 'proj.docs'),
        isTrue,
      );

      hub.updateGrants(ControllerGrantConfig.localTest);
      await _pumpMicrotasks();
      expect(container.read(totumProvider).sessions, hasLength(2));

      hub.advanceEpoch();
      await _pumpMicrotasks();
      expect(
        container.read(totumProvider).lastResyncReason,
        ResyncReason.epochChanged,
      );

      hub.expireRetention();
      await _pumpMicrotasks();
      expect(
        container.read(totumProvider).lastResyncReason,
        ResyncReason.retentionExpired,
      );

      await notifier.reconnect(overrideCursor: 'non-un-cursore');
      await _pumpMicrotasks();
      expect(
        container.read(totumProvider).lastResyncReason,
        ResyncReason.invalidCursor,
      );
      expect(
        container.read(totumProvider).connectionState,
        ConnectionLifecycleState.streaming,
      );
    });

    test('dichiara unknown e capability assenti con il motivo chiuso', () async {
      final hub = ScenarioHub.capabilityGaps();
      final container = _containerFor(hub);
      addTearDown(container.dispose);
      addTearDown(hub.transport.close);

      container.read(totumProvider);
      await _pumpMicrotasks();

      final state = container.read(totumProvider);
      final unknown = state.sessions
          .firstWhere((s) => s.id == 'totum.session.unknown');
      expect(unknown.isStateUnknown, isTrue);
      expect(unknown.semanticState, SemanticSessionState.unknown);
      expect(unknown.status, Status.offline);
      expect(unknown.displayStatusLabel(itL10n), 'Stato ignoto');
      expect(unknown.canApprove, isFalse);
      expect(unknown.canReply, isFalse);

      final readonly = state.sessions
          .firstWhere((s) => s.id == 'totum.session.readonly');
      expect(readonly.status, Status.approval);
      expect(readonly.canApprove, isFalse);
      expect(readonly.canReply, isFalse);
      expect(
        readonly.approveUnavailableReason?.text(itL10n),
        unavailableCapabilityReasonLabel(
          itL10n,
          UnavailableCapabilityReason.notImplemented,
        ),
      );
      expect(readonly.view?.unavailableReasonFor('decideApproval'),
          UnavailableCapabilityReason.notImplemented);
    });
  });
}
