// Cercare fra i lavori: che cosa si trova, in che ordine, e la pagina.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/logic/work_filter.dart';
import 'package:totum_flutter/logic/work_search.dart';
import 'package:totum_flutter/models/models.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/transport/scenario_hub.dart';

import 'support/fixture_channel.dart';
import 'support/home_harness.dart';
import 'support/scene.dart';

Session _job(
  String id, {
  String? title,
  String project = 'app',
  String agent = 'Claude Code',
  String? said,
  int moved = 0,
}) => Session(
  id: id,
  agent: AgentId.claude,
  agentName: agent,
  device: 'Mac',
  project: project,
  task: '',
  status: Status.completed,
  timeline: const <TimelineItem>[],
  title: title,
  lastMessage: said,
  movedAtMs: moved,
);

void main() {
  group('trovare', () {
    final jobs = <Session>[
      _job('detto', title: 'Avvisi', said: 'Il **carrello** era aperto', moved: 9),
      _job('posto', title: 'Foto', project: 'carrello-web', moved: 5),
      _job('titolo', title: 'Carrello vuoto', agent: 'Codex', moved: 1),
      _job('nuovo', title: 'Il carrello nuovo', moved: 3),
      _job('altro', title: 'Icone', moved: 8),
    ];
    List<String> ids(String text) =>
        searchWorks(jobs, text).map((it) => it.session.id).toList();

    test('prima il titolo, poi il progetto, poi ciò che ha detto', () {
      expect(ids('carrello'), <String>['nuovo', 'titolo', 'posto', 'detto']);
    });

    test('servono tutte le parole, ovunque stiano', () {
      expect(ids('codex CARRELLO'), <String>['titolo']);
      expect(ids('carrello icone'), isEmpty);
      expect(ids('   '), isEmpty);
    });

    test('accenti e maiuscole non contano, un pezzo di parola basta', () {
      final one = <Session>[_job('a', title: 'Perché l’Ora è sbagliata')];
      for (final text in <String>['perche', 'ORA È', "l'ora", 'sbagl']) {
        expect(searchWorks(one, text), hasLength(1), reason: text);
      }
    });

    test('il pezzo di messaggio c\'è solo se è lì che si è trovato', () {
      final found = searchWorks(jobs, 'carrello');
      expect(found.first.snippet, isNull);
      expect(found.last.snippet, 'Il carrello era aperto');
      final long = searchWorks(<Session>[
        _job('a', title: 'x', said: '${'parola ' * 30}ago ${'coda ' * 60}'),
      ], 'ago').single.snippet!;
      expect(long, startsWith('…parola'));
      expect(long.length, lessThan(170));
      expect(long.indexOf('ago'), lessThan(30));
    });

    test('ciò che risalta sta al suo posto, senza sovrapporsi', () {
      expect(marksIn('Città e cittadini', searchWords('citta')), <(int, int)>[
        (0, 5),
        (8, 13),
      ]);
      expect(marksIn('carrello', <String>['carr', 'arre']), <(int, int)>[(0, 4)]);
      // Una lettera che in minuscolo si allunga non sposta le altre.
      const turkish = 'İzmir carrello';
      expect(searchable(turkish).length, turkish.length);
      final (from, to) = marksIn(turkish, <String>['carrello']).single;
      expect(turkish.substring(from, to), 'carrello');
    });
  });

  Finder row(String id) => find.byKey(Key('search.$id'));
  final field = find.byKey(const Key('search.text'));

  Future<ProviderContainer> open(
    WidgetTester tester, {
    double textScale = 1,
    MobileMode mode = MobileMode.full,
  }) async {
    final hub = ScenarioHub(journal: const <ProtocolMessage>[]);
    addTearDown(hub.transport.close);
    final container = await pumpHome(
      tester,
      size: modeWindows[mode]!,
      textScale: textScale,
      transport: FixtureChannel(hub.transport),
    );
    final now = container.read(commandClockProvider)();
    const works = <(String, String, String, String, int)>[
      ('lavora', 'negozio', 'Carrello che si svuota', 'Provo', 1),
      ('vecchio', 'sito', 'Avvisi doppi', 'Era il carrello aperto', 60 * 48),
      ('altro', 'ricette', 'Stampa', 'Fatto', 60 * 72),
    ];
    for (final (id, project, _, _, ago) in works) {
      hub.publishSession(
        SessionView(
          sessionId: id,
          productId: 'claude-code',
          projectId: 'proj.$id',
          projectLabel: project,
          revision: 1,
          mode: SessionMode.observed,
          state: ago == 1
              ? ProtocolSessionState.working
              : ProtocolSessionState.completed,
          capabilities: const <String>['readStatus', 'instruct'],
        ),
      );
    }
    await settle(tester);
    hub.transport.emitProtocolMessage(
      SessionTextsMessage(
        envelope: sceneEnvelope(ProtocolMessageType.sessionTexts),
        sessions: <SessionText>[
          for (final (id, _, title, said, ago) in works)
            SessionText(
              sessionId: id,
              title: title,
              lastMessage: said,
              activeAtUnixMs: now - ago * 60 * 1000,
            ),
        ],
      ),
    );
    await settle(tester);
    return container;
  }

  Future<void> look(WidgetTester tester, String text) async {
    await press(tester, find.byKey(const Key('home.search')));
    await tester.enterText(field, text);
    await settle(tester);
  }

  testWidgets('trova anche i lavori fermi, sotto il loro progetto', (tester) async {
    final container = await open(tester);
    // Un filtro attivo non nasconde nulla a chi cerca.
    container
        .read(totumProvider.notifier)
        .setFilter(const WorkFilter().toggleProject('ricette'));
    await look(tester, 'carrello');
    double top(Finder finder) => tester.getTopLeft(finder).dy;
    final shop = find.byKey(const Key('search.project.negozio'));
    final site = find.byKey(const Key('search.project.sito'));
    expect(top(shop), lessThan(top(row('lavora'))));
    expect(top(row('lavora')), lessThan(top(site)));
    expect(top(site), lessThan(top(row('vecchio'))));
    expect(row('altro'), findsNothing);
    expect(
      find.descendant(
        of: row('vecchio'),
        matching: find.text('Era il carrello aperto', findRichText: true),
      ),
      findsOneWidget,
    );
    await closeHome(tester, container);
  });

  testWidgets('prima di scrivere i recenti; senza risultati lo dice', (tester) async {
    final container = await open(tester);
    await press(tester, find.byKey(const Key('home.search')));
    expect(find.text('Recenti'), findsOneWidget);
    expect(row('altro'), findsOneWidget);
    await tester.enterText(field, 'fatture');
    await settle(tester);
    expect(find.text('Nessun lavoro con «fatture»'), findsOneWidget);
    await press(tester, find.byKey(const Key('search.clear')));
    expect(find.text('Recenti'), findsOneWidget);
    await closeHome(tester, container);
  });

  testWidgets('chiuso il lavoro trovato si torna ai risultati, poi all\'elenco',
      (tester) async {
    final container = await open(tester);
    await look(tester, 'carrello');
    await press(tester, row('vecchio'));
    expect(
      container.read(totumProvider).sheet,
      isA<DetailSheet>().having((sheet) => sheet.id, 'id', 'vecchio'),
    );
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(container.read(totumProvider).sheet, isNull);
    expect(row('vecchio'), findsOneWidget);
    expect(tester.widget<TextField>(field).controller!.text, 'carrello');
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(field, findsNothing);
    expect(container.read(totumProvider).searchOpen, isFalse);
    await closeHome(tester, container);
  });

  testWidgets('c\'è posto con i caratteri grandi', (tester) async {
    final container = await open(tester, textScale: 2);
    expect(tester.takeException(), isNull);
    await look(tester, 'carrello');
    expect(tester.takeException(), isNull);
    expect(row('lavora'), findsOneWidget);
    await closeHome(tester, container);
  });
}
