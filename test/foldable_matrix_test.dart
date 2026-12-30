import 'dart:ui' show DisplayFeature, DisplayFeatureState, DisplayFeatureType, SemanticsAction;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:totum_flutter/identity/device_unlock.dart';
import 'package:totum_flutter/main.dart';
import 'package:totum_flutter/models/models.dart';
import 'package:totum_flutter/notifications/notification_center.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/theme/totum_theme.dart';
import 'package:totum_flutter/transport/fixture_transport.dart';
import 'package:totum_flutter/transport/scenario_hub.dart';
import 'package:totum_flutter/transport/totum_transport.dart';
import 'package:totum_flutter/views/flex_view.dart';
import 'package:totum_flutter/voice/dictation.dart';
import 'package:totum_flutter/voice/voice_platform.dart';

import 'support/home_harness.dart' 
    show coverHome, fullHome, inWork, press, workKey;
import 'support/fake_dictation_engine.dart';
import 'support/fake_notification_center.dart';
import 'support/language_harness.dart';

const _digest =
    'abcdef0123456789abcdef0123456789abcdef0123456789abcdef0123456789';

const DisplayFeature _tabletopFold = DisplayFeature(
  bounds: Rect.fromLTWH(0, 380, 390, 36),
  type: DisplayFeatureType.hinge,
  state: DisplayFeatureState.postureHalfOpened,
);

const DisplayFeature _shiftedFold = DisplayFeature(
  bounds: Rect.fromLTWH(0, 320, 390, 36),
  type: DisplayFeatureType.hinge,
  state: DisplayFeatureState.postureHalfOpened,
);

/// Trasporto reale del fixture con il solo `commandSubmit` trattenuto: serve a
/// provare invio, conferma e rinvio senza trasformare una richiesta pendente.
final class _HoldingTransport implements TotumTransport, ChannelGrantSource {
  _HoldingTransport(this.inner);

  final FixtureTransport inner;
  final List<Map<String, Object?>> commands = <Map<String, Object?>>[];

  @override
  bool get isConnected => inner.isConnected;

  @override
  ControllerGrantConfig get grants => inner.grants;

  @override
  int get grantRevision => 1;

  @override
  String get hubName => 'Hub di prova';

  @override
  Future<void> connect() => inner.connect();

  @override
  Future<void> close() => inner.close();

  @override
  Future<Map<String, Object?>?> receive() => inner.receive();

  @override
  Future<void> send(Map<String, Object?> document) async {
    if (document['type'] == 'commandSubmit') {
      commands.add(document);
      return;
    }
    await inner.send(document);
  }
}

ProviderContainer _containerFor(_HoldingTransport transport) {
  return ProviderContainer(
    overrides: [
      // Il tema scuro come nelle golden: l'app di default segue il sistema.
      appThemeProvider.overrideWithBuild((ref, _) => AppTheme.dark),
      totumTransportProvider.overrideWithValue(transport),
      deviceUnlockProvider.overrideWithValue(
        DeviceUnlock(
          authenticate: ({
            required localizedReason,
            required biometricOnly,
          }) async =>
              true,
        ),
      ),
      // La dettatura passa da un motore finto: nessuna prova parla col plugin.
      dictationEngineProvider.overrideWithValue(FakeDictationEngine()),
      voicePlatformProvider.overrideWithValue(FakeVoicePlatform()),
      notificationCenterProvider.overrideWithValue(FakeNotificationCenter()),
      // L'app parla italiano, come l'app di prima delle lingue.
      ...italianLanguage(),
    ],
  );
}

final class _Surface {
  _Surface({
    List<DisplayFeature> features = const <DisplayFeature>[],
    EdgeInsets viewInsets = EdgeInsets.zero,
    this.textScaler = TextScaler.noScaling,
    this.disableAnimations = false,
  })  : features = ValueNotifier<List<DisplayFeature>>(features),
        viewInsets = ValueNotifier<EdgeInsets>(viewInsets);

  final ValueNotifier<List<DisplayFeature>> features;
  final ValueNotifier<EdgeInsets> viewInsets;
  final TextScaler textScaler;
  final bool disableAnimations;

  void dispose() {
    features.dispose();
    viewInsets.dispose();
  }
}

