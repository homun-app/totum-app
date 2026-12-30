// Il telefono sa quando il computer sta per dormire, e poi perché non risponde
// (AD-132).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:totum_flutter/l10n/generated/app_localizations_it.dart';
import 'package:totum_flutter/logic/connection_status.dart';
import 'package:totum_flutter/logic/later.dart' show reminderClock;
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/transport/away_road.dart' show AwayState;

import 'support/home_harness.dart';
import 'support/scene.dart';

HubRestMessage _rest(HubRest rest) => HubRestMessage(
      envelope: sceneEnvelope(ProtocolMessageType.hubRest),
      rest: rest,
    );

void main() {
  // Le ore si scrivono anche se questa prova gira da sola.
  setUpAll(() => initializeDateFormatting('it'));

  test('l\'avviso si legge com\'è, e uno sconosciuto è rifiutato', () {
    for (final rest in HubRest.values) {
      final json = _rest(rest).toJson();
      expect(json['rest'], rest.name);
      final read = decodeProtocolDocument(json) as SupportedProtocolDocument;
      expect(read.message, _rest(rest));
    }
    expect(
      () => decodeProtocolDocument(<String, Object?>{
        ..._rest(HubRest.awake).toJson(),
        'rest': 'boh',
      }),
      throwsA(isA<ProtocolDecodeException>()),
    );
  });

  testWidgets('la home lo dice mentre il computer è ancora collegato', (
    tester,
  ) async {
    final scene = await Scene.open(tester);
    Future<void> hear(HubRest rest) async {
      scene.hub.transport.emitProtocolMessage(_rest(rest));
      await settle(tester);
    }

    TotumState now() => scene.container.read(totumProvider);
    final notice = find.byKey(const Key('rest.notice'));
    await hear(HubRest.awake);
    expect(notice, findsNothing);
    await hear(HubRest.lowBattery);
    expect(notice, findsOneWidget);
    expect(find.textContaining('poca batteria'), findsOneWidget);
    await hear(HubRest.sleeping);
    expect(find.textContaining('è andato in stop alle'), findsOneWidget);
    final since = now().asleepSinceMs;
    expect(since, isNotNull);
    // Ridirlo non sposta l'ora.
    await hear(HubRest.sleeping);
    expect(now().asleepSinceMs, since);
    await hear(HubRest.awake);
    expect(notice, findsNothing);
    expect(now().asleepSinceMs, isNull);
    await scene.close();
  });

  test('chi non risponde perché dorme non fa cercare la rete', () {
    final l10n = AppLocalizationsIt();
    final at = DateTime(2026, 12, 27, 14, 5).millisecondsSinceEpoch;
    for (final away in <AwayState>[AwayState.off, AwayState.missing]) {
      final shown = describeConnection(
        l10n,
        state: ConnectionLifecycleState.reconnecting,
        hubMissing: false,
        identityLost: false,
        hasSessions: true,
        hubName: 'Mac di casa',
        vpnKnown: true,
        away: away,
        asleepSinceMs: at,
      );
      expect(
        shown.title,
        'Mac di casa è andato in stop alle ${reminderClock(l10n, at)}',
      );
      expect(shown.detail, contains('non si può svegliare'));
      expect(shown.turnOnVpn, isFalse);
      expect(shown.away, isFalse);
      expect(shown.retrying, isTrue);
    }
  });
}
