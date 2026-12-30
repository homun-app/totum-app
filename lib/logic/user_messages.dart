import 'dart:ui' show Locale;

import 'package:flutter/foundation.dart';

import '../l10n/generated/app_localizations.dart';
import '../l10n/l10n.dart' show LocalizedText;
import '../models/models.dart' show AgentId;
import '../protocol/protocol_models.dart';
import 'session_mapping.dart'
    show mapProductIdToAgentId, sessionProductDisplayName;

/// Una cosa da dire alla persona che usa l'app.
///
/// Ogni ricevuta, rifiuto o errore diventa [title] (cosa è successo, in
/// parole), [action] (cosa fare) e, soltanto per chi deve fare una diagnosi,
/// [code]: il codice tecnico del protocollo, che non compare mai dentro le
/// altre due parti e si mostra in piccolo in fondo.
///
/// Il titolo e l'azione sono [LocalizedText]: una ricevuta resta nello stato
/// anche per un po', e cambia lingua insieme all'app.
@immutable
final class UserMessage {
  const UserMessage(this.title, {this.action, this.code}) : inProgress = false;

  /// Stato che sta ancora evolvendo: finisce con i puntini di sospensione.
  const UserMessage.inProgress(this.title, {this.code})
    : action = null,
      inProgress = true;

  final LocalizedText title;

  /// Cosa fare, se c'è qualcosa da fare.
  final LocalizedText? action;

  /// Codice tecnico del protocollo (`permissionDenied · classAboveGrant`).
  final String? code;

  /// Vero per uno stato che sta ancora evolvendo.
  final bool inProgress;

  /// Titolo e azione in un unico testo.
  String text(AppLocalizations l10n) {
    final action = this.action;
    final title = this.title(l10n);
    return action == null ? title : '$title ${action(l10n)}';
  }

  /// Le parole del messaggio in una lingua fissa: due messaggi sono uguali
  /// quando dicono la stessa cosa.
  static final AppLocalizations _canonical =
      lookupAppLocalizations(const Locale('en'));

  String get _words => text(_canonical);

  @override
  bool operator ==(Object other) =>
      other is UserMessage && other._words == _words && other.code == code;

  @override
  int get hashCode => Object.hash(_words, code);

  @override
  String toString() => _words;
}

/// Il motivo per cui da qui non si può decidere o rispondere: le parole, da
/// risolvere nella lingua corrente, e se dipende dal collegamento. Un motivo
/// che dipende dal collegamento non è un limite del telefono: torna appena lo
/// stream si riapre.
@immutable
final class UnavailableReason {
  const UnavailableReason(
    this.text, {
    this.pausedByConnection = false,
    this.missingPermission = false,
  });

  /// Una domanda dell'agente: da qui si legge, si risponde sul computer.
  static final UnavailableReason question =
      UnavailableReason((l10n) => l10n.answerOnComputer);

  /// C'è un permesso aperto: un'istruzione resterebbe in coda dietro.
  static final UnavailableReason decideFirst =
      UnavailableReason((l10n) => l10n.decideFirst);

  /// Nessuno attende un suggerimento in questo momento (AD-083).
  static UnavailableReason suggestLater(String agent) =>
      UnavailableReason((l10n) => l10n.suggestWhenFinished(agent));

  /// Lavora, e un messaggio mandato adesso sarebbe rifiutato (AD-088).
  static UnavailableReason writeLater(String agent) =>
      UnavailableReason((l10n) => l10n.writeWhenFinished(agent));

  /// Un messaggio attende già: finché non lo prende non se ne manda un altro.
  static UnavailableReason queued(
    String agent, {
    QueuedFor? waitsFor,
    Passage? passage,
  }) => UnavailableReason((l10n) => queuedText(l10n, agent, waitsFor, passage));

  /// La tiene la sua applicazione, collegata anche al telefono (AD-120).
  static UnavailableReason followed(String agent) =>
      UnavailableReason((l10n) => l10n.passageFollowed(agent));

  /// La sessione non si vede più: chi l'ha aperta l'ha chiusa, o non risponde.
  static final UnavailableReason sessionGone =
      UnavailableReason((l10n) => l10n.reasonSessionGone);

  /// Un suggerimento è appena partito e non si sa ancora com'è andata.
  static UnavailableReason suggestOnItsWay(String agent) =>
      UnavailableReason((l10n) => l10n.suggestOnItsWay(agent));

  final LocalizedText text;
  final bool pausedByConnection;

  /// Vero quando manca un permesso di questo telefono: si dà dal computer.
  final bool missingPermission;
}

String _technicalCode(String code, [String? detail]) =>
    detail == null ? code : '$code · $detail';

String _errorCode(ProtocolError error) =>
    _technicalCode(error.code.wireName, error.detail);

// --- Rifiuti dell'hub ---------------------------------------------------------

