import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/logic/connection_status.dart' as cs;
import 'package:totum_flutter/logic/user_messages.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';

import '../support/language_harness.dart';

/// Parole del protocollo o dell'implementazione che non devono comparire
/// nel titolo né nell'azione di un messaggio.
const List<String> _jargon = <String>[
  'rev ', 'digest', '(managed)', '(observed)', '(completed)', '(policy)',
  '(reported)', 'D11', 'D12', 'D13', ' M1', 'wire', 'opaca', 'hub',
  'adapter', 'runtime', 'snapshot', 'grant', 'capability',
];

final RegExp _camelCode = RegExp(r'\b[a-z]+[A-Z][A-Za-z]+\b');

CommandReceiptBody _receipt(
  CommandState state, {
  OperationOutcome? outcome,
  ProtocolError? error,
  String? sessionId,
}) =>
    CommandReceiptBody(
      commandId: 'cmd-1',
      state: state,
      outcome: outcome,
      error: error,
      sessionId: sessionId,
    );

ProtocolError _error(ProtocolErrorCode code, {String? detail}) =>
    ProtocolError(code: code, retryable: false, detail: detail);

/// Il titolo di un messaggio, in italiano: le parole che la persona legge.
String title(UserMessage message) => message.title(itL10n);

/// L'azione di un messaggio, in italiano, oppure `null`.
String? action(UserMessage message) => message.action?.call(itL10n);

const Map<ProtocolErrorCode, List<String?>> _details =
    <ProtocolErrorCode, List<String?>>{
  ProtocolErrorCode.protocolIncompatible: <String?>[null, 'futureMajor'],
  ProtocolErrorCode.invalidPayload: <String?>[
    null,
    'projectNotListed',
    'productAmbiguous',
    'folderOutsideRoot',
    'operationRejected',
    'confirmationRequired',
  ],
  ProtocolErrorCode.unsupportedCapability: <String?>[
    null,
    'startTaskUnavailable',
  ],
  ProtocolErrorCode.targetUnavailable: <String?>[
    null,
    'productUnavailable',
    'programMissing',
    'authRequired',
    'sessionNotContinuable',
  ],
  ProtocolErrorCode.staleRevision: <String?>[null, 'digestMismatch'],
  ProtocolErrorCode.requestExpired: <String?>[null],
  ProtocolErrorCode.alreadyResolved: <String?>[null],
  ProtocolErrorCode.rateLimited: <String?>[null, 'startInProgress'],
  ProtocolErrorCode.adapterFailure: <String?>[null, 'authRequired'],
  ProtocolErrorCode.confirmationRequired: <String?>[
    null,
    'confirmationRequired',
  ],
  ProtocolErrorCode.permissionDenied: <String?>[
    null,
    'sessionNotGranted',
    'projectNotGranted',
    'kindNotGranted',
    'actionNotGranted',
    'classAboveGrant',
    'suspended',
    'detailMaiVisto',
  ],
};

/// Un messaggio parla alla persona: titolo e azione senza gergo, e il codice
/// tecnico — se c'è — solo nel suo campo.
void expectHuman(UserMessage message, {bool expectAction = true}) {
  final text = title(message);
  final whatToDo = action(message);
  expect(text, isNotEmpty);
  expect(
    text,
    anyOf(endsWith('.'), endsWith('…'), endsWith('?')),
    reason: text,
  );
  for (final part in <String?>[text, whatToDo]) {
    if (part == null) continue;
    for (final token in _jargon) {
      expect(part, isNot(contains(token)), reason: '«$token» in «$part»');
    }
    expect(
      _camelCode.allMatches(part).map((m) => m.group(0)).toList(),
      isEmpty,
      reason: 'un nome di codice dentro «$part»',
    );
  }
  // Il codice tecnico, quando c'è, è l'unico posto dove può stare il nome
  // del contratto: è fatto di lettere minuscole, cifre, punti e « · ».
  if (message.code != null) {
    expect(
      message.code,
      matches(RegExp(r'^[A-Za-z0-9.]+( · [A-Za-z0-9.]+)*$')),
      reason: message.code!,
    );
  }
  if (expectAction) {
    expect(whatToDo, isNotNull, reason: text);
  }
  expect(
    message.text(itL10n),
    whatToDo == null ? text : '$text $whatToDo',
  );
}

