// «Fuori casa» nelle impostazioni (AD-106): dice da dove passa, si prova, si
// spegne, e dice perché non va.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/identity/hub_record.dart';
import 'package:totum_flutter/l10n/generated/app_localizations_it.dart';
import 'package:totum_flutter/logic/connection_status.dart';
import 'package:totum_flutter/protocol/protocol_models.dart' show AwayPlace;
import 'package:totum_flutter/state/app_settings.dart';
import 'package:totum_flutter/state/away.dart';
import 'package:totum_flutter/state/channel_binding.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/storage/app_settings_store.dart';
import 'package:totum_flutter/theme/totum_theme.dart';
import 'package:totum_flutter/transport/away_road.dart';
import 'package:totum_flutter/widgets/settings_page.dart';
import 'package:totum_flutter/widgets/stable_tap.dart' show tapSettle;

import 'state/support/scripted_channel.dart';
import 'support/fake_away.dart';
import 'support/fake_secure_records.dart';
import 'support/language_harness.dart';

final AwayPlace _place = AwayPlace(
  computer: 'c0' * 32,
  bridge: 'https://ponte.example',
  permit: 'ab' * 72,
);

HubRecord _record(AwayPlace? away) => HubRecord(
  hubPublicKey: '02${'11' * 32}',
  certificateSha256: 'a' * 64,
  name: 'Mac di casa',
  addresses: const <String>['192.168.50.18:7777'],
  away: away,
  controllerId: '00112233445566778899aabbccddeeff',
  pairingId: 'ffeeddccbbaa99887766554433221100',
  pairedAtMs: 1790000000000,
);

void main() {
  final it = AppLocalizationsIt();
  late AwayRoad road;
  late Completer<AwayTrial> trial;
  late int tries;
  late ScriptedChannel channel;

  Future<ProviderContainer> open(
    WidgetTester tester, {
    AwayPlace? away,
    bool native = true,
  }) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    road = AwayRoad(
      native: native ? QuietAwayNative() : null,
      keys: FakeSecureRecords(),
      folder: () async => '/nessuna',
    );
    trial = Completer<AwayTrial>();
    tries = 0;
    channel = ScriptedChannel();
    final container = ProviderContainer(
      overrides: [
        totumTransportProvider.overrideWithValue(channel),
        awayRoadProvider.overrideWithValue(road),
        awayTrialProvider.overrideWithValue(() {
          tries++;
          return trial.future;
        }),
        appSettingsStoreProvider.overrideWithValue(
          AppSettingsStore(records: FakeSecureRecords()),
        ),
        custodyProvider.overrideWith(
          (ref) async => CustodyPaired(hub: _record(away), channelReady: true),
        ),
        silenceLimitProvider.overrideWithValue(null),
        grantsProbeIntervalProvider.overrideWithValue(null),
        ...italianLanguage(),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('it'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: ThemeData(
            extensions: const <ThemeExtension<dynamic>>[TotumColors.dark],
          ),
          home: Scaffold(body: SettingsPage(onClose: () {})),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));
    return container;
  }

  Future<void> finish(WidgetTester tester, ProviderContainer container) async {
    await tester.pumpWidget(const SizedBox());
    container.dispose();
    channel.drop();
    await tester.pump(const Duration(seconds: 20));
  }

  testWidgets('dice da dove passa, si prova con un tasto e si spegne', (
    tester,
  ) async {
    final container = await open(tester, away: _place);
    bool on() => container.read(appSettingsProvider).away;
    expect(on(), isTrue, reason: 'la scelta è sul computer');
    expect(find.text(it.awayDetail('ponte.example')), findsOneWidget);

    await tester.pump(tapSettle);
    await tester.tap(find.byKey(const Key('settings.away.try')));
    await tester.pump();
    expect(tries, 1);
    expect(find.text(it.awayTesting), findsOneWidget);
    trial.complete(const AwayWorks(Duration(milliseconds: 6200)));
    await tester.pump();
    await tester.pump();
    expect(find.text(it.awayTestWorks(7)), findsOneWidget);

    trial = Completer<AwayTrial>()
      ..complete(const AwayFails(AwayState.unreachable));
    await tester.pump(tapSettle);
    await tester.tap(find.byKey(const Key('settings.away.try')));
    await tester.pump();
    await tester.pump();
    expect(find.text(it.awayUnreachableDetail), findsOneWidget);

    // Spegnerlo non chiede nulla.
    await tester.tap(find.byKey(const Key('settings.away.on')));
    await tester.pumpAndSettle();
    expect(on(), isFalse);
    expect(find.byKey(const Key('settings.away.try')), findsNothing);
    await finish(tester, container);
  });

  testWidgets('se sul computer è spento lo dice, e dove manca non c\'è', (
    tester,
  ) async {
    var container = await open(tester);
    expect(find.text(it.awayNeedsComputer), findsOneWidget);
    expect(find.byKey(const Key('settings.away.on')), findsNothing);
    await finish(tester, container);
    container = await open(tester, away: _place, native: false);
    expect(find.text(it.awayTitle), findsNothing);
    await finish(tester, container);
  });

  test('l\'intestazione dice da dove passa e perché non va', () {
    ConnectionPresentation at(ConnectionLifecycleState state, AwayState away) =>
        describeConnection(
          it,
          state: state,
          hubMissing: false,
          identityLost: false,
          hasSessions: false,
          hubName: 'Mac di casa',
          away: away,
        );
    const live = ConnectionLifecycleState.streaming;
    const again = ConnectionLifecycleState.reconnecting;
    expect(at(live, AwayState.off).label, it.connectionLive);
    expect(at(live, AwayState.connected).label, it.connectionLiveAway);
    expect(
      at(ConnectionLifecycleState.connecting, AwayState.trying).label,
      it.connectionSearchingAway,
    );
    expect(at(again, AwayState.unreachable).detail, it.awayUnreachableDetail);
    expect(at(again, AwayState.refused).detail, it.awayRefusedDetail);
    expect(at(again, AwayState.missing).detail, it.awayMissingDetail);
    expect(at(again, AwayState.off).detail, it.unreachableDetail);
  });
}
