// L'elenco dei lavori e la barra in basso: ogni scheda dice che cosa succede
// e porta soltanto i tasti che da qui funzionano davvero.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:totum_flutter/models/models.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/transport/scenario_hub.dart';
import 'package:totum_flutter/widgets/status_dot.dart';
import 'package:totum_flutter/widgets/work_card.dart';

import 'support/fixture_channel.dart';
import 'support/home_harness.dart';
import 'support/scene.dart';

/// Il pallino di una scheda.
Finder dot(DotState state) => find.descendant(
  of: find.byType(WorkCard),
  matching: find.byWidgetPredicate((it) => it is StatusDot && it.state == state),
);

Finder approve(String id) => find.byKey(Key('card.approve.$id'));
Finder reject(String id) => find.byKey(Key('card.reject.$id'));
Finder reply(String id) => find.byKey(Key('card.reply.$id'));

Future<(ScenarioHub, CountingChannel, ProviderContainer)> open(
  WidgetTester tester, {
  Size size = const Size(360, 840),
}) async {
  final hub = ScenarioHub(journal: const <ProtocolMessage>[]);
  addTearDown(hub.transport.close);
  final channel = CountingChannel(FixtureChannel(hub.transport));
  final container = await pumpHome(tester, size: size, transport: channel);
  return (hub, channel, container);
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  group('un permesso', () {
    testWidgets('rischioso: dalla scheda si apre la conferma, non parte nulla', (
      tester,
    ) async {
      final (hub, channel, container) = await open(tester);
      hub.raiseApprovalRequest(
        sessionId: 's.a',
        action: 'rm -rf build',
        risk: RiskClass.high,
      );
      await settle(tester);
      expect(dot(DotState.waiting), findsOneWidget);
      await press(tester, approve('s.a'));
      expect(container.read(totumProvider).sheet, isA<ConfirmSheet>());
      expect(channel.decisions, 0);
      await closeHome(tester, container);
    });

    testWidgets('rifiutare è un tocco', (tester) async {
      final (hub, channel, container) = await open(tester);
      hub.raiseApprovalRequest(
        sessionId: 's.a',
        action: 'rm -rf build',
        risk: RiskClass.high,
      );
      await settle(tester);
      await press(tester, reject('s.a'));
      expect(
        (channel.commands.single['command']! as Map<String, Object?>)['kind'],
        'reject',
      );
      await closeHome(tester, container);
    });

    testWidgets('a rischio basso parte con un tocco, col comando intero', (
      tester,
    ) async {
      final (hub, channel, container) = await open(tester);
      const command = 'cat lib/pagamenti/ricevute/stampa_delle_ricevute.dart '
          'lib/pagamenti/ricevute/invio_delle_ricevute.dart';
      hub.raiseApprovalRequest(sessionId: 's.a', action: command);
      await settle(tester);
      final shown = tester.widget<Text>(
        find.descendant(
          of: find.byType(WorkCard),
          matching: find.text(command),
        ),
      );
      expect(shown.maxLines, isNull);
      await press(tester, approve('s.a'));
      expect(channel.decisions, 1);
      await closeHome(tester, container);
    });

    testWidgets('se il comando è lungo prima si apre e si legge', (
      tester,
    ) async {
      final (hub, channel, container) = await open(tester);
      hub.raiseApprovalRequest(sessionId: 's.a', action: 'cat ${'a/' * 100}b');
      await settle(tester);
      expect(approve('s.a'), findsNothing);
      await press(tester, find.byKey(const Key('card.read.s.a')));
      expect(container.read(totumProvider).sheet, isA<DetailSheet>());
      expect(channel.commands, isEmpty);
      await closeHome(tester, container);
    });

    testWidgets('se il telefono non può decidere non ci sono tasti', (
      tester,
    ) async {
      // L'agente aspetta un permesso che a questo telefono non arriva.
      final scene = await Scene.open(
        tester,
        state: ProtocolSessionState.approval,
      );
      expect(dot(DotState.waiting), findsOneWidget);
      expect(approve(sceneId), findsNothing);
      expect(reject(sceneId), findsNothing);
      await scene.close();
    });
  });

  testWidgets('una domanda si apre con «Rispondi»', (tester) async {
    final scene = await Scene.open(tester);
    await scene.ask(const <SessionQuestion>[libraryQuestion]);
    expect(dot(DotState.waiting), findsOneWidget);
    await press(tester, reply(sceneId));
    expect(scene.sheet, isA<DetailSheet>());
    await scene.close();
  });

  testWidgets('da rispondere sul computer: nessun «Rispondi»', (tester) async {
    final scene = await Scene.open(tester, acts: const <String>[]);
    await scene.ask(const <SessionQuestion>[libraryQuestion], answerable: false);
    expect(reply(sceneId), findsNothing);
    await scene.close();
  });

  group('un tocco vale per ciò che si aveva davanti', () {
    testWidgets('se la scheda si è appena spostata non fa nulla', (
      tester,
    ) async {
      final (hub, channel, container) = await open(tester);
      hub.raiseApprovalRequest(
        sessionId: 's.a',
        action: 'ls',
      );
      await settle(tester);
      final place = tester.getCenter(approve('s.a'));
      await tester.pump(const Duration(seconds: 2));
      // Ne arriva un'altra, che prende il suo posto in cima.
      hub.raiseApprovalRequest(sessionId: 's.b', action: 'rm x');
      await tester.pump(const Duration(milliseconds: 20));
      await tester.pump(const Duration(milliseconds: 20));
      expect(approve('s.b'), findsOneWidget);
      await tester.tapAt(place);
      await tester.pump();
      expect(channel.commands, isEmpty);
      // Passato un momento, i tasti rispondono.
      await press(tester, approve('s.b'));
      expect(channel.decisions, 1);
      await closeHome(tester, container);
    });
  });

  testWidgets('chi lavora ha il pallino, fermo se il telefono riduce le '
      'animazioni', (tester) async {
    final scene = await Scene.open(tester, state: ProtocolSessionState.working);
    expect(dot(DotState.working), findsOneWidget);
    // Lo stato si dice col colore, e a voce.
    expect(find.text('Al lavoro'), findsNothing);
    expect(tester.hasRunningAnimations, isFalse);
    await scene.close();
  });

  for (final (name, size) in <(String, Size)>[
    ('interno', Size(360, 840)),
    ('esterno', Size(316, 349)),
  ]) {
    testWidgets('schermo $name: chi aspetta e i tasti fissi', (tester) async {
      final (hub, _, container) = await open(tester, size: size);
      hub
        ..raiseApprovalRequest(sessionId: 's.a', action: 'ls')
        ..raiseApprovalRequest(sessionId: 's.b', action: 'pwd');
      await settle(tester);
      // Sullo schermo esterno chi aspetta si vede uno alla volta.
      final outer = name == 'esterno';
      expect(find.byType(WorkCard), findsNWidgets(outer ? 1 : 2));
      SheetState? sheet() => container.read(totumProvider).sheet;
      await tester.tap(find.byKey(const Key('home.new')));
      await settle(tester);
      expect(sheet(), isA<NewTaskSheet>());
      container.read(totumProvider.notifier).setSheet(null);
      await settle(tester);
      await tester.tap(find.byKey(const Key('home.brand')));
      await settle(tester);
      expect(sheet(), isA<SettingsSheet>());
      container.read(totumProvider.notifier).setSheet(null);
      await settle(tester);
      if (!outer) {
        await tester.tap(find.byKey(const Key('home.filters')));
        await settle(tester);
        expect(container.read(totumProvider).filtersOpen, isTrue);
      }
      expect(tester.takeException(), isNull);
      await closeHome(tester, container);
    });
  }

  testWidgets('dietro un foglio l\'elenco non si legge a voce', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final (hub, _, container) = await open(tester);
    hub.raiseApprovalRequest(sessionId: 's.a', action: 'ls');
    await settle(tester);
    final card = find.semantics.byLabel(
      RegExp('Chiede il permesso'),
    );
    expect(card, findsOneWidget);
    container.read(totumProvider.notifier).setSheet(const SettingsSheet());
    await settle(tester);
    expect(card, findsNothing);
    handle.dispose();
    await closeHome(tester, container);
  });
}