/// Rifiuto dell'hub per un comando: [start] distingue un avvio di sessione da
/// una decisione su una richiesta, perché alcuni dettagli cambiano significato.
/// [productId] è l'agente a cui era diretto, se si sa.
UserMessage rejectionMessage(
  ProtocolError error, {
  bool start = false,
  String? productId,
}) {
  final code = _errorCode(error);
  final detail = error.detail;
  switch (error.code) {
    case ProtocolErrorCode.permissionDenied:
      return permissionDeniedMessage(detail, start: start);
    case ProtocolErrorCode.confirmationRequired:
      return UserMessage(
        (l10n) => start
            ? l10n.messageStartNeedsConfirmationTitle
            : l10n.messageActionNeedsConfirmationTitle,
        action: (l10n) => l10n.messageHoldConfirmAction,
        code: code,
      );
    case ProtocolErrorCode.staleRevision:
      if (detail == 'digestMismatch') {
        return UserMessage(
          (l10n) => l10n.messageRequestChangedTitle,
          action: (l10n) => l10n.messageRequestChangedAction,
          code: code,
        );
      }
      return UserMessage(
        (l10n) => l10n.messageRequestUpdatedTitle,
        action: (l10n) => l10n.messageRequestUpdatedAction,
        code: code,
      );
    case ProtocolErrorCode.alreadyResolved:
      return UserMessage(
        (l10n) => l10n.messageAlreadyResolvedTitle,
        action: (l10n) => l10n.messageAlreadyResolvedAction,
        code: code,
      );
    case ProtocolErrorCode.requestExpired:
      return UserMessage(
        (l10n) => l10n.messageRequestExpiredTitle,
        action: (l10n) => l10n.messageRequestExpiredAction,
        code: code,
      );
    case ProtocolErrorCode.unsupportedCapability:
      return UserMessage(
        (AppLocalizations l10n) => start
            ? l10n.messageStartUnsupportedTitle
            : l10n.messageActionUnsupportedTitle,
        action: (AppLocalizations l10n) => start
            ? l10n.messageStartFromComputerAction
            : l10n.messageContinueFromComputerAction,
        code: code,
      );
    case ProtocolErrorCode.targetUnavailable:
      if (needsSignIn(error)) {
        final agent = productId == null
            ? null
            : mapProductIdToAgentId(productId);
        String name(AppLocalizations l10n) => productId == null
            ? l10n.someAgent
            : sessionProductDisplayName(productId);
        return UserMessage(
          (l10n) => l10n.signInNeededTitle(name(l10n)),
          action: (l10n) => signInText(l10n, agent, name(l10n)),
          code: code,
        );
      }
      if (detail == 'programMissing') {
        return UserMessage(
          (l10n) => l10n.messageProgramMissingTitle,
          action: (l10n) => l10n.messageProgramMissingAction,
          code: code,
        );
      }
      return UserMessage(
        (AppLocalizations l10n) => start
            ? l10n.messageNoAgentReadyTitle
            : l10n.messageTargetUnavailableTitle,
        action: (AppLocalizations l10n) => start
            ? l10n.messageNoAgentReadyAction
            : l10n.messageTargetUnavailableAction,
        code: code,
      );
    case ProtocolErrorCode.invalidPayload:
      final (LocalizedText title, LocalizedText action) = switch (detail) {
        'projectNotListed' => (
          (l10n) => l10n.messageProjectNotListedTitle,
          (l10n) => l10n.messageProjectNotListedAction,
        ),
        'folderOutsideRoot' => (
          (l10n) => l10n.messageFolderNotSeenTitle,
          (l10n) => l10n.messageFolderNotSeenAction,
        ),
        'productAmbiguous' => (
          (l10n) => l10n.messageProductAmbiguousTitle,
          (l10n) => l10n.messageStartFromComputerAction,
        ),
        'operationRejected' => (
          (l10n) => l10n.messageOperationRejectedTitle,
          (l10n) => l10n.messageCheckProjectAction,
        ),
        'confirmationRequired' => (
          (l10n) => l10n.messageStartNeedsConfirmationTitle,
          (l10n) => l10n.messageHoldConfirmAction,
        ),
        _ =>
          start
              ? (
                  (l10n) => l10n.messageStartRejectedTitle,
                  (l10n) => l10n.messageStartRejectedAction,
                )
              : (
                  (l10n) => l10n.messageCommandInvalidTitle,
                  (l10n) => l10n.messageCommandInvalidAction,
                ),
      };
      return UserMessage(title, action: action, code: code);
    case ProtocolErrorCode.rateLimited:
      return UserMessage(
        (AppLocalizations l10n) => start
            ? l10n.messageAnotherStartTitle
            : l10n.messageTooManyCommandsTitle,
        action: (AppLocalizations l10n) => start
            ? l10n.messageAnotherStartAction
            : l10n.messageWaitAndRetryAction,
        code: code,
      );
    case ProtocolErrorCode.adapterFailure:
      return UserMessage(
        (AppLocalizations l10n) => start
            ? l10n.messageAgentStartFailedTitle
            : l10n.messageAgentRejectedTitle,
        action: (l10n) => l10n.messageCheckAgentAction,
        code: code,
      );
    case ProtocolErrorCode.protocolIncompatible:
      return UserMessage(
        (l10n) => l10n.messageProtocolTitle,
        action: (l10n) => l10n.messageUpdateAction,
        code: code,
      );
  }
}

