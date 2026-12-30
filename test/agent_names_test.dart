// Gli agenti arrivano dal computer solo con il loro `productId`: il nome e il
// segno li mette il telefono, uguali per un lavoro in corso e per uno nuovo.

import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/logic/session_mapping.dart';
import 'package:totum_flutter/logic/start_session.dart';
import 'package:totum_flutter/models/models.dart';

void main() {
  const names = <String, (AgentId, String)>{
    'gemini-cli': (AgentId.gemini, 'Gemini CLI'),
    'goose': (AgentId.goose, 'Goose'),
    'factory-droid': (AgentId.droid, 'Factory Droid'),
    'qoder-cli': (AgentId.qoder, 'Qoder CLI'),
    'hermes-agent': (AgentId.hermes, 'Hermes Agent'),
    'agente-mai-visto': (AgentId.other, 'Agente Mai Visto'),
  };
  for (final MapEntry(key: id, value: (agent, name)) in names.entries) {
    test('$id si chiama $name', () {
      expect(mapProductIdToAgentId(id), agent);
      expect(sessionProductDisplayName(id), name);
      expect(logoForProductId(id), agent);
      expect(agentDisplayName(id), name);
    });
  }
}
