import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:totum_flutter/data/licenses.dart';
import 'package:totum_flutter/app_info.dart';
import 'package:totum_flutter/identity/device_unlock.dart';
import 'package:totum_flutter/state/app_settings.dart';
import 'package:totum_flutter/state/send_confirmation.dart';
import 'package:totum_flutter/voice/dictation.dart';
import 'package:totum_flutter/widgets/page_key.dart';
import 'package:local_auth/local_auth.dart';
import 'package:totum_flutter/state/channel_binding.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/storage/device_identity_repository.dart';
import 'package:totum_flutter/storage/secure_records.dart';
import 'package:totum_flutter/theme/totum_theme.dart';
import 'package:totum_flutter/transport/channel_transport.dart';
import 'package:totum_flutter/transport/fixture_transport.dart';
import 'package:totum_flutter/transport/scenario_hub.dart';
import 'package:totum_flutter/transport/totum_transport.dart';
import 'package:totum_flutter/views/onboarding_view.dart';
import 'package:totum_flutter/widgets/settings_page.dart';

import 'support/fake_dictation_engine.dart';
import 'support/fixture_channel.dart';
import 'support/fake_secure_records.dart';
import 'support/home_harness.dart';

ScenarioHub _hub() {
  final hub = ScenarioHub();
  addTearDown(hub.transport.close);
  return hub;
}

/// La chiave pubblica del telefono nella custodia.
String? _phoneKey(_ForgettingRecords records) {
  final raw = records.values[DeviceIdentityRepository.deviceRecordKey];
  if (raw == null) return null;
  return (jsonDecode(raw) as Map<String, Object?>)['publicKey'] as String?;
}

/// Custodia che, quando si dimentica il computer, lo toglie anche al canale:
/// è ciò che il trasporto di produzione rilegge dalla custodia.
final class _ForgettingRecords implements SecureRecords {
  _ForgettingRecords(this.channel);

  final BoundLikeChannel channel;
  final FakeSecureRecords inner = FakeSecureRecords();

  int get deletes => inner.deletes;

  Map<String, String> get values => inner.values;

  @override
  Future<String?> read(String key) => inner.read(key);

  @override
  Future<void> write(String key, String value) => inner.write(key, value);

  @override
  Future<void> delete(String key) async {
    if (key == DeviceIdentityRepository.hubsRecordKey) channel.bound = false;
    await inner.delete(key);
  }
}

/// Il canale visto dal telefono: finché la custodia ha il computer si
/// collega, dopo la rimozione non trova più nulla.
final class BoundLikeChannel
    implements TotumTransport, ChannelGrantSource, ChannelControllerIdentity {
  BoundLikeChannel(this.inner);

  final FixtureChannel inner;
  bool bound = true;
  int connects = 0;

  @override
  bool get isConnected => inner.isConnected;

  @override
  ControllerGrantConfig get grants => inner.grants;

  @override
  int get grantRevision => inner.grantRevision;

  @override
  String get hubName => inner.hubName;

  @override
  String? get controllerId => inner.controllerId;

  @override
  Future<void> connect() {
    connects += 1;
    if (!bound) {
      throw const ChannelTransportException(
        ChannelCloseReason.unconfigured,
        'nessun computer associato',
      );
    }
    return inner.connect();
  }

  @override
  Future<void> close() => inner.close();

  @override
  Future<Map<String, Object?>?> receive() => inner.receive();

  @override
  Future<void> send(Map<String, Object?> document) => inner.send(document);
}

