import 'dart:async';
import 'dart:math';
import 'dart:ui' show Locale;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/identity/hub_record.dart';
import 'package:totum_flutter/models/models.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/storage/device_identity_repository.dart';
import 'package:totum_flutter/transport/scenario_hub.dart';
import 'package:totum_flutter/voice/dictation.dart';
import 'package:totum_flutter/voice/dictation_controller.dart';
import 'package:totum_flutter/voice/voice_platform.dart';

import '../support/fake_dictation_engine.dart';
import '../support/fake_secure_records.dart';
import '../support/identity_testing.dart';
import '../support/language_harness.dart';

const _canary = 'CANARY-TB15-client-7f3a9c';

/// Fa girare il ciclo di eventi finché [ready] non è vero, con un tetto.
Future<void> _until(
  bool Function() ready, {
  required String because,
}) async {
  for (var i = 0; i < 200; i++) {
    await pumpEventQueue();
    if (ready()) return;
  }
  fail('condizione non raggiunta: $because');
}

HubRecord _hubRecord() => const HubRecord(
      hubPublicKey: otherCompressedPublicKey,
      certificateSha256: otherCertificateSha256,
      name: 'Mac di casa',
      addresses: ['192.168.1.10:47100'],
      controllerId: '0123456789abcdef0123456789abcdef',
      pairingId: 'fedcba9876543210fedcba9876543210',
      pairedAtMs: 1765537200000,
    );

