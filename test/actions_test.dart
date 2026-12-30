// Agire dal telefono (AD-079): rispondere a una domanda, dare un'istruzione,
// interrompere. Ogni comando parte da un tocco con il testo in vista, o
// da una conferma per chi l'ha scelta, e soltanto su ciò che la persona aveva
// davanti.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:totum_flutter/models/models.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/state/send_confirmation.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/widgets/stable_tap.dart' show tapSettle;

import 'package:totum_flutter/widgets/work_page.dart' show WorkAsks;

import 'support/home_harness.dart';
import 'support/scene.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  group('contratto', () {
    test('una domanda dice se accetta testo e a quale richiesta risponde', () {
      const text = SessionText(
        sessionId: 's',
        questions: <SessionQuestion>[libraryQuestion],
        questionRequestId: 'r',
      );
      final back = SessionText.fromJson(text.toJson());
      expect(back, text);
      expect(back.questions.single.freeAnswer, isTrue);
      expect(back.questionRequestId, 'r');
    });

    test('i comandi nuovi si leggono e si riscrivono', () {
      for (final command in <CommandBody>[
        const AnswerCommand(
          requestId: 'r',
          requestRevision: 2,
          actionDigest: sceneDigest,
          confirmed: true,
          answers: <QuestionAnswer>[
            QuestionAnswer(options: <int>[1]),
            QuestionAnswer(options: <int>[0, 1], text: 'e altro'),
          ],
        ),
        const InstructCommand(text: 'Continua', confirmed: true),
        const StopCommand(confirmed: true),
        const StopCommand(),
        const WithdrawCommand(),
        const LeaveUnansweredCommand(sessionRevision: 7),
        const AwaitAnswerCommand(),
        const SetAutonomyCommand(autonomy: Autonomy.plans, confirmed: true),
      ]) {
        expect(CommandBody.fromJson(command.toJson()), command);
      }
    });

    test('una risposta vuota o con una scelta ripetuta non parte', () {
      for (final answers in <List<QuestionAnswer>>[
        const <QuestionAnswer>[],
        const <QuestionAnswer>[QuestionAnswer()],
        const <QuestionAnswer>[
          QuestionAnswer(options: <int>[1, 1]),
        ],
        const <QuestionAnswer>[
          QuestionAnswer(options: <int>[maxQuestionOptions]),
        ],
      ]) {
        expect(
          () => AnswerCommand(
            requestId: 'r',
            requestRevision: 1,
            actionDigest: sceneDigest,
            confirmed: true,
            answers: answers,
          ).toJson(),
          throwsA(isA<ProtocolDecodeException>()),
        );
      }
    });
  });

  group('una domanda', () {
    testWidgets('scrivere un\'altra risposta toglie la scelta', (
      tester,
    ) async {
      final scene = await Scene.open(tester);
      await scene.ask(const <SessionQuestion>[libraryQuestion, testsQuestion]);
      await scene.openDetail();
      await scene.tap(scene.option(0, 0));
      await tester.enterText(scene.free(0), 'Temporal');
      await settle(tester);
      await scene.tap(scene.option(1, 0));
      await scene.send();
      expect(scene.sent['answers'], <Object?>[
        <String, Object?>{'text': 'Temporal'},
        <String, Object?>{
          'options': <int>[0],
        },
      ]);
      await scene.close();
    });

    testWidgets('di più domande si risponde a tutte', (tester) async {
      final scene = await Scene.open(tester);
      await scene.ask(const <SessionQuestion>[libraryQuestion, testsQuestion]);
      await scene.openDetail();
      await scene.tap(scene.option(0, 1));
      await scene.send();
      expect(find.text('Rispondi prima a tutte le domande.'), findsOneWidget);
      expect(scene.channel.commands, isEmpty);
      expect(scene.free(1), findsNothing);
      await scene.tap(scene.option(1, 1));
      await scene.tap(scene.option(1, 0));
      await scene.send();
      expect(scene.sent['answers'], <Object?>[
        <String, Object?>{
          'options': <int>[1],
        },
        <String, Object?>{
          'options': <int>[0, 1],
        },
      ]);
      await scene.close();
    });

    testWidgets('una scelta non passa alla domanda che ne prende il posto', (
      tester,
    ) async {
      final scene = await Scene.open(tester, confirm: SendConfirmation.all);
      await scene.ask(const <SessionQuestion>[libraryQuestion]);
      await scene.openDetail();
      await scene.tap(scene.option(0, 1));
      expect(scene.sheet, isA<ConfirmSheet>());
      // Sul computer hanno già risposto, e l'agente ne ha fatta un'altra.
      scene.hub.publishRequest(
        RequestUpdateMessage(
          envelope: sceneEnvelope(ProtocolMessageType.requestUpdate),
          request: const RequestDescriptor(
            requestId: sceneRequest,
            sessionId: sceneId,
            sessionRevision: 1,
            kind: RequestKind.input,
            action: StructuredAction(description: 'x', digest: sceneDigest),
            risk: RiskClass.high,
            riskBasis: RiskBasis.absent,
          ),
          state: RequestState.applied,
          revision: 1,
        ),
      );
      await scene.ask(const <SessionQuestion>[libraryQuestion], request: 'req.altra');
      expect(find.byKey(const Key('confirm.gone')), findsOneWidget);
      expect(find.byKey(const Key('confirm.hold')), findsNothing);
      await scene.openDetail();
      // Il testo era per l'altra domanda: qui il campo è vuoto e non si manda.
      expect(find.byKey(const Key('detail.send')), findsNothing);
      expect(
        tester
            .widget<TextField>(
              find.descendant(
                of: find.byKey(const Key('detail.reply')),
                matching: find.byType(TextField),
              ),
            )
            .controller!
            .text,
        isEmpty,
      );
      expect(scene.channel.commands, isEmpty);
      await scene.close();
    });

    testWidgets('senza risposta libera non c\'è dove scrivere o dettare', (
      tester,
    ) async {
      final scene = await Scene.open(tester);
      await scene.ask(const <SessionQuestion>[testsQuestion]);
      await scene.openDetail();
      expect(find.byType(TextField), findsNothing);
      expect(find.byKey(const Key('detail.mic')), findsNothing);
      await scene.close();
    });

    testWidgets('da rispondere sul computer si legge e basta', (tester) async {
      final scene = await Scene.open(tester);
      await scene.ask(const <SessionQuestion>[libraryQuestion], answerable: false);
      await scene.openDetail();
      expect(find.text('Luxon'), findsOneWidget);
      expect(scene.option(0, 1), findsNothing);
      expect(find.byKey(const Key('detail.send')), findsNothing);
      await scene.close();
    });

  });

  group('un\'istruzione', () {
    testWidgets('si scrive a una sessione ferma, si rilegge e si invia', (
      tester,
    ) async {
      final scene = await Scene.open(tester, confirm: SendConfirmation.all);
      await scene.openDetail();
      await tester.enterText(
        find.byKey(const Key('detail.reply')),
        'Aggiungi i test',
      );
      await settle(tester);
      await scene.send();
      expect(scene.channel.commands, isEmpty);
      expect(find.text('Aggiungi i test').hitTestable(), findsOneWidget);
      await scene.confirm();
      expect(scene.sent, <String, Object?>{
        'kind': 'instruct',
        'text': 'Aggiungi i test',
        'confirmed': true,
      });
      expect(scene.container.read(totumProvider).drafts, isEmpty);
      await scene.close();
    });

    testWidgets('non diventa la risposta a una domanda arrivata intanto', (
      tester,
    ) async {
      final scene = await Scene.open(tester, confirm: SendConfirmation.all);
      await scene.openDetail();
      await tester.enterText(
        find.byKey(const Key('detail.reply')),
        'Aggiungi i test',
      );
      await settle(tester);
      await scene.send();
      await scene.ask(const <SessionQuestion>[libraryQuestion]);
      expect(find.byKey(const Key('confirm.gone')), findsOneWidget);
      await scene.openDetail();
      expect(find.text('Aggiungi i test'), findsNothing);
      expect(scene.channel.commands, isEmpty);
      await scene.close();
    });

    testWidgets('dove lo strumento non lo permette, il perché sta in una riga',
        (tester) async {
      final scene = await Scene.open(tester, acts: const <String>[]);
      await scene.openDetail();
      expect(find.byKey(const Key('detail.reply')), findsNothing);
      expect(find.byKey(const Key('detail.wait')), findsOneWidget);
      await scene.close();
    });
  });

  testWidgets('dopo un invio si vede ciò che si è scritto, e ciò che segue', (
    tester,
  ) async {
    final scene = await Scene.open(tester);
    scene.hub.transport.emitProtocolMessage(
      SessionTextsMessage(
        envelope: sceneEnvelope(ProtocolMessageType.sessionTexts),
        sessions: <SessionText>[
          SessionText(
            sessionId: sceneId,
            lastMessage: List<String>.filled(80, 'Una riga lunga').join('\n\n'),
          ),
        ],
      ),
    );
    await settle(tester);
    // Una risposta finita si legge dall'inizio.
    await scene.openDetail();
    await tester.enterText(find.byKey(const Key('detail.reply')), 'E le prove?');
    await settle(tester);
    await scene.send();
    await settle(tester);
    expect(find.text('E le prove?').hitTestable(), findsOneWidget);

    await scene.ask(const <SessionQuestion>[libraryQuestion]);
    expect(find.text(libraryQuestion.text).hitTestable(), findsOneWidget);
    await scene.close();
  });

  testWidgets('«Ferma» vale anche se la pagina si è appena mossa', (
    tester,
  ) async {
    final scene = await Scene.open(tester, state: ProtocolSessionState.working);
    await scene.openDetail();
    await tester.pump(tapSettle);
    // Ciò che l'agente fa cambia di continuo, e sposta il tasto.
    scene.hub.transport.emitProtocolMessage(
      SessionTextsMessage(
        envelope: sceneEnvelope(ProtocolMessageType.sessionTexts),
        sessions: <SessionText>[
          SessionText(
            sessionId: sceneId,
            lastMessage: List<String>.filled(3, 'Una riga').join('\n\n'),
          ),
        ],
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));
    await tester.tap(find.byKey(const Key('detail.stop')));
    await settle(tester);
    expect(find.byKey(const Key('confirm.hold')), findsOneWidget);
    await scene.close();
  });

  testWidgets('di un permesso si vede prima che cosa si approva', (
    tester,
  ) async {
    final scene = await Scene.open(tester, size: const Size(316, 349));
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await scene.session(ProtocolSessionState.approval);
    scene.hub.publishRequest(
      RequestUpdateMessage(
        envelope: sceneEnvelope(ProtocolMessageType.requestUpdate),
        request: const RequestDescriptor(
          requestId: sceneRequest,
          sessionId: sceneId,
          sessionRevision: 1,
          kind: RequestKind.approval,
          action: StructuredAction(
            description: 'Bash: npm test -- --coverage',
            digest: sceneDigest,
          ),
          risk: RiskClass.high,
          riskBasis: RiskBasis.absent,
        ),
        state: RequestState.pending,
        revision: 1,
      ),
    );
    await settle(tester);
    scene.hub.transport.emitProtocolMessage(
      SessionTextsMessage(
        envelope: sceneEnvelope(ProtocolMessageType.sessionTexts),
        sessions: <SessionText>[
          SessionText(
            sessionId: sceneId,
            lastMessage: List<String>.filled(20, 'Una riga lunga').join('\n\n'),
          ),
        ],
      ),
    );
    await settle(tester);
    await scene.openDetail();
    // Il titolo del riquadro sta sotto la testata, non sopra il bordo.
    final page = find.ancestor(
      of: find.byType(WorkAsks),
      matching: find.byType(CustomScrollView),
    );
    expect(
      tester.getTopLeft(find.byType(WorkAsks)).dy,
      greaterThanOrEqualTo(tester.getTopLeft(page).dy),
    );
    await scene.close();
  });

  testWidgets('dove la finestra non si aggiorna da sola, lo dice', (
    tester,
  ) async {
    const text = SessionText(sessionId: 's', reopenToSee: true);
    expect(SessionText.fromJson(text.toJson()), text);
    final scene = await Scene.open(tester);
    await scene.openDetail();
    expect(find.byKey(const Key('detail.reopen')), findsNothing);
    await scene.openElsewhere();
    expect(
      find.text(
        'Se questa chat è aperta sul computer, riaprila lì per vedere ciò che '
        'scrivi da qui.',
      ),
      findsOneWidget,
    );
    await scene.close();
  });

  group('un suggerimento', () {
    const later = 'Disponibile quando OpenCode finisce la prossima risposta.';

    CommandReceiptBody dispatched(String id) =>
        CommandReceiptBody(commandId: id, state: CommandState.dispatched);

    test('se è atteso e quanto l\'agente fa da solo si leggono dal computer', () {
      for (final autonomy in <Autonomy?>[null, ...Autonomy.values]) {
        final text = SessionText(
          sessionId: 's',
          suggestion: SuggestionStatus(ready: true, autonomy: autonomy),
        );
        expect(SessionText.fromJson(text.toJson()), text);
      }
      // Un grado che questa versione non conosce non passa sotto silenzio.
      final unknown = SessionText.fromJson(const <String, Object?>{
        'sessionId': 's',
        'suggestion': <String, Object?>{'ready': true, 'autonomy': 'nuovo'},
      });
      expect(unknown.suggestion!.autonomy, Autonomy.automatic);
    });

    testWidgets('rifiutato mentre lavora, lo dice; da ferma il motivo è un '
        'altro', (tester) async {
      final scene = await Scene.open(
        tester,
        state: ProtocolSessionState.working,
      );
      CommandReceiptBody refused(String id) => CommandReceiptBody(
            commandId: id,
            state: CommandState.rejected,
            error: const ProtocolError(
              code: ProtocolErrorCode.targetUnavailable,
              retryable: false,
            ),
          );
      scene.hub.transport.nextActionReceipt = refused;
      await scene.suggest('Usa SQLite');
      expect(
        scene.notice,
        'OpenCode sta ancora lavorando: il messaggio non è partito. '
        'Rimandalo quando ha finito, oppure interrompilo.',
      );

      await scene.session(ProtocolSessionState.completed);
      scene.hub.transport.nextActionReceipt = refused;
      await scene.suggest('Usa SQLite');
      expect(scene.notice, startsWith('Sessione o richiesta non raggiungibili'));
      await scene.close();
    });

    testWidgets('se un messaggio attende già, lo dice e il testo resta', (
      tester,
    ) async {
      for (final state in [
        ProtocolSessionState.working,
        ProtocolSessionState.completed,
      ]) {
        final scene = await Scene.open(tester, state: state);
        scene.hub.transport.nextActionReceipt = (id) => CommandReceiptBody(
          commandId: id,
          state: CommandState.rejected,
          error: const ProtocolError(
            code: ProtocolErrorCode.targetUnavailable,
            retryable: true,
            detail: 'another message is already waiting',
          ),
        );
        await scene.suggest('Usa SQLite');
        expect(scene.notice, 'Un messaggio è già in attesa');
        final drafts = scene.container.read(totumProvider).drafts;
        expect(drafts.values, contains('Usa SQLite'));
        await scene.close();
      }
    });

    testWidgets('parte soltanto dopo averlo riletto, con l\'avviso accanto', (
      tester,
    ) async {
      final scene = await Scene.open(tester, confirm: SendConfirmation.all);
      await scene.suggestion(true, autonomy: Autonomy.automatic);
      await scene.openDetail();
      expect(find.text('Suggerisci a OpenCode'), findsOneWidget);
      expect(find.byKey(const Key('detail.autonomy')), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('detail.reply')),
        'Aggiungi i test',
      );
      await settle(tester);
      await scene.send();
      expect(scene.channel.commands, isEmpty);
      expect(find.text('Aggiungi i test').hitTestable(), findsOneWidget);
      expect(
        find.textContaining('era in modalità automatica').hitTestable(),
        findsOneWidget,
      );
      expect(find.textContaining('non come un permesso'), findsOneWidget);
      await scene.confirm();
      expect(scene.sent['kind'], 'instruct');
      expect(scene.notice, 'Ripreso da OpenCode');
      await scene.close();
    });

    testWidgets('chi chiede prima di agire non porta avvisi', (tester) async {
      final scene = await Scene.open(tester);
      await scene.suggestion(true);
      await scene.openDetail();
      expect(find.byKey(const Key('detail.autonomy')), findsNothing);
      await scene.close();
    });

    testWidgets('se nessuno lo attende non si scrive, e si legge quando', (
      tester,
    ) async {
      final scene = await Scene.open(tester);
      await scene.suggestion(false);
      await scene.openDetail();
      expect(find.byKey(const Key('detail.reply')), findsNothing);
      expect(find.text(later), findsOneWidget);
      await scene.close();
    });

    testWidgets('con una domanda o un permesso aperti dice che cosa fare', (
      tester,
    ) async {
      final scene = await Scene.open(tester);
      await scene.suggestion(
        true,
        questions: const <SessionQuestion>[libraryQuestion],
      );
      await scene.openDetail();
      expect(find.byKey(const Key('detail.reply')), findsNothing);
      expect(find.text(later), findsNothing);
      expect(find.textContaining('Rispondi sul computer'), findsWidgets);
      await scene.suggestion(false);
      await scene.session(ProtocolSessionState.approval);
      expect(find.byKey(const Key('detail.reply')), findsNothing);
      expect(find.text(later), findsNothing);
      await scene.close();
    });

    testWidgets('se intanto riparte dal computer non si manda', (tester) async {
      final scene = await Scene.open(tester, confirm: SendConfirmation.all);
      await scene.suggestion(true);
      await scene.openDetail();
      await tester.enterText(find.byKey(const Key('detail.reply')), 'Riparti');
      await settle(tester);
      await scene.send();
      await scene.suggestion(false);
      final gone = find.byKey(const Key('confirm.gone'));
      Finder reason(String text) => find.descendant(
            of: gone,
            matching: find.textContaining(text),
          );
      // Non c'è una richiesta da rileggere: si dice quando si potrà.
      expect(reason('Disponibile quando OpenCode finisce'), findsOneWidget);
      expect(scene.channel.commands, isEmpty);
      await scene.close();
    });

    testWidgets('una sessione sparita mentre la si legge non lascia il vuoto', (
      tester,
    ) async {
      final scene = await Scene.open(tester);
      scene.container
          .read(totumProvider.notifier)
          .setSheet(const DetailSheet('session.sparita'));
      await settle(tester);
      expect(find.byKey(const Key('detail.missing')), findsOneWidget);
      expect(find.textContaining('Totum non vede più'), findsOneWidget);
      await scene.tap(find.byKey(const Key('detail.missing.close')));
      expect(scene.sheet, isNull);
      await scene.close();
    });

    testWidgets('a sessione chiusa non promette una prossima risposta', (
      tester,
    ) async {
      final scene = await Scene.open(tester);
      await scene.suggestion(true, autonomy: Autonomy.edits);
      await scene.openDetail();
      expect(find.byKey(const Key('detail.autonomy')), findsOneWidget);
      await scene.suggestion(false, autonomy: Autonomy.edits);
      for (final state in <ProtocolSessionState>[
        ProtocolSessionState.unknown,
        ProtocolSessionState.offline,
      ]) {
        await scene.session(state);
        expect(
          find.textContaining('Totum non vede più questa sessione'),
          findsOneWidget,
        );
        expect(find.byKey(const Key('detail.autonomy')), findsNothing);
      }
      await scene.close();
    });

    testWidgets('partito, non se ne manda un altro finché non si sa com\'è '
        'andata', (tester) async {
      final scene = await Scene.open(tester);
      await scene.suggestion(true);
      scene.hub.transport.nextActionReceipt = dispatched;
      await scene.suggest('Riparti');
      expect(scene.notice, 'Suggerimento inviato');
      await scene.openDetail();
      expect(find.byKey(const Key('detail.reply')), findsNothing);
      expect(
        find.text('Il suggerimento è partito: aspetto che OpenCode lo riprenda.'),
        findsOneWidget,
      );
      final id = scene.only.lastCommandNotice!.commandId;
      scene.hub.transport.settleAction(
        CommandReceiptBody(
          commandId: id,
          state: CommandState.failed,
          outcome: const OperationFailed(
            error: ProtocolError(
              code: ProtocolErrorCode.targetUnavailable,
              retryable: false,
            ),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 3));
      await settle(tester);
      expect(scene.notice, startsWith('Suggerimento non consegnato'));
      expect(find.byKey(const Key('detail.reply')), findsOneWidget);
      await scene.close();
    });

    testWidgets('se la ripresa non è provata lo dice', (tester) async {
      final scene = await Scene.open(tester);
      await scene.suggestion(true);
      scene.hub.transport.nextActionReceipt = (id) => CommandReceiptBody(
            commandId: id,
            state: CommandState.outcomeUnknown,
            outcome: const OperationOutcomeUnknown(
              reason: UnknownOutcomeReason.runtimeUnobservable,
            ),
          );
      await scene.suggest('Riparti');
      expect(scene.notice, startsWith('Inviato, ma non so se'));
      expect(scene.only.lastCommandNotice!.isUncertain, isTrue);
      await scene.close();
    });

    testWidgets('senza più notizie smette di aspettare', (tester) async {
      final scene = await Scene.open(tester);
      await scene.suggestion(true);
      scene.hub.transport.nextActionReceipt = dispatched;
      await scene.suggest('Riparti');
      await tester.pump(const Duration(seconds: 40));
      await settle(tester);
      expect(scene.notice, startsWith('Inviato, ma non so se'));
      expect(scene.hub.transport.lookups.length, inInclusiveRange(3, 20));
      await scene.close();
    });

    testWidgets('caduta la rete non riparte da solo', (tester) async {
      final scene = await Scene.open(tester);
      await scene.suggestion(true);
      scene.channel.dropsCommands = true;
      await scene.suggest('Riparti');
      expect(scene.notice, startsWith('Inviato, ma non so se'));
      scene.channel.dropsCommands = false;
      // Il ciclo di lettura riaperto vive nella zona vera.
      await tester.runAsync(() async {
        await scene.container.read(totumProvider.notifier).reconnect();
        await pumpEventQueue();
      });
      await settle(tester);
      expect(scene.channel.commands, hasLength(1));
      expect(scene.notice, startsWith('Suggerimento non consegnato'));
      await scene.close();
    });
  });

  group('un messaggio in attesa', () {
    final row = find.byKey(const Key('detail.queued'));
    final undo = find.byKey(const Key('detail.withdraw'));

    testWidgets('si vede, è uno solo, e annullato torna nel campo', (
      tester,
    ) async {
      final scene = await Scene.open(
        tester,
        state: ProtocolSessionState.working,
      );
      await scene.queued(null);
      await scene.suggest('Poi le prove');
      expect(scene.sent['kind'], 'instruct');
      await scene.queued(QueuedInstruction.waiting);
      expect(row, findsOneWidget);
      expect(find.text('Poi le prove'), findsOneWidget);
      expect(find.byKey(const Key('detail.reply')), findsNothing);
      expect(scene.only.canReply, isFalse);

      await tester.pump(tapSettle);
      await scene.tap(undo);
      final commands = scene.channel.commands;
      expect(commands.last['command'], <String, Object?>{'kind': 'withdraw'});
      await scene.queued(null);
      expect(row, findsNothing);
      final field = tester.widget<EditableText>(find.byType(EditableText));
      expect(field.controller.text, 'Poi le prove');
      expect(find.byKey(const Key('detail.mine')), findsNothing);
      await scene.close();
    });

    testWidgets('se l\'agente l\'ha già preso non è un errore', (tester) async {
      final scene = await Scene.open(
        tester,
        state: ProtocolSessionState.working,
      );
      await scene.queued(null);
      await scene.suggest('Poi le prove');
      await scene.queued(QueuedInstruction.waiting);
      scene.hub.transport.nextActionReceipt = (id) => CommandReceiptBody(
        commandId: id,
        state: CommandState.failed,
        outcome: const OperationFailed(
          error: ProtocolError(
            code: ProtocolErrorCode.alreadyResolved,
            retryable: false,
          ),
        ),
      );
      await tester.pump(tapSettle);
      await scene.tap(undo);
      expect(scene.notice, 'Troppo tardi: OpenCode lo ha già preso.');
      expect(scene.only.lastCommandNotice!.isError, isFalse);
      expect(find.text('Poi le prove'), findsOneWidget);
      await scene.close();
    });

    testWidgets('se il computer lo rifiuta, il testo resta della persona', (
      tester,
    ) async {
      final scene = await Scene.open(
        tester,
        state: ProtocolSessionState.working,
      );
      await scene.queued(null);
      // Un altro telefono ne ha già uno in attesa, e qui non si sapeva.
      scene.hub.transport.nextActionReceipt = (id) => CommandReceiptBody(
        commandId: id,
        state: CommandState.rejected,
        error: const ProtocolError(
          code: ProtocolErrorCode.targetUnavailable,
          retryable: false,
        ),
      );
      await scene.suggest('Poi le prove');
      expect(scene.sent['kind'], 'instruct');
      expect(scene.only.lastCommandNotice!.isError, isTrue);
      await scene.queued(QueuedInstruction.waiting);
      expect(find.byKey(const Key('detail.reply')), findsNothing);
      await scene.queued(null);
      final field = tester.widget<EditableText>(find.byType(EditableText));
      expect(field.controller.text, 'Poi le prove');
      expect(find.byKey(const Key('detail.mine')), findsNothing);
      await scene.close();
    });

    testWidgets('mentre attende non si cambia quanto fa da solo', (
      tester,
    ) async {
      final scene = await Scene.open(
        tester,
        state: ProtocolSessionState.working,
        acts: const <String>['instruct', 'queueInstructions', 'setAutonomy'],
      );
      await scene.queued(null);
      expect(scene.only.canSetAutonomy, isTrue);
      await scene.queued(QueuedInstruction.waiting);
      expect(scene.only.canSetAutonomy, isFalse);
      await scene.close();
    });

    testWidgets('se è fermo e non si sa perché, manda a vedere sul computer', (
      tester,
    ) async {
      final scene = await Scene.open(
        tester,
        state: ProtocolSessionState.working,
      );
      const words = 'Forse aspetta una tua risposta sul computer';
      await scene.texts(
        const SessionText(sessionId: sceneId, mayNeedYou: true),
      );
      expect(find.text(words), findsOneWidget);
      // Non è una richiesta.
      expect(needsYou(scene.only.status), isFalse);
      await scene.openDetail();
      expect(find.byKey(const Key('detail.may-need-you')), findsOneWidget);
      await scene.texts(const SessionText(sessionId: sceneId));
      expect(find.text(words), findsNothing);
      await scene.close();
    });

    testWidgets('se il lavoro si ferma prima, lo dice', (tester) async {
      final scene = await Scene.open(tester, state: ProtocolSessionState.paused);
      await scene.queued(QueuedInstruction.lost);
      await scene.openDetail();
      expect(row, findsOneWidget);
      expect(undo, findsNothing);
      expect(scene.only.canReply, isTrue);
      await scene.close();
    });

    testWidgets('il testo che non è partito si riprende, anche con una bozza', (
      tester,
    ) async {
      const recover = Key('detail.recover');
      final scene = await Scene.open(
        tester,
        state: ProtocolSessionState.working,
      );
      await scene.queued(null);
      await scene.suggest('Poi le prove');
      await scene.queued(QueuedInstruction.waiting);
      expect(find.byKey(recover), findsNothing);
      await scene.queued(QueuedInstruction.lost);
      await tester.enterText(find.byType(EditableText), 'Intanto');
      await tester.pump(tapSettle);
      await scene.tap(find.byKey(recover));
      final field = tester.widget<EditableText>(find.byType(EditableText));
      expect(field.controller.text, 'Intanto\nPoi le prove');
      expect(find.byKey(recover), findsNothing);
      await scene.close();
    });

    testWidgets('dove non si può annullare il tasto non c\'è', (tester) async {
      final scene = await Scene.open(
        tester,
        state: ProtocolSessionState.working,
        acts: const <String>['instruct', 'queueInstructions'],
      );
      await scene.queued(QueuedInstruction.waiting);
      await scene.openDetail();
      expect(row, findsOneWidget);
      expect(undo, findsNothing);
      await scene.close();
    });
  });

  group('interrompere', () {
    testWidgets('è un tasto a parte, e chiede conferma', (tester) async {
      final scene = await Scene.open(
        tester,
        state: ProtocolSessionState.working,
      );
      await scene.openDetail();
      await scene.tap(find.byKey(const Key('detail.stop')));
      expect(scene.channel.commands, isEmpty);
      await scene.confirm();
      expect(scene.sent, <String, Object?>{'kind': 'stop', 'confirmed': true});
      await scene.close();
    });

    testWidgets('se intanto ha finito non parte nulla', (tester) async {
      final scene = await Scene.open(
        tester,
        state: ProtocolSessionState.working,
      );
      await scene.openDetail();
      await scene.tap(find.byKey(const Key('detail.stop')));
      await scene.session(ProtocolSessionState.completed);
      expect(
        find.descendant(
          of: find.byKey(const Key('confirm.gone')),
          matching: find.textContaining('nulla da interrompere'),
        ),
        findsOneWidget,
      );
      expect(scene.channel.commands, isEmpty);
      await scene.close();
    });

    testWidgets('chi si è fermato resta in elenco, per dirgli che fare', (
      tester,
    ) async {
      final scene = await Scene.open(
        tester,
        state: ProtocolSessionState.working,
      );
      await scene.openDetail();
      await scene.tap(find.byKey(const Key('detail.stop')));
      await scene.confirm();
      await scene.session(ProtocolSessionState.paused);
      expect(scene.only.status, Status.paused);
      expect(isResting(scene.only), isFalse);
      await scene.close();
    });

    testWidgets('una richiesta nuova toglie l\'esito di prima', (tester) async {
      final scene = await Scene.open(tester);
      await scene.openDetail();
      await tester.enterText(find.byKey(const Key('detail.reply')), 'Riparti');
      await settle(tester);
      await scene.send();
      expect(scene.only.lastCommandNotice, isNotNull);
      await scene.ask(const <SessionQuestion>[libraryQuestion]);
      expect(scene.only.lastCommandNotice, isNull);
      await scene.close();
    });

    testWidgets('non c\'è dove lo strumento non lo permette, né a lavoro fermo',
        (tester) async {
      final scene = await Scene.open(tester);
      await scene.openDetail();
      expect(find.byKey(const Key('detail.stop')), findsNothing);
      await scene.session(
        ProtocolSessionState.working,
        acts: const <String>['instruct'],
      );
      expect(find.byKey(const Key('detail.stop')), findsNothing);
      await scene.close();
    });
  });
}
