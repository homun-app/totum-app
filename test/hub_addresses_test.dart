// Dove si trova il computer (AD-101): il telefono lo impara dal canale già
// aperto, lo ricorda e riprova appena la sua rete cambia.

import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/identity/hub_record.dart';
import 'package:totum_flutter/l10n/generated/app_localizations_it.dart';
import 'package:totum_flutter/logic/connection_status.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/state/away.dart';
import 'package:totum_flutter/state/channel_binding.dart';
import 'package:totum_flutter/state/network_changes.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/storage/device_identity_repository.dart';

import 'package:totum_flutter/transport/away_road.dart';

import 'state/support/scripted_channel.dart';
import 'support/fake_away.dart';
import 'support/fake_secure_records.dart';
import 'support/language_harness.dart';

HubRecord _record(List<String> addresses, {List<String> vpn = const []}) =>
    HubRecord(
      hubPublicKey: '02${'11' * 32}',
      certificateSha256: 'a' * 64,
      name: 'Mac di casa',
      addresses: addresses,
      vpnAddresses: vpn,
      controllerId: '00112233445566778899aabbccddeeff',
      pairingId: 'ffeeddccbbaa99887766554433221100',
      pairedAtMs: 1790000000000,
    );

HubAddressesMessage _list(List<HubAddress> addresses) => HubAddressesMessage(
      envelope: hubEnvelope('hubAddresses'),
      addresses: addresses,
    );

const HubAddress _home = HubAddress(address: '192.168.50.18:7777');
const HubAddress _vpn = HubAddress(address: '100.64.0.194:7777', vpn: true);

