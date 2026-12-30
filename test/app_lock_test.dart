// «Blocca l'app»: l'impronta a ogni apertura.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:totum_flutter/identity/device_unlock.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/state/app_settings.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/transport/scenario_hub.dart';
import 'package:totum_flutter/widgets/lock_gate.dart';

import 'support/fixture_channel.dart';
import 'support/home_harness.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  Future<void> life(WidgetTester tester, List<AppLifecycleState> states) async {
    for (final state in states) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await settle(tester);
  }

  const away = <AppLifecycleState>[
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
  ];
  const back = <AppLifecycleState>[
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ];
  final locked = find.byKey(const Key('lock.page'));

  late bool finger;
  late int asked;

  Future<ProviderContainer> open(WidgetTester tester, {bool lock = true}) async {
    finger = false;
    asked = 0;
    final hub = ScenarioHub(journal: const <ProtocolMessage>[]);
    addTearDown(hub.transport.close);
    return pumpHome(
      tester,
      transport: FixtureChannel(hub.transport),
      overrides: <Override>[
        appSettingsProvider.overrideWithBuild(
          (ref, _) => AppSettings(lock: lock),
        ),
        deviceUnlockProvider.overrideWithValue(
          DeviceUnlock(
            authenticate: ({
              required String localizedReason,
              required bool biometricOnly,
            }) async {
              asked++;
              return finger;
            },
          ),
        ),
      ],
    );
  }

  testWidgets('all\'apertura non si vede nulla finché non si dà l\'impronta', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final container = await open(tester);
    expect(locked, findsOneWidget);
    expect(asked, 1, reason: 'la chiede da sola');
    // Nemmeno il lettore di schermo legge ciò che sta sotto.
    expect(find.bySemanticsLabel('Affida'), findsNothing);
    finger = true;
    await tester.tap(find.text('Sblocca'));
    await settle(tester);
    expect(locked, findsNothing);
    expect(find.bySemanticsLabel('Affida'), findsOneWidget);
    handle.dispose();
    await closeHome(tester, container);
  });

  testWidgets('si richiude quando si lascia l\'app, non per una finestra del '
      'telefono', (tester) async {
    final container = await open(tester);
    finger = true;
    await tester.tap(find.text('Sblocca'));
    await settle(tester);
    // Un permesso o l'impronta stessa coprono l'app un istante.
    await life(tester, <AppLifecycleState>[
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]);
    expect(locked, findsNothing);
    finger = false;
    await life(tester, away);
    expect(container.read(appLockedProvider), isTrue);
    await life(tester, back);
    expect(locked, findsOneWidget);
    finger = true;
    await life(tester, away);
    await life(tester, back);
    expect(locked, findsNothing, reason: 'al ritorno la chiede da sola');
    await closeHome(tester, container);
  });

  testWidgets('spento, l\'app si apre subito', (tester) async {
    final container = await open(tester, lock: false);
    await life(tester, away);
    await life(tester, back);
    expect(locked, findsNothing);
    expect(asked, 0);
    await closeHome(tester, container);
  });
}
