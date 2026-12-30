// I simboli scelti sul telefono contro un motore vero (AD-150): lo store
// dell'app, il canale mTLS vero, due telefoni. Si lancia con
// tool/e2e/simboli.sh, anche contro un motore che non li conosce.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/data/agent_looks.dart';
import 'package:totum_flutter/pairing/pairing_coordinator.dart';
import 'package:totum_flutter/pairing/pairing_transport.dart';
import 'package:totum_flutter/state/app_settings.dart';
import 'package:totum_flutter/state/channel_binding.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/storage/app_settings_store.dart';
import 'package:totum_flutter/storage/device_identity_repository.dart';

import '../../test/support/fake_secure_records.dart';
import 'admin_client.dart';

Future<T> _until<T>(T? Function() probe, String what) async {
  final deadline = DateTime.now().add(const Duration(seconds: 40));
  while (true) {
    final value = probe();
    if (value != null) return value;
    if (DateTime.now().isAfter(deadline)) fail('mai: $what');
    await Future<void>.delayed(const Duration(milliseconds: 50));
  }
}

void main() {
  final environment = Platform.environment;
  final socket = environment['TOTUM_E2E_ADMIN_SOCK'];
  final admin = AdminClient(socket ?? '');
  final file = File(environment['TOTUM_LOOKS_FILE'] ?? '/dev/null');
  final knows = environment['TOTUM_LOOKS'] != 'no';

  Map<String, String> written() => <String, String>{
    if (file.existsSync())
      for (final look in (jsonDecode(file.readAsStringSync()) as List)
          .cast<Map<String, Object?>>())
        look['productId']! as String: '${look['sign']} ${look['tint']}',
  };

  Future<DeviceIdentityRepository> pair() async {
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
    await _until(
      () => (coordinator.flow?.isTerminal ?? false) ? true : null,
      'associazione',
    );
    return repository;
  }

  Future<ProviderContainer> phone(DeviceIdentityRepository repository) async {
    final container = ProviderContainer(
      overrides: [
        channelRepositoryProvider.overrideWithValue(repository),
        appSettingsStoreProvider.overrideWithValue(
          AppSettingsStore(records: FakeSecureRecords()),
        ),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  Future<void> connect(ProviderContainer container) async {
    container.listen(totumProvider, (_, _) {});
    await _until(
      () => container.read(totumProvider).connectionState ==
              ConnectionLifecycleState.streaming
          ? true
          : null,
      'collegato',
    );
  }

  Future<void> choose(
    ProviderContainer container,
    String name,
    AgentLook look, {
    int? at,
  }) => container
      .read(appSettingsProvider.notifier)
      .change(
        (now) => now.copyWith(
          agentLooks: <String, AgentLook>{...now.agentLooks, name: look},
          agentLooksAt: <String, int>{...now.agentLooksAt, name: ?at},
        ),
      );

  test('Le scelte del telefono arrivano al computer', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    const pink = AgentLook(AgentSign.bug, AgentTint.pink);
    const blue = AgentLook(AgentSign.cloud, AgentTint.blue);
    final first = await phone(await pair());
    await choose(first, 'Goose', pink);
    await connect(first);
    if (!knows) {
      // Un motore di prima: il telefono resta collegato e non manda nulla.
      await choose(first, 'Codex', blue, at: 5);
      await Future<void>.delayed(const Duration(seconds: 4));
      expect(
        first.read(totumProvider).connectionState,
        ConnectionLifecycleState.streaming,
      );
      expect(file.existsSync(), isFalse);
      return;
    }
    await _until(
      () => written()['goose'] == 'bug pink' ? true : null,
      'la scelta di prima: ${written()}',
    );

    // Un secondo telefono: la sua di prima non copre, quella nuova sì.
    final second = await phone(await pair());
    await choose(second, 'Goose', blue);
    await choose(second, 'Codex', blue);
    await connect(second);
    await _until(() => written()['codex'], 'Codex dal secondo');
    expect(written()['goose'], 'bug pink');
    await choose(
      second,
      'Goose',
      blue,
      at: DateTime.now().millisecondsSinceEpoch,
    );
    await _until(
      () => written()['goose'] == 'cloud blue' ? true : null,
      'la scelta nuova: ${written()}',
    );

    // Due orologi avanti di un'ora non si rincorrono: vale l'ultima scelta.
    final ahead = DateTime.now().millisecondsSinceEpoch + 3600000;
    await choose(first, 'Goose', pink, at: ahead);
    await _until(() => written()['goose'] == 'bug pink' ? true : null, 'avanti');
    await choose(second, 'Goose', blue, at: ahead);
    await _until(
      () => written()['goose'] == 'cloud blue' ? true : null,
      'avanti, il secondo',
    );
    final settled = file.lastModifiedSync();
    await Future<void>.delayed(const Duration(seconds: 3));
    expect(written()['goose'], 'cloud blue');
    expect(file.lastModifiedSync(), settled);
    for (final container in <ProviderContainer>[first, second]) {
      expect(
        container.read(totumProvider).connectionState,
        ConnectionLifecycleState.streaming,
      );
    }
  }, skip: socket == null ? 'lancia tool/e2e/simboli.sh' : null,
     timeout: const Timeout(Duration(minutes: 3)));
}
