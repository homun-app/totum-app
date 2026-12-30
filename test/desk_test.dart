// Il telefono chiuso fa da display da scrivania; in carica resta acceso.

import 'dart:ui' show DisplayFeature, DisplayFeatureState, DisplayFeatureType;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' show ProviderScope;
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/state/desk.dart';
import 'package:totum_flutter/main.dart';
import 'package:totum_flutter/models/models.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/transport/scenario_hub.dart';
import 'package:totum_flutter/views/desk_board.dart';
import 'package:totum_flutter/widgets/desk_theme.dart' show DeskTheme, coverStrip;
import 'package:totum_flutter/theme/totum_theme.dart';
import 'package:totum_flutter/voice/speech_dictation_engine.dart';
import 'package:totum_flutter/widgets/markdown_view.dart';

import 'support/fake_dictation_engine.dart';
import 'support/fixture_channel.dart';
import 'support/home_harness.dart';

const Size _outer = Size(474, 428);

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  final asked = <Object?>[];

  Future<void> tell(WidgetTester tester, MethodChannel to, MethodCall call) =>
      tester.binding.defaultBinaryMessenger.handlePlatformMessage(
        to.name,
        const StandardMethodCodec().encodeMethodCall(call),
        (_) {},
      );

  Future<void> charge(WidgetTester tester, bool on) async {
    await tell(tester, deskChannel, MethodCall('charging', on));
    await settle(tester);
  }

  void listen(WidgetTester tester) {
    asked.clear();
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(deskChannel, (call) async {
      if (call.method == 'keepOn') asked.add(call.arguments);
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(deskChannel, null));
  }

  testWidgets('in carica resta acceso, staccato no', (tester) async {
    listen(tester);
    final fold = ValueNotifier<List<DisplayFeature>>(const <DisplayFeature>[]);
    addTearDown(fold.dispose);
    final hub = ScenarioHub();
    addTearDown(hub.transport.close);
    final container = await pumpHome(
      tester,
      size: _outer,
      fold: fold,
      transport: FixtureChannel(hub.transport),
    );
    await settle(tester);
    expect(asked, isEmpty);
    await charge(tester, true);
    expect(asked, <Object?>[true]);
    await charge(tester, false);
    expect(asked, <Object?>[true, false]);
    // Aperto è un telefono come gli altri: si spegne da sé.
    await charge(tester, true);
    fold.value = <DisplayFeature>[];
    tester.view.physicalSize = const Size(411, 960);
    await settle(tester);
    expect(asked.last, false);
    await closeHome(tester, container);
  });

  testWidgets('tutti fermi c\'è l\'ora; chi comincia ad aspettare prende lo '
      'schermo, e si risponde da lì', (tester) async {
    listen(tester);
    final hub = ScenarioHub(journal: const <ProtocolMessage>[]);
    addTearDown(hub.transport.close);
    final channel = CountingChannel(FixtureChannel(hub.transport));
    final container = await pumpHome(tester, size: _outer, transport: channel);
    await settle(tester);
    await charge(tester, true);
    expect(find.byKey(const Key('desk.clock')), findsOneWidget);

    hub.raiseApprovalRequest(sessionId: 's.a', action: 'ls');
    await settle(tester);
    expect(find.byKey(const Key('desk.clock')), findsNothing);
    final approve = find.byKey(const Key('card.approve.s.a'));
    final strip = coverStrip(const MediaQueryData(size: _outer));
    // Alto da toccare senza mira, e sopra le fotocamere.
    expect(tester.getSize(approve).height, greaterThanOrEqualTo(76));
    expect(
      tester.getRect(approve).bottom,
      lessThanOrEqualTo(_outer.height - strip.height),
    );
    await press(tester, approve);
    expect(channel.decisions, 1);
    expect(tester.takeException(), isNull);
    await closeHome(tester, container);
  });

  testWidgets('chi lavora sta su righe grandi, e si apre con un tocco', (
    tester,
  ) async {
    listen(tester);
    final hub = ScenarioHub();
    addTearDown(hub.transport.close);
    final container = await pumpHome(
      tester,
      size: _outer,
      transport: FixtureChannel(hub.transport),
    );
    await settle(tester);
    await charge(tester, true);
    final waiting = container
        .read(totumProvider)
        .visible
        .where((s) => s.needsPerson)
        .length;
    for (var i = 0; i < waiting; i++) {
      await tester.fling(
        find.byKey(const Key('cover.pages')),
        const Offset(-300, 0),
        1200,
      );
      await tester.pumpAndSettle(const Duration(milliseconds: 50));
    }
    expect(find.byType(DeskBoard), findsOneWidget);
    final rows = find.byWidgetPredicate((w) {
      final key = w.key;
      return key is ValueKey<String> &&
          key.value.startsWith('desk.') &&
          key.value != 'desk.rows';
    });
    expect(rows, findsWidgets);
    expect(tester.getSize(rows.first).height, greaterThan(80));
    expect(tester.takeException(), isNull);
    await tester.tap(rows.first);
    await settle(tester);
    expect(find.byKey(const Key('detail.back')), findsOneWidget);
    await closeHome(tester, container);
  });

  // Le misure di un Galaxy Z Flip: finestra sopra le fotocamere, o allargata.
  for (final (name, size, hole) in <(String, Size, Rect)>[
    (
      'sopra le fotocamere',
      const Size(474, 419),
      const Rect.fromLTRB(230, 419, 474, 524),
    ),
    (
      'allargata',
      const Size(474, 524),
      const Rect.fromLTRB(230, 419, 474, 524),
    ),
  ]) {
    testWidgets('senza carica, $name: tre lavori interi, nulla sotto le '
        'fotocamere', (tester) async {
      listen(tester);
      final hub = ScenarioHub(journal: const <ProtocolMessage>[]);
      addTearDown(hub.transport.close);
      final container = await pumpHome(
        tester,
        size: size,
        features: <DisplayFeature>[
          DisplayFeature(
            bounds: hole,
            type: DisplayFeatureType.cutout,
            state: DisplayFeatureState.unknown,
          ),
        ],
        transport: FixtureChannel(hub.transport),
      );
      await settle(tester);
      for (final id in <String>['s.a', 's.b', 's.c']) {
        hub
          ..raiseApprovalRequest(sessionId: id, action: 'ls')
          ..resolveApprovalRequest(id);
      }
      // Chi ha appena risposto resta un attimo, poi l'elenco.
      await tester.pump(const Duration(seconds: 3));
      await settle(tester);
      expect(tester.takeException(), isNull);
      final end = tester.getRect(find.byKey(const Key('home.new'))).top;
      for (final id in <String>['s.a', 's.b', 's.c']) {
        final row = find.byKey(Key('desk.$id'));
        // Ogni minuto si sposta di qualche punto.
        expect(tester.getRect(row).bottom, lessThanOrEqualTo(end + 3));
      }
      for (final key in <String>['home.brand', 'home.new', 'cover.title']) {
        final at = tester.getRect(find.byKey(Key(key)));
        expect(at.height < 30 || at.height >= 48, isTrue);
        expect(at.overlaps(hole), isFalse, reason: key);
      }
      expect(asked, isEmpty);
      await closeHome(tester, container);
    });
  }

  testWidgets('più di tre lavori: si scorre fino all\'ultimo, poi si torna ai '
      'primi', (tester) async {
    listen(tester);
    final hub = ScenarioHub(journal: const <ProtocolMessage>[]);
    addTearDown(hub.transport.close);
    final container = await pumpHome(
      tester,
      size: const Size(474, 419),
      transport: FixtureChannel(hub.transport),
    );
    await settle(tester);
    await charge(tester, true);
    for (var i = 0; i < 7; i++) {
      hub
        ..raiseApprovalRequest(sessionId: 's.$i', action: 'ls')
        ..resolveApprovalRequest('s.$i');
    }
    await tester.pump(const Duration(seconds: 3));
    await settle(tester);
    final rows = find.byKey(const Key('desk.rows'));
    double at() => tester
        .state<ScrollableState>(
          find.descendant(of: rows, matching: find.byType(Scrollable)),
        )
        .position
        .extentBefore;
    double left() => tester
        .state<ScrollableState>(
          find.descendant(of: rows, matching: find.byType(Scrollable)),
        )
        .position
        .extentAfter;
    expect(left(), greaterThan(0));
    await tester.fling(rows, const Offset(0, -300), 3000);
    await tester.pumpAndSettle(const Duration(milliseconds: 50));
    expect(left(), 0);
    expect(at(), greaterThan(0));
    await tester.pump(const Duration(seconds: 31));
    await settle(tester);
    expect(at(), 0);
    expect(tester.takeException(), isNull);
    await closeHome(tester, container);
  });

  Future<ProviderContainer> three(WidgetTester tester, ScenarioHub hub) async {
    listen(tester);
    addTearDown(hub.transport.close);
    final container = await pumpHome(
      tester,
      size: const Size(474, 419),
      transport: FixtureChannel(hub.transport),
    );
    await settle(tester);
    for (final id in <String>['s.a', 's.b', 's.c']) {
      hub
        ..raiseApprovalRequest(sessionId: id, action: 'ls')
        ..resolveApprovalRequest(id);
    }
    await tester.pump(const Duration(seconds: 3));
    await settle(tester);
    return container;
  }

  Future<void> aside(WidgetTester tester) async {
    await tester.fling(
      find.byKey(const Key('cover.pages')),
      const Offset(-300, 0),
      1200,
    );
    await tester.pumpAndSettle(const Duration(milliseconds: 50));
  }

  testWidgets('dal riepilogo si filtra, il filtro si toglie o se ne va da sé, '
      'e chi chiede passa davanti', (tester) async {
    final hub = ScenarioHub(journal: const <ProtocolMessage>[]);
    final container = await three(tester, hub);
    final only = find.byKey(const Key('desk.only'));
    final agents = find.byKey(const Key('desk.agents'));
    await aside(tester);
    expect(agents, findsOneWidget);
    expect(tester.takeException(), isNull);
    // Nessuno aspetta: la casella non c'è.
    expect(find.byKey(const Key('desk.phase.waiting')), findsNothing);
    await tester.tap(find.byKey(const Key('desk.phase.working')));
    await settle(tester);
    expect(only, findsOneWidget);
    expect(find.byKey(const Key('desk.s.a')), findsOneWidget);
    final name = find.descendant(of: only, matching: find.text('Al lavoro'));
    expect(tester.getSize(name).width, greaterThan(60));
    await tester.tap(only);
    await settle(tester);
    expect(only, findsNothing);

    await aside(tester);
    await tester.tap(
      find.descendant(of: agents, matching: find.byType(InkWell)).first,
    );
    await settle(tester);
    expect(only, findsOneWidget);
    await tester.pump(const Duration(seconds: 61));
    await settle(tester);
    expect(only, findsNothing);

    // Chi si filtrava non lavora più: il filtro se ne va con lui.
    await aside(tester);
    await tester.tap(find.byKey(const Key('desk.phase.working')));
    await settle(tester);
    expect(only, findsOneWidget);
    for (final id in <String>['s.a', 's.b', 's.c']) {
      hub.raiseApprovalRequest(sessionId: id, action: 'ls');
    }
    await settle(tester);
    expect(only, findsNothing);
    for (final id in <String>['s.a', 's.b', 's.c']) {
      hub.resolveApprovalRequest(id);
    }
    await tester.pump(const Duration(seconds: 3));
    await settle(tester);

    while (agents.hitTestable().evaluate().isEmpty) {
      await aside(tester);
    }
    hub.raiseApprovalRequest(sessionId: 's.b', action: 'pwd');
    await settle(tester);
    expect(find.byKey(const Key('card.approve.s.b')), findsOneWidget);
    await closeHome(tester, container);
  });

  group('un lavoro aperto', () {
    const id = 'totum.session.3';
    final spoken = find.byKey(const Key('spoken.text'));
    final send = find.byKey(const Key('detail.send'));
    final mic = find.byKey(const Key('detail.mic'));

    Future<(ProviderContainer, FakeDictationEngine, CountingChannel)> open(
      WidgetTester tester,
    ) async {
      listen(tester);
      final hub = ScenarioHub();
      addTearDown(hub.transport.close);
      final engine = FakeDictationEngine();
      final channel = CountingChannel(FixtureChannel(hub.transport));
      final container = await pumpHome(
        tester,
        size: const Size(474, 419),
        transport: channel,
        overrides: <Override>[
          dictationEngineProvider.overrideWithValue(engine),
        ],
      );
      container.read(totumProvider.notifier).setSheet(const DetailSheet(id));
      await settle(tester);
      return (container, engine, channel);
    }

    testWidgets('si risponde a voce, e parte solo con «Invia»', (tester) async {
      final (container, engine, channel) = await open(tester);
      expect(find.byType(TextField), findsNothing);
      await press(tester, mic);
      engine.emitPartial('Usa la seconda');
      await settle(tester);
      expect(tester.widget<Text>(spoken).data, 'Usa la seconda');
      engine.emitFinal('Usa la seconda.');
      await settle(tester);
      expect(channel.commands, isEmpty);
      expect(tester.takeException(), isNull);
      await press(tester, send);
      expect(channel.commands, hasLength(1));
      expect(spoken, findsNothing);
      await closeHome(tester, container);
    });

    testWidgets('«Annulla» butta ciò che si è detto', (tester) async {
      final (container, engine, channel) = await open(tester);
      await press(tester, mic);
      engine.emitFinal('Lascia stare.');
      await settle(tester);
      await press(tester, find.byKey(const Key('spoken.cancel')));
      expect(spoken, findsNothing);
      expect(mic, findsOneWidget);
      expect(container.read(totumProvider).drafts[id] ?? '', isEmpty);
      expect(channel.commands, isEmpty);
      await closeHome(tester, container);
    });

    testWidgets('una bozza scritta a telefono aperto si ritrova', (
      tester,
    ) async {
      final (container, _, _) = await open(tester);
      final notifier = container.read(totumProvider.notifier)..closeSheet();
      await settle(tester);
      notifier
        ..updateDraft(id, 'Scritta prima')
        ..setSheet(const DetailSheet(id));
      await settle(tester);
      expect(tester.widget<Text>(spoken).data, 'Scritta prima');
      // «Annulla» la lascia com'era.
      await press(tester, find.byKey(const Key('spoken.cancel')));
      expect(spoken, findsNothing);
      expect(container.read(totumProvider).drafts[id], 'Scritta prima');
      await closeHome(tester, container);
    });

    testWidgets('dopo un minuto si torna al display, ma non mentre si parla', (
      tester,
    ) async {
      final (container, engine, _) = await open(tester);
      SheetState? sheet() => container.read(totumProvider).sheet;
      await press(tester, mic);
      engine.emitPartial('Aspetta');
      await tester.pump(const Duration(seconds: 61));
      expect(sheet(), isA<DetailSheet>());
      engine.emitFinal('Aspetta.');
      await settle(tester);
      await tester.pump(const Duration(seconds: 61));
      await settle(tester);
      expect(sheet(), isNull);
      expect(container.read(totumProvider).drafts[id], 'Aspetta.');
      await closeHome(tester, container);
    });
  });

  testWidgets('il codice sta in una riga, e si apre', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: italianLanguage(),
        child: const TotumApp(
          home: Scaffold(
            body: DeskTheme(
              type: TotumType(title: 24, body: 24, small: 19),
              child: MarkdownView('Fatto.\n\n```\nuno\ndue\n```'),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Codice, 2 righe'), findsOneWidget);
    expect(find.text('uno\ndue'), findsNothing);
    await tester.tap(find.byKey(const Key('code.fold')));
    await tester.pump();
    expect(find.text('uno\ndue'), findsOneWidget);
  });

  test('i tasti stanno alla larga dalle fotocamere', () {
    // Le proporzioni del Flip, se il telefono non dice dove sono.
    final guessed = coverStrip(const MediaQueryData(size: _outer));
    expect(guessed.height, closeTo(96, 2));
    expect(guessed.free, closeTo(232, 2));
    // Dove il telefono le dice.
    final told = coverStrip(
      const MediaQueryData(
        size: _outer,
        displayFeatures: <DisplayFeature>[
          DisplayFeature(
            bounds: Rect.fromLTRB(260, 340, 474, 428),
            type: DisplayFeatureType.cutout,
            state: DisplayFeatureState.unknown,
          ),
        ],
      ),
    );
    expect(told.height, 94);
    expect(told.free, 254);
    // Il sistema le ha già lasciate fuori dalla finestra.
    final spared = coverStrip(const MediaQueryData(size: Size(474, 330)));
    expect(spared.free, 474);
    expect(spared.height, lessThan(60));
  });
}
