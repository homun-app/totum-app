// Le schermate principali come le vede chi parla italiano, inglese o
// giapponese: il benvenuto, la home (in Full e sulla Cover), il foglio di
// conferma, quello della nuova attività, le impostazioni e gli stati
// d'errore del collegamento. Per ogni schermata si cercano le parole della
// lingua — prese dalle classi generate, non scritte nella prova — e si
// controlla che non resti a schermo l'italiano quando l'app ne parla un'altra.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:totum_flutter/l10n/l10n.dart';
import 'package:totum_flutter/models/models.dart';
import 'package:totum_flutter/state/channel_binding.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/storage/device_identity_repository.dart';
import 'package:totum_flutter/transport/channel_transport.dart';
import 'package:totum_flutter/transport/scenario_hub.dart';
import 'package:totum_flutter/views/mobile_home.dart';
import 'package:totum_flutter/views/onboarding_view.dart';
import 'package:totum_flutter/widgets/sheet_confirm.dart';
import 'package:totum_flutter/widgets/hand_off_page.dart';
import 'package:totum_flutter/widgets/settings_page.dart';

import '../support/fixture_channel.dart';
import '../support/home_harness.dart';

const List<AppLanguage> _languages = <AppLanguage>[
  AppLanguage.it,
  AppLanguage.en,
  AppLanguage.ja,
];

final Override _noHub = hubBindingProvider.overrideWith((ref) async => null);

/// L'app in [language] sopra l'hub sintetico, connesso.
Future<ProviderContainer> _connectedHome(
  WidgetTester tester,
  AppLanguage language, {
  MobileMode mode = MobileMode.full,
}) async {
  final hub = ScenarioHub();
  addTearDown(hub.transport.close);
  final container = await pumpHome(
    tester,
    size: modeWindows[mode]!,
    features: modeFeatures(mode),
    transport: FixtureChannel(hub.transport),
    deviceLocales: <Locale>[language.locale!],
  );
  expect(find.byType(MobileHome), findsOneWidget);
  return container;
}

