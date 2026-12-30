import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:totum_flutter/logic/user_messages.dart';
import 'package:totum_flutter/main.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/theme/totum_theme.dart';
import 'package:totum_flutter/transport/scenario_hub.dart';
import 'package:totum_flutter/views/home_view.dart';
import 'package:totum_flutter/views/flex_view.dart';

import 'support/home_harness.dart' show fullHome, inWork, workKey;
import 'support/language_harness.dart';

Widget _app(ScenarioHub hub) {
  return ProviderScope(
    overrides: [
      appThemeProvider.overrideWithBuild((ref, _) => AppTheme.dark),
      totumTransportProvider.overrideWithValue(hub.transport),
      // L'app parla italiano, come l'app di prima delle lingue.
      ...italianLanguage(),
    ],
    // L'app vera (`TotumApp`), con la lingua letta dallo stato.
    child: const TotumApp(
      home: Scaffold(
        body: Row(
          children: [
            Expanded(child: HomeView()),
            SizedBox(
              width: 380,
              child: Center(
                child: SizedBox(
                  width: 360,
                  height: 360,
                  child: HomeView(cover: true),
                ),
              ),
            ),
            Expanded(child: FlexView()),
          ],
        ),
      ),
    ),
  );
}

Future<void> _pumpFrames(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 80));
  await tester.pump(const Duration(milliseconds: 260));
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets(
      'Full, Cover e Flex condividono unknown e capability assente senza offrire azioni non concesse',
      (tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final hub = ScenarioHub.capabilityGaps(snapshotChunkSize: 2);
    addTearDown(hub.transport.close);
    await tester.pumpWidget(_app(hub));
    await _pumpFrames(tester);
    // Uno stato non verificabile sta fra le altre sessioni: un tocco le apre.
    await tester.tap(
      find.descendant(
        of: fullHome,
        matching: find.byKey(const Key('sessions.resting')),
      ),
    );
    await _pumpFrames(tester);

    // Lo stato è sempre scritto, mai affidato al solo colore.
    expect(find.bySemanticsLabel(RegExp('Stato ignoto')), findsWidgets);
    expect(find.bySemanticsLabel(RegExp('Chiede il permesso')), findsWidgets);

    // La sessione in approvazione senza `decideApproval` non porta tasti di
    // decisione su nessuna superficie; aprendola se ne legge il motivo.
    expect(workKey('approve'), findsNothing);
    expect(workKey('reject'), findsNothing);
    final fullRow = find.descendant(
      of: fullHome,
      matching: find.text('Write generated API reference files'),
    );
    expect(fullRow, findsOneWidget);
    await tester.tap(fullRow);
    await _pumpFrames(tester);
    expect(
      find.descendant(
        of: fullHome,
        matching: inWork(find.text(
          unavailableCapabilityReasonLabel(
            itL10n,
            UnavailableCapabilityReason.notImplemented,
          ),
        )),
      ),
      findsOneWidget,
    );
    expect(workKey('approve'), findsNothing);
    expect(workKey('reject'), findsNothing);
    expect(find.text('Offline'), findsNothing);
  });
}
