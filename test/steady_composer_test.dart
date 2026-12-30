// Il riquadro in fondo a un lavoro: chiuso è una riga, e si apre quando si
// scrive. Da aperto non cambia forma, e mentre un messaggio attende resta
// dov'è. La modalità si legge sempre, in testata.

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:totum_flutter/models/models.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/state/totum_store.dart';

import 'support/scene.dart';

const Key field = Key('detail.reply');
const Key send = Key('detail.send');
const Key mic = Key('detail.mic');
const Key mode = Key('detail.mode');
const Key held = Key('detail.held');
const Key stop = Key('detail.stop');
const Key passes = Key('detail.passage');
const Key box = ValueKey('composer');

SessionText chat({
  Passage? passage,
  QueuedInstruction? queued,
  bool moded = true,
}) => SessionText(
  sessionId: sceneId,
  title: 'Sistemare le date',
  lastMessage: List<String>.filled(40, 'Ho finito la prima parte.').join('\n\n'),
  passage: passage,
  queued: queued,
  autonomy: moded
      ? const SessionAutonomy(
          now: Autonomy.asks,
          choices: <Autonomy>[
            Autonomy.plans,
            Autonomy.asks,
            Autonomy.edits,
            Autonomy.automatic,
          ],
        )
      : null,
);

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  Future<Scene> opened(
    WidgetTester tester,
    SessionText text, {
    ProtocolSessionState state = ProtocolSessionState.completed,
    List<String> acts = const <String>['instruct', 'setAutonomy'],
    Size? size,
    double textScale = 1,
  }) async {
    final scene = await Scene.open(
      tester,
      acts: acts,
      state: state,
      size: size,
      textScale: textScale,
    );
    await scene.texts(text);
    await scene.openDetail();
    await tester.pump(const Duration(seconds: 1));
    return scene;
  }

  testWidgets('alla prima lettera non si muove nulla', (tester) async {
    for (final (text, acts) in <(SessionText, List<String>)>[
      (chat(), const <String>['instruct', 'setAutonomy']),
      for (final passage in Passage.values.where(
        (it) => it != Passage.followed,
      ))
        (chat(passage: passage, moded: false), const <String>['takeOver']),
    ]) {
      final scene = await opened(tester, text, acts: acts);
      await tester.showKeyboard(find.byKey(field));
      await settleScene(tester);
      final before = <Rect>[
        for (final key in <Key>[field, mic, send, mode])
          tester.getRect(find.byKey(key)),
      ];
      await tester.enterText(find.byKey(field), 'a');
      await settleScene(tester);
      expect(<Rect>[
        for (final key in <Key>[field, mic, send, mode])
          tester.getRect(find.byKey(key)),
      ], before);
      await scene.close();
    }
  });

  testWidgets('senza testo il tasto di invio c\'è, e non manda nulla', (
    tester,
  ) async {
    final scene = await opened(tester, chat());
    await tester.showKeyboard(find.byKey(field));
    await settleScene(tester);
    await tester.tap(find.byKey(send), warnIfMissed: false);
    await settleScene(tester);
    expect(scene.channel.commands, isEmpty);
    await scene.close();
  });

  testWidgets('la modalità si legge anche mentre chiede e mentre attende', (
    tester,
  ) async {
    for (final (text, state) in <(SessionText, ProtocolSessionState)>[
      (chat(), ProtocolSessionState.completed),
      (chat(), ProtocolSessionState.working),
      (chat(), ProtocolSessionState.approval),
      (
        chat(queued: QueuedInstruction.waiting),
        ProtocolSessionState.working,
      ),
    ]) {
      final scene = await opened(tester, text, state: state);
      // Mentre un messaggio attende si legge soltanto (AD-123).
      expect(
        find
            .descendant(
              of: find.byKey(const Key('detail.agent')),
              matching: find.text('OpenCode · Chiede prima'),
              matchRoot: true,
            )
            .hitTestable(),
        findsOneWidget,
      );
      await scene.close();
    }
  });

  testWidgets('aperta sul computer, dice che la modalità è quella di là', (
    tester,
  ) async {
    final scene = await opened(
      tester,
      chat(passage: Passage.ready, moded: false),
      acts: const <String>['takeOver'],
    );
    await tester.showKeyboard(find.byKey(field));
    await settleScene(tester);
    expect(find.text('Modalità: quella del computer'), findsOneWidget);
    await scene.close();
  });

  testWidgets('le scelte si aprono in un foglio, tutte in vista', (
    tester,
  ) async {
    final scene = await opened(tester, chat(), size: const Size(411, 960));
    await scene.tap(find.byKey(mode));
    await tester.pump(const Duration(seconds: 1));
    for (final it in <String>['plans', 'asks', 'edits', 'automatic']) {
      expect(find.byKey(Key('mode.$it')).hitTestable(), findsOneWidget);
    }
    await scene.close();
  });

  testWidgets('chi attende ha il campo allo stesso posto, e un perché', (
    tester,
  ) async {
    final scene = await opened(
      tester,
      chat(passage: Passage.open, moded: false),
      acts: const <String>['takeOver', 'withdrawInstruction'],
    );
    final before = tester.getRect(find.byKey(box));
    await scene.texts(
      chat(
        passage: Passage.open,
        queued: QueuedInstruction.waiting,
        moded: false,
      ),
    );
    await settleScene(tester);
    expect(find.byKey(field), findsNothing);
    expect(find.byKey(held), findsOneWidget);
    final after = tester.getRect(find.byKey(box));
    expect(after.bottomLeft, before.bottomLeft);
    expect(after.height, moreOrLessEquals(before.height, epsilon: 3));
    expect(
      find.descendant(
        of: find.byKey(const Key('detail.queued')),
        matching: find.textContaining('parte da solo'),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('detail.withdraw')), findsOneWidget);
    await scene.close();
  });

  testWidgets('nell\'elenco si vede che un messaggio attende', (tester) async {
    final scene = await Scene.open(tester);
    await scene.texts(
      chat(passage: Passage.open, queued: QueuedInstruction.waiting),
    );
    await settleScene(tester);
    expect(find.textContaining('parte da solo'), findsOneWidget);
    await scene.close();
  });

  testWidgets('chiuso è una riga; chi scrive legge che ne sarà', (
    tester,
  ) async {
    final scene = await opened(
      tester,
      chat(passage: Passage.busy),
      state: ProtocolSessionState.working,
      acts: const <String>['takeOver', 'setAutonomy', 'stop'],
    );
    expect(tester.getSize(find.byKey(box)).height, lessThan(57));
    expect(find.byKey(passes), findsNothing);
    expect(find.byKey(send), findsNothing);
    for (final key in <Key>[mode, stop, mic]) {
      expect(find.byKey(key).hitTestable(), findsOneWidget);
    }
    await tester.showKeyboard(find.byKey(field));
    await settleScene(tester);
    expect(find.byKey(passes), findsOneWidget);
    for (final key in <Key>[mode, stop, mic, send]) {
      expect(find.byKey(key).hitTestable(), findsOneWidget);
    }
    await scene.close();
  });

  testWidgets('chiusa la tastiera con «indietro» torna una riga; con un testo '
      'resta aperto', (tester) async {
    final scene = await opened(tester, chat());
    addTearDown(tester.view.resetViewInsets);
    Future<void> keyboard(double height) async {
      tester.view.viewInsets = FakeViewPadding(bottom: height);
      await settleScene(tester);
    }

    await tester.showKeyboard(find.byKey(field));
    await keyboard(300);
    expect(find.byKey(send), findsOneWidget);
    await keyboard(0);
    expect(find.byKey(send), findsNothing);

    await tester.showKeyboard(find.byKey(field));
    await keyboard(300);
    await tester.enterText(find.byKey(field), 'Vai avanti');
    await settleScene(tester);
    await keyboard(0);
    expect(find.byKey(send).hitTestable(), findsOneWidget);
    expect(find.text('Vai avanti'), findsOneWidget);
    await scene.close();
  });

  testWidgets('«Ferma» c\'è anche dove non si può scrivere', (tester) async {
    final scene = await opened(
      tester,
      chat(),
      state: ProtocolSessionState.working,
      acts: const <String>['stop'],
    );
    expect(
      find.descendant(of: find.byKey(held), matching: find.byKey(stop)),
      findsOneWidget,
    );
    await scene.close();
  });

  testWidgets('i dettagli si aprono in un foglio e si torna al lavoro', (
    tester,
  ) async {
    final scene = await opened(tester, chat());
    await scene.tap(find.byKey(const Key('detail.tab.info')));
    expect(find.byKey(const Key('detail.info')), findsOneWidget);
    scene.container.read(totumProvider.notifier).closeSheet();
    await settleScene(tester);
    expect((scene.sheet! as DetailSheet).id, sceneId);
    await scene.close();
  });

  testWidgets('i tasti del riquadro si toccano in 48 punti', (tester) async {
    final scene = await opened(
      tester,
      chat(),
      state: ProtocolSessionState.working,
      acts: const <String>[
        'instruct',
        'queueInstructions',
        'setAutonomy',
        'stop',
      ],
    );
    await tester.showKeyboard(find.byKey(field));
    await settleScene(tester);
    for (final key in <Key>[mode, stop, mic, send]) {
      expect(tester.getSize(find.byKey(key)).height, greaterThanOrEqualTo(48));
      expect(tester.getSize(find.byKey(key)).width, greaterThanOrEqualTo(48));
    }
    await scene.close();
  });

  testWidgets('con i caratteri grandi tutto ci sta, e la modalità si legge '
      'intera', (tester) async {
    final scene = await opened(
      tester,
      chat(),
      size: const Size(360, 840),
      textScale: 2,
    );
    final agent = find.byKey(const Key('detail.agent'));
    expect(MediaQuery.textScalerOf(tester.element(agent)).scale(10), 20);
    final line = tester.renderObject<RenderParagraph>(
      find.descendant(of: agent, matching: find.byType(RichText)),
    );
    expect(line.didExceedMaxLines, isFalse);
    await tester.showKeyboard(find.byKey(field));
    await settleScene(tester);
    expect(tester.takeException(), isNull);
    expect(find.byKey(send).hitTestable(), findsOneWidget);
    await scene.close();
  });

  testWidgets('la barra ci sta a telefono aperto', (tester) async {
    // A telefono chiuso si risponde a voce, e la modalità non si cambia.
    for (final size in const <Size>[Size(390, 844), Size(360, 640)]) {
      final scene = await opened(tester, chat(), size: size);
      expect(find.byKey(mode).hitTestable(), findsOneWidget);
      expect(find.byKey(field).hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
      await scene.close();
    }
  });
}
