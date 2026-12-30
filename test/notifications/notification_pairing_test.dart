import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/notifications/notification_center.dart';
import 'package:totum_flutter/notifications/notification_controller.dart';
import 'package:totum_flutter/state/channel_binding.dart';
import 'package:totum_flutter/storage/device_identity_repository.dart';
import 'package:totum_flutter/transport/bound_channel_transport.dart';
import 'package:totum_flutter/views/onboarding_view.dart';

import '../support/fake_notification_center.dart';
import '../support/fake_secure_records.dart';
import '../support/home_harness.dart';

void main() {
  testWidgets('mai al primo avvio, una volta dopo il primo pairing riuscito', (
    tester,
  ) async {
    final records = FakeSecureRecords();
    final phone = FakeNotificationCenter(
      permission: NotificationAuthorization.notDetermined,
      permissionAfterRequest: NotificationAuthorization.granted,
    );
    // Il trasporto di produzione, che non trova nulla di collegabile: il
    // benvenuto al posto della home, senza toccare la rete.
    final container = await pumpHome(
      tester,
      transport: BoundChannelTransport(() async => null),
      overrides: <Override>[
        channelRepositoryProvider.overrideWithValue(
          DeviceIdentityRepository(records: records),
        ),
        notificationCenterProvider.overrideWithValue(phone),
      ],
    );
    expect(find.byType(OnboardingView), findsOneWidget);
    expect(phone.initializations, 1, reason: 'il telefono è pronto, ma non si chiede nulla');
    expect(phone.permissionRequests, 0);

    // La persona apre l'associazione: finché è aperta non si chiede nulla.
    await tester.tap(find.byKey(const Key('onboarding.action')));
    await settle(tester);
    expect(find.byKey(const Key('pairing.title')), findsOneWidget);
    expect(phone.permissionRequests, 0);

    // Il pairing riesce (la cerimonia scrive la custodia) e la persona
    // chiude: ora si chiede.
    records.values.addAll(pairedRecords().values);
    await tester.tap(find.bySemanticsLabel('Indietro'));
    await waitFor(
      tester,
      () => phone.permissionRequests == 1,
      because: 'permesso richiesto dopo il pairing',
    );
    expect(
      container.read(notificationsProvider).authorization,
      NotificationAuthorization.granted,
    );
    expect(await container.read(custodyProvider.future), isA<CustodyPaired>());
    // Il canale qui non è collegabile: il collegamento in background non
    // parte finché non lo è.
    expect(phone.keepAlive, isEmpty);

    // Una seconda associazione non chiede più.
    await tester.tap(find.byKey(const Key('onboarding.action')));
    await settle(tester);
    expect(find.byKey(const Key('pairing.title')), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Indietro'));
    await settle(tester);
    expect(phone.permissionRequests, 1, reason: 'una volta sola');
    await closeHome(tester, container);
  });
}
