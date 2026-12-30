// Il cambio di lingua dalle impostazioni, con l'app in mano alla persona: la
// sezione «Lingua», il cambio subito (senza riavvio), «Sistema» che segue il
// telefono e la lingua delle notifiche che arrivano in background, dove non
// c'è un widget che ascolti.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:totum_flutter/l10n/l10n.dart';
import 'package:totum_flutter/notifications/app_lifecycle.dart';
import 'package:totum_flutter/notifications/notification_center.dart';
import 'package:totum_flutter/notifications/notification_controller.dart';
import 'package:totum_flutter/models/models.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/state/channel_binding.dart';
import 'package:totum_flutter/state/app_settings.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/storage/device_identity_repository.dart';
import 'package:totum_flutter/storage/language_preference_store.dart';
import 'package:totum_flutter/transport/scenario_hub.dart';
import 'package:totum_flutter/voice/dictation.dart';
import 'package:totum_flutter/voice/dictation_controller.dart';
import 'package:totum_flutter/widgets/settings_page.dart';

import '../support/fake_dictation_engine.dart';
import '../support/fake_notification_center.dart';
import '../support/fixture_channel.dart';
import '../support/home_harness.dart';

/// La chiave di ogni lingua nella sezione «Lingua».
Key _chip(AppLanguage language) => Key('pick.${language.name}');

/// Apre l'elenco delle lingue dalle impostazioni.
Future<void> _openLanguages(WidgetTester tester) async {
  final row = find.byKey(const Key('settings.language'));
  await tester.ensureVisible(row);
  await settle(tester);
  await tester.tap(row);
  await settle(tester);
}

/// Sceglie una lingua dalle impostazioni aperte.
Future<void> _speak(WidgetTester tester, AppLanguage language) async {
  await _openLanguages(tester);
  await tester.scrollUntilVisible(
    find.byKey(_chip(language)),
    60,
    scrollable: find.byType(Scrollable).last,
  );
  await tester.tap(find.byKey(_chip(language)));
  await settle(tester);
}

Future<void> _openSettings(WidgetTester tester) async {
  await tester.tap(find.bySemanticsLabel(itL10n.semanticBrandSettings));
  await settle(tester);
  expect(find.byType(SettingsPage), findsOneWidget);
}

ScenarioHub _hub() => ScenarioHub();

