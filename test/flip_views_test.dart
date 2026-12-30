// Il telefono a conchiglia: la vista segue da sola la posizione, e in
// ciascuna si vede chi aspetta con i tasti per rispondere.

import 'dart:ui' show DisplayFeature, DisplayFeatureState, DisplayFeatureType;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:totum_flutter/views/desk_board.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/state/hinge.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/transport/scenario_hub.dart';
import 'package:totum_flutter/views/flex_view.dart';
import 'package:totum_flutter/widgets/stable_tap.dart' show listTapSettle;

import 'support/fixture_channel.dart';
import 'support/home_harness.dart';
import 'support/scene.dart';

const Size _inner = Size(411, 960);
const Size _outer = Size(474, 420);

const DisplayFeature _half = DisplayFeature(
  bounds: Rect.fromLTWH(0, 480, 411, 0),
  type: DisplayFeatureType.fold,
  state: DisplayFeatureState.postureHalfOpened,
);

const SessionQuestion _question = SessionQuestion(
  text: 'Quale colore?',
  options: <QuestionOption>[
    QuestionOption(label: 'Rosso'),
    QuestionOption(label: 'Verde'),
    QuestionOption(label: 'Blu'),
  ],
);

final Finder _pages = find.byKey(const Key('cover.pages'));
final Finder _bottom = find.byKey(const Key('flex.bottom'));
final Finder _top = find.byKey(const Key('flex.top'));

Finder _in(Finder where, Finder what) =>
    find.descendant(of: where, matching: what);

Finder _card(String id) => find.byKey(Key('card.$id'));
Finder _approve(String id) => find.byKey(Key('card.approve.$id'));