void main() {
  setUpAll(() {
    // I font sono quelli in `assets/google_fonts/`: niente rete nelle prove.
    // Le parole si cercano come testo: il giapponese si trova anche senza un
    // font che lo disegni.
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  for (final language in _languages) {
    final l10n = lookupAppLocalizations(language.locale!);
    // Quel che dice l'app in italiano: non deve restare a schermo quando
    // l'app parla un'altra lingua.
    final italian = language == AppLanguage.it ? l10n : itL10n;

    group('in ${language.name}', () {
      testWidgets('il benvenuto', (tester) async {
        await pumpHome(
          tester,
          overrides: <Override>[_noHub],
          deviceLocales: <Locale>[language.locale!],
        );
        expect(find.byType(OnboardingView), findsOneWidget);
        expect(find.text(l10n.welcomeSentence), findsOneWidget);
        for (final step in welcomeStepsIn(l10n)) {
          expect(find.text(step), findsOneWidget);
        }
        expect(find.text(l10n.actionPairComputer), findsOneWidget);
        expect(find.bySemanticsLabel(l10n.actionPairComputer), findsOneWidget);
        expect(find.bySemanticsLabel(l10n.semanticSettings), findsOneWidget);
        if (italian.welcomeSentence != l10n.welcomeSentence) {
          expect(find.text(italian.welcomeSentence), findsNothing);
          for (final step in welcomeStepsIn(italian)) {
            expect(find.text(step), findsNothing);
          }
          expect(find.text(italian.actionPairComputer), findsNothing);
        }
      });

      testWidgets('la home in Full: barra, sezione, stati e tempo', (tester) async {
        await _connectedHome(tester, language);
        expect(find.text(l10n.settingsTitle), findsOneWidget);
        expect(find.text(l10n.filtersTitle), findsOneWidget);
        expect(find.text(l10n.actionHandOff), findsOneWidget);
        expect(find.text(l10n.actionReject), findsWidgets);
        expect(find.text(l10n.actionApprove), findsWidgets);
        // Ferme, concluse e non verificabili stanno nei progetti chiusi.
        expect(find.text(l10n.taskSessionEnded), findsNothing);
        // Lo stato delle righe che chiedono si legge subito; per arrivare in
        // fondo si scorre.
        final words = <String>{};
        void read() => words.addAll(<String>[
              for (final text in tester.widgetList<Text>(find.byType(Text)))
                ?text.data ?? text.textSpan?.toPlainText(),
            ]);
        read();
        final list = find.byType(Scrollable).first;
        await openProjects(tester);
        for (var i = 0; i < 6; i++) {
          read();
          await tester.drag(list, const Offset(0, -160));
          await settle(tester);
        }
        read();
        // La conclusa non si elenca più.
        expect(words, isNot(contains(l10n.taskSessionEnded)));
        // Le righe dicono lo stato con le parole della lingua (quando non
        // c'è un compito da mostrare), il rischio e il tempo passato.
        for (final word in <String>[
          l10n.taskRunning,
          l10n.taskSessionPaused,
          l10n.taskAgentReportedError,
          l10n.taskStateUnverifiable,
        ]) {
          // Sotto il suo progetto un lavoro lo dice accanto al tempo.
          expect(words, contains(endsWith(word)), reason: word);
        }
        // Il tempo sta accanto allo stato.
        expect(words.where((w) => w.contains(l10n.timeNow)), isNotEmpty);
        // L'intestazione dice il computer e lo stato del collegamento.
        expect(
          find.bySemanticsLabel('Mac di casa · ${l10n.connectionLive}'),
          findsOneWidget,
        );
        if (italian.taskRunning != l10n.taskRunning) {
          expect(words, isNot(contains(italian.taskRunning)));
          expect(find.text(italian.actionReject), findsNothing);
        }
      });

      testWidgets('la home sulla Cover: chi aspetta e i comandi', (
        tester,
      ) async {
        await _connectedHome(tester, language, mode: MobileMode.cover);
        expect(find.text(l10n.actionReject), findsWidgets);
        expect(find.text(l10n.actionApprove), findsWidgets);
        expect(
          find.bySemanticsLabel(RegExp(RegExp.escape(l10n.statusApproval))),
          findsWidgets,
        );
        if (italian.actionApprove != l10n.actionApprove) {
          expect(find.text(italian.actionApprove), findsNothing);
          expect(find.text(italian.actionReject), findsNothing);
        }
      });

      testWidgets('il foglio di conferma', (tester) async {
        final container = await _connectedHome(tester, language);
        container.read(totumProvider.notifier).setSheet(
          const ConfirmSheet('totum.session.2'),
        );
        await settle(tester);
        expect(find.byType(ConfirmSheetBody), findsOneWidget);
        expect(find.text(l10n.sensitiveOperation.toUpperCase()), findsOneWidget);
        expect(
          find.text(l10n.holdToVerb(l10n.verbApprove)),
          findsOneWidget,
        );
        if (italian.sensitiveOperation != l10n.sensitiveOperation) {
          expect(
            find.text(italian.sensitiveOperation.toUpperCase()),
            findsNothing,
          );
          expect(
            find.text(italian.holdToVerb(italian.verbApprove)),
            findsNothing,
          );
        }
      });

      testWidgets('il foglio della nuova attività', (tester) async {
        final container = await _connectedHome(tester, language);
        container.read(totumProvider.notifier).setSheet(const NewTaskSheet());
        await settle(tester);
        expect(find.byType(HandOffPage), findsOneWidget);
        expect(find.text(l10n.handOffTitle), findsOneWidget);
        if (italian.handOffTitle != l10n.handOffTitle) {
          expect(find.text(italian.handOffTitle), findsNothing);
        }
      });

      testWidgets('le impostazioni, con la sezione della lingua', (tester) async {
        final container = await _connectedHome(tester, language);
        container.read(totumProvider.notifier).setSheet(const SettingsSheet());
        await settle(tester);
        expect(find.byType(SettingsPage), findsOneWidget);
        expect(inSettings(l10n.settingsTitle), findsOneWidget);
        for (final section in <String>[
          l10n.sectionComputer,
          l10n.sectionSecurity,
          l10n.sectionLook,
          l10n.sectionNotifications,
        ]) {
          // Un titolo può coincidere con una parola della sezione (in
          // giapponese «通知» è sia il titolo sia l'interruttore).
          expect(find.text(section), findsWidgets, reason: section);
        }
        expect(find.text(l10n.themeLight), findsOneWidget);
        expect(find.text(l10n.themeDark), findsOneWidget);
        // «Sistema» lo dicono il tema e la lingua.
        expect(find.text(l10n.themeSystem), findsNWidgets(2));
        if (italian.settingsTitle != l10n.settingsTitle) {
          expect(find.text(italian.settingsTitle), findsNothing);
          expect(find.text(italian.themeLight), findsNothing);
        }
      });

      testWidgets('il computer irraggiungibile: titolo, consigli, «riprova»', (
        tester,
      ) async {
        final container = await pumpHome(
          tester,
          transport: FailingChannel(
            ChannelCloseReason.connectionFailed,
            hubName: 'Mac di casa',
          ),
          overrides: <Override>[
            channelRepositoryProvider.overrideWithValue(
              DeviceIdentityRepository(records: pairedRecords()),
            ),
          ],
          deviceLocales: <Locale>[language.locale!],
        );
        await waitFor(
          tester,
          () => container.read(totumProvider).hubName == 'Mac di casa',
          because: 'nome del computer dalla custodia, in ${language.name}',
        );
        await waitFor(
          tester,
          () => find.text(l10n.actionRetry).evaluate().isNotEmpty,
          because: 'computer irraggiungibile in ${language.name}',
        );
        await settle(tester);
        expect(find.text(l10n.unreachableTitle('Mac di casa')), findsOneWidget);
        expect(find.text(l10n.actionRetry), findsOneWidget);
        if (italian.actionRetry != l10n.actionRetry) {
          expect(find.text(italian.actionRetry), findsNothing);
          expect(find.text(italian.unreachableTitle('Mac di casa')), findsNothing);
        }
        // Il backoff di riconnessione resta programmato: si rilascia qui.
        await closeHome(tester, container);
      });

      testWidgets('il computer revocato: lo si dice, e si associa di nuovo', (
        tester,
      ) async {
        final container = await pumpHome(
          tester,
          transport: FailingChannel(ChannelCloseReason.revoked),
          deviceLocales: <Locale>[language.locale!],
        );
        await waitFor(
          tester,
          () => find.text(l10n.actionPairAgain).evaluate().isNotEmpty,
          because: 'revoca in ${language.name}',
        );
        await settle(tester);
        expect(find.text(l10n.actionPairAgain), findsOneWidget);
        if (italian.actionPairAgain != l10n.actionPairAgain) {
          expect(find.text(italian.actionPairAgain), findsNothing);
        }
        await closeHome(tester, container);
      });
    });
  }
}
