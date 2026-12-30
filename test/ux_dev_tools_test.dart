import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:totum_flutter/state/dev_tools.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/transport/scenario_hub.dart';

import 'support/fixture_channel.dart';
import 'support/home_harness.dart';

ScenarioHub _hub() {
  final hub = ScenarioHub();
  addTearDown(hub.transport.close);
  return hub;
}

/// Le parole degli strumenti di sviluppo, che in una build release non
/// esistono.
const List<String> _devWords = <String>[
  'Sviluppo',
  'Simula nuova richiesta',
  'Sblocco biometrico di prova',
  'Flip · Cover',
  'Flip · Flex',
];

Future<void> _openSettings(WidgetTester tester) async {
  await tester.tap(find.bySemanticsLabel('Impostazioni'));
  await settle(tester);
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  test('gli strumenti esistono solo nelle build di debug', () {
    // Il valore predefinito è `kDebugMode`: vero nelle prove, falso (e
    // costante, dunque non collegato) nelle build release.
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(container.read(devToolsProvider), kDebugMode);
    expect(kDebugMode, isTrue);
  });

  testWidgets(
    'in debug la sezione «Sviluppo» c\'è e i suoi strumenti funzionano',
    (tester) async {
      final hub = _hub();
      final container = await pumpHome(
        tester,
        transport: FixtureChannel(hub.transport),
      );
      await _openSettings(tester);

      for (final word in _devWords) {
        expect(find.text(word), findsOneWidget, reason: word);
      }
      expect(
        find.text('Solo nelle build di debug: mai nelle build release.'),
        findsOneWidget,
      );

      // «Simula nuova richiesta» pubblica davvero una richiesta. Sta in fondo
      // al foglio, dopo le notifiche: lo si porta in vista.
      expect(container.read(totumProvider).toast, isNull);
      await tester.ensureVisible(find.byKey(const Key('dev.simulate')));
      await settle(tester);
      await tester.tap(find.byKey(const Key('dev.simulate')));
      await settle(tester);
      expect(container.read(totumProvider).toast, isNotNull);

      // La dettatura simulata non c'è più: il foglio voce ora è quello vero e
      // gli stati si rivedono nelle prove e nella galleria, col motore finto.
      expect(find.text('Simula dettatura'), findsNothing);
      expect(find.byKey(const Key('dev.voice')), findsNothing);
    },
  );

  testWidgets(
    'la modalità forzata è uno strumento di sviluppo: di default si segue la finestra',
    (tester) async {
      final container = await pumpHome(
        tester,
        transport: FixtureChannel(_hub().transport),
      );
      expect(fullHome, findsOneWidget);
      expect(container.read(manualModeProvider), isNull);

      container.read(manualModeProvider.notifier).set(MobileMode.cover);
      await settle(tester);
      expect(coverHome, findsOneWidget);
      expect(fullHome, findsNothing);

      // Tornare a «Normale» ripristina la modalità reale.
      container.read(manualModeProvider.notifier).set(null);
      await settle(tester);
      expect(fullHome, findsOneWidget);
    },
  );

  testWidgets(
    'come in una build release: nessuno strumento di sviluppo, né visibile né raggiungibile',
    (tester) async {
      final container = await pumpHome(
        tester,
        transport: FixtureChannel(_hub().transport),
        overrides: <Override>[devToolsProvider.overrideWithValue(false)],
      );
      await _openSettings(tester);

      for (final word in _devWords) {
        expect(find.text(word), findsNothing, reason: word);
      }
      // Il foglio finisce con la versione: dopo i dettagli tecnici nient'altro.
      expect(find.text('DETTAGLI TECNICI'), findsOneWidget);

      // La modalità forzata non ha effetto.
      container.read(manualModeProvider.notifier).set(MobileMode.cover);
      await settle(tester);
      expect(container.read(manualModeProvider), isNull);
      expect(fullHome, findsOneWidget);
      expect(coverHome, findsNothing);
    },
  );
}
