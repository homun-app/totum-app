import '../data/agent_catalog.dart';
import '../l10n/l10n.dart';
import '../models/models.dart';
import '../protocol/protocol_models.dart';
import '../transport/fixture_transport.dart';
import 'user_messages.dart';

/// Mappa gli otto stati del contratto (`ProtocolSessionState`, incluso `unknown`)
/// sui sette stati visivi del design Totum senza mai fingere capacità assenti.
///
/// - `approval`, `error`, `input`, `working`, `completed`, `paused`, `offline`
///   mantengono la corrispondenza diretta 1:1.
/// - `unknown` (M1, AD-027) non inventa mai `working`, `approval`, `input`,
///   `error`, `paused` o `completed`: usa il token visivo neutro `Status.offline`
///   mantenendo però `isStateUnknown == true` sulla sessione così che l'etichetta
///   testuale e il dettaglio dichiarino esplicitamente «Stato non verificabile»
///   senza abilitare alcuna azione non concessa.
Status mapProtocolStateToVisualStatus(ProtocolSessionState state) {
  return switch (state) {
    ProtocolSessionState.working => Status.working,
    ProtocolSessionState.approval => Status.approval,
    ProtocolSessionState.input => Status.input,
    ProtocolSessionState.completed => Status.completed,
    ProtocolSessionState.error => Status.error,
    ProtocolSessionState.paused => Status.paused,
    ProtocolSessionState.offline => Status.offline,
    ProtocolSessionState.unknown => Status.offline,
  };
}

/// Mappa il `productId` del contratto sull'identità visiva dell'agente.
AgentId mapProductIdToAgentId(String productId) {
  final normalized = productId.toLowerCase();
  if (normalized.contains('claude')) return AgentId.claude;
  if (normalized.contains('codex')) return AgentId.codex;
  if (normalized.contains('gemini')) return AgentId.gemini;
  if (normalized.contains('opencode')) return AgentId.opencode;
  if (normalized.contains('cursor')) return AgentId.cursor;
  if (normalized.contains('copilot')) return AgentId.copilot;
  if (normalized.contains('grok')) return AgentId.grok;
  return switch (normalized) {
    'zcode' => AgentId.zcode,
    'goose' => AgentId.goose,
    'factory-droid' => AgentId.droid,
    'qoder-cli' => AgentId.qoder,
    'hermes-agent' => AgentId.hermes,
    // L'agente di prova di Totum.
    'reference' || '' => AgentId.homun,
    _ => AgentId.other,
  };
}

/// Verifica se l'azione di decisione approvazione (`approve` / `reject`) può
/// essere mostrata per la sessione e i grant correnti del controller.
bool canDecideApproval({
  required SessionView view,
  required RequestUpdateMessage? activeRequest,
  required ControllerGrantConfig grants,
}) {
  if (activeRequest == null) return false;
  if (activeRequest.request.kind != RequestKind.approval) return false;
  if (!activeRequest.state.isDecidable) return false;
  if (!view.hasCapability('decideApproval')) return false;
  if (!grants.coversSession(view.sessionId, view.projectId)) return false;
  if (!grants.allowsKind(RequestKind.approval)) return false;
  if (!grants.allowsRisk(activeRequest.request.risk)) return false;
  return true;
}

/// Un'azione che la persona comincia (AD-079) chiede la sessione fra quelle
/// concesse, il tipo `input` e la classe più alta.
bool _canStart(SessionView view, String capability, ControllerGrantConfig grants) =>
    view.ended == null &&
    view.hasCapability(capability) &&
    grants.coversSession(view.sessionId, view.projectId) &&
    grants.allowsKind(RequestKind.input) &&
    grants.allowsRisk(RiskClass.high);

/// Vero se la sessione lavora e la si può interrompere.
bool canStopSession({
  required SessionView view,
  required ControllerGrantConfig grants,
}) =>
    view.state == ProtocolSessionState.working &&
    _canStart(view, 'stop', grants);

/// Vero se da qui si può cambiare quanto la sessione fa senza chiedere
/// (AD-112).
bool canSetAutonomyOf({
  required SessionView view,
  required ControllerGrantConfig grants,
}) => _canStart(view, 'setAutonomy', grants);

/// Vero se il messaggio che attende si può annullare da qui (AD-092).
bool canWithdrawFrom({
  required SessionView view,
  required ControllerGrantConfig grants,
}) => _canStart(view, 'withdrawInstruction', grants);

/// Vero se da qui si può lasciare senza risposta ciò che chiede, o ripensarci
/// (AD-148). Lo decide l'hub: l'agente non c'entra.
bool canLeaveOf({
  required SessionView view,
  required ControllerGrantConfig grants,
}) =>
    grants.coversSession(view.sessionId, view.projectId) &&
    grants.allowsKind(RequestKind.input) &&
    grants.allowsRisk(RiskClass.high);