/// Porta in vista la voce [key] e la tocca.
Future<void> _tapIn(WidgetTester tester, String key) async {
  await tester.ensureVisible(find.byKey(Key(key)));
  await settle(tester);
  await tester.tap(find.byKey(Key(key)));
  await settle(tester);
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('la barra e il wordmark aprono le stesse impostazioni',
      (tester) async {
    await pumpHome(tester, transport: FixtureChannel(_hub().transport));

    await tester.tap(find.bySemanticsLabel('Impostazioni'));
    await settle(tester);
    expect(find.byType(SettingsPage), findsOneWidget);
    expect(inSettings('Impostazioni'), findsOneWidget);
    await tester.tap(find.byTooltip('Chiudi'));
    await settle(tester);
    expect(find.byType(SettingsPage), findsNothing);

    await tester.tap(find.bySemanticsLabel('Totum: impostazioni'));
    await settle(tester);
    expect(find.byType(SettingsPage), findsOneWidget);
    // Il vecchio menu d'ispezione non esiste più.
    expect(find.text('DISPOSITIVO'), findsNothing);
  });

  testWidgets('contenuto: tutti i gruppi, con i dettagli tecnici chiusi',
      (tester) async {
    await pumpHome(
      tester,
      transport: FixtureChannel(_hub().transport),
      overrides: <Override>[
        channelRepositoryProvider.overrideWithValue(
          DeviceIdentityRepository(records: pairedRecords(computer: 'Mac di casa')),
        ),
      ],
    );
    await tester.tap(find.bySemanticsLabel('Impostazioni'));
    await settle(tester);

    expect(inSettings('Mac di casa'), findsOneWidget);
    expect(inSettings('Connesso'), findsOneWidget);
    expect(find.text(itL10n.actionPairAgain), findsOneWidget);
    expect(find.text('Dimentica questo computer'), findsOneWidget);
    for (final title in <String>[
      'Computer',
      'Agenti',
      'Notifiche',
      'Sicurezza',
      'Voce',
      'Aspetto',
      'Informazioni',
    ]) {
      expect(inSettings(title), findsOneWidget, reason: title);
    }
    expect(find.textContaining(appVersion), findsOneWidget);
    // Nelle prove il componente del «Fuori casa» non c'è, e la riga lo dice.
    expect(find.textContaining('Manca il collegamento'), findsOneWidget);
    expect(find.byKey(const Key('technical.body')), findsNothing);
    expect(find.text('DETTAGLI TECNICI'), findsOneWidget);
  });

  testWidgets('la licenza dice dov\'è il codice e apre i testi', (tester) async {
    await pumpHome(tester, transport: FixtureChannel(_hub().transport));
    await tester.tap(find.bySemanticsLabel('Impostazioni'));
    await settle(tester);

    expect(find.textContaining('senza alcuna garanzia'), findsOneWidget);
    expect(find.textContaining(sourceCode), findsOneWidget);
    final read = find.byKey(const ValueKey('settings.licenses'));
    await tester.ensureVisible(read);
    await settle(tester);
    await tester.tap(read);
    await settle(tester);
    expect(find.byType(LicensePage), findsOneWidget);
  });

  testWidgets('i dettagli tecnici si aprono e dicono canale, permessi e custodia',
      (tester) async {
    await pumpHome(
      tester,
      transport: FixtureChannel(_hub().transport),
      overrides: <Override>[
        channelRepositoryProvider.overrideWithValue(
          DeviceIdentityRepository(records: pairedRecords()),
        ),
      ],
    );
    await tester.tap(find.bySemanticsLabel('Impostazioni'));
    await settle(tester);

    await waitFor(
      tester,
      () => find.byKey(const Key('settings.forget')).evaluate().isNotEmpty,
      because: 'custodia letta',
    );
    await tester.ensureVisible(find.byKey(const Key('technical.toggle')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('technical.toggle')));
    await settle(tester);
    await tester.ensureVisible(find.byKey(const Key('technical.body')));
    await settle(tester);

    expect(find.byKey(const Key('technical.body')), findsOneWidget);
    expect(find.text('Stato del canale'), findsOneWidget);
    expect(find.text('Connesso'), findsWidgets);
    expect(find.text('Identificativo del telefono'), findsOneWidget);
    expect(
      find.text('00112233445566778899aabbccddeeff'),
      findsOneWidget,
    );
    expect(find.text('Permessi'), findsOneWidget);
    expect(find.textContaining('classe massima high'), findsOneWidget);
    expect(
      find.text('TLS 1.3 con certificato del computer verificato (pinning)'),
      findsOneWidget,
    );
    expect(find.text('Impronta del computer'), findsOneWidget);
    expect(find.textContaining('cdcdcdcd'), findsWidgets);

    // Si richiudono.
    await tester.ensureVisible(find.byKey(const Key('technical.toggle')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('technical.toggle')));
    await settle(tester);
    expect(find.byKey(const Key('technical.body')), findsNothing);
  });

  testWidgets('il tema si sceglie fra Chiaro, Scuro e Sistema', (tester) async {
    final container = await pumpHome(
      tester,
      transport: FixtureChannel(_hub().transport),
    );
    expect(container.read(appThemeProvider), AppTheme.dark);
    // L'app è costruita sul tema scelto: qui scuro, come all'avvio di prova.
    expect(
      Theme.of(tester.element(find.byType(Scaffold).first)).brightness,
      Brightness.dark,
    );

    await tester.tap(find.bySemanticsLabel('Impostazioni'));
    await settle(tester);
    await _tapIn(tester, 'settings.theme.light');
    expect(container.read(appThemeProvider), AppTheme.light);
    expect(
      Theme.of(tester.element(find.byType(SettingsPage))).brightness,
      Brightness.light,
    );
    await _tapIn(tester, 'settings.theme.system');
    expect(container.read(appThemeProvider), AppTheme.system);
    expect(AppTheme.system.themeMode, ThemeMode.system);
    expect(AppTheme.light.themeMode, ThemeMode.light);
    expect(AppTheme.dark.themeMode, ThemeMode.dark);
    expect(
      AppTheme.values.map((t) => t.label(itL10n)),
      <String>['Chiaro', 'Scuro', 'Sistema'],
    );
  });

  testWidgets('colore e grandezza cambiano subito tutta l\'app, non il logo', (
    tester,
  ) async {
    final container = await pumpHome(
      tester,
      transport: FixtureChannel(_hub().transport),
    );
    await tester.tap(find.bySemanticsLabel('Impostazioni'));
    await settle(tester);
    await _tapIn(tester, 'settings.accent.violet');
    await _tapIn(tester, 'settings.textSize.largest');
    final context = tester.element(find.byType(SettingsPage));
    expect(context.totum.primary, const Color(0xFFB79BFF));
    expect(context.type.body, 21);
    expect(find.textContaining('Viola'), findsOneWidget);
    expect(container.read(appSettingsProvider).accent, AccentChoice.violet);
    expect(tester.takeException(), isNull);
  });

  testWidgets('allentare una protezione chiede l\'impronta; se il telefono non '
      'può, lo dice e non cambia', (tester) async {
    var asked = 0;
    final container = await pumpHome(
      tester,
      transport: FixtureChannel(_hub().transport),
      overrides: <Override>[
        deviceUnlockProvider.overrideWithValue(
          DeviceUnlock(
            authenticate: ({
              required String localizedReason,
              required bool biometricOnly,
            }) async {
              asked++;
              throw const LocalAuthException(
                code: LocalAuthExceptionCode.noBiometricsEnrolled,
              );
            },
          ),
        ),
      ],
    );
    await tester.tap(find.bySemanticsLabel('Impostazioni'));
    await settle(tester);
    await _tapIn(tester, 'settings.sends.all');
    expect(asked, 0, reason: 'proteggere di più non chiede nulla');
    await _tapIn(tester, 'settings.sends.none');
    expect(asked, 1);
    expect(container.read(appSettingsProvider).sends, SendConfirmation.all);
    expect(find.byKey(const Key('settings.security.problem')), findsOneWidget);
  });

  testWidgets('gli agenti sono quelli collegati, e portano ai loro lavori', (
    tester,
  ) async {
    final container = await pumpHome(
      tester,
      transport: FixtureChannel(_hub().transport),
    );
    final names = container
        .read(totumProvider)
        .sessions
        .map((s) => s.sessionName)
        .toSet();
    expect(names.length, greaterThan(3));
    await tester.tap(find.bySemanticsLabel('Impostazioni'));
    await settle(tester);
    expect(
      find.byWidgetPredicate(
        (w) =>
            w.key is ValueKey<String> &&
            (w.key! as ValueKey<String>).value.startsWith('settings.agent.'),
      ),
      findsNWidgets(4),
      reason: 'tre, e «Tutti»',
    );
    await _tapIn(tester, 'settings.agent.all');
    final last = names.last;
    await tester.enterText(find.byKey(const Key('pick.find')), last);
    await settle(tester);
    await tester.tap(find.byKey(Key('pick.$last')));
    await settle(tester);
    // La sua pagina: come si riconosce, e la strada per i suoi lavori.
    final works = find.byKey(const Key('look.works'));
    await tester.ensureVisible(works);
    await settle(tester);
    await tester.tap(works);
    await settle(tester);
    expect(find.byType(SettingsPage), findsNothing);
    expect(container.read(totumProvider).filter.agents, <String>{last});
  });

  testWidgets('la lingua della dettatura si sceglie fra quelle del telefono', (
    tester,
  ) async {
    final container = await pumpHome(
      tester,
      transport: FixtureChannel(_hub().transport),
      overrides: <Override>[
        dictationEngineProvider.overrideWithValue(
          FakeDictationEngine(
            availability: const DictationAvailability(
              available: true,
              supportedLocales: <String>['it-IT', 'nl-NL'],
              localeNames: <String, String>{'nl-NL': 'Nederlands'},
            ),
          ),
        ),
      ],
    );
    await tester.tap(find.bySemanticsLabel('Impostazioni'));
    await settle(tester);
    expect(inSettings('Come l\'app'), findsOneWidget);
    await _tapIn(tester, 'settings.dictation');
    expect(find.byKey(const Key('pick.it-IT')), findsOneWidget);
    await tester.tap(find.byKey(const Key('pick.nl-NL')));
    await settle(tester);
    expect(container.read(appSettingsProvider).dictationLanguage, 'nl-NL');
    expect(inSettings('Nederlands'), findsOneWidget);
    await _tapIn(tester, 'settings.dictation');
    await tester.tap(find.byKey(const Key('pick.app')));
    await settle(tester);
    expect(container.read(appSettingsProvider).dictationLanguage, isNull);
  });

  testWidgets('senza il riconoscimento vocale lo dice', (tester) async {
    await pumpHome(
      tester,
      transport: FixtureChannel(_hub().transport),
      overrides: <Override>[
        dictationEngineProvider.overrideWithValue(
          FakeDictationEngine(
            availability: const DictationAvailability.unavailable(
              DictationUnavailableReason.speechServiceMissing,
            ),
          ),
        ),
      ],
    );
    await tester.tap(find.bySemanticsLabel('Impostazioni'));
    await settle(tester);
    await _tapIn(tester, 'settings.dictation');
    expect(find.byKey(const Key('settings.dictation.problem')), findsOneWidget);
  });

  testWidgets('«Dimentica questo computer» chiede conferma, e solo allora rimuove l\'associazione',
      (tester) async {
    final channel = BoundLikeChannel(FixtureChannel(_hub().transport));
    final records = _ForgettingRecords(channel)..values.addAll(pairedRecords().values);
    final container = await pumpHome(
      tester,
      transport: channel,
      overrides: <Override>[
        channelRepositoryProvider.overrideWithValue(
          DeviceIdentityRepository(records: records),
        ),
      ],
    );
    expect(container.read(totumProvider).sessions, isNotEmpty);
    final keyBefore = _phoneKey(records);
    await tester.tap(find.bySemanticsLabel('Impostazioni'));
    await settle(tester);

    // La conferma è esplicita: «Annulla» non tocca nulla.
    await tester.ensureVisible(find.byKey(const Key('settings.forget')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('settings.forget')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Rimuovere l\'associazione precedente?'), findsNothing);
    expect(find.text('Dimenticare questo computer?'), findsOneWidget);
    // Il foglio dice che le chiavi cambiano e come togliere il telefono dal
    // computer: da lì, perché il contratto non ha una revoca dal telefono.
    expect(
      find.textContaining('Il telefono smette di ricevere le sessioni di Mac di casa'),
      findsOneWidget,
    );
    expect(
      find.textContaining('Per toglierlo anche dal computer, revoca il telefono in Totum → Connessioni.'),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('confirm.cancel')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(records.deletes, 0);
    expect(_phoneKey(records), keyBefore);
    expect(find.byType(SettingsPage), findsOneWidget);

    // La conferma rimuove l'associazione, svuota l'elenco e richiude il foglio.
    await tester.ensureVisible(find.byKey(const Key('settings.forget')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('settings.forget')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byKey(const Key('confirm.accept')));
    await settle(tester);

    // Due cancellazioni (i computer, l'identità) e una scrittura (l'identità
    // nuova): la custodia contiene soltanto i record nuovi.
    expect(records.deletes, 2);
    expect(records.values.containsKey(DeviceIdentityRepository.hubsRecordKey), isFalse);
    expect(records.values.keys, <String>[
      DeviceIdentityRepository.deviceRecordKey,
    ]);
    // L'identità del telefono c'è ancora, ma con una chiave nuova.
    expect(_phoneKey(records), isNot(keyBefore));
    final state = container.read(totumProvider);
    expect(state.sessions, isEmpty);
    expect(state.sheet, isNull);
    expect(channel.bound, isFalse);
    // La custodia non ha più un computer, e nemmeno il binding ne trova uno.
    expect(await container.read(custodyProvider.future), isA<CustodyEmpty>());
    expect(await container.read(hubBindingProvider.future), isNull);
    await closeHome(tester, container);
  });

  testWidgets('senza computer associato le impostazioni offrono solo di associarne uno',
      (tester) async {
    await pumpHome(
      tester,
      overrides: <Override>[
        channelRepositoryProvider.overrideWithValue(
          DeviceIdentityRepository(records: FakeSecureRecords()),
        ),
      ],
    );
    expect(find.byType(OnboardingView), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Impostazioni'));
    await settle(tester);
    expect(find.byType(SettingsPage), findsOneWidget);
    final inSettings = find.descendant(
      of: find.byType(SettingsPage),
      matching: find.text('Associa un computer'),
    );
    expect(find.text('Nessun computer associato'), findsOneWidget);
    expect(inSettings, findsOneWidget);
    expect(tester.widget<PageKey>(
      find.ancestor(of: inSettings, matching: find.byType(PageKey)).first,
    ).accent, isTrue);
    expect(find.text('Dimentica questo computer'), findsNothing);
    expect(find.byKey(const Key('settings.agents')), findsNothing);
    expect(find.text('Tema'), findsOneWidget);
    expect(find.textContaining(appVersion), findsOneWidget);
  });
}
