// Il gesto «indietro» di Android chiude ciò che è aperto; esce dall'app solo
// dall'elenco.

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/models/models.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/transport/scenario_hub.dart';
import 'package:totum_flutter/widgets/filters_page.dart';

import 'support/home_harness.dart';

void main() {
  late int exits;
  Future<void> watchExits(WidgetTester tester) async {
    exits = 0;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'SystemNavigator.pop') exits += 1;
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null),
    );
  }

  Future<void> back(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await settle(tester);
  }

  testWidgets('chiude il foglio aperto, poi esce', (tester) async {
    await watchExits(tester);
    final hub = ScenarioHub();
    addTearDown(hub.transport.close);
    final container = await pumpHome(tester, transport: hub.transport);
    container
        .read(totumProvider.notifier)
        .setSheet(const DetailSheet('totum.session.1'));
    await settle(tester);
    await back(tester);
    expect(container.read(totumProvider).sheet, isNull);
    expect(exits, 0);
    await back(tester);
    expect(exits, 1);
  });

  testWidgets('sull\'esterno chiude i filtri', (tester) async {
    await watchExits(tester);
    final hub = ScenarioHub();
    addTearDown(hub.transport.close);
    final container = await pumpHome(
      tester,
      size: const Size(411, 411),
      transport: hub.transport,
    );
    // Aperti a telefono aperto, poi lo si chiude.
    container.read(totumProvider.notifier).toggleFilters();
    await settle(tester);
    expect(find.byType(FiltersPage), findsOneWidget);
    await back(tester);
    expect(find.byType(FiltersPage), findsNothing);
    expect(exits, 0);
  });
}