/// `permissionDenied`: il dettaglio dice quale permesso manca.
UserMessage permissionDeniedMessage(String? detail, {bool start = false}) {
  final code = _technicalCode('permissionDenied', detail);
  switch (detail) {
    case 'classAboveGrant':
      return UserMessage(
        (l10n) => start
            ? l10n.messageCannotStartTitle
            : l10n.messageCannotDecideHighRiskTitle,
        action: (l10n) =>
            start ? l10n.messageAllowStartAction : l10n.messageRaiseClassAction,
        code: code,
      );
    case 'sessionNotGranted':
      return UserMessage(
        (l10n) => l10n.messageNoSessionPermissionTitle,
        action: (l10n) => l10n.grantPermissionsFromComputer,
        code: code,
      );
    case 'projectNotGranted':
      return UserMessage(
        (l10n) => l10n.messageNoProjectPermissionTitle,
        action: (l10n) => l10n.grantPermissionsFromComputer,
        code: code,
      );
    case 'kindNotGranted':
      return UserMessage(
        (l10n) => l10n.messageNoKindPermissionTitle,
        action: (l10n) => l10n.grantPermissionsFromComputer,
        code: code,
      );
    case 'actionNotGranted':
      return UserMessage(
        (l10n) => l10n.messageCannotStartTitle,
        action: (l10n) => l10n.grantPermissionsFromComputer,
        code: code,
      );
    case 'suspended':
      return UserMessage(
        (l10n) => l10n.messageDecisionsSuspendedTitle,
        action: (l10n) => l10n.messageDecideFromComputerAction,
        code: code,
      );
    default:
      return UserMessage(
        (l10n) => l10n.messageNoPermissionTitle,
        action: (l10n) => l10n.grantPermissionsFromComputer,
        code: code,
      );
  }
}

// --- Ricevute -----------------------------------------------------------------

/// Vero se la decisione è arrivata all'agente e manca soltanto la prova che
/// l'abbia già eseguita: si vedrà dal suo lavoro, e non è un allarme.
bool decisionReachedAgent(CommandReceiptBody receipt) =>
    receipt.state == CommandState.outcomeUnknown &&
    switch (receipt.outcome) {
      OperationOutcomeUnknown(:final reason) =>
        reason == UnknownOutcomeReason.runtimeUnobservable,
      _ => false,
    };

/// Ricevuta di un comando su una sessione. [said] distingue ciò che si dice
/// all'agente (una risposta, un'istruzione, di fermarsi) da una decisione, che
/// invece si applica. [busy] è l'agente che stava lavorando quando ha rifiutato
/// un'istruzione: non è irraggiungibile, è occupato. [instructed] è l'agente a
/// cui andava, se non era al lavoro: di solito la chat è aperta altrove.
UserMessage decisionReceiptMessage(
  CommandReceiptBody receipt, {
  bool said = false,
  String? busy,
  String? instructed,
  String? productId,
}) {
  switch (receipt.state) {
    case CommandState.submitted:
    case CommandState.accepted:
    case CommandState.dispatched:
      return progressMessage(receipt.state);
    case CommandState.succeeded:
      return UserMessage(
        (l10n) => said
            ? l10n.messageDecisionDeliveredTitle
            : l10n.messageDecisionAppliedTitle,
      );
    case CommandState.cancelled:
      return UserMessage(
        (l10n) => l10n.messageCommandCancelledTitle,
        action: (l10n) => l10n.messageNoEffectDecideAgainAction,
        code: 'cancelled',
      );
    case CommandState.outcomeUnknown when decisionReachedAgent(receipt):
      return UserMessage((l10n) => l10n.messageDecisionDeliveredTitle);
    case CommandState.outcomeUnknown:
      final outcome = receipt.outcome;
      final reason = outcome is OperationOutcomeUnknown
          ? outcome.reason.wireName
          : null;
      return UserMessage(
        (l10n) => l10n.messageOutcomeUnknownTitle,
        action: _unknownOutcomeAction(outcome, hasSession: false),
        code: _technicalCode('outcomeUnknown', reason),
      );
    case CommandState.expired:
      return UserMessage(
        (l10n) => l10n.messageCommandExpiredTitle,
        action: (l10n) => l10n.messageNoEffectDecideAgainAction,
        code: receipt.error == null
            ? 'expired'
            : _technicalCode('expired', receipt.error!.code.wireName),
      );
    case CommandState.failed:
      final outcome = receipt.outcome;
      final cause = outcome is OperationFailed
          ? rejectionMessage(outcome.error)
          : null;
      return UserMessage(
        (l10n) => l10n.messageAgentCouldNotApplyTitle,
        action: cause?.action ?? (l10n) => l10n.messageCheckAgentAction,
        code: cause == null ? 'failed' : _technicalCode('failed', cause.code),
      );
    case CommandState.rejected:
      final error = receipt.error;
      if (error == null) {
        return UserMessage(
          (l10n) => l10n.messageComputerRejectedTitle,
          action: (l10n) => l10n.messageRetryOrCheckPermissionsAction,
          code: 'rejected',
        );
      }
      if (needsSignIn(error)) {
        return rejectionMessage(error, productId: productId);
      }
      if (_stoppedBy(receipt, oneWaitsDetail)) {
        return UserMessage((l10n) => l10n.queuedHeld);
      }
      if (busy != null && error.code == ProtocolErrorCode.targetUnavailable) {
        return UserMessage(
          (l10n) => l10n.messageAgentBusyTitle(busy),
          action: (l10n) => l10n.messageAgentBusyAction,
        );
      }
      if (instructed != null &&
          error.code == ProtocolErrorCode.targetUnavailable) {
        return UserMessage(
          (l10n) => l10n.messageNotTakenTitle(instructed),
          action: (l10n) => l10n.messageNotTakenAction,
        );
      }
      return rejectionMessage(error);
  }
}