Widget _harness(
  ProviderContainer container,
  _Surface surface,
) {
  final view = WidgetsBinding.instance.platformDispatcher.views.first;
  return UncontrolledProviderScope(
    container: container,
    // L'app vera (`TotumApp`), con la lingua letta dallo stato.
    child: TotumApp(
      builder: (context, child) => ListenableBuilder(
        listenable: Listenable.merge([surface.features, surface.viewInsets]),
        builder: (context, _) {
          return MediaQuery(
            data: MediaQueryData.fromView(view).copyWith(
              displayFeatures: surface.features.value,
              viewInsets: surface.viewInsets.value,
              textScaler: surface.textScaler,
              disableAnimations: surface.disableAnimations,
            ),
            child: child!,
          );
        },
      ),
    ),
  );
}

Future<void> _waitFor(
  WidgetTester tester,
  bool Function() condition, {
  int attempts = 300,
}) async {
  for (var i = 0; i < attempts; i++) {
    await tester.pump(const Duration(milliseconds: 20));
    if (condition()) return;
  }
  fail('condizione non raggiunta');
}

Future<void> _holdFor(
  WidgetTester tester,
  String label, {
  Duration hold = const Duration(milliseconds: 950),
}) async {
  final target = find.text(label);
  expect(target, findsOneWidget);
  await tester.ensureVisible(target);
  await tester.pump();
  final gesture = await tester.startGesture(tester.getCenter(target));
  await tester.pump(const Duration(milliseconds: 50));
  await tester.pump(hold);
  await gesture.up();
  await tester.pump(const Duration(milliseconds: 80));
}

Future<void> _openConfirmation(WidgetTester tester, _Mode mode) async {
  if (mode == _Mode.full) {
    await tester.tap(find.text('Distribuisci migrazione'));
    await _pumpFrames(tester);
  }
  await press(tester, workKey('approve'));
  expect(find.text('Tieni premuto per approvare'), findsOneWidget);
}

Future<void> _pumpFrames(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 80));
  await tester.pump(const Duration(milliseconds: 260));
}

enum _Mode { full, cover, flex }

Future<({ScenarioHub hub, _HoldingTransport transport, ProviderContainer container})>
    _pumpWithRequest(
  WidgetTester tester,
  _Mode mode, {
  RiskClass risk = RiskClass.high,
  RiskBasis riskBasis = RiskBasis.reported,
  ControllerGrantConfig grants = ControllerGrantConfig.localTest,
}) async {
  final hub = ScenarioHub(
    journal: const <ProtocolMessage>[],
    grants: grants,
  );
  hub.raiseApprovalRequest(
    sessionId: 'totum.session.fold',
    action: 'Distribuisci migrazione',
    risk: risk,
    riskBasis: riskBasis,
  );
  final transport = _HoldingTransport(hub.transport);
  addTearDown(transport.close);
  final surface = _Surface(
    features: mode == _Mode.flex
        ? const <DisplayFeature>[_tabletopFold]
        : const <DisplayFeature>[],
  );
  final size = mode == _Mode.cover
      ? const Size(390, 360)
      : const Size(390, 844);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final container = _containerFor(transport);
  addTearDown(container.dispose);
  addTearDown(surface.dispose);
  await tester.pumpWidget(_harness(container, surface));
  await _waitFor(
    tester,
    () =>
        container.read(totumProvider).connectionState ==
            ConnectionLifecycleState.streaming &&
        container.read(totumProvider).sessions.any(
              (s) => s.id == 'totum.session.fold' && s.request != null,
            ),
  );
  await tester.pump(const Duration(milliseconds: 260));
  return (hub: hub, transport: transport, container: container);
}

