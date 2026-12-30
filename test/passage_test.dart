// Una chat aperta sul computer che passa a Totum (AD-099) e i lavori che un turno finito lascia in corso
// (AD-096): che cosa si vede, e che cosa parte.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:totum_flutter/logic/work_filter.dart';
import 'package:totum_flutter/models/models.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/state/app_settings.dart';
import 'package:totum_flutter/state/other_app.dart';
import 'package:totum_flutter/state/totum_store.dart';

import 'support/home_harness.dart' show MobileMode, modeWindows;
import 'support/language_harness.dart';
import 'support/scene.dart';

const Key field = Key('detail.reply');
const Key pass = Key('detail.send');

/// Il tasto è sempre lo stesso: che cosa fa lo dice al lettore di schermo.
Finder says(String label) => find.bySemanticsLabel(label);
const Key passes = Key('detail.passage');
const List<String> windowActs = <String>['takeOver', 'withdrawInstruction'];

const SessionQuestion nextStep = SessionQuestion(
  text: 'Come procedo?',
  options: <QuestionOption>[
    QuestionOption(label: 'Scrivi le prove'),
    QuestionOption(label: 'Fai il commit'),
  ],
);

SessionText window({
  Passage? passage = Passage.ready,
  QueuedInstruction? queued,
  QueuedFor? queuedFor,
  SessionQuestion? next,
  SessionBackground? background,
  bool? linked,
  SessionAutonomy? autonomy,
}) => SessionText(
  sessionId: sceneId,
  title: 'Sistemare le date',
  lastMessage: 'Ho finito la prima parte.',
  passage: passage,
  linked: linked,
  autonomy: autonomy,
  queued: queued,
  queuedFor: queuedFor,
  nextStep: next,
  background: background,
);

