// La conversazione intera nella pagina del lavoro (AD-090): si legge a pezzi,
// non salta sotto gli occhi e non resta sul telefono.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/state/totum_store.dart';

import 'support/home_harness.dart' show settle;
import 'support/language_harness.dart';
import 'support/scene.dart';

/// Una conversazione finta di [count] messaggi, letta come fa il computer.
class _Talk {
  _Talk(int count) {
    for (var i = 0; i < count; i++) {
      say(i.isEven ? 'domanda $i' : 'risposta $i\n\nseconda riga\n\nterza riga');
    }
  }

  final List<SpokenMessage> messages = <SpokenMessage>[];
  int page = 6;
  bool partial = false;
  bool broken = false;

  void say(String text) => messages.add(
    SpokenMessage(
      id: 'm${messages.length}',
      from: messages.length.isEven ? Speaker.person : Speaker.agent,
      text: text,
    ),
  );

  ConversationPage? read(String _, String? before) {
    if (broken) return null;
    final end = before == null ? messages.length : int.parse(before);
    final start = end > page ? end - page : 0;
    return ConversationPage(
      messages: messages.sublist(start, end),
      before: start > 0 ? '$start' : null,
      partial: partial && start == 0,
    );
  }
}

Finder _text(String text) => find.descendant(
  of: find.byKey(const ValueKey('detail.$sceneId')),
  matching: find.textContaining(text, findRichText: true),
);

Future<void> _says(
  Scene scene,
  String? last, {
  bool readable = true,
  int? repliedAt = 1,
}) async {
  scene.hub.transport.emitProtocolMessage(
    SessionTextsMessage(
      envelope: sceneEnvelope(ProtocolMessageType.sessionTexts),
      sessions: <SessionText>[
        SessionText(
          sessionId: sceneId,
          title: 'Sistemare le date',
          lastMessage: last,
          repliedAtUnixMs: repliedAt,
          hasConversation: readable,
        ),
      ],
    ),
  );
  await settle(scene.tester);
}

Future<Scene> _open(
  WidgetTester tester,
  _Talk talk, {
  bool readable = true,
  Size? size,
}) async {
  final scene = await Scene.open(tester, size: size);
  scene.hub.transport.conversation = talk.read;
  await _says(scene, talk.messages.last.text, readable: readable);
  await scene.openDetail();
  await settle(tester);
  return scene;
}

