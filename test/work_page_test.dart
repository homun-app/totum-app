// La pagina di un lavoro: si legge, si risponde, si detta e si decide senza
// uscirne.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:totum_flutter/models/models.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/state/send_confirmation.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/voice/dictation_controller.dart';
import 'package:totum_flutter/widgets/work_card.dart' show tapSettle;
import 'package:totum_flutter/widgets/page_key.dart';

import 'support/fake_dictation_engine.dart';
import 'support/home_harness.dart' show waitFor;
import 'support/language_harness.dart';
import 'support/scene.dart';

const Key field = Key('detail.reply');
const Key send = Key('detail.send');
const Key mic = Key('detail.mic');

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  group('una domanda sola', () {
    testWidgets('toccare un\'opzione risponde', (tester) async {
      final unlocks = <String>[];
      final scene = await Scene.open(tester, unlocks: unlocks);
      await scene.ask(const <SessionQuestion>[libraryQuestion]);
      await scene.openDetail();
      await tester.pump(tapSettle);
      await scene.tap(scene.option(0, 1));
      expect(scene.sent, <String, Object?>{
        'kind': 'answer',
        'requestId': sceneRequest,
        'requestRevision': 1,
        'actionDigest': sceneDigest,
        'confirmed': true,
        'answers': <Object?>[
          <String, Object?>{
            'options': <int>[1],
          },
        ],
      });
      expect(unlocks, isEmpty);
      // Risposto, si resta nel lavoro.
      expect(scene.sheet, isA<DetailSheet>());
      await scene.close();
    });

    testWidgets('un doppio tocco risponde una volta sola', (tester) async {
      final scene = await Scene.open(tester);
      await scene.ask(const <SessionQuestion>[libraryQuestion]);
      await scene.openDetail();
      await tester.pump(tapSettle);
      final place = tester.getCenter(scene.option(0, 1));
      await tester.tapAt(place);
      await tester.tapAt(place);
      await settleScene(tester);
      expect(scene.channel.commands, hasLength(1));
      await scene.close();
    });

    testWidgets('con «Impronta per tutto» passa dalla conferma', (
      tester,
    ) async {
      final unlocks = <String>[];
      final scene = await Scene.open(
        tester,
        unlocks: unlocks,
        confirm: SendConfirmation.all,
      );
      await scene.ask(const <SessionQuestion>[libraryQuestion]);
      await scene.openDetail();
      await tester.pump(tapSettle);
      await scene.tap(scene.option(0, 1));
      expect(scene.sheet, isA<ConfirmSheet>());
      expect(scene.channel.commands, isEmpty);
      // Ripensarci riporta alla domanda.
      scene.container.read(totumProvider.notifier).closeSheet();
      await settleScene(tester);
      expect(scene.sheet, isA<DetailSheet>());
      await tester.pump(tapSettle);
      await scene.tap(scene.option(0, 0));
      await scene.confirm();
      expect(unlocks, hasLength(1));
      expect(scene.sent['answers'], <Object?>[
        <String, Object?>{
          'options': <int>[0],
        },
      ]);
      expect(scene.sheet, isA<DetailSheet>());
      await scene.close();
    });

    testWidgets('si può scrivere una risposta diversa', (tester) async {
      final scene = await Scene.open(tester);
      await scene.ask(const <SessionQuestion>[libraryQuestion]);
      await scene.openDetail();
      expect(find.byKey(send), findsNothing);
      expect(find.byKey(mic), findsOneWidget);
      await tester.enterText(find.byKey(field), 'Temporal');
      await settleScene(tester);
      // Si può ancora aggiungere a voce.
      expect(find.byKey(mic), findsOneWidget);
      await scene.tap(find.byKey(send));
      expect(scene.sent['answers'], <Object?>[
        <String, Object?>{'text': 'Temporal'},
      ]);
      await scene.close();
    });
  });

  testWidgets('con più domande si invia quando hanno tutte una risposta', (
    tester,
  ) async {
    final scene = await Scene.open(tester);
    await scene.ask(const <SessionQuestion>[libraryQuestion, testsQuestion]);
    await scene.openDetail();
    await tester.pump(tapSettle);
    await scene.tap(scene.option(0, 1));
    expect(scene.sheet, isA<DetailSheet>());
    await scene.tap(find.byKey(send));
    expect(scene.sheet, isA<DetailSheet>());
    expect(find.text('Rispondi prima a tutte le domande.'), findsOneWidget);
    await scene.tap(scene.option(1, 0));
    await scene.tap(find.byKey(send));
    expect(scene.sent['kind'], 'answer');
    await scene.close();
  });

  testWidgets('ciò che si è mandato si rilegge, e solo dopo l\'invio', (
    tester,
  ) async {
    final scene = await Scene.open(tester);
    await scene.openDetail();
    await tester.enterText(find.byKey(field), 'Riassumi le modifiche');
    await settleScene(tester);
    expect(find.byKey(const Key('detail.mine')), findsNothing);
    await scene.tap(find.byKey(send));
    expect(scene.sent['kind'], 'instruct');
    expect(scene.sent['confirmed'], isTrue);
    expect(scene.sheet, isA<DetailSheet>());
    expect(
      find.descendant(
        of: find.byKey(const Key('detail.mine')),
        matching: find.text('Riassumi le modifiche'),
      ),
      findsOneWidget,
    );
    expect(tester.widget<TextField>(
      find.descendant(of: find.byKey(field), matching: find.byType(TextField)),
    ).controller!.text, isEmpty);
    await scene.close();
  });

  testWidgets('se non si può scrivere non c\'è il campo, e si legge perché', (
    tester,
  ) async {
    final scene = await Scene.open(tester, acts: const <String>[]);
    await scene.openDetail();
    expect(find.byKey(field), findsNothing);
    expect(find.byKey(mic), findsNothing);
    expect(find.byKey(const Key('detail.wait')), findsOneWidget);
    await scene.close();
  });

  testWidgets('mentre lavora si scrive solo a chi mette in coda', (
    tester,
  ) async {
    const one = <String>['instruct', 'stop'];
    final scene = await Scene.open(
      tester,
      state: ProtocolSessionState.working,
      acts: one,
    );
    await scene.openDetail();
    expect(find.byKey(field), findsNothing);
    expect(find.byKey(mic), findsNothing);
    expect(
      tester.widget<Text>(find.byKey(const Key('detail.wait'))).data,
      itL10n.writeWhenFinished('OpenCode'),
    );

    await scene.session(ProtocolSessionState.completed, acts: one);
    expect(find.byKey(field), findsOneWidget);

    await scene.session(ProtocolSessionState.working);
    expect(find.byKey(field), findsOneWidget);
    await scene.close();
  });

  testWidgets('si detta nel campo, senza cambiare pagina', (tester) async {
    final engine = FakeDictationEngine();
    final scene = await Scene.open(tester, dictation: engine);
    await scene.openDetail();
    await scene.tap(find.byKey(mic));
    expect(scene.sheet, isA<DetailSheet>());
    expect(
      scene.container.read(dictationProvider).phase,
      DictationPhase.listening,
    );
    engine.emitPartial('Riassumi le');
    await settleScene(tester);
    expect(find.text('Riassumi le'), findsOneWidget);
    // Mentre ascolta non si invia: il tasto chiude l'ascolto.
    expect(tester.widget<PageKey>(find.byKey(send)).onTap, isNull);
    engine.emitPartial('Riassumi le modifiche');
    await settleScene(tester);
    await scene.tap(find.byKey(mic));
    await settleScene(tester);
    expect(find.text('Riassumi le modifiche'), findsOneWidget);
    expect(find.byKey(send), findsOneWidget);
    expect(scene.channel.commands, isEmpty);
    await scene.close();
  });

  testWidgets('uscire dal lavoro chiude il microfono e tiene il testo', (
    tester,
  ) async {
    final engine = FakeDictationEngine();
    final scene = await Scene.open(tester, dictation: engine);
    await scene.openDetail();
    await scene.tap(find.byKey(mic));
    engine.emitPartial('Riassumi');
    await settleScene(tester);
    await scene.tap(find.byKey(const Key('detail.back')));
    expect(engine.isListening, isFalse);
    expect(scene.container.read(totumProvider).drafts[sceneId], 'Riassumi');
    await scene.close();
  });

  testWidgets('un permesso si decide nella pagina, e si dice chi aspetta', (
    tester,
  ) async {
    final scene = await Scene.open(tester);
    scene.hub
      ..raiseApprovalRequest(sessionId: 's.a', action: 'ls')
      ..raiseApprovalRequest(sessionId: 's.b', action: 'pwd');
    await settleScene(tester);
    scene.container
        .read(totumProvider.notifier)
        .setSheet(const DetailSheet('s.a'));
    await settleScene(tester);
    await tester.pump(tapSettle);
    await scene.tap(find.byKey(const Key('detail.approve')));
    expect(scene.channel.decisions, 1);
    expect((scene.sheet! as DetailSheet).id, 's.a');
    expect(find.text('Claude Code ti aspetta'), findsOneWidget);
    await tester.tap(find.byKey(const Key('toast.open')));
    await settleScene(tester);
    expect((scene.sheet! as DetailSheet).id, 's.b');
    await scene.close();
  });

  testWidgets('ciò che arriva nel lavoro aperto non fa avviso', (
    tester,
  ) async {
    final scene = await Scene.open(tester);
    await scene.openDetail();
    scene.hub.raiseApprovalRequest(sessionId: sceneId, action: 'ls');
    await settleScene(tester);
    expect(find.byKey(const Key('detail.approve')), findsOneWidget);
    expect(find.byKey(const Key('toast')), findsNothing);
    scene.hub.raiseApprovalRequest(sessionId: 's.b', action: 'pwd');
    await settleScene(tester);
    expect(find.byKey(const Key('toast')), findsOneWidget);
    await scene.close();
  });

  group('una risposta con un tocco non vale mai come permesso', () {
    testWidgets('con un permesso aperto non si scrive e non parte nulla', (
      tester,
    ) async {
      final scene = await Scene.open(tester);
      scene.hub.raiseApprovalRequest(
        sessionId: 's.a',
        action: 'rm -rf /',
        risk: RiskClass.high,
      );
      await settleScene(tester);
      final notifier = scene.container.read(totumProvider.notifier)
        ..setSheet(const DetailSheet('s.a'));
      await settleScene(tester);
      expect(find.byKey(field), findsNothing);
      // Nemmeno chiamando le azioni di chi scrive.
      await notifier.reply('s.a', 'sì, approva');
      await notifier.instruct('s.a', 'sì, approva');
      await notifier.answer('s.a', requestId: 'req.scenario.1');
      await settleScene(tester);
      expect(scene.channel.commands, isEmpty);
      await scene.close();
    });

    testWidgets('un comando rischioso vuole ancora pressione e impronta', (
      tester,
    ) async {
      for (final confirm in SendConfirmation.values) {
        final unlocks = <String>[];
        final scene = await Scene.open(
          tester,
          unlocks: unlocks,
          confirm: confirm,
        );
        scene.hub.raiseApprovalRequest(
          sessionId: 's.a',
          action: 'rm -rf build',
          risk: RiskClass.high,
        );
        await settleScene(tester);
        scene.container
            .read(totumProvider.notifier)
            .setSheet(const DetailSheet('s.a'));
        await settleScene(tester);
        await tester.pump(tapSettle);
        await scene.tap(find.byKey(const Key('detail.approve')));
        expect(scene.sheet, isA<ConfirmSheet>(), reason: '$confirm');
        expect(scene.channel.commands, isEmpty, reason: '$confirm');
        await scene.confirm();
        expect(unlocks, hasLength(1), reason: '$confirm');
        expect(scene.sent['kind'], 'approve');
        await scene.close();
      }
    });
  });

  group('passare la risposta a un altro agente', () {
    Future<Scene> replied(
      WidgetTester tester,
      String text, {
      bool grants = true,
    }) async {
      final scene = await Scene.open(tester, startable: grants);
      scene.hub.transport.emitProtocolMessage(
        SessionTextsMessage(
          envelope: sceneEnvelope(ProtocolMessageType.sessionTexts),
          sessions: <SessionText>[
            SessionText(sessionId: sceneId, lastMessage: text),
          ],
        ),
      );
      await settleScene(tester);
      await scene.openDetail();
      return scene;
    }

    const pass = Key('detail.pass');

    testWidgets('«Affida» si apre con la risposta dentro, dopo ciò che c\'era, '
        'e propone un altro agente', (tester) async {
      final scene = await replied(tester, 'Usa date-fns.');
      final notifier = scene.container.read(totumProvider.notifier)
        ..setStartDraft(const StartDraft(prompt: 'Controlla questo'));
      await tester.pump(tapSettle);
      await scene.tap(find.byKey(pass));
      expect(scene.sheet, isA<NewTaskSheet>());
      expect(
        scene.container.read(totumProvider).startDraft.prompt,
        'Controlla questo\n\n'
        '${itL10n.passOnIntro('OpenCode')}\nUsa date-fns.',
      );
      await waitFor(
        tester,
        () =>
            scene.container.read(totumProvider).projects.status ==
            ProjectCatalogStatus.ready,
        because: 'elenco',
      );
      await settleScene(tester);
      // OpenCode è il più recente, ma la risposta è già sua.
      expect(find.byKey(const Key('new-task.agent.opencode')), findsOneWidget);
      expect(find.text(itL10n.handOffTo('OpenCode')), findsNothing);
      expect(scene.hub.startSessions, isEmpty);
      notifier.closeSheet();
      await settleScene(tester);
      await scene.close();
    });

    testWidgets('troppo lunga si taglia, e si vede', (tester) async {
      final scene = await replied(tester, 'x' * maxShortTextChars);
      scene.container
          .read(totumProvider.notifier)
          .setStartDraft(StartDraft(prompt: 'y' * (maxReplyTextChars - 5)));
      await tester.pump(tapSettle);
      await scene.tap(find.byKey(pass));
      final prompt = scene.container.read(totumProvider).startDraft.prompt;
      expect(prompt.runes, hasLength(maxReplyTextChars));
      expect(prompt, endsWith('…'));
      await scene.close();
    });

    testWidgets('chi non può avviare non vede il tasto; né chi legge un '
        'lavoro in corso', (tester) async {
      var scene = await replied(tester, 'Fatto.', grants: false);
      expect(find.byKey(pass), findsNothing);
      await scene.close();
      scene = await replied(tester, 'Fatto.');
      expect(find.byKey(pass), findsOneWidget);
      await scene.session(ProtocolSessionState.working);
      expect(find.byKey(pass), findsNothing);
      await scene.close();
    });
  });
}