void main() {
  setUpAll(() {
    // I font sono quelli in `assets/google_fonts/`: niente rete nelle prove.
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('la sezione «Lingua»', () {
    testWidgets('elenco «Sistema» e le nove lingue, ciascuna nel suo nome', (tester) async {
      final hub = _hub();
      addTearDown(hub.transport.close);
      await pumpHome(tester, transport: FixtureChannel(hub.transport));
      await _openSettings(tester);

      // La riga dice la lingua in uso; l'elenco si apre toccandola.
      expect(
        find.descendant(
          of: find.byKey(const Key('settings.language')),
          matching: find.text('Sistema'),
        ),
        findsOneWidget,
      );
      await _openLanguages(tester);
      for (final language in AppLanguage.values) {
        await tester.scrollUntilVisible(
          find.byKey(_chip(language)),
          60,
          scrollable: find.byType(Scrollable).last,
        );
        expect(
          find.descendant(
            of: find.byKey(_chip(language)),
            matching: find.text(language.nativeName(itL10n)),
          ),
          findsOneWidget,
          reason: 'nome di ${language.name}',
        );
      }
      // «Sistema» dice quale lingua ne viene fuori.
      await tester.scrollUntilVisible(
        find.byKey(_chip(AppLanguage.system)),
        -60,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Lingua di sistema: Italiano'), findsOneWidget);
    });

    testWidgets('«Sistema» su un telefono che parla una lingua dell’app la nomina', (tester) async {
      final hub = _hub();
      addTearDown(hub.transport.close);
      await pumpHome(
        tester,
        transport: FixtureChannel(hub.transport),
        deviceLocales: const <Locale>[Locale('de', 'DE')],
      );
      await tester.tap(find.bySemanticsLabel(deL10n.semanticBrandSettings));
      await settle(tester);
      expect(inSettings(deL10n.settingsTitle), findsOneWidget);
      await _openLanguages(tester);
      expect(
        find.text(deL10n.languageSystemInUse('Deutsch')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(_chip(AppLanguage.system)),
          matching: find.text(deL10n.languageSystem),
        ),
        findsOneWidget,
      );
    });

    testWidgets('«Sistema» su un telefono che parla una lingua sconosciuta dice che si usa l’inglese', (tester) async {
      final hub = _hub();
      addTearDown(hub.transport.close);
      await pumpHome(
        tester,
        transport: FixtureChannel(hub.transport),
        deviceLocales: const <Locale>[Locale('nl', 'NL')],
      );
      expect(find.text(enL10n.languageSystemMissing), findsNothing);
      await tester.tap(find.bySemanticsLabel(enL10n.semanticBrandSettings));
      await settle(tester);
      expect(inSettings(enL10n.settingsTitle), findsOneWidget);
      expect(find.text('App language'), findsOneWidget);
      await _openLanguages(tester);
      expect(find.text(enL10n.languageSystemMissing), findsOneWidget);
    });
  });

  group('cambio lingua dalle impostazioni', () {
    testWidgets('da italiano a inglese: subito, senza riavvio, e si conserva', (tester) async {
      final hub = _hub();
      addTearDown(hub.transport.close);
      final container = await pumpHome(
        tester,
        transport: FixtureChannel(hub.transport),
      );
      await _openSettings(tester);
      expect(inSettings('Impostazioni'), findsOneWidget);
      expect(find.text('Tema'), findsOneWidget);

      await _speak(tester, AppLanguage.en);

      // La pagina aperta si rifà nella lingua nuova: niente da riavviare.
      expect(inSettings('Settings'), findsOneWidget);
      expect(find.text('Impostazioni'), findsNothing);
      expect(find.text('App language'), findsOneWidget);
      expect(find.text('Theme'), findsOneWidget);
      expect(find.text('Light'), findsOneWidget);
      expect(find.text('Dark'), findsOneWidget);
      // «Sistema» resta solo fra i temi.
      expect(find.text('System'), findsOneWidget);
      expect(find.text('Sistema'), findsNothing);
      expect(container.read(appLanguageProvider), AppLanguage.en);
      expect(container.read(appLocaleProvider), const Locale('en'));
      // La scelta è finita nella custodia (in memoria, nelle prove).
      final store = container.read(languagePreferenceStoreProvider)
          as FakeLanguagePreferenceStore;
      expect(store.saved, AppLanguage.en);

      // Chiusa la pagina, la home parla inglese.
      await tester.tap(find.byTooltip(enL10n.actionClose));
      await settle(tester);
      expect(find.text(enL10n.settingsTitle), findsOneWidget);
      expect(find.text(enL10n.actionHandOff), findsOneWidget);
      expect(find.text(enL10n.actionReject), findsWidgets);

      // E si torna indietro.
      await _openSettingsEnglish(tester);
      await _speak(tester, AppLanguage.it);
      expect(inSettings('Impostazioni'), findsOneWidget);
      expect(store.saved, AppLanguage.it);
    });

    testWidgets('«Sistema» riporta alla lingua del telefono e non lascia nulla nella custodia', (tester) async {
      final hub = _hub();
      addTearDown(hub.transport.close);
      final container = await pumpHome(
        tester,
        transport: FixtureChannel(hub.transport),
        savedLanguage: AppLanguage.ko,
      );
      // La preferenza di un'esecuzione precedente si ritrova all'avvio.
      expect(
        find.bySemanticsLabel(
          lookupAppLocalizations(const Locale('ko')).semanticBrandSettings,
        ),
        findsOneWidget,
      );
      await tester.tap(
        find.bySemanticsLabel(
          lookupAppLocalizations(const Locale('ko')).semanticBrandSettings,
        ),
      );
      await settle(tester);
      // Si sceglie l'italiano e poi «Sistema»: il telefono è in italiano.
      await _speak(tester, AppLanguage.it);
      await _speak(tester, AppLanguage.system);
      expect(inSettings('Impostazioni'), findsOneWidget);
      await _openLanguages(tester);
      expect(find.text('Lingua di sistema: Italiano'), findsOneWidget);
      final store = container.read(languagePreferenceStoreProvider)
          as FakeLanguagePreferenceStore;
      expect(store.saved, isNull);
      expect(container.read(appLanguageProvider), AppLanguage.system);
    });

    testWidgets('il telefono cambia lingua mentre l’app è aperta: con «Sistema» l’app segue', (tester) async {
      final hub = _hub();
      addTearDown(hub.transport.close);
      await pumpHome(tester, transport: FixtureChannel(hub.transport));
      expect(find.bySemanticsLabel(itL10n.semanticSettings), findsOneWidget);

      // La persona sceglie la lingua di questa app nelle impostazioni del
      // telefono: il telefono dice che le sue lingue sono cambiate.
      tester.binding.platformDispatcher.localesTestValue = const <Locale>[
        Locale('de', 'DE'),
      ];
      addTearDown(tester.binding.platformDispatcher.clearLocalesTestValue);
      await settle(tester);

      expect(
        find.bySemanticsLabel(deL10n.semanticSettings),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel(itL10n.semanticSettings), findsNothing);
    });

    testWidgets('una lingua scelta non segue più il telefono', (tester) async {
      final hub = _hub();
      addTearDown(hub.transport.close);
      await pumpHome(
        tester,
        transport: FixtureChannel(hub.transport),
        savedLanguage: AppLanguage.ja,
      );
      tester.binding.platformDispatcher.localesTestValue = const <Locale>[
        Locale('de', 'DE'),
      ];
      addTearDown(tester.binding.platformDispatcher.clearLocalesTestValue);
      await settle(tester);
      // Resta giapponese: è la persona ad averlo scelto.
      expect(
        find.bySemanticsLabel(
          lookupAppLocalizations(const Locale('ja')).semanticSettings,
        ),
        findsOneWidget,
      );
    });
  });

  group('le notifiche in background', () {
    test('parlano la lingua dell’app senza un widget che le ascolti, e cambiano con lei', () async {
      final hub = ScenarioHub(journal: const <ProtocolMessage>[]);
      final phone = FakeNotificationCenter();
      final store = FakeLanguagePreferenceStore();
      final container = ProviderContainer(
        overrides: <Override>[
          totumTransportProvider.overrideWithValue(hub.transport),
          notificationCenterProvider.overrideWithValue(phone),
          languageStore(store),
          deviceSpeaks(italianLocales),
          // Un computer associato: la custodia letta non toglie le notifiche.
          channelRepositoryProvider.overrideWithValue(
            DeviceIdentityRepository(records: pairedRecords()),
          ),
        ],
      );
      addTearDown(container.dispose);
      addTearDown(hub.transport.close);
      // Come la shell: il controllore delle notifiche vive quanto l'app.
      // Qui nasce prima di chi legge le parole dell'app, così la prova
      // copre anche il caso in cui la lingua cambia e la notifica a schermo
      // viene riscritta prima che i provider derivati si aggiornino.
      container.read(notificationsProvider);
      await container.read(custodyProvider.future);
      await _streaming(container);

      // La persona lascia l'app: una richiesta nuova la avvisa in italiano.
      container.read(appLifecycleProvider.notifier).state =
          AppLifecycleState.paused;
      hub.raiseApprovalRequest(
        sessionId: 'totum.session.lingua',
        action: 'Installare dipendenza yaml@2.6',
        risk: RiskClass.low,
      );
      await _until(
        () => phone.shown.isNotEmpty,
        'la notifica in italiano',
      );
      expect(phone.visible?.title, 'Totum');
      expect(
        phone.visible?.body,
        'Claude Code chiede un\'autorizzazione',
      );

      // Cambia lingua dalle impostazioni (qui dallo stato, come fa il
      // foglio): la notifica a schermo lo dice nella lingua nuova.
      await container.read(appLanguageProvider.notifier).select(AppLanguage.en);
      await _until(
        () => phone.shown.length > 1,
        'la notifica ripubblicata in inglese',
      );
      expect(
        phone.visible?.body,
        'Claude Code asks for permission',
      );

      // E la prossima richiesta arriva già nella lingua nuova: con due
      // sessioni che aspettano, la notifica le conta.
      hub.raiseApprovalRequest(
        sessionId: 'totum.session.lingua.due',
        action: 'Reload production reverse proxy configuration',
        risk: RiskClass.low,
      );
      await _until(
        () => phone.shown.length > 2,
        'la notifica delle due sessioni',
      );
      expect(phone.visible?.body, '2 sessions are waiting for you: Claude Code');
      // Risolte entrambe, la notifica si toglie.
      hub.resolveApprovalRequest('totum.session.lingua');
      hub.resolveApprovalRequest('totum.session.lingua.due');
      await _until(() => phone.visible == null, 'la notifica tolta');
      expect(store.saved, AppLanguage.en);
    });
  });

  group('la dettatura', () {
    testWidgets('ascolta nella lingua dell’app e la segue quando cambia', (tester) async {
      final hub = ScenarioHub();
      addTearDown(hub.transport.close);
      final engine = FakeDictationEngine(
        availability: const DictationAvailability(
          available: true,
          supportedLocales: <String>['de-DE', 'en-US', 'it-IT', 'ja-JP'],
        ),
      );
      final container = await pumpHome(
        tester,
        transport: FixtureChannel(hub.transport),
        overrides: <Override>[dictationEngineProvider.overrideWithValue(engine)],
      );
      // Dal microfono del lavoro: il telefono ascolta in italiano.
      container
          .read(totumProvider.notifier)
          .setSheet(const DetailSheet('totum.session.3'));
      await settle(tester);
      await press(tester, workKey('mic'));
      expect(engine.listens, isNotEmpty);
      expect(engine.listens.last.localeId, 'it-IT');

      // Si passa al giapponese: il prossimo giro ascolta in giapponese.
      await container.read(appLanguageProvider.notifier).select(AppLanguage.ja);
      await settle(tester);
      await container
          .read(dictationProvider.notifier)
          .dictate(const ReplyTarget('totum.session.3'));
      await settle(tester);
      expect(engine.listens.last.localeId, 'ja-JP');

      // Una lingua scelta per la dettatura vince su quella dell'app.
      await container
          .read(appSettingsProvider.notifier)
          .change((now) => now.copyWith(dictationLanguage: () => 'de-DE'));
      await container
          .read(dictationProvider.notifier)
          .dictate(const ReplyTarget('totum.session.3'));
      await settle(tester);
      expect(engine.listens.last.localeId, 'de-DE');
    });

    testWidgets('una lingua che il motore non ha ricade sulla prima disponibile', (tester) async {
      final hub = ScenarioHub();
      addTearDown(hub.transport.close);
      final engine = FakeDictationEngine(
        availability: const DictationAvailability(
          available: true,
          // Nessun portoghese: il motore offre solo queste.
          supportedLocales: <String>['fr-FR', 'en-US'],
        ),
      );
      final container = await pumpHome(
        tester,
        transport: FixtureChannel(hub.transport),
        overrides: <Override>[dictationEngineProvider.overrideWithValue(engine)],
      );
      await container.read(appLanguageProvider.notifier).select(AppLanguage.ptBr);
      await settle(tester);
      container
          .read(totumProvider.notifier)
          .setSheet(const DetailSheet('totum.session.3'));
      await settle(tester);
      await press(tester, workKey('mic'));
      expect(engine.listens.last.localeId, 'fr-FR');
    });
  });
}

/// Apre le impostazioni quando l'app è in inglese.
Future<void> _openSettingsEnglish(WidgetTester tester) async {
  await tester.tap(find.bySemanticsLabel(enL10n.semanticBrandSettings));
  await settle(tester);
}

/// Fa girare il ciclo di eventi finché [ready], con un tetto.
Future<void> _until(bool Function() ready, String because) async {
  for (var i = 0; i < 300; i++) {
    await pumpEventQueue();
    if (ready()) return;
  }
  fail('condizione non raggiunta: $because');
}

/// Attende che lo store abbia aperto lo stream.
Future<void> _streaming(ProviderContainer container) async {
  await _until(
    () =>
        container.read(totumProvider).connectionState ==
        ConnectionLifecycleState.streaming,
    'stream aperto',
  );
}