/// Com'è andato l'annullamento di un messaggio in attesa (AD-092); `null` se
/// l'esito è quello di ogni comando.
UserMessage? withdrawReceiptMessage(CommandReceiptBody receipt, String agent) {
  if (receipt.state == CommandState.succeeded) {
    return UserMessage((l10n) => l10n.queuedWithdrawn);
  }
  return alreadyTaken(receipt)
      ? UserMessage((l10n) => l10n.queuedTooLate(agent))
      : null;
}

/// Il computer non riconosce la modalità scelta lì, o è l'accesso completo di
/// [fullAccessOf], che non passa: il messaggio non è partito, e parte soltanto
/// se la persona ne sceglie una e lo rimanda.
UserMessage modeStoppedMessage({
  required bool choosesHere,
  String? fullAccessOf,
}) => UserMessage(
  (l10n) => fullAccessOf == null
      ? l10n.modeUnreadable
      : l10n.modeFullAccess(fullAccessOf),
  action: (l10n) => choosesHere
      ? l10n.modeUnreadableChoose
      : l10n.modeUnreadableElsewhere,
);

/// Vero se il messaggio non è partito per la modalità che la chat ha sul
/// computer, subito o dopo che il computer lo aveva accettato.
bool modeStopped(CommandReceiptBody receipt) =>
    _stoppedBy(receipt, 'modeUnreadable') || fullAccess(receipt);

/// Vero se quella modalità è l'accesso completo (AD-131).
bool fullAccess(CommandReceiptBody receipt) => _stoppedBy(receipt, 'fullAccess');

bool _stoppedBy(CommandReceiptBody receipt, String detail) {
  final error = switch (receipt.outcome) {
    OperationFailed(:final error) => error,
    _ => receipt.error,
  };
  return error?.code == ProtocolErrorCode.targetUnavailable &&
      error?.detail == detail;
}

/// Vero se la prima decisione è arrivata altrove, o l'agente aveva già preso
/// il messaggio: è una spiegazione e non un errore.
bool alreadyTaken(CommandReceiptBody receipt) =>
    receipt.error?.code == ProtocolErrorCode.alreadyResolved ||
    switch (receipt.outcome) {
      OperationFailed(:final error) =>
        error.code == ProtocolErrorCode.alreadyResolved,
      _ => false,
    };

/// Com'è andato un suggerimento (AD-083): inviato, ripreso, non consegnato,
/// oppure inviato senza prova che l'agente l'abbia ripreso.
UserMessage suggestionReceiptMessage(CommandReceiptBody receipt, String agent) {
  final error = switch (receipt.outcome) {
    OperationFailed(:final error) => error,
    _ => receipt.error,
  };
  return switch (receipt.state) {
    CommandState.submitted ||
    CommandState.accepted ||
    CommandState.dispatched =>
      suggestionSentMessage,
    CommandState.succeeded =>
      UserMessage((l10n) => l10n.suggestionResumedTitle(agent)),
    CommandState.outcomeUnknown => suggestionUnsureMessage(agent),
    CommandState.rejected || CommandState.failed
        when error != null && error.code != ProtocolErrorCode.targetUnavailable =>
      rejectionMessage(error),
    CommandState.rejected ||
    CommandState.failed ||
    CommandState.expired ||
    CommandState.cancelled =>
      suggestionNotDeliveredMessage(agent),
  };
}

final UserMessage suggestionSentMessage =
    UserMessage.inProgress((l10n) => l10n.suggestionSentTitle);

UserMessage suggestionUnsureMessage(String agent) => UserMessage(
      (l10n) => l10n.suggestionUnsureTitle(agent),
      action: (l10n) => l10n.suggestionUnsureAction,
    );

UserMessage suggestionNotDeliveredMessage(String agent) => UserMessage(
      (l10n) => l10n.suggestionNotDeliveredTitle,
      action: (l10n) => l10n.suggestionNotDeliveredAction(agent),
    );

/// Quanto l'agente può fare senza chiedere, da dire prima di suggerirgli
/// qualcosa; `null` se chiede come sempre o non lo dice.
String? autonomyWarning(
  AppLocalizations l10n,
  SuggestionStatus? suggestion,
  String agent,
) =>
    switch (suggestion?.autonomy) {
      Autonomy.edits => l10n.autonomyEdits(agent),
      Autonomy.automatic => l10n.autonomyAutomatic(agent),
      Autonomy.everything => l10n.autonomyEverything(agent),
      Autonomy.plans || Autonomy.asks || null => null,
    };

