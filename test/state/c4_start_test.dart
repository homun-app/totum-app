import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_auth/local_auth.dart';
import 'package:totum_flutter/identity/device_unlock.dart';
import 'package:totum_flutter/logic/start_session.dart';
import 'package:totum_flutter/logic/user_messages.dart';
import 'package:totum_flutter/models/models.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/transport/controller_grants.dart';

import 'support/scripted_channel.dart';

import '../support/language_harness.dart';

const _daemonProject = 'prj.0f3e8a2c5b7d9146';
const _prompt = 'Spiega cosa cambia in questa branch.';
const _digest = '0123456789abcdef';

/// Il foglio dei dettagli di una certa sessione.
Matcher _detailOf(String sessionId) =>
    isA<DetailSheet>().having((sheet) => sheet.id, 'id', sessionId);

/// La stessa ricevuta con l'identificativo del comando a cui si riferisce.
CommandReceiptBody _for(String commandId, CommandReceiptBody body) =>
    CommandReceiptBody(
      commandId: commandId,
      state: body.state,
      outcome: body.outcome,
      error: body.error,
      sessionId: body.sessionId,
    );

CommandReceiptMessage _receipt(String commandId, CommandReceiptBody body) =>
    CommandReceiptMessage(
      envelope: hubEnvelope('commandReceipt'),
      receipt: _for(commandId, body),
    );

CommandReceiptBody _terminal(
  CommandState state, {
  String? sessionId,
  ProtocolErrorCode code = ProtocolErrorCode.requestExpired,
  String? detail,
}) =>
    switch (state) {
      CommandState.rejected => CommandReceiptBody(
          commandId: 'cmd',
          state: state,
          error: ProtocolError(code: code, retryable: false, detail: detail),
        ),
      CommandState.expired => CommandReceiptBody(
          commandId: 'cmd',
          state: state,
          error: const ProtocolError(
            code: ProtocolErrorCode.requestExpired,
            retryable: false,
          ),
        ),
      CommandState.succeeded => CommandReceiptBody(
          commandId: 'cmd',
          state: state,
          outcome: const OperationSucceeded(),
          sessionId: sessionId,
        ),
      CommandState.cancelled => CommandReceiptBody(
          commandId: 'cmd',
          state: state,
        ),
      _ => throw ArgumentError('stato non terminale: $state'),
    };

CommandLookupResultMessage _lookupResult(
  String commandId, {
  CommandReceiptBody? found,
}) =>
    CommandLookupResultMessage(
      envelope: hubEnvelope('commandLookupResult'),
      commandId: commandId,
      foundReceipt: found == null ? null : _for(commandId, found),
    );

SessionUpdateMessage _approvalSession() => SessionUpdateMessage(
      envelope: hubEnvelope('sessionUpdate'),
      session: const SessionView(
        sessionId: 'totum.session.c4.approval',
        productId: 'claude-code',
        projectId: 'p1',
        revision: 3,
        mode: SessionMode.managed,
        state: ProtocolSessionState.approval,
        capabilities: <String>['readStatus', 'decideApproval'],
      ),
    );

RequestUpdateMessage _approvalRequest() => RequestUpdateMessage(
      envelope: hubEnvelope('requestUpdate'),
      request: const RequestDescriptor(
        requestId: 'req.c4.1',
        sessionId: 'totum.session.c4.approval',
        sessionRevision: 3,
        kind: RequestKind.approval,
        action: StructuredAction(
          description: 'Applica la migrazione sul database di prova',
          digest: _digest,
        ),
        risk: RiskClass.low,
        riskBasis: RiskBasis.reported,
        reportedRisk: RiskClass.low,
      ),
      state: RequestState.pending,
      revision: 2,
    );

/// Gate finto: registra ogni chiamata e restituisce l'esito scelto.
DeviceUnlock _unlock({
  bool success = true,
  Object? error,
  List<String>? calls,
}) =>
    DeviceUnlock(
      authenticate: ({
        required String localizedReason,
        required bool biometricOnly,
      }) async {
        calls?.add('$localizedReason|$biometricOnly');
        if (error != null) throw error;
        return success;
      },
    );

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
        'stato=${container.read(totumProvider).connectionState} '
        'avvio=${container.read(totumProvider).startNotice?.state} '
        'elenco=${container.read(totumProvider).projects.status}',
      );
    }
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
}

Future<void> _settle([int rounds = 6]) async {
  for (var i = 0; i < rounds; i++) {
    await Future<void>.delayed(Duration.zero);
  }
  await Future<void>.delayed(const Duration(milliseconds: 30));
}

ProviderContainer _container(
  ScriptedChannel channel, {
  DeviceUnlock? unlock,
  int Function()? clock,
  Duration lookupInterval = const Duration(milliseconds: 40),
  Duration projectsTimeout = const Duration(seconds: 5),
}) {
  // Sul canale scriptato il gate biometrico vale: senza un fake esplicito lo
  // sblocco riesce.
  final gate = unlock ?? _unlock();
  return ProviderContainer(
    overrides: [
      totumTransportProvider.overrideWithValue(channel),
      deviceUnlockProvider.overrideWithValue(gate),
      if (clock != null) commandClockProvider.overrideWithValue(clock),
      startLookupIntervalProvider.overrideWithValue(lookupInterval),
      projectsRequestTimeoutProvider.overrideWithValue(projectsTimeout),
      // L'app parla italiano, come l'app di prima delle lingue.
      ...italianLanguage(),
    ],
  );
}

Future<ProviderContainer> _streaming(ProviderContainer container) async {
  container.read(totumProvider);
  await _waitFor(
    container,
    (st) => st.connectionState == ConnectionLifecycleState.streaming,
    because: 'snapshot iniziale',
  );
  return container;
}