/// Che cosa diventa adesso un testo per la sessione; `null` se non se ne può
/// mandare. [asked] dice che c'è un permesso o una domanda ancora aperti: ciò
/// che si scrive non li deve scavalcare.
TextUse? textUseOf({
  required SessionView view,
  required RequestUpdateMessage? activeInput,
  required String? questionRequestId,
  required bool asked,
  SuggestionStatus? suggestion,
  bool queued = false,
  Passage? passage,
  required ControllerGrantConfig grants,
}) {
  if (activeInput != null) {
    final question = activeInput.request.requestId == questionRequestId;
    final covered = activeInput.state.isDecidable &&
        view.hasCapability(question ? 'answerQuestion' : 'reply') &&
        grants.coversSession(view.sessionId, view.projectId) &&
        grants.allowsKind(RequestKind.input) &&
        grants.allowsRisk(activeInput.request.risk);
    if (!covered) return null;
    return question ? TextUse.answer : TextUse.reply;
  }
  final ready = switch (view.state) {
    ProtocolSessionState.working ||
    ProtocolSessionState.completed ||
    ProtocolSessionState.paused ||
    ProtocolSessionState.error =>
      true,
    _ => false,
  };
  // Aperta altrove, un messaggio la porta qui: è suo, non un suggerimento.
  if (passage == Passage.followed) return null;
  if (passage != null && _canStart(view, 'takeOver', grants)) {
    return ready && !asked && !queued ? TextUse.takeOver : null;
  }
  // Un suggerimento parte soltanto se in questo momento qualcuno lo attende;
  // un'istruzione mentre lavora, soltanto a chi la mette in coda (AD-088).
  final awaited =
      suggestion?.ready ??
      (view.state != ProtocolSessionState.working ||
          view.hasCapability('queueInstructions'));
  // Un messaggio per volta: di due non si saprebbe quale si annulla.
  return ready && !asked && !queued && awaited && _canStart(view, 'instruct', grants)
      ? TextUse.instruct
      : null;
}

/// Vero se un messaggio alla sessione può attendere che il computer torni
/// (AD-107): soltanto dove, a lavoro finito, sarebbe un messaggio. Non dove
/// risponderebbe a qualcosa, né dove porterebbe qui una chat aperta altrove.
bool canQueueText({
  required SessionView view,
  required bool asked,
  Passage? passage,
  required ControllerGrantConfig grants,
}) =>
    !asked &&
    passage == null &&
    switch (view.state) {
      ProtocolSessionState.working ||
      ProtocolSessionState.completed ||
      ProtocolSessionState.paused ||
      ProtocolSessionState.error =>
        true,
      _ => false,
    } &&
    _canStart(view, 'instruct', grants);

/// Costruisce un motivo leggibile quando una capability o un grant impediscono
/// l'azione. Per una risposta a un input le parole sono quelle della risposta.
UnavailableReason? explainActionUnavailable({
  required SessionView view,
  required String capability,
  required RequestKind kind,
  required RiskClass? risk,
  required ControllerGrantConfig grants,
}) {
  return actionUnavailableReason(
    coversSession: grants.coversSession(view.sessionId, view.projectId),
    kindAllowed: grants.allowsKind(kind),
    riskAllowed: risk == null || grants.allowsRisk(risk),
    explicitCapabilityReason: view.hasCapability(capability)
        ? null
        : switch (view.unavailableReasonFor(capability)) {
            final reason? => UnavailableReason(
                (l10n) => unavailableCapabilityReasonLabel(l10n, reason),
              ),
            _ => null,
          },
    capabilityDeclared: view.hasCapability(capability),
    reply: kind == RequestKind.input,
  );
}

/// Nome da mostrare per il prodotto di una sessione: quello del catalogo se
/// il prodotto è riconoscibile, altrimenti il suo identificativo reso leggibile
/// (mai un marchio che non gli appartiene).
String sessionProductDisplayName(String productId) {
  final mapped = mapProductIdToAgentId(productId);
  final known = mapped != AgentId.homun && mapped != AgentId.other;
  if (known || productId.isEmpty) return agentsMap[mapped]!.name;
  return readableProductId(productId);
}

/// Come si chiama, sul telefono e sul computer, l'app di un agente.
String agentAppName(String productId) =>
    mapProductIdToAgentId(productId) == AgentId.claude
    ? 'Claude'
    : sessionProductDisplayName(productId);

/// Nome dell'agente da mostrare per una sessione: quello fissato alla
/// proiezione (il nome del prodotto), altrimenti quello del catalogo.
String sessionAgentName(Session session) => session.sessionName;

/// Tempo relativo dell'ultimo aggiornamento di una sessione, ricalcolato
/// sull'orologio corrente; senza data di ricezione vale come adesso.
String sessionUpdatedLabel(
  AppLocalizations l10n,
  Session session, {
  required int nowMs,
}) {
  final at = session.updatedAtMs;
  return at == null ? l10n.timeNow : relativeTime(l10n, nowMs, at);
}

/// Rischio di una richiesta in parole («Rischio alto»), per le righe e le
/// schede.
String requestRiskLabel(AppLocalizations l10n, AgentRequest request) =>
    riskLabel(l10n, request.risk);

/// Un identificativo che finisce con un'impronta: non dice nulla a chi legge.
final RegExp _opaqueProjectId = RegExp(r'\.[0-9a-fA-F]{16}$');

/// Progetto da mostrare per una sessione: il nome che dà il computer, poi
/// quello dell'elenco. Senza un nome, un identificativo opaco non si mostra.
String projectLabel(SessionView view, ProjectCatalog catalog) {
  final label = view.projectLabel ??
      catalog.projects
          .where((project) => project.projectId == view.projectId)
          .firstOrNull
          ?.label;
  if (label != null) return label;
  return _opaqueProjectId.hasMatch(view.projectId) ? '' : view.projectId;
}
