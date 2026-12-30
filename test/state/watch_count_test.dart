// I numeri del quadrante: chi aspetta si dice subito, il resto con calma, e
// l'ultimo cambiamento arriva sempre.

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/state/quiet_line.dart';
import 'package:totum_flutter/state/totum_store.dart';
import 'package:totum_flutter/state/watch_link.dart';

import '../support/language_harness.dart';
import 'support/scripted_channel.dart';

void main() {
  late ScriptedChannel channel;
  late ProviderContainer container;
  late List<String> counts;
  late int boards;
  var clock = 0;

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 1));
    }
  }

  Future<void> pass(WidgetTester tester, Duration time) async {
    clock += time.inMilliseconds;
    await tester.pump(time);
    await settle(tester);
  }

  Future<void> open(WidgetTester tester) async {
    clock = 1000000;
    counts = <String>[];
    boards = 0;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      watchChannel,
      (call) async {
        if (call.method == 'count') counts.add(call.arguments as String);
        if (call.method == 'send') boards += 1;
        return null;
      },
    );
    channel = ScriptedChannel(
      snapshotEvents: <ProtocolMessage>[bornSession('uno')],
    );
    container = ProviderContainer(
      overrides: [
        totumTransportProvider.overrideWithValue(channel),
        silenceLimitProvider.overrideWithValue(const Duration(hours: 1)),
        commandClockProvider.overrideWithValue(() => clock),
        grantsProbeIntervalProvider.overrideWithValue(null),
        ...italianLanguage(),
      ],
    );
    container.listen(totumProvider, (_, _) {});
    container.listen(watchLinkProvider, (_, _) {});
    await settle(tester);
  }

  Future<void> state(
    WidgetTester tester,
    String id,
    ProtocolSessionState state,
  ) async {
    channel.deliver(bornSession(id, state: state));
    await settle(tester);
  }

  Future<void> ask(WidgetTester tester, Map<String, Object> how) async {
    unawaited(
      tester.binding.defaultBinaryMessenger.handlePlatformMessage(
        watchChannel.name,
        watchChannel.codec.encodeMethodCall(
          MethodCall('ask', <String, Object>{'node': 'polso', ...how}),
        ),
        (_) {},
      ),
    );
    await settle(tester);
  }

  Future<void> finish(WidgetTester tester) async {
    container.dispose();
    channel.drop();
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      watchChannel,
      null,
    );
    await settle(tester);
  }

  testWidgets('chi aspetta si dice subito', (tester) async {
    await open(tester);
    expect(counts, <String>['0,1,0']);
    await state(tester, 'uno', ProtocolSessionState.input);
    expect(counts.last, '1,0,0');
    await state(tester, 'uno', ProtocolSessionState.working);
    expect(counts.last, '0,1,0');
    await finish(tester);
  });

  testWidgets('il resto al più ogni cinque minuti, e l\'ultimo arriva sempre', (
    tester,
  ) async {
    await open(tester);
    await state(tester, 'due', ProtocolSessionState.working);
    await state(tester, 'tre', ProtocolSessionState.working);
    await pass(tester, const Duration(minutes: 4, seconds: 59));
    expect(counts, <String>['0,1,0']);
    await pass(tester, const Duration(seconds: 1));
    expect(counts, <String>['0,1,0', '0,3,0']);
    await pass(tester, const Duration(minutes: 20));
    expect(counts, hasLength(2), reason: 'nulla è cambiato');
    await finish(tester);
  });

  testWidgets('ciò che torna com\'era non si dice', (tester) async {
    await open(tester);
    await state(tester, 'due', ProtocolSessionState.working);
    await state(tester, 'due', ProtocolSessionState.offline);
    await pass(tester, const Duration(minutes: 6));
    expect(counts, <String>['0,1,0']);
    await finish(tester);
  });

  testWidgets('il quadrante che chiede ha solo i numeri, una volta', (
    tester,
  ) async {
    await open(tester);
    await ask(tester, <String, Object>{'count': true});
    expect(counts, <String>['0,1,0', '0,1,0']);
    expect(boards, 0, reason: 'nessuno guarda i lavori');
    expect(container.read(wristUntilProvider), 0);
    await state(tester, 'due', ProtocolSessionState.working);
    await pass(tester, watchSettles);
    expect(boards, 0);
    await finish(tester);
  });

  testWidgets('chi apre l\'app dell\'orologio riceve i lavori, e lo si sa', (
    tester,
  ) async {
    await open(tester);
    await ask(tester, <String, Object>{'secure': true});
    expect(boards, 1);
    expect(
      container.read(wristUntilProvider),
      clock + watchLease.inMilliseconds,
    );
    await finish(tester);
  });

  testWidgets('senza computer da due minuti il quadrante lo sa', (
    tester,
  ) async {
    await open(tester);
    channel.failConnect = true;
    channel.drop();
    await settle(tester);
    await pass(tester, const Duration(seconds: 119));
    expect(counts, <String>['0,1,0'], reason: 'può tornare da sé');
    await ask(tester, <String, Object>{'count': true});
    expect(counts.last, '0,1,0');
    await pass(tester, const Duration(seconds: 1));
    expect(counts.last, watchUnknown);
    await pass(tester, const Duration(minutes: 10));
    await ask(tester, <String, Object>{'count': true});
    expect(counts, <String>['0,1,0', '0,1,0', watchUnknown, watchUnknown]);

    channel.failConnect = false;
    await pass(tester, const Duration(seconds: 31));
    expect(counts.last, '0,1,0', reason: 'il computer è tornato');
    await finish(tester);
  });
}
