import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/transport/fixture_transport.dart';
import 'package:totum_flutter/transport/scenario_hub.dart';

const _daemon = 'prj.0f3e8a2c5b7d9146';
const _other = 'prj.5e1d9c4b7a3028f6';

int _ids = 0;

Envelope _envelope(String type, {String? correlationId}) {
  _ids += 1;
  return Envelope(
    surface: ApiSurface.controller,
    version: ProtocolVersion.v1_0,
    id: 'client.fixture.$_ids',
    type: type,
    correlationId: correlationId,
  );
}

StartSessionMessage _start(
  String commandId, {
  String productId = 'gemini-cli',
  String projectId = _other,
  bool confirmed = true,
}) =>
    StartSessionMessage(
      envelope: _envelope('startSession'),
      commandId: commandId,
      productId: productId,
      projectId: projectId,
      prompt: 'Spiega cosa cambia in questa branch.',
      confirmed: confirmed,
      expiresAtUnixMs: 1893456000000,
    );

Future<ProtocolMessage> _receive(FixtureTransport transport) async {
  final raw = await transport.receive();
  expect(raw, isNotNull, reason: 'l\'hub sintetico doveva rispondere');
  final decoded = decodeProtocolDocument(raw!);
  return (decoded as SupportedProtocolDocument).message;
}

/// Apre il canale e consuma lo snapshot fino alla parte finale.
Future<void> _open(FixtureTransport transport) async {
  await transport.connect();
  await transport.send(
    StreamOpenMessage(envelope: _envelope('streamOpen')).toJson(),
  );
  while (true) {
    final message = await _receive(transport);
    if (message is StreamSnapshotMessage && message.isFinal) break;
  }
  expect(transport.isStreamActive, isTrue);
}

/// Invia una richiesta dell'elenco e restituisce la risposta correlata.
Future<ProjectListMessage> _askProjects(FixtureTransport transport) async {
  final request = ListProjectsMessage(envelope: _envelope('listProjects'));
  await transport.send(request.toJson());
  final answer = await _receive(transport);
  expect(answer, isA<ProjectListMessage>());
  expect(
    (answer as ProjectListMessage).envelope.correlationId,
    request.envelope.id,
  );
  return answer;
}

Future<CommandReceiptMessage> _startAndReceipt(
  FixtureTransport transport,
  StartSessionMessage start,
) async {
  await transport.send(start.toJson());
  final answer = await _receive(transport);
  expect(answer, isA<CommandReceiptMessage>(), reason: '$answer');
  return answer as CommandReceiptMessage;
}

/// Consulta un comando e restituisce la risposta, dopo aver scartato le
/// consegne dal vivo che la consultazione ha pubblicato prima.
Future<CommandLookupResultMessage> _lookup(
  FixtureTransport transport,
  String commandId,
) async {
  await transport.send(
    CommandLookupMessage(
      envelope: _envelope('commandLookup'),
      commandId: commandId,
    ).toJson(),
  );
  while (true) {
    final answer = await _receive(transport);
    if (answer is CommandLookupResultMessage) return answer;
    expect(answer, isA<StreamDeliveryMessage>(), reason: '$answer');
  }
}

