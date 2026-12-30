// L'elenco raccolto per progetto: chi aspetta la persona resta in cima, gli
// altri stanno sotto il loro progetto, che si apre e si chiude.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/logic/project_groups.dart';
import 'package:totum_flutter/logic/work_filter.dart';
import 'package:totum_flutter/models/models.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/transport/scenario_hub.dart';
import 'package:totum_flutter/widgets/agent_logo.dart';
import 'package:totum_flutter/widgets/status_dot.dart' show StatusDot;

import 'support/fixture_channel.dart';
import 'support/home_harness.dart';
import 'support/scene.dart';

Session _job(String id, String project) => Session(
  id: id,
  agent: AgentId.claude,
  device: 'Mac',
  project: project,
  task: '',
  status: Status.working,
  timeline: const <TimelineItem>[],
);

const int _minute = 60 * 1000;
const int _day = 24 * 60 * _minute;

typedef _Work = ({
  String id,
  String project,
  ProtocolSessionState state,
  int ago,
});

const _Work _asks = (
  id: 'chiede',
  project: 'negozio',
  state: ProtocolSessionState.input,
  ago: _minute,
);
const _Work _works = (
  id: 'lavora',
  project: 'negozio',
  state: ProtocolSessionState.working,
  ago: 2 * _minute,
);
const _Work _old = (
  id: 'vecchio',
  project: 'negozio',
  state: ProtocolSessionState.completed,
  ago: 2 * _day,
);
const _Work _site = (
  id: 'sito',
  project: 'sito',
  state: ProtocolSessionState.working,
  ago: 3 * _minute,
);
const _Work _recipe = (
  id: 'ricetta',
  project: 'ricette',
  state: ProtocolSessionState.completed,
  ago: 3 * _day,
);
const List<_Work> _all = <_Work>[_asks, _works, _old, _site, _recipe];

Finder _card(String id) => find.byKey(Key('card.$id'));
Finder _title(String name) => find.byKey(Key('project.$name'));

