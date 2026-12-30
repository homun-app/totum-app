// La linea silenziosa contro un motore vero (AD-151): il canale mTLS vero e un
// agente finto (agente.py) che riscrive cinque schede tre volte al secondo.
//   TOTUM_BIN=… tool/e2e/polso.sh silenzio_e2e_test.dart
import 'dart:io';
import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/models/models.dart';
import 'package:totum_flutter/notifications/app_lifecycle.dart';
import 'package:totum_flutter/pairing/pairing_coordinator.dart';
import 'package:totum_flutter/pairing/pairing_transport.dart';
import 'package:totum_flutter/state/channel_binding.dart';
import 'package:totum_flutter/state/quiet_line.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/storage/app_settings_store.dart';
import 'package:totum_flutter/storage/device_identity_repository.dart';

import '../../test/support/fake_secure_records.dart';
import 'admin_client.dart';

void main() {
  final socket = Platform.environment['TOTUM_E2E_ADMIN_SOCK'];
  final home = File(Platform.environment['TOTUM_AGENTE_LOG'] ?? '/x').parent;
  final before = Platform.environment['TOTUM_PRIMA'] == '1';

  test('Con l\'app via il motore tace, ma una domanda arriva', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final admin = AdminClient(socket!);
    final repository = DeviceIdentityRepository(
      records: FakeSecureRecords(),
      clock: DateTime.now,
      random: Random.secure(),
    );
    final opened = await admin.request('openPairing');
    final coordinator = PairingCoordinator(
      repository: repository,
      linkFactory: openTcpPairingLink,
      clock: () => DateTime.now().millisecondsSinceEpoch,
      deviceName: () async => 'Telefono di prova',
    );
    await coordinator.startFromQr(opened['qr']! as String);
    while ((await admin.request('pairingStatus'))['pending'] is! Map) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    await admin.request('pairingConfirm', <String, Object?>{
      'pairingId': opened['pairingId'],
      'accepted': true,
      'grants': <String, Object?>{
        'maxClass': 'high',
        'destinations': <String>['hub'],
        'kinds': <String>['approval', 'input'],
        'actions': <String>['startSession'],
      },
    });
    await _until(() => coordinator.flow?.isTerminal ?? false, 'associazione');

    final container = ProviderContainer(
      overrides: [
        channelRepositoryProvider.overrideWithValue(repository),
        appSettingsStoreProvider.overrideWithValue(
          AppSettingsStore(records: FakeSecureRecords()),
        ),
      ],
    );
    addTearDown(container.dispose);
    // Ogni messaggio che dice qualcosa cambia lo store.
    var changes = 0;
    container.listen(totumProvider, (_, _) => changes++);
    TotumState store() => container.read(totumProvider);
    void lifecycle(AppLifecycleState state) => container
        .read(appLifecycleProvider.notifier)
        .didChangeAppLifecycleState(state);
    Session job() => store().sessions.firstWhere(
      (session) => session.title == 'Lavoro istruisci',
    );
    await _until(
      () => store().sessions.where((it) => it.hasTexts).length == 5,
      'cinque lavori',
    );
    Future<int> count(int seconds) async {
      changes = 0;
      await Future<void>.delayed(Duration(seconds: seconds));
      return changes;
    }

    final contacts = store().channelContacts;
    final awake = await count(10);
    lifecycle(AppLifecycleState.paused);
    await Future<void>.delayed(quietAfter + const Duration(seconds: 2));
    final quiet = await count(40);
    // ignore: avoid_print
    print('in 10 s con l\'app davanti: $awake; in 40 s con l\'app via: $quiet');
    expect(awake, greaterThan(5));
    expect(quiet, before ? greaterThan(20) : lessThanOrEqualTo(2));

    // La domanda non aspetta il minuto.
    expect(job().status, isNot(Status.input));
    final watch = Stopwatch()..start();
    File('${home.path}/chiedi').createSync();
    await _until(() => job().status == Status.input, 'domanda');
    // ignore: avoid_print
    print('domanda in ${watch.elapsedMilliseconds} ms');
    expect(watch.elapsed, lessThan(const Duration(seconds: 3)));

    // Chi torna trova tutto, sulla stessa linea.
    final old = job().lastMessage;
    watch.reset();
    lifecycle(AppLifecycleState.resumed);
    await _until(() => job().lastMessage != old, 'testi nuovi');
    // ignore: avoid_print
    print('testi nuovi in ${watch.elapsedMilliseconds} ms');
    expect(watch.elapsed, lessThan(lineAnswerWait));
    expect(await count(10), greaterThan(5));
    expect(store().channelContacts, contacts, reason: 'la linea non è caduta');
  }, skip: socket == null ? 'lancia tool/e2e/polso.sh' : null,
     timeout: const Timeout(Duration(minutes: 4)));
}

Future<void> _until(bool Function() probe, String what) async {
  final deadline = DateTime.now().add(const Duration(seconds: 40));
  while (!probe()) {
    if (DateTime.now().isAfter(deadline)) fail('mai: $what');
    await Future<void>.delayed(const Duration(milliseconds: 50));
  }
}
