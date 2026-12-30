import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:totum_flutter/models/models.dart';
import 'package:totum_flutter/notifications/notification_center.dart';
import 'package:totum_flutter/notifications/notification_controller.dart';
import 'package:totum_flutter/state/app_settings.dart';
import 'package:totum_flutter/state/channel_binding.dart';
import 'package:totum_flutter/storage/device_identity_repository.dart';
import 'package:totum_flutter/transport/scenario_hub.dart';
import 'package:totum_flutter/widgets/settings_notifications.dart';

import 'support/fake_notification_center.dart';
import 'support/fixture_channel.dart';
import 'support/home_harness.dart';

const _platform = Key('settings.notifications.platform');
const _enable = Key('settings.notifications.enable');
const _openSettings = Key('settings.notifications.settings');
const _status = Key('settings.notifications.status');

Finder _toggle(NoticeKind kind) => find.byKey(Key('settings.notice.${kind.name}'));

const _iosLine =
    'Su iPhone l\'avviso arriva soltanto se l\'app è ancora attiva in '
    'background: dopo un po\' iOS la sospende e da lì Totum non può più '
    'avvisare, finché non la riapri.';

/// Apre le impostazioni con il telefono finto e porta la sezione in vista.
Future<(ProviderContainer, FakeNotificationCenter)> _settings(
  WidgetTester tester, {
  FakeNotificationCenter? phone,
  bool paired = true,
  MobileMode mode = MobileMode.full,
  double textScale = 1,
}) async {
  final hub = ScenarioHub();
  addTearDown(hub.transport.close);
  final fake = phone ?? FakeNotificationCenter();
  final container = await pumpHome(
    tester,
    size: modeWindows[mode]!,
    features: modeFeatures(mode),
    textScale: textScale,
    transport: FixtureChannel(hub.transport),
    overrides: <Override>[
      notificationCenterProvider.overrideWithValue(fake),
      if (paired)
        channelRepositoryProvider.overrideWithValue(
          DeviceIdentityRepository(records: pairedRecords()),
        ),
    ],
  );
  // In Full è il tasto dispositivi del dock; sulla Cover l'intestazione.
  await tester.tap(find.bySemanticsLabel(RegExp('[Ii]mpostazioni')).first);
  await settle(tester);
  await tester.ensureVisible(find.byKey(const Key('settings.notifications')));
  await settle(tester);
  return (container, fake);
}