void main() {
  group('raccogliere', () {
    test('prima dove succede qualcosa, poi i fermi, senza progetto in fondo', () {
      final groups = groupByProject(
        now: <Session>[_job('a', ''), _job('b', 'web'), _job('c', 'app')],
        resting: <Session>[_job('d', 'vecchio'), _job('e', 'web')],
      );
      expect(groups.map((g) => g.name), <String>['web', 'app', 'vecchio', '']);
      expect(groups.first.now.map((s) => s.id), <String>['b']);
      expect(groups.first.resting.map((s) => s.id), <String>['e']);
    });

    test('con un progetto solo non c\'è nulla da raccogliere', () {
      expect(
        groupByProject(
          now: <Session>[_job('a', 'web')],
          resting: <Session>[_job('b', 'web')],
        ),
        isEmpty,
      );
    });

    test('con un filtro anche un progetto solo ha il suo titolo', () {
      List<ProjectGroup> one(String project) => groupByProject(
        now: <Session>[_job('a', project)],
        resting: const <Session>[],
        evenOne: true,
      );
      expect(one('web').single.name, 'web');
      expect(one(''), isEmpty);
    });
  });

  Future<ProviderContainer> open(
    WidgetTester tester,
    List<_Work> works, {
    double textScale = 1,
  }) async {
    final hub = ScenarioHub(journal: const <ProtocolMessage>[]);
    addTearDown(hub.transport.close);
    final container = await pumpHome(
      tester,
      size: const Size(360, 840),
      textScale: textScale,
      transport: FixtureChannel(hub.transport),
    );
    final now = container.read(commandClockProvider)();
    for (final work in works) {
      hub.publishSession(
        SessionView(
          sessionId: work.id,
          productId: work.id == 'vecchio' ? 'opencode' : 'claude-code',
          projectId: 'proj.${work.id}',
          projectLabel: work.project,
          revision: 1,
          mode: SessionMode.observed,
          state: work.state,
          capabilities: const <String>['readStatus', 'instruct'],
        ),
      );
    }
    await settle(tester);
    hub.transport.emitProtocolMessage(
      SessionTextsMessage(
        envelope: sceneEnvelope(ProtocolMessageType.sessionTexts),
        sessions: <SessionText>[
          for (final work in works)
            SessionText(
              sessionId: work.id,
              title: 'Titolo ${work.id}',
              activeAtUnixMs: now - work.ago,
            ),
        ],
      ),
    );
    await settle(tester);
    return container;
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.pump(const Duration(seconds: 1));
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await settle(tester);
  }

  testWidgets('chi aspetta sta in cima, fuori dal suo progetto', (tester) async {
    final container = await open(tester, _all);
    double top(Finder finder) => tester.getTopLeft(finder).dy;
    expect(top(_card('chiede')), lessThan(top(_title('negozio'))));
    expect(top(_title('negozio')), lessThan(top(_card('lavora'))));
    expect(top(_card('lavora')), lessThan(top(_title('sito'))));
    expect(top(_title('sito')), lessThan(top(_card('sito'))));
    // Un progetto tutto fermo si vede, chiuso.
    expect(_title('ricette'), findsOneWidget);
    expect(_card('ricetta'), findsNothing);
    expect(find.byKey(const Key('sessions.resting')), findsNothing);
    await closeHome(tester, container);
  });

  testWidgets('chiuso nasconde i suoi lavori e dice se lì si lavora', (tester) async {
    final container = await open(tester, _all);
    final dot = find.descendant(
      of: _title('sito'),
      matching: find.byType(StatusDot),
    );
    expect(dot, findsNothing);
    await tap(tester, _title('sito'));
    expect(_card('sito'), findsNothing);
    expect(dot, findsOneWidget);
    // Chi aspetta non si chiude con il suo progetto.
    await tap(tester, _title('negozio'));
    expect(_card('lavora'), findsNothing);
    expect(_card('chiede'), findsOneWidget);
    await tap(tester, _title('sito'));
    expect(_card('sito'), findsOneWidget);
    await closeHome(tester, container);
  });

  testWidgets('i lavori fermi si aprono nel loro progetto', (tester) async {
    final container = await open(tester, _all);
    final resting = find.byKey(const Key('project.resting.negozio'));
    expect(_card('vecchio'), findsNothing);
    await tap(tester, resting);
    expect(_card('vecchio'), findsOneWidget);
    await tap(tester, resting);
    expect(_card('vecchio'), findsNothing);
    // Dove è tutto fermo basta aprire il progetto.
    await tap(tester, _title('ricette'));
    expect(_card('ricetta'), findsOneWidget);
    await closeHome(tester, container);
  });

  testWidgets('un lavoro raccolto si apre con un tocco', (tester) async {
    final container = await open(tester, _all);
    await tap(tester, _card('sito'));
    expect(
      container.read(totumProvider).sheet,
      isA<DetailSheet>().having((sheet) => sheet.id, 'id', 'sito'),
    );
    await closeHome(tester, container);
  });

  testWidgets('con un progetto solo l\'elenco è uno', (tester) async {
    final one = await open(tester, const <_Work>[_asks, _works, _old]);
    expect(_title('negozio'), findsNothing);
    expect(find.byKey(const Key('sessions.others')), findsOneWidget);
    expect(find.byKey(const Key('sessions.resting')), findsOneWidget);
    await closeHome(tester, one);
  });

  testWidgets('con un filtro restano i progetti che hanno qualcosa, aperti',
      (tester) async {
    final container = await open(tester, _all);
    // Chiuso prima del filtro: con il filtro si vede lo stesso.
    await tap(tester, _title('negozio'));
    final notifier = container.read(totumProvider.notifier);
    notifier.setFilter(const WorkFilter().toggleProject('negozio'));
    await settle(tester);
    expect(_title('sito'), findsNothing);
    expect(_title('ricette'), findsNothing);
    double top(Finder finder) => tester.getTopLeft(finder).dy;
    for (final id in <String>['chiede', 'lavora', 'vecchio']) {
      expect(top(_card(id)), greaterThan(top(_title('negozio'))), reason: id);
    }
    await tap(tester, _title('negozio'));
    expect(_card('chiede'), findsNothing);
    // Un filtro nuovo riparte da tutto aperto.
    notifier.setFilter(const WorkFilter().togglePhase(WorkPhase.waiting));
    await settle(tester);
    expect(_card('chiede'), findsOneWidget);
    // Tolto il filtro, resta chiuso ciò che si era chiuso.
    notifier.setFilter(const WorkFilter());
    await settle(tester);
    expect(_card('lavora'), findsNothing);
    await closeHome(tester, container);
  });

  testWidgets('accanto al progetto i suoi agenti, anche da chiuso', (tester) async {
    final container = await open(tester, _all);
    Finder marks(String name) =>
        find.descendant(of: _title(name), matching: find.byType(AgentLogo));
    expect(marks('negozio'), findsNWidgets(2));
    expect(marks('sito'), findsOneWidget);
    await tap(tester, _title('negozio'));
    expect(marks('negozio'), findsNWidgets(2));
    expect(
      find.descendant(
        of: _card('sito'),
        matching: find.textContaining('Claude Code ·', findRichText: true),
      ),
      findsOneWidget,
    );
    await closeHome(tester, container);
  });

  testWidgets('con i caratteri grandi c\'è posto, e torna il nome dell\'agente',
      (tester) async {
    final container = await open(tester, _all, textScale: 2);
    await openProjects(tester);
    expect(tester.takeException(), isNull);
    expect(
      find.descendant(
        of: _card('sito'),
        matching: find.textContaining('Claude Code', findRichText: true),
      ),
      findsOneWidget,
    );
    await closeHome(tester, container);
  });

  testWidgets('il titolo dice al lettore di schermo se è aperto', (tester) async {
    final handle = tester.ensureSemantics();
    final container = await open(tester, _all);
    expect(
      tester.getSemantics(_title('sito')),
      containsSemantics(
        isButton: true,
        isHeader: true,
        hasExpandedState: true,
        isExpanded: true,
      ),
    );
    expect(tester.getSize(_title('sito')).height, greaterThanOrEqualTo(48));
    handle.dispose();
    await closeHome(tester, container);
  });
}