/// Una modalità dei permessi: come si chiama, e che cosa fa. Quella di Codex ha
/// il nome che le dà ChatGPT; la più stretta ne ha uno che non le somigli.
(String, String?) modeWords(
  AppLocalizations l10n,
  Autonomy? mode, {
  AgentId? agent,
}) =>
    switch (mode) {
      Autonomy.asks when agent == AgentId.codex => (
          l10n.modeCodexAsks,
          l10n.modeCodexAsksDetail,
        ),
      Autonomy.edits when agent == AgentId.codex => (
          l10n.modeCodexEdits,
          l10n.modeCodexEditsDetail,
        ),
      Autonomy.plans => (l10n.modePlans, l10n.modePlansDetail),
      Autonomy.asks => (l10n.modeAsks, l10n.modeAsksDetail),
      Autonomy.edits => (l10n.modeEdits, l10n.modeEditsDetail),
      Autonomy.automatic => (l10n.modeAutomatic, l10n.modeAutomaticDetail),
      Autonomy.everything => (l10n.modeFull, null),
      null => (l10n.modeOther, null),
    };

/// Che cosa resta in corso a turno finito, in parole (AD-096).
List<String> backgroundNotes(
  AppLocalizations l10n,
  SessionBackground left,
  String agent,
) => <String>[
  if (left.jobs > 0) l10n.backgroundJobs(left.jobs),
  // L'agente non distingue un comando lungo da un programma lasciato acceso.
  if (left.jobs > 0 && left.commands >= left.jobs) l10n.backgroundMayStay,
  if (left.lasting > 0) l10n.backgroundLasting(left.lasting),
  if (left.scheduled) l10n.backgroundScheduled(agent),
];

/// Il comando con cui si rientra in un agente: soltanto quelli verificati.
const Map<AgentId, String> _signInCommands = <AgentId, String>{
  AgentId.claude: 'claude auth login',
};

/// Che cosa fare se l'agente, sul computer, ha perso l'accesso all'account.
String signInText(AppLocalizations l10n, AgentId? agent, String name) =>
    switch (_signInCommands[agent]) {
      final command? => l10n.signInWithCommand(command),
      null => l10n.signInAgain(name),
    };

/// Vero se il computer ha rifiutato perché l'agente non ha un accesso valido.
bool needsSignIn(ProtocolError? error) =>
    error?.code == ProtocolErrorCode.targetUnavailable &&
    error?.detail == 'authRequired';

final RegExp _signedOut = RegExp(
  r'not logged in|not signed in|/login\b|(log|sign) ?in again'
  r'|please (log|sign) ?in|unauthori[sz]ed|\b401\b|authentication|failed to authenticate'
  r'|invalid\sapi\skey|(token|credentials?|session|login)[^.]{0,20}expired'
  r'|expired (token|credentials?|session|login)',
  caseSensitive: false,
);

/// Vero se [failure], con le parole dello strumento, parla dell'accesso: si
/// rimedia soltanto sul computer.
bool looksSignedOut(String? failure) =>
    failure != null && _signedOut.hasMatch(failure);

/// Che cosa attende un messaggio, e che cosa può fare la persona. Un computer
/// di prima non lo dice: lo si capisce da dov'è aperta la chat (AD-123).
String queuedText(
  AppLocalizations l10n,
  String agent,
  QueuedFor? waitsFor,
  Passage? passage,
) => switch (waitsFor ??
    (passage == Passage.open || passage == Passage.followed
        ? QueuedFor.release
        : QueuedFor.nextTurn)) {
  QueuedFor.release => l10n.passageWaiting,
  QueuedFor.nextTurn => l10n.queuedWaiting(agent),
};

/// Che cosa succede a una chat aperta sul computer, se da qui le si scrive.
String passageText(AppLocalizations l10n, Passage? passage, String agent) =>
    switch (passage) {
      Passage.ready => l10n.passageReady,
      Passage.busy => l10n.passageBusy(agent),
      Passage.followed => l10n.passageFollowed(agent),
      Passage.open || null => l10n.passageOpen,
    };

/// Il tasto che manda il messaggio: se parte adesso, o se attende.
String passageVerb(AppLocalizations l10n, Passage? passage) =>
    passage == Passage.ready ? l10n.passageGo : l10n.passageWait;

/// La chat non è passata, e resta aperta dov'era (AD-099).
final UserMessage notPassedMessage = UserMessage(
  (l10n) => l10n.passageFailedTitle,
  action: (l10n) => l10n.passageFailedAction,
);

