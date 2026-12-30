// Dal benvenuto alla lista delle sessioni: «Associa un computer» apre la
// schermata di pairing, e appena il computer accetta il canale (il primo
// contatto) la schermata si chiude da sola e la home è già collegata. Poi,
// e solo allora, si chiede il permesso delle notifiche.

import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:totum_flutter/main.dart';
import 'package:totum_flutter/notifications/notification_center.dart';
import 'package:totum_flutter/state/channel_binding.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/storage/device_identity_repository.dart';
import 'package:totum_flutter/theme/totum_theme.dart';
import 'package:totum_flutter/views/pairing/pairing_screen.dart';
import 'package:totum_flutter/views/pairing_navigation.dart';
import 'package:totum_flutter/widgets/ui.dart';

import '../support/custody_channel.dart';
import '../support/fake_notification_center.dart';
import '../support/fake_secure_records.dart';
import '../support/language_harness.dart';
import 'support/simulated_hub.dart';

const int _now = 1790000000000;
const String _pairingId = '00112233445566778899aabbccddeeff';
const String _longCode = '0123456789abcdef0123456789abcdef'
    '0123456789abcdef0123456789abcdef';
const String _salt = 'f0e1d2c3b4a5968778695a4b3c2d1e0f';
const int _expiresAt = _now + 60000;
const String _address = '192.168.1.10:7777';

/// La home della prova: dice lo stato del collegamento, quante sessioni
/// vede e quante volte il computer ha accettato il canale, e ha il tasto
/// per associare un computer.
class _Home extends ConsumerWidget {
  const _Home();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(totumProvider);
    return Scaffold(
      body: Column(
        children: <Widget>[
          Text(
            'HOME ${state.connectionState.name} ${state.sessions.length} '
            '${state.channelContacts}',
            key: const Key('home.status'),
          ),
          for (final session in state.sessions)
            Text('SESSIONE ${session.id}', key: Key('home.session.${session.id}')),
          TotumKey(
            key: const Key('home.pair'),
            onPressed: () => unawaited(pairComputer(context, ref)),
            child: const Text('APRI ASSOCIAZIONE'),
          ),
        ],
      ),
    );
  }
}

Widget _app({
  required DeviceIdentityRepository repository,
  required CustodyChannel channel,
  required FakeNotificationCenter notifications,
  required SimulatedPairingHub hub,
}) {
  return ProviderScope(
    overrides: <Override>[
      appThemeProvider.overrideWithBuild((ref, _) => AppTheme.dark),
      channelRepositoryProvider.overrideWithValue(repository),
      totumTransportProvider.overrideWithValue(channel),
      notificationCenterProvider.overrideWithValue(notifications),
      pairingClockProvider.overrideWithValue(() => _now),
      pairingLinkFactoryProvider.overrideWithValue((_) => hub),
      pairingScannerBuilderProvider.overrideWithValue(
        (context, onDetect) => TotumKey(
          key: const Key('camera.stand-in'),
          onPressed: () => onDetect(hub.qrText),
          child: const Text('EMETTI QR'),
        ),
      ),
      ...italianLanguage(),
    ],
    child: const TotumApp(home: _Home()),
  );
}

Future<void> _pumpUntil(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 600; i++) {
    if (finder.evaluate().isNotEmpty) return;
    await tester.pump(const Duration(milliseconds: 10));
  }
  final texts = find
      .byType(Text)
      .evaluate()
      .map((element) => (element.widget as Text).data)
      .toList();
  fail('elemento non comparso: $finder; testi presenti: $texts');
}

Future<void> _pumpUntilGone(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 600; i++) {
    if (finder.evaluate().isEmpty) return;
    await tester.pump(const Duration(milliseconds: 10));
  }
  fail('elemento ancora a schermo: $finder');
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('dal benvenuto alla lista: pairing, primo contatto, home già collegata',
      (tester) async {
    final repository = DeviceIdentityRepository(
      records: FakeSecureRecords(),
      clock: () => DateTime.fromMillisecondsSinceEpoch(_now),
      random: Random(2),
    );
    final hub = SimulatedPairingHub.qr(
      pairingId: _pairingId,
      longCode: _longCode,
      salt: _salt,
      expiresAtMs: _expiresAt,
      hubName: 'Mac di casa',
      addresses: const <String>[_address],
      autoConfirm: false,
    );
    final notifications = FakeNotificationCenter();
    // Il canale dietro la custodia: l'elenco è quello dell'hub sintetico.
    final channel = CustodyChannel(repository);
    await tester.pumpWidget(_app(
      repository: repository,
      channel: channel,
      notifications: notifications,
      hub: hub,
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));
    String status() =>
        (tester.widget<Text>(find.byKey(const Key('home.status'))).data!);
    expect(status(), startsWith('HOME disconnected 0 0'));
    expect(notifications.permissionRequests, 0);

    // «Associa un computer» apre la schermata.
    await tester.tap(find.byKey(const Key('home.pair')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(PairingScreen), findsOneWidget);
    expect(find.text('Associa un computer'), findsOneWidget);

    // Il QR del lettore finto, poi il codice di verifica.
    await tester.tap(find.text('Scansiona il codice QR'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('camera.stand-in')));
    await _pumpUntil(tester, find.byKey(const Key('pairing-code')));

    hub.confirm();
    // Il computer accetta il canale: la schermata lo dice, si chiude da
    // sola, e la home sotto è già collegata, con le sue sessioni.
    await _pumpUntil(tester, find.text('Collegato a Mac di casa.'));
    // Dopo un attimo la schermata si chiude da sola.
    await _pumpUntilGone(tester, find.byType(PairingScreen));
    await _pumpUntil(tester, find.textContaining('SESSIONE totum.session.'));
    // La home è già collegata, con le sue sessioni, e il canale è stato
    // accettato una volta sola.
    expect(status(), matches(RegExp(r'^HOME streaming [1-9]\d* 1$')));

    // Una sola apertura del canale: nessuna riapertura al ritorno.
    expect(channel.connects, 1);
    // Il permesso delle notifiche si chiede ora, col computer associato.
    expect(notifications.permissionRequests, 1);

    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });
}