List<ProtocolMessage> _inputJournal() => <ProtocolMessage>[
      SessionUpdateMessage(
        envelope: const Envelope(
          surface: ApiSurface.controller,
          version: ProtocolVersion.v1_0,
          id: 'totum.event.in1.session',
          type: 'sessionUpdate',
        ),
        session: const SessionView(
          sessionId: 'totum.session.in1',
          productId: 'codex',
          projectId: 'proj.one',
          revision: 1,
          mode: SessionMode.managed,
          state: ProtocolSessionState.input,
          capabilities: <String>['readStatus', 'decideInput', 'reply'],
        ),
      ),
      RequestUpdateMessage(
        envelope: const Envelope(
          surface: ApiSurface.controller,
          version: ProtocolVersion.v1_0,
          id: 'totum.event.in1.request',
          type: 'requestUpdate',
        ),
        request: const RequestDescriptor(
          requestId: 'req.in1',
          sessionId: 'totum.session.in1',
          sessionRevision: 1,
          kind: RequestKind.input,
          action: StructuredAction(
            description: 'Quale ambiente preferisci?',
            digest: _digest,
          ),
          risk: RiskClass.low,
          riskBasis: RiskBasis.reported,
          reportedRisk: RiskClass.low,
        ),
        state: RequestState.pending,
        revision: 1,
      ),
      SessionUpdateMessage(
        envelope: const Envelope(
          surface: ApiSurface.controller,
          version: ProtocolVersion.v1_0,
          id: 'totum.event.in2.session',
          type: 'sessionUpdate',
        ),
        session: const SessionView(
          sessionId: 'totum.session.in2',
          productId: 'claude-code',
          projectId: 'proj.two',
          revision: 1,
          mode: SessionMode.managed,
          state: ProtocolSessionState.input,
          capabilities: <String>['readStatus', 'decideInput', 'reply'],
        ),
      ),
      RequestUpdateMessage(
        envelope: const Envelope(
          surface: ApiSurface.controller,
          version: ProtocolVersion.v1_0,
          id: 'totum.event.in2.request',
          type: 'requestUpdate',
        ),
        request: const RequestDescriptor(
          requestId: 'req.in2',
          sessionId: 'totum.session.in2',
          sessionRevision: 1,
          kind: RequestKind.input,
          action: StructuredAction(
            description: 'Confermi il rilascio?',
            digest: _digest,
          ),
          risk: RiskClass.low,
          riskBasis: RiskBasis.reported,
          reportedRisk: RiskClass.low,
        ),
        state: RequestState.pending,
        revision: 1,
      ),
    ];

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  for (final mode in _Mode.values) {
    testWidgets(
      '${mode.name}: richiesta high chiede conferma esplicita e invia un solo comando confermato',
      (tester) async {
        final env = await _pumpWithRequest(tester, mode);
        await _openConfirmation(tester, mode);
        await _holdFor(tester, 'Tieni premuto per approvare');
        await _pumpFrames(tester);

        expect(env.transport.commands, hasLength(1));
        final doc = env.transport.commands.single;
        final body = doc['command']! as Map<String, Object?>;
        expect(body['kind'], 'approve');
        expect(body['confirmed'], isTrue);
        expect(body['requestRevision'], 1);
        expect(body['actionDigest'], _digest);

        // Una seconda pressione non produce un nuovo comando.
        await tester.pump(const Duration(milliseconds: 200));
        expect(env.transport.commands, hasLength(1));
      },
    );

    testWidgets(
      '${mode.name}: grant insufficiente toglie la decisione e ne dice il motivo',
      (tester) async {
        final env = await _pumpWithRequest(
          tester,
          mode,
          grants: const ControllerGrantConfig(maxClass: RiskClass.medium),
        );
        expect(env.transport.commands, isEmpty);
        expect(workKey('approve'), findsNothing);
        expect(workKey('reject'), findsNothing);
        env.container
            .read(totumProvider.notifier)
            .setSheet(const DetailSheet('totum.session.fold'));
        await _pumpFrames(tester);
        // Socchiuso la pagina non c'è: il motivo si legge una volta sola.
        final reason = find.textContaining('Rischio troppo alto');
        expect(
          mode == _Mode.flex ? reason : inWork(reason),
          findsOneWidget,
        );
        expect(workKey('approve'), findsNothing);
        expect(workKey('reject'), findsNothing);
        expect(env.transport.commands, isEmpty);
      },
    );
  }

  testWidgets(
      'la conferma sensibile si annulla quando cambia la geometria del display e non invia nulla',
      (tester) async {
    final hub = ScenarioHub(journal: const <ProtocolMessage>[]);
    hub.raiseApprovalRequest(
      sessionId: 'totum.session.fold',
      action: 'Distribuisci migrazione',
      risk: RiskClass.high,
    );
    final transport = _HoldingTransport(hub.transport);
    addTearDown(transport.close);
    final surface = _Surface(features: const <DisplayFeature>[_tabletopFold]);
    final container = _containerFor(transport);
    addTearDown(container.dispose);
    addTearDown(surface.dispose);
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(_harness(container, surface));
    await _waitFor(
      tester,
      () =>
          container.read(totumProvider).connectionState ==
              ConnectionLifecycleState.streaming &&
          container.read(totumProvider).sessions.any(
                (s) => s.id == 'totum.session.fold' && s.request != null,
              ),
    );
    await _pumpFrames(tester);

    await press(tester, workKey('approve'));
    final target = find.text('Tieni premuto per approvare');
    await tester.ensureVisible(target);
    await tester.pump();
    final gesture = await tester.startGesture(tester.getCenter(target));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 450));

    surface.features.value = const <DisplayFeature>[_shiftedFold];
    await tester.pump(const Duration(milliseconds: 80));
    await tester.pump(const Duration(milliseconds: 700));
    await gesture.up();
    await _pumpFrames(tester);

    expect(transport.commands, isEmpty);
    expect(find.text('Tieni premuto per approvare'), findsOneWidget);

    await _holdFor(tester, 'Tieni premuto per approvare');
    await _pumpFrames(tester);
    expect(transport.commands, hasLength(1));
  });

  testWidgets(
      'la conferma sensibile si annulla quando l\'app passa in background e non invia nulla',
      (tester) async {
    final env = await _pumpWithRequest(tester, _Mode.cover);
    await _openConfirmation(tester, _Mode.cover);
    final target = find.text('Tieni premuto per approvare');
    await tester.ensureVisible(target);
    await tester.pump();
    final gesture = await tester.startGesture(tester.getCenter(target));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 450));

    tester.binding.handleAppLifecycleStateChanged(
      AppLifecycleState.inactive,
    );
    await tester.pump(const Duration(milliseconds: 80));
    await tester.pump(const Duration(milliseconds: 700));
    await gesture.up();
    await tester.pump(const Duration(milliseconds: 80));

    expect(env.transport.commands, isEmpty);
    expect(find.text('Tieni premuto per approvare'), findsOneWidget);

    tester.binding.handleAppLifecycleStateChanged(
      AppLifecycleState.resumed,
    );
    await _pumpFrames(tester);
    await _holdFor(tester, 'Tieni premuto per approvare');
    await _pumpFrames(tester);
    expect(env.transport.commands, hasLength(1));
  });

  testWidgets(
      'un comando in volo attraversa il cambio Flex→Full e la ripresa dello stream lo ripresenta con lo stesso identificativo',
      (tester) async {
    final hub = ScenarioHub(journal: const <ProtocolMessage>[]);
    hub.raiseApprovalRequest(
      sessionId: 'totum.session.fold',
      action: 'Distribuisci migrazione',
      risk: RiskClass.low,
    );
    final transport = _HoldingTransport(hub.transport);
    addTearDown(transport.close);
    final surface = _Surface(features: const <DisplayFeature>[_tabletopFold]);
    final container = _containerFor(transport);
    addTearDown(container.dispose);
    addTearDown(surface.dispose);
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(_harness(container, surface));
    await _waitFor(
      tester,
      () =>
          container.read(totumProvider).connectionState ==
              ConnectionLifecycleState.streaming &&
          container.read(totumProvider).sessions.any(
                (s) => s.id == 'totum.session.fold' && s.request != null,
              ),
    );
    await _pumpFrames(tester);
    expect(find.byType(FlexView), findsOneWidget);

    await press(tester, workKey('approve'));
    expect(transport.commands, hasLength(1));
    final first = transport.commands.single;

    surface.features.value = const <DisplayFeature>[];
    await _pumpFrames(tester);
    expect(fullHome, findsOneWidget);
    expect(transport.commands, hasLength(1));

    final cursor = container.read(totumProvider).cursor;
    expect(cursor, isNotNull);
    hub.transport.emitProtocolMessage(
      StreamResumedMessage(
        envelope: const Envelope(
          surface: ApiSurface.controller,
          version: ProtocolVersion.v1_0,
          id: 'hub.test.resumed',
          type: 'streamResumed',
          correlationId: 'hub.test.resumed',
        ),
        cursor: cursor!,
        upToDate: true,
      ),
    );
    await _waitFor(tester, () => transport.commands.length >= 2);
    final again = transport.commands[1];
    expect(again['commandId'], first['commandId']);
    expect(again['command'], first['command']);
    expect(transport.commands, hasLength(2));
  });

  testWidgets(
      'bozza e destinatario sopravvivono alla chiusura del foglio e al cambio Full→Flex; l\'invio svuota la bozza',
      (tester) async {
    final hub = ScenarioHub(journal: _inputJournal());
    final transport = _HoldingTransport(hub.transport);
    addTearDown(transport.close);
    final surface = _Surface();
    final container = _containerFor(transport);
    addTearDown(container.dispose);
    addTearDown(surface.dispose);
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(_harness(container, surface));
    await _waitFor(
      tester,
      () =>
          container.read(totumProvider).connectionState ==
              ConnectionLifecycleState.streaming &&
          container.read(totumProvider).sessions.length == 2,
    );
    await _pumpFrames(tester);
    expect(fullHome, findsOneWidget);

    container
        .read(totumProvider.notifier)
        .setSheet(const DetailSheet('totum.session.in2'));
    await _pumpFrames(tester);
    await tester.enterText(
      find.byKey(const Key('detail.reply')),
      'bozza per Claude',
    );
    await tester.pump();
    expect(
      container.read(totumProvider).drafts['totum.session.in2'],
      'bozza per Claude',
    );
    expect(transport.commands, isEmpty);

    container.read(totumProvider.notifier).setSheet(null);
    await _pumpFrames(tester);
    expect(find.byType(TextField), findsNothing);

    surface.features.value = const <DisplayFeature>[_tabletopFold];
    await _pumpFrames(tester);
    expect(find.byType(FlexView), findsOneWidget);

    container
        .read(totumProvider.notifier)
        .setSheet(const DetailSheet('totum.session.in2'));
    await _pumpFrames(tester);
    // La bozza è com'era.
    expect(
      find.widgetWithText(TextField, 'bozza per Claude'),
      findsOneWidget,
    );

    await press(tester, workKey('send'));
    await _waitFor(tester, () => transport.commands.isNotEmpty);
    await _pumpFrames(tester);

    expect(transport.commands, hasLength(1));
    final command = transport.commands.single['command']! as Map<String, Object?>;
    expect(command['kind'], 'reply');
    expect(command['requestId'], 'req.in2');
    expect(command['text'], 'bozza per Claude');
    expect(
      container.read(totumProvider).drafts.containsKey('totum.session.in2'),
      isFalse,
    );
  });

  testWidgets(
      'TalkBack e VoiceOver attivano la conferma sensibile con l\'azione semantica e trovano le azioni principali',
      (tester) async {
    final handle = tester.ensureSemantics();
    final env = await _pumpWithRequest(tester, _Mode.full);
    expect(
      find
          .semantics
          .byLabel('Approva')
          .evaluate()
          .single
          .getSemanticsData()
          .hasAction(SemanticsAction.tap),
      isTrue,
    );
    await _openConfirmation(tester, _Mode.full);
    final confirm = find.semantics.byLabel('Conferma esplicita per approvare');
    expect(confirm, findsOne);
    expect(
      confirm
          .evaluate()
          .single
          .getSemanticsData()
          .hasAction(SemanticsAction.tap),
      isTrue,
    );
    expect(
      find
          .semantics
          .byLabel('Annulla conferma')
          .evaluate()
          .single
          .getSemanticsData()
          .hasAction(SemanticsAction.tap),
      isTrue,
    );
    // La prima attivazione prepara la conferma e non invia nulla: la
    // conferma accessibile mantiene due passi, come la pressione prolungata.
    tester.semantics.tap(confirm);
    await _pumpFrames(tester);
    expect(env.transport.commands, isEmpty);
    expect(
      confirm.evaluate().single.getSemanticsData().hint,
      contains('Attiva ancora per confermare'),
    );

    // La seconda attivazione conferma, una volta sola.
    tester.semantics.tap(confirm);
    await _pumpFrames(tester);
    expect(env.transport.commands, hasLength(1));
    final command =
        env.transport.commands.single['command']! as Map<String, Object?>;
    expect(command['kind'], 'approve');
    expect(command['confirmed'], isTrue);
    handle.dispose();
  });

  testWidgets(
      'area larga e finestra divisa restano Full con contenuto limitato e centrato',
      (tester) async {
    final hub = ScenarioHub(journal: const <ProtocolMessage>[]);
    hub.raiseApprovalRequest(
      sessionId: 'totum.session.wide',
      action: 'Azione su finestra larga',
      risk: RiskClass.low,
    );
    final transport = _HoldingTransport(hub.transport);
    addTearDown(transport.close);
    final surface = _Surface();
    final container = _containerFor(transport);
    addTearDown(container.dispose);
    addTearDown(surface.dispose);
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(_harness(container, surface));
    await _waitFor(
      tester,
      () =>
          container.read(totumProvider).connectionState ==
              ConnectionLifecycleState.streaming &&
          container.read(totumProvider).sessions.isNotEmpty,
    );
    await _pumpFrames(tester);
    expect(fullHome, findsOneWidget);
    expect(coverHome, findsNothing);
    final wideContent = tester.getRect(find.byKey(const Key('full.content')));
    expect(wideContent.width, 560);
    expect(wideContent.left, 320);
    expect(find.text('Azione su finestra larga'), findsWidgets);

    tester.view.physicalSize = const Size(420, 700);
    await _pumpFrames(tester);
    expect(fullHome, findsOneWidget);
    expect(coverHome, findsNothing);
    final splitContent = tester.getRect(find.byKey(const Key('full.content')));
    expect(splitContent.width, 396);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'la ricreazione del processo riparte dallo snapshot e non mostra stato o bozze stale',
      (tester) async {
    final hubA = ScenarioHub(journal: _inputJournal());
    final transportA = _HoldingTransport(hubA.transport);
    addTearDown(transportA.close);
    final surfaceA = _Surface();
    final containerA = _containerFor(transportA);
    addTearDown(containerA.dispose);
    addTearDown(surfaceA.dispose);
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(_harness(containerA, surfaceA));
    await _waitFor(
      tester,
      () =>
          containerA.read(totumProvider).connectionState ==
              ConnectionLifecycleState.streaming &&
          containerA.read(totumProvider).sessions.length == 2,
    );
    await _pumpFrames(tester);
    containerA
        .read(totumProvider.notifier)
        .setSheet(const DetailSheet('totum.session.in1'));
    await _pumpFrames(tester);
    await tester.enterText(
      find.byKey(const Key('detail.reply')),
      'bozza del processo vecchio',
    );
    await tester.pump();
    expect(containerA.read(totumProvider).drafts, isNotEmpty);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();

    final hubB = ScenarioHub(journal: const <ProtocolMessage>[]);
    hubB.raiseApprovalRequest(
      sessionId: 'totum.session.fresh',
      action: 'Azione del nuovo processo',
      risk: RiskClass.low,
    );
    final transportB = _HoldingTransport(hubB.transport);
    addTearDown(transportB.close);
    final surfaceB = _Surface();
    final containerB = _containerFor(transportB);
    addTearDown(containerB.dispose);
    addTearDown(surfaceB.dispose);
    await tester.pumpWidget(_harness(containerB, surfaceB));
    await _waitFor(
      tester,
      () =>
          containerB.read(totumProvider).connectionState ==
              ConnectionLifecycleState.streaming &&
          containerB.read(totumProvider).sessions.length == 1,
    );
    await _pumpFrames(tester);
    final state = containerB.read(totumProvider);
    expect(state.drafts, isEmpty);
    expect(state.sheet, isNull);
    expect(state.sessions.single.id, 'totum.session.fresh');
    expect(find.text('Azione del nuovo processo'), findsWidgets);
    expect(find.textContaining('bozza del processo vecchio'), findsNothing);
    expect(find.text('Claude Code · proj.two'), findsNothing);
  });

  testWidgets(
      'Cover stretta con testo ingrandito non va in overflow e raggiunge azioni e riepilogo',
      (tester) async {
    final hub = ScenarioHub(journal: const <ProtocolMessage>[]);
    hub.raiseApprovalRequest(
      sessionId: 'totum.session.fold',
      action: 'Distribuisci migrazione',
      risk: RiskClass.high,
    );
    final transport = _HoldingTransport(hub.transport);
    addTearDown(transport.close);
    final surface = _Surface(textScaler: const TextScaler.linear(1.6));
    final container = _containerFor(transport);
    addTearDown(container.dispose);
    addTearDown(surface.dispose);
    tester.view.physicalSize = const Size(320, 360);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(_harness(container, surface));
    await _waitFor(
      tester,
      () =>
          container.read(totumProvider).connectionState ==
              ConnectionLifecycleState.streaming &&
          container.read(totumProvider).sessions.any(
                (s) => s.id == 'totum.session.fold' && s.request != null,
              ),
    );
    await _pumpFrames(tester);
    expect(tester.takeException(), isNull);
    expect(coverHome, findsOneWidget);

    await tester.ensureVisible(find.text('Approva'));
    await press(tester, workKey('approve'));
    expect(tester.takeException(), isNull);
    expect(find.text('Tieni premuto per approvare'), findsOneWidget);

    container.read(totumProvider.notifier).setSheet(null);
    await _pumpFrames(tester);
    // Fino al riepilogo.
    for (var i = 0; i < 2; i++) {
      await tester.fling(
        find.byKey(const Key('cover.pages')),
        const Offset(-250, 0),
        1500,
      );
      await _pumpFrames(tester);
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
    }
    expect(find.byKey(const Key('desk.agents')), findsOneWidget);
  });

  testWidgets(
      'i filtri reggono zero, una e due sessioni mantenendo la selezione per identificativo',
      (tester) async {
    final hub = ScenarioHub(journal: const <ProtocolMessage>[]);
    hub.raiseApprovalRequest(
      sessionId: 'totum.session.a',
      action: 'Prima azione',
      risk: RiskClass.low,
    );
    hub.raiseApprovalRequest(
      sessionId: 'totum.session.b',
      action: 'Seconda azione',
      risk: RiskClass.low,
    );
    final transport = _HoldingTransport(hub.transport);
    addTearDown(transport.close);
    final surface = _Surface();
    final container = _containerFor(transport);
    addTearDown(container.dispose);
    addTearDown(surface.dispose);
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(_harness(container, surface));
    await _waitFor(
      tester,
      () =>
          container.read(totumProvider).connectionState ==
              ConnectionLifecycleState.streaming &&
          container.read(totumProvider).sessions.length == 2,
    );
    await _pumpFrames(tester);

    container.read(totumProvider.notifier).selectSession('totum.session.b');

    await tester.tap(find.byKey(const Key('home.filters')));
    await _pumpFrames(tester);
    await tester.tap(find.bySemanticsLabel('Ti aspettano: 2 lavori'));
    await _pumpFrames(tester);
    await tester.tap(find.text('Mostra 2 lavori'));
    await _pumpFrames(tester);

    hub.resolveApprovalRequest('totum.session.a');
    hub.resolveApprovalRequest('totum.session.b');
    await _waitFor(
      tester,
      () => container.read(totumProvider).visible.isEmpty,
    );
    await _pumpFrames(tester);
    expect(find.text('Nessun lavoro con questi filtri.'), findsOneWidget);

    await tester.tap(find.byKey(const Key('home.filters')));
    await _pumpFrames(tester);
    expect(find.bySemanticsLabel('Ti aspettano: 0 lavori'), findsOneWidget);
    await tester.tap(find.text('Azzera'));
    await _pumpFrames(tester);
    await tester.tap(find.text('Mostra 2 lavori').hitTestable());
    await _pumpFrames(tester);
    // Quella scelta prima del filtro, dovunque sia finita nell'elenco.
    expect(container.read(totumProvider).focused?.id, 'totum.session.b');
  });

  testWidgets(
      'con animazioni disattivate i tocchi restano istantanei ma la conferma sensibile richiede sempre la pressione piena',
      (tester) async {
    final hub = ScenarioHub(journal: const <ProtocolMessage>[]);
    hub.raiseApprovalRequest(
      sessionId: 'totum.session.fold',
      action: 'Distribuisci migrazione',
      risk: RiskClass.high,
    );
    final transport = _HoldingTransport(hub.transport);
    addTearDown(transport.close);
    final surface = _Surface(disableAnimations: true);
    final container = _containerFor(transport);
    addTearDown(container.dispose);
    addTearDown(surface.dispose);
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(_harness(container, surface));
    await _waitFor(
      tester,
      () =>
          container.read(totumProvider).connectionState ==
              ConnectionLifecycleState.streaming &&
          container.read(totumProvider).sessions.any(
                (s) => s.id == 'totum.session.fold' && s.request != null,
              ),
    );
    await _pumpFrames(tester);

    expect(tester.binding.hasScheduledFrame, isFalse);

    await _openConfirmation(tester, _Mode.full);
    final target = find.text('Tieni premuto per approvare');
    await tester.ensureVisible(target);
    await tester.pump();
    final gesture = await tester.startGesture(tester.getCenter(target));
    await tester.pump(const Duration(milliseconds: 500));
    await gesture.up();
    await tester.pump(const Duration(milliseconds: 100));
    expect(transport.commands, isEmpty);

    await _holdFor(tester, 'Tieni premuto per approvare');
    await _pumpFrames(tester);
    expect(transport.commands, hasLength(1));
  });

  testWidgets(
      'la tastiera aperta su Flex non genera overflow e lascia raggiungibile il campo di risposta',
      (tester) async {
    final hub = ScenarioHub(journal: _inputJournal());
    final transport = _HoldingTransport(hub.transport);
    addTearDown(transport.close);
    final surface = _Surface(features: const <DisplayFeature>[_tabletopFold]);
    final container = _containerFor(transport);
    addTearDown(container.dispose);
    addTearDown(surface.dispose);
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(_harness(container, surface));
    await _waitFor(
      tester,
      () =>
          container.read(totumProvider).connectionState ==
              ConnectionLifecycleState.streaming &&
          container.read(totumProvider).sessions.length == 2,
    );
    await _pumpFrames(tester);
    container
        .read(totumProvider.notifier)
        .setSheet(const DetailSheet('totum.session.in1'));
    await _pumpFrames(tester);
    expect(tester.takeException(), isNull);
    surface.viewInsets.value = const EdgeInsets.only(bottom: 180);
    await _pumpFrames(tester);
    expect(tester.takeException(), isNull);
    expect(find.byType(TextField), findsOneWidget);
    await tester.ensureVisible(find.byType(TextField));
    expect(find.byType(TextField).hitTestable(), findsOneWidget);
    surface.viewInsets.value = EdgeInsets.zero;
    await _pumpFrames(tester);
  });

  testWidgets(
      'la tastiera aperta su Cover non genera overflow e lascia raggiungibile il comando di invio',
      (tester) async {
    final hub = ScenarioHub(journal: _inputJournal());
    final transport = _HoldingTransport(hub.transport);
    addTearDown(transport.close);
    final surface = _Surface();
    final container = _containerFor(transport);
    addTearDown(container.dispose);
    addTearDown(surface.dispose);
    tester.view.physicalSize = const Size(390, 360);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(_harness(container, surface));
    await _waitFor(
      tester,
      () =>
          container.read(totumProvider).connectionState ==
              ConnectionLifecycleState.streaming &&
          container.read(totumProvider).sessions.length == 2,
    );
    await _pumpFrames(tester);
    expect(coverHome, findsOneWidget);
    container
        .read(totumProvider.notifier)
        .setSheet(const DetailSheet('totum.session.in1'));
    await _pumpFrames(tester);
    // Scritta a telefono aperto.
    container
        .read(totumProvider.notifier)
        .updateDraft('totum.session.in1', 'Risposta dalla Cover');
    await _pumpFrames(tester);
    expect(tester.takeException(), isNull);
    surface.viewInsets.value = const EdgeInsets.only(bottom: 180);
    await _pumpFrames(tester);
    expect(tester.takeException(), isNull);
    // Il testo e «Invia» restano sopra la tastiera.
    expect(
      find.text('Risposta dalla Cover').hitTestable(),
      findsOneWidget,
    );
    expect(workKey('send'), findsOneWidget);
    surface.viewInsets.value = EdgeInsets.zero;
    await _pumpFrames(tester);
    expect(workKey('send'), findsOneWidget);
  });
}