/// Stato che sta ancora evolvendo, per una decisione o per un avvio.
UserMessage progressMessage(CommandState state, {bool start = false}) {
  return switch (state) {
    CommandState.submitted => UserMessage.inProgress(
      (AppLocalizations l10n) =>
          start ? l10n.messageStartSentTitle : l10n.messageCommandSentTitle,
    ),
    CommandState.accepted => UserMessage.inProgress(
      (AppLocalizations l10n) => start
          ? l10n.messageStartRegisteredTitle
          : l10n.messageCommandRegisteredTitle,
    ),
    CommandState.dispatched => UserMessage.inProgress(
      (AppLocalizations l10n) => start
          ? l10n.messageAgentCreatingSessionTitle
          : l10n.messageCommandDeliveredTitle,
    ),
    CommandState.succeeded => UserMessage(
      (AppLocalizations l10n) => start
          ? l10n.messageSessionStartedTitle
          : l10n.messageDecisionAppliedTitle,
    ),
    CommandState.cancelled => UserMessage(
      (AppLocalizations l10n) => start
          ? l10n.messageStartCancelledTitle
          : l10n.messageCommandCancelledTitle,
    ),
    CommandState.outcomeUnknown => UserMessage(
      (l10n) => l10n.messageOutcomeUnknownTitle,
    ),
    CommandState.expired => UserMessage(
      (AppLocalizations l10n) => start
          ? l10n.messageStartExpiredTitle
          : l10n.messageCommandExpiredTitle,
    ),
    CommandState.failed => UserMessage((l10n) => l10n.messageAgentFailedTitle),
    CommandState.rejected => UserMessage(
      (AppLocalizations l10n) => start
          ? l10n.messageStartRejectedByComputerTitle
          : l10n.messageCommandRejectedByComputerTitle,
    ),
  };
}

LocalizedText _unknownOutcomeAction(
  OperationOutcome? outcome, {
  required bool hasSession,
}) {
  // Con una sessione dichiarata c'è già qualcosa da controllare: non si
  // dice di non assumere nulla, si dice dove guardare.
  final (cause, reason) = switch (outcome) {
    OperationOutcomeUnknown(:final reason) => switch (reason) {
      UnknownOutcomeReason.noAcknowledgement => (
        (AppLocalizations l10n) => l10n.outcomeAgentNoAckCap,
        (AppLocalizations l10n) => l10n.outcomeAgentNoAck,
      ),
      UnknownOutcomeReason.connectionLost => (
        (AppLocalizations l10n) => l10n.outcomeConnectionLostCap,
        (AppLocalizations l10n) => l10n.outcomeConnectionLost,
      ),
      UnknownOutcomeReason.runtimeUnobservable => (
        (AppLocalizations l10n) => l10n.outcomeNoSignCap,
        (AppLocalizations l10n) => l10n.outcomeNoSign,
      ),
    },
    _ => (
      (AppLocalizations l10n) => l10n.outcomeUnverifiableCap,
      (AppLocalizations l10n) => l10n.outcomeUnverifiable,
    ),
  };
  return hasSession
      ? (l10n) => l10n.outcomeWithSessionAction(cause(l10n))
      : (l10n) => l10n.outcomeNoSessionAction(reason(l10n));
}

/// Ricevuta di un avvio di sessione: lo stato è quello dell'hub, mai cambiato
/// dal client; [hasSession] dice se la ricevuta nomina una sessione nata.
UserMessage startReceiptMessage(
  CommandReceiptBody receipt, {
  required bool hasSession,
  String? productId,
}) {
  switch (receipt.state) {
    case CommandState.submitted:
    case CommandState.accepted:
    case CommandState.dispatched:
      return progressMessage(receipt.state, start: true);
    case CommandState.succeeded:
      return UserMessage(
        (l10n) => l10n.messageSessionStartedTitle,
        action: hasSession
            ? null
            : (l10n) => l10n.messageSessionWillAppearAction,
      );
    case CommandState.failed:
      final outcome = receipt.outcome;
      final cause = outcome is OperationFailed
          ? rejectionMessage(outcome.error, start: true)
          : null;
      return UserMessage(
        (l10n) => hasSession
            ? l10n.messageStartFailedWithSessionTitle
            : l10n.messageStartFailedNoSessionTitle,
        action: hasSession
            ? (l10n) => l10n.messageCheckSessionAction
            : (cause?.action ??
                  (AppLocalizations l10n) => l10n.messageCheckAgentAction),
        code: cause == null ? 'failed' : _technicalCode('failed', cause.code),
      );
    case CommandState.outcomeUnknown:
      final outcome = receipt.outcome;
      final reason = outcome is OperationOutcomeUnknown
          ? outcome.reason.wireName
          : null;
      return UserMessage(
        (l10n) => l10n.messageStartOutcomeUnknownTitle,
        action: _unknownOutcomeAction(outcome, hasSession: hasSession),
        code: _technicalCode('outcomeUnknown', reason),
      );
    case CommandState.cancelled:
      return UserMessage(
        (l10n) => l10n.messageStartCancelledTitle,
        action: (l10n) => l10n.messageComputerRestartedAction,
        code: 'cancelled',
      );
    case CommandState.expired:
      return UserMessage(
        (l10n) => l10n.messageStartExpiredTitle,
        action: (l10n) => l10n.messageNotTakenInChargeAction,
        code: 'expired',
      );
    case CommandState.rejected:
      final error = receipt.error;
      if (error == null) {
        return UserMessage(
          (l10n) => l10n.messageComputerRejectedStartTitle,
          action: (l10n) => l10n.messageRetryOrCheckPermissionsAction,
          code: 'rejected',
        );
      }
      return rejectionMessage(error, start: true, productId: productId);
  }
}

// --- Rifiuti dell'app, prima dell'invio ----------------------------------------

final UserMessage notConnectedMessage = UserMessage(
  (l10n) => l10n.messageNoConnectionTitle,
  action: (l10n) => l10n.messageCommandNotSentAction,
);