Future<void> _swipe(WidgetTester tester) async {
  await tester.fling(_pages, const Offset(-300, 0), 1200);
  await tester.pumpAndSettle(const Duration(milliseconds: 50));
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  late ScenarioHub hub;
  late ValueNotifier<List<DisplayFeature>> fold;

  Future<List<String>> pump(WidgetTester tester, Size size) async {
    hub = ScenarioHub();
    addTearDown(hub.transport.close);
    fold = ValueNotifier<List<DisplayFeature>>(const <DisplayFeature>[]);
    addTearDown(fold.dispose);
    final container = await pumpHome(
      tester,
      size: size,
      fold: fold,
      transport: CountingChannel(FixtureChannel(hub.transport)),
    );
    await settle(tester);
    return <String>[
      for (final s in container.read(totumProvider).visible)
        if (s.needsPerson) s.id,
    ];
  }

  testWidgets('chiuso, piegato, aperto: la vista cambia da sola e resta sul '
      'lavoro scelto', (tester) async {
    final waiting = await pump(tester, _outer);
    expect(_pages, findsOneWidget);
    await _swipe(tester);
    expect(_card(waiting[1]).hitTestable(), findsOneWidget);

    // Si apre a metà: sotto la piega c'è lo stesso lavoro.
    tester.view.physicalSize = _inner;
    fold.value = const <DisplayFeature>[_half];
    await settle(tester);
    expect(find.byType(FlexView), findsOneWidget);
    expect(_in(_bottom, _card(waiting[1])), findsOneWidget);

    // Tutto aperto: l'elenco di ogni telefono.
    fold.value = const <DisplayFeature>[];
    await settle(tester);
    expect(find.byType(FlexView), findsNothing);
    expect(_pages, findsNothing);
    expect(fullHome, findsOneWidget);

    // Si richiude, e fuori c'è ancora lui.
    tester.view.physicalSize = _outer;
    await settle(tester);
    expect(_card(waiting[1]).hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('sullo schermo esterno i tasti si vedono senza scorrere', (
    tester,
  ) async {
    final waiting = await pump(tester, _outer);
    final key = tester.getRect(_approve(waiting.first));
    expect(key.bottom, lessThan(_outer.height));
    expect(_approve(waiting.first).hitTestable(), findsOneWidget);
    // Gli altri lavori stanno in fondo, senza ripetere chi aspetta.
    for (var i = 0; i < waiting.length; i++) {
      await _swipe(tester);
    }
    final others = find.byType(DeskBoard);
    expect(others, findsOneWidget);
    for (final id in waiting) {
      expect(_in(others, _card(id)), findsNothing);
    }
  });

  testWidgets('una domanda con tre risposte sta intera sullo schermo esterno', (
    tester,
  ) async {
    final hub = ScenarioHub(journal: const <ProtocolMessage>[]);
    addTearDown(hub.transport.close);
    final channel = CountingChannel(FixtureChannel(hub.transport));
    final container = await pumpHome(tester, size: _outer, transport: channel);
    final scene = Scene(tester, hub, channel, container);
    await scene.ask(const <SessionQuestion>[_question]);
    for (var i = 0; i < 3; i++) {
      final option = find.byKey(const Key('card.$sceneId.option.0'));
      expect(option, findsOneWidget);
      final rect = tester.getRect(find.byKey(Key('card.$sceneId.option.$i')));
      final reply = tester.getRect(
        find.byKey(const Key('card.reply.$sceneId')),
      );
      expect(rect.bottom, lessThanOrEqualTo(reply.top));
    }
    await press(tester, find.byKey(const Key('card.$sceneId.option.1')));
    expect(channel.decisions, 1);
    await scene.close();
  });

  testWidgets('risposto a uno, al suo posto viene il prossimo, e un secondo '
      'tocco non lo approva', (tester) async {
    final hub = ScenarioHub(journal: const <ProtocolMessage>[]);
    addTearDown(hub.transport.close);
    final channel = CountingChannel(FixtureChannel(hub.transport));
    final container = await pumpHome(tester, size: _outer, transport: channel);
    hub
      ..raiseApprovalRequest(sessionId: 's.a', action: 'ls')
      ..raiseApprovalRequest(sessionId: 's.b', action: 'pwd');
    await settle(tester);
    await tester.pump(listTapSettle);
    final first = _approve('s.a').hitTestable().evaluate().isEmpty
        ? 's.b'
        : 's.a';
    final next = first == 's.a' ? 's.b' : 's.a';
    final place = tester.getCenter(_approve(first));
    await tester.tapAt(place);
    await waitFor(
      tester,
      () => _approve(next).hitTestable().evaluate().isNotEmpty,
      because: 'il prossimo al suo posto',
    );
    expect(_card(first).hitTestable(), findsNothing);
    final before = channel.commands.length;
    await tester.tapAt(place);
    await tester.pump(const Duration(milliseconds: 50));
    expect(channel.commands, hasLength(before));
    await closeHome(tester, container);
  });

  testWidgets('a 90 gradi la vista si divide anche se il sistema non segnala '
      'la piega', (tester) async {
    tester.view.display
      ..size = _inner
      ..devicePixelRatio = 1;
    addTearDown(tester.view.display.reset);
    await pump(tester, _inner);
    Future<void> hinge(double angle) async {
      await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
        hingeChannel.name,
        const StandardMethodCodec().encodeMethodCall(
          MethodCall('angle', angle),
        ),
        (_) {},
      );
      await settle(tester);
    }

    await hinge(180);
    expect(find.byType(FlexView), findsNothing);
    await hinge(90);
    expect(find.byType(FlexView), findsOneWidget);
    expect(tester.getRect(_bottom).top, closeTo(_inner.height / 2, 12));
    await hinge(180);
    expect(find.byType(FlexView), findsNothing);
    expect(fullHome, findsOneWidget);
  });

  group('la cerniera', () {
    List<DisplayFeature> at(
      double? angle, {
      List<DisplayFeature> features = const <DisplayFeature>[],
      Size window = _inner,
      Size display = _inner,
    }) => foldsWithHinge(
      features,
      angle: angle,
      window: window,
      display: display,
    );

    test('usa il posto della piega che il sistema dà per piatta', () {
      const flat = DisplayFeature(
        bounds: Rect.fromLTWH(0, 470, 411, 10),
        type: DisplayFeatureType.fold,
        state: DisplayFeatureState.postureFlat,
      );
      expect(findFlexFold(at(90, features: const [flat]))?.bounds, flat.bounds);
      expect(findFlexFold(at(180, features: const [flat])), isNull);
    });

    test('non divide un libro, uno schermo diviso o una finestra coricata', () {
      const book = DisplayFeature(
        bounds: Rect.fromLTWH(420, 0, 0, 900),
        type: DisplayFeatureType.fold,
        state: DisplayFeatureState.postureFlat,
      );
      const square = Size(840, 900);
      expect(
        findFlexFold(
          at(90, features: const [book], window: square, display: square),
        ),
        isNull,
      );
      expect(at(90, window: square, display: square), isEmpty);
      expect(at(90, window: const Size(411, 480)), isEmpty);
      expect(at(90, window: _inner.flipped, display: _inner.flipped), isEmpty);
      expect(at(null), isEmpty);
    });
  });

  testWidgets('piegato: sopra si sceglie, sotto si risponde', (tester) async {
    final waiting = await pump(tester, _inner);
    fold.value = const <DisplayFeature>[_half];
    await settle(tester);
    for (final id in waiting) {
      expect(_in(_top, _approve(id)), findsNothing);
    }
    expect(_in(_bottom, _approve(waiting[0])).hitTestable(), findsOneWidget);
    await tester.tap(_in(_top, _card(waiting[1])));
    await settle(tester);
    expect(_in(_bottom, _card(waiting[1])), findsOneWidget);
    expect(find.byKey(const Key('detail.back')), findsNothing);
  });

  test('un monitor collegato al telefono non è lo schermo esterno', () {
    expect(
      resolveMobileMode(
        window: const Size(1280, 720),
        flexPosture: false,
        externalDisplay: true,
      ),
      MobileMode.full,
    );
  });
}
