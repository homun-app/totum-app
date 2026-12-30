// I testi di una sessione sul telefono (AD-073): contratto, store e schermate.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' show ProviderScope;
import 'package:google_fonts/google_fonts.dart';
import 'package:totum_flutter/logic/work_filter.dart';
import 'package:totum_flutter/widgets/work_page.dart';
import 'package:totum_flutter/logic/session_mapping.dart';
import 'package:totum_flutter/logic/user_messages.dart';
import 'package:totum_flutter/models/models.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/transport/scenario_hub.dart';
import 'package:totum_flutter/storage/replies_seen_store.dart';
import 'package:totum_flutter/theme/totum_theme.dart';
import 'package:totum_flutter/views/home_view.dart';

import 'package:totum_flutter/widgets/stable_tap.dart' show listTapSettle;

import 'support/fake_secure_records.dart';
import 'support/fixture_channel.dart';
import 'support/home_harness.dart';
import 'support/scene.dart';
import 'package:totum_flutter/widgets/work_card.dart';

const _envelope = Envelope(
  surface: ApiSurface.controller,
  version: ProtocolVersion.v1_0,
  id: 'hub.texts.1',
  type: 'sessionTexts',
);

const _question = SessionQuestion(
  text: 'Quale libreria uso per le date?',
  options: <QuestionOption>[
    QuestionOption(label: 'date-fns', description: 'Piccola e modulare'),
    QuestionOption(label: 'Luxon'),
  ],
  multiSelect: false,
);

const _activity = SessionActivity(
  kind: ActivityKind.edit,
  target: 'sessions.rs',
  description: 'Sistema le sessioni',
  program: 'sed',
  startedAtUnixMs: 1796398588002,
);

SessionTextsMessage _texts(
  String sessionId, {
  String? title,
  SessionActivity? activity,
  String? lastMessage,
  int? repliedAt,
  int? activeAt,
  bool hasFullMessage = false,
  String? failure,
  bool interrupted = false,
  List<SessionQuestion> questions = const <SessionQuestion>[],
}) =>
    SessionTextsMessage(
      envelope: _envelope,
      sessions: <SessionText>[
        SessionText(
          sessionId: sessionId,
          title: title,
          activity: activity,
          lastMessage: lastMessage,
          repliedAtUnixMs: repliedAt,
          activeAtUnixMs: activeAt,
          hasFullMessage: hasFullMessage,
          failure: failure,
          interrupted: interrupted,
          questions: questions,
        ),
      ],
    );

SessionUpdateMessage _session(
  String id,
  ProtocolSessionState state, {
  int revision = 1,
  String? projectLabel,
  String projectId = 'proj.alpha',
  String? execution,
  CompletionReason? ended,
  List<String> capabilities = const <String>[
    'readStatus',
    'receiveApproval',
    'decideApproval',
  ],
}) =>
    SessionUpdateMessage(
      envelope: Envelope(
        surface: ApiSurface.controller,
        version: ProtocolVersion.v1_0,
        id: 'event.$id.$revision',
        type: 'sessionUpdate',
      ),
      session: SessionView(
        sessionId: id,
        productId: 'claude-code',
        projectId: projectId,
        projectLabel: projectLabel,
        execution: execution == null ? null : OpaqueExecutionRef(execution),
        ended: ended,
        revision: revision,
        mode: SessionMode.observed,
        state: state,
        capabilities: capabilities,
        unavailableCapabilities: <UnavailableCapability>[
          const UnavailableCapability(
            capability: 'reply',
            reason: UnavailableCapabilityReason.previewNotEnabled,
          ),
          if (!capabilities.contains('decideApproval'))
            const UnavailableCapability(
              capability: 'decideApproval',
              reason: UnavailableCapabilityReason.notImplemented,
            ),
        ],
      ),
    );

Future<ProviderContainer> _pump(WidgetTester tester, ScenarioHub hub) =>
    pumpHome(tester, transport: FixtureChannel(hub.transport));

Session _only(ProviderContainer container) =>
    container.read(totumProvider).sessions.single;

/// Un testo in una riga dell'elenco: lo stesso titolo sta anche sulla barra.
Finder _inRow(String text) => find.descendant(
      of: find.byType(WorkCard, skipOffstage: false),
      matching: find.text(text),
    );

