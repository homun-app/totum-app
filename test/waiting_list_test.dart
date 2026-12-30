// Chi aspetta la persona sta in cima all'elenco e si risponde da lì: una volta
// sola, a ciò che si aveva davanti, e soltanto dove si può.

import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:totum_flutter/logic/waiting.dart';
import 'package:totum_flutter/models/models.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/state/send_confirmation.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/transport/scenario_hub.dart';
import 'package:totum_flutter/widgets/sheets.dart' show sheetSettles;
import 'package:totum_flutter/widgets/stable_tap.dart';
import 'package:totum_flutter/widgets/surfaces.dart' show sentStays;

import 'support/fixture_channel.dart';
import 'support/home_harness.dart';
import 'support/scene.dart';

const SessionQuestion _four = SessionQuestion(
  text: 'Quale colore?',
  options: <QuestionOption>[
    QuestionOption(label: 'Rosso'),
    QuestionOption(label: 'Verde'),
    QuestionOption(label: 'Blu'),
    QuestionOption(label: 'Giallo'),
  ],
);

const SessionQuestion _other = SessionQuestion(
  text: 'Cancello la cartella?',
  options: <QuestionOption>[
    QuestionOption(label: 'Cancella'),
    QuestionOption(label: 'Tieni'),
  ],
);

Finder option(int at, {String id = sceneId}) =>
    find.byKey(Key('card.$id.option.$at'));
Finder sentLine([String id = sceneId]) => find.byKey(Key('card.sent.$id'));
final Finder title = find.byKey(const Key('waiting.title'));

String titleOf(WidgetTester tester) => tester.widget<Text>(title).data!;

Session _session(String id, {bool waits = false, bool maybe = false}) =>
    Session(
      id: id,
      agent: AgentId.claude,
      device: 'Mac',
      project: '',
      task: '',
      status: waits ? Status.input : Status.working,
      timeline: const <TimelineItem>[],
      mayNeedYou: maybe,
    );

