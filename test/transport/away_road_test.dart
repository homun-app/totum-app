// La strada fuori casa (AD-106): casa per prima, poi il ponte, e mai due strade
// accese insieme.

import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/identity/device_identity.dart';
import 'package:totum_flutter/identity/hub_record.dart';
import 'package:totum_flutter/protocol/protocol_models.dart' show AwayPlace;
import 'package:totum_flutter/transport/away_road.dart';
import 'package:totum_flutter/transport/channel_transport.dart';

import '../support/fake_away.dart';
import 'support/fake_hub.dart';
import 'support/test_pki.dart';

final AwayPlace _place = AwayPlace(
  computer: 'c0' * 32,
  bridge: 'https://ponte.example/',
  print: 'd1' * 32,
  permit: 'ab' * 72,
);

HubRecord _at(FakeHub hub, List<String> addresses, {String? pin, AwayPlace? away}) {
  final record = hub.record(pin: pin);
  return HubRecord(
    hubPublicKey: record.hubPublicKey,
    certificateSha256: record.certificateSha256,
    name: record.name,
    addresses: addresses,
    away: away ?? _place,
    controllerId: record.controllerId,
    pairingId: record.pairingId,
    pairedAtMs: record.pairedAtMs,
  );
}

DeviceIdentity _identity(TestPki pki) {
  final key = pki.newKey();
  final certificate = pki.issueClient(key);
  return DeviceIdentity(
    privateKeyDer: key.pkcs8,
    publicKey: key.compressed,
    certificateDer: certificate,
    certificateSha256: certificateSha256(certificate),
    name: DeviceIdentity.defaultName,
    createdAtMs: 1790000000000,
  );
}

/// Un'attesa che non scade: si vede soltanto se qualcuno l'ha tolta.
final class _HeldTimer implements Timer {
  @override
  bool isActive = true;

  @override
  int get tick => 0;

  @override
  void cancel() => isActive = false;
}

