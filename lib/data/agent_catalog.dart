import '../models/models.dart';

/// Catalogo delle identità visive degli agenti (nome e produttore),
/// sistema indipendente dallo stato della sessione.
const Map<AgentId, Agent> agentsMap = {
  AgentId.claude: Agent(
    id: AgentId.claude,
    name: 'Claude Code',
    maker: 'Anthropic',
  ),
  AgentId.codex: Agent(
    id: AgentId.codex,
    name: 'Codex',
    maker: 'OpenAI',
  ),
  AgentId.gemini: Agent(
    id: AgentId.gemini,
    name: 'Gemini CLI',
    maker: 'Google',
  ),
  AgentId.opencode: Agent(
    id: AgentId.opencode,
    name: 'OpenCode',
    maker: 'SST',
  ),
  AgentId.cursor: Agent(
    id: AgentId.cursor,
    name: 'Cursor',
    maker: 'Anysphere',
  ),
  AgentId.copilot: Agent(
    id: AgentId.copilot,
    name: 'GitHub Copilot',
    maker: 'GitHub',
  ),
  AgentId.grok: Agent(
    id: AgentId.grok,
    name: 'Grok',
    maker: 'xAI',
  ),
  AgentId.zcode: Agent(
    id: AgentId.zcode,
    name: 'ZCode',
    maker: 'Z.ai',
  ),
  AgentId.goose: Agent(
    id: AgentId.goose,
    name: 'Goose',
    maker: 'Block',
  ),
  AgentId.droid: Agent(
    id: AgentId.droid,
    name: 'Factory Droid',
    maker: 'Factory',
  ),
  AgentId.qoder: Agent(
    id: AgentId.qoder,
    name: 'Qoder CLI',
    maker: 'Qoder',
  ),
  AgentId.hermes: Agent(
    id: AgentId.hermes,
    name: 'Hermes Agent',
    maker: 'Nous Research',
  ),
  // Il nome si ricava dal prodotto: `readableProductId`.
  AgentId.other: Agent(
    id: AgentId.other,
    name: '',
    maker: '',
  ),
  AgentId.homun: Agent(
    id: AgentId.homun,
    name: 'Totum Reference',
    maker: 'Homun',
  ),
};

/// Un prodotto che l'app non conosce, scritto da leggere: `nuovo-agente-cli`
/// diventa «Nuovo Agente CLI». È il suo identificativo, non un nome inventato.
String readableProductId(String productId) => productId
    .split(RegExp(r'[-_\s]+'))
    .where((word) => word.isNotEmpty)
    .map(
      (word) => switch (word) {
        'cli' || 'ai' => word.toUpperCase(),
        _ => word[0].toUpperCase() + word.substring(1),
      },
    )
    .join(' ');
