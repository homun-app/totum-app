// Le risposte dal polso contro un motore vero: lo store e il collegamento con
// l'orologio dell'app, il canale mTLS vero, e un agente finto (agente.py) che
// riscrive le schede di continuo. Si lancia con tool/e2e/polso.sh.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/pairing/pairing_coordinator.dart';
import 'package:totum_flutter/pairing/pairing_transport.dart';
import 'package:totum_flutter/state/channel_binding.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/state/watch_link.dart';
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
  final socket = Platform.environment['TOTUM_E2E_ADMIN_SOCK'];
  final log = File(Platform.environment['TOTUM_AGENTE_LOG'] ?? '/dev/null');

  test('Le risposte dal polso arrivano, mentre le schede si riscrivono', () async {
    final messenger =
        TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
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
    await _until(
      () => (coordinator.flow?.isTerminal ?? false) ? true : null,
      'associazione',
    );

    // L'orologio: riceve le schede e gli esiti.
    var board = <String, Map<String, Object?>>{};
    final boards = <String, Set<String>>{};
    final texts = <String>{};
    final done = <String, Map<String, Object?>>{};
    messenger.setMockMethodCallHandler(watchChannel, (call) async {
      if (call.method == 'send') {
        final sent = jsonDecode((call.arguments as Map)['board'] as String) as Map;
        board = <String, Map<String, Object?>>{
          for (final job in (sent['jobs'] as List).cast<Map<String, Object?>>())
            job['t']! as String: job,
        };
        for (final MapEntry(:key, :value) in board.entries) {
          texts.add('${value['x']}');
          if (value['r'] case final String seen) {
            (boards[key] ??= <String>{}).add(seen);
          }
        }
      } else if (call.method == 'done') {
        final it = jsonDecode((call.arguments as Map)['done'] as String)
            as Map<String, Object?>;
        done[it['cid']! as String] = it;
      }
      return null;
    });
    void says(String method, Map<String, Object> more) => unawaited(
      messenger.handlePlatformMessage(
        watchChannel.name,
        watchChannel.codec.encodeMethodCall(
          MethodCall(method, <String, Object>{'node': 'polso', ...more}),
        ),
        (_) {},
      ),
    );

    final container = ProviderContainer(
      overrides: [
        channelRepositoryProvider.overrideWithValue(repository),
        appSettingsStoreProvider.overrideWithValue(
          AppSettingsStore(records: FakeSecureRecords()),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.listen(totumProvider, (_, _) {});
    container.listen(watchLinkProvider, (_, _) {});
    await _until(
      () => container.read(totumProvider).connectionState ==
              ConnectionLifecycleState.streaming
          ? true
          : null,
      'collegato',
    );
    says('ask', <String, Object>{'secure': true});
    await _until(() => board.length == 5 ? true : null, 'cinque lavori: $board');
    await Future<void>.delayed(const Duration(seconds: 6));

    // Le schede sono cambiate molte volte, ciò che riconosce le richieste mai.
    expect(texts.length, greaterThan(5));
    for (final MapEntry(:key, :value) in boards.entries) {
      expect(value, hasLength(1), reason: '$key: $value');
    }

    for (final (job, act, verb, more) in <(String, String, String, Map<String, Object>)>[
      ('Lavoro si', 'decide', 'yes', <String, Object>{}),
      ('Lavoro no', 'decide', 'no', <String, Object>{}),
      ('Lavoro scegli', 'pick', 'pick', <String, Object>{'option': 1}),
      ('Lavoro rispondi', 'say', 'say', <String, Object>{'text': 'Va bene così'}),
      ('Lavoro istruisci', 'say', 'say', <String, Object>{'text': 'Aggiungi le prove'}),
    ]) {
      expect(board[job]!['w'], act, reason: "$job: ${board[job]}");
      final watch = Stopwatch()..start();
      says('act', <String, Object>{
        'act': jsonEncode(<String, Object?>{
          'cid': job,
          'id': board[job]!['id'],
          'seen': board[job]!['r'],
          'do': verb,
          'secure': true,
          ...more,
        }),
      });
      final outcome = await _until(() => done[job], '$job: esito');
      // ignore: avoid_print
      print('$job: $outcome in ${watch.elapsedMilliseconds} ms');
      expect(outcome['ok'], 'yes', reason: '$job: $outcome');
      expect(watch.elapsed, lessThan(watchAnswerWait));
    }
    final got = <Map<String, Object?>>[
      for (final line in log.readAsLinesSync())
        jsonDecode(line) as Map<String, Object?>,
    ];
    expect(got.map((it) => '${it['job']} ${it['kind']}'), <String>[
      'si approve',
      'no reject',
      'scegli answer',
      'rispondi reply',
      'istruisci instruct',
    ]);
  }, skip: socket == null ? 'lancia tool/e2e/polso.sh' : null,
     timeout: const Timeout(Duration(minutes: 3)));
}