Finder _text(String text) => find.textContaining(text);

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('le parole della sezione', () {
    test('con il permesso non c\'è nulla da offrire', () {
      final text = notificationSettingsText(itL10n, 
        authorization: NotificationAuthorization.granted,
        runtime: NotificationRuntime.android,
        hasComputer: true,
      );
      expect(text.status, isNull);
      expect(text.enable, isFalse);
      expect(text.openSettings, isFalse);
    });

    test('su iPhone dice come arriva l\'avviso con l\'app chiusa', () {
      String? note({required bool computerRings}) => notificationSettingsText(
            itL10n,
            authorization: NotificationAuthorization.granted,
            runtime: NotificationRuntime.ios,
            hasComputer: true,
            computerRings: computerRings,
          ).platform;
      expect(note(computerRings: true), itL10n.notificationIosClosedNote);
      expect(note(computerRings: false), itL10n.notificationIosNote);
    });

    test('su Android, notifiche spente con un computer: entrambi i tasti', () {
      final text = notificationSettingsText(itL10n, 
        authorization: NotificationAuthorization.denied,
        runtime: NotificationRuntime.android,
        hasComputer: true,
      );
      expect(text.enable, isTrue);
      expect(text.openSettings, isTrue);
      expect(
        text.status,
        'Notifiche spente per Totum nelle impostazioni del telefono.',
      );
    });

    test('su iOS il permesso mai chiesto si chiede, quello negato si va a riavere', () {
      final notAsked = notificationSettingsText(itL10n, 
        authorization: NotificationAuthorization.notDetermined,
        runtime: NotificationRuntime.ios,
        hasComputer: true,
      );
      expect(notAsked.enable, isTrue);
      expect(notAsked.openSettings, isFalse);
      expect(notAsked.status, 'Il permesso non è stato ancora chiesto.');

      final denied = notificationSettingsText(itL10n, 
        authorization: NotificationAuthorization.denied,
        runtime: NotificationRuntime.ios,
        hasComputer: true,
      );
      expect(denied.enable, isFalse, reason: 'una volta negato il sistema non chiede più');
      expect(denied.openSettings, isTrue);
    });

    test('senza computer il permesso si chiede al primo pairing, non da qui', () {
      for (final runtime in NotificationRuntime.values) {
        for (final authorization in <NotificationAuthorization>[
          NotificationAuthorization.denied,
          NotificationAuthorization.notDetermined,
        ]) {
          final text = notificationSettingsText(itL10n, 
            authorization: authorization,
            runtime: runtime,
            hasComputer: false,
          );
          expect(text.enable, isFalse, reason: '${runtime.name} ${authorization.name}');
          expect(text.openSettings, isFalse);
          expect(text.status, contains('si chiede quando associ'));
        }
      }
    });

    test('finché il telefono non ha risposto non si offre nulla', () {
      for (final authorization in <NotificationAuthorization>[
        NotificationAuthorization.unknown,
        NotificationAuthorization.unsupported,
      ]) {
        final text = notificationSettingsText(itL10n, 
          authorization: authorization,
          runtime: NotificationRuntime.android,
          hasComputer: true,
        );
        expect(text.enable, isFalse);
        expect(text.openSettings, isFalse);
      }
    });

    test('ogni telefono dice il proprio limite, gli altri nulla', () {
      expect(
        notificationSettingsText(itL10n, 
          authorization: NotificationAuthorization.granted,
          runtime: NotificationRuntime.android,
          hasComputer: true,
        ).platform,
        contains('notifica fissa'),
      );
      expect(
        notificationSettingsText(itL10n, 
          authorization: NotificationAuthorization.granted,
          runtime: NotificationRuntime.ios,
          hasComputer: true,
        ).platform,
        _iosLine,
      );
      expect(
        notificationSettingsText(itL10n, 
          authorization: NotificationAuthorization.granted,
          runtime: NotificationRuntime.other,
          hasComputer: true,
        ).platform,
        isNull,
      );
    });
  });

  group('la sezione «Notifiche»', () {
    testWidgets('con il permesso concesso dice lo stato e il limite di Android', (
      tester,
    ) async {
      final (container, phone) = await _settings(tester);

      expect(find.text('Notifiche'), findsOneWidget);
      expect(find.byKey(const Key('settings.notifications')), findsOneWidget);
      expect(find.byKey(_status), findsNothing);
      expect(_text('«Totum è collegato al computer»'), findsOneWidget);
      expect(_text('Le notifiche dicono solo quale agente'), findsOneWidget);
      expect(find.byKey(_enable), findsNothing);
      expect(find.byKey(_openSettings), findsNothing);
      // Ogni tipo è acceso, e per il lettore di schermo lo dice.
      for (final kind in NoticeKind.values) {
        expect(
          tester.getSemantics(_toggle(kind)).flagsCollection.isToggled,
          Tristate.isTrue,
        );
      }
      expect(container.read(notificationsProvider).enabled, isTrue);
      expect(phone.permissionRequests, 0, reason: 'aprire le impostazioni non chiede nulla');
    });

    testWidgets('con il permesso negato offre di riaverlo dalle impostazioni del telefono', (
      tester,
    ) async {
      final phone = FakeNotificationCenter(
        permission: NotificationAuthorization.denied,
      );
      await _settings(tester, phone: phone);

      // La home, sotto, dice la stessa cosa.
      Finder here(String text) => find.descendant(
        of: find.byKey(const Key('settings.notifications')),
        matching: find.text(text),
      );
      expect(
        here('Notifiche spente per Totum nelle impostazioni del telefono.'),
        findsOneWidget,
      );
      expect(here('Attiva le notifiche'), findsOneWidget);
      expect(find.text('Apri impostazioni di sistema'), findsOneWidget);

      await tester.ensureVisible(find.byKey(_openSettings));
      await settle(tester);
      await press(tester, find.byKey(_openSettings));
      expect(phone.settingsRequests, 1);
      expect(find.byKey(const Key('settings.notifications.settings.failed')), findsNothing);

      // «Attiva le notifiche» chiede il permesso al telefono, e la sezione
      // cambia insieme alla risposta.
      await tester.ensureVisible(find.byKey(_enable));
      await settle(tester);
      await press(tester, find.byKey(_enable));
      expect(phone.permissionRequests, 1);
      expect(find.byKey(_status), findsNothing);
      expect(find.byKey(_enable), findsNothing);
      expect(find.byKey(_openSettings), findsNothing);
    });

    testWidgets('se le impostazioni non si aprono, lo dice', (tester) async {
      await _settings(
        tester,
        phone: FakeNotificationCenter(
          permission: NotificationAuthorization.denied,
          opensSettings: false,
        ),
      );
      await tester.ensureVisible(find.byKey(_openSettings));
      await settle(tester);
      await press(tester, find.byKey(_openSettings));
      expect(
        find.text('Le impostazioni del telefono non si aprono.'),
        findsOneWidget,
      );
    });

    testWidgets('su iPhone dice il limite onesto e offre solo ciò che il sistema può ancora fare', (
      tester,
    ) async {
      // Permesso negato: il sistema non chiede più, si va nelle impostazioni.
      final (first, _) = await _settings(
        tester,
        phone: FakeNotificationCenter(
          runtime: NotificationRuntime.ios,
          permission: NotificationAuthorization.denied,
        ),
      );
      expect(find.text(_iosLine), findsOneWidget);
      expect(_text('notifica fissa'), findsNothing);
      expect(find.byKey(_openSettings), findsOneWidget);
      expect(find.byKey(_enable), findsNothing);

      await closeHome(tester, first);

      // Permesso mai chiesto, con un computer: lo si chiede da qui.
      await _settings(
        tester,
        phone: FakeNotificationCenter(
          runtime: NotificationRuntime.ios,
          permission: NotificationAuthorization.notDetermined,
        ),
      );
      expect(find.text(_iosLine), findsOneWidget);
      expect(find.text('Il permesso non è stato ancora chiesto.'), findsOneWidget);
      expect(find.byKey(_enable), findsOneWidget);
      expect(find.byKey(_openSettings), findsNothing);
    });

    testWidgets('senza computer il permesso si chiede al primo pairing', (tester) async {
      await _settings(
        tester,
        paired: false,
        phone: FakeNotificationCenter(
          permission: NotificationAuthorization.notDetermined,
        ),
      );
      expect(
        find.text('Il permesso si chiede quando associ il primo computer.'),
        findsOneWidget,
      );
      expect(find.byKey(_enable), findsNothing);
      expect(find.byKey(_openSettings), findsNothing);
    });

    testWidgets('ogni tipo si spegne da sé; spenti tutti, il collegamento si ferma', (
      tester,
    ) async {
      final (container, phone) = await _settings(tester);
      expect(phone.keepAlive, <bool>[true]);
      Future<void> tap(NoticeKind kind) async {
        await tester.ensureVisible(_toggle(kind));
        await settle(tester);
        await tester.tap(_toggle(kind));
        await settle(tester);
      }

      await tap(NoticeKind.finished);
      expect(
        container.read(appSettingsProvider).notices,
        NoticeKind.values.toSet()..remove(NoticeKind.finished),
      );
      expect(phone.keepAlive.last, isTrue);
      for (final kind in NoticeKind.values) {
        if (kind != NoticeKind.finished) await tap(kind);
      }
      expect(container.read(notificationsProvider).enabled, isFalse);
      expect(phone.keepAlive.last, isFalse, reason: 'il collegamento si ferma');

      await tap(NoticeKind.authorization);
      expect(container.read(notificationsProvider).enabled, isTrue);
      expect(phone.keepAlive.last, isTrue, reason: 'il collegamento riparte');
    });

    testWidgets('sulla Cover e a 1,3× niente va in overflow', (tester) async {
      await _settings(
        tester,
        mode: MobileMode.cover,
        textScale: 1.3,
        phone: FakeNotificationCenter(
          runtime: NotificationRuntime.ios,
          permission: NotificationAuthorization.notDetermined,
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.byKey(_platform), findsOneWidget);
      expect(find.byKey(_enable), findsOneWidget);
    });
  });
}