void main() {
  test('l\'elenco si legge com\'è, e soltanto con indirizzi di un computer', () {
    final message = _list(const <HubAddress>[_home, _vpn]);
    final json = message.toJson();
    final read = decodeProtocolDocument(json) as SupportedProtocolDocument;
    expect(read.message, message);
    for (final address in <String>[
      'casa.example:7777',
      '192.168.50.18',
      '192.168.50.18:80',
      '127.0.0.1:7777',
      '[::1]:7777',
      '0.0.0.0:7777',
      '224.0.0.1:7777',
    ]) {
      expect(
        () => decodeProtocolDocument(<String, Object?>{
          ...json,
          'addresses': <Object?>[
            <String, Object?>{'address': address},
          ],
        }),
        throwsA(isA<ProtocolDecodeException>()),
        reason: address,
      );
    }
  });

  test('la strada fuori casa si legge, si ricorda e si toglie (AD-106)', () {
    final place = AwayPlace(
      computer: 'c0' * 32,
      bridge: 'https://ponte.example/',
      print: 'd1' * 32,
      permit: 'ab' * 72,
    );
    final message = HubAddressesMessage(
      envelope: hubEnvelope('hubAddresses'),
      addresses: const <HubAddress>[_home],
      away: place,
    );
    final json = message.toJson();
    final read = decodeProtocolDocument(json) as SupportedProtocolDocument;
    expect(read.message, message);
    for (final (field, wrong) in <(String, Object?)>[
      ('computer', 'c0'),
      ('bridge', 'http://ponte.example/'),
      ('bridge', 'https://nome@ponte.example/'),
      ('print', 'zz' * 32),
      ('permit', null),
    ]) {
      expect(
        () => decodeProtocolDocument(<String, Object?>{
          ...json,
          'away': <String, Object?>{...place.toJson(), field: wrong},
        }),
        throwsA(isA<ProtocolDecodeException>()),
        reason: '$field: $wrong',
      );
    }

    final now = _record(<String>['10.0.0.2:7777'])
        .foundAt(const <HubAddress>[_home], away: place);
    expect(HubRecord.fromJson(now.toJson()).away, place);
    expect(now.foundAt(const <HubAddress>[_home]).away, isNull);
  });

  test('gli indirizzi nuovi vanno davanti, quelli di casa di prima restano', () {
    final paired = _record(<String>['10.0.0.2:7777']);
    final now = paired.foundAt(const <HubAddress>[_home, _vpn]);
    expect(now.addresses, <String>[
      '192.168.50.18:7777',
      '100.64.0.194:7777',
      '10.0.0.2:7777',
    ]);
    expect(now.vpnAddresses, <String>['100.64.0.194:7777']);
    expect(HubRecord.fromJson(now.toJson()).toJson(), now.toJson());

    // Tolta la VPN dal Mac, il telefono la dimentica.
    final without = now.foundAt(const <HubAddress>[_home]);
    expect(without.addresses, <String>['192.168.50.18:7777', '10.0.0.2:7777']);
    expect(without.toJson().containsKey('vpnAddresses'), isFalse);

    var many = paired;
    for (var last = 1; last < 30; last++) {
      many = many.foundAt(<HubAddress>[
        HubAddress(address: '192.168.50.$last:7777'),
      ]);
    }
    expect(many.addresses.length, HubRecord.maxAddresses);
    expect(many.addresses.first, '192.168.50.29:7777');
  });

  group('sul canale', () {
    late ScriptedChannel channel;
    late FakeSecureRecords records;
    late DeviceIdentityRepository repository;
    late ProviderContainer container;
    late StreamController<String> network;
    late AwayRoad road;
    var home = false;
    var looks = 0;

    Future<void> open(WidgetTester tester, {Duration? silence}) async {
      channel = ScriptedChannel(
        snapshotEvents: <ProtocolMessage>[bornSession('sess.1')],
      );
      records = FakeSecureRecords();
      repository = DeviceIdentityRepository(records: records);
      await repository.writeHubs(
        HubsRegistry(<HubRecord>[_record(<String>['10.0.0.2:7777'])]),
      );
      network = StreamController<String>.broadcast();
      home = false;
      looks = 0;
      road = AwayRoad(
        native: QuietAwayNative(),
        keys: FakeSecureRecords(),
        folder: () async => null,
      );
      container = ProviderContainer(overrides: [
        totumTransportProvider.overrideWithValue(channel),
        channelRepositoryProvider.overrideWithValue(repository),
        networkChangesProvider.overrideWith((ref) => network.stream),
        awayRoadProvider.overrideWithValue(road),
        homeAnswersProvider.overrideWithValue(() async {
          looks++;
          return home;
        }),
        silenceLimitProvider.overrideWithValue(silence),
        grantsProbeIntervalProvider.overrideWithValue(null),
        ...italianLanguage(),
      ]);
      container.listen(totumProvider, (_, _) {});
      await tester.pump(const Duration(milliseconds: 1));
      expect(channel.attempts, 1);
    }

    Future<void> finish(WidgetTester tester) async {
      container.dispose();
      channel.drop();
      await network.close();
      await tester.pump(const Duration(milliseconds: 1));
    }

    testWidgets('ciò che il computer dice resta senza riassociare', (
      tester,
    ) async {
      await open(tester);
      channel.push(_list(const <HubAddress>[_home, _vpn]));
      await tester.pump(const Duration(milliseconds: 10));
      final hub = (await repository.readHubs()).hubs.single;
      expect(hub.addresses.first, '192.168.50.18:7777');
      expect(hub.vpnAddresses, <String>['100.64.0.194:7777']);
      expect(hub.controllerId, '00112233445566778899aabbccddeeff');

      // Un computer dimenticato non torna.
      await repository.forgetHubs();
      channel.push(_list(const <HubAddress>[_home]));
      await tester.pump(const Duration(milliseconds: 10));
      expect((await repository.readHubs()).hubs, isEmpty);
      expect(jsonEncode(channel.ofType('streamOpen').first), contains('hubAddresses'));
      await finish(tester);
    });

    testWidgets('chi passa da fuori casa torna a casa appena si può', (
      tester,
    ) async {
      await open(tester);
      await tester.pump(homeLook);
      expect(looks, 0, reason: 'da casa non si cerca casa');

      road.reached();
      await tester.pump(homeLook);
      expect((looks, channel.attempts), (1, 1));
      home = true;
      await tester.pump(homeLook);
      await tester.pump(const Duration(milliseconds: 1));
      expect((looks, channel.attempts), (2, 2));
      await road.rest();
      await tester.pump(homeLook * 2);
      expect(looks, 2);
      await finish(tester);
    });

    testWidgets('chi apre l’app cerca casa subito, senza attendere il giro', (
      tester,
    ) async {
      const life = <AppLifecycleState>[
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ];
      void go(Iterable<AppLifecycleState> states) =>
          states.forEach(tester.binding.handleAppLifecycleStateChanged);
      void leave() => go(life);
      void comeBack() =>
          go(<AppLifecycleState>[...life.reversed.skip(1), AppLifecycleState.resumed]);

      await open(tester, silence: const Duration(hours: 1));
      leave();
      comeBack();
      await tester.pump(const Duration(milliseconds: 1));
      expect(looks, 0, reason: 'da casa non si cerca casa');

      road.reached();
      leave();
      comeBack();
      await tester.pump(const Duration(milliseconds: 1));
      expect((looks, channel.attempts), (1, 1), reason: 'casa non risponde');

      home = true;
      leave();
      await tester.pump(homeLook);
      expect(looks, 1, reason: 'nessuno guarda');
      comeBack();
      await tester.pump(const Duration(milliseconds: 1));
      await tester.pump(const Duration(milliseconds: 1));
      expect((looks, channel.attempts), (2, 2));
      await road.rest();
      await finish(tester);
    });

    testWidgets('quando la rete cambia si riprova subito', (tester) async {
      await open(tester);
      network.add('wifi');
      await tester.pump(const Duration(seconds: 1));
      expect(channel.attempts, 1, reason: 'è la rete su cui si è già');
      network.add('wifi');
      await tester.pump(const Duration(seconds: 1));
      expect(channel.attempts, 1);

      network.add('cell');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 1));
      expect(channel.attempts, 2);
      expect(container.read(totumProvider).sessions, isNotEmpty);

      // Senza rete non si prova; appena torna sì, senza attendere il turno.
      channel.failConnect = true;
      channel.drop();
      await tester.pump(const Duration(milliseconds: 1));
      for (final wait in <int>[1, 2, 4, 8]) {
        await tester.pump(Duration(seconds: wait));
        await tester.pump(const Duration(milliseconds: 1));
      }
      final before = channel.attempts;
      network.add('');
      await tester.pump(const Duration(milliseconds: 400));
      expect(channel.attempts, before);
      channel.failConnect = false;
      network.add('cell+vpn');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 1));
      expect(channel.attempts, before + 1);
      expect(
        container.read(totumProvider).connectionState,
        ConnectionLifecycleState.streaming,
      );
      await finish(tester);
    });
  });

  test('chi non trova il computer fuori casa sa che cosa accendere', () {
    final l10n = AppLocalizationsIt();
    ConnectionPresentation shown({required bool vpn}) => describeConnection(
          l10n,
          state: ConnectionLifecycleState.reconnecting,
          hubMissing: false,
          identityLost: false,
          hasSessions: false,
          hubName: 'Mac di casa',
          vpnKnown: vpn,
        );
    expect(shown(vpn: true).title, 'Non riesco a raggiungere Mac di casa.');
    expect(shown(vpn: true).detail, 'Sei fuori casa? Accendi la VPN.');
    expect(shown(vpn: false).detail, contains('stessa rete'));
  });
}
