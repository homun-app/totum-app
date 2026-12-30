// Una linea muta non è una linea viva: lo store se ne accorge, riapre da sé e
// al ritorno in primo piano non aspetta.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/notifications/app_lifecycle.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/state/totum_store.dart';

import '../support/language_harness.dart';
import 'support/scripted_channel.dart';

void main() {
  late ScriptedChannel channel;
  late ProviderContainer container;
  var clock = 1000000;

  void lifecycle(AppLifecycleState state) =>
      container.read(appLifecycleProvider.notifier)
          .didChangeAppLifecycleState(state);

  Future<void> open(WidgetTester tester, {required Duration silence}) async {
    clock = 1000000;
    channel = ScriptedChannel(
      snapshotEvents: <ProtocolMessage>[bornSession('sess.1')],
    );
    container = ProviderContainer(overrides: [
      totumTransportProvider.overrideWithValue(channel),
      silenceLimitProvider.overrideWithValue(silence),
      commandClockProvider.overrideWithValue(() => clock),
      grantsProbeIntervalProvider.overrideWithValue(null),
      ...italianLanguage(),
    ]);
    container.listen(totumProvider, (_, _) {});
    await tester.pump(const Duration(milliseconds: 1));
    expect(container.read(totumProvider).connectionState,
        ConnectionLifecycleState.streaming);
    expect(channel.attempts, 1);
  }

  Future<void> finish(WidgetTester tester) async {
    container.dispose();
    channel.drop();
    await tester.pump(const Duration(milliseconds: 1));
  }

  testWidgets('una linea muta oltre il limite si riapre, e una che batte no',
      (tester) async {
    await open(tester, silence: const Duration(seconds: 25));
    for (var beat = 0; beat < 4; beat++) {
      await tester.pump(const Duration(seconds: 10));
      channel.push(HeartbeatMessage(
        envelope: hubEnvelope('heartbeat'),
        upToDate: true,
      ));
      await tester.pump(const Duration(milliseconds: 1));
    }
    expect(channel.attempts, 1);

    await tester.pump(const Duration(seconds: 25));
    final state = container.read(totumProvider);
    expect(state.connectionState, ConnectionLifecycleState.reconnecting);
    expect(state.sessions, isNotEmpty, reason: 'i dati vecchi restano');
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 1));
    expect(channel.attempts, 2);
    expect(container.read(totumProvider).connectionState,
        ConnectionLifecycleState.streaming);
    await finish(tester);
  });

  testWidgets('tornando in primo piano una linea vecchia si riapre subito',
      (tester) async {
    await open(tester, silence: const Duration(seconds: 25));
    lifecycle(AppLifecycleState.paused);
    clock += 5000;
    lifecycle(AppLifecycleState.resumed);
    await tester.pump(const Duration(milliseconds: 1));
    expect(channel.attempts, 1, reason: 'ha appena sentito il computer');

    lifecycle(AppLifecycleState.paused);
    clock += 60000;
    lifecycle(AppLifecycleState.resumed);
    expect(container.read(totumProvider).connectionState,
        ConnectionLifecycleState.connecting,
        reason: 'si dice che si sta aggiornando, senza allarme');
    await tester.pump(const Duration(milliseconds: 1));
    expect(channel.attempts, 2);
    await finish(tester);
  });

  testWidgets('tornando in primo piano non si aspetta il prossimo tentativo',
      (tester) async {
    await open(tester, silence: const Duration(seconds: 25));
    channel.failConnect = true;
    channel.drop();
    // 1 + 2 + 4 + 8 secondi: il prossimo tentativo è fra 16.
    await tester.pump(const Duration(milliseconds: 1));
    for (final wait in <int>[1, 2, 4, 8]) {
      await tester.pump(Duration(seconds: wait));
      await tester.pump(const Duration(milliseconds: 1));
    }
    final before = channel.attempts;
    lifecycle(AppLifecycleState.paused);
    channel.failConnect = false;
    lifecycle(AppLifecycleState.resumed);
    await tester.pump(const Duration(milliseconds: 1));
    expect(channel.attempts, before + 1);
    expect(container.read(totumProvider).connectionState,
        ConnectionLifecycleState.streaming);
    await finish(tester);
  });

  testWidgets('testi che questa versione non sa leggere si saltano',
      (tester) async {
    await open(tester, silence: const Duration(seconds: 25));
    channel.pushRaw(<String, Object?>{
      ...hubEnvelope('sessionTexts').toJson(),
      'sessions': 'una forma nuova',
    });
    await tester.pump(const Duration(milliseconds: 1));
    channel.deliver(bornSession('sess.2'));
    await tester.pump(const Duration(milliseconds: 1));
    expect(container.read(totumProvider).connectionState,
        ConnectionLifecycleState.streaming);
    await finish(tester);
  });
}
