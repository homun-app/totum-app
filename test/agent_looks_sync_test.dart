// I simboli scelti sul telefono arrivano al computer (AD-150).

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/data/agent_looks.dart';
import 'package:totum_flutter/logic/agent_looks_sync.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/state/agent_pictures.dart';
import 'package:totum_flutter/state/app_settings.dart';
import 'package:totum_flutter/storage/app_settings_store.dart';

import 'support/home_harness.dart';
import 'support/scene.dart';

const AgentLook _pink = AgentLook(AgentSign.bug, AgentTint.pink);
const AgentLook _blue = AgentLook(AgentSign.cloud, AgentTint.blue);

HeldLook _held(String product, AgentLook look, int at) => HeldLook(
  productId: product,
  sign: look.sign?.name,
  tint: look.tint.name,
  chosenAtMs: at,
);

AgentLooksMessage _says(List<HeldLook> looks) => AgentLooksMessage(
  envelope: sceneEnvelope(ProtocolMessageType.agentLooks),
  looks: looks,
);

ProtocolMessage _read(Map<String, Object?> json) =>
    (decodeProtocolDocument(json) as SupportedProtocolDocument).message;

List<HeldLook> _sent(Map<String, Object?> json) =>
    (_read(json) as SetAgentLooksMessage).looks;

void main() {
  test('i messaggi si leggono come sono, e un nome nuovo non li perde', () {
    final message = _says(<HeldLook>[
      _held('goose', _pink, 7),
      const HeldLook(productId: 'opencode', tint: 'futuro', chosenAtMs: 0),
    ]);
    expect(_read(message.toJson()), message);
    final set = SetAgentLooksMessage(
      envelope: sceneEnvelope(ProtocolMessageType.setAgentLooks),
      looks: message.looks,
    );
    expect(_read(set.toJson()), set);
  });

  group('che cosa si manda', () {
    List<HeldLook> send({
      Map<String, AgentLook> looks = const <String, AgentLook>{},
      Map<String, int> chosenAt = const <String, int>{},
      List<HeldLook> held = const <HeldLook>[],
      List<String> seen = const <String>[],
    }) => looksToSend(
      looks: looks,
      chosenAt: chosenAt,
      held: <String, HeldLook>{for (final it in held) it.productId: it},
      seen: seen,
    );

    test('una scelta di prima riempie un posto vuoto e non copre nulla', () {
      const looks = <String, AgentLook>{'Goose': _pink};
      expect(send(looks: looks), <HeldLook>[_held('goose', _pink, 0)]);
      expect(
        send(looks: looks, held: <HeldLook>[_held('goose', _blue, 0)]),
        isEmpty,
      );
    });

    test('fra due telefoni vale l\'ultima scelta', () {
      const looks = <String, AgentLook>{'Goose': _pink};
      const at = <String, int>{'Goose': 5};
      expect(
        send(
          looks: looks,
          chosenAt: at,
          held: <HeldLook>[_held('goose', _blue, 4)],
        ),
        <HeldLook>[_held('goose', _pink, 5)],
      );
      expect(
        send(
          looks: looks,
          chosenAt: at,
          held: <HeldLook>[_held('goose', _blue, 6)],
        ),
        isEmpty,
      );
    });

    test('chi torna all\'inizio lo dice', () {
      final sent = send(chosenAt: const <String, int>{'OpenCode': 9});
      expect(sent.single.productId, 'opencode');
      expect(sent.single.sign, isNull);
      expect(sent.single.chosenAtMs, 9);
    });

    test('un agente che l\'app non conosce va con il suo prodotto', () {
      const looks = <String, AgentLook>{'Mai Visto': _pink};
      expect(send(looks: looks), isEmpty);
      expect(
        send(looks: looks, seen: const <String>['mai-visto']),
        <HeldLook>[_held('mai-visto', _pink, 0)],
      );
    });
  });

  test('l\'ora della scelta si salva, e senza si legge com\'era', () {
    const settings = AppSettings(
      agentLooks: <String, AgentLook>{'Goose': _pink},
      agentLooksAt: <String, int>{'Goose': 5},
    );
    final record = encodeAppSettings(settings);
    expect(decodeAppSettings(record), settings);
    expect(
      decodeAppSettings(
        jsonEncode(
          (jsonDecode(record) as Map<String, Object?>)..remove('agentLooksAt'),
        ),
      ),
      settings.copyWith(agentLooksAt: const <String, int>{}),
    );
  });

  testWidgets('a un computer che non li ricorda non arriva nulla', (
    tester,
  ) async {
    final scene = await Scene.open(tester);
    await scene.container
        .read(appSettingsProvider.notifier)
        .change(
          (now) => now.copyWith(
            agentLooks: const <String, AgentLook>{'Goose': _pink},
          ),
        );
    await settle(tester);
    expect(scene.channel.looks, isEmpty);
    await scene.close();
  });

  testWidgets('arrivano le scelte già fatte, poi quelle nuove, mai le immagini', (
    tester,
  ) async {
    final scene = await Scene.open(tester);
    final settings = scene.container.read(appSettingsProvider.notifier);
    await settings.change(
      (now) => now.copyWith(
        agentLooks: const <String, AgentLook>{'Goose': _pink},
      ),
    );
    scene.container.read(agentPicturesProvider.notifier).adopt(
      <String, Uint8List>{
        'Codex': Uint8List.fromList(<int>[1, 2, 3]),
      },
    );
    scene.hub.transport.emitProtocolMessage(_says(const <HeldLook>[]));
    await settle(tester);
    expect(_sent(scene.channel.looks.single), <HeldLook>[
      _held('goose', _pink, 0),
    ]);

    // Il computer lo ripete: non si rimanda.
    scene.hub.transport.emitProtocolMessage(
      _says(<HeldLook>[_held('goose', _pink, 0)]),
    );
    await settle(tester);
    expect(scene.channel.looks, hasLength(1));

    await settings.change(
      (now) => now.copyWith(
        agentLooks: const <String, AgentLook>{'Goose': _blue},
        agentLooksAt: const <String, int>{'Goose': 8},
      ),
    );
    await settle(tester);
    expect(_sent(scene.channel.looks.last), <HeldLook>[
      _held('goose', _blue, 8),
    ]);
    expect(scene.channel.looks, hasLength(2));

    // Un altro telefono ha scelto: non gli si risponde, anche se la scelta di
    // qui porta un'ora più avanti.
    scene.hub.transport.emitProtocolMessage(
      _says(<HeldLook>[_held('goose', _pink, 7)]),
    );
    await settle(tester);
    expect(scene.channel.looks, hasLength(2));
    await scene.close();
  });
}
