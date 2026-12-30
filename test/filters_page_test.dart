// La pagina dei filtri: si apre a tutta pagina, dice quanti lavori mostra e
// si richiude sull'elenco filtrato.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:totum_flutter/logic/work_filter.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/transport/scenario_hub.dart';
import 'package:totum_flutter/widgets/agent_logo.dart';
import 'package:totum_flutter/widgets/filters_page.dart';
import 'package:totum_flutter/widgets/work_card.dart';

import 'support/fixture_channel.dart';
import 'support/home_harness.dart';

SessionUpdateMessage job(
  String id,
  String product, {
  ProtocolSessionState state = ProtocolSessionState.working,
  String project = 'app',
}) => SessionUpdateMessage(
  envelope: Envelope(
    surface: ApiSurface.controller,
    version: ProtocolVersion.v1_0,
    id: 'event.$id',
    type: 'sessionUpdate',
  ),
  session: SessionView(
    sessionId: id,
    productId: product,
    projectId: 'prj.$project',
    projectLabel: project,
    revision: 1,
    mode: SessionMode.observed,
    state: state,
    capabilities: const <String>['readStatus'],
    unavailableCapabilities: const <UnavailableCapability>[],
  ),
);

Finder agent(String name) => find.byKey(Key('filters.agent.$name'));
Finder phase(WorkPhase phase) => find.byKey(Key('filters.phase.${phase.name}'));
final Finder show = find.byKey(const Key('filters.show'));

/// Porta sotto gli occhi ciò che sta più in basso, e lo tocca.
Future<void> tapOn(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await settle(tester);
  await tester.tap(finder);
  await settle(tester);
}

Future<ProviderContainer> open(
  WidgetTester tester,
  List<ProtocolMessage> jobs, {
  Size size = const Size(360, 840),
}) async {
  final hub = ScenarioHub(journal: jobs);
  addTearDown(hub.transport.close);
  final container = await pumpHome(
    tester,
    size: size,
    transport: FixtureChannel(hub.transport),
  );
  await settle(tester);
  // Sullo schermo esterno si ritrovano aperti chiudendo il telefono.
  container.read(totumProvider.notifier).toggleFilters();
  await settle(tester);
  expect(find.byType(FiltersPage), findsOneWidget);
  return container;
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  final some = <ProtocolMessage>[
    job('s.1', 'claude-code'),
    job('s.2', 'claude-code', state: ProtocolSessionState.approval),
    job('s.3', 'zcode', project: 'web'),
    job('s.4', 'opencode', state: ProtocolSessionState.completed),
  ];

  for (final (name, size) in <(String, Size)>[
    ('interno', Size(360, 840)),
    ('esterno', Size(316, 349)),
  ]) {
    testWidgets('schermo $name: un agente col suo logo, e l\'elenco '
        'mostra solo i suoi', (tester) async {
      final container = await open(tester, some, size: size);
      expect(tester.getSize(find.byType(FiltersPage)), size);
      expect(
        find.descendant(of: agent('Claude Code'), matching: find.byType(AgentLogo)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: agent('Claude Code'), matching: find.text('2')),
        findsOneWidget,
      );
      await tapOn(tester, agent('Claude Code'));
      expect(find.text('Mostra 2 lavori'), findsOneWidget);
      await tapOn(tester, phase(WorkPhase.waiting));
      expect(find.text('Mostra 1 lavoro'), findsOneWidget);
      await tester.tap(show);
      await settle(tester);
      expect(find.byType(FiltersPage), findsNothing);
      if (name == 'esterno') {
        // Lì il filtro dell'elenco non vale: chi aspetta si vede comunque.
        expect(find.byKey(const Key('home.unfilter')), findsNothing);
        await closeHome(tester, container);
        return;
      }
      expect(find.byType(WorkCard), findsOneWidget);
      expect(find.text('Claude Code, Ti aspettano'), findsOneWidget);
      // Si toglie da lì, senza riaprire i filtri.
      await tapOn(tester, find.byKey(const Key('home.unfilter')));
      expect(container.read(totumProvider).filter.active, isFalse);
      expect(tester.takeException(), isNull);
      await closeHome(tester, container);
    });
  }

  testWidgets('i riquadri contano i lavori, e Azzera toglie ogni scelta', (
    tester,
  ) async {
    final container = await open(tester, some);
    Finder count(WorkPhase p, String n) =>
        find.descendant(of: phase(p), matching: find.text(n));
    expect(count(WorkPhase.waiting, '1'), findsOneWidget);
    expect(count(WorkPhase.working, '2'), findsOneWidget);
    expect(count(WorkPhase.done, '1'), findsOneWidget);
    expect(count(WorkPhase.stopped, '0'), findsOneWidget);
    // Senza scelte il tasto conta ciò che l'elenco mostra: non chi è fermo
    // da tempo, che sta a parte.
    expect(find.text('Mostra 3 lavori'), findsOneWidget);
    await tapOn(tester, find.byKey(const Key('filters.project.web')));
    await tapOn(tester, find.byKey(const Key('filters.order.waiting')));
    expect(container.read(totumProvider).filter.projects, <String>{'web'});
    await tester.tap(find.byKey(const Key('filters.clear')));
    await settle(tester);
    expect(container.read(totumProvider).filter, const WorkFilter());
    await closeHome(tester, container);
  });

  testWidgets('venti agenti: pochi sotto gli occhi, gli altri si cercano', (
    tester,
  ) async {
    final container = await open(tester, <ProtocolMessage>[
      for (var i = 10; i < 30; i++) job('s.$i', 'agente-$i'),
    ]);
    expect(
      find.descendant(
        of: find.byType(FiltersPage),
        matching: find.byType(AgentLogo),
      ),
      findsNWidgets(6),
    );
    await tapOn(tester, find.text('Tutti (20)'));
    await tester.enterText(find.byKey(const Key('pick.find')), '27');
    await settle(tester);
    expect(find.text('1 lavoro'), findsOneWidget);
    await tester.tap(find.byKey(const Key('pick.Agente 27')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('pick.done')));
    await settle(tester);
    // Chi è scelto resta in vista, e nessun altro ha cambiato posto.
    expect(agent('Agente 27'), findsOneWidget);
    expect(find.text('Mostra 1 lavoro'), findsOneWidget);
    await closeHome(tester, container);
  });

  testWidgets('se il filtro nasconde chi aspetta, l\'elenco lo dice', (
    tester,
  ) async {
    final container = await open(tester, some);
    await tapOn(tester, agent('ZCode'));
    await tester.tap(show);
    await settle(tester);
    expect(find.textContaining('1 altro lavoro ti aspetta'), findsOneWidget);
    await closeHome(tester, container);
  });

  testWidgets('un filtro senza lavori lo dice', (tester) async {
    final container = await open(tester, some);
    await tapOn(tester, phase(WorkPhase.stopped));
    expect(find.text('Mostra 0 lavori'), findsOneWidget);
    await tester.tap(show);
    await settle(tester);
    expect(find.text('Nessun lavoro con questi filtri.'), findsOneWidget);
    await closeHome(tester, container);
  });
}