/// Risponde all'elenco con l'elenco di prova.
void answerProjects(ScriptedChannel channel) {
  channel.onClient = (doc) {
    if (doc['type'] == 'listProjects') {
      channel.push(projectListAnswer(doc['id'] as String));
    }
  };
}

void main() {
  group('AD-059: elenco dei progetti', () {
    test('C4-P01: si chiede a stream aperto, all\'apertura del foglio, ed è '
        'correlato all\'id della richiesta', () async {
      final channel = ScriptedChannel();
      answerProjects(channel);
      final container = _container(channel);
      addTearDown(container.dispose);
      await _streaming(container);

      // Lo snapshot finale da sé non chiede l'elenco.
      await _settle();
      expect(channel.ofType('listProjects'), isEmpty);
      expect(
        container.read(totumProvider).projects.status,
        ProjectCatalogStatus.idle,
      );

      container.read(totumProvider.notifier).setSheet(const NewTaskSheet());
      await _waitFor(
        container,
        (st) => st.projects.status == ProjectCatalogStatus.ready,
        because: 'elenco arrivato',
      );
      final catalog = container.read(totumProvider).projects;
      expect(
        catalog.projects.map((p) => p.projectId).toList(),
        [_daemonProject, listedProject],
      );
      expect(catalog.projects.first.label, 'totum-daemon');
      expect(catalog.truncated, isFalse);

      final request = channel.ofType('listProjects').single;
      expect(request.keys.toSet(), {'surface', 'version', 'id', 'type'});
      expect(request['type'], 'listProjects');

      // Una risposta non correlata alla richiesta in corso si ignora.
      channel.push(
        projectListAnswer(
          'client.projects.other',
          projects: const <ProjectSummary>[],
        ),
      );
      await _settle();
      expect(
        container.read(totumProvider).projects.projects,
        hasLength(2),
      );

      // Riaprire il foglio rinnova l'elenco: l'amministrazione locale può
      // aver cambiato i progetti mentre il telefono era collegato (N7).
      final notifier = container.read(totumProvider.notifier);
      notifier.setSheet(null);
      notifier.setSheet(const NewTaskSheet());
      await _waitFor(
        container,
        (_) => channel.ofType('listProjects').length == 2,
        because: 'seconda richiesta',
      );
      expect(channel.ofType('listProjects').last['id'], isNot(request['id']));
    });

    test('C4-P02: senza stream aperto l\'elenco non si chiede e il foglio lo '
        'sa; si chiede da sé appena lo stream si apre', () async {
      final channel = ScriptedChannel()..holdSnapshot = true;
      answerProjects(channel);
      final container = _container(channel);
      addTearDown(container.dispose);

      container.read(totumProvider);
      await _settle();
      expect(
        container.read(totumProvider).connectionState,
        ConnectionLifecycleState.syncingSnapshot,
      );

      container.read(totumProvider.notifier).setSheet(const NewTaskSheet());
      await _settle();
      expect(
        container.read(totumProvider).projects.status,
        ProjectCatalogStatus.offline,
      );
      expect(channel.ofType('listProjects'), isEmpty);

      channel.releaseSnapshot();
      await _waitFor(
        container,
        (st) => st.projects.status == ProjectCatalogStatus.ready,
        because: 'elenco richiesto all\'apertura dello stream',
      );
      expect(channel.ofType('listProjects'), hasLength(1));
    });

    test('C4-P03: dopo una risincronizzazione grantsChanged l\'elenco si '
        'rinnova con i grant nuovi', () async {
      var lists = 0;
      final channel = ScriptedChannel();
      channel.onClient = (doc) {
        if (doc['type'] == 'listProjects') {
          lists += 1;
          channel.push(
            projectListAnswer(
              doc['id'] as String,
              projects: lists == 1
                  ? listedProjects
                  : const <ProjectSummary>[
                      ProjectSummary(
                        projectId: listedProject,
                        label: 'totum-client',
                        agents: <String>['gemini-cli'],
                      ),
                    ],
            ),
          );
        }
      };
      final container = _container(channel);
      addTearDown(container.dispose);
      await _streaming(container);
      container.read(totumProvider.notifier).setSheet(const NewTaskSheet());
      await _waitFor(
        container,
        (st) => st.projects.status == ProjectCatalogStatus.ready,
        because: 'primo elenco',
      );
      expect(container.read(totumProvider).projects.projects, hasLength(2));

      // I grant cambiano sul computer: l'hub chiude lo stream e il canale
      // si riapre con un `welcome` nuovo (TB-24).
      channel.grants = const ControllerGrantConfig(
        destinations: <String>{'project:$listedProject'},
        allowedKinds: <RequestKind>{RequestKind.approval},
        maxClass: RiskClass.high,
        actions: <ControllerAction>{ControllerAction.startSession},
      );
      // Il canale si riapre, ma il nuovo stream resta in sospeso: finché non
      // si apre l'elenco vecchio non si mostra.
      channel.holdSnapshot = true;
      channel.push(
        ResyncRequiredMessage(
          envelope: hubEnvelope('resyncRequired'),
          reason: ResyncReason.grantsChanged,
        ),
      );
      await _waitFor(
        container,
        (st) => st.lastResyncReason == ResyncReason.grantsChanged,
        because: 'risincronizzazione per grant cambiati',
      );
      await _settle();
      expect(
        container.read(totumProvider).projects.status,
        ProjectCatalogStatus.idle,
        reason: 'l\'elenco vecchio si scarta appena i grant cambiano',
      );
      expect(channel.ofType('listProjects'), hasLength(1));
      channel.releaseSnapshot();
      await _waitFor(
        container,
        (st) =>
            st.connectionState == ConnectionLifecycleState.streaming &&
            st.projects.status == ProjectCatalogStatus.ready &&
            st.projects.projects.length == 1,
        because: 'elenco rinnovato',
      );
      final state = container.read(totumProvider);
      expect(state.grants.destinations, {'project:$listedProject'});
      expect(
        state.projects.projects.single.projectId,
        listedProject,
      );
      expect(lists, 2);
    });

    test('C4-P04: senza risposta l\'elenco passa a fallito e si può riprovare',
        () async {
      final channel = ScriptedChannel();
      final container = _container(
        channel,
        projectsTimeout: const Duration(milliseconds: 120),
      );
      addTearDown(container.dispose);
      await _streaming(container);

      container.read(totumProvider.notifier).setSheet(const NewTaskSheet());
      await _waitFor(
        container,
        (st) => st.projects.status == ProjectCatalogStatus.failed,
        because: 'nessuna risposta dall\'hub',
      );
      expect(channel.ofType('listProjects'), hasLength(1));

      answerProjects(channel);
      await container.read(totumProvider.notifier).refreshProjects();
      await _waitFor(
        container,
        (st) => st.projects.status == ProjectCatalogStatus.ready,
        because: 'elenco al secondo tentativo',
      );
      expect(channel.ofType('listProjects'), hasLength(2));
    });

    test('C4-P04: l\'elenco vive soltanto in memoria e segue lo stato, '
        'non i documenti dello stream', () async {
      final channel = ScriptedChannel();
      answerProjects(channel);
      final container = _container(channel);
      addTearDown(container.dispose);
      await _streaming(container);
      container.read(totumProvider.notifier).setSheet(const NewTaskSheet());
      await _waitFor(
        container,
        (st) => st.projects.status == ProjectCatalogStatus.ready,
        because: 'elenco arrivato',
      );
      // Un elenco troncato è dichiarato tale, non mostrato come intero.
      channel.push(
        projectListAnswer(
          channel.ofType('listProjects').single['id'] as String,
          truncated: true,
          projects: const <ProjectSummary>[],
        ),
      );
      await _settle();
      final catalog = container.read(totumProvider).projects;
      expect(catalog.truncated, isFalse, reason: 'risposta tardiva ignorata');
      expect(catalog.projects, hasLength(2));
    });
  });

  group('AD-059: avvio di una sessione', () {
    test('C4-P06: con lo sblocco biometrico l\'avvio porta i campi del '
        'contratto e la scadenza di 60 secondi', () async {
      const now = 1800000000000;
      final calls = <String>[];
      final channel = ScriptedChannel(
        snapshotEvents: <ProtocolMessage>[
          _approvalSession(),
          _approvalRequest(),
        ],
      );
      channel.onClient = (doc) {
        if (doc['type'] == 'startSession') {
          channel.push(
            _receipt(
              doc['commandId'] as String,
              _terminal(CommandState.rejected),
            ),
          );
        }
      };
      final container = _container(
        channel,
        unlock: _unlock(calls: calls),
        clock: () => now,
      );
      addTearDown(container.dispose);
      await _streaming(container);
      final notifier = container.read(totumProvider.notifier);

      await notifier.startSession(
        productId: 'gemini-cli',
        projectId: listedProject,
        prompt: '  $_prompt  ',
      );
      expect(calls, ['Conferma che sei tu|true']);
      final start = channel.ofType('startSession').single;
      expect(start.keys.toSet(), <String>{
        'surface',
        'version',
        'id',
        'type',
        'commandId',
        'productId',
        'projectId',
        'prompt',
        'confirmed',
        'expiresAtUnixMs',
      });
      expect(start['surface'], 'controller');
      expect(start['type'], 'startSession');
      expect(start['commandId'], 'cmd-$now-1');
      expect(start['productId'], 'gemini-cli');
      expect(start['projectId'], listedProject);
      expect(start['prompt'], _prompt);
      expect(start['confirmed'], isTrue);
      expect(start['expiresAtUnixMs'], now + commandTimeToLive.inMilliseconds);
      expect(start.containsKey('path'), isFalse);

      // L'hub scriptato risponde subito: la ricevuta può essere già arrivata,
      // ma la scheda nomina il comando giusto con i dati giusti.
      var state = container.read(totumProvider);
      expect(state.startNotice?.commandId, 'cmd-$now-1');
      expect(state.startNotice?.productId, 'gemini-cli');
      expect(state.startNotice?.projectId, listedProject);
      expect(state.startDraft.prompt, _prompt);

      await _waitFor(
        container,
        (st) => st.startNotice?.state == CommandState.rejected,
        because: 'ricevuta di rifiuto',
      );
      expect(container.read(totumProvider).startBusy, isFalse);
      expect(container.read(totumProvider).sheet, isA<NewTaskSheet>());

      // Gli avvii dividono con le decisioni lo spazio degli identificativi.
      await notifier.decide(
        'totum.session.c4.approval',
        'approve',
        confirmed: true,
      );
      final approve = channel.ofType('commandSubmit').single;
      expect(approve['commandId'], 'cmd-$now-2');
      expect(calls, hasLength(1), reason: 'la decisione di classe low non sblocca');

      // Un rifiuto dell'hub chiude il comando: nessun secondo invio.
      expect(channel.ofType('startSession'), hasLength(1));
      state = container.read(totumProvider);
      expect(state.startNotice?.isError, isTrue);
    });

    test('C4-P07: l\'annullamento biometrico non invia e non avvisa; il guasto '
        'blocca con un messaggio', () async {
      final cancelledChannel = ScriptedChannel();
      final cancelled = _container(
        cancelledChannel,
        unlock: _unlock(success: false),
      );
      addTearDown(cancelled.dispose);
      await _streaming(cancelled);

      await cancelled.read(totumProvider.notifier).startSession(
            productId: 'gemini-cli',
            projectId: listedProject,
            prompt: _prompt,
          );
      expect(cancelledChannel.ofType('startSession'), isEmpty);
      final silent = cancelled.read(totumProvider);
      expect(silent.toast, isNull);
      expect(silent.startNotice, isNull);
      expect(silent.startBusy, isFalse);

      final faultChannel = ScriptedChannel();
      final fault = _container(
        faultChannel,
        unlock: _unlock(
          error: LocalAuthException(
            code: LocalAuthExceptionCode.noBiometricHardware,
          ),
        ),
      );
      addTearDown(fault.dispose);
      await _streaming(fault);

      await fault.read(totumProvider.notifier).startSession(
            productId: 'gemini-cli',
            projectId: listedProject,
            prompt: _prompt,
          );
      expect(faultChannel.ofType('startSession'), isEmpty);
      final blocked = fault.read(totumProvider);
      expect(blocked.startBusy, isFalse);
      expect(blocked.startNotice?.isError, isTrue);
      expect(blocked.startNotice!.message, startUnlockUnavailableMessage);
      expect(blocked.toast?.isError, isTrue);
    });

    test('C4-P08: un solo avvio in corso alla volta, fino all\'esito', () async {
      final channel = ScriptedChannel();
      final container = _container(
        channel,
        lookupInterval: const Duration(seconds: 5),
      );
      addTearDown(container.dispose);
      await _streaming(container);
      final notifier = container.read(totumProvider.notifier);

      await notifier.startSession(
        productId: 'gemini-cli',
        projectId: listedProject,
        prompt: _prompt,
      );
      expect(channel.ofType('startSession'), hasLength(1));
      final commandId =
          channel.ofType('startSession').first['commandId'] as String;

      await notifier.startSession(
        productId: 'gemini-cli',
        projectId: listedProject,
        prompt: 'Un secondo avvio',
      );
      expect(channel.ofType('startSession'), hasLength(1));
      var notice = container.read(totumProvider).startNotice!;
      expect(notice.isError, isTrue);
      expect(notice.message.text(itL10n), contains('già in corso'));
      expect(container.read(totumProvider).startBusy, isTrue);

      // L'esito dell'hub chiude il comando: un avvio nuovo può partire, con
      // un identificativo nuovo.
      channel.push(_receipt(commandId, _terminal(CommandState.rejected)));
      await _waitFor(
        container,
        (st) => st.startBusy == false,
        because: 'avvio concluso',
      );
      await notifier.startSession(
        productId: 'gemini-cli',
        projectId: listedProject,
        prompt: 'Dopo l\'esito',
      );
      expect(channel.ofType('startSession'), hasLength(2));
      final second = channel.ofType('startSession').last;
      expect(second['commandId'], isNot(commandId));
      expect(second['prompt'], 'Dopo l\'esito');
      channel.push(_receipt(second['commandId'] as String, _terminal(CommandState.cancelled)));
      await _waitFor(
        container,
        (st) => st.startNotice?.state == CommandState.cancelled,
        because: 'secondo avvio concluso',
      );
      notice = container.read(totumProvider).startNotice!;
      expect(notice.isError, isFalse);
      expect(notice.message, describeStartReceipt(_terminal(CommandState.cancelled)).message);
    });

    test('C4-P09: ogni ricevuta della specifica è riportata fedelmente', () async {
      final receipts = <CommandReceiptBody>[
        CommandReceiptBody(
          commandId: 'cmd',
          state: CommandState.accepted,
        ),
        CommandReceiptBody(
          commandId: 'cmd',
          state: CommandState.dispatched,
        ),
        for (final (code, detail, retryable) in <(ProtocolErrorCode, String?, bool)>[
          (ProtocolErrorCode.permissionDenied, 'projectNotGranted', false),
          (ProtocolErrorCode.permissionDenied, 'actionNotGranted', false),
          (ProtocolErrorCode.permissionDenied, 'classAboveGrant', false),
          (ProtocolErrorCode.permissionDenied, 'suspended', false),
          (ProtocolErrorCode.confirmationRequired, 'confirmationRequired', true),
          (ProtocolErrorCode.invalidPayload, 'projectNotListed', false),
          (ProtocolErrorCode.invalidPayload, 'productAmbiguous', false),
          (ProtocolErrorCode.invalidPayload, 'operationRejected', false),
          (ProtocolErrorCode.targetUnavailable, 'productUnavailable', true),
          (ProtocolErrorCode.unsupportedCapability, 'startTaskUnavailable', true),
          (ProtocolErrorCode.rateLimited, 'startInProgress', true),
        ])
          CommandReceiptBody(
            commandId: 'cmd',
            state: CommandState.rejected,
            error: ProtocolError(code: code, retryable: retryable, detail: detail),
          ),
        _terminal(CommandState.expired),
        _terminal(CommandState.succeeded, sessionId: 'totum.session.born'),
        CommandReceiptBody(
          commandId: 'cmd',
          state: CommandState.failed,
          outcome: const OperationFailed(
            error: ProtocolError(
              code: ProtocolErrorCode.adapterFailure,
              retryable: false,
              detail: 'authRequired',
            ),
          ),
        ),
        CommandReceiptBody(
          commandId: 'cmd',
          state: CommandState.failed,
          outcome: const OperationFailed(
            error: ProtocolError(code: ProtocolErrorCode.adapterFailure, retryable: false),
          ),
          sessionId: 'totum.session.born',
        ),
        const CommandReceiptBody(
          commandId: 'cmd',
          state: CommandState.outcomeUnknown,
          outcome: OperationOutcomeUnknown(
            reason: UnknownOutcomeReason.connectionLost,
          ),
        ),
        const CommandReceiptBody(
          commandId: 'cmd',
          state: CommandState.outcomeUnknown,
          outcome: OperationOutcomeUnknown(
            reason: UnknownOutcomeReason.noAcknowledgement,
          ),
          sessionId: 'totum.session.born',
        ),
        _terminal(CommandState.cancelled),
      ];

      final channel = ScriptedChannel();
      final container = _container(
        channel,
        lookupInterval: const Duration(seconds: 5),
      );
      addTearDown(container.dispose);
      await _streaming(container);
      final notifier = container.read(totumProvider.notifier);
      // Un identificativo nuovo per ogni ricevuta: è il client a non
      // riutilizzarli mai.
      var serial = 0;
      channel.onClient = (doc) {
        if (doc['type'] == 'startSession') {
          final commandId = doc['commandId'] as String;
          final receipt = receipts[serial];
          serial += 1;
          channel.push(_receipt(commandId, receipt));
        }
      };

      for (final receipt in receipts) {
        await notifier.startSession(
          productId: 'gemini-cli',
          projectId: listedProject,
          prompt: 'Ricevuta $serial',
        );
        await _waitFor(
          container,
          (st) => st.startNotice?.state == receipt.state,
          because: 'ricevuta ${receipt.state} (${receipt.error?.detail})',
        );
        final notice = container.read(totumProvider).startNotice!;
        final expected = describeStartReceipt(receipt);
        expect(notice.message, expected.message);
        expect(notice.isError, expected.isError);
        expect(notice.isUncertain, expected.isUncertain);
        expect(notice.errorCode, receipt.error?.code);
        expect(notice.errorDetail, receipt.error?.detail);
        expect(notice.sessionId, receipt.sessionId);
        expect(notice.productId, 'gemini-cli');
        expect(notice.projectId, listedProject);
        final busy = switch (receipt.state) {
          CommandState.submitted ||
          CommandState.accepted ||
          CommandState.dispatched =>
            true,
          _ => false,
        };
        expect(container.read(totumProvider).startBusy, busy,
            reason: '${receipt.state}');
        expect(notice.isSettled, !busy);
        if (busy) {
          // Gli stati in corso non sono finali: si chiudono prima della
          // ricevuta successiva.
          final real = channel.ofType('startSession').last['commandId'] as String;
          channel.push(_receipt(real, _terminal(CommandState.cancelled)));
          await _waitFor(
            container,
            (st) => st.startBusy == false,
            because: 'chiusura del comando in corso',
          );
        }
      }
      expect(channel.ofType('startSession'), hasLength(receipts.length));
    });

    test('C4-P10: dopo dispatched l\'esito si apprende con la consultazione e '
        'alla nascita la sessione si apre', () async {
      const born = 'totum.session.born.1';
      String? commandId;
      final channel = ScriptedChannel();
      channel.onClient = (doc) {
        switch (doc['type']) {
          case 'startSession':
            commandId = doc['commandId'] as String;
            channel.push(
              _receipt(
                commandId!,
                CommandReceiptBody(commandId: commandId!, state: CommandState.dispatched),
              ),
            );
          case 'commandLookup':
            channel.deliver(bornSession(born));
            channel.push(
              _lookupResult(
                commandId!,
                found: _terminal(CommandState.succeeded, sessionId: born),
              ),
            );
        }
      };
      final container = _container(channel);
      addTearDown(container.dispose);
      await _streaming(container);

      await container.read(totumProvider.notifier).startSession(
            productId: 'gemini-cli',
            projectId: listedProject,
            prompt: _prompt,
      );
      await _waitFor(
        container,
        (st) => st.startNotice?.state == CommandState.dispatched,
        because: 'ricevuta dispatched',
      );
      // `dispatched` non nomina la sessione e non è un errore.
      var notice = container.read(totumProvider).startNotice!;
      expect(notice.sessionId, isNull);
      expect(notice.isError, isFalse);
      expect(container.read(totumProvider).startBusy, isTrue);

      await _waitFor(
        container,
        (st) =>
            st.startNotice?.state == CommandState.succeeded &&
            st.sheet is DetailSheet,
        because: 'esito con la consultazione e sessione aperta',
      );
      final state = container.read(totumProvider);
      expect(state.sheet, _detailOf(born));
      expect(state.selectedId, born);
      expect(state.startNotice?.sessionId, born);
      expect(state.startNotice?.message.title(itL10n), 'Sessione avviata.');
      expect(state.startBusy, isFalse);
      expect(state.startDraft.prompt, isEmpty, reason: 'l\'istruzione è consumata');
      expect(state.startDraft.productId, 'gemini-cli');
      final session = state.sessions.firstWhere((s) => s.id == born);
      expect(session.agent, AgentId.gemini);
      // Il progetto porta l'identificativo accorciato: l'etichetta
      // dell'elenco non è ancora nota a questo punto.
      // Senza un nome dal computer l'identificativo non si mostra.
      expect(session.project, isEmpty);
      expect(session.timeline.first.text(itL10n), contains('Sessione in esecuzione'));
      // Nessun secondo invio: l'esito è arrivato con la consultazione.
      expect(channel.ofType('startSession'), hasLength(1));
      expect(channel.ofType('commandLookup'), hasLength(1));
      expect(
        channel.ofType('commandLookup').single['commandId'],
        commandId,
      );

      // La consultazione non prosegue oltre l'esito finale.
      await _settle(20);
      expect(channel.ofType('commandLookup'), hasLength(1));
      notice = container.read(totumProvider).startNotice!;
      expect(notice.state, CommandState.succeeded);
    });

    test('C4-P10: se l\'esito precede la sessione, si apre quando la sessione '
        'compare nello stream', () async {
      const born = 'totum.session.born.2';
      String? commandId;
      final channel = ScriptedChannel();
      channel.onClient = (doc) {
        if (doc['type'] == 'startSession') {
          commandId = doc['commandId'] as String;
          channel.push(
            _receipt(
              commandId!,
              CommandReceiptBody(commandId: commandId!, state: CommandState.dispatched),
            ),
          );
        } else if (doc['type'] == 'commandLookup') {
          channel.push(
            _lookupResult(
              commandId!,
              found: _terminal(CommandState.succeeded, sessionId: born),
            ),
          );
        }
      };
      final container = _container(channel);
      addTearDown(container.dispose);
      await _streaming(container);

      await container.read(totumProvider.notifier).startSession(
            productId: 'gemini-cli',
            projectId: listedProject,
            prompt: _prompt,
      );
      await _waitFor(
        container,
        (st) => st.startNotice?.state == CommandState.succeeded,
        because: 'esito ricevuto',
      );
      var state = container.read(totumProvider);
      expect(state.sheet, isA<NewTaskSheet>(), reason: 'la sessione non c\'è ancora');
      expect(state.sessions.any((s) => s.id == born), isFalse);

      channel.deliver(bornSession(born));
      await _waitFor(
        container,
        (st) => st.sheet is DetailSheet,
        because: 'apertura alla comparsa della sessione',
      );
      state = container.read(totumProvider);
      expect(state.sheet, _detailOf(born));
      expect(state.selectedId, born);
      expect(state.sessions.any((s) => s.id == born), isTrue);
    });

    test('C4-P10: con un altro foglio aperto la nascita avvisa e non lo '
        'sostituisce', () async {
      const born = 'totum.session.born.3';
      String? commandId;
      final channel = ScriptedChannel();
      channel.onClient = (doc) {
        if (doc['type'] == 'startSession') {
          commandId = doc['commandId'] as String;
          channel.push(
            _receipt(
              commandId!,
              CommandReceiptBody(commandId: commandId!, state: CommandState.dispatched),
            ),
          );
        } else if (doc['type'] == 'commandLookup') {
          channel.deliver(bornSession(born));
          channel.push(
            _lookupResult(
              commandId!,
              found: _terminal(CommandState.succeeded, sessionId: born),
            ),
          );
        }
      };
      final container = _container(channel);
      addTearDown(container.dispose);
      await _streaming(container);
      final notifier = container.read(totumProvider.notifier);

      await notifier.startSession(
        productId: 'gemini-cli',
        projectId: listedProject,
        prompt: _prompt,
      );
      await _waitFor(
        container,
        (st) => st.startNotice?.state == CommandState.dispatched,
        because: 'ricevuta dispatched',
      );
      // L'utente ha aperto le impostazioni mentre attendeva.
      notifier.setSheet(const SettingsSheet());
      await _waitFor(
        container,
        (st) => st.startNotice?.state == CommandState.succeeded,
        because: 'esito ricevuto',
      );
      final state = container.read(totumProvider);
      expect(state.sheet, isA<SettingsSheet>());
      expect(state.toast, isNotNull);
      expect(state.toast!.sessionId, born);
      expect(state.toast!.isError, isFalse);
    });

    test('C4-P11: dopo una caduta fra invio e ricevuta il reinvio è idempotente, '
        'con lo stesso commandId e lo stesso payload', () async {
      final starts = <Map<String, Object?>>[];
      final channel = ScriptedChannel();
      channel.onClient = (doc) {
        switch (doc['type']) {
          case 'startSession':
            starts.add(doc);
            if (starts.length == 2) {
              // Il reinvio arriva all'hub, che questa volta risponde.
              channel.push(
                _receipt(doc['commandId'] as String, _terminal(CommandState.cancelled)),
              );
            }
          case 'commandLookup':
            // L'hub non ha registrato il primo invio: la ricevuta era andata
            // persa con la connessione.
            channel.push(_lookupResult(doc['commandId'] as String));
        }
      };
      final container = _container(
        channel,
        lookupInterval: const Duration(seconds: 5),
      );
      addTearDown(container.dispose);
      await _streaming(container);

      await container.read(totumProvider.notifier).startSession(
            productId: 'gemini-cli',
            projectId: listedProject,
            prompt: _prompt,
      );
      await _settle(2);
      channel.failPendingReceive();
      await _waitFor(
        container,
        (_) => starts.length == 2,
        because: 'reinvio idempotente dopo la ripresa',
      );
      expect(starts[1]['commandId'], starts[0]['commandId']);
      expect(starts[1]['productId'], starts[0]['productId']);
      expect(starts[1]['projectId'], starts[0]['projectId']);
      expect(starts[1]['prompt'], starts[0]['prompt']);
      expect(starts[1]['confirmed'], isTrue);
      // È lo stesso documento, byte per byte: l'hub deduplica sul commandId.
      expect(starts[1], equals(starts[0]));
      // Prima di reinviare il client ha chiesto all'hub: nessun reinvio cieco.
      expect(channel.ofType('commandLookup'), hasLength(1));
      expect(
        channel.ofType('commandLookup').single['commandId'],
        starts[0]['commandId'],
      );
      await _waitFor(
        container,
        (st) => st.startNotice?.state == CommandState.cancelled,
        because: 'ricevuta al reinvio',
      );
      await _settle(20);
      expect(channel.ofType('startSession'), hasLength(2));
    });

    test('C4-P11: se l\'hub aveva registrato l\'avvio, la consultazione ritrova '
        'la ricevuta e nulla viene reinviato', () async {
      const born = 'totum.session.born.4';
      String? commandId;
      final channel = ScriptedChannel();
      channel.onClient = (doc) {
        if (doc['type'] == 'startSession') {
          commandId = doc['commandId'] as String;
          // Registrato come dispatched, ma la ricevuta si perde con la
          // connessione.
        } else if (doc['type'] == 'commandLookup') {
          channel.deliver(bornSession(born));
          channel.push(
            _lookupResult(
              commandId!,
              found: _terminal(CommandState.succeeded, sessionId: born),
            ),
          );
        }
      };
      final container = _container(
        channel,
        lookupInterval: const Duration(seconds: 5),
      );
      addTearDown(container.dispose);
      await _streaming(container);

      await container.read(totumProvider.notifier).startSession(
            productId: 'gemini-cli',
            projectId: listedProject,
            prompt: _prompt,
      );
      await _settle(2);
      expect(container.read(totumProvider).startNotice?.state,
          CommandState.submitted);
      channel.failPendingReceive();
      await _waitFor(
        container,
        (st) => st.sheet is DetailSheet,
        because: 'consultazione dopo la ripresa',
      );
      expect(container.read(totumProvider).sheet, _detailOf(born));
      expect(channel.ofType('startSession'), hasLength(1));
      expect(channel.ofType('commandLookup'), hasLength(1));
      expect(channel.ofType('commandLookup').single['commandId'], commandId);
    });

    test('C4-P12: dopo una risincronizzazione l\'avvio non riparte alla cieca: '
        'prima la consultazione', () async {
      const born = 'totum.session.born.5';
      String? commandId;
      final channel = ScriptedChannel();
      channel.onClient = (doc) {
        if (doc['type'] == 'startSession') {
          commandId = doc['commandId'] as String;
        } else if (doc['type'] == 'commandLookup') {
          channel.push(
            _lookupResult(
              doc['commandId'] as String,
              found: _terminal(CommandState.succeeded, sessionId: born),
            ),
          );
        }
      };
      final container = _container(
        channel,
        lookupInterval: const Duration(seconds: 5),
      );
      addTearDown(container.dispose);
      await _streaming(container);

      await container.read(totumProvider.notifier).startSession(
            productId: 'gemini-cli',
            projectId: listedProject,
            prompt: _prompt,
      );
      await _settle(2);
      // L'hub chiude lo stream sulla stessa connessione: snapshot nuovo.
      channel.push(
        ResyncRequiredMessage(
          envelope: hubEnvelope('resyncRequired'),
          reason: ResyncReason.invalidCursor,
        ),
      );
      await _waitFor(
        container,
        (st) =>
            st.connectionState == ConnectionLifecycleState.streaming &&
            st.startNotice?.state == CommandState.succeeded,
        because: 'consultazione dopo la risincronizzazione',
      );
      expect(channel.ofType('startSession'), hasLength(1));
      expect(channel.ofType('commandLookup'), hasLength(1));
      expect(
        channel.ofType('commandLookup').single['commandId'],
        commandId,
      );
      expect(container.read(totumProvider).startBusy, isFalse);
    });

    test('C4-P13: un avvio in coda oltre la scadenza non viene né consultato né '
        'reinviato', () async {
      var now = 1800000000000;
      final channel = ScriptedChannel();
      final container = _container(channel, clock: () => now);
      addTearDown(container.dispose);
      await _streaming(container);
      final notifier = container.read(totumProvider.notifier);

      await notifier.startSession(
            productId: 'gemini-cli',
            projectId: listedProject,
            prompt: _prompt,
      );
      // L'hub non risponde e il tempo passa oltre la vita del comando.
      now += commandTimeToLive.inMilliseconds + 1000;
      await _waitFor(
        container,
        (st) => st.startBusy == false,
        because: 'scadenza dell\'avvio in coda',
      );
      var notice = container.read(totumProvider).startNotice!;
      expect(notice.state, CommandState.expired);
      expect(notice.isError, isTrue);
      expect(notice.message.text(itL10n), contains('scaduto'));
      expect(channel.ofType('commandLookup'), isEmpty);

      await notifier.reconnect();
      await _settle(20);
      expect(channel.ofType('startSession'), hasLength(1));
      expect(channel.ofType('commandLookup'), isEmpty);
      expect(container.read(totumProvider).startBusy, isFalse);
    });

    test('C4-P13: un avvio consegnato che non si conclude entro la scadenza '
        'resta com\'era, dichiarato non confermato', () async {
      var now = 1800000000000;
      final dispatched = CommandReceiptBody(
        commandId: 'cmd',
        state: CommandState.dispatched,
      );
      final channel = ScriptedChannel();
      channel.onClient = (doc) {
        if (doc['type'] == 'startSession') {
          channel.push(_receipt(doc['commandId'] as String, dispatched));
        } else if (doc['type'] == 'commandLookup') {
          channel.push(
            _lookupResult(
              doc['commandId'] as String,
              found: CommandReceiptBody(
                commandId: doc['commandId'] as String,
                state: CommandState.dispatched,
              ),
            ),
          );
        }
      };
      final container = _container(channel, clock: () => now);
      addTearDown(container.dispose);
      await _streaming(container);

      await container.read(totumProvider.notifier).startSession(
            productId: 'gemini-cli',
            projectId: listedProject,
            prompt: _prompt,
      );
      await _waitFor(
        container,
        (st) => st.startNotice?.state == CommandState.dispatched,
        because: 'ricevuta dispatched',
      );
      await _waitFor(
        container,
        (_) => channel.ofType('commandLookup').isNotEmpty,
        because: 'prima consultazione',
      );
      final before = container.read(totumProvider).startNotice!;

      now += commandTimeToLive.inMilliseconds + 1000;
      await _waitFor(
        container,
        (st) => st.startBusy == false,
        because: 'scadenza dell\'avvio consegnato',
      );
      final notice = container.read(totumProvider).startNotice!;
      // Lo stato è quello dell'hub, parola per parola: il client non lo
      // cambia in un fallimento né in un successo.
      expect(notice.state, CommandState.dispatched);
      expect(notice.isError, isFalse);
      expect(notice.isUncertain, isTrue);
      expect(notice.message.action?.call(itL10n), contains('Nessun esito entro 60 secondi'));
      expect(notice.message.text(itL10n), contains('non è confermato'));
      expect(notice.message.code, 'dispatched');
      expect(notice.isSettled, isFalse);

      final lookups = channel.ofType('commandLookup').length;
      await _settle(40);
      expect(channel.ofType('commandLookup').length, lookups,
          reason: 'oltre la scadenza il client smette di consultare');
      expect(before.state, CommandState.dispatched);
    });

    test('C4-P14: senza stream aperto l\'avvio non parte', () async {
      final calls = <String>[];
      final channel = ScriptedChannel()..holdSnapshot = true;
      final container = _container(channel, unlock: _unlock(calls: calls));
      addTearDown(container.dispose);
      container.read(totumProvider);
      await _settle();

      await container.read(totumProvider.notifier).startSession(
            productId: 'gemini-cli',
            projectId: listedProject,
            prompt: _prompt,
      );
      expect(channel.ofType('startSession'), isEmpty);
      final state = container.read(totumProvider);
      expect(state.startBusy, isFalse);
      expect(state.startNotice?.isError, isTrue);
      expect(state.startNotice!.message, startNotConnectedMessage);
      expect(state.toast?.isError, isTrue);
    });

    test('C4-P15: senza l\'azione concessa l\'avvio non parte e spiega il '
        'comando da eseguire sul computer, con l\'id reale', () async {
      final channel = ScriptedChannel(
        grants: const ControllerGrantConfig(
          destinations: <String>{'hub', 'project:$listedProject'},
          maxClass: RiskClass.medium,
        ),
      );
      final container = _container(channel);
      addTearDown(container.dispose);
      await _streaming(container);

      await container.read(totumProvider.notifier).startSession(
            productId: 'gemini-cli',
            projectId: listedProject,
            prompt: _prompt,
      );
      expect(channel.ofType('startSession'), isEmpty);
      final state = container.read(totumProvider);
      expect(state.startNotice?.isError, isTrue);
      expect(
        state.startNotice!.message.action?.call(itL10n),
        explainStartUnavailable(channel.grants)!(itL10n),
      );
      // Dice dove si cambia, senza comandi da terminale.
      expect(
        state.startNotice!.message.text(itL10n),
        allOf(
          contains('Questo telefono non può avviare sessioni'),
          contains('Totum → Connessioni → Modifica permessi'),
          isNot(contains('totum controllers')),
        ),
      );
      expect(
        container.read(totumProvider).controllerId,
        '00112233445566778899aabbccddeeff',
      );
    });

    test('C4-P16: la ricevuta di un altro comando non tocca l\'avvio', () async {
      final channel = ScriptedChannel();
      final container = _container(
        channel,
        lookupInterval: const Duration(seconds: 5),
      );
      addTearDown(container.dispose);
      await _streaming(container);

      await container.read(totumProvider.notifier).startSession(
            productId: 'gemini-cli',
            projectId: listedProject,
            prompt: _prompt,
      );
      final commandId = channel.ofType('startSession').single['commandId'] as String;
      channel.push(_receipt('cmd-di-un-altro', _terminal(CommandState.succeeded)));
      channel.push(_lookupResult('cmd-di-un-altro'));
      await _settle();
      final state = container.read(totumProvider);
      expect(state.startNotice?.commandId, commandId);
      expect(state.startNotice?.state, CommandState.submitted);
      expect(state.startBusy, isTrue);
      expect(state.sheet, isA<NewTaskSheet>());
      expect(state.toast, isNull);
    });

    test('C4-P17: se l\'invio fallisce sul trasporto l\'avvio resta in coda e '
        'alla riconnessione si consulta prima di reinviare', () async {
      final channel = ScriptedChannel();
      channel.failSendTypes.add('startSession');
      channel.onClient = (doc) {
        if (doc['type'] == 'commandLookup') {
          channel.push(_lookupResult(doc['commandId'] as String));
        }
      };
      final container = _container(
        channel,
        lookupInterval: const Duration(seconds: 5),
      );
      addTearDown(container.dispose);
      await _streaming(container);

      await container.read(totumProvider.notifier).startSession(
            productId: 'gemini-cli',
            projectId: listedProject,
            prompt: _prompt,
      );
      var state = container.read(totumProvider);
      expect(state.startBusy, isTrue, reason: 'l\'esito non è noto');
      expect(state.startNotice?.state, CommandState.submitted);
      expect(state.startNotice?.message, sendFailedMessage);

      // Il trasporto torna a funzionare: alla riapertura dello stream il
      // client consulta l'hub, che non ha traccia del comando, e solo allora
      // lo reinvia con lo stesso identificativo.
      channel.failSendTypes.clear();
      channel.onClient = (doc) {
        if (doc['type'] == 'commandLookup') {
          channel.push(_lookupResult(doc['commandId'] as String));
        } else if (doc['type'] == 'startSession') {
          channel.push(
            _receipt(doc['commandId'] as String, _terminal(CommandState.rejected)),
          );
        }
      };
      await container.read(totumProvider.notifier).reconnect();
      await _waitFor(
        container,
        (st) => st.startNotice?.state == CommandState.rejected,
        because: 'reinvio dopo la consultazione',
      );
      final starts = channel.ofType('startSession').toList();
      expect(starts, hasLength(2));
      expect(starts[1]['commandId'], starts[0]['commandId']);
      expect(starts[1]['prompt'], starts[0]['prompt']);
      expect(channel.ofType('commandLookup'), hasLength(1));
      state = container.read(totumProvider);
      expect(state.startBusy, isFalse);
    });
  });
}
