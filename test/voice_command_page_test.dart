// Il microfono dell'elenco: una richiesta di vedere filtra, ogni altra frase è
// il testo di un lavoro nuovo. Nulla parte da sé.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:totum_flutter/logic/work_filter.dart';
import 'package:totum_flutter/models/models.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/transport/scenario_hub.dart';
import 'package:totum_flutter/voice/dictation.dart';
import 'package:totum_flutter/voice/dictation_controller.dart';

import 'support/fake_dictation_engine.dart';
import 'support/fixture_channel.dart';
import 'support/home_harness.dart';

final Finder _mic = find.byKey(const Key('home.new'));
final Finder _only = find.byKey(const Key('desk.only'));

typedef _Open = ({
  ProviderContainer container,
  FakeDictationEngine engine,
  CountingChannel channel,
  ScenarioHub hub,
});

Future<_Open> _open(
  WidgetTester tester, {
  MobileMode mode = MobileMode.full,
  DictationAvailability? availability,
}) async {
  final hub = ScenarioHub(journal: const <ProtocolMessage>[]);
  addTearDown(hub.transport.close);
  final engine = FakeDictationEngine();
  if (availability != null) engine.availability = availability;
  final channel = CountingChannel(FixtureChannel(hub.transport));
  final container = await pumpHome(
    tester,
    size: mode == MobileMode.cover ? const Size(474, 428) : modeWindows[mode]!,
    features: modeFeatures(mode),
    transport: channel,
    overrides: <Override>[dictationEngineProvider.overrideWithValue(engine)],
  );
  await settle(tester);
  hub
    ..raiseApprovalRequest(sessionId: 's.a', action: 'ls')
    ..raiseApprovalRequest(sessionId: 's.b', action: 'pwd');
  await settle(tester);
  return (container: container, engine: engine, channel: channel, hub: hub);
}

Future<void> _say(WidgetTester tester, _Open app, String text) async {
  await press(tester, _mic);
  expect(app.engine.isListening, isTrue);
  app.engine.emitPartial(text);
  await settle(tester);
  app.engine.emitFinal('$text.');
  await settle(tester);
}

void _nothingSent(_Open app) {
  expect(app.channel.commands, isEmpty);
  expect(app.channel.decisions, 0);
  expect(app.hub.startSessions, isEmpty);
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  for (final mode in <MobileMode>[MobileMode.full, MobileMode.flex]) {
    testWidgets('${mode.name}: un tocco, «quali devo approvare», e l\'elenco '
        'è filtrato', (tester) async {
      final app = await _open(tester, mode: mode);
      if (_mic.evaluate().isEmpty) {
        app.container.read(dictationProvider.notifier).handOff();
        await settle(tester);
        app.engine.emitFinal('Quali devo approvare?');
        await settle(tester);
      } else {
        await _say(tester, app, 'Quali devo approvare');
      }
      final now = app.container.read(totumProvider);
      expect(now.sheet, isNull);
      expect(now.startDraft.prompt, isEmpty);
      expect(now.filter.phases, <WorkPhase>{WorkPhase.waiting});
      expect(now.filter.asks, Status.approval);
      expect(app.container.read(dictationProvider).phase, DictationPhase.idle);
      if (mode == MobileMode.full) {
        expect(find.text('Da approvare'), findsOneWidget);
        await _say(tester, app, 'mostrami tutto');
        expect(app.container.read(totumProvider).filter.active, isFalse);
      }
      _nothingSent(app);
      await closeHome(tester, app.container);
    });
  }

  testWidgets('ogni altra frase è il testo di un lavoro, e resta lì', (
    tester,
  ) async {
    final app = await _open(tester);
    await _say(tester, app, 'Correggi gli errori del sito');
    final now = app.container.read(totumProvider);
    expect(now.sheet, isA<NewTaskSheet>());
    expect(now.startDraft.prompt, 'Correggi gli errori del sito.');
    expect(now.filter.active, isFalse);
    _nothingSent(app);
    // Ciò che si era detto non si perde: riaprendo non si ascolta da sé.
    app.container.read(totumProvider.notifier).closeSheet();
    await settle(tester);
    await press(tester, _mic);
    expect(app.engine.isListening, isFalse);
    expect(app.engine.listens, hasLength(1));
    await closeHome(tester, app.container);
  });

  testWidgets('detto il comando non si aspetta; se la frase continua sì', (
    tester,
  ) async {
    final app = await _open(tester);
    await press(tester, _mic);
    app.engine.emitPartial('Cosa fa Claude');
    await tester.pump(commandPause - const Duration(milliseconds: 200));
    app.engine.emitPartial('Cosa fa Claude nel sito');
    await tester.pump(commandPause * 2);
    expect(app.engine.stops, 0);
    app.engine.emitPartial('Cosa fa Claude');
    await tester.pump(commandPause);
    await settle(tester);
    expect(app.engine.stops, 1);
    expect(app.container.read(totumProvider).sheet, isNull);
    expect(app.container.read(totumProvider).filter.agents, isNotEmpty);
    await closeHome(tester, app.container);
  });

  testWidgets('chi ha già scritto detta, non comanda', (tester) async {
    final app = await _open(tester);
    app.container
        .read(totumProvider.notifier)
        .setStartDraft(const StartDraft(prompt: 'Scrivi a'));
    await press(tester, _mic);
    await press(tester, find.byKey(const Key('new-task.dictate')));
    app.engine.emitFinal('Claude');
    await settle(tester);
    final now = app.container.read(totumProvider);
    expect(now.startDraft.prompt, 'Scrivi a Claude');
    expect(now.sheet, isA<NewTaskSheet>());
    await closeHome(tester, app.container);
  });

  testWidgets('senza microfono la pagina si apre e tace, finché non si tocca '
      'il suo', (tester) async {
    final app = await _open(
      tester,
      availability: const DictationAvailability.unavailable(
        DictationUnavailableReason.permissionDenied,
      ),
    );
    await press(tester, _mic);
    DictationPhase phase() => app.container.read(dictationProvider).phase;
    expect(app.container.read(totumProvider).sheet, isA<NewTaskSheet>());
    expect(phase(), DictationPhase.idle);
    await press(tester, find.byKey(const Key('new-task.dictate')));
    expect(phase(), DictationPhase.blocked);
    await closeHome(tester, app.container);
  });

  testWidgets('chiuso: chi aspetta ha la sua pagina, il resto è il filtro del '
      'display', (tester) async {
    final app = await _open(tester, mode: MobileMode.cover);
    await _say(tester, app, 'quali devo approvare');
    expect(find.byWidgetPredicate((w) => '${w.key}'.contains('card.approve')), findsOneWidget);
    expect(_only, findsNothing);

    await _say(tester, app, 'cosa fa Claude');
    expect(_only, findsOneWidget);
    // Aprendo il telefono l'elenco è intero.
    expect(app.container.read(totumProvider).filter.active, isFalse);

    await _say(tester, app, 'quelli bloccati');
    expect(_only, findsOneWidget);
    expect(find.byKey(const Key('desk.nothing')), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(seconds: 61));
    await settle(tester);
    expect(_only, findsNothing);
    _nothingSent(app);
    await closeHome(tester, app.container);
  });
}