SessionText left(SessionBackground? background, {int? repliedAt}) =>
    SessionText(
      sessionId: sceneId,
      title: 'Sistemare le date',
      lastMessage: 'Lancio le prove.',
      repliedAtUnixMs: repliedAt ?? DateTime.now().millisecondsSinceEpoch,
      background: background,
    );

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  group('i lavori rimasti in corso', () {
    testWidgets('non è finito finché ne resta uno, e si può scrivere', (
      tester,
    ) async {
      final scene = await Scene.open(tester);
      final at = DateTime.now().millisecondsSinceEpoch;
      await scene.texts(
        left(const SessionBackground(jobs: 2, commands: 1), repliedAt: at),
      );
      expect(
        scene.only.displayStatusLabel(itL10n),
        'Al lavoro in background (2)',
      );
      expect(scene.only.notices, isEmpty);
      expect(isResting(scene.only), isFalse);
      expect(phaseOf(scene.only), WorkPhase.working);
      await scene.openDetail();
      expect(find.byKey(const Key('detail.background')), findsOneWidget);
      expect(find.textContaining('Restano 2 lavori in corso'), findsOneWidget);
      expect(find.textContaining('programma lasciato acceso'), findsNothing);
      expect(find.byKey(field), findsOneWidget);
      await scene.close();
    });

    testWidgets('finiti anche quelli, ha finito', (tester) async {
      final scene = await Scene.open(tester);
      final at = DateTime.now().millisecondsSinceEpoch;
      await scene.texts(left(const SessionBackground(jobs: 1), repliedAt: at));
      expect(scene.only.notices, isEmpty);
      await scene.texts(left(null, repliedAt: at));
      expect(scene.only.displayStatusLabel(itL10n), 'Finito');
      expect(scene.only.notices.single.kind, NoticeKind.finished);
      await scene.close();
    });

    testWidgets('letta la prima risposta, la fine dei lavori si dice lo '
        'stesso quando arriva la nuova', (tester) async {
      final scene = await Scene.open(tester);
      final at = DateTime.now().millisecondsSinceEpoch;
      await scene.texts(left(const SessionBackground(jobs: 1), repliedAt: at));
      await scene.openDetail();
      scene.container.read(totumProvider.notifier).closeSheet();
      await scene.texts(left(null, repliedAt: at + 1));
      expect(scene.only.notices.single.kind, NoticeKind.finished);
      await scene.close();
    });

    testWidgets('se sono comandi può essere un programma lasciato acceso', (
      tester,
    ) async {
      final scene = await Scene.open(tester);
      await scene.texts(left(const SessionBackground(jobs: 1, commands: 1)));
      await scene.openDetail();
      expect(find.textContaining('programma lasciato acceso'), findsOneWidget);
      await scene.close();
    });

    testWidgets('un server riconosciuto non tiene al lavoro', (tester) async {
      final scene = await Scene.open(tester);
      await scene.texts(
        left(const SessionBackground(lasting: 1, scheduled: true)),
      );
      expect(scene.only.displayStatusLabel(itL10n), 'Finito');
      await scene.openDetail();
      expect(find.textContaining('è rimasto acceso'), findsOneWidget);
      expect(find.textContaining('ripartirà da solo'), findsOneWidget);
      await scene.close();
    });

    testWidgets('se riparte da solo è di nuovo al lavoro', (tester) async {
      final scene = await Scene.open(tester);
      await scene.texts(left(const SessionBackground(jobs: 1)));
      await scene.session(ProtocolSessionState.working);
      expect(scene.only.displayStatusLabel(itL10n), 'Al lavoro');
      await scene.close();
    });
  });

  group('una chat aperta sul computer', () {
    Future<Scene> opened(
      WidgetTester tester,
      SessionText text, {
      ProtocolSessionState state = ProtocolSessionState.completed,
      List<String> acts = windowActs,
      List<String>? unlocks,
      Size? size,
    }) async {
      final scene = await Scene.open(
        tester,
        state: state,
        acts: acts,
        unlocks: unlocks,
        size: size,
      );
      await scene.texts(text);
      await scene.openDetail();
      await tester.pump(const Duration(seconds: 1));
      return scene;
    }

    testWidgets('un tocco la continua in Totum, e resta la stessa', (
      tester,
    ) async {
      final unlocks = <String>[];
      final scene = await opened(tester, window(), unlocks: unlocks);
      await tester.showKeyboard(find.byKey(field));
      await settleScene(tester);
      expect(find.textContaining('è la stessa chat'), findsOneWidget);
      // Prima di mandarla: dove non la si troverà più, e come riaverla.
      expect(
        find.textContaining(
          "Dall'app OpenCode sul telefono non la userai più",
        ),
        findsOneWidget,
      );
      await tester.enterText(find.byKey(field), 'Sì, approvo il piano');
      await settleScene(tester);
      expect(says('Continua in Totum'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      await scene.tap(find.byKey(pass));
      expect(scene.sent, <String, Object?>{
        'kind': 'takeOver',
        'text': 'Sì, approvo il piano',
        'confirmed': true,
      });
      expect(unlocks, isEmpty);
      expect(scene.hub.transport.startSessions, isEmpty);
      expect((scene.sheet! as DetailSheet).id, sceneId);
      expect(scene.container.read(totumProvider).drafts[sceneId], isNull);
      await scene.close();
    });

    testWidgets('se lavora o è aperta dice che il messaggio aspetterà', (
      tester,
    ) async {
      for (final (passage, state, words)
          in <(Passage, ProtocolSessionState, String)>[
            (Passage.busy, ProtocolSessionState.working, 'Parte appena OpenCode finisce sul computer'),
            (
              Passage.open,
              ProtocolSessionState.completed,
              'permessi e stop possono servire sul computer',
            ),
          ]) {
        final scene = await opened(
          tester,
          window(passage: passage),
          state: state,
        );
        await tester.showKeyboard(find.byKey(field));
        await settleScene(tester);
        expect(find.textContaining(words), findsOneWidget);
        expect(find.textContaining('non la userai più'), findsOneWidget);
        await tester.enterText(find.byKey(field), 'Vai avanti');
        await settleScene(tester);
        expect(says('Continua in Totum'), findsNothing);
        expect(says('Metti in attesa'), findsOneWidget);
        await tester.pump(const Duration(seconds: 1));
        await scene.tap(find.byKey(pass));
        expect(scene.sent['kind'], 'takeOver');
        await scene.close();
      }
    });

    testWidgets('se resta anche in Claude lo dice prima dell\'invio, e una '
        'volta sola', (tester) async {
      final scene = await opened(tester, window(linked: true));
      await tester.showKeyboard(find.byKey(field));
      await settleScene(tester);
      expect(find.textContaining('Resta anche nell\'app'), findsOneWidget);
      expect(find.textContaining('non la userai più'), findsNothing);
      await tester.enterText(find.byKey(field), 'Vai avanti');
      await settleScene(tester);
      await tester.pump(const Duration(seconds: 1));
      await scene.tap(find.byKey(pass));
      expect(scene.sent['kind'], 'takeOver');
      await scene.texts(window(linked: true));
      expect(find.byKey(passes), findsOneWidget);
      expect(find.textContaining('Resta anche nell\'app'), findsNothing);
      await scene.close();
    });

    testWidgets('se Claude non la tiene nella sua app lo dice, e si continua', (
      tester,
    ) async {
      final scene = await opened(tester, window(passage: null, linked: false));
      expect(find.byKey(const Key('detail.link.refused')), findsOneWidget);
      await scene.texts(window(passage: null, linked: true));
      expect(find.byKey(const Key('detail.link.refused')), findsNothing);
      await scene.close();
    });

    for (final (what, autonomy, words) in <(String, SessionAutonomy, String)>[
      (
        'l\'accesso completo',
        const SessionAutonomy(
          now: Autonomy.everything,
          choices: <Autonomy>[Autonomy.plans, Autonomy.asks, Autonomy.edits],
        ),
        'ha l\'accesso completo: questa modalità non passa in Totum. Scegline una',
      ),
      (
        'una modalità sconosciuta',
        const SessionAutonomy(
          now: null,
          uncertain: true,
          choices: <Autonomy>[Autonomy.plans, Autonomy.asks, Autonomy.edits],
        ),
        'Non riconosco la modalità scelta sul computer. Scegline una',
      ),
    ]) {
      testWidgets('$what sul computer si dice prima dell\'invio, e la persona '
          'ne sceglie una', (tester) async {
        final unlocks = <String>[];
        final scene = await opened(
          tester,
          window(linked: true, autonomy: autonomy),
          acts: <String>[...windowActs, 'setAutonomy'],
          unlocks: unlocks,
        );
        expect(find.textContaining(words), findsOneWidget);
        expect(find.byKey(passes), findsNothing);
        // Da solo il telefono non la cambia.
        expect(scene.channel.commands, isEmpty);
        await scene.tap(find.byKey(const Key('detail.mode')));
        await scene.tap(find.byKey(const Key('mode.asks')));
        expect(scene.sent, containsPair('kind', 'setAutonomy'));
        await scene.texts(
          window(
            linked: true,
            autonomy: SessionAutonomy(
              now: Autonomy.asks,
              choices: autonomy.choices,
            ),
          ),
        );
        expect(find.textContaining(words), findsNothing);
        await scene.close();
      });
    }

    testWidgets('un messaggio fermato dall\'accesso completo resta nel campo', (
      tester,
    ) async {
      final scene = await opened(
        tester,
        window(linked: true),
        acts: <String>[...windowActs, 'setAutonomy'],
      );
      scene.hub.transport.nextActionReceipt = (id) => CommandReceiptBody(
        commandId: id,
        state: CommandState.rejected,
        error: const ProtocolError(
          code: ProtocolErrorCode.targetUnavailable,
          retryable: false,
          detail: 'fullAccess',
        ),
      );
      await tester.enterText(find.byKey(field), 'Vai avanti');
      await settleScene(tester);
      await tester.pump(const Duration(seconds: 1));
      await scene.tap(find.byKey(pass));
      expect(find.textContaining('ha l\'accesso completo'), findsWidgets);
      expect(find.byKey(const Key('detail.mode.unreadable')), findsOneWidget);
      expect(find.textContaining('Non è passata in Totum'), findsNothing);
      expect(scene.container.read(totumProvider).drafts[sceneId], 'Vai avanti');
      await scene.close();
    });

    testWidgets('fermarla mentre lavora nella finestra dice che si ferma lì', (
      tester,
    ) async {
      final scene = await opened(
        tester,
        window(passage: Passage.busy, linked: true),
        state: ProtocolSessionState.working,
        acts: <String>[...windowActs, 'stop'],
      );
      await scene.tap(find.byKey(const Key('detail.stop')));
      expect(
        find.textContaining('anche nella finestra sul computer'),
        findsOneWidget,
      );
      await scene.close();
    });

    testWidgets('chi attende dice che cosa fare, e si annulla', (tester) async {
      final scene = await opened(
        tester,
        window(passage: Passage.open, queued: QueuedInstruction.waiting),
      );
      expect(find.byKey(field), findsNothing);
      expect(
        find.descendant(
          of: find.byKey(const Key('detail.queued')),
          matching: find.textContaining(
            'appena chiudi questa chat sul computer',
          ),
        ),
        findsOneWidget,
      );
      await scene.tap(find.byKey(const Key('detail.withdraw')));
      expect(scene.sent['kind'], 'withdraw');
      await scene.close();
    });

    testWidgets('che cosa attende lo dice il computer, non dov\'è aperta', (
      tester,
    ) async {
      for (final (passage, reason, words) in <(Passage?, QueuedFor, String)>[
        (Passage.open, QueuedFor.nextTurn, 'ha finito'),
        (null, QueuedFor.release, 'appena chiudi questa chat sul computer'),
      ]) {
        final scene = await opened(
          tester,
          window(
            passage: passage,
            queued: QueuedInstruction.waiting,
            queuedFor: reason,
          ),
        );
        expect(
          find.descendant(
            of: find.byKey(const Key('detail.queued')),
            matching: find.textContaining(words),
          ),
          findsOneWidget,
        );
        await scene.close();
      }
    });

    testWidgets('un messaggio perso si dice, e si può riscrivere', (
      tester,
    ) async {
      final scene = await opened(
        tester,
        window(passage: Passage.open, queued: QueuedInstruction.lost),
      );
      expect(find.textContaining('non è partito'), findsOneWidget);
      expect(find.byKey(field), findsOneWidget);
      await scene.close();
    });

    testWidgets('se il computer non la lascia, il testo torna nel campo', (
      tester,
    ) async {
      final scene = await opened(tester, window());
      scene.hub.transport.nextActionReceipt = (id) => CommandReceiptBody(
        commandId: id,
        state: CommandState.failed,
        outcome: const OperationFailed(
          error: ProtocolError(
            code: ProtocolErrorCode.targetUnavailable,
            retryable: false,
          ),
        ),
      );
      await tester.enterText(find.byKey(field), 'Vai avanti');
      await settleScene(tester);
      await tester.pump(const Duration(seconds: 1));
      await scene.tap(find.byKey(pass));
      expect(find.textContaining('Non è passata in Totum'), findsWidgets);
      expect(find.textContaining('chiudi la chat lì'), findsWidgets);
      expect(scene.container.read(totumProvider).drafts[sceneId], 'Vai avanti');
      await scene.close();
    });

    testWidgets('senza accesso sul computer lo dice, e la chat resta lì', (
      tester,
    ) async {
      final scene = await opened(tester, window());
      scene.hub.transport.nextActionReceipt = (id) => CommandReceiptBody(
        commandId: id,
        state: CommandState.rejected,
        error: const ProtocolError(
          code: ProtocolErrorCode.targetUnavailable,
          retryable: false,
          detail: 'authRequired',
        ),
      );
      await tester.enterText(find.byKey(field), 'Vai avanti');
      await settleScene(tester);
      await tester.pump(const Duration(seconds: 1));
      await scene.tap(find.byKey(pass));
      expect(find.textContaining('non è collegato al tuo account'), findsWidgets);
      expect(find.textContaining('entra di nuovo in OpenCode'), findsWidgets);
      expect(find.textContaining('Non è passata in Totum'), findsNothing);
      expect(scene.container.read(totumProvider).drafts[sceneId], 'Vai avanti');
      await scene.close();
    });

    testWidgets('la prima volta dice di non scrivere anche lì, poi no', (
      tester,
    ) async {
      const first = Key('detail.passage.first');
      final scene = await opened(tester, window(passage: Passage.open));
      await tester.showKeyboard(find.byKey(field));
      await settleScene(tester);
      // Anche se la chiude la persona: poi dal telefono non la troverà più.
      expect(find.byKey(first), findsOneWidget);
      await scene.texts(window());
      expect(find.byKey(first), findsOneWidget);
      expect(find.textContaining('non scrivere anche lì'), findsOneWidget);
      await tester.enterText(find.byKey(field), 'Vai avanti');
      await settleScene(tester);
      await tester.pump(const Duration(seconds: 1));
      expect(find.byKey(first), findsOneWidget);
      await scene.tap(find.byKey(pass));
      expect(scene.sent['kind'], 'takeOver');
      expect(
        scene.container.read(appSettingsProvider).passageExplained,
        isTrue,
      );
      await scene.texts(window());
      expect(find.byKey(passes), findsOneWidget);
      expect(find.byKey(first), findsNothing);
      await scene.close();
    });

    testWidgets('se se ne accorge dopo, il telefono lo viene a sapere', (
      tester,
    ) async {
      final scene = await opened(tester, window());
      final transport = scene.hub.transport;
      late String command;
      transport.nextActionReceipt = (id) => CommandReceiptBody(
        commandId: command = id,
        state: CommandState.dispatched,
      );
      await tester.enterText(find.byKey(field), 'Vai avanti');
      await settleScene(tester);
      await tester.pump(const Duration(seconds: 1));
      await scene.tap(find.byKey(pass));
      expect(scene.container.read(totumProvider).drafts[sceneId], isNull);
      final before = scene.only.timeline.length;
      await tester.pump(const Duration(seconds: 2));
      await tester.pump(const Duration(seconds: 2));
      expect(scene.only.timeline.length, before);

      transport.settleAction(CommandReceiptBody(
        commandId: command,
        state: CommandState.failed,
        outcome: const OperationFailed(
          error: ProtocolError(
            code: ProtocolErrorCode.targetUnavailable,
            retryable: false,
          ),
        ),
      ));
      await tester.pump(const Duration(seconds: 2));
      await settleScene(tester);
      expect(scene.container.read(totumProvider).drafts[sceneId], 'Vai avanti');
      expect(find.textContaining('Non è passata in Totum'), findsWidgets);
      final asked = transport.lookups.length;
      await tester.pump(const Duration(seconds: 6));
      expect(transport.lookups.length, asked);
      await scene.close();
    });

    testWidgets('con un permesso aperto si decide prima quello', (
      tester,
    ) async {
      final scene = await opened(
        tester,
        window(passage: Passage.busy),
        state: ProtocolSessionState.approval,
      );
      expect(find.byKey(field), findsNothing);
      await scene.close();
    });

    testWidgets('passata, si scrive come in ogni chat di Totum', (
      tester,
    ) async {
      final scene = await opened(
        tester,
        window(passage: null),
        acts: sceneActs,
      );
      expect(find.byKey(passes), findsNothing);
      await tester.enterText(find.byKey(field), 'Ancora');
      await settleScene(tester);
      await tester.pump(const Duration(seconds: 1));
      await scene.tap(find.byKey(const Key('detail.send')));
      expect(scene.sent['kind'], 'instruct');
      await scene.close();
    });

    testWidgets('sullo schermo piccolo ci sta', (tester) async {
      final scene = await opened(
        tester,
        window(next: nextStep),
        size: modeWindows[MobileMode.cover],
      );
      scene.container
          .read(totumProvider.notifier)
          .updateDraft(sceneId, 'Vai avanti');
      await settleScene(tester);
      expect(find.text('Vai avanti').hitTestable(), findsOneWidget);
      expect(find.byKey(pass).hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
      await scene.close();
    });
  });

  group('il riquadro del prossimo passo', () {
    testWidgets('toccare una scelta la mette nel messaggio e non manda nulla', (
      tester,
    ) async {
      final scene = await Scene.open(tester, acts: windowActs);
      await scene.texts(window(next: nextStep));
      await scene.openDetail();
      await tester.pump(const Duration(seconds: 1));
      await scene.tap(find.byKey(const Key('question.0.option.1')));
      expect(find.text('Fai il commit'), findsWidgets);
      expect(
        scene.container.read(totumProvider).drafts[sceneId],
        'Fai il commit',
      );
      expect(scene.hub.transport.startSessions, isEmpty);
      expect(scene.channel.commands, isEmpty);
      await scene.close();
    });

    testWidgets('dove si scrive da sé finisce nel campo', (tester) async {
      final scene = await Scene.open(tester);
      await scene.texts(
        const SessionText(
          sessionId: sceneId,
          title: 'Sistemare le date',
          nextStep: nextStep,
        ),
      );
      await scene.openDetail();
      await tester.pump(const Duration(seconds: 1));
      await scene.tap(find.byKey(const Key('question.0.option.0')));
      expect(scene.sheet, isA<DetailSheet>());
      expect(
        scene.container.read(totumProvider).drafts[sceneId],
        'Scrivi le prove',
      );
      expect(scene.channel.commands, isEmpty);
      await scene.close();
    });

    testWidgets('dove non si può scegliere non finge di essere un tasto', (
      tester,
    ) async {
      final scene = await Scene.open(tester, acts: const <String>[]);
      await scene.texts(window(next: nextStep, passage: null));
      await scene.openDetail();
      expect(find.text('Come procedo?'), findsOneWidget);
      expect(find.byKey(const Key('question.0.option.0')), findsNothing);
      expect(find.textContaining('solo sul computer'), findsOneWidget);
      await scene.close();
    });
  });

  group('chi manca', () {
    testWidgets('un errore di accesso dice dove si rimedia', (tester) async {
      final scene = await Scene.open(tester, state: ProtocolSessionState.error);
      await scene.texts(
        const SessionText(
          sessionId: sceneId,
          title: 'Sistemare le date',
          failure: 'Not logged in · Please run /login',
        ),
      );
      await scene.openDetail();
      expect(find.textContaining('Not logged in'), findsWidgets);
      expect(find.textContaining('entra di nuovo in OpenCode'), findsOneWidget);
      await scene.close();
    });
  });

  testWidgets('collegata alla sua app: si segue, e di là si scrive (AD-120)', (
    tester,
  ) async {
    final calls = <MethodCall>[];
    var installed = true;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      otherAppChannel,
      (call) async {
        calls.add(call);
        return installed;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        otherAppChannel,
        null,
      ),
    );
    final scene = await Scene.open(
      tester,
      acts: windowActs,
      product: 'claude-code',
    );
    await scene.texts(window(passage: Passage.followed, next: nextStep));
    await scene.openDetail();
    await tester.pumpAndSettle();
    expect(find.byKey(field), findsNothing);
    expect(find.byKey(pass), findsNothing);
    expect(find.textContaining("nell'app Claude: per scrivere"), findsOneWidget);
    expect(find.text('Apri Claude'), findsOneWidget);
    await tester.tap(find.byKey(const Key('detail.openApp')));
    await tester.pump();
    expect(calls.last.method, 'open');
    expect(calls.last.arguments, 'com.anthropic.claude');
    await scene.close();

    // Senza l'app, o per un agente che non ne ha, resta la riga.
    installed = false;
    for (final product in ['claude-code', 'opencode']) {
      final other = await Scene.open(
        tester,
        acts: windowActs,
        product: product,
      );
      await other.texts(window(passage: Passage.followed));
      await other.openDetail();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('detail.wait')), findsOneWidget);
      expect(find.byKey(const Key('detail.openApp')), findsNothing);
      await other.close();
    }
  });

}
