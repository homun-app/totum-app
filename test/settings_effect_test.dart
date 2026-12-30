// Le scelte delle impostazioni hanno effetto davvero.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:totum_flutter/logic/work_filter.dart';
import 'package:totum_flutter/models/models.dart';
import 'package:totum_flutter/notifications/notification_center.dart';
import 'package:totum_flutter/notifications/notification_controller.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/state/app_settings.dart';
import 'package:totum_flutter/state/channel_binding.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/storage/device_identity_repository.dart';
import 'package:totum_flutter/transport/scenario_hub.dart';

import 'support/fake_notification_center.dart';
import 'support/fixture_channel.dart';
import 'support/home_harness.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);
  const id = 'totum.session.nuova';

  testWidgets('«Sempre impronta»: anche un permesso innocuo passa dalla '
      'conferma, e tornando indietro no', (tester) async {
    final hub = ScenarioHub(journal: const <ProtocolMessage>[]);
    addTearDown(hub.transport.close);
    final container = await pumpHome(
      tester,
      transport: FixtureChannel(hub.transport),
    );
    hub.raiseApprovalRequest(
      sessionId: id,
      action: 'Leggere un file',
      risk: RiskClass.low,
    );
    await settle(tester);
    bool sensitive() =>
        container.read(totumProvider).sessions.single.request!.sensitive;
    expect(sensitive(), isFalse);

    final settings = container.read(appSettingsProvider.notifier);
    await settings.change(
      (now) => now.copyWith(permissions: PermissionConfirmation.always),
    );
    await settle(tester);
    expect(sensitive(), isTrue);
    await container.read(totumProvider.notifier).decide(id, 'approve');
    await settle(tester);
    expect(container.read(totumProvider).sheet, isA<ConfirmSheet>());
    container.read(totumProvider.notifier).closeSheet();

    await settings.change(
      (now) => now.copyWith(permissions: PermissionConfirmation.risky),
    );
    await settle(tester);
    expect(sensitive(), isFalse);
    await closeHome(tester, container);
  });

  testWidgets('l\'ordine scelto nei filtri si ritrova alla prossima apertura', (
    tester,
  ) async {
    final hub = ScenarioHub();
    addTearDown(hub.transport.close);
    final container = await pumpHome(
      tester,
      transport: FixtureChannel(hub.transport),
      overrides: <Override>[
        appSettingsProvider.overrideWithBuild(
          (ref, _) => const AppSettings(order: WorkOrder.waiting),
        ),
      ],
    );
    final notifier = container.read(totumProvider.notifier);
    WorkFilter filter() => container.read(totumProvider).filter;
    expect(filter().order, WorkOrder.waiting);
    notifier.setFilter(filter().sortedBy(WorkOrder.recent));
    await settle(tester);
    expect(container.read(appSettingsProvider).order, WorkOrder.recent);
    await closeHome(tester, container);
  });

  testWidgets('ciò che si tace di notte si dice alle 8', (tester) async {
    final hub = ScenarioHub(journal: const <ProtocolMessage>[]);
    addTearDown(hub.transport.close);
    final phone = FakeNotificationCenter();
    var now = DateTime(2026, 12, 25, 7, 59, 0);
    final container = await pumpHome(
      tester,
      transport: FixtureChannel(hub.transport),
      overrides: <Override>[
        notificationCenterProvider.overrideWithValue(phone),
        commandClockProvider.overrideWithValue(
          () => now.millisecondsSinceEpoch,
        ),
        appSettingsProvider.overrideWithBuild(
          (ref, _) => const AppSettings(quietNights: true),
        ),
        channelRepositoryProvider.overrideWithValue(
          DeviceIdentityRepository(records: pairedRecords()),
        ),
      ],
    );
    container.read(notificationsProvider);
    await settle(tester);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await settle(tester);
    hub.raiseApprovalRequest(sessionId: id, action: 'Leggere');
    await settle(tester);
    expect(phone.shown, hasLength(1), reason: 'un permesso arriva');
    hub.resolveApprovalRequest(id);
    await settle(tester);
    expect(phone.visible, isNull);

    for (final (index, state) in <ProtocolSessionState>[
      ProtocolSessionState.working,
      ProtocolSessionState.error,
    ].indexed) {
      hub.publishSession(
        SessionView(
          sessionId: 'totum.session.ferma',
          productId: 'opencode',
          projectId: 'proj.alpha',
          projectLabel: 'negozio',
          revision: index + 1,
          mode: SessionMode.observed,
          state: state,
          capabilities: const <String>['readStatus'],
        ),
      );
      await settle(tester);
    }
    expect(phone.visible, isNull, reason: 'un errore si dice la mattina');
    now = DateTime(2026, 12, 25, 8);
    await tester.pump(const Duration(minutes: 1));
    await settle(tester);
    expect(phone.visible, isNotNull);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await closeHome(tester, container);
  });
}
