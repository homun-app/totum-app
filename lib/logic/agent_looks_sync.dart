// I simboli e i colori degli agenti da mandare al computer (AD-150). Le
// immagini della persona restano su questo telefono.

import '../data/agent_looks.dart';
import '../protocol/protocol_models.dart';
import 'start_session.dart';

/// I prodotti a cui Totum si collega: una scelta fatta su uno che adesso non ha
/// lavori arriva lo stesso.
const Set<String> _products = <String>{
  'claude-code',
  'codex',
  'gemini-cli',
  'opencode',
  'zcode',
  'goose',
  'factory-droid',
  'qoder-cli',
  'hermes-agent',
};

/// Le scelte che il computer non ha ancora, o ha più vecchie. [looks] e
/// [chosenAt] sono per nome dell'agente, [held] per prodotto; [seen] sono i
/// prodotti che si incontrano adesso, anche quelli che l'app non conosce.
///
/// Una scelta senza ora è di prima che si segnasse: riempie un posto vuoto e
/// non copre nulla. Un nome con un'ora e senza scelta è tornato all'inizio.
List<HeldLook> looksToSend({
  required Map<String, AgentLook> looks,
  required Map<String, int> chosenAt,
  required Map<String, HeldLook> held,
  required Iterable<String> seen,
}) {
  final fresh = <HeldLook>[];
  for (final product in <String>{..._products, ...seen}) {
    final name = agentDisplayName(product);
    final look = looks[name];
    final at = chosenAt[name] ?? 0;
    if (look == null && at == 0) continue;
    final known = held[product];
    if (known != null && known.chosenAtMs >= at) continue;
    final shown = look ?? firstLook(logoForProductId(product));
    fresh.add(
      HeldLook(
        productId: product,
        sign: shown.sign?.name,
        tint: shown.tint.name,
        chosenAtMs: at,
      ),
    );
    if (fresh.length == maxAgentLooks) break;
  }
  return fresh;
}