void main() {
  late FixtureTransport transport;
  tearDown(() async {
    await transport.close();
  });

  group('AD-059: listProjects nell\'hub sintetico', () {
    test('senza l\'azione l\'elenco è vuoto, come per l\'hub vero', () async {
      transport = FixtureTransport(
        initialJournal: const <ProtocolMessage>[],
        grants: ControllerGrantConfig.localTest,
      );
      await _open(transport);
      final list = await _askProjects(transport);
      expect(list.projects, isEmpty);
      expect(list.truncated, isFalse);
      expect(transport.projectListRequests, hasLength(1));
    });

    test('con l\'azione l\'elenco è filtrato dai grant del controller', () async {
      transport = FixtureTransport(
        initialJournal: const <ProtocolMessage>[],
        grants: const ControllerGrantConfig(
          destinations: <String>{'project:$_other'},
          actions: <ControllerAction>{ControllerAction.startSession},
        ),
      );
      await _open(transport);
      final list = await _askProjects(transport);
      expect(list.projects.map((p) => p.projectId), [_other]);
      expect(list.projects.single.label, 'totum-client');
      expect(list.projects.single.agents, ['gemini-cli']);
      expect(list.truncated, isFalse);
    });

    test('prima dello stream aperto la richiesta chiude la connessione', () async {
      transport = FixtureTransport(
        initialJournal: const <ProtocolMessage>[],
        grants: ScenarioHub.startGrants,
      );
      await transport.connect();
      await transport.send(
        ListProjectsMessage(envelope: _envelope('listProjects')).toJson(),
      );
      expect(transport.isConnected, isFalse);
    });
  });

  group('AD-059: startSession nell\'hub sintetico', () {
    test('senza l\'azione l\'avvio è respinto e la connessione resta aperta',
        () async {
      transport = FixtureTransport(
        initialJournal: const <ProtocolMessage>[],
        grants: ControllerGrantConfig.localTest,
      );
      await _open(transport);
      final receipt = await _startAndReceipt(
        transport,
        _start('cmd.noaction', projectId: _daemon),
      );
      expect(receipt.state, CommandState.rejected);
      expect(receipt.error?.code, ProtocolErrorCode.permissionDenied);
      expect(receipt.error?.detail, 'actionNotGranted');
      expect(receipt.error?.retryable, isFalse);
      expect(receipt.sessionId, isNull);
      expect(transport.isConnected, isTrue);
      // Non registrato: la consultazione non lo trova.
      final lookup = await _lookup(transport, 'cmd.noaction');
      expect(lookup.isFound, isFalse);
    });

    test('i rifiuti dell\'autorizzazione seguono i grant, prima del resto',
        () async {
      transport = FixtureTransport(
        initialJournal: const <ProtocolMessage>[],
        grants: const ControllerGrantConfig(
          destinations: <String>{'project:$_other'},
          actions: <ControllerAction>{ControllerAction.startSession},
          maxClass: RiskClass.medium,
        ),
      );
      await _open(transport);
      // Senza `hub`, un progetto sconosciuto e uno non concesso hanno la
      // stessa risposta: il grant precede ogni informazione sul progetto.
      final notGranted = await _startAndReceipt(
        transport,
        _start('cmd.project', productId: 'claude-code', projectId: _daemon),
      );
      expect(notGranted.error?.detail, 'projectNotGranted');
      final unknown = await _startAndReceipt(
        transport,
        _start('cmd.unknown', productId: 'claude-code', projectId: 'prj.0'),
      );
      expect(unknown.error?.detail, 'projectNotGranted');

      final overClass = await _startAndReceipt(
        transport,
        _start('cmd.class'),
      );
      expect(overClass.error?.detail, 'classAboveGrant');
      expect(overClass.error?.code, ProtocolErrorCode.permissionDenied);
    });

    test('progetto fuori elenco e agente non servito hanno i loro rifiuti',
        () async {
      transport = FixtureTransport(
        initialJournal: const <ProtocolMessage>[],
        grants: ScenarioHub.startGrants,
      );
      await _open(transport);
      final notListed = await _startAndReceipt(
        transport,
        _start('cmd.notlisted', projectId: 'prj.0000000000000000'),
      );
      expect(notListed.state, CommandState.rejected);
      expect(notListed.error?.code, ProtocolErrorCode.invalidPayload);
      expect(notListed.error?.detail, 'projectNotListed');
      expect(notListed.error?.retryable, isFalse);

      final unavailable = await _startAndReceipt(
        transport,
        _start('cmd.noproduct', productId: 'unknown-agent'),
      );
      expect(unavailable.error?.code, ProtocolErrorCode.targetUnavailable);
      expect(unavailable.error?.detail, 'productUnavailable');
      expect(unavailable.error?.retryable, isTrue);
      // Nessuno dei due è registrato.
      expect((await _lookup(transport, 'cmd.notlisted')).isFound, isFalse);
      expect((await _lookup(transport, 'cmd.noproduct')).isFound, isFalse);
    });

    test('senza conferma esplicita: confirmationRequired, riprovabile', () async {
      transport = FixtureTransport(
        initialJournal: const <ProtocolMessage>[],
        grants: ScenarioHub.startGrants,
      );
      await _open(transport);
      final receipt = await _startAndReceipt(
        transport,
        _start('cmd.unconfirmed', confirmed: false),
      );
      expect(receipt.state, CommandState.rejected);
      expect(receipt.error?.code, ProtocolErrorCode.confirmationRequired);
      expect(receipt.error?.retryable, isTrue);
      expect((await _lookup(transport, 'cmd.unconfirmed')).isFound, isFalse);
      expect(transport.hasStartInCourse, isFalse);
    });

    test('avvio riuscito: dispatched senza sessione, poi la consultazione '
        'pubblica la sessione nata e conclude il comando', () async {
      transport = FixtureTransport(
        initialJournal: const <ProtocolMessage>[],
        grants: ScenarioHub.startGrants,
        nowUnixMs: () => 1800000000000,
      );
      await _open(transport);
      final receipt = await _startAndReceipt(transport, _start('cmd.ok'));
      expect(receipt.state, CommandState.dispatched);
      expect(receipt.outcome, isNull);
      expect(receipt.error, isNull);
      expect(receipt.sessionId, isNull);
      expect(transport.hasStartInCourse, isTrue);
      expect(transport.startSessions.single.prompt,
          'Spiega cosa cambia in questa branch.');
      expect(transport.startSessions.single.confirmed, isTrue);

      final result = await _lookup(transport, 'cmd.ok');
      expect(result.isFound, isTrue);
      final final_ = result.foundReceipt!;
      expect(final_.state, CommandState.succeeded);
      expect(final_.outcome, const OperationSucceeded());
      expect(transport.hasStartInCourse, isFalse);

      final born = transport.startedSessions.single;
      expect(final_.sessionId, born.sessionId);
      expect(born.productId, 'gemini-cli');
      expect(born.projectId, _other);
      expect(born.revision, 0);
      expect(born.mode, SessionMode.managed);
      expect(born.state, ProtocolSessionState.working);
      expect(born.capabilities, isNot(contains('startTask')));
      expect(born.capabilities, containsAll(<String>['reply', 'decideApproval']));
    });

    test('idempotenza: lo stesso commandId restituisce la ricevuta corrente '
        'senza una seconda sessione', () async {
      transport = FixtureTransport(
        initialJournal: const <ProtocolMessage>[],
        grants: ScenarioHub.startGrants,
      );
      await _open(transport);
      await _startAndReceipt(transport, _start('cmd.same'));
      await _lookup(transport, 'cmd.same');
      final repeated = await _startAndReceipt(transport, _start('cmd.same'));
      expect(repeated.state, CommandState.succeeded);
      expect(repeated.sessionId, transport.startedSessions.single.sessionId);
      expect(transport.startedSessions, hasLength(1));
    });

    test('un avvio in corso blocca il secondo con rateLimited, non registrato',
        () async {
      transport = FixtureTransport(
        initialJournal: const <ProtocolMessage>[],
        grants: ScenarioHub.startGrants,
      )..startResolvesOnLookup = 100;
      await _open(transport);
      final first = await _startAndReceipt(transport, _start('cmd.first'));
      expect(first.state, CommandState.dispatched);

      final second = await _startAndReceipt(transport, _start('cmd.second'));
      expect(second.state, CommandState.rejected);
      expect(second.error?.code, ProtocolErrorCode.rateLimited);
      expect(second.error?.detail, 'startInProgress');
      expect(second.error?.retryable, isTrue);
      expect((await _lookup(transport, 'cmd.second')).isFound, isFalse);
      expect(transport.startSessions, hasLength(2));
    });

    test('scaduto all\'arrivo: expired, registrato', () async {
      transport = FixtureTransport(
        initialJournal: const <ProtocolMessage>[],
        grants: ScenarioHub.startGrants,
        nowUnixMs: () => 1800000060000,
      );
      await _open(transport);
      final receipt = await _startAndReceipt(
        transport,
        StartSessionMessage(
          envelope: _envelope('startSession'),
          commandId: 'cmd.late',
          productId: 'gemini-cli',
          projectId: _other,
          prompt: 'Spiega cosa cambia in questa branch.',
          confirmed: true,
          expiresAtUnixMs: 1800000000000,
        ),
      );
      expect(receipt.state, CommandState.expired);
      expect(receipt.error?.code, ProtocolErrorCode.requestExpired);
      expect((await _lookup(transport, 'cmd.late')).isFound, isTrue);
      expect(transport.hasStartInCourse, isFalse);
    });

    test('un commandId già usato da commandSubmit restituisce quella ricevuta',
        () async {
      transport = FixtureTransport(
        grants: ScenarioHub.startGrants,
      );
      await _open(transport);
      await transport.send(
        CommandSubmitMessage(
          envelope: _envelope('commandSubmit'),
          commandId: 'cmd.shared',
          sessionId: 'totum.session.1',
          expiresAtUnixMs: 1893456000000,
          command: const ApproveCommand(
            requestId: 'req.approval.1',
            requestRevision: 1,
            actionDigest:
                'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855',
            confirmed: true,
          ),
        ).toJson(),
      );
      CommandReceiptMessage decided;
      while (true) {
        final message = await _receive(transport);
        if (message is CommandReceiptMessage) {
          decided = message;
          break;
        }
      }
      expect(decided.state, CommandState.succeeded);
      // La decisione pubblica `decided` prima della ricevuta e poi `applied`
      // e l'aggiornamento della sessione: li si consuma prima dell'avvio con
      // lo stesso identificativo.
      for (var i = 0; i < 2; i++) {
        expect(await _receive(transport), isA<StreamDeliveryMessage>());
      }

      final repeated = await _startAndReceipt(
        transport,
        _start('cmd.shared'),
      );
      expect(repeated.receipt, decided.receipt);
      expect(transport.startedSessions, isEmpty);
    });

    test('esiti scriptabili dell\'adapter', () async {
      final cases = <(SimulatedStartOutcome, CommandState, bool)>[
        (SimulatedStartOutcome.failed, CommandState.failed, false),
        (
          SimulatedStartOutcome.failedWithSession,
          CommandState.failed,
          true,
        ),
        (
          SimulatedStartOutcome.outcomeUnknown,
          CommandState.outcomeUnknown,
          false,
        ),
        (
          SimulatedStartOutcome.outcomeUnknownWithSession,
          CommandState.outcomeUnknown,
          true,
        ),
      ];
      for (final (index, entry) in cases.indexed) {
        final (outcome, state, withSession) = entry;
        transport = FixtureTransport(
          initialJournal: const <ProtocolMessage>[],
          grants: ScenarioHub.startGrants,
        )..nextStartOutcome = outcome;
        await _open(transport);
        final commandId = 'cmd.outcome.$index';
        final dispatched = await _startAndReceipt(
          transport,
          _start(commandId, projectId: _daemon, productId: 'claude-code'),
        );
        expect(dispatched.state, CommandState.dispatched);

        final result = await _lookup(transport, commandId);
        final receipt = result.foundReceipt!;
        expect(receipt.state, state, reason: '$outcome');
        expect(receipt.sessionId != null, withSession, reason: '$outcome');
        expect(
          transport.startedSessions.length,
          withSession ? 1 : 0,
          reason: '$outcome',
        );
        if (state == CommandState.failed) {
          expect(receipt.outcome, isA<OperationFailed>());
        }
        if (state == CommandState.outcomeUnknown) {
          expect(receipt.outcome, isA<OperationOutcomeUnknown>());
        }
        await transport.close();
      }
    });

    test('rifiuto dell\'adapter: rejected subito, registrato', () async {
      transport = FixtureTransport(
        initialJournal: const <ProtocolMessage>[],
        grants: ScenarioHub.startGrants,
      )..nextStartOutcome = SimulatedStartOutcome.rejectedByAdapter;
      await _open(transport);
      final receipt = await _startAndReceipt(
        transport,
        _start('cmd.refused'),
      );
      expect(receipt.state, CommandState.rejected);
      expect(receipt.error?.detail, 'operationRejected');
      expect((await _lookup(transport, 'cmd.refused')).isFound, isTrue);
      expect(transport.hasStartInCourse, isFalse);
    });

    test('un avvio che non conclude mai resta dispatched', () async {
      transport = FixtureTransport(
        initialJournal: const <ProtocolMessage>[],
        grants: ScenarioHub.startGrants,
      )..startResolvesOnLookup = 100;
      await _open(transport);
      await _startAndReceipt(transport, _start('cmd.slow'));
      for (var i = 0; i < 3; i++) {
        final result = await _lookup(transport, 'cmd.slow');
        expect(result.foundReceipt?.state, CommandState.dispatched);
      }
      expect(transport.hasStartInCourse, isTrue);
      transport.resolveStarts();
      final late = await _lookup(transport, 'cmd.slow');
      expect(late.foundReceipt?.state, CommandState.succeeded);
    });

    test('caduta prima della ricevuta: nulla è registrato', () async {
      transport = FixtureTransport(
        initialJournal: const <ProtocolMessage>[],
        grants: ScenarioHub.startGrants,
      )..nextStartDelivery = SimulatedStartDelivery.dropBeforeReceipt;
      await _open(transport);
      await transport.send(_start('cmd.dropped').toJson());
      expect(transport.isConnected, isFalse);

      // Alla riconnessione il comando non è registrato: il reinvio con lo
      // stesso identificativo lo porta a termine una volta sola.
      await _open(transport);
      expect((await _lookup(transport, 'cmd.dropped')).isFound, isFalse);
      final receipt = await _startAndReceipt(transport, _start('cmd.dropped'));
      expect(receipt.state, CommandState.dispatched);
      expect(transport.startSessions, hasLength(2));
    });

    test('caduta dopo la registrazione: la consultazione ritrova dispatched',
        () async {
      transport = FixtureTransport(
        initialJournal: const <ProtocolMessage>[],
        grants: ScenarioHub.startGrants,
      )
        ..nextStartDelivery = SimulatedStartDelivery.dropAfterRegistering
        ..startResolvesOnLookup = 100;
      await _open(transport);
      await transport.send(_start('cmd.registered').toJson());
      expect(transport.isConnected, isFalse);
      expect(transport.hasStartInCourse, isTrue);

      await _open(transport);
      final result = await _lookup(transport, 'cmd.registered');
      expect(result.foundReceipt?.state, CommandState.dispatched);
      final repeated = await _startAndReceipt(
        transport,
        _start('cmd.registered'),
      );
      expect(repeated.state, CommandState.dispatched);
    });
  });
}
