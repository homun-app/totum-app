import '../data/agent_catalog.dart';
import '../l10n/l10n.dart';
import '../models/models.dart';
import '../protocol/protocol_models.dart';
import '../transport/controller_grants.dart';
import 'user_messages.dart';

/// Agenti dell'elenco locale che hanno un'identità visiva nota (AD-059):
/// corrispondenza esplicita fra il `productId` del contratto e il marchio.
/// Un prodotto che non compare qui usa un segno generico e come nome il suo
/// `productId` reso leggibile: il client non gli attribuisce un marchio che
/// non gli appartiene.
const Map<String, AgentId> productIdAgents = <String, AgentId>{
  'claude-code': AgentId.claude,
  'gemini-cli': AgentId.gemini,
  'codex': AgentId.codex,
  'opencode': AgentId.opencode,
  'cursor': AgentId.cursor,
  'copilot': AgentId.copilot,
  'grok': AgentId.grok,
  'zcode': AgentId.zcode,
  'goose': AgentId.goose,
  'factory-droid': AgentId.droid,
  'qoder-cli': AgentId.qoder,
  'hermes-agent': AgentId.hermes,
};

AgentId? agentForProductId(String productId) => productIdAgents[productId];

/// Segno da mostrare per un prodotto: il suo, se è noto, altrimenti quello
/// generico.
AgentId logoForProductId(String productId) =>
    agentForProductId(productId) ?? AgentId.other;

/// Nome da mostrare: quello del catalogo per un prodotto noto, altrimenti il
/// `productId` reso leggibile.
String agentDisplayName(String productId) {
  final agent = agentForProductId(productId);
  return agent == null ? readableProductId(productId) : agentsMap[agent]!.name;
}

/// Nome breve del computer per il tasto «Avvia su …»: la prima parola del
/// nome dell'hub associato («Mac di casa» diventa «Mac»).
String shortComputerName(AppLocalizations l10n, String? hubName) {
  final trimmed = (hubName ?? '').trim();
  if (trimmed.isEmpty) return l10n.computerShortGeneric;
  return trimmed.split(RegExp(r'\s+')).first;
}

/// Agenti che si possono avviare: l'unione, distinti e in ordine, degli
/// `agents` delle voci dell'elenco e di quelli che lavorerebbero in un
/// progetto nuovo.
List<String> startableAgents(ProjectCatalog catalog) {
  final agents = <String>{...?catalog.newProjects?.agents};
  for (final project in catalog.projects) {
    agents.addAll(project.agents);
  }
  return agents.toList()..sort();
}

/// Progetti dell'elenco da cui può partire [productId].
List<ProjectSummary> projectsOffering(
  ProjectCatalog catalog,
  String productId,
) {
  return <ProjectSummary>[
    for (final project in catalog.projects)
      if (project.agents.contains(productId)) project,
  ];
}

/// Gli agenti che si possono avviare, prima quelli usati da poco.
List<String> agentsByUse(ProjectCatalog catalog, List<Session> sessions) =>
    _byUse(startableAgents(catalog), sessions, (view) => view.productId);

/// I progetti da cui può partire [productId], prima quelli usati da poco.
List<ProjectSummary> projectsByUse(
  ProjectCatalog catalog,
  String productId,
  List<Session> sessions,
) {
  final offered = <String, ProjectSummary>{
    for (final project in projectsOffering(catalog, productId))
      project.projectId: project,
  };
  return <ProjectSummary>[
    for (final id in _byUse(
      offered.keys.toList(),
      sessions,
      (view) => view.projectId,
    ))
      offered[id]!,
  ];
}

List<String> _byUse(
  List<String> ids,
  List<Session> sessions,
  String? Function(SessionView view) of,
) {
  final used = <String, int>{};
  for (final session in sessions) {
    final view = session.view;
    final id = view == null ? null : of(view);
    if (id == null) continue;
    final at = session.movedAtMs ?? session.updatedAtMs ?? 0;
    if (at > (used[id] ?? -1)) used[id] = at;
  }
  final place = <String, int>{for (final (i, id) in ids.indexed) id: i};
  return ids.toList()..sort((a, b) {
    final recent = (used[b] ?? -1).compareTo(used[a] ?? -1);
    return recent != 0 ? recent : place[a]!.compareTo(place[b]!);
  });
}

/// Motivo per cui un avvio non può partire, chiuso e leggibile, oppure `null`
/// quando i grant lo consentono (AD-059). Il testo si risolve nella lingua
/// corrente.
///
/// Nessun comando da terminale (22 dicembre 2026): `totum` non è nel PATH di
/// chi installa l'app dal DMG, e i permessi si cambiano dall'app di Totum sul
/// computer. La ragione dice soltanto dove.
LocalizedText? explainStartUnavailable(ControllerGrantConfig grants) {
  if (grants.canStartSession) return null;
  if (!grants.permits(ControllerAction.startSession)) {
    return (AppLocalizations l10n) => l10n.cannotStartNoAction;
  }
  // Un avvio è sempre di classe `high` (AD-059): con una classe massima più
  // bassa l'azione c'è ma non basta.
  return (AppLocalizations l10n) => l10n.cannotStartClassTooLow;
}

/// Presentazione di una ricevuta di avvio: il messaggio e i flag di errore o
/// di esito incerto, per ogni riga della tabella di AD-059.
/// Lo stato è quello dell'hub: il client non lo cambia né lo integra.
typedef StartReceiptPresentation = ({
  UserMessage message,
  bool isError,
  bool isUncertain,
});

StartReceiptPresentation describeStartReceipt(
  CommandReceiptBody receipt, {
  String? productId,
}) {
  return (
    message: startReceiptMessage(
      receipt,
      hasSession: receipt.sessionId != null,
      productId: productId,
    ),
    isError: switch (receipt.state) {
      CommandState.rejected ||
      CommandState.expired ||
      CommandState.failed ||
      CommandState.outcomeUnknown =>
        true,
      CommandState.submitted ||
      CommandState.accepted ||
      CommandState.dispatched ||
      CommandState.succeeded ||
      CommandState.cancelled =>
        false,
    },
    isUncertain: receipt.state == CommandState.outcomeUnknown,
  );
}