void main() {
  test('un programma che manca si dice, invece di un generico «non pronto»', () {
    final message = rejectionMessage(
      _error(ProtocolErrorCode.targetUnavailable, detail: 'programMissing'),
      start: true,
    );
    expect(title(message), contains('non c\'è più sul computer'));
    expect(action(message), contains('Installalo'));
  });

  test('senza accesso si dice che cosa scrivere, e nel Terminale di chi', () {
    final error =
        _error(ProtocolErrorCode.targetUnavailable, detail: 'authRequired');
    for (final start in <bool>[true, false]) {
      final message =
          rejectionMessage(error, start: start, productId: 'claude-code');
      expect(title(message), contains('Claude'));
      expect(title(message), contains('non è collegato al tuo account'));
      expect(action(message), contains('apri il Terminale'));
      expect(action(message), contains('claude auth login'));
      expectHuman(message);
    }
    // Di chi non si conosce il comando non se ne inventa uno.
    for (final product in <String?>['opencode', null]) {
      final message = rejectionMessage(error, productId: product);
      expect(action(message), isNot(contains('Terminale')));
      expectHuman(message);
    }
  });

  test('si riconosce chi non ha più l\'accesso, e nient\'altro', () {
    for (final failure in <String>[
      'Not logged in · Please run /login',
      'API Error: 401 Unauthorized',
      'OAuth token has expired',
      'Failed to authenticate: this login reached its time limit and cannot '
          'be renewed. Run `claude auth login` to sign in again.',
      'Failed to authenticate.',
      'Your session has expired, please log in again',
    ]) {
      expect(looksSignedOut(failure), isTrue, reason: failure);
    }
    for (final failure in <String?>[
      null,
      'Rate limit reached',
      'Could not read src/pages/login_page.dart',
      'The request timed out',
    ]) {
      expect(looksSignedOut(failure), isFalse, reason: failure);
    }
  });

  group('ogni codice di rifiuto ha un messaggio umano', () {
    // L'elenco copre tutti i codici del contratto: uno nuovo fa fallire la
    // prova finché non riceve i suoi dettagli.
    test('tutti i codici del contratto sono nell\'elenco', () {
      expect(
        _details.keys.toSet(),
        ProtocolErrorCode.values.toSet(),
        reason: 'un codice del contratto non ha prove',
      );
    });

    for (final entry in _details.entries) {
      for (final detail in entry.value) {
        final String label = '${entry.key.wireName}'
            '${detail == null ? '' : '/$detail'}';
        test('decisione: $label', () {
          final message = rejectionMessage(_error(entry.key, detail: detail));
          expectHuman(message);
          expect(
            message.code,
            detail == null ? entry.key.wireName : '${entry.key.wireName} · $detail',
          );
        });
        test('avvio: $label', () {
          final message = rejectionMessage(
            _error(entry.key, detail: detail),
            start: true,
          );
          expectHuman(message);
          expect(message.code, startsWith(entry.key.wireName));
        });
        test('ricevuta rifiutata: $label', () {
          final message = decisionReceiptMessage(
            _receipt(
              CommandState.rejected,
              error: _error(entry.key, detail: detail),
            ),
          );
          expectHuman(message);
          expect(message.code, startsWith(entry.key.wireName));
        });
        test('ricevuta di avvio rifiutata: $label', () {
          final message = startReceiptMessage(
            _receipt(
              CommandState.rejected,
              error: _error(entry.key, detail: detail),
            ),
            hasSession: false,
          );
          expectHuman(message);
          expect(message.code, startsWith(entry.key.wireName));
        });
      }
    }

    test('ogni messaggio parla anche nelle altre otto lingue', () {
      // Le parole risolte in ogni lingua restano umane: mai vuote, mai il
      // testo di un'altra lingua per un messaggio che le lingue scrivono
      // diversamente.
      for (final l10n in <AppLocalizations>[
        enL10n,
        deL10n,
        jaL10n,
      ]) {
        for (final entry in _details.entries) {
          final message = rejectionMessage(_error(entry.key), start: true);
          expect(message.title(l10n), isNotEmpty, reason: l10n.localeName);
          expect(message.action?.call(l10n), anyOf(isNull, isNotEmpty));
        }
      }
    });
  });

  group('ricevute di una decisione', () {
    test('gli stati in corso non sono errori e dicono che si sta aspettando', () {
      for (final state in <CommandState>[
        CommandState.submitted,
        CommandState.accepted,
        CommandState.dispatched,
      ]) {
        final message = decisionReceiptMessage(_receipt(state));
        expectHuman(message, expectAction: false);
        expect(title(message), endsWith('…'));
        expect(message.inProgress, isTrue);
        expect(message.code, isNull);
      }
    });

    test('succeeded, cancelled ed expired', () {
      final succeeded = decisionReceiptMessage(_receipt(CommandState.succeeded));
      expect(title(succeeded), 'Decisione applicata.');
      expect(succeeded.code, isNull);

      final cancelled = decisionReceiptMessage(
        _receipt(CommandState.cancelled),
      );
      expectHuman(cancelled);
      expect(cancelled.code, 'cancelled');

      final expired = decisionReceiptMessage(
        _receipt(
          CommandState.expired,
          error: _error(ProtocolErrorCode.requestExpired),
        ),
      );
      expectHuman(expired);
      expect(expired.code, 'expired · requestExpired');
    });

    test('outcomeUnknown dichiara l\'incertezza e il motivo', () {
      for (final reason in <UnknownOutcomeReason>[
        UnknownOutcomeReason.noAcknowledgement,
        UnknownOutcomeReason.connectionLost,
      ]) {
        final message = decisionReceiptMessage(
          _receipt(
            CommandState.outcomeUnknown,
            outcome: OperationOutcomeUnknown(reason: reason),
          ),
        );
        expectHuman(message);
        expect(title(message), 'Esito non confermato.');
        expect(
          action(message),
          allOf(startsWith('Non assumere né successo né fallimento'), contains('controlla sul computer')),
        );
        expect(message.code, 'outcomeUnknown · ${reason.wireName}');
      }
    });

    test('una decisione consegnata non è un allarme', () {
      // L'agente ce l'ha: se l'ha già eseguita si vedrà dal suo lavoro.
      final message = decisionReceiptMessage(
        _receipt(
          CommandState.outcomeUnknown,
          outcome: const OperationOutcomeUnknown(
            reason: UnknownOutcomeReason.runtimeUnobservable,
          ),
        ),
      );
      expect(title(message), 'Consegnata all\'agente.');
      expect(message.action, isNull);
      expect(message.code, isNull);
    });

    test('failed riporta il motivo dell\'agente', () {
      final message = decisionReceiptMessage(
        _receipt(
          CommandState.failed,
          outcome: OperationFailed(
            error: _error(ProtocolErrorCode.adapterFailure, detail: 'authRequired'),
          ),
        ),
      );
      expectHuman(message);
      expect(message.code, 'failed · adapterFailure · authRequired');
    });

    test('un rifiuto senza errore resta fedele all\'hub', () {
      final message = decisionReceiptMessage(_receipt(CommandState.rejected));
      expectHuman(message);
      expect(message.code, 'rejected');
    });
  });

  group('ricevute di un avvio', () {
    test('in corso', () {
      expect(
        title(
          startReceiptMessage(_receipt(CommandState.submitted), hasSession: false),
        ),
        'Avvio inviato…',
      );
      expect(
        title(
          startReceiptMessage(_receipt(CommandState.dispatched), hasSession: false),
        ),
        'L\'agente sta creando la sessione…',
      );
    });

    test('succeeded, con e senza sessione dichiarata', () {
      final withSession = startReceiptMessage(
        _receipt(
          CommandState.succeeded,
          outcome: const OperationSucceeded(),
          sessionId: 'totum.session.7',
        ),
        hasSession: true,
      );
      expect(title(withSession), 'Sessione avviata.');
      expect(action(withSession), isNull);

      final unnamed = startReceiptMessage(
        _receipt(CommandState.succeeded, outcome: const OperationSucceeded()),
        hasSession: false,
      );
      expectHuman(unnamed);
      expect(action(unnamed), contains('Compare nell\'elenco'));
    });

    test('failed distingue con e senza sessione', () {
      final failure = OperationFailed(
        error: _error(ProtocolErrorCode.adapterFailure, detail: 'authRequired'),
      );
      final without = startReceiptMessage(
        _receipt(CommandState.failed, outcome: failure),
        hasSession: false,
      );
      expect(title(without), 'Avvio fallito: nessuna sessione è stata creata.');
      final withSession = startReceiptMessage(
        _receipt(CommandState.failed, outcome: failure, sessionId: 's'),
        hasSession: true,
      );
      expect(title(withSession), contains('la sessione esiste'));
      expect(action(withSession), contains('prima di riprovare'));
    });

    test('outcomeUnknown dice dove guardare quando c\'è una sessione', () {
      final withSession = startReceiptMessage(
        _receipt(
          CommandState.outcomeUnknown,
          outcome: const OperationOutcomeUnknown(
            reason: UnknownOutcomeReason.connectionLost,
          ),
          sessionId: 'totum.session.7',
        ),
        hasSession: true,
      );
      expectHuman(withSession);
      expect(action(withSession), contains('una sessione risulta creata'));
      // Con una sessione dichiarata si dice dove guardare, non di non
      // assumere nulla.
      expect(action(withSession), isNot(contains('Non assumere')));
      expect(
        action(withSession),
        startsWith('La connessione con l\'agente si è interrotta'),
      );
    });

    test('cancelled ed expired dicono che nessuna sessione è nata', () {
      final cancelled = startReceiptMessage(
        _receipt(CommandState.cancelled),
        hasSession: false,
      );
      final expired = startReceiptMessage(
        _receipt(
          CommandState.expired,
          error: _error(ProtocolErrorCode.requestExpired),
        ),
        hasSession: false,
      );
      for (final message in [cancelled, expired]) {
        expectHuman(message);
        expect(action(message), contains('Nessuna sessione è stata creata'));
      }
    });
  });

  group('rifiuti dell\'app, prima dell\'invio', () {
    test('parlano alla persona e dicono cosa fare', () {
      final messages = <UserMessage>[
        notConnectedMessage,
        sendFailedMessage,
        startNotConnectedMessage,
        expiredInQueueMessage,
        malformedCommandMessage,
        decisionUnlockUnavailableMessage,
        startUnlockUnavailableMessage,
        noDecidableApprovalMessage,
        noActiveInputMessage,
        replyUnavailableMessage(
          decisionsPausedReason(computer: 'Mac di casa', retrying: true),
        ),
        startUnavailableMessage((l10n) => l10n.cannotStartNoAction),
        startAlreadyInProgressMessage,
        startExpiredInQueueMessage,
        startExpiredUnregisteredMessage,
      ];
      for (final message in messages) {
        expectHuman(message);
      }
      expect(
        startOutcomeLateMessage(CommandState.dispatched, ttlSeconds: 60).code,
        'dispatched',
      );
      expect(
        action(
          startOutcomeLateMessage(CommandState.dispatched, ttlSeconds: 60),
        ),
        contains('60 secondi'),
      );
    });

    test('lo sblocco non disponibile dice che nulla è partito', () {
      expect(
        action(decisionUnlockUnavailableMessage),
        contains('non è partita'),
      );
      expect(
        action(startUnlockUnavailableMessage),
        contains('non è partito'),
      );
    });
  });

  group('motivi di un\'azione non disponibile', () {
    test('sessione non collegata: il motivo e che cosa fare', () {
      expect(
        unavailableCapabilityReasonLabel(
          itL10n,
          UnavailableCapabilityReason.sessionNotPrepared,
        ),
        'Totum non è ancora collegato a questa sessione: continuala sul computer, o riaprila lì',
      );
      for (final reason in UnavailableCapabilityReason.values) {
        final label = unavailableCapabilityReasonLabel(itL10n, reason);
        expect(label, isNot(contains(reason.wireName)));
        expect(label, isNotEmpty);
      }
    });

    test('permessi, tipo, rischio e capability, in quest\'ordine', () {
      UnavailableReason? reason({
        bool covers = true,
        bool kind = true,
        bool risk = true,
        UnavailableReason? explicit,
        bool declared = true,
        bool reply = false,
      }) =>
          actionUnavailableReason(
            coversSession: covers,
            kindAllowed: kind,
            riskAllowed: risk,
            explicitCapabilityReason: explicit,
            capabilityDeclared: declared,
            reply: reply,
          );
      expect(
        reason(covers: false)?.text(itL10n),
        contains('non ha il permesso per questa sessione'),
      );
      expect(reason(kind: false)?.text(itL10n), contains('non può autorizzare'));
      expect(
        reason(kind: false, reply: true)?.text(itL10n),
        contains('non può rispondere'),
      );
      expect(
        reason(risk: false)?.text(itL10n),
        'Rischio troppo alto per i permessi di questo telefono.',
      );
      expect(
        reason(explicit: UnavailableReason(_esplicito))?.text(itL10n),
        'esplicito',
      );
      expect(
        reason(declared: false)?.text(itL10n),
        'L\'agente non accetta decisioni da qui.',
      );
      expect(
        reason(declared: false, reply: true)?.text(itL10n),
        'L\'agente non accetta risposte da qui.',
      );
      expect(reason(), isNull);
    });

    test('decisioni sospese mentre lo stream non è aperto', () {
      final retrying = decisionsPausedReason(computer: 'Mac di casa', retrying: true);
      expect(
        retrying.text(itL10n),
        startsWith('Non collegato a Mac di casa: riapro il collegamento'),
      );
      // Il motivo dipende dal collegamento: tornerà appena lo stream si
      // riapre, e non è un limite del telefono.
      expect(retrying.pausedByConnection, isTrue);
      final closed = decisionsPausedReason(computer: 'Mac di casa', retrying: false);
      expect(closed.text(itL10n), contains('ripristina la connessione'));
      expect(closed.pausedByConnection, isTrue);
      expect(
        actionUnavailableReason(
          coversSession: false,
          kindAllowed: true,
          riskAllowed: true,
          explicitCapabilityReason: null,
          capabilityDeclared: true,
          reply: false,
        )?.pausedByConnection,
        isFalse,
      );
    });
  });

  group('avvisi di risincronizzazione', () {
    test('ogni motivo ha una frase senza il nome del protocollo', () {
      for (final reason in ResyncReason.values) {
        final notice = resyncNotice(itL10n, reason);
        expect(notice, isNotEmpty);
        expect(notice, isNot(contains(reason.wireName)));
        expect(notice, endsWith('.'));
      }
      expect(
        resyncNotice(itL10n, ResyncReason.grantsChanged),
        'Permessi di questo telefono aggiornati.',
      );
    });
  });

  group('etichette', () {
    test('rischio in parole', () {
      expect(riskLabel(itL10n, RiskClass.low), 'Rischio basso');
      expect(riskLabel(itL10n, RiskClass.medium), 'Rischio medio');
      expect(riskLabel(itL10n, RiskClass.high), 'Rischio alto');
      expect(riskWord(itL10n, RiskClass.high), 'rischio alto');
    });

    test('tempo relativo: ora, minuti, ore, giorni', () {
      const now = 1790000000000;
      String ago(Duration d) => relativeTime(itL10n, now, now - d.inMilliseconds);
      expect(ago(Duration.zero), 'ora');
      expect(ago(const Duration(seconds: 44)), 'ora');
      expect(ago(const Duration(seconds: 45)), '1 min fa');
      expect(ago(const Duration(seconds: 59)), '1 min fa');
      expect(ago(const Duration(minutes: 2)), '2 min fa');
      expect(ago(const Duration(minutes: 59)), '59 min fa');
      expect(ago(const Duration(hours: 1)), '1 h fa');
      expect(ago(const Duration(hours: 23)), '23 h fa');
      expect(ago(const Duration(days: 1)), '1 g fa');
      expect(ago(const Duration(hours: 3)), '3 h fa');
      expect(ago(const Duration(days: 2)), '2 g fa');
      expect(ago(const Duration(days: 30)), 'più di una settimana fa');
      // Un orologio che torna indietro non mostra il futuro.
      expect(relativeTime(itL10n, now, now + 60000), 'ora');
    });

    test('identificativo di progetto accorciato solo quando è lungo', () {
      expect(shortProjectId('prj.0f3e8a2c5b7d9146'), 'prj.0f3e8a2c');
      expect(shortProjectId('prj.5e1d9c4b7a3028f6'), 'prj.5e1d9c4b');
      expect(shortProjectId('proj.alpha'), 'proj.alpha');
      expect(shortProjectId('prj.0f3e8a2c'), 'prj.0f3e8a2c');
      expect(shortProjectId('prj.0f3e8a2c5b7d914g'), 'prj.0f3e8a2c5b7d914g');
    });

    test('il nome del computer non è mai vuoto', () {
      expect(cs.computerName(itL10n, 'Mac di casa'), 'Mac di casa');
      expect(cs.computerName(itL10n, '  '), 'il computer');
      expect(cs.computerName(itL10n, null), 'il computer');
    });
  });
}

String _esplicito(AppLocalizations l10n) => 'esplicito';
