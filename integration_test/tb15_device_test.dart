import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:totum_flutter/identity/device_unlock.dart';
import 'package:totum_flutter/main.dart';
import 'package:totum_flutter/notifications/notification_center.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/storage/device_identity_repository.dart';
import 'package:totum_flutter/storage/secure_records.dart';
import 'package:totum_flutter/theme/totum_theme.dart';
import 'package:totum_flutter/transport/scenario_hub.dart';

import '../test/support/fake_notification_center.dart';

// Decodificati a runtime: il sorgente compilato della prova non deve essere
// esso stesso la prova dell'assenza del canarino dai file dell'app.
final _canary = utf8.decode(base64Decode('Q0FOQVJZLVRCMTUtREVWSUNFLTRlMmI4Zjcx'));
final _sessionId =
    utf8.decode(base64Decode('dG90dW0uc2Vzc2lvbi50YjE1ZGV2'));
const _inspectSeconds =
    int.fromEnvironment('TB15_INSPECT_SECONDS', defaultValue: 0);

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('TB-15 sul dispositivo: sessione e bozza con canarino restano in memoria',
      (tester) async {
    final repository =
        DeviceIdentityRepository(records: PlatformSecureRecords());
    await repository.initialize();

    final hub = ScenarioHub(
      journal: <ProtocolMessage>[
        ...const <ProtocolMessage>[],
      ],
    );
    hub.raiseApprovalRequest(
      sessionId: _sessionId,
      action: 'Azione con segreto $_canary',
      risk: RiskClass.high,
    );
    final container = ProviderContainer(
      overrides: [
        appThemeProvider.overrideWithBuild((ref, _) => AppTheme.dark),
        totumTransportProvider.overrideWithValue(hub.transport),
        notificationCenterProvider.overrideWithValue(
          FakeNotificationCenter(),
        ),
        deviceUnlockProvider.overrideWithValue(
          DeviceUnlock(
            authenticate: ({
              required localizedReason,
              required biometricOnly,
            }) async =>
                true,
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    addTearDown(hub.transport.close);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        // L'app vera (`TotumApp`): sul dispositivo la lingua è quella del
        // telefono, letta dalla custodia prima del primo fotogramma come in
        // produzione (`loadLanguageBeforeFirstFrame`).
        child: const TotumApp(),
      ),
    );
    for (var i = 0; i < 200; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      if (container.read(totumProvider).connectionState ==
          ConnectionLifecycleState.streaming) {
        break;
      }
    }
    final state = container.read(totumProvider);
    expect(state.connectionState, ConnectionLifecycleState.streaming);
    expect(state.sessions, hasLength(1));
    expect(
      state.sessions.single.request?.title ?? state.sessions.single.task,
      contains(_canary),
    );
    container
        .read(totumProvider.notifier)
        .updateDraft(_sessionId, 'bozza $_canary');
    expect(
      container.read(totumProvider).drafts[_sessionId],
      contains(_canary),
    );
    await tester.pump(const Duration(milliseconds: 200));
    if (_inspectSeconds > 0) {
      // Finestra per l'ispezione esterna di storage e log con `adb` mentre
      // l'app è ancora installata: `flutter test` la disinstalla alla fine.
      await Future<void>.delayed(Duration(seconds: _inspectSeconds));
    }
  });
}
