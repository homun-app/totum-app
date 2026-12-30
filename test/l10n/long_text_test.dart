// I testi lunghi nelle tre modalità. Il tedesco e il francese sono, in media,
// un quinto più lunghi dell'inglese, e il giapponese scrive con altri
// caratteri: a 1,3× — il testo ingrandito che le prove di accessibilità usano
// già per l'italiano — nulla va in overflow in nessuna schermata che dice
// qualcosa, e i tasti restano su una riga (un'etichetta che va a capo esce dal
// tasto, che ha un'altezza fissa). I tasti della home si guardano in tutte e
// nove le lingue, anche senza ingrandire: è lì che lo spazio è più stretto
// (sulla Cover «Approva» divide la riga con «Rifiuta», e il tedesco aveva un
// verbo che non ci stava).

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:totum_flutter/widgets/home_bar.dart';
import 'package:totum_flutter/l10n/l10n.dart';
import 'package:totum_flutter/models/models.dart';
import 'package:totum_flutter/state/channel_binding.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/storage/device_identity_repository.dart';
import 'package:totum_flutter/transport/channel_transport.dart';
import 'package:totum_flutter/transport/controller_grants.dart';
import 'package:totum_flutter/transport/scenario_hub.dart';
import 'package:totum_flutter/views/mobile_home.dart';
import 'package:totum_flutter/views/onboarding_view.dart';
import 'package:totum_flutter/widgets/sheet_confirm.dart';
import 'package:totum_flutter/widgets/hand_off_page.dart';
import 'package:totum_flutter/widgets/settings_page.dart';
import 'package:totum_flutter/widgets/ui.dart';

import '../support/fixture_channel.dart';
import '../support/home_harness.dart';

/// Le lingue con i testi più lunghi, e quella con un'altra scrittura.
const List<AppLanguage> _longest = <AppLanguage>[
  AppLanguage.de,
  AppLanguage.fr,
  AppLanguage.ja,
];

/// Il testo ingrandito.
const double _scale = 1.3;

final Override _noHub = hubBindingProvider.overrideWith((ref) async => null);

enum _State {
  home,
  offline,
  confirm,
  newTask,
  detail,
  settings,
  welcome,

  /// La riga sobria di chi non ha ancora accesso: una frase lunga, in tre
  /// modalità.
  accessNotice,
}

/// Monte la schermata [state] dell'app nella lingua e nella modalità date, e
/// restituisce il contenitore, da chiudere prima della schermata dopo
/// (`closeHome`).
Future<ProviderContainer> _pumpState(
  WidgetTester tester,
  AppLanguage language,
  MobileMode mode,
  _State state, {
  double scale = _scale,
}) async {
  final l10n = lookupAppLocalizations(language.locale!);
  switch (state) {
    case _State.offline:
      final container = await pumpHome(
        tester,
        size: modeWindows[mode]!,
        features: modeFeatures(mode),
        transport: FailingChannel(
          ChannelCloseReason.connectionFailed,
          hubName: 'Mac di casa',
        ),
        overrides: <Override>[
          channelRepositoryProvider.overrideWithValue(
            DeviceIdentityRepository(records: pairedRecords()),
          ),
        ],
        textScale: scale,
        deviceLocales: <Locale>[language.locale!],
      );
      await waitFor(
        tester,
        () => find.text(l10n.actionRetry).evaluate().isNotEmpty,
        because: 'computer irraggiungibile in ${language.name}',
      );
      await settle(tester);
      expect(find.text(l10n.actionRetry), findsOneWidget);
      return container;
    case _State.welcome:
      final container = await pumpHome(
        tester,
        size: modeWindows[mode]!,
        features: modeFeatures(mode),
        overrides: <Override>[_noHub],
        textScale: scale,
        deviceLocales: <Locale>[language.locale!],
      );
      expect(find.byType(OnboardingView), findsOneWidget);
      expect(find.text(l10n.welcomeSentence), findsOneWidget);
      for (final step in welcomeStepsIn(l10n)) {
        expect(find.text(step), findsOneWidget);
      }
      return container;
    case _State.accessNotice:
      final noAccess = ScenarioHub(grants: ControllerGrantConfig.none);
      addTearDown(noAccess.transport.close);
      final container = await pumpHome(
        tester,
        size: modeWindows[mode]!,
        features: modeFeatures(mode),
        transport: FixtureChannel(noAccess.transport),
        textScale: scale,
        deviceLocales: <Locale>[language.locale!],
      );
      await waitFor(
        tester,
        () => find.byKey(const Key('access.notice')).evaluate().isNotEmpty,
        because: 'riga dell\'accesso non concesso in ${language.name}',
      );
      expect(find.text(l10n.accessNotGranted), findsOneWidget);
      return container;
    case _State.home:
    case _State.confirm:
    case _State.newTask:
    case _State.detail:
    case _State.settings:
      final hub = ScenarioHub();
      addTearDown(hub.transport.close);
      final container = await pumpHome(
        tester,
        size: modeWindows[mode]!,
        features: modeFeatures(mode),
        transport: FixtureChannel(hub.transport),
        textScale: scale,
        deviceLocales: <Locale>[language.locale!],
      );
      expect(find.byType(MobileHome), findsOneWidget);
      switch (state) {
        case _State.confirm:
          container.read(totumProvider.notifier).setSheet(
            const ConfirmSheet('totum.session.2'),
          );
          await settle(tester);
          expect(find.byType(ConfirmSheetBody), findsOneWidget);
        case _State.newTask:
          container.read(totumProvider.notifier).setSheet(const NewTaskSheet());
          await settle(tester);
          expect(find.byType(HandOffPage), findsOneWidget);
        case _State.detail:
          container.read(totumProvider.notifier).setSheet(
            const DetailSheet('totum.session.3'),
          );
          await settle(tester);
          expect(find.byKey(const Key('detail.title')), findsOneWidget);
        case _State.settings:
          container.read(totumProvider.notifier).setSheet(const SettingsSheet());
          await settle(tester);
          expect(find.byType(SettingsPage), findsOneWidget);
          // La riga della lingua dice quella in uso.
          expect(
            find.descendant(
              of: find.byKey(const Key('settings.language')),
              matching: find.text(l10n.languageSystem),
            ),
            findsOneWidget,
          );
        case _State.home:
        default:
          break;
      }
      return container;
  }
}

