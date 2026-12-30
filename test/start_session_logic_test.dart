import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/data/agent_catalog.dart';
import 'package:totum_flutter/logic/start_session.dart';
import 'package:totum_flutter/logic/user_messages.dart';
import 'package:totum_flutter/models/models.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/transport/controller_grants.dart';
import 'package:totum_flutter/transport/scenario_hub.dart';

import 'support/language_harness.dart';

const _prjA = 'prj.0f3e8a2c5b7d9146';
const _prjB = 'prj.5e1d9c4b7a3028f6';

const _catalog = ProjectCatalog(
  status: ProjectCatalogStatus.ready,
  projects: <ProjectSummary>[
    ProjectSummary(
      projectId: _prjA,
      label: 'totum-daemon',
      agents: <String>['claude-code', 'gemini-cli'],
    ),
    ProjectSummary(
      projectId: _prjB,
      agents: <String>['zcode'],
    ),
    ProjectSummary(
      projectId: 'prj.9c4b7a3028f6e1d5',
      agents: <String>[],
    ),
  ],
);

CommandReceiptBody _rejected(
  ProtocolErrorCode code, {
  String? detail,
  bool retryable = false,
}) =>
    CommandReceiptBody(
      commandId: 'cmd-1',
      state: CommandState.rejected,
      error: ProtocolError(code: code, retryable: retryable, detail: detail),
    );