Finder _inSheet(String text) => find.descendant(
      of: find.byType(WorkPage),
      matching: find.textContaining(text),
    );

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  group('contratto', () {
    test('sessionTexts si legge e si riscrive', () {
      final message = _texts(
        'sess.1',
        title: 'Login',
        activity: _activity,
        lastMessage: 'Fatto.\nProcedo?',
        repliedAt: 7,
        activeAt: 9,
        questions: const <SessionQuestion>[_question],
      );
      final decoded = decodeProtocolDocument(message.toJson());
      expect((decoded as SupportedProtocolDocument).message, message);
    });

    test('un testo oltre il limite o ingannevole si rifiuta senza citarlo', () {
      for (final bad in <SessionTextsMessage>[
        _texts('sess.1', title: 'SEGRETO${'x' * maxSessionTitleChars}'),
        _texts('sess.1', title: 'SEGRETO\u202E'),
        _texts('sess.1', title: 'SEGRETO\n'),
        _texts('sess.1', lastMessage: 'SEGRETO\u200B'),
        _texts('sess.1', questions: List.filled(5, _question)),
      ]) {
        expect(
          bad.toJson,
          throwsA(
            isA<ProtocolDecodeException>().having(
              (error) => '$error',
              'parole',
              isNot(contains('SEGRETO')),
            ),
          ),
        );
      }
    });

    test('ciò che si attende si legge, e un valore nuovo non guasta', () {
      SessionText read(Map<String, Object?> more) => SessionText.fromJson(
        <String, Object?>{'sessionId': 's', 'queued': 'waiting', ...more},
      );
      final known = read(<String, Object?>{
        'queuedFor': 'release',
        'mayNeedYou': true,
      });
      expect(known.queuedFor, QueuedFor.release);
      expect(known.mayNeedYou, isTrue);
      expect(SessionText.fromJson(known.toJson()), known);
      expect(read(<String, Object?>{'queuedFor': 'altro'}).queuedFor, isNull);
      expect(read(const <String, Object?>{}), isNot(known));
    });

    test('un genere di attività sconosciuto resta leggibile', () {
      final document = _texts('sess.1', activity: _activity).toJson();
      final session = (document['sessions']! as List).single as Map;
      (session['activity']! as Map)['kind'] = 'dream';
      final decoded = decodeProtocolDocument(document);
      final message = (decoded as SupportedProtocolDocument).message;
      final activity = (message as SessionTextsMessage).sessions.single.activity;
      expect(activity!.kind, ActivityKind.other);
      expect(activity.target, 'sessions.rs');
    });

    test('streamOpen chiede i testi soltanto quando lo dice', () {
      StreamOpenMessage open({required bool texts}) => StreamOpenMessage(
            envelope: const Envelope(
              surface: ApiSurface.controller,
              version: ProtocolVersion.v1_0,
              id: 'open.1',
              type: 'streamOpen',
            ),
            sessionTexts: texts,
          );
      expect(open(texts: true).toJson()['sessionTexts'], isTrue);
      expect(open(texts: false).toJson(), isNot(contains('sessionTexts')));
    });

    test('un testo non si stampa', () {
      final text = _texts('s', title: 'SEGRETO', lastMessage: 'SEGRETO',
          questions: const <SessionQuestion>[_question]).sessions.single;
      expect('$text ${text.questions.single}', isNot(contains('SEGRETO')));
      expect('${text.questions.single}', isNot(contains('libreria')));
    });
  });

  testWidgets('la riga dice titolo, domanda e progetto', (tester) async {
    final hub = ScenarioHub(journal: <ProtocolMessage>[
      _session('sess.1', ProtocolSessionState.input),
    ]);
    final container = await _pump(tester, hub);
    hub.transport.emitProtocolMessage(_texts(
      'sess.1',
      title: 'Sistemare il login',
      lastMessage: 'Ho finito.',
      questions: const <SessionQuestion>[_question],
    ));
    await settle(tester);
    expect(_inRow('Sistemare il login'), findsOneWidget);
    expect(_inRow('Quale libreria uso per le date?'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(WorkStatusLine),
        matching: find.textContaining('proj.alpha'),
      ),
      findsOneWidget,
    );

    // Aperta, mostra le opzioni e dice di rispondere dal computer; nessun
    // tasto consegnerebbe una risposta vuota.
    await tester.tap(_inRow('Sistemare il login'));
    await settle(tester);
    expect(find.text('date-fns'), findsOneWidget);
    expect(find.text('Piccola e modulare'), findsOneWidget);
    expect(inWork(find.text(itL10n.answerOnComputer)), findsOneWidget);
    expect(workKey('send'), findsNothing);
    expect(workKey('mic'), findsNothing);
    expect(_only(container).canApprove, isFalse);
    expect(_only(container).canReply, isFalse);
  });

  group('l\'elenco segue l\'attività, qualunque sia lo stato', () {
    const now = 1796400000000;
    const minute = 60000;

    Future<(ProviderContainer, ScenarioHub)> pumpThree(
      WidgetTester tester,
    ) async {
      final hub = ScenarioHub(journal: <ProtocolMessage>[
        _session('sess.ask', ProtocolSessionState.approval),
        _session('sess.read', ProtocolSessionState.completed),
        _session('sess.old', ProtocolSessionState.completed),
      ]);
      final container = await pumpHome(
        tester,
        transport: FixtureChannel(hub.transport),
        overrides: <Override>[commandClockProvider.overrideWithValue(() => now)],
      );
      hub.transport
        ..emitProtocolMessage(_texts('sess.ask', activeAt: now - 9 * minute))
        ..emitProtocolMessage(_texts('sess.read',
            activeAt: now - 5 * minute, repliedAt: now - 5 * minute))
        ..emitProtocolMessage(_texts('sess.old',
            activeAt: now - 13 * 60 * minute,
            repliedAt: now - 13 * 60 * minute));
      await settle(tester);
      return (container, hub);
    }

    List<String> shown(ProviderContainer container) => <String>[
          for (final s in container.read(totumProvider).visible) s.id,
        ];

    testWidgets('chi comincia a lavorare sale in cima', (tester) async {
      final (container, hub) = await pumpThree(tester);
      expect(shown(container), <String>['sess.read', 'sess.ask']);
      hub.transport
        ..emitProtocolMessage(
            _session('sess.old', ProtocolSessionState.working, revision: 2))
        ..emitProtocolMessage(_texts('sess.old', activeAt: now));
      await settle(tester);
      expect(shown(container), <String>['sess.old', 'sess.read', 'sess.ask']);
      await closeHome(tester, container);
    });

    testWidgets('una risposta di poco fa resta al suo posto anche se letta', (
      tester,
    ) async {
      final (container, _) = await pumpThree(tester);
      final notifier = container.read(totumProvider.notifier);
      notifier.setSheet(const DetailSheet('sess.read'));
      await settle(tester);
      notifier.setSheet(null);
      await settle(tester);
      expect(shown(container), <String>['sess.read', 'sess.ask']);
      expect(
        container.read(totumProvider).resting.map((s) => s.id),
        <String>['sess.old'],
      );
      await closeHome(tester, container);
    });

    testWidgets('la chat scelta resta scelta quando l\'elenco si riordina', (
      tester,
    ) async {
      final (container, hub) = await pumpThree(tester);
      container.read(totumProvider.notifier).selectSession('sess.read');
      await settle(tester);
      hub.transport
        ..emitProtocolMessage(
            _session('sess.read', ProtocolSessionState.working, revision: 2))
        ..emitProtocolMessage(
            _session('sess.old', ProtocolSessionState.error, revision: 2))
        ..emitProtocolMessage(_texts('sess.old', activeAt: now));
      await settle(tester);
      // Anche con lo schermo fermo da un pezzo.
      await tester.pump(const Duration(seconds: 10));
      await settle(tester);
      expect(shown(container).first, 'sess.old');
      expect(container.read(totumProvider).selectedId, 'sess.read');
      await closeHome(tester, container);
    });
  });

  testWidgets('un permesso che da qui non si decide dice che cosa chiede', (
    tester,
  ) async {
    final scene = await Scene.open(
      tester,
      state: ProtocolSessionState.approval,
    );
    await scene.openDetail();
    expect(inWork(find.text(itL10n.cannotDecideHere)), findsOneWidget);
    expect(workKey('approve'), findsNothing);
    await scene.close();
  });

  testWidgets('il dettaglio mostra l\'ultimo messaggio intero', (tester) async {
    final hub = ScenarioHub(journal: <ProtocolMessage>[
      _session('sess.1', ProtocolSessionState.completed),
    ]);
    final container = await _pump(tester, hub);
    hub.transport.emitProtocolMessage(
      _texts('sess.1', title: 'Login', lastMessage: 'Ho finito.\n\nProcedo?'),
    );
    await settle(tester);
    container.read(totumProvider.notifier).setSheet(const DetailSheet('sess.1'));
    await settle(tester);
    expect(_inSheet('Login'), findsWidgets);
    // Ogni capoverso è un blocco a sé.
    expect(_inSheet('Ho finito.'), findsOneWidget);
    expect(_inSheet('Procedo?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('detail.tab.info')));
    await settle(tester);
    // Il motivo vero, non l'origine della sessione.
    expect(find.textContaining(itL10n.abilityNothingAsked), findsOneWidget);
    expect(find.textContaining('non è stata avviata da Totum'), findsNothing);
  });

  group('la risposta intera (AD-076)', () {
    const short = 'Inizio … fine';
    const full = 'Inizio\n\nparte centrale\n\nfine';
    Finder rendered(String text) =>
        find.textContaining(text, findRichText: true, skipOffstage: false);

    Future<(ProviderContainer, ScenarioHub)> pumpLong(
      WidgetTester tester, {
      SessionFullMessage? message = const SessionFullMessage(text: full),
      bool answers = true,
    }) async {
      final hub = ScenarioHub(journal: <ProtocolMessage>[
        _session('sess.long', ProtocolSessionState.completed),
      ]);
      hub.transport
        ..fullMessage = message
        ..answersReadMessage = answers;
      final container = await _pump(tester, hub);
      hub.transport.emitProtocolMessage(
        _texts('sess.long', lastMessage: short, hasFullMessage: true),
      );
      await settle(tester);
      return (container, hub);
    }

    testWidgets('si chiede all\'apertura, una volta sola, e prende il posto '
        'di quella accorciata', (tester) async {
      final (container, hub) = await pumpLong(tester);
      expect(hub.transport.readMessageRequests, isEmpty);
      final store = container.read(totumProvider.notifier);
      store.setSheet(const DetailSheet('sess.long'));
      await settle(tester);
      expect(hub.transport.readMessageRequests, <String>['sess.long']);
      expect(rendered('parte centrale'), findsWidgets);
      expect(
        find.descendant(
          of: find.byKey(const Key('agent.message')),
          matching: rendered('…'),
        ),
        findsNothing,
      );

      // Gli stessi testi non la fanno chiedere di nuovo; una risposta nuova sì.
      hub.transport.emitProtocolMessage(
        _texts('sess.long', lastMessage: short, hasFullMessage: true),
      );
      await settle(tester);
      expect(hub.transport.readMessageRequests, hasLength(1));
      hub.transport.emitProtocolMessage(
        _texts('sess.long', lastMessage: 'Altra … fine', hasFullMessage: true),
      );
      await settle(tester);
      expect(hub.transport.readMessageRequests, hasLength(2));

      // Chiuso il dettaglio non resta in memoria.
      store.setSheet(null);
      await settle(tester);
      expect(_only(container).fullReply, isNull);
      await closeHome(tester, container);
    });

    testWidgets('se non arriva lo dice, e resta quella accorciata',
        (tester) async {
      final (container, _) = await pumpLong(tester, answers: false);
      container
          .read(totumProvider.notifier)
          .setSheet(const DetailSheet('sess.long'));
      await settle(tester);
      expect(find.text(itL10n.fullMessageLoading), findsOneWidget);
      expect(rendered('Inizio'), findsWidgets);
      await tester.pump(fullReplyTimeout);
      await settle(tester);
      expect(find.text(itL10n.fullMessageLoading), findsNothing);
      expect(find.text(itL10n.fullMessageMissing), findsOneWidget);
      expect(rendered('Inizio'), findsWidgets);
      await closeHome(tester, container);
    });

    testWidgets('se il computer l\'ha dovuta tagliare lo dice', (tester) async {
      final (container, _) = await pumpLong(
        tester,
        message: const SessionFullMessage(text: full, truncated: true),
      );
      container
          .read(totumProvider.notifier)
          .setSheet(const DetailSheet('sess.long'));
      await settle(tester);
      expect(rendered('parte centrale'), findsWidgets);
      expect(find.text(itL10n.fullMessageMissing), findsOneWidget);
      await closeHome(tester, container);
    });

    test('si legge, si riscrive e non si stampa', () {
      const reply = SessionMessageMessage(
        envelope: Envelope(
          surface: ApiSurface.controller,
          version: ProtocolVersion.v1_0,
          id: 'hub.1',
          type: 'sessionMessage',
          correlationId: 'client.message.1',
        ),
        sessionId: 'sess.long',
        message: SessionFullMessage(text: full),
      );
      final decoded = decodeProtocolDocument(reply.toJson());
      expect((decoded as SupportedProtocolDocument).message, reply);
      expect('$decoded ${reply.message}', isNot(contains('centrale')));
      expect(
        () => decodeProtocolDocument(SessionMessageMessage(
          envelope: reply.envelope,
          sessionId: 'sess.long',
          message: SessionFullMessage(text: 'a' * (maxFullMessageChars + 1)),
        ).toJson()),
        throwsA(isA<ProtocolDecodeException>()),
      );
    });
  });

  testWidgets('di un errore si legge il motivo, quando lo strumento lo dice',
      (tester) async {
    final hub = ScenarioHub(journal: <ProtocolMessage>[
      _session('sess.err', ProtocolSessionState.error),
    ]);
    final container = await _pump(tester, hub);
    hub.transport.emitProtocolMessage(
      _texts('sess.err', title: 'Lavoro', failure: 'Quota finita'),
    );
    await settle(tester);
    expect(_inRow('Quota finita'), findsOneWidget);
    container
        .read(totumProvider.notifier)
        .setSheet(const DetailSheet('sess.err'));
    await settle(tester);
    expect(find.text('Quota finita'), findsWidgets);
    expect(find.text(itL10n.failureUnknown('Claude Code')), findsNothing);
    await closeHome(tester, container);
  });

  testWidgets('un lavoro interrotto a metà dice che si è fermato e perché',
      (tester) async {
    final hub = ScenarioHub(journal: <ProtocolMessage>[
      _session('sess.cut', ProtocolSessionState.paused),
    ]);
    final container = await _pump(tester, hub);
    hub.transport.emitProtocolMessage(
      _texts('sess.cut', title: 'Lavoro', lastMessage: 'Comincio.', interrupted: true),
    );
    await settle(tester);
    expect(_only(container).status, Status.error);
    expect(_only(container).needsPerson, isTrue);
    // Nell'elenco conta che si è fermato, non l'ultima frase di prima.
    expect(_inRow(itL10n.interruptedWork), findsOneWidget);
    expect(_inRow('Comincio.'), findsNothing);
    container
        .read(totumProvider.notifier)
        .setSheet(const DetailSheet('sess.cut'));
    await settle(tester);
    // Da qui non si può scrivere: non si promette di riprendere.
    expect(_inSheet(itL10n.interruptedWork), findsOneWidget);
    expect(_inSheet(itL10n.failureUnknown('Claude Code')), findsNothing);
    hub.transport.emitProtocolMessage(_texts('sess.cut', title: 'Lavoro'));
    await settle(tester);
    expect(_only(container).status, Status.paused);
    await closeHome(tester, container);
  });

  test('un messaggio che l\'agente non può prendere dice che non è partito', () {
    final receipt = CommandReceiptBody(
      commandId: 'cmd.1',
      state: CommandState.rejected,
      error: const ProtocolError(
        code: ProtocolErrorCode.targetUnavailable,
        retryable: false,
      ),
    );
    final message =
        decisionReceiptMessage(receipt, said: true, instructed: 'ZCode');
    expect(message.title(itL10n), itL10n.messageNotTakenTitle('ZCode'));
    expect(message.action!(itL10n), itL10n.messageNotTakenAction);
  });

  testWidgets('il titolo resta fermo e sotto cambia che cosa fa', (tester) async {
    final hub = ScenarioHub(journal: <ProtocolMessage>[
      _session('sess.1', ProtocolSessionState.working, projectLabel: 'Homun'),
    ]);
    final container = await _pump(tester, hub);
    Future<void> show(SessionActivity? activity, String now) async {
      hub.transport.emitProtocolMessage(_texts(
        'sess.1',
        title: 'Sistemare il login',
        activity: activity,
        lastMessage: 'Del turno prima.',
      ));
      await settle(tester);
      expect(_only(container).headline(itL10n), 'Sistemare il login');
      expect(_inRow('Sistemare il login'), findsOneWidget);
      expect(_inRow(now), findsOneWidget);
      expect(find.text('Del turno prima.'), findsNothing);
    }

    // Prima le parole dell'agente, poi il programma, poi l'oggetto.
    await show(_activity, 'Sistema le sessioni');
    await show(
      const SessionActivity(
        kind: ActivityKind.execute,
        target: 'sleep 12; cat /private/tmp/x',
        program: 'cat',
        startedAtUnixMs: 1,
      ),
      'Esegue cat',
    );
    // Il comando intero sta soltanto nel dettaglio.
    expect(find.textContaining('sleep 12'), findsNothing);
    container.read(totumProvider.notifier).setSheet(const DetailSheet('sess.1'));
    await settle(tester);
    expect(_inSheet('sleep 12; cat /private/tmp/x'), findsOneWidget);
    container.read(totumProvider.notifier).setSheet(null);
    await show(
      const SessionActivity(
        kind: ActivityKind.edit,
        target: 'sessions.rs',
        startedAtUnixMs: 1,
      ),
      'Modifica sessions.rs',
    );
    // Il modello non risponde: non è un lavoro come un altro.
    await show(
      const SessionActivity(kind: ActivityKind.retry, startedAtUnixMs: 1),
      'Il modello non risponde, sta riprovando',
    );
    // Fra uno strumento e l'altro.
    await show(null, itL10n.taskRunning);
  });

  test('una sessione in errore dice che si è fermata, non il messaggio di '
      'prima, e resta fra quelle che chiedono attenzione', () {
    final session = Session(
      id: 's',
      agent: AgentId.opencode,
      task: '',
      taskFallback: (l10n) => l10n.taskAgentReportedError,
      project: 'app',
      device: 'Mac',
      status: Status.error,
      timeline: const <TimelineItem>[],
      title: 'Sistemare il login',
      lastMessage: 'Del turno prima.',
    );
    expect(session.taskLabel(itL10n), 'Fermata per un errore');
    expect(isResting(session), isFalse);
    expect(needsYou(session.status), isTrue);
  });

  test('ZCode si scrive come si chiama', () {
    expect(sessionProductDisplayName('zcode'), 'ZCode');
  });

  testWidgets('senza titolo la riga dice la cartella, una volta sola e mai un '
      'identificativo', (tester) async {
    final hub = ScenarioHub(journal: <ProtocolMessage>[
      _session('sess.1', ProtocolSessionState.working,
          projectId: 'cc.p.4afff70af4da0123', projectLabel: 'Homun'),
      _session('sess.2', ProtocolSessionState.working,
          projectId: 'cc.p.5afff70af4da0123'),
    ]);
    await _pump(tester, hub);
    expect(_inRow('Homun'), findsOneWidget);
    expect(find.textContaining('cc.p.'), findsNothing);
  });

  testWidgets('ferme, concluse e ignote stanno a parte, a un tocco', (tester) async {
    final hub = ScenarioHub(journal: <ProtocolMessage>[
      _session('sess.work', ProtocolSessionState.working),
      _session('sess.idle', ProtocolSessionState.completed),
      _session('sess.lost', ProtocolSessionState.unknown),
    ]);
    final container = await _pump(tester, hub);
    for (final id in <String>['work', 'idle', 'lost']) {
      hub.transport.emitProtocolMessage(_texts('sess.$id', title: 'Titolo $id'));
    }
    await settle(tester);
    expect(_inRow('Titolo work'), findsOneWidget);
    expect(_inRow('Titolo idle'), findsNothing);
    expect(_inRow('Titolo lost'), findsNothing);
    await tester.tap(find.byKey(const Key('sessions.resting')));
    await settle(tester);
    expect(_inRow('Titolo idle'), findsOneWidget);
    expect(_inRow('Titolo lost'), findsOneWidget);
    // Un filtro mostra ciò che chiede, senza sezioni.
    container.read(totumProvider.notifier).toggleResting();
    container.read(totumProvider.notifier).setFilter(
      const WorkFilter(phases: <WorkPhase>{WorkPhase.done}),
    );
    await settle(tester);
    expect(_inRow('Titolo idle'), findsOneWidget);
    expect(find.byKey(const Key('sessions.resting')), findsNothing);
  });

  testWidgets('se sono tutte ferme si vedono subito', (tester) async {
    final hub = ScenarioHub(journal: <ProtocolMessage>[
      _session('sess.idle', ProtocolSessionState.completed),
    ]);
    await _pump(tester, hub);
    hub.transport.emitProtocolMessage(_texts('sess.idle', title: 'Titolo idle'));
    await settle(tester);
    expect(_inRow('Titolo idle'), findsOneWidget);
  });

  testWidgets('una domanda conta fra ciò che aspetta, senza il suo testo',
      (tester) async {
    final hub = ScenarioHub(journal: <ProtocolMessage>[
      _session('sess.1', ProtocolSessionState.input),
    ]);
    final container = await _pump(tester, hub);
    expect(_only(container).awaiting, isEmpty);
    hub.transport.emitProtocolMessage(
      _texts('sess.1', questions: const <SessionQuestion>[_question]),
    );
    await settle(tester);
    final awaiting = _only(container).awaiting.single;
    expect(awaiting.kind, RequestKind.input);
    expect(awaiting.requestId, isNot(contains('libreria')));

    // Ripresa e risincronizzazione non ne fanno una domanda nuova.
    await tester.runAsync(() async {
      await container.read(totumProvider.notifier).reconnect();
      await pumpEventQueue();
    });
    await settle(tester);
    expect(_only(container).questions, isEmpty, reason: 'li rimanda l\'hub');
    expect(_only(container).awaiting.single, awaiting);
    // Il ciclo di lettura riaperto vive nella zona vera.
    Future<void> deliver(SessionTextsMessage message) async {
      await tester.runAsync(() async {
        hub.transport.emitProtocolMessage(message);
        await pumpEventQueue();
      });
      await settle(tester);
    }

    await deliver(
      _texts('sess.1', questions: const <SessionQuestion>[_question]),
    );
    expect(_only(container).questions, hasLength(1));
    expect(_only(container).awaiting.single, awaiting);

    await deliver(_texts('sess.1'));
    expect(_only(container).awaiting, isEmpty);
  });

  group('chi ha appena risposto', () {
    const now = 1796400000000;

    Future<(ProviderContainer, ScenarioHub)> pumpReplied(
      WidgetTester tester, {
      RepliesSeenStore? store,
      int Function()? clock,
    }) async {
      final hub = ScenarioHub(journal: <ProtocolMessage>[
        _session('sess.work', ProtocolSessionState.working),
        _session('sess.free', ProtocolSessionState.completed),
        _session('sess.plain', ProtocolSessionState.completed),
        _session('sess.silent', ProtocolSessionState.completed),
        _session('sess.choice', ProtocolSessionState.input),
        _session('sess.old', ProtocolSessionState.completed),
      ]);
      final container = await pumpHome(
        tester,
        transport: FixtureChannel(hub.transport),
        overrides: <Override>[
          commandClockProvider.overrideWithValue(clock ?? () => now),
          if (store != null) repliesSeenStoreProvider.overrideWithValue(store),
        ],
      );
      hub.transport
        ..emitProtocolMessage(_texts('sess.work', title: 'Lavora'))
        ..emitProtocolMessage(_texts('sess.free',
            title: 'Libera',
            lastMessage: 'Ne vuoi un altro?',
            repliedAt: now - 60000))
        ..emitProtocolMessage(_texts('sess.plain',
            title: 'Semplice', lastMessage: 'Fatto.', repliedAt: now - 120000))
        ..emitProtocolMessage(
            _texts('sess.silent', title: 'Muta', repliedAt: now - 180000))
        ..emitProtocolMessage(_texts('sess.choice',
            title: 'Scelta', questions: const <SessionQuestion>[_question]))
        ..emitProtocolMessage(
            _texts('sess.old', title: 'Vecchia', lastMessage: 'Fatto.'));
      await settle(tester);
      return (container, hub);
    }

    List<String> main(ProviderContainer container) => container
        .read(totumProvider)
        .visible
        .map((session) => session.id)
        .toList();

    testWidgets('sta in elenco, secondo quando ha risposto',
        (tester) async {
      final (container, _) = await pumpReplied(tester);
      expect(main(container), <String>[
        'sess.choice',
        'sess.work',
        'sess.free',
        'sess.plain',
        'sess.silent',
      ]);
      expect(
        find.text('Ne vuoi un altro?'),
        findsOneWidget,
      );
      // Chi ha finito non ha pallino, e lo dice il lettore di schermo.
      expect(
        find.bySemanticsLabel(RegExp(itL10n.statusFinished)),
        findsNWidgets(3),
      );
      expect(find.text('Vecchia'), findsNothing);
      await closeHome(tester, container);
    });

    testWidgets('aperta sul telefono passa fra le altre, e ci resta',
        (tester) async {
      final records = FakeSecureRecords();
      final store = CustodyRepliesSeenStore(records: records);
      final (container, hub) = await pumpReplied(tester, store: store);
      // Le schede si sono appena sistemate: prima un tocco non vale.
      await tester.pump(listTapSettle);
      await tester.tap(find.text('Libera'));
      await settle(tester);
      expect(main(container), isNot(contains('sess.free')));
      expect(container.read(totumProvider).resting.map((s) => s.id),
          contains('sess.free'));
      // La custodia sa soltanto quale sessione e quando.
      final written = '${await records.read(repliesSeenRecordKey)}';
      expect(written, contains('sess.free'));
      expect(written, isNot(contains('Libera')));
      expect(written, isNot(contains('Ne vuoi')));
      expect(await store.load(), <String, int>{'sess.free': now - 60000});

      // Una risposta nuova torna in elenco.
      container.read(totumProvider.notifier).setSheet(null);
      hub.transport.emitProtocolMessage(_texts('sess.free',
          title: 'Libera', lastMessage: 'Ancora?', repliedAt: now));
      await settle(tester);
      expect(main(container), contains('sess.free'));
      await closeHome(tester, container);

      // Dopo un riavvio dell'app il segno vale ancora.
      final (again, _) = await pumpReplied(tester, store: store);
      expect(main(again), isNot(contains('sess.free')));
      await closeHome(tester, again);
    });

    testWidgets('dopo mezza giornata non è più una novità', (tester) async {
      final (container, _) = await pumpReplied(
        tester,
        clock: () => now + repliedFreshness.inMilliseconds,
      );
      expect(main(container), <String>['sess.choice', 'sess.work']);
      await closeHome(tester, container);
    });
  });

  testWidgets('un permesso da dare sul computer si dice, dopo la risposta',
      (tester) async {
    final hub = ScenarioHub(journal: <ProtocolMessage>[
      _session(
        'sess.1',
        ProtocolSessionState.approval,
        capabilities: const <String>['readStatus'],
      ),
    ]);
    final container = await _pump(tester, hub);
    hub.transport.emitProtocolMessage(
        _texts('sess.1', title: 'Prove', lastMessage: 'Risposta di prima'));
    await settle(tester);
    container.read(totumProvider.notifier).setSheet(const DetailSheet('sess.1'));
    await settle(tester);
    final asks = _inSheet('chiede un\'autorizzazione');
    expect(asks, findsOneWidget);
    expect(_inSheet('sul computer'), findsOneWidget);
    expect(
      tester.getTopLeft(asks).dy,
      greaterThan(tester.getTopLeft(_inSheet('Risposta di prima')).dy),
    );
    await closeHome(tester, container);
  });

  testWidgets('la cronologia non dà un\'ora agli eventi di prima',
      (tester) async {
    final hub = ScenarioHub(journal: <ProtocolMessage>[
      _session('sess.1', ProtocolSessionState.working),
    ]);
    final container = await _pump(tester, hub);
    // L'ora di un evento arrivato con l'elenco è quella della ricezione.
    expect(_only(container).timeline.single.atMs, isNull);
    hub.transport.publishStreamDocument(
        _session('sess.1', ProtocolSessionState.completed, revision: 2));
    await settle(tester);
    expect(_only(container).timeline.last.atMs, isNotNull);
    await closeHome(tester, container);
  });

  testWidgets('una richiesta scaduta manda al computer', (tester) async {
    final hub = ScenarioHub(journal: <ProtocolMessage>[
      _session('sess.1', ProtocolSessionState.approval),
    ]);
    final container = await _pump(tester, hub);
    container.read(totumProvider.notifier).setSheet(const DetailSheet('sess.1'));
    await settle(tester);
    expect(_inSheet('continua sul computer'), findsOneWidget);
    await closeHome(tester, container);
  });

  testWidgets('chi aspetta mostra il suo messaggio, e poi che lavora',
      (tester) async {
    RequestUpdateMessage input(RequestState state) => RequestUpdateMessage(
          envelope: Envelope(
            surface: ApiSurface.controller,
            version: ProtocolVersion.v1_0,
            id: 'event.req.${state.name}',
            type: 'requestUpdate',
          ),
          request: RequestDescriptor(
            requestId: 'req.1',
            sessionId: 'sess.1',
            kind: RequestKind.input,
            sessionRevision: 1,
            action: StructuredAction(
              description: 'Claude Code attende un input',
              digest: 'a' * 64,
            ),
            risk: RiskClass.low,
            riskBasis: RiskBasis.reported,
            reportedRisk: RiskClass.low,
          ),
          state: state,
          revision: 1,
        );
    final hub = ScenarioHub(journal: <ProtocolMessage>[
      _session('sess.1', ProtocolSessionState.completed),
      input(RequestState.pending),
    ]);
    final container = await _pump(tester, hub);
    hub.transport.emitProtocolMessage(
        _texts('sess.1', lastMessage: 'Sposto anche i vecchi documenti?'));
    await settle(tester);
    expect(_only(container).taskLabel(itL10n), 'Sposto anche i vecchi documenti?');
    hub.transport.publishStreamDocument(input(RequestState.applied));
    hub.transport.publishStreamDocument(
        _session('sess.1', ProtocolSessionState.working, revision: 2));
    await settle(tester);
    expect(_only(container).taskLabel(itL10n), itL10n.taskRunning);
    await closeHome(tester, container);
  });

  testWidgets('un esito incerto lascia la riga a chi si vede lavorare',
      (tester) async {
    Session session(Status status) => Session(
          id: 's',
          agent: AgentId.claude,
          device: 'mac',
          project: 'p',
          task: '',
          title: 'Titolo',
          timeline: const <TimelineItem>[],
          status: status,
          lastCommandNotice: CommandNotice(
            commandId: 'c',
            state: CommandState.outcomeUnknown,
            message: UserMessage((l10n) => l10n.messageOutcomeUnknownTitle),
            isUncertain: true,
          ),
        );
    expect(cardNotice(session(Status.completed)), isNotNull);
    expect(cardNotice(session(Status.working)), isNull);
  });

  testWidgets('senza rete lo dice anche il dettaglio', (tester) async {
    final hub = ScenarioHub(journal: <ProtocolMessage>[
      _session('sess.1', ProtocolSessionState.working),
    ]);
    final container = await _pump(tester, hub);
    container.read(totumProvider.notifier).setSheet(const DetailSheet('sess.1'));
    await settle(tester);
    expect(find.byKey(const Key('detail.connection')), findsNothing);
    // Un frame fuori misura: il telefono chiude il canale e ritenta.
    hub.transport.injectRawInboundChunk(<int>[255, 255, 255, 255]);
    await waitFor(
      tester,
      () => container.read(totumProvider).connectionState !=
          ConnectionLifecycleState.streaming,
      because: 'connessione caduta',
    );
    await tester.pump();
    expect(find.byKey(const Key('detail.connection')), findsOneWidget);
    await closeHome(tester, container);
  });

  group('l\'ora è quella dell\'agente', () {
    const now = 1796400000000;
    const hour = 3600000;

    Future<ProviderContainer> pumpError(
      WidgetTester tester, {
      required int? activeAt,
      RepliesSeenStore? store,
    }) async {
      final hub = ScenarioHub(journal: <ProtocolMessage>[
        _session('sess.err', ProtocolSessionState.error),
        _session('sess.work', ProtocolSessionState.working),
      ]);
      final container = await pumpHome(
        tester,
        transport: FixtureChannel(hub.transport),
        overrides: <Override>[
          commandClockProvider.overrideWithValue(() => now),
          if (store != null) repliesSeenStoreProvider.overrideWithValue(store),
        ],
      );
      hub.transport.emitProtocolMessage(
          _texts('sess.err', title: 'Rotta', activeAt: activeAt));
      await settle(tester);
      return container;
    }

    List<String> resting(ProviderContainer container) => container
        .read(totumProvider)
        .resting
        .map((session) => session.id)
        .toList();

    testWidgets('non quella in cui il telefono si è collegato', (tester) async {
      final container = await pumpError(tester, activeAt: now - 3 * hour);
      expect(
        find.descendant(
          of: find.byType(WorkStatusLine),
          matching: find.textContaining(itL10n.timeHoursAgo(3)),
        ),
        findsOneWidget,
      );
      expect(resting(container), isEmpty);
      await closeHome(tester, container);
    });

    test('fra gli errori prima l\'ultimo', () {
      Session failed(String id, int at) => Session(
            id: id,
            agent: AgentId.opencode,
            device: 'mac',
            project: 'p',
            task: '',
            timeline: const <TimelineItem>[],
            status: Status.error,
            movedAtMs: at,
          );
      final sorted = <Session>[failed('prima', 1), failed('dopo', 2)]
        ..sort(compareSessions);
      expect(sorted.map((s) => s.id), <String>['dopo', 'prima']);
    });

    testWidgets('un orologio avanti non promette il futuro', (tester) async {
      final container = await pumpError(tester, activeAt: now + hour);
      expect(
        container.read(totumProvider).sessions
            .firstWhere((s) => s.id == 'sess.err').updatedAtMs,
        now,
      );
      await closeHome(tester, container);
    });

    testWidgets('un errore di ieri non chiama più', (tester) async {
      final container = await pumpError(tester, activeAt: now - 13 * hour);
      expect(resting(container), <String>['sess.err']);
      expect(container.read(totumProvider).selectedId, 'sess.work');
      await closeHome(tester, container);
    });

    testWidgets('un errore già aperto non chiama più, ma resta in elenco',
        (tester) async {
      final container = await pumpError(
        tester,
        activeAt: now - hour,
        store: CustodyRepliesSeenStore(records: FakeSecureRecords()),
      );
      container
          .read(totumProvider.notifier)
          .setSheet(const DetailSheet('sess.err'));
      await settle(tester);
      container.read(totumProvider.notifier).setSheet(null);
      await settle(tester);
      expect(resting(container), isEmpty);
      expect(
        container.read(totumProvider).sessions.any((s) => s.needsPerson),
        isFalse,
      );
      await closeHome(tester, container);
    });
  });

  testWidgets('se il computer riparte la pagina aperta ritrova il suo lavoro',
      (tester) async {
    StreamDeliveryMessage live(SessionUpdateMessage update, int seq) =>
        StreamDeliveryMessage(
          envelope: Envelope(
            surface: ApiSurface.controller,
            version: ProtocolVersion.v1_0,
            id: 'd.$seq',
            type: 'streamDelivery',
          ),
          seq: seq,
          cursor: 'c$seq',
          message: update,
        );
    const failed = 1796399000000;
    final hub = ScenarioHub(journal: <ProtocolMessage>[
      _session('sess.before', ProtocolSessionState.error, execution: 'e.1'),
      _session('sess.other', ProtocolSessionState.working, execution: 'e.2'),
    ]);
    final container = await pumpHome(
      tester,
      transport: FixtureChannel(hub.transport),
      overrides: <Override>[
        commandClockProvider.overrideWithValue(() => failed + 1000),
      ],
    );
    hub.transport
        .emitProtocolMessage(_texts('sess.before', activeAt: failed));
    await settle(tester);
    container
        .read(totumProvider.notifier)
        .setSheet(const DetailSheet('sess.before'));
    await settle(tester);
    container
        .read(totumProvider.notifier)
        .updateDraft('sess.before', 'Una frase a metà');

    hub.transport.emitProtocolMessage(live(
      _session('sess.before', ProtocolSessionState.unknown,
          revision: 2, execution: 'e.1'),
      101,
    ));
    hub.transport.emitProtocolMessage(live(
      _session('sess.after', ProtocolSessionState.error, execution: 'e.1'),
      102,
    ));
    hub.transport.emitProtocolMessage(_texts('sess.after', activeAt: failed));
    await settle(tester);
    final state = container.read(totumProvider);
    expect(state.sheet, isA<DetailSheet>().having((s) => s.id, 'id', 'sess.after'));
    expect(state.selectedId, 'sess.after');
    expect(state.drafts, <String, String>{'sess.after': 'Una frase a metà'});
    expect(find.byKey(const Key('detail.missing')), findsNothing);
    // Già visto: non chiama un'altra volta.
    expect(
      state.sessions.firstWhere((s) => s.id == 'sess.after').needsPerson,
      isFalse,
    );
    await closeHome(tester, container);
  });

  testWidgets('le sessioni senza processo vivo spariscono dall\'elenco',
      (tester) async {
    var now = 1796400000000;
    final hub = ScenarioHub(journal: <ProtocolMessage>[
      _session('sess.live', ProtocolSessionState.working, execution: 'e.1'),
      // La stessa esecuzione, di prima che il computer ripartisse.
      _session('sess.twin', ProtocolSessionState.unknown, execution: 'e.1'),
      _session('sess.lost', ProtocolSessionState.unknown),
      _session('sess.mute', ProtocolSessionState.unknown),
      _session('sess.off', ProtocolSessionState.offline),
      _session('sess.ended', ProtocolSessionState.completed,
          ended: CompletionReason.completed),
      _session('sess.idle', ProtocolSessionState.completed),
    ]);
    final container = await pumpHome(
      tester,
      transport: FixtureChannel(hub.transport),
      overrides: <Override>[commandClockProvider.overrideWithValue(() => now)],
    );
    Set<String> shown() =>
        container.read(totumProvider).sessions.map((s) => s.id).toSet();
    // Una ignota resta un momento: il computer potrebbe riconoscerla.
    expect(shown(), <String>{'sess.live', 'sess.lost', 'sess.idle', 'sess.mute'});
    // Lo stato non si sa, ma un processo vivo ne manda i testi: resta.
    hub.transport.emitProtocolMessage(_texts('sess.mute', activity: _activity));
    await settle(tester);
    now += unknownGrace.inMilliseconds;
    await tester.pump(unknownGrace);
    expect(shown(), <String>{'sess.live', 'sess.idle', 'sess.mute'});

    // Finita mentre la si guarda, resta il tempo di accorgersene.
    hub.transport.emitProtocolMessage(
      StreamDeliveryMessage(
        envelope: const Envelope(
          surface: ApiSurface.controller,
          version: ProtocolVersion.v1_0,
          id: 'hub.delivery.1',
          type: 'streamDelivery',
        ),
        seq: 100,
        cursor: 'cursore.2',
        message: _session('sess.live', ProtocolSessionState.completed,
            revision: 2, ended: CompletionReason.completed),
      ),
    );
    await settle(tester);
    expect(shown(), contains('sess.live'));
    now += goneFromListAfter.inMilliseconds;
    await tester.pump(goneFromListAfter);
    expect(shown(), <String>{'sess.idle', 'sess.mute'});
    await closeHome(tester, container);
  });

  testWidgets('se la sessione non aspetta una risposta non c\'è dove scrivere, e dice perché',
      (tester) async {
    final hub = ScenarioHub(journal: <ProtocolMessage>[
      _session('sess.1', ProtocolSessionState.working),
    ]);
    final container = await _pump(tester, hub);
    container.read(totumProvider.notifier).setSheet(const DetailSheet('sess.1'));
    await settle(tester);
    expect(workKey('reply'), findsNothing);
    expect(workKey('mic'), findsNothing);
    expect(workKey('wait'), findsOneWidget);
    await closeHome(tester, container);
  });

  testWidgets('l\'avviso di elenco ricaricato se ne va da solo', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          locale: const Locale('it'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: ThemeData(extensions: const <ThemeExtension<dynamic>>[TotumColors.dark]),
          home: const Scaffold(
            body: ResyncNotice(reason: ResyncReason.invalidCursor),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(find.text(itL10n.resyncComputerRestarted), findsOneWidget);
    await tester.pump(resyncNoticeDuration);
    expect(find.text(itL10n.resyncComputerRestarted), findsNothing);
  });
}
