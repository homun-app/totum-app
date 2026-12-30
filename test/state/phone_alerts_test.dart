// Con l'app chiusa è il computer a far suonare il telefono (AD-155): che cosa
// gli dice il telefono, e quando.

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/models/models.dart';
import 'package:totum_flutter/notifications/app_lifecycle.dart';
import 'package:totum_flutter/notifications/local_notification_center.dart';
import 'package:totum_flutter/notifications/notification_center.dart';
import 'package:totum_flutter/notifications/notification_controller.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/state/app_settings.dart';
import 'package:totum_flutter/state/phone_alerts.dart';
import 'package:totum_flutter/state/totum_store.dart';

import '../support/fake_notification_center.dart';
import '../support/language_harness.dart';
import 'support/scripted_channel.dart';

void main() {
  final token = 'a1' * 32;
  late ScriptedChannel channel;
  late ProviderContainer container;
  late FakeNotificationCenter center;
  late AlertAddress? address;

  void can() => channel.push(
    PhoneAlertsMessage(envelope: hubEnvelope('phoneAlerts'), watched: true),
  );

  List<Map<String, Object?>> said() =>
      channel.ofType('phoneAlerts').toList();

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 1));
    }
  }

  Future<void> lifecycle(WidgetTester tester, AppLifecycleState state) async {
    container
        .read(appLifecycleProvider.notifier)
        .didChangeAppLifecycleState(state);
    await settle(tester);
  }

  Future<void> open(
    WidgetTester tester, {
    bool iPhone = true,
    NotificationAuthorization permission = NotificationAuthorization.granted,
  }) async {
    address = (token: token, environment: AlertEnvironment.production);
    center = FakeNotificationCenter(
      runtime: NotificationRuntime.ios,
      permission: permission,
    );
    channel = ScriptedChannel(
      snapshotEvents: <ProtocolMessage>[bornSession('sess.1')],
    );
    container = ProviderContainer(
      overrides: [
        totumTransportProvider.overrideWithValue(channel),
        notificationCenterProvider.overrideWithValue(center),
        alertAddressProvider.overrideWithValue(
          iPhone ? () async => address : null,
        ),
        grantsProbeIntervalProvider.overrideWithValue(null),
        silenceLimitProvider.overrideWithValue(null),
        ...italianLanguage(),
      ],
    );
    addTearDown(container.dispose);
    container.listen(notificationsProvider, (_, _) {});
    container.listen(computerRingsProvider, (_, _) {});
    await settle(tester);
  }

  testWidgets('chiede solo chi può suonare, e aspetta che il computer sappia farlo', (
    tester,
  ) async {
    await open(tester);
    expect(channel.ofType('streamOpen').single['phoneAlerts'], isTrue);
    await lifecycle(tester, AppLifecycleState.paused);
    await lifecycle(tester, AppLifecycleState.resumed);
    expect(said(), isEmpty, reason: 'un computer di prima chiuderebbe la linea');
    expect(container.read(computerRingsProvider), isFalse);

    can();
    await settle(tester);
    expect(container.read(computerRingsProvider), isTrue);
    expect(said().single['watched'], isTrue);
    expect(said().single['phone'], <String, Object?>{
      'token': token,
      'environment': 'production',
      'kinds': <String>['authorization', 'answer', 'finished', 'failed'],
    });
    container.dispose();

    await open(tester, iPhone: false);
    expect(channel.ofType('streamOpen').single['phoneAlerts'], isNull);
  });

  testWidgets('dice subito che la persona se ne va, e che è tornata', (
    tester,
  ) async {
    await open(tester);
    can();
    await settle(tester);
    // Il volto, o il Centro notifiche: è ancora lì.
    await lifecycle(tester, AppLifecycleState.inactive);
    expect(said(), hasLength(1));
    await lifecycle(tester, AppLifecycleState.hidden);
    await lifecycle(tester, AppLifecycleState.paused);
    expect(said(), hasLength(2));
    expect(said().last['watched'], isFalse);
    expect(said().last['phone'], isNotNull);
    await lifecycle(tester, AppLifecycleState.resumed);
    expect(said(), hasLength(3));
    expect(said().last['watched'], isTrue);
  });

  testWidgets('segue le impostazioni, e senza avvisi si fa dimenticare', (
    tester,
  ) async {
    await open(tester);
    can();
    await settle(tester);
    final settings = container.read(appSettingsProvider.notifier);
    final now = container.read(appSettingsProvider);
    settings.adopt(
      now.copyWith(
        notices: now.notices.difference(<NoticeKind>{NoticeKind.finished}),
        quietNights: true,
      ),
    );
    await settle(tester);
    final phone = said().last['phone']! as Map<String, Object?>;
    expect(phone['kinds'], <String>['authorization', 'answer', 'failed']);
    expect(
      phone['quietNightsOffsetMinutes'],
      DateTime.now().timeZoneOffset.inMinutes,
    );
    settings.adopt(now.copyWith(notices: <NoticeKind>{}));
    await settle(tester);
    expect(said().last.containsKey('phone'), isFalse);
  });

  testWidgets('senza permesso non dà l\'indirizzo', (
    tester,
  ) async {
    await open(tester, permission: NotificationAuthorization.denied);
    can();
    await settle(tester);
    expect(said().single.containsKey('phone'), isFalse);

    // Il permesso arriva dalle impostazioni del telefono, ma l'indirizzo no.
    center.permission = NotificationAuthorization.granted;
    address = null;
    await lifecycle(tester, AppLifecycleState.paused);
    await lifecycle(tester, AppLifecycleState.resumed);
    expect(said().last.containsKey('phone'), isFalse);

    address = (token: token, environment: AlertEnvironment.production);
    await lifecycle(tester, AppLifecycleState.paused);
    await lifecycle(tester, AppLifecycleState.resumed);
    expect(said().last['phone'], isNotNull);
  });

  testWidgets('chi apre l\'app toglie l\'avviso arrivato da Apple', (
    tester,
  ) async {
    await open(tester);
    final before = center.clears;
    await lifecycle(tester, AppLifecycleState.paused);
    await lifecycle(tester, AppLifecycleState.resumed);
    expect(center.clears, greaterThan(before));
  });

  testWidgets('legge l\'indirizzo dal telefono', (tester) async {
    const device = MethodChannel('app.totum.totum_flutter/device');
    final messenger = tester.binding.defaultBinaryMessenger;
    addTearDown(() => messenger.setMockMethodCallHandler(device, null));
    Object? answer = <String, Object?>{'token': token, 'development': true};
    messenger.setMockMethodCallHandler(device, (call) async {
      expect(call.method, 'alertAddress');
      return answer;
    });
    expect(await readAlertAddress(), (
      token: token,
      environment: AlertEnvironment.development,
    ));
    answer = null;
    expect(await readAlertAddress(), isNull);
  });
}