void main() {
  test('la cartella che un agente non vede si dice in parole', () {
    final message = rejectionMessage(
      const ProtocolError(
        code: ProtocolErrorCode.invalidPayload,
        retryable: false,
        detail: 'folderOutsideRoot',
      ),
      start: true,
    );
    expect(message.title(itL10n), 'Questo agente non può lavorare in quella cartella.');
  });

  group('AD-059: identità visiva degli agenti dell\'elenco', () {
    test('la mappatura dal productId al marchio è esplicita', () {
      expect(agentForProductId('gemini-cli'), AgentId.gemini);
      expect(agentDisplayName('gemini-cli'), 'Gemini CLI');
      expect(agentForProductId('claude-code'), AgentId.claude);
      expect(agentDisplayName('claude-code'), 'Claude Code');
      for (final entry in productIdAgents.entries) {
        expect(agentDisplayName(entry.key), agentsMap[entry.value]!.name);
      }
    });

    test('un prodotto sconosciuto usa il marchio generico e il suo productId',
        () {
      expect(agentForProductId('nuovo'), isNull);
      expect(logoForProductId('nuovo'), AgentId.other);
      expect(agentDisplayName('nuovo'), 'Nuovo');
      expect(agentDisplayName('nuovo-agente_cli'), 'Nuovo Agente CLI');
      expect(agentDisplayName('reference'), 'Reference');
      // Un prodotto noto con suffici o prefissi non è lo stesso prodotto.
      expect(agentForProductId('gemini-cli-2'), isNull);
      expect(agentDisplayName('x-gemini-cli'), 'X Gemini CLI');
    });

    test('il nome breve del computer è la prima parola dell\'hub', () {
      expect(shortComputerName(itL10n, 'Mac di casa'), 'Mac');
      expect(shortComputerName(itL10n, '  MacBook   Pro '), 'MacBook');
      expect(shortComputerName(itL10n, 'studio'), 'studio');
      expect(shortComputerName(itL10n, ''), 'computer');
      expect(shortComputerName(itL10n, null), 'computer');
    });

    test('gli agenti avviabili sono l\'unione ordinata delle voci', () {
      expect(startableAgents(_catalog), ['claude-code', 'gemini-cli', 'zcode']);
      expect(startableAgents(const ProjectCatalog()), isEmpty);
    });

    test('i progetti sono quelli che offrono l\'agente scelto', () {
      expect(
        projectsOffering(_catalog, 'gemini-cli').map((p) => p.projectId),
        [_prjA],
      );
      expect(
        projectsOffering(_catalog, 'zcode').single.displayName,
        _prjB,
        reason: 'senza etichetta vale l\'identificativo',
      );
      expect(projectsOffering(_catalog, 'assente'), isEmpty);
    });
  });

  group('AD-059: perché un telefono non può avviare', () {
    test('con azione e classe high nulla da spiegare', () {
      expect(explainStartUnavailable(ScenarioHub.startGrants), isNull);
    });

    test('senza l\'azione lo dice e nomina dove si cambia, senza comandi', () {
      const grants = ControllerGrantConfig(
        destinations: <String>{'project:$_prjB', 'hub'},
        allowedKinds: <RequestKind>{RequestKind.input},
        maxClass: RiskClass.medium,
      );
      final reason = explainStartUnavailable(grants)!(itL10n);
      expect(reason, itL10n.cannotStartNoAction);
      expect(reason, contains('Questo telefono non può avviare sessioni'));
      expect(reason, contains('Totum → Connessioni → Modifica permessi'));
      // Nessun comando da terminale in nessuna schermata (22 dicembre 2026):
      // `totum` non è nel PATH di chi installa l'app dal DMG.
      expect(reason, isNot(contains('totum ')));
      expect(reason, isNot(contains('--')));
      expect(reason, isNot(contains('`')));
    });

    test('azione concessa con classe troppo bassa ha la sua spiegazione', () {
      const grants = ControllerGrantConfig(
        destinations: <String>{'hub'},
        maxClass: RiskClass.low,
        actions: <ControllerAction>{ControllerAction.startSession},
      );
      final reason = explainStartUnavailable(grants)!(itL10n);
      expect(reason, itL10n.cannotStartClassTooLow);
      expect(reason, contains('rischio alto'));
      expect(reason, isNot(contains('totum ')));
      expect(reason, isNot(contains('`')));
    });

    test('senza destinazioni né tipi la ragione è sempre quella dell\'azione', () {
      expect(
        explainStartUnavailable(ControllerGrantConfig.none)!(itL10n),
        itL10n.cannotStartNoAction,
      );
      expect(
        explainStartUnavailable(ControllerGrantConfig.localTest)!(itL10n),
        itL10n.cannotStartNoAction,
      );
    });
  });

  group('AD-059: il testo delle ricevute di avvio', () {
    CommandReceiptBody body(
      CommandState state, {
      OperationOutcome? outcome,
      ProtocolError? error,
      String? sessionId,
    }) =>
        CommandReceiptBody(
          commandId: 'cmd-1765800123456-4242-3',
          state: state,
          outcome: outcome,
          error: error,
          sessionId: sessionId,
        );

    test('i rifiuti dell\'autorizzazione e della conversazione, per dettaglio',
        () {
      final cases = <(CommandReceiptBody, String)>[
        (
          _rejected(
            ProtocolErrorCode.permissionDenied,
            detail: 'projectNotGranted',
          ),
          'non ha il permesso per questo progetto',
        ),
        (
          _rejected(
            ProtocolErrorCode.permissionDenied,
            detail: 'actionNotGranted',
          ),
          'non può avviare sessioni',
        ),
        (
          _rejected(
            ProtocolErrorCode.permissionDenied,
            detail: 'classAboveGrant',
          ),
          'non può avviare sessioni',
        ),
        (
          _rejected(ProtocolErrorCode.permissionDenied, detail: 'suspended'),
          'sospese',
        ),
        (
          _rejected(ProtocolErrorCode.permissionDenied),
          'non ha il permesso',
        ),
        (
          _rejected(
            ProtocolErrorCode.confirmationRequired,
            detail: 'confirmationRequired',
            retryable: true,
          ),
          'conferma esplicita',
        ),
        (
          _rejected(
            ProtocolErrorCode.invalidPayload,
            detail: 'projectNotListed',
          ),
          'non è più nell\'elenco',
        ),
        (
          _rejected(
            ProtocolErrorCode.invalidPayload,
            detail: 'productAmbiguous',
          ),
          'quale agente avviare',
        ),
        (
          _rejected(
            ProtocolErrorCode.invalidPayload,
            detail: 'operationRejected',
          ),
          'non ha accettato la cartella o l\'istruzione',
        ),
        (
          _rejected(
            ProtocolErrorCode.targetUnavailable,
            detail: 'productUnavailable',
            retryable: true,
          ),
          'Nessun agente è pronto',
        ),
        (
          _rejected(
            ProtocolErrorCode.unsupportedCapability,
            detail: 'startTaskUnavailable',
            retryable: true,
          ),
          'non può avviare sessioni da remoto',
        ),
        (
          _rejected(
            ProtocolErrorCode.rateLimited,
            detail: 'startInProgress',
            retryable: true,
          ),
          'Un altro avvio è ancora in corso',
        ),
      ];
      for (final (receipt, expected) in cases) {
        final presentation = describeStartReceipt(receipt);
        expect(
          presentation.message.text(itL10n),
          contains(expected),
          reason: '${receipt.error?.code}/${receipt.error?.detail}',
        );
        expect(presentation.isError, isTrue);
        expect(presentation.isUncertain, isFalse);
        // Il titolo e l'azione parlano italiano: il codice del contratto sta
        // nel suo campo, in piccolo.
        final error = receipt.error!;
        expect(
          presentation.message.code,
          '${error.code.wireName}'
          '${error.detail == null ? '' : ' · ${error.detail}'}',
        );
        for (final part in [presentation.message.title(itL10n), presentation.message.action?.call(itL10n)]) {
          expect(part, isNot(contains(error.code.wireName)));
        }
        expect(presentation.message.action?.call(itL10n), isNotNull,
            reason: 'ogni rifiuto dice cosa fare');
      }
    });

    test('un rifiuto con un codice non previsto resta fedele al contratto', () {
      final presentation = describeStartReceipt(
        _rejected(ProtocolErrorCode.adapterFailure, detail: 'nonRegistrato'),
      );
      expect(
        presentation.message.title(itL10n),
        'L\'agente non è riuscito ad avviare la sessione.',
      );
      expect(
        presentation.message.action?.call(itL10n),
        'Controlla l\'agente sul computer e riprova.',
      );
      expect(presentation.message.code, 'adapterFailure · nonRegistrato');
      expect(presentation.isError, isTrue);
    });

    test('in corso: submitted, accepted e dispatched non sono errori', () {
      final expected = <CommandState, String>{
        CommandState.submitted: 'Avvio inviato…',
        CommandState.accepted: 'Avvio registrato dal computer…',
        CommandState.dispatched: 'L\'agente sta creando la sessione…',
      };
      for (final entry in expected.entries) {
        final presentation = describeStartReceipt(body(entry.key));
        expect(presentation.message.title(itL10n), entry.value);
        expect(presentation.message.action?.call(itL10n), isNull);
        expect(presentation.isError, isFalse, reason: '${entry.key}');
        expect(presentation.isUncertain, isFalse, reason: '${entry.key}');
        expect(presentation.message.title(itL10n), endsWith('…'));
      }
    });

    test('succeeded nomina la sessione senza aggiungere esiti', () {
      final started = describeStartReceipt(
        body(
          CommandState.succeeded,
          outcome: const OperationSucceeded(),
          sessionId: 'totum.session.7',
        ),
      );
      expect(started.message.title(itL10n), 'Sessione avviata.');
      expect(started.message.action?.call(itL10n), isNull);
      expect(started.isError, isFalse);
      expect(started.isUncertain, isFalse);

      final unnamed = describeStartReceipt(
        body(CommandState.succeeded, outcome: const OperationSucceeded()),
      );
      expect(unnamed.message.action?.call(itL10n), contains('Compare nell\'elenco'));
    });

    test('failed distingue con e senza sessione dichiarata', () {
      const failure = OperationFailed(
        error: ProtocolError(
          code: ProtocolErrorCode.adapterFailure,
          retryable: false,
          detail: 'authRequired',
        ),
      );
      final without = describeStartReceipt(
        body(CommandState.failed, outcome: failure),
      );
      expect(
        without.message.title(itL10n),
        'Avvio fallito: nessuna sessione è stata creata.',
      );
      expect(
        without.message.action?.call(itL10n),
        'Controlla l\'agente sul computer e riprova.',
      );
      expect(without.message.code, 'failed · adapterFailure · authRequired');
      expect(without.isError, isTrue);
      expect(without.isUncertain, isFalse);

      final withSession = describeStartReceipt(
        body(
          CommandState.failed,
          outcome: failure,
          sessionId: 'totum.session.7',
        ),
      );
      expect(withSession.message.title(itL10n), contains('la sessione esiste'));
      expect(withSession.message.action?.call(itL10n), contains('prima di riprovare'));
    });

    test('outcomeUnknown dichiara l\'incertezza e il motivo', () {
      final reasons = <UnknownOutcomeReason, String>{
        UnknownOutcomeReason.noAcknowledgement: 'l\'agente non ha confermato',
        UnknownOutcomeReason.connectionLost:
          'connessione con l\'agente si è interrotta',
        UnknownOutcomeReason.runtimeUnobservable: 'entro la scadenza',
      };
      for (final entry in reasons.entries) {
        final presentation = describeStartReceipt(
          body(
            CommandState.outcomeUnknown,
            outcome: OperationOutcomeUnknown(reason: entry.key),
          ),
        );
        expect(
          presentation.message.title(itL10n),
          'Esito dell\'avvio non confermato.',
          reason: '${entry.key}',
        );
        expect(
          presentation.message.action?.call(itL10n),
          allOf(
            contains('Non assumere né successo né fallimento'),
            contains(entry.value),
            contains('controlla sul computer prima di riprovare'),
          ),
          reason: '${entry.key}',
        );
        expect(
          presentation.message.code,
          'outcomeUnknown · ${entry.key.wireName}',
        );
        expect(presentation.isUncertain, isTrue);
        expect(presentation.isError, isTrue);
      }

      final withSession = describeStartReceipt(
        body(
          CommandState.outcomeUnknown,
          outcome: const OperationOutcomeUnknown(
            reason: UnknownOutcomeReason.connectionLost,
          ),
          sessionId: 'totum.session.7',
        ),
      );
      expect(withSession.message.action?.call(itL10n), contains('controllala sul computer'));
      expect(withSession.message.action?.call(itL10n), isNot(contains('Non assumere')));
    });

    test('expired e cancelled dicono che nessuna sessione è nata', () {
      final expired = describeStartReceipt(
        body(
          CommandState.expired,
          error: const ProtocolError(
            code: ProtocolErrorCode.requestExpired,
            retryable: false,
          ),
        ),
      );
      expect(expired.message.title(itL10n), 'Avvio scaduto.');
      expect(
        expired.message.action?.call(itL10n),
        contains('Nessuna sessione è stata creata'),
      );
      expect(expired.isError, isTrue);

      final cancelled = describeStartReceipt(body(CommandState.cancelled));
      expect(cancelled.message.action?.call(itL10n), contains('riavviato'));
      expect(
        cancelled.message.action?.call(itL10n),
        contains('Nessuna sessione è stata creata'),
      );
      expect(cancelled.isError, isFalse);
      expect(cancelled.isUncertain, isFalse);
    });
  });

  group('AD-059: stato della ricevuta nel foglio', () {
    test('soltanto gli stati finali sono conclusi', () {
      for (final state in <CommandState>[
        CommandState.submitted,
        CommandState.accepted,
        CommandState.dispatched,
      ]) {
        expect(
          StartNotice(
            commandId: 'c',
            state: state,
            message: UserMessage((l10n) => ''),
            productId: 'p',
            projectId: 'prj.0000000000000000',
          ).isSettled,
          isFalse,
          reason: '$state',
        );
      }
      for (final state in <CommandState>[
        CommandState.succeeded,
        CommandState.failed,
        CommandState.outcomeUnknown,
        CommandState.rejected,
        CommandState.expired,
        CommandState.cancelled,
      ]) {
        expect(
          StartNotice(
            commandId: 'c',
            state: state,
            message: UserMessage((l10n) => ''),
            productId: 'p',
            projectId: 'prj.0000000000000000',
          ).isSettled,
          isTrue,
          reason: '$state',
        );
      }
    });

    test('la bozza è completa solo con agente, progetto e istruzione', () {
      expect(const StartDraft().isComplete, isFalse);
      expect(
        const StartDraft(productId: 'gemini-cli', projectId: _prjA).isComplete,
        isFalse,
      );
      expect(
        const StartDraft(productId: 'gemini-cli', prompt: 'x').isComplete,
        isFalse,
      );
      expect(
        const StartDraft(
          productId: 'gemini-cli',
          projectId: _prjA,
          prompt: '  \n ',
        ).isComplete,
        isFalse,
      );
      expect(
        const StartDraft(
          productId: 'gemini-cli',
          projectId: _prjA,
          prompt: ' Spiega ',
        ).isComplete,
        isTrue,
      );
    });
  });
}

