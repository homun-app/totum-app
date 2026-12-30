import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:totum_flutter/widgets/cover_work.dart';
import 'package:totum_flutter/logic/work_filter.dart';
import 'package:totum_flutter/widgets/work_page.dart';
import 'package:totum_flutter/models/models.dart';
import 'package:totum_flutter/notifications/notification_center.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/transport/scenario_hub.dart';
import 'package:totum_flutter/transport/totum_transport.dart';
import 'package:totum_flutter/views/flex_view.dart';

import '../support/fake_notification_center.dart';
import '../support/fixture_channel.dart';
import '../support/home_harness.dart';


const _tapped = 'totum.session.tapped';
const _tappedAction = 'Azione arrivata in background';

/// Un elenco lungo: dodici richieste viste in primo piano, così quella
/// notificata in background sta in fondo e va portata in vista.
ScenarioHub _crowdedHub() {
  final hub = ScenarioHub(journal: const <ProtocolMessage>[]);
  for (var i = 0; i < 12; i++) {
    hub.raiseApprovalRequest(
      sessionId: 'totum.session.seen.$i',
      action: 'Richiesta già vista $i',
    );
  }
  return hub;
}

/// L'app è aperta, la persona la lascia, arriva una richiesta, il telefono la
/// avvisa e la persona tocca la notifica.
Future<(ProviderContainer, FakeNotificationCenter)> _tapAfterLeaving(
  WidgetTester tester, {
  required MobileMode mode,
  required ScenarioHub hub,
  List<Override> overrides = const <Override>[],
  TotumTransport? transport,
}) async {
  final phone = FakeNotificationCenter();
  final container = await pumpHome(
    tester,
    size: modeWindows[mode]!,
    features: modeFeatures(mode),
    transport: transport ?? FixtureChannel(hub.transport),
    overrides: <Override>[
      notificationCenterProvider.overrideWithValue(phone),
      ...overrides,
    ],
  );
  // Le dodici richieste sono comparse in primo piano: viste, mai notificate.
  expect(phone.shown, isEmpty);

  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
  await settle(tester);
  hub.raiseApprovalRequest(sessionId: _tapped, action: _tappedAction);
  await waitFor(tester, () => phone.visible != null, because: 'notifica');
  // Si avvisa della sola arrivata in background, non di quelle già viste.
  expect(phone.visible?.body, itL10n.noticeAuthorization('Claude Code'));

  // Il telefono porta l'app in primo piano, poi consegna il tocco.
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  phone.tap();
  await settle(tester);
  // L'avviso in alto dell'app dice la stessa richiesta e ha i suoi tasti: lo
  // si toglie, per guardare soltanto ciò che il tocco ha aperto.
  container.read(totumProvider.notifier).dismissToast();
  await settle(tester);
  return (container, phone);
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('il tocco sulla notifica apre l\'app sulla richiesta', () {
    testWidgets('in Full la apre a schermo intero', (tester) async {
      final hub = _crowdedHub();
      addTearDown(hub.transport.close);
      final channel = CountingChannel(FixtureChannel(hub.transport));
      final (container, phone) = await _tapAfterLeaving(
        tester,
        mode: MobileMode.full,
        hub: hub,
        transport: channel,
      );

      expect(fullHome, findsOneWidget);
      expect(container.read(totumProvider).selectedId, _tapped);
      // Era oltre il fondo dell'elenco: ora si legge intera, con i comandi.
      expect(find.text(_tappedAction).hitTestable(), findsWidgets);
      expect(workKey('reject'), findsOneWidget);
      expect(workKey('approve'), findsOneWidget);
      expect(find.byType(WorkPage), findsOneWidget);
      // Il tocco non autorizza nulla: nessun comando è partito.
      expect(channel.commands, isEmpty);
      expect(phone.permissionRequests, 0);
    });

    testWidgets('sulla Cover apre la richiesta', (tester) async {
      final hub = _crowdedHub();
      addTearDown(hub.transport.close);
      final (container, phone) = await _tapAfterLeaving(
        tester,
        mode: MobileMode.cover,
        hub: hub,
      );

      expect(coverHome, findsOneWidget);
      expect(container.read(totumProvider).selectedId, _tapped);
      expect(find.text('Richiesta già vista 0').hitTestable(), findsNothing);
      expect(find.text(_tappedAction).hitTestable(), findsWidgets);
      await tester.ensureVisible(find.byKey(const Key('detail.approve')));
      await settle(tester);
      expect(workKey('approve'), findsOneWidget);
      expect(find.byType(CoverWork), findsOneWidget);
      await tester.tap(find.byKey(const Key('detail.back')));
      await settle(tester);
      expect(find.byType(CoverWork), findsNothing);
    });

    testWidgets('in Flex porta la richiesta nella regione inferiore', (tester) async {
      final hub = _crowdedHub();
      addTearDown(hub.transport.close);
      final (container, phone) = await _tapAfterLeaving(
        tester,
        mode: MobileMode.flex,
        hub: hub,
      );

      expect(find.byType(FlexView), findsOneWidget);
      expect(container.read(totumProvider).selectedId, _tapped);
      final bottom = find.byKey(const Key('flex.bottom'));
      expect(
        find.descendant(of: bottom, matching: workKey('approve')),
        findsOneWidget,
      );
      // Senza il tocco la regione mostrerebbe la prima richiesta dell'elenco.
      expect(
        find.descendant(of: bottom, matching: find.text('Richiesta già vista 0')),
        findsNothing,
      );
    });

    testWidgets('in Full chiude il foglio aperto e toglie un filtro che nascondeva la richiesta', (
      tester,
    ) async {
      final hub = _crowdedHub();
      addTearDown(hub.transport.close);
      final phone = FakeNotificationCenter();
      final container = await pumpHome(
        tester,
        transport: FixtureChannel(hub.transport),
        overrides: <Override>[notificationCenterProvider.overrideWithValue(phone)],
      );
      final notifier = container.read(totumProvider.notifier);
      // Un filtro che lascia fuori le approvazioni, e le impostazioni aperte.
      notifier.setFilter(const WorkFilter(phases: <WorkPhase>{WorkPhase.done}));
      notifier.setSheet(const SettingsSheet());
      await settle(tester);
      expect(container.read(totumProvider).filter.active, isTrue);
      expect(container.read(totumProvider).visible, isEmpty);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await settle(tester);
      hub.raiseApprovalRequest(sessionId: _tapped, action: _tappedAction);
      await waitFor(tester, () => phone.visible != null, because: 'notifica');
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      phone.tap();
      await settle(tester);
      container.read(totumProvider.notifier).dismissToast();
      await settle(tester);

      final state = container.read(totumProvider);
      expect(state.filter.active, isFalse, reason: 'il filtro lascia passare la richiesta');
      expect(
        (state.sheet! as DetailSheet).id,
        _tapped,
        reason: 'la richiesta prende il posto delle impostazioni',
      );
      expect(state.selectedId, _tapped);
      expect(workKey('reject'), findsOneWidget);
    });
  });

  group('il lavoro aperto resta tale', () {
    testWidgets('quello aperto in Full è aperto sulla Cover al cambio di modalità', (
      tester,
    ) async {
      final hub = ScenarioHub(journal: const <ProtocolMessage>[]);
      hub.raiseApprovalRequest(sessionId: 'totum.session.a', action: 'La prima');
      hub.raiseApprovalRequest(sessionId: 'totum.session.b', action: 'Seconda');
      addTearDown(hub.transport.close);
      final container = await pumpHome(
        tester,
        transport: FixtureChannel(hub.transport),
      );
      container
          .read(totumProvider.notifier)
          .setSheet(const DetailSheet('totum.session.b'));
      await settle(tester);
      container.read(manualModeProvider.notifier).set(MobileMode.cover);
      await settle(tester);
      expect(coverHome, findsOneWidget);
      expect(find.text('Seconda').hitTestable(), findsWidgets);
      expect(find.text('La prima').hitTestable(), findsNothing);
    });
  });
}
