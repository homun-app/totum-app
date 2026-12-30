import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:totum_flutter/state/channel_binding.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/storage/device_identity_repository.dart';
import 'package:totum_flutter/views/onboarding_view.dart';
import 'package:totum_flutter/views/pairing/pairing_screen.dart';
import 'package:totum_flutter/widgets/brand.dart';
import 'package:totum_flutter/widgets/ui.dart';

import 'support/home_harness.dart';

final Override _noHub = hubBindingProvider.overrideWith((ref) async => null);

Iterable<TotumKey> _keysOf(WidgetTester tester, TotumKeyVariant variant) =>
    tester.widgetList<TotumKey>(find.byType(TotumKey)).where(
      (key) => key.variant == variant,
    );

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('senza computer associato c\'è il benvenuto, con un solo tasto e senza dock',
      (tester) async {
    final container = await pumpHome(tester, overrides: <Override>[_noHub]);

    expect(container.read(totumProvider).hubMissing, isTrue);
    expect(find.byType(OnboardingView), findsOneWidget);
    expect(find.text(itL10n.welcomeSentence), findsOneWidget);
    expect(find.byType(Wordmark), findsOneWidget);
    // I tre passi, numerati.
    for (var i = 0; i < welcomeStepsIn(itL10n).length; i++) {
      expect(find.text(welcomeStepsIn(itL10n)[i]), findsOneWidget);
      expect(find.text('${i + 1}'), findsOneWidget);
    }
    expect(find.text('4'), findsNothing);
    // Un solo tasto lime: quello per associare il computer.
    expect(_keysOf(tester, TotumKeyVariant.lime), hasLength(1));
    expect(find.text(itL10n.actionPairComputer), findsOneWidget);
    expect(find.bySemanticsLabel(itL10n.actionPairComputer), findsOneWidget);
    // Niente dock: senza un computer non c'è nulla da decidere né da avviare.
    expect(find.text('Rispondi'), findsNothing);
    expect(find.bySemanticsLabel('Rispondi a una sessione'), findsNothing);
    expect(find.bySemanticsLabel('Nuova attività'), findsNothing);
    // Le impostazioni restano raggiungibili, per esempio per il tema.
    expect(find.bySemanticsLabel('Impostazioni'), findsOneWidget);
  });

  testWidgets('il tasto del benvenuto apre la schermata di associazione',
      (tester) async {
    await pumpHome(tester, overrides: <Override>[_noHub]);
    await tester.tap(find.byKey(const Key('onboarding.action')));
    await settle(tester);

    expect(find.byType(PairingScreen), findsOneWidget);
    expect(find.byKey(const Key('pairing.title')), findsOneWidget);
  });

  for (final mode in <MobileMode>[MobileMode.cover, MobileMode.flex]) {
    testWidgets('benvenuto in modalità ${mode.name}: tutto visibile, il tasto mai sulla cerniera',
        (tester) async {
      await pumpHome(
        tester,
        size: modeWindows[mode]!,
        features: modeFeatures(mode),
        overrides: <Override>[_noHub],
      );

      expect(find.byType(OnboardingView), findsOneWidget);
      expect(find.text(itL10n.welcomeSentence), findsOneWidget);
      for (final step in welcomeStepsIn(itL10n)) {
        expect(find.text(step), findsOneWidget);
      }
      final action = find.byKey(const Key('onboarding.action'));
      expect(action.hitTestable(), findsOneWidget);
      expect(find.text(itL10n.actionPairComputer), findsOneWidget);
      expect(_keysOf(tester, TotumKeyVariant.lime), hasLength(1));

      final window = Offset.zero & modeWindows[mode]!;
      for (final finder in <Finder>[
        find.text(itL10n.welcomeSentence),
        find.text(itL10n.actionPairComputer),
        ...welcomeStepsIn(itL10n).map(find.text),
      ]) {
        final rect = tester.getRect(finder);
        expect(window.contains(rect.topLeft), isTrue, reason: '$finder');
        expect(window.contains(rect.bottomRight), isTrue, reason: '$finder');
      }
      if (mode == MobileMode.flex) {
        // In Flex il tasto sta sotto la cerniera, lontano dalla piega.
        final hinge = tester.getRect(find.byKey(const Key('onboarding.hinge')));
        expect(tester.getRect(action).top, greaterThanOrEqualTo(hinge.bottom));
        expect(tester.getRect(find.text(itL10n.welcomeSentence)).bottom, lessThanOrEqualTo(hinge.top));
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('identità del telefono perduta: non è il benvenuto e si associa di nuovo',
      (tester) async {
    final records = lostIdentityRecords();
    final container = await pumpHome(
      tester,
      overrides: <Override>[
        channelRepositoryProvider.overrideWithValue(
          DeviceIdentityRepository(records: records),
        ),
        _noHub,
      ],
    );

    expect(find.byType(OnboardingView), findsOneWidget);
    expect(find.text(itL10n.identityLostTitle), findsOneWidget);
    expect(find.text(itL10n.identityLostDetail), findsOneWidget);
    expect(find.text(itL10n.welcomeSentence), findsNothing);
    for (final step in welcomeStepsIn(itL10n)) {
      expect(find.text(step), findsNothing);
    }
    expect(find.text(itL10n.actionPairAgain), findsOneWidget);
    expect(_keysOf(tester, TotumKeyVariant.lime), hasLength(1));
    expect(find.bySemanticsLabel('Rispondi a una sessione'), findsNothing);
    expect(container.read(totumProvider).identityLost, isTrue);
    expect(container.read(totumProvider).hubMissing, isTrue);

    // Finché non si conferma, l'associazione precedente resta al suo posto.
    expect(records.deletes, 0);
    expect(records.values.containsKey(DeviceIdentityRepository.hubsRecordKey), isTrue);
    expect(
      records.values.containsKey(DeviceIdentityRepository.deviceRecordKey),
      isFalse,
    );
  });
}