void main() {
  late FakeHub hub;
  late FakeAwayNative native;
  late AwayRoad road;
  late DeviceIdentity identity;

  setUp(() async {
    final pki = TestPki();
    hub = await FakeHub.start(pki: pki);
    native = await FakeAwayNative.start(target: hub.port);
    road = native.road();
    identity = _identity(pki);
  });

  tearDown(() async {
    await road.rest();
    await native.stop();
    await hub.close();
  });

  ChannelTransport transport(HubRecord record, {bool only = false}) =>
      ChannelTransport(
        record: record,
        identity: identity,
        connectTimeout: const Duration(seconds: 2),
        away: road,
        awayOnly: only,
        awayHeadStart: const Duration(milliseconds: 300),
        homeAgain: const Duration(milliseconds: 500),
      );

  Future<String> nobody() async {
    final closed = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final port = closed.port;
    await closed.close();
    return '127.0.0.1:$port';
  }

  test('a casa non si accende nulla', () async {
    // Il vantaggio di casa qui non scade mai: a computer carico anche casa può
    // metterci più di 300 ms, e allora cercare fuori è giusto.
    final waits = <_HeldTimer>[];
    final channel = ChannelTransport(
      record: _at(hub, <String>[hub.address]),
      identity: identity,
      connectTimeout: const Duration(minutes: 1),
      away: road,
      awayHeadStart: const Duration(hours: 1),
    );
    await runZoned(
      channel.connect,
      zoneSpecification: ZoneSpecification(
        createTimer: (self, parent, zone, wait, run) {
          if (wait <= const Duration(minutes: 30)) {
            return parent.createTimer(zone, wait, run);
          }
          waits.add(_HeldTimer());
          return waits.last;
        },
      ),
    );
    expect(channel.isConnected, isTrue);
    // L'attesa c'era ed è stata tolta: nemmeno più tardi si accende nulla.
    expect(waits, isNotEmpty);
    expect(waits.where((wait) => wait.isActive), isEmpty);
    expect(native.opened, isEmpty);
    expect(road.state.value, AwayState.off);
    await channel.close();
  });

  test('se casa non risponde passa da sola fuori casa', () async {
    final closed = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final gone = '127.0.0.1:${closed.port}';
    await closed.close();
    final channel = transport(_at(hub, <String>[gone]));
    await channel.connect();
    expect(channel.isConnected, isTrue);
    expect(road.state.value, AwayState.connected);
    expect(native.opened.single..remove('socket'), <String, Object?>{
      'secret': native.secret,
      'computer': 'c0' * 32,
      'bridge': <String, Object?>{
        'url': 'https://ponte.example/',
        'print': 'd1' * 32,
      },
      'permit': 'ab' * 72,
    });
    await channel.close();

    // Tornati a casa, la strada si spegne.
    final home = transport(_at(hub, <String>[hub.address]));
    await home.connect();
    expect(road.state.value, AwayState.off);
    await road.rest();
    expect(native.closed, greaterThan(0));
    await home.close();
  });

  test('un permesso nuovo riapre la strada, lo stesso no', () async {
    final gone = <String>[await nobody()];
    Future<void> go(AwayPlace place) async {
      final channel = transport(_at(hub, gone, away: place));
      await channel.connect();
      await channel.close();
    }

    await go(_place);
    await go(_place);
    expect(native.opened, hasLength(1));
    await go(
      AwayPlace(
        computer: _place.computer,
        bridge: _place.bridge,
        permit: 'cd' * 72,
      ),
    );
    expect(native.opened, hasLength(2));
    expect(native.opened.last['permit'], 'cd' * 72);
  });

  test('da fuori casa si può chiedere se casa risponde', () async {
    final record = _at(hub, <String>[hub.address]);
    expect(await transport(record).homeAnswers(), isTrue);
    expect(
      await transport(_at(hub, <String>[hub.address], pin: 'b' * 64))
          .homeAnswers(),
      isFalse,
      reason: 'chi risponde non è il computer',
    );
    expect(native.opened, isEmpty);
  });

  test('mentre cerca fuori casa riprova anche casa', () async {
    final port = int.parse((await nobody()).split(':').last);
    // Fuori casa non risponde nessuno, e ci mette molto a dirlo.
    native.hangs = true;
    final connecting = transport(
      _at(hub, <String>['127.0.0.1:$port']),
    ).connect();
    await Future<void>.delayed(const Duration(milliseconds: 600));
    expect(road.state.value, AwayState.trying);
    // Il computer torna a casa.
    final back = await ServerSocket.bind(InternetAddress.loopbackIPv4, port);
    back.listen((near) async {
      final far = await Socket.connect(InternetAddress.loopbackIPv4, hub.port);
      near.cast<List<int>>().pipe(far).ignore();
      far.cast<List<int>>().pipe(near).ignore();
    });
    await connecting.timeout(const Duration(seconds: 3));
    expect(road.state.value, AwayState.off);
    await back.close();
  });

  test('casa che tace non fa aspettare', () async {
    final mute = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    mute.listen((_) {});
    final watch = Stopwatch()..start();
    final channel = transport(_at(hub, <String>['127.0.0.1:${mute.port}']));
    await channel.connect();
    expect(watch.elapsed, lessThan(const Duration(milliseconds: 1500)));
    expect(road.state.value, AwayState.connected);
    await channel.close();
    await mute.close();
  });

  test('anche fuori casa vale lo stesso certificato', () async {
    final channel = transport(
      _at(hub, <String>[hub.address], pin: 'b' * 64),
      only: true,
    );
    await expectLater(
      channel.connect(),
      throwsA(
        isA<ChannelTransportException>().having(
          (error) => error.reason,
          'reason',
          ChannelCloseReason.pinMismatch,
        ),
      ),
    );
    expect(channel.isConnected, isFalse);
  });

  test('dice se manca il ponte, il permesso o il computer', () async {
    final gone = <String>[await nobody()];
    native.refuses = true;
    for (final (stage, state) in <(int, AwayState)>[
      (AwayNative.unreachable, AwayState.unreachable),
      (AwayNative.refused, AwayState.refused),
      (AwayNative.missing, AwayState.missing),
    ]) {
      native.stageNow = stage;
      road.eager();
      await expectLater(
        transport(_at(hub, gone)).connect(),
        throwsA(isA<ChannelTransportException>()),
      );
      expect(road.state.value, state);
    }
  });

  test('un computer che non c\'è si cerca sempre più di rado', () async {
    final gone = <String>[await nobody()];
    native.refuses = true;
    var now = DateTime(2026, 12, 25);
    var watched = false;
    road = AwayRoad(
      native: native,
      keys: native.keys,
      folder: native.folder,
      clock: () => now,
      watched: () => watched,
    );
    var searches = 0;
    road.state.addListener(() {
      if (road.state.value == AwayState.trying) searches++;
    });
    Future<int> after(Duration wait) async {
      now = now.add(wait);
      await expectLater(
        transport(_at(hub, gone)).connect(),
        throwsA(isA<ChannelTransportException>()),
      );
      return searches;
    }

    expect(await after(Duration.zero), 1);
    expect(await after(const Duration(seconds: 5)), 1);
    expect(await after(const Duration(seconds: 15)), 2);
    expect(await after(const Duration(seconds: 30)), 2);
    expect(await after(const Duration(minutes: 1)), 3);
    // Chi guarda lo schermo aspetta sempre poco.
    watched = true;
    expect(await after(const Duration(seconds: 14)), 3);
    expect(await after(const Duration(seconds: 2)), 4);
    watched = false;
    // Chi torna sull'app, o cambia rete, non aspetta.
    road.networkChanged();
    expect(await after(Duration.zero), 5);
  });

  AwayRoad roadThat({required bool suspends}) => AwayRoad(
    native: native,
    keys: native.keys,
    folder: native.folder,
    suspends: suspends,
  );

  test('dopo una sospensione il componente si riapre da capo', () async {
    road = roadThat(suspends: true);
    final place = _at(hub, <String>[await nobody()]).away!;
    await (await road.enter(place)).close();
    await (await road.enter(place)).close();
    expect(native.opened, hasLength(1));

    await road.woke();
    expect(native.closed, 1);
    await (await road.enter(place)).close();
    expect(native.opened, hasLength(2));
  });

  test('dove l\'app non si sospende il componente resta aperto', () async {
    road = roadThat(suspends: false);
    await (await road.enter(_at(hub, <String>[await nobody()]).away!)).close();
    await road.woke();
    expect(native.closed, 0);
  });

  test('una sospensione senza componente aperto non fa nulla', () async {
    road = roadThat(suspends: true);
    await road.woke();
    expect(native.closed, 0);
  });

  test('senza ponte, senza scelta o senza il componente resta casa', () async {
    final record = hub.record();
    final closed = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final gone = '127.0.0.1:${closed.port}';
    await closed.close();
    final without = HubRecord(
      hubPublicKey: record.hubPublicKey,
      certificateSha256: record.certificateSha256,
      name: record.name,
      addresses: <String>[gone],
      controllerId: record.controllerId,
      pairingId: record.pairingId,
      pairedAtMs: record.pairedAtMs,
    );
    await expectLater(
      transport(without).connect(),
      throwsA(isA<ChannelTransportException>()),
    );
    expect(native.opened, isEmpty);
    expect(
      await AwayRoad(native: null, keys: native.keys, folder: native.folder)
          .publicKey(),
      isNull,
    );
  });

  test('la chiave del telefono nasce una volta sola', () async {
    final first = await road.publicKey();
    expect(first, native.public);
    expect(await native.road().publicKey(), first);
    expect(native.keysMade, 1);
    await road.forget();
    await native.road().publicKey();
    expect(native.keysMade, 2);
  });
}