final UserMessage sendFailedMessage = UserMessage(
  (l10n) => l10n.messageSendFailedTitle,
  action: (l10n) => l10n.messageSendFailedAction,
);

final UserMessage startNotConnectedMessage = UserMessage(
  (l10n) => l10n.messageNoConnectionTitle,
  action: (l10n) => l10n.messageStartNotSentAction,
);

// --- «Progetto nuovo» (AD-093) --------------------------------------------------

final UserMessage creatingProjectMessage = UserMessage(
  (l10n) => l10n.newProjectCreating,
);

final UserMessage newProjectUnknownMessage = UserMessage(
  (l10n) => l10n.newProjectUnknown,
  action: (l10n) => l10n.newProjectUnknownAction,
);

UserMessage newProjectRefusedMessage(NewProjectRefusal refusal) =>
    switch (refusal) {
      NewProjectRefusal.denied => UserMessage(
        (l10n) => l10n.newProjectDenied,
        action: (l10n) => l10n.cannotStartNoAction,
      ),
      NewProjectRefusal.notApproved => UserMessage(
        (l10n) => l10n.newProjectNotApproved,
        action: (l10n) => l10n.newProjectOnComputerAction,
      ),
      NewProjectRefusal.folderMissing => UserMessage(
        (l10n) => l10n.newProjectFolderMissing,
        action: (l10n) => l10n.newProjectOnComputerAction,
      ),
      NewProjectRefusal.invalidName => UserMessage(
        (l10n) => l10n.newProjectInvalidName,
        action: (l10n) => l10n.newProjectInvalidNameAction,
      ),
      NewProjectRefusal.nameTaken => UserMessage(
        (l10n) => l10n.newProjectNameTaken,
        action: (l10n) => l10n.newProjectNameTakenAction,
      ),
      NewProjectRefusal.tooMany => UserMessage(
        (l10n) => l10n.newProjectTooMany,
        action: (l10n) => l10n.newProjectTooManyAction,
      ),
      NewProjectRefusal.failed => UserMessage(
        (l10n) => l10n.newProjectFailed,
        action: (l10n) => l10n.newProjectFailedAction,
      ),
    };

final UserMessage expiredInQueueMessage = UserMessage(
  (l10n) => l10n.messageExpiredInQueueTitle,
  action: (l10n) => l10n.messageNeverSentAction,
);

final UserMessage expiredInOutboxMessage = UserMessage(
  (l10n) => l10n.outboxExpiredTitle,
  action: (l10n) => l10n.outboxExpiredAction,
);

final UserMessage outboxFullMessage = UserMessage(
  (l10n) => l10n.outboxFullTitle,
  action: (l10n) => l10n.outboxFullAction,
);

final UserMessage malformedCommandMessage = UserMessage(
  (l10n) => l10n.messageDiscardedTitle,
  action: (l10n) => l10n.messageDiscardedAction,
);

final UserMessage decisionUnlockUnavailableMessage = UserMessage(
  (l10n) => l10n.messageUnlockUnavailableTitle,
  action: (l10n) => l10n.messageUnlockDecideAction,
);

final UserMessage startUnlockUnavailableMessage = UserMessage(
  (l10n) => l10n.messageUnlockUnavailableTitle,
  action: (l10n) => l10n.messageUnlockStartAction,
);

final UserMessage onlyRefuseMessage = UserMessage((l10n) => l10n.onlyRefuse);

final UserMessage noDecidableApprovalMessage = UserMessage(
  (l10n) => l10n.messageRequestClosedTitle,
  action: (l10n) => l10n.messageNothingToDecideAction,
);

final UserMessage noActiveInputMessage = UserMessage(
  (l10n) => l10n.messageAgentNotWaitingTitle,
  action: (l10n) => l10n.messageNothingToSendAction,
);

/// Risposta impedita da un permesso: il motivo e cosa fare.
UserMessage replyUnavailableMessage(UnavailableReason reason) => UserMessage(
  reason.text,
  action: (l10n) => l10n.messageReplyFromComputerAction,
);

final UserMessage startAlreadyInProgressMessage = UserMessage(
  (l10n) => l10n.messageStartInProgressTitle,
  action: (l10n) => l10n.messageWaitOutcomeAction,
);

final UserMessage startExpiredInQueueMessage = UserMessage(
  (l10n) => l10n.messageStartExpiredNoReceiptTitle,
  action: (l10n) => l10n.messageStoppedFollowingAction,
);

final UserMessage startExpiredUnregisteredMessage = UserMessage(
  (l10n) => l10n.messageStartNotRegisteredTitle,
  action: (l10n) => l10n.messageNoSessionRetryAction,
);

/// Avvio seguito dal client oltre la scadenza senza un esito finale: lo stato
/// dell'hub resta com'era e il client lo dice.
UserMessage startOutcomeLateMessage(
  CommandState lastKnown, {
  required int ttlSeconds,
}) => UserMessage(
  (l10n) => l10n.messageStartLateTitle,
  action: (l10n) => l10n.messageStartLateAction(ttlSeconds),
  code: lastKnown.wireName,
);

/// Avvio rifiutato prima dell'invio perché questo telefono non ha l'azione:
/// il motivo, che dice dove si cambia.
UserMessage startUnavailableMessage(LocalizedText reason) =>
    UserMessage((l10n) => l10n.messageCannotStartTitle, action: reason);