/// I testi dentro i tasti ad altezza fissa e le chips, con quante righe
/// occupano: un'etichetta su due righe esce dal tasto.
List<(String text, int lines)> _labelLines(WidgetTester tester) {
  final paragraphs = find.descendant(
    of: find.byType(TotumKey),
    matching: find.byType(RichText),
  );
  final chips = find.descendant(
    of: find.byType(TotumChip),
    matching: find.byType(RichText),
  );
  final lines = <(String, int)>[];
  final bar = find.descendant(
    of: find.byType(HomeBar),
    matching: find.byType(RichText),
  );
  for (final finder in <Finder>[paragraphs, chips, bar]) {
    for (var i = 0; i < finder.evaluate().length; i++) {
      final paragraph = tester.renderObject<RenderParagraph>(finder.at(i));
      final text = paragraph.text.toPlainText();
      if (text.trim().isEmpty) continue;
      final boxes = paragraph.getBoxesForSelection(
        TextSelection(baseOffset: 0, extentOffset: text.length),
      );
      final rows = boxes.map((box) => box.top.round()).toSet().length;
      lines.add((text, rows));
    }
  }
  return lines;
}

void _expectOneLine(List<(String text, int lines)> labels, String where) {
  for (final (text, lines) in labels) {
    expect(lines, 1, reason: '«$text» va a capo su $where');
  }
}

void main() {
  setUpAll(() {
    // I font sono quelli in `assets/google_fonts/`: niente rete nelle prove.
    // Il giapponese si misura uguale anche senza un font che lo disegni (un
    // carattere mancante occupa lo spazio di uno pieno), quindi qui non si
    // salta nulla.
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('i tasti della home in tutte le nove lingue', () {
    for (final language in AppLanguage.values.where(
      (language) => language != AppLanguage.system,
    )) {
      for (final mode in MobileMode.values) {
        for (final scale in <double>[1, _scale]) {
          testWidgets(
            '${language.name} ${mode.name} a $scale×: i tasti restano su una riga',
            (tester) async {
              await _pumpState(tester, language, mode, _State.home, scale: scale);
              expect(tester.takeException(), isNull);
              final labels = _labelLines(tester);
              // Sullo schermo esterno i tasti fissi sono icone.
              if (mode != MobileMode.cover) expect(labels, isNotEmpty);
              _expectOneLine(labels, 'la home ${mode.name} in ${language.name}');
            },
          );
        }
      }
    }
  });

  group('i testi lunghi a 1,3×', () {
    for (final language in _longest) {
      for (final mode in MobileMode.values) {
        testWidgets(
          '${language.name} ${mode.name}: niente va in overflow, i tasti su una riga',
          (tester) async {
            for (final state in _State.values) {
              final container = await _pumpState(
                tester,
                language,
                mode,
                state,
              );
              expect(
                tester.takeException(),
                isNull,
                reason: '${state.name} ${mode.name} in ${language.name}',
              );
              _expectOneLine(
                _labelLines(tester),
                '${state.name} ${mode.name} in ${language.name}',
              );
              // Si smonta tutto, e si rilascia il contenitore, prima della
              // schermata dopo.
              await closeHome(tester, container);
            }
          },
        );
      }
    }
  });
}
