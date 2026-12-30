// Le golden nelle lingue nuove: inglese, tedesco e giapponese, per Full e
// Cover, nella home e nel benvenuto. Le golden di parità
// (`visual_parity_test.dart`) restano in italiano, com'erano: queste mostrano
// che il disegno regge con testi più lunghi (il tedesco è, in media, un quinto
// più lungo dell'inglese) e con un'altra scrittura (il giapponese). Il
// giapponese si disegna soltanto se sul computer c'è un font che lo copre
// (`support/cjk_font.dart`): altrimenti sarebbero quadrati vuoti, e la prova
// si salta.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:totum_flutter/widgets/desk_theme.dart' show deskClockProvider;
import 'package:totum_flutter/l10n/l10n.dart';
import 'package:totum_flutter/state/channel_binding.dart';
import 'package:totum_flutter/theme/totum_theme.dart';
import 'package:totum_flutter/transport/scenario_hub.dart';
import 'package:totum_flutter/views/mobile_home.dart';
import 'package:totum_flutter/views/onboarding_view.dart';

import '../support/cjk_font.dart';
import '../support/fixture_channel.dart';
import '../support/home_harness.dart';

const List<AppLanguage> _languages = <AppLanguage>[
  AppLanguage.en,
  AppLanguage.de,
  AppLanguage.ja,
];

const List<MobileMode> _modes = <MobileMode>[MobileMode.full, MobileMode.cover];

enum _Surface { home, welcome }

final Override _noHub = hubBindingProvider.overrideWith((ref) async => null);

/// L'app nella lingua [language], nella modalità [mode], sulla schermata
/// [surface], come le golden di parità (tema scuro, animazioni ferme).
Future<ProviderContainer> _pump(
  WidgetTester tester,
  AppLanguage language,
  MobileMode mode,
  _Surface surface,
) async {
  final hub = ScenarioHub();
  addTearDown(hub.transport.close);
  return pumpHome(
    tester,
    size: modeWindows[mode]!,
    features: modeFeatures(mode),
    transport: surface == _Surface.home ? FixtureChannel(hub.transport) : null,
    overrides: <Override>[
      deskClockProvider.overrideWithValue(
        () => DateTime(2026, 1, 1, 10, 8).millisecondsSinceEpoch,
      ),
      if (surface == _Surface.welcome) _noHub,
    ],
    deviceLocales: <Locale>[language.locale!],
  );
}

void main() {
  late bool cjk;

  setUpAll(() async {
    // I font sono quelli in `assets/google_fonts/`: niente rete nelle prove.
    GoogleFonts.config.allowRuntimeFetching = false;
    for (final weight in <FontWeight>[
      FontWeight.w400,
      FontWeight.w500,
      FontWeight.w600,
      FontWeight.w700,
    ]) {
      TotumFonts.sans(fontWeight: weight);
    }
    TotumFonts.mono();
    TotumFonts.brand();
    GoogleFonts.geistTextTheme();
    await GoogleFonts.pendingFonts();
    cjk = await loadCjkFont();
  });

  for (final language in _languages) {
    final l10n = lookupAppLocalizations(language.locale!);
    final asian = <AppLanguage>[
      AppLanguage.ja,
      AppLanguage.zhHans,
      AppLanguage.ko,
    ].contains(language);

    for (final mode in _modes) {
      for (final surface in _Surface.values) {
        final name = 'golden ${language.name} ${mode.name} ${surface.name}';
        testWidgets(name, (tester) async {
          if (asian && !cjk) {
            markTestSkipped(noCjkFont);
            return;
          }
          await _pump(tester, language, mode, surface);

          // La prova guarda davvero la lingua che dice, prima di fotografarla.
          switch (surface) {
            case _Surface.home:
              expect(find.byType(MobileHome), findsOneWidget);
              expect(
                mode == MobileMode.cover
                    ? find.bySemanticsLabel(l10n.actionHandOff)
                    : find.text(l10n.actionHandOff),
                findsOneWidget,
              );
            case _Surface.welcome:
              expect(find.byType(OnboardingView), findsOneWidget);
              expect(find.text(l10n.welcomeSentence), findsOneWidget);
              for (final step in welcomeStepsIn(l10n)) {
                expect(find.text(step), findsOneWidget);
              }
          }
          expect(tester.takeException(), isNull);

          await expectLater(
            find.byType(MobileHome),
            matchesGoldenFile(
              '../goldens/lang_${language.name}_${mode.name}_${surface.name}.png',
            ),
          );
        });
      }
    }
  }
}