// --- Azioni non disponibili ---------------------------------------------------

/// Motivo chiuso per cui da questo telefono non si può decidere o rispondere.
UnavailableReason? actionUnavailableReason({
  required bool coversSession,
  required bool kindAllowed,
  required bool riskAllowed,
  required UnavailableReason? explicitCapabilityReason,
  required bool capabilityDeclared,
  required bool reply,
}) {
  if (!coversSession) {
    return UnavailableReason(
      (l10n) => l10n.reasonSessionNotGranted,
      missingPermission: true,
    );
  }
  if (!kindAllowed) {
    return UnavailableReason(
      (l10n) => reply ? l10n.reasonCannotReply : l10n.reasonCannotAuthorize,
      missingPermission: true,
    );
  }
  if (!riskAllowed) {
    return UnavailableReason(
      (l10n) => l10n.reasonRiskTooHigh,
      missingPermission: true,
    );
  }
  if (explicitCapabilityReason != null) return explicitCapabilityReason;
  if (!capabilityDeclared) {
    return UnavailableReason(
      (l10n) => reply ? l10n.reasonAgentNoReplies : l10n.reasonAgentNoDecisions,
    );
  }
  return null;
}

/// Azione momentaneamente sospesa perché lo stream non è aperto.
UnavailableReason decisionsPausedReason({
  required String computer,
  required bool retrying,
}) => UnavailableReason(
  (l10n) => retrying
      ? l10n.reasonNotConnectedRetrying(computer)
      : l10n.reasonNotConnected(computer),
  pausedByConnection: true,
);

/// Motivo chiuso dell'assenza di una capability (M1), in parole.
String unavailableCapabilityReasonLabel(
  AppLocalizations l10n,
  UnavailableCapabilityReason reason,
) {
  return switch (reason) {
    UnavailableCapabilityReason.sessionNotPrepared =>
      l10n.capabilitySessionNotPrepared,
    UnavailableCapabilityReason.runtimeVersionUnsupported =>
      l10n.capabilityRuntimeUnsupported,
    UnavailableCapabilityReason.previewNotEnabled => l10n.capabilityPreviewOff,
    UnavailableCapabilityReason.notImplemented => l10n.capabilityNotImplemented,
  };
}

/// Perché l'elenco è stato ricaricato dopo un `resyncRequired`.
String resyncNotice(AppLocalizations l10n, ResyncReason reason) {
  return switch (reason) {
    ResyncReason.invalidCursor => l10n.resyncComputerRestarted,
    ResyncReason.grantsChanged => l10n.resyncPermissionsUpdated,
    ResyncReason.epochChanged => l10n.resyncHistoryReset,
    ResyncReason.retentionExpired => l10n.resyncIdleTooLong,
  };
}

// --- Etichette -----------------------------------------------------------------

String riskLabel(AppLocalizations l10n, RiskClass risk) => switch (risk) {
  RiskClass.low => l10n.riskLow,
  RiskClass.medium => l10n.riskMedium,
  RiskClass.high => l10n.riskHigh,
};

/// Il rischio in parole, con l'iniziale minuscola dentro una frase.
String riskWord(AppLocalizations l10n, RiskClass risk) => switch (risk) {
  RiskClass.low => l10n.riskLowLower,
  RiskClass.medium => l10n.riskMediumLower,
  RiskClass.high => l10n.riskHighLower,
};

/// Tempo passato da [atMs] a [nowMs], in parole: «ora», «2 min fa», «3 h fa».
String relativeTime(AppLocalizations l10n, int nowMs, int atMs) {
  var elapsed = nowMs - atMs;
  if (elapsed < 0) elapsed = 0;
  const minute = Duration(minutes: 1);
  const hour = Duration(hours: 1);
  const day = Duration(days: 1);
  if (elapsed < 45 * Duration(seconds: 1).inMilliseconds) return l10n.timeNow;
  // Si cambia unità solo a unità piena, e mai con uno zero davanti.
  if (elapsed < hour.inMilliseconds) {
    final minutes = (elapsed / minute.inMilliseconds).floor().clamp(1, 59);
    return l10n.timeMinutesAgo(minutes);
  }
  if (elapsed < day.inMilliseconds) {
    final hours = (elapsed / hour.inMilliseconds).floor().clamp(1, 23);
    return l10n.timeHoursAgo(hours);
  }
  if (elapsed < 7 * day.inMilliseconds) {
    final days = (elapsed / day.inMilliseconds).floor().clamp(1, 6);
    return l10n.timeDaysAgo(days);
  }
  return l10n.timeOverAWeekAgo;
}

final RegExp _longProjectId = RegExp(r'^(prj|proj)\.([0-9a-fA-F]{16})$');

/// Identificativo di progetto accorciato in modo leggibile: `prj.` più sedici
/// cifre diventa `prj.` più le prime otto; ogni altra forma resta com'è.
String shortProjectId(String projectId) {
  final match = _longProjectId.firstMatch(projectId);
  if (match == null) return projectId;
  return '${match.group(1)}.${match.group(2)!.substring(0, 8)}';
}