ScrollPosition _position(WidgetTester tester) => tester
    .state<ScrollableState>(
      find.descendant(
        of: find.byKey(const ValueKey('detail.$sceneId')),
        matching: find.byType(Scrollable),
      ).first,
    )
    .position;

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('scorrendo indietro si arriva all\'inizio, senza ripetere nulla', (
    tester,
  ) async {
    final talk = _Talk(31)..say('risposta finale');
    final scene = await _open(tester, talk);
    // L'ultima risposta c'è una volta sola, con le precedenti sopra.
    expect(_text('risposta finale'), findsOneWidget);
    expect(_text('domanda 30'), findsOneWidget);
    final page = find.byKey(const ValueKey('detail.$sceneId'));
    for (var i = 0; i < 40 && _text('domanda 0').evaluate().isEmpty; i++) {
      await tester.drag(page, const Offset(0, 300));
      await settle(tester);
    }
    expect(_text('domanda 0'), findsOneWidget);
    expect(find.byKey(const Key('detail.earlier')), findsNothing);
    final asked = scene.hub.transport.readConversations;
    expect(asked.map((read) => read.before), <String?>[
      null, '26', '20', '14', '8', '2',
    ]);
    expect(
      scene.container.read(totumProvider).conversation!.messages,
      talk.messages,
    );
    await scene.close();
  });

  testWidgets('i messaggi di prima non spostano ciò che si legge', (
    tester,
  ) async {
    final talk = _Talk(60);
    final scene = await _open(tester, talk);
    final page = find.byKey(const ValueKey('detail.$sceneId'));
    await tester.drag(page, const Offset(0, 260));
    await settle(tester);
    final seen = _text('domanda 56');
    expect(seen, findsOneWidget);
    final before = tester.getTopLeft(seen);
    scene.container.read(totumProvider.notifier).readEarlier();
    await settle(tester);
    expect(tester.getTopLeft(seen), offsetMoreOrLessEquals(before));

    // Nemmeno una risposta nuova, mentre si rilegge.
    talk
      ..say('ancora')
      ..say('risposta nuova');
    await _says(scene, 'risposta nuova', repliedAt: 2);
    expect(tester.getTopLeft(seen), offsetMoreOrLessEquals(before));
    _position(tester).jumpTo(_position(tester).maxScrollExtent);
    await settle(tester);
    expect(_text('risposta nuova'), findsOneWidget);
    await tester.pump(conversationSettle);
    await scene.close();
  });

  testWidgets('ciò che chiede si vede anche se la parte nuova è corta', (
    tester,
  ) async {
    final talk = _Talk(20);
    final scene = await _open(tester, talk, size: const Size(360, 700));
    // In fondo per una persona, con uno scarto che non si nota.
    final position = _position(tester);
    position.jumpTo(position.maxScrollExtent - 40);
    await settle(tester);
    expect(position.pixels, lessThan(0));

    await scene.ask(const <SessionQuestion>[libraryQuestion, testsQuestion]);
    await settle(tester);
    expect(
      tester.getTopLeft(_text(libraryQuestion.text)).dy,
      lessThan(350),
    );
    await scene.close();
  });

  testWidgets('ciò che si scrive e la risposta che arriva non si ripetono', (
    tester,
  ) async {
    final talk = _Talk(4);
    final scene = await _open(tester, talk);
    await tester.enterText(find.byKey(const Key('detail.reply')), 'e adesso?');
    await settle(tester);
    await scene.send();
    expect(_text('e adesso?'), findsOneWidget);
    talk.say('e adesso?');
    await _says(scene, talk.messages[3].text, repliedAt: null);
    expect(_text('e adesso?'), findsOneWidget);
    // Il testo arriva prima che l'agente lo scriva: si vede subito, e quando
    // lo scrive resta uno solo.
    await _says(scene, 'adesso è fatto', repliedAt: 9);
    expect(_text('adesso è fatto'), findsOneWidget);
    talk.say('adesso è fatto');
    await tester.pump(conversationSettle);
    await settle(tester);
    expect(
      scene.container.read(totumProvider).conversation!.messages,
      hasLength(6),
    );
    expect(_text('adesso è fatto'), findsOneWidget);
    await scene.close();
  });

  testWidgets('se non si legge lo dice, resta l\'ultima risposta e si riprova', (
    tester,
  ) async {
    final talk = _Talk(8)..broken = true;
    final scene = await _open(tester, talk);
    expect(_text('risposta 7'), findsOneWidget);
    expect(find.text(itL10n.conversationMissing), findsOneWidget);
    talk.broken = false;
    await tester.tap(find.byKey(const Key('detail.earlier.retry')));
    await settle(tester);
    expect(find.text(itL10n.conversationMissing), findsNothing);
    expect(_text('domanda 6'), findsOneWidget);
    expect(_text('risposta 7'), findsOneWidget);
    await scene.close();
  });

  // Fra queste altezze ce n'è dove la pagina sporge appena dallo schermo.
  for (final height in <double>[330, 349, 370, 390, 410, 430]) {
    testWidgets('un lavoro finito si apre sulla risposta, alto $height', (
      tester,
    ) async {
      final talk = _Talk(3)..say('ecco la risposta\n\nseconda\n\nterza');
      // Sul telefono la conversazione arriva a pagina già aperta.
      final scene = await _open(
        tester,
        talk,
        readable: false,
        size: Size(316, height),
      );
      await _says(scene, talk.messages.last.text);
      final box = tester.getRect(find.byKey(const ValueKey('detail.$sceneId')));
      final reply = tester.getRect(_text('ecco la risposta'));
      expect(reply.top, greaterThanOrEqualTo(box.top));
      expect(reply.bottom, lessThanOrEqualTo(box.bottom));
      await scene.close();
    });
  }

  testWidgets('se l\'agente non l\'ha ancora scritta, rilegge da sé', (
    tester,
  ) async {
    final talk = _Talk(0);
    final scene = await Scene.open(tester);
    scene.hub.transport.conversation = talk.read;
    await _says(scene, 'pronto');
    await scene.openDetail();
    talk
      ..say('comincia pure')
      ..say('pronto');
    await tester.pump(conversationSettle);
    await settle(tester);
    expect(_text('comincia pure'), findsOneWidget);
    expect(_text('pronto'), findsOneWidget);
    // Trovata, non si rilegge più.
    await tester.pump(conversationSettle * 3);
    expect(scene.hub.transport.readConversations, hasLength(2));
    await scene.close();
  });

  testWidgets('una risposta che non arriva non resta in attesa', (tester) async {
    final scene = await Scene.open(tester);
    await _says(scene, 'ecco');
    await scene.openDetail();
    expect(scene.hub.transport.readConversations, hasLength(1));
    await tester.pump(conversationTimeout);
    await settle(tester);
    expect(find.text(itL10n.conversationMissing), findsOneWidget);
    await scene.close();
  });

  testWidgets('dice quando l\'inizio è stato riassunto', (tester) async {
    final scene = await _open(tester, _Talk(4)..partial = true);
    await tester.drag(
      find.byKey(const ValueKey('detail.$sceneId')),
      const Offset(0, 600),
    );
    await settle(tester);
    expect(find.text(itL10n.conversationPartial), findsOneWidget);
    await scene.close();
  });

  testWidgets('si chiede soltanto dove si può, e chiuso il lavoro non resta', (
    tester,
  ) async {
    final scene = await _open(tester, _Talk(4), readable: false);
    final transport = scene.hub.transport;
    expect(transport.readConversations, isEmpty);
    await _says(scene, 'altro');
    expect(transport.readConversations, hasLength(1));
    expect(scene.container.read(totumProvider).conversation, isNotNull);
    scene.container.read(totumProvider.notifier).setSheet(null);
    await settle(tester);
    expect(scene.container.read(totumProvider).conversation, isNull);
    // Da chiuso non si legge più nulla.
    await _says(scene, 'altro ancora', repliedAt: 5);
    await tester.pump(conversationSettle);
    expect(transport.readConversations, hasLength(1));
    await scene.close();
  });

  testWidgets('i pezzi senza messaggi si saltano da sé', (tester) async {
    final scene = await Scene.open(tester);
    scene.hub.transport.conversation = (_, before) => switch (before) {
      null => const ConversationPage(before: '50'),
      '50' => const ConversationPage(before: '20'),
      _ => const ConversationPage(
        messages: <SpokenMessage>[
          SpokenMessage(id: '1', from: Speaker.person, text: 'comincia'),
          SpokenMessage(id: '2', from: Speaker.agent, text: 'cominciato'),
        ],
      ),
    };
    await _says(scene, 'cominciato');
    await scene.openDetail();
    await settle(tester);
    expect(_text('comincia'), findsNWidgets(2));
    expect(scene.hub.transport.readConversations, hasLength(3));
    await scene.close();
  });

  test('il contratto si legge, si riscrive e rifiuta ciò che non torna', () {
    SessionConversationMessage answer(ConversationPage? page) =>
        SessionConversationMessage(
          envelope: const Envelope(
            surface: ApiSurface.controller,
            version: ProtocolVersion.v1_0,
            id: 'hub.1',
            type: 'sessionConversation',
            correlationId: 'client.message.1',
          ),
          sessionId: 'sess.uno',
          page: page,
        );
    const message = SpokenMessage(
      id: '12.0',
      from: Speaker.person,
      text: 'Ciao\nmondo',
      truncated: true,
      atUnixMs: 5,
    );
    for (final page in <ConversationPage?>[
      null,
      const ConversationPage(before: '7', partial: true),
      const ConversationPage(messages: <SpokenMessage>[message]),
    ]) {
      final decoded = decodeProtocolDocument(answer(page).toJson());
      expect((decoded as SupportedProtocolDocument).message, answer(page));
    }
    for (final page in <ConversationPage>[
      const ConversationPage(messages: <SpokenMessage>[message, message]),
      const ConversationPage(before: 'con spazio'),
      ConversationPage(
        messages: <SpokenMessage>[
          SpokenMessage(id: 'x', from: Speaker.agent, text: 'a' * 16001),
        ],
      ),
    ]) {
      expect(
        () => decodeProtocolDocument(answer(page).toJson()),
        throwsA(isA<ProtocolDecodeException>()),
      );
    }
  });
}