/// «id:stato», con «forse», «vecchio» o «lasciata» in coda.
Session _fromCase(String line) {
  final parts = line.split(':');
  return Session(
    id: parts[0],
    agent: AgentId.claude,
    device: 'Mac',
    project: '',
    task: '',
    status: parts[1] == 'unknown'
        ? Status.offline
        : Status.values.byName(parts[1]),
    timeline: const <TimelineItem>[],
    mayNeedYou: parts.last == 'forse',
    left: parts.last == 'lasciata',
    oldFailure: parts.last == 'vecchio',
  );
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  group('l\'ordine', () {
    List<String> ids(WaitingSplit split) => <String>[
      for (final s in <Session>[...split.sure, ...split.maybe]) s.id,
    ];

    test('chi arriva dopo non sposta chi aspettava già', () {
      final order = WaitingOrder();
      final a = _session('a', waits: true);
      final b = _session('b', waits: true);
      final c = _session('c', waits: true);
      expect(ids(order.split([b, a], nowMs: 0)), ['b', 'a']);
      // Appena comparso l'elenco si sta riempiendo: vale l'ordine di sempre.
      expect(ids(order.split([a, b], nowMs: 1000)), ['a', 'b']);
      expect(ids(order.split([c, b, a], nowMs: 5000)), ['a', 'b', 'c']);
      expect(ids(order.split([c, b], nowMs: 6000)), ['b', 'c']);
      order.forget();
      expect(ids(order.split([c, b], nowMs: 7000)), ['c', 'b']);
    });

    // Gli stessi casi che supera l'elenco sul Mac.
    final shared =
        jsonDecode(File('test/support/waiting.cases.json').readAsStringSync())
            as Map<String, dynamic>;
    for (final one in shared['casi'] as List<dynamic>) {
      test('come sul Mac: ${one['nome']}', () {
        final order = WaitingOrder();
        List<String> named(List<Session> group) => [for (final s in group) s.id];
        for (final step in one['passi'] as List<dynamic>) {
          final split = order.split([
            for (final line in step['lavori'] as List<dynamic>)
              _fromCase(line as String),
          ], nowMs: step['ms'] as int);
          expect(named(split.sure), step['certi']);
          expect(named(split.maybe), step['forse']);
          expect(named(split.others), step['altri']);
        }
      });
    }

    test('chi forse aspetta sta dopo chi aspetta di sicuro', () {
      final order = WaitingOrder();
      final maybe = _session('m', maybe: true);
      final sure = _session('s', waits: true);
      final split = order.split([maybe, _session('w'), sure], nowMs: 0);
      expect(split.sure.single.id, 's');
      expect(split.maybe.single.id, 'm');
      expect(split.others.single.id, 'w');
    });
  });

  group('una risposta dall\'elenco', () {
    testWidgets('parte con un tocco, una volta sola, e si vede', (
      tester,
    ) async {
      final scene = await Scene.open(tester);
      await scene.ask(const <SessionQuestion>[libraryQuestion]);
      expect(titleOf(tester), itL10n.waitsForYou(1));
      scene.channel.holdsCommands = true;
      await press(tester, option(1));
      expect(scene.sent['kind'], 'answer');
      expect(scene.sent['requestId'], sceneRequest);
      expect(scene.sent['actionDigest'], sceneDigest);
      expect(scene.sent['answers'], <Object?>[
        <String, Object?>{
          'options': <int>[1],
        },
      ]);
      expect(scene.sheet, isNull);
      expect(option(0), findsNothing);
      expect(
        find.descendant(
          of: sentLine(),
          matching: find.text(itL10n.answerSent('Luxon')),
        ),
        findsOneWidget,
      );
      await scene.close();
    });

    testWidgets('risolta subito, resta un momento con ciò che è partito', (
      tester,
    ) async {
      final scene = await Scene.open(tester);
      await scene.ask(const <SessionQuestion>[libraryQuestion]);
      scene.channel.holdsCommands = true;
      await press(tester, option(1));
      expect(titleOf(tester), itL10n.nothingWaits);
      await scene.session(ProtocolSessionState.working);
      expect(sentLine(), findsOneWidget);
      await tester.pump(sentStays);
      await tester.pump();
      expect(sentLine(), findsNothing);
      expect(titleOf(tester), itL10n.nothingWaits);
      await scene.close();
    });

    testWidgets('se chiede subito altro si vede la domanda nuova', (
      tester,
    ) async {
      final scene = await Scene.open(tester);
      await scene.ask(const <SessionQuestion>[libraryQuestion]);
      scene.channel.holdsCommands = true;
      await press(tester, option(1));
      await scene.ask(const <SessionQuestion>[_other], request: 'req.altra');
      expect(sentLine(), findsNothing);
      expect(find.text('Cancella'), findsOneWidget);
      expect(titleOf(tester), itL10n.waitsForYou(1));
      await scene.close();
    });

    testWidgets('una scelta senza spiegazione sta al centro del tasto', (
      tester,
    ) async {
      final scene = await Scene.open(tester);
      await scene.ask(const <SessionQuestion>[
        SessionQuestion(
          text: 'Quale taglia?',
          options: <QuestionOption>[
            QuestionOption(label: 'Piccola'),
            QuestionOption(label: 'Media'),
          ],
        ),
      ]);
      expect(
        tester.getCenter(find.text('Piccola')).dy,
        closeTo(tester.getCenter(option(0)).dy, 1),
      );
      await scene.close();
    });

    testWidgets('se il computer la rifiuta i tasti tornano', (tester) async {
      final scene = await Scene.open(tester);
      await scene.ask(const <SessionQuestion>[libraryQuestion]);
      scene.channel.holdsCommands = true;
      await press(tester, option(1));
      expect(option(0), findsNothing);
      scene.hub.transport.emitProtocolMessage(
        CommandReceiptMessage(
          envelope: sceneEnvelope(ProtocolMessageType.commandReceipt),
          receipt: CommandReceiptBody(
            commandId: scene.channel.commands.single['commandId']! as String,
            state: CommandState.rejected,
            error: const ProtocolError(
              code: ProtocolErrorCode.staleRevision,
              retryable: true,
            ),
          ),
        ),
      );
      await settle(tester);
      expect(sentLine(), findsNothing);
      expect(option(0), findsOneWidget);
      scene.channel.holdsCommands = false;
      await press(tester, option(0));
      expect(scene.channel.decisions, 2);
      await scene.close();
    });

    testWidgets('due tocchi di seguito ne mandano una', (tester) async {
      final scene = await Scene.open(tester);
      await scene.ask(const <SessionQuestion>[libraryQuestion]);
      await tester.pump(listTapSettle);
      final place = tester.getCenter(option(0));
      await tester.tapAt(place);
      await tester.tapAt(place);
      await settle(tester);
      expect(scene.channel.decisions, 1);
      await scene.close();
    });

    testWidgets('se sotto il dito la domanda cambia non parte nulla', (
      tester,
    ) async {
      final scene = await Scene.open(tester);
      await scene.ask(const <SessionQuestion>[libraryQuestion]);
      await tester.pump(listTapSettle);
      final finger = await tester.startGesture(tester.getCenter(option(0)));
      await scene.ask(const <SessionQuestion>[_other], request: 'req.altra');
      await finger.up();
      await settle(tester);
      expect(scene.channel.commands, isEmpty);
      // Neanche subito dopo: chi mirava alla prima ha bisogno di un momento.
      await scene.ask(const <SessionQuestion>[libraryQuestion], request: 'r.3');
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(option(0));
      await settle(tester);
      expect(scene.channel.commands, isEmpty);
      await scene.close();
    });

    testWidgets('una domanda di prima non risponde a quella di adesso', (
      tester,
    ) async {
      // Il lettore di schermo attiva il tasto senza passare dal dito.
      final scene = await Scene.open(tester);
      await scene.ask(const <SessionQuestion>[_other], request: 'req.altra');
      final notifier = scene.container.read(totumProvider.notifier);
      await notifier.answerOption(
        sceneId,
        requestId: sceneRequest,
        question: libraryQuestion,
        option: 0,
      );
      await notifier.answerOption(
        sceneId,
        requestId: 'req.altra',
        question: libraryQuestion,
        option: 0,
      );
      await settle(tester);
      expect(scene.channel.commands, isEmpty);
      expect(find.text(itL10n.requestChanged), findsOneWidget);
      await scene.close();
    });

    testWidgets('già risolta altrove: i tasti spariscono e nulla parte', (
      tester,
    ) async {
      final scene = await Scene.open(tester);
      await scene.ask(const <SessionQuestion>[libraryQuestion]);
      await tester.pump(listTapSettle);
      final finger = await tester.startGesture(tester.getCenter(option(0)));
      await scene.session(ProtocolSessionState.working);
      await finger.up();
      await settle(tester);
      expect(scene.channel.commands, isEmpty);
      expect(option(0), findsNothing);
      await scene.close();
    });

    testWidgets('il secondo tocco non richiude la conferma appena aperta', (
      tester,
    ) async {
      final scene = await Scene.open(tester, confirm: SendConfirmation.all);
      await scene.ask(const <SessionQuestion>[libraryQuestion]);
      await press(tester, option(1));
      expect(scene.sheet, isA<ConfirmSheet>());
      await tester.tapAt(const Offset(200, 120));
      await tester.pump();
      expect(scene.sheet, isA<ConfirmSheet>());
      await tester.pump(sheetSettles);
      await tester.tapAt(const Offset(200, 120));
      await tester.pump();
      expect(scene.sheet, isNull);
      await scene.close();
    });

    testWidgets('con la conferma per ogni invio prima si conferma', (
      tester,
    ) async {
      final scene = await Scene.open(
        tester,
        confirm: SendConfirmation.all,
        unlocks: <String>[],
      );
      await scene.ask(const <SessionQuestion>[libraryQuestion]);
      await press(tester, option(0));
      expect(scene.channel.commands, isEmpty);
      expect(scene.sheet, isA<ConfirmSheet>());
      await scene.confirm();
      expect(scene.sent['requestId'], sceneRequest);
      await scene.close();
    });

    testWidgets('se la rete cade non dice «Inviata»', (tester) async {
      final scene = await Scene.open(tester);
      await scene.ask(const <SessionQuestion>[libraryQuestion]);
      scene.channel.dropsCommands = true;
      await press(tester, option(0));
      expect(sentLine(), findsNothing);
      await scene.close();
    });
  });

  group('si apre la chat', () {
    Future<Scene> asking(
      WidgetTester tester,
      List<SessionQuestion> questions,
    ) async {
      final scene = await Scene.open(tester);
      await scene.ask(questions);
      return scene;
    }

    for (final (name, questions) in <(String, List<SessionQuestion>)>[
      ('più scelte', const <SessionQuestion>[testsQuestion]),
      ('più domande', const <SessionQuestion>[libraryQuestion, _other]),
      (
        'una risposta accorciata',
        const <SessionQuestion>[
          SessionQuestion(
            text: 'Procedo?',
            options: <QuestionOption>[
              QuestionOption(label: 'Sì', description: 'Rifà la cartella e…'),
            ],
          ),
        ],
      ),
      (
        'una domanda lunga',
        <SessionQuestion>[
          SessionQuestion(
            text: 'parola ' * 70,
            options: const <QuestionOption>[QuestionOption(label: 'Sì')],
          ),
        ],
      ),
      (
        'senza risposte pronte',
        const <SessionQuestion>[
          SessionQuestion(text: 'Come lo chiamo?', freeAnswer: true),
        ],
      ),
    ]) {
      testWidgets(name, (tester) async {
        final scene = await asking(tester, questions);
        expect(option(0), findsNothing);
        await press(tester, workKey('reply'));
        expect(scene.sheet, isA<DetailSheet>());
        expect(scene.channel.commands, isEmpty);
        await scene.close();
      });
    }

    testWidgets('con «Vedi tutte», oltre le prime tre', (tester) async {
      final scene = await asking(tester, const <SessionQuestion>[_four]);
      expect(option(2), findsOneWidget);
      expect(option(3), findsNothing);
      await press(tester, find.text(itL10n.actionSeeAnswers(4)));
      expect(scene.sheet, isA<DetailSheet>());
      expect(scene.option(0, 3), findsOneWidget);
      await scene.close();
    });

    testWidgets('con «Scrivi altro»', (tester) async {
      final scene = await asking(tester, const <SessionQuestion>[
        libraryQuestion,
      ]);
      await press(tester, find.text(itL10n.actionWriteOther));
      expect(scene.sheet, isA<DetailSheet>());
      expect(scene.channel.commands, isEmpty);
      await scene.close();
    });
  });

  testWidgets('dove non si può rispondere la scheda dice dove', (tester) async {
    final scene = await Scene.open(tester, acts: const <String>[]);
    await scene.ask(const <SessionQuestion>[libraryQuestion], answerable: false);
    expect(option(0), findsNothing);
    expect(find.byKey(const Key('card.elsewhere.$sceneId')), findsOneWidget);
    await scene.close();
  });

  testWidgets('un permesso approvato non si approva due volte', (tester) async {
    final hub = ScenarioHub(journal: const <ProtocolMessage>[]);
    addTearDown(hub.transport.close);
    final channel = CountingChannel(FixtureChannel(hub.transport))
      ..holdsCommands = true;
    final container = await pumpHome(tester, transport: channel);
    hub.raiseApprovalRequest(sessionId: 's.a', action: 'ls');
    await settle(tester);
    await tester.pump(listTapSettle);
    final place = tester.getCenter(find.byKey(const Key('card.approve.s.a')));
    await tester.tapAt(place);
    await tester.tapAt(place);
    await settle(tester);
    // Ripetuto è lo stesso comando, che il computer esegue una volta (AD-104).
    expect(
      channel.commands.map((it) => it['commandId']).toSet(),
      hasLength(1),
    );
    expect(sentLine('s.a'), findsOneWidget);
    await closeHome(tester, container);
  });

  group('in testa', () {
    testWidgets('nessuno aspetta: si dice', (tester) async {
      final scene = await Scene.open(
        tester,
        state: ProtocolSessionState.working,
      );
      expect(titleOf(tester), itL10n.nothingWaits);
      await scene.close();
    });

    testWidgets('di uno non si sa: non si promette nulla', (tester) async {
      final scene = await Scene.open(
        tester,
        state: ProtocolSessionState.unknown,
      );
      expect(title, findsNothing);
      await scene.close();
    });

    testWidgets('forse: non si conta fra i sicuri', (tester) async {
      final scene = await Scene.open(
        tester,
        state: ProtocolSessionState.working,
      );
      await scene.texts(
        const SessionText(sessionId: sceneId, title: 'Date', mayNeedYou: true),
      );
      expect(titleOf(tester), itL10n.maybeWaitsForYou(1));
      await scene.close();
    });

    testWidgets('senza collegamento non dice né chi aspetta né che nessuno '
        'aspetta', (tester) async {
      final scene = await Scene.open(
        tester,
        state: ProtocolSessionState.working,
      );
      // Un frame fuori misura: il telefono chiude il canale e ritenta.
      scene.hub.transport.injectRawInboundChunk(<int>[255, 255, 255, 255]);
      await waitFor(
        tester,
        () =>
            scene.container.read(totumProvider).connectionState !=
            ConnectionLifecycleState.streaming,
        because: 'connessione caduta',
      );
      await tester.pump();
      expect(title, findsNothing);
      await scene.close();
    });

    testWidgets('con un filtro l\'elenco è quello di prima', (tester) async {
      final scene = await Scene.open(tester);
      await scene.ask(const <SessionQuestion>[libraryQuestion]);
      final notifier = scene.container.read(totumProvider.notifier);
      notifier.setFilter(
        scene.container
            .read(totumProvider)
            .filter
            .toggleAgent(scene.only.sessionName),
      );
      await settle(tester);
      expect(title, findsNothing);
      expect(option(0), findsOneWidget);
      await scene.close();
    });
  });

  for (final (name, size, scale) in <(String, Size, double)>[
    ('esterno', modeWindows[MobileMode.cover]!, 1.0),
    ('stretto, testo grande', const Size(320, 700), 2.0),
  ]) {
    testWidgets('schermo $name: nulla esce dai bordi', (tester) async {
      final hub = ScenarioHub(journal: const <ProtocolMessage>[]);
      addTearDown(hub.transport.close);
      final channel = CountingChannel(FixtureChannel(hub.transport));
      final container = await pumpHome(
        tester,
        size: size,
        textScale: scale,
        transport: channel,
      );
      final scene = Scene(tester, hub, channel, container);
      await scene.ask(const <SessionQuestion>[_four]);
      expect(tester.takeException(), isNull);
      expect(option(0), findsOneWidget);
      await tester.ensureVisible(option(2));
      await press(tester, option(2));
      expect(scene.channel.decisions, 1);
      expect(tester.takeException(), isNull);
      await scene.close();
    });
  }
}
