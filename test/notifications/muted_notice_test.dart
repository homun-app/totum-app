// Con le notifiche spente nel telefono, chi è fuori non saprebbe che un agente
// aspetta: la home lo dice e offre di riaverle.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:totum_flutter/models/models.dart';
import 'package:totum_flutter/notifications/notification_center.dart';
import 'package:totum_flutter/state/app_settings.dart';
import 'package:totum_flutter/state/channel_binding.dart';
import 'package:totum_flutter/storage/device_identity_repository.dart';
import 'package:totum_flutter/transport/scenario_hub.dart';

import '../support/fake_notification_center.dart';
import '../support/fixture_channel.dart';
import '../support/home_harness.dart';

final _notice = find.byKey(const Key('muted.notice'));

Future<ProviderContainer> _home(
  WidgetTester tester,
  FakeNotificationCenter phone, {
  bool paired = true,
}) async {
  final hub = ScenarioHub();
  addTearDown(hub.transport.close);
  final container = await pumpHome(
    tester,
    transport: FixtureChannel(hub.transport),
    overrides: <Override>[
      notificationCenterProvider.overrideWithValue(phone),
      if (paired)
        channelRepositoryProvider.overrideWithValue(
          DeviceIdentityRepository(records: pairedRecords()),
        ),
    ],
  );
  await settle(tester);
  return container;
}

FakeNotificationCenter _denied({bool forGood = false}) =>
    FakeNotificationCenter(
      permission: NotificationAuthorization.denied,
      permissionAfterRequest: forGood
          ? NotificationAuthorization.denied
          : NotificationAuthorization.granted,
    );

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('con le notifiche spente lo dice, e un tocco le riattiva', (
    tester,
  ) async {
    final phone = _denied();
    await _home(tester, phone);
    expect(_notice, findsOneWidget);
    expect(phone.permissionRequests, 0, reason: 'non chiede da sé');
    await tester.tap(find.byKey(const Key('muted.enable')));
    await settle(tester);
    expect(phone.permissionRequests, 1);
    expect(phone.settingsRequests, 0);
    expect(_notice, findsNothing);
  });

  testWidgets('se il telefono non chiede più, apre le sue impostazioni', (
    tester,
  ) async {
    final phone = _denied(forGood: true);
    await _home(tester, phone);
    await tester.tap(find.byKey(const Key('muted.enable')));
    await settle(tester);
    expect(phone.settingsRequests, 1);
    expect(_notice, findsOneWidget);
  });

  testWidgets('tace con le notifiche accese, senza computer, o se la persona '
      'non ne vuole', (tester) async {
    await _home(tester, FakeNotificationCenter());
    expect(_notice, findsNothing);
    await _home(tester, _denied(), paired: false);
    expect(_notice, findsNothing);
    final container = await _home(tester, _denied());
    expect(_notice, findsOneWidget);
    await container
        .read(appSettingsProvider.notifier)
        .change((now) => now.copyWith(notices: const <NoticeKind>{}));
    await settle(tester);
    expect(_notice, findsNothing);
  });
}