void main() {
  test(
      'TB-15: contenuti di sessione e bozze restano in memoria e non entrano nella custodia',
      () async {
    final records = FakeSecureRecords();
    final repository = DeviceIdentityRepository(
      records: records,
      clock: () => DateTime.utc(2026, 12, 15, 12),
      random: Random(15),
    );
    await repository.initialize();
    await repository.writeHubs(HubsRegistry([_hubRecord()]));
    final writesBefore = records.writes;

    final hub = ScenarioHub(journal: const <ProtocolMessage>[]);
    hub.raiseApprovalRequest(
      sessionId: 'totum.session.tb15',
      action: 'Azione con segreto $_canary',
      risk: RiskClass.low,
    );
    final container = ProviderContainer(
      overrides: [totumTransportProvider.overrideWithValue(hub.transport)],
    );
    addTearDown(container.dispose);
    addTearDown(hub.transport.close);

    for (var i = 0; i < 200; i++) {
      await pumpEventQueue();
      if (container.read(totumProvider).connectionState ==
          ConnectionLifecycleState.streaming) {
        break;
      }
    }
    final state = container.read(totumProvider);
    expect(state.connectionState, ConnectionLifecycleState.streaming);
    expect(state.sessions, hasLength(1));
    expect(
      state.sessions.single.request?.title ?? state.sessions.single.task,
      contains(_canary),
    );

    // I testi dell'agente (AD-073) arrivano, e vivono soltanto qui.
    hub.transport.emitProtocolMessage(
      const SessionTextsMessage(
        envelope: Envelope(
          surface: ApiSurface.controller,
          version: ProtocolVersion.v1_0,
          id: 'totum.test.texts',
          type: 'sessionTexts',
        ),
        sessions: <SessionText>[
          SessionText(
            sessionId: 'totum.session.tb15',
            title: 'titolo $_canary',
            activity: SessionActivity(
              kind: ActivityKind.execute,
              target: 'comando $_canary',
              startedAtUnixMs: 1,
            ),
            lastMessage: 'messaggio $_canary',
            questions: <SessionQuestion>[
              SessionQuestion(text: 'domanda $_canary'),
            ],
          ),
        ],
      ),
    );
    await _until(
      () => container.read(totumProvider).sessions.single.title != null,
      because: 'i testi sono arrivati',
    );
    final shown = container.read(totumProvider).sessions.single;
    expect(shown.activity?.target, contains(_canary));
    expect(shown.questions, hasLength(1));

    container
        .read(totumProvider.notifier)
        .updateDraft('totum.session.tb15', 'bozza $_canary');
    expect(
      container.read(totumProvider).drafts['totum.session.tb15'],
      'bozza $_canary',
    );

    hub.resolveApprovalRequest('totum.session.tb15');
    for (var i = 0; i < 50; i++) {
      await pumpEventQueue();
    }

    expect(records.writes, writesBefore);
    expect(
      records.values.keys,
      unorderedEquals(<String>[
        DeviceIdentityRepository.deviceRecordKey,
        DeviceIdentityRepository.hubsRecordKey,
      ]),
    );
    for (final value in records.values.values) {
      expect(value, isNot(contains(_canary)));
    }
    expect(
      records.values.values.any((value) => value.contains('totum.session.tb15')),
      isFalse,
    );
  });

  test(
      'TB-15: elenco dei progetti e bozza di avvio restano in memoria e non '
      'entrano nella custodia', () async {
    final records = FakeSecureRecords();
    final repository = DeviceIdentityRepository(
      records: records,
      clock: () => DateTime.utc(2026, 12, 15, 12),
      random: Random(15),
    );
    await repository.initialize();
    await repository.writeHubs(HubsRegistry([_hubRecord()]));
    final writesBefore = records.writes;

    final hub = ScenarioHub.sessionStart(journal: const <ProtocolMessage>[]);
    final container = ProviderContainer(
      overrides: [
        totumTransportProvider.overrideWithValue(hub.transport),
        startLookupIntervalProvider.overrideWithValue(
          const Duration(milliseconds: 20),
        ),
      ],
    );
    addTearDown(container.dispose);
    addTearDown(hub.transport.close);

    for (var i = 0; i < 200; i++) {
      await pumpEventQueue();
      if (container.read(totumProvider).connectionState ==
          ConnectionLifecycleState.streaming) {
        break;
      }
    }
    final notifier = container.read(totumProvider.notifier);
    notifier.setSheet(const NewTaskSheet());
    for (var i = 0; i < 100; i++) {
      await pumpEventQueue();
      if (container.read(totumProvider).projects.status ==
          ProjectCatalogStatus.ready) {
        break;
      }
    }

    // L'elenco arriva dall'hub e la bozza contiene il canarino: vivono nello
    // stato del processo, insieme all'esito di un avvio e alla sessione nata.
    const projectId = 'prj.5e1d9c4b7a3028f6';
    notifier.setStartDraft(
      const StartDraft(
        productId: 'gemini-cli',
        projectId: projectId,
        prompt: 'bozza di avvio $_canary',
      ),
    );
    expect(
      container.read(totumProvider).projects.projects.map((p) => p.projectId),
      contains(projectId),
    );
    await notifier.startSession(
      productId: 'gemini-cli',
      projectId: projectId,
      prompt: 'bozza di avvio $_canary',
    );
    for (var i = 0; i < 200; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
      if (container.read(totumProvider).startNotice?.state ==
          CommandState.succeeded) {
        break;
      }
    }
    final state = container.read(totumProvider);
    expect(state.startNotice?.state, CommandState.succeeded);
    expect(state.sessions, hasLength(1));
    // In memoria il progetto mostra l'etichetta dell'elenco (o, senza
    // etichetta, l'identificativo accorciato): mai un percorso.
    final shown = state.sessions.single.project;
    expect(shown, anyOf('totum-client', 'prj.5e1d9c4b'));
    expect(shown, isNot(contains('/')));
    expect(state.sessions.single.view?.projectId, projectId);

    for (var i = 0; i < 50; i++) {
      await pumpEventQueue();
    }

    expect(records.writes, writesBefore);
    expect(
      records.values.keys,
      unorderedEquals(<String>[
        DeviceIdentityRepository.deviceRecordKey,
        DeviceIdentityRepository.hubsRecordKey,
      ]),
    );
    for (final value in records.values.values) {
      expect(value, isNot(contains(_canary)));
      expect(value, isNot(contains('bozza di avvio')));
      expect(value, isNot(contains(projectId)));
    }
    expect(
      records.values.values.any(
        (value) => value.contains(state.sessions.single.id),
      ),
      isFalse,
    );
  });

  test(
      'TB-15: la trascrizione della dettatura resta in memoria e non entra '
      'nella custodia', () async {
    final records = FakeSecureRecords();
    final repository = DeviceIdentityRepository(
      records: records,
      clock: () => DateTime.utc(2026, 12, 20, 12),
      random: Random(20),
    );
    await repository.initialize();
    await repository.writeHubs(HubsRegistry([_hubRecord()]));
    final writesBefore = records.writes;

    final hub = ScenarioHub(journal: const <ProtocolMessage>[]);
    final engine = FakeDictationEngine();
    final container = ProviderContainer(
      overrides: [
        totumTransportProvider.overrideWithValue(hub.transport),
        dictationEngineProvider.overrideWithValue(engine),
        voicePlatformProvider.overrideWithValue(FakeVoicePlatform()),
        deviceSpeaks(const <Locale>[Locale('it', 'IT')]),
      ],
    );
    addTearDown(container.dispose);
    addTearDown(hub.transport.close);
    await _until(
      () =>
          container.read(totumProvider).connectionState ==
          ConnectionLifecycleState.streaming,
      because: 'stream aperto',
    );

    // Si detta una risposta con dentro il canarino: parziale, poi finale.
    const sessionId = 'totum.session.tb15.voice';
    unawaited(
      container
          .read(dictationProvider.notifier)
          .dictate(const ReplyTarget(sessionId)),
    );
    await _until(
      () => container.read(dictationProvider).phase == DictationPhase.listening,
      because: 'telefono in ascolto',
    );
    engine.emitPartial('risposta dettata $_canary');
    await pumpEventQueue();
    expect(
      container.read(totumProvider).drafts[sessionId],
      'risposta dettata $_canary',
    );
    engine.emitFinal('risposta dettata $_canary');
    await _until(
      () => container.read(dictationProvider).phase == DictationPhase.edit,
      because: 'testo pronto',
    );
    // La trascrizione vive in una bozza e non è mai partita da sola.
    expect(
      container.read(totumProvider).drafts[sessionId],
      'risposta dettata $_canary',
    );
    expect(
      container
          .read(totumProvider)
          .sessions
          .any((s) => s.lastCommandNotice != null),
      isFalse,
    );

    // Chiudendo il foglio la bozza resta in memoria, mai in custodia.
    container.read(totumProvider.notifier).closeSheet();
    await pumpEventQueue();
    expect(container.read(totumProvider).drafts[sessionId], isNotNull);

    await pumpEventQueue();
    expect(records.writes, writesBefore);
    expect(
      records.values.keys,
      unorderedEquals(<String>[
        DeviceIdentityRepository.deviceRecordKey,
        DeviceIdentityRepository.hubsRecordKey,
      ]),
    );
    for (final value in records.values.values) {
      expect(value, isNot(contains(_canary)));
      expect(value, isNot(contains('risposta dettata')));
    }
  });
}
