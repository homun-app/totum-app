// Quanto una chat di Totum fa senza chiedere (AD-112): si vede, si cambia, e
// per lasciarle fare di più serve l'impronta.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/state/totum_store.dart';

import 'support/scene.dart';

const Key mode = Key('detail.mode');

/// La modalità accanto al nome dell'agente, in testata.
Finder reads(String name) => find.descendant(
  of: find.byKey(const Key('detail.agent')),
  matching: find.textContaining(' · $name'),
  matchRoot: true,
);
Finder choice(Autonomy it) => find.byKey(Key('mode.${it.name}'));
const List<Autonomy> every = <Autonomy>[
  Autonomy.plans,
  Autonomy.asks,
  Autonomy.edits,
  Autonomy.automatic,
];

SessionText does(
  Autonomy? now, {
  bool lowered = false,
  bool uncertain = false,
}) => SessionText(
  sessionId: sceneId,
  title: 'Sistemare le date',
  lastMessage: 'Ho finito.',
  autonomy: SessionAutonomy(
    now: now,
    choices: every,
    lowered: lowered,
    uncertain: uncertain,
  ),
);

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  Future<Scene> opened(
    WidgetTester tester,
    SessionText text, {
    List<String>? unlocks,
    bool unlocked = true,
    List<String> acts = const <String>['instruct', 'setAutonomy'],
    Size? size,
  }) async {
    final scene = await Scene.open(
      tester,
      acts: acts,
      unlocks: unlocks,
      unlocked: unlocked,
      size: size,
    );
    await scene.texts(text);
    await scene.openDetail();
    await tester.pump(const Duration(seconds: 1));
    return scene;
  }

  Future<void> pick(WidgetTester tester, Scene scene, Autonomy wanted) async {
    await scene.tap(find.byKey(mode));
    await tester.pump(const Duration(seconds: 1));
    await scene.tap(choice(wanted));
  }

  test('si legge e si riscrive, e ciò che non si conosce non si offre', () {
    final text = does(Autonomy.edits, lowered: true, uncertain: true);
    expect(SessionText.fromJson(text.toJson()), text);
    final odd = SessionText.fromJson(<String, Object?>{
      'sessionId': sceneId,
      'autonomy': <String, Object?>{
        'now': 'dreams',
        'choices': <Object?>['asks', 'dreams', 'everything'],
      },
    }).autonomy!;
    expect(odd.now, isNull);
    expect(odd.choices, <Autonomy>[Autonomy.asks]);
    expect(odd.widens(Autonomy.plans), isTrue);
    expect(
      const SetAutonomyCommand(
        autonomy: Autonomy.everything,
        confirmed: true,
      ).toJson,
      throwsA(isA<InvalidFieldDecodeException>()),
    );
  });

  testWidgets('per lasciarle fare di più serve lo sblocco', (tester) async {
    final unlocks = <String>[];
    final scene = await opened(tester, does(Autonomy.asks), unlocks: unlocks);
    expect(reads('Chiede prima'), findsOneWidget);
    expect(choice(Autonomy.automatic), findsNothing);
    await pick(tester, scene, Autonomy.automatic);
    expect(unlocks, hasLength(1));
    expect(scene.sent, <String, Object?>{
      'kind': 'setAutonomy',
      'autonomy': 'automatic',
      'confirmed': true,
    });
    // Vale ciò che dice il computer, non ciò che si è chiesto.
    expect(reads('Chiede prima'), findsOneWidget);
    await scene.texts(does(Autonomy.automatic));
    expect(reads('Automatica'), findsOneWidget);
    await scene.close();
  });

  testWidgets('senza sblocco non parte nulla', (tester) async {
    final unlocks = <String>[];
    final scene = await opened(
      tester,
      does(Autonomy.asks),
      unlocks: unlocks,
      unlocked: false,
    );
    await pick(tester, scene, Autonomy.edits);
    expect(unlocks, hasLength(1));
    expect(scene.channel.commands, isEmpty);
    await scene.close();
  });

  testWidgets('per farle chiedere di più basta un tocco', (tester) async {
    final unlocks = <String>[];
    final scene = await opened(
      tester,
      does(Autonomy.automatic),
      unlocks: unlocks,
    );
    await pick(tester, scene, Autonomy.asks);
    expect(unlocks, isEmpty);
    expect(scene.sent['autonomy'], 'asks');
    await scene.close();
  });

  testWidgets('quella che ha già non si manda', (tester) async {
    final scene = await opened(tester, does(Autonomy.edits));
    await pick(tester, scene, Autonomy.edits);
    expect(scene.channel.commands, isEmpty);
    await scene.close();
  });

  testWidgets('se sul computer non chiedeva nulla, dice che adesso chiede', (
    tester,
  ) async {
    final scene = await opened(tester, does(Autonomy.asks, lowered: true));
    expect(find.textContaining('non passa in Totum'), findsOneWidget);
    await scene.texts(does(Autonomy.asks));
    expect(find.textContaining('non passa in Totum'), findsNothing);
    await scene.close();
  });

  testWidgets('se non è certa, dice che usa la più stretta', (tester) async {
    final scene = await opened(tester, does(Autonomy.plans, uncertain: true));
    expect(find.textContaining('per prudenza'), findsOneWidget);
    await scene.texts(does(Autonomy.plans));
    expect(find.textContaining('per prudenza'), findsNothing);
    await scene.close();
  });

  group('se il computer non riconosce la modalità', () {
    const unreadable = ProtocolError(
      code: ProtocolErrorCode.targetUnavailable,
      retryable: false,
      detail: 'modeUnreadable',
    );
    const field = Key('detail.reply');
    const send = Key('detail.send');
    const phrase = Key('detail.mode.unreadable');
    const said =
        'Non riconosco la modalità scelta sul computer. '
        'Scegline una qui, oppure scrivi dal computer.';
    List<Object?> kinds(Scene scene) => [
      for (final it in scene.channel.commands)
        (it['command']! as Map<String, Object?>)['kind'],
    ];
    String? draft(Scene scene) =>
        scene.container.read(totumProvider).drafts[sceneId];

    Future<Scene> refused(
      WidgetTester tester, {
      bool late = false,
      List<String>? unlocks,
      List<String> acts = const <String>['instruct', 'setAutonomy'],
      String detail = 'modeUnreadable',
    }) async {
      final scene = await opened(
        tester,
        does(Autonomy.plans, uncertain: true),
        unlocks: unlocks,
        acts: acts,
      );
      final error = ProtocolError(
        code: unreadable.code,
        retryable: false,
        detail: detail,
      );
      scene.hub.transport.nextActionReceipt = (id) => CommandReceiptBody(
        commandId: id,
        state: late ? CommandState.failed : CommandState.rejected,
        outcome: late ? OperationFailed(error: error) : null,
        error: late ? null : error,
      );
      await tester.enterText(find.byKey(field), 'Vai avanti');
      await settleScene(tester);
      await tester.pump(const Duration(seconds: 1));
      await scene.tap(find.byKey(send));
      return scene;
    }

    for (final late in <bool>[false, true]) {
      testWidgets(
        'lo dice accanto alla modalità e tiene il testo, '
        '${late ? 'anche dopo averlo accettato' : 'se lo rifiuta subito'}',
        (tester) async {
          final scene = await refused(tester, late: late);
          expect(find.descendant(of: find.byKey(phrase), matching: find.text(said)), findsOneWidget);
          final gap =
              tester.getTopLeft(find.byKey(const ValueKey('composer'))).dy -
              tester.getBottomLeft(find.byKey(phrase)).dy;
          expect(gap, inInclusiveRange(0, 12));
          expect(find.byKey(mode).hitTestable(), findsOneWidget);
          expect(draft(scene), 'Vai avanti');
          // Non dice anche che userebbe la più stretta: non è partito nulla.
          expect(find.textContaining('per prudenza'), findsNothing);
          await scene.close();
        },
      );
    }

    testWidgets('scelta la modalità non rimanda nulla: decide la persona', (
      tester,
    ) async {
      final unlocks = <String>[];
      final scene = await refused(tester, unlocks: unlocks);
      await pick(tester, scene, Autonomy.asks);
      expect(unlocks, hasLength(1));
      await scene.texts(does(Autonomy.asks));
      await tester.pump(const Duration(seconds: 30));
      expect(kinds(scene), <String>['instruct', 'setAutonomy']);
      expect(find.byKey(phrase), findsNothing);
      expect(draft(scene), 'Vai avanti');
      await scene.tap(find.byKey(send));
      expect(kinds(scene), <String>['instruct', 'setAutonomy', 'instruct']);
      await scene.close();
    });

    testWidgets('la più stretta, già mostrata, si può confermare', (
      tester,
    ) async {
      final unlocks = <String>[];
      final scene = await refused(tester, unlocks: unlocks);
      await pick(tester, scene, Autonomy.plans);
      expect(kinds(scene), <String>['instruct', 'setAutonomy']);
      expect(unlocks, isEmpty);
      await scene.close();
    });

    testWidgets('l\'accesso completo non si offre', (tester) async {
      final scene = await refused(tester);
      await scene.tap(find.byKey(mode));
      await tester.pump(const Duration(seconds: 1));
      expect(choice(Autonomy.plans), findsOneWidget);
      expect(choice(Autonomy.everything), findsNothing);
      await scene.close();
    });

    testWidgets('se da qui non si sceglie, non lo propone', (tester) async {
      final scene = await refused(tester, acts: const <String>['instruct']);
      expect(find.textContaining('Scrivi dal computer.'), findsWidgets);
      expect(find.textContaining('Scegline una qui'), findsNothing);
      await scene.close();
    });

    testWidgets('un altro motivo resta quello di prima', (tester) async {
      final scene = await refused(tester, detail: 'altro');
      expect(find.byKey(phrase), findsNothing);
      expect(draft(scene), 'Vai avanti');
      await scene.close();
    });
  });

  test('confermare una modalità incerta può allargare, tranne la più stretta', () {
    SessionAutonomy of(Autonomy now, {bool uncertain = true}) =>
        does(now, uncertain: uncertain).autonomy!;
    expect(of(Autonomy.edits).widens(Autonomy.edits), isTrue);
    expect(of(Autonomy.edits).widens(Autonomy.asks), isFalse);
    expect(of(Autonomy.plans).widens(Autonomy.plans), isFalse);
    expect(of(Autonomy.edits, uncertain: false).widens(Autonomy.edits), isFalse);
  });

  testWidgets('chi non chiede nulla ha un nome, e non si può scegliere', (
    tester,
  ) async {
    final scene = await opened(tester, does(Autonomy.everything));
    expect(reads('Accesso completo'), findsOneWidget);
    await scene.tap(find.byKey(mode));
    await tester.pump(const Duration(seconds: 1));
    expect(choice(Autonomy.asks), findsOneWidget);
    expect(choice(Autonomy.everything), findsNothing);
    await scene.close();
  });

  testWidgets('dove non si può cambiare, si legge e basta', (tester) async {
    final scene = await opened(
      tester,
      does(null),
      acts: const <String>['instruct'],
    );
    expect(reads("Modalità: Un'altra"), findsOneWidget);
    // Chiuso il riquadro non ha il tasto; aperto lo dice, e non è un tasto.
    expect(find.byKey(mode), findsNothing);
    await tester.showKeyboard(find.byKey(const Key('detail.reply')));
    await settleScene(tester);
    await tester.tap(find.byKey(mode), warnIfMissed: false);
    await settleScene(tester);
    expect(choice(Autonomy.asks), findsNothing);
    await scene.close();
  });

  testWidgets('cambiarla non fa sembrare deciso un permesso ancora aperto', (
    tester,
  ) async {
    final scene = await opened(tester, does(Autonomy.automatic));
    await scene.session(
      ProtocolSessionState.approval,
      acts: const <String>['instruct', 'setAutonomy'],
    );
    await tester.pump(const Duration(seconds: 1));
    await pick(tester, scene, Autonomy.asks);
    expect(scene.sent['kind'], 'setAutonomy');
    expect(scene.only.lastCommandNotice?.isError ?? false, isFalse);
    expect(find.textContaining('Decisione applicata'), findsNothing);
    await scene.close();
  });

  testWidgets('sta a telefono aperto', (tester) async {
    // A telefono chiuso si risponde a voce, e la modalità non si cambia.
    for (final size in const <Size>[Size(390, 844), Size(360, 640)]) {
      final scene = await opened(tester, does(Autonomy.asks), size: size);
      await tester.ensureVisible(find.byKey(mode));
      await scene.tap(find.byKey(mode));
      expect(choice(Autonomy.automatic), findsOneWidget);
      expect(tester.takeException(), isNull);
      await scene.close();
    }
  });

  group('Codex', () {
    const unknown = Key('detail.mode.unreadable');
    const codex = SessionText(
      sessionId: sceneId,
      title: 'Sistemare le date',
      autonomy: SessionAutonomy(
        now: null,
        choices: <Autonomy>[Autonomy.asks, Autonomy.edits],
        uncertain: true,
      ),
    );

    Future<Scene> chat(
      WidgetTester tester,
      SessionText text, {
      String product = 'codex',
      List<String> acts = const <String>['instruct', 'setAutonomy'],
    }) async {
      final scene = await Scene.open(
        tester,
        acts: acts,
        product: product,
        unlocks: <String>[],
      );
      await scene.texts(text);
      await scene.openDetail();
      await tester.pump(const Duration(seconds: 1));
      return scene;
    }

    testWidgets('una modalità ignota si dice prima di scrivere, e si sceglie', (
      tester,
    ) async {
      final scene = await chat(tester, codex);
      expect(find.byKey(unknown), findsOneWidget);
      expect(
        find.textContaining(
          'Non riconosco la modalità scelta sul computer. '
          'Scegline una qui, oppure scrivi dal computer.',
        ),
        findsOneWidget,
      );
      expect(find.textContaining('uso la più stretta'), findsNothing);
      expect(find.textContaining('Un\'altra'), findsNothing);
      expect(find.bySemanticsLabel('Modalità: non riconosciuta'), findsOneWidget);
      await scene.tap(find.byKey(mode));
      await tester.pump(const Duration(seconds: 1));
      expect(choice(Autonomy.asks), findsOneWidget);
      expect(choice(Autonomy.edits), findsOneWidget);
      expect(find.byIcon(Icons.radio_button_checked_rounded), findsNothing);
      await scene.close();
    });

    testWidgets('aperta sul computer non chiede di sceglierne una', (
      tester,
    ) async {
      final scene = await chat(
        tester,
        SessionText(
          sessionId: sceneId,
          title: 'Sistemare le date',
          autonomy: codex.autonomy,
          passage: Passage.open,
        ),
      );
      expect(find.byKey(unknown), findsOneWidget);
      expect(find.textContaining('Scegline una qui'), findsNothing);
      await scene.close();
    });

    testWidgets('i nomi sono quelli di ChatGPT, e solo per Codex', (
      tester,
    ) async {
      const text = SessionText(
        sessionId: sceneId,
        title: 'Sistemare le date',
        autonomy: SessionAutonomy(
          now: Autonomy.edits,
          choices: <Autonomy>[Autonomy.asks, Autonomy.edits],
        ),
      );
      final scene = await chat(tester, text);
      expect(reads('Chiedi approvazione'), findsOneWidget);
      await scene.tap(find.byKey(mode));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Chiede per ogni modifica'), findsOneWidget);
      expect(find.text('Chiede prima'), findsNothing);
      await scene.close();
      final other = await chat(tester, text, product: 'claude-code');
      expect(reads('Modifica i file'), findsOneWidget);
      await other.close();
    });
  });
}
