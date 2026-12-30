// Nessuno guarda: il telefono chiede silenzio al computer, e al ritorno sa
// subito se la linea è viva (AD-151).

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/notifications/app_lifecycle.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/state/network_changes.dart';
import 'package:totum_flutter/state/quiet_line.dart';
import 'package:totum_flutter/state/totum_store.dart';

import '../support/language_harness.dart';
import 'support/scripted_channel.dart';

void main() {
  late ScriptedChannel channel;
  late ProviderContainer container;
  late List<String> alarm;
  late List<int> awake;
  late StreamController<String> network;
  var clock = 0;
  var answers = true;

  void say(bool quiet) => channel.push(
    QuietLineMessage(envelope: hubEnvelope('quietLine'), quiet: quiet),
  );

  List<Object?> asked() => <Object?>[
    for (final doc in channel.ofType('quietLine')) doc['quiet'],
  ];

  ConnectionLifecycleState connection() =>
      container.read(totumProvider).connectionState;

  /// Passa il tempo, per l'orologio e per i timer.
  Future<void> pass(WidgetTester tester, Duration time) async {
    clock += time.inMilliseconds;
    await tester.pump(time);
    await tester.pump(const Duration(milliseconds: 1));
  }

  Future<void> lifecycle(WidgetTester tester, AppLifecycleState state) async {
    container
        .read(appLifecycleProvider.notifier)
        .didChangeAppLifecycleState(state);
    await tester.pump(const Duration(milliseconds: 1));
  }

  /// Un computer che sa tacere, se [can].
  Future<void> open(WidgetTester tester, {bool can = true}) async {
    clock = 1000000;
    answers = true;
    alarm = <String>[];
    awake = <int>[];
    network = StreamController<String>();
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      LineAlarm.channel,
      (call) async {
        if (call.method == 'awake') {
          awake.add(call.arguments as int);
        } else {
          alarm.add(call.method);
        }
        return null;
      },
    );
    channel = ScriptedChannel(
      snapshotEvents: <ProtocolMessage>[bornSession('sess.1')],
    );
    channel.onClient = (doc) {
      if (doc['type'] == 'quietLine' && answers) say(doc['quiet']! as bool);
    };
    container = ProviderContainer(
      overrides: [
        totumTransportProvider.overrideWithValue(channel),
        silenceLimitProvider.overrideWithValue(const Duration(seconds: 25)),
        commandClockProvider.overrideWithValue(() => clock),
        grantsProbeIntervalProvider.overrideWithValue(null),
        networkChangesProvider.overrideWithValue(network.stream),
        ...italianLanguage(),
      ],
    );
    container.listen(totumProvider, (_, _) {});
    await tester.pump(const Duration(milliseconds: 1));
    if (can) say(false);
    await tester.pump(const Duration(milliseconds: 1));
    expect(connection(), ConnectionLifecycleState.streaming);
  }

  void beat() => channel.push(
    HeartbeatMessage(envelope: hubEnvelope('heartbeat'), upToDate: true),
  );

  /// Trenta secondi con l'app via, e il computer che batte come sempre.
  Future<void> leave(WidgetTester tester) async {
    await lifecycle(tester, AppLifecycleState.paused);
    await pass(tester, quietAfter * 0.5);
    beat();
    await pass(tester, quietAfter * 0.5);
  }

  Future<void> quiet(WidgetTester tester) async {
    await open(tester);
    await leave(tester);
    expect(asked(), <bool>[true]);
  }

  Future<void> finish(WidgetTester tester) async {
    container.dispose();
    channel.drop();
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      LineAlarm.channel,
      null,
    );
    await tester.pump(const Duration(milliseconds: 1));
  }

  testWidgets('dice all\'apertura che sa tacere', (tester) async {
    await open(tester);
    expect(channel.ofType('streamOpen').single['quietLine'], isTrue);
    await finish(tester);
  });

  testWidgets('a un computer di prima non chiede nulla', (tester) async {
    await open(tester, can: false);
    await lifecycle(tester, AppLifecycleState.paused);
    await pass(tester, const Duration(seconds: 24));
    beat();
    await pass(tester, const Duration(seconds: 20));
    expect(asked(), isEmpty);
    expect(channel.attempts, 1);
    await pass(tester, const Duration(seconds: 5));
    expect(
      connection(),
      ConnectionLifecycleState.reconnecting,
      reason: 'per lui vale il limite di sempre',
    );
    await finish(tester);
  });

  testWidgets('tace dopo trenta secondi, non a ogni occhiata altrove', (
    tester,
  ) async {
    await open(tester);
    await lifecycle(tester, AppLifecycleState.paused);
    await pass(tester, const Duration(seconds: 20));
    await lifecycle(tester, AppLifecycleState.resumed);
    await pass(tester, const Duration(seconds: 20));
    expect(asked(), isEmpty);
    await lifecycle(tester, AppLifecycleState.paused);
    beat();
    await pass(tester, const Duration(seconds: 29));
    expect(asked(), isEmpty, reason: 'ha appena sentito il computer');
    await finish(tester);
  });

  testWidgets('una linea silenziosa vale novanta secondi', (tester) async {
    await quiet(tester);
    for (var i = 0; i < 3; i++) {
      await pass(tester, const Duration(seconds: 60));
      beat();
      await tester.pump(const Duration(milliseconds: 1));
    }
    expect(channel.attempts, 1);
    await pass(tester, const Duration(seconds: 89));
    expect(channel.attempts, 1);
    await pass(tester, const Duration(seconds: 1));
    expect(connection(), ConnectionLifecycleState.reconnecting);
    await finish(tester);
  });

  testWidgets('chi torna sveglia la linea senza riaprirla', (tester) async {
    await quiet(tester);
    await pass(tester, const Duration(seconds: 55));
    await lifecycle(tester, AppLifecycleState.resumed);
    expect(asked(), <bool>[true, false]);
    expect(connection(), ConnectionLifecycleState.streaming);
    await pass(tester, lineAnswerWait * 2);
    expect(channel.attempts, 1);
    // Da qui vale di nuovo il limite di chi guarda.
    await pass(tester, const Duration(seconds: 20));
    expect(channel.attempts, 2);
    await finish(tester);
  });

  testWidgets('se nessuno risponde a chi torna, riapre dopo tre secondi', (
    tester,
  ) async {
    await quiet(tester);
    answers = false;
    await lifecycle(tester, AppLifecycleState.resumed);
    await pass(tester, const Duration(seconds: 2));
    expect(channel.attempts, 1);
    await pass(tester, const Duration(seconds: 1));
    expect(channel.attempts, 2);
    await finish(tester);
  });

  testWidgets('caduta la linea, la nuova torna a tacere da sé', (tester) async {
    await quiet(tester);
    channel.drop();
    await tester.pump(const Duration(milliseconds: 1));
    await pass(tester, const Duration(seconds: 1));
    expect(channel.attempts, 2);
    expect(asked(), <bool>[true], reason: 'prima il computer dice che sa farlo');
    say(false);
    await tester.pump(const Duration(milliseconds: 1));
    expect(asked(), <bool>[true, true]);
    await finish(tester);
  });

  testWidgets('chi guarda dal polso riceve tutto', (tester) async {
    await quiet(tester);
    final wrist = container.read(wristUntilProvider.notifier);
    wrist.note(clock + 45000);
    await tester.pump(const Duration(milliseconds: 1));
    expect(asked(), <bool>[true, false]);
    // Finché guarda, richiede: il silenzio si sposta in avanti.
    beat();
    await pass(tester, const Duration(seconds: 20));
    wrist.note(clock + 45000);
    beat();
    await pass(tester, const Duration(seconds: 24));
    beat();
    await pass(tester, const Duration(seconds: 20));
    expect(asked(), <bool>[true, false]);
    await pass(tester, const Duration(seconds: 1));
    expect(asked(), <bool>[true, false, true]);
    await finish(tester);
  });

  Future<bool Function()> rings(WidgetTester tester) async {
    var done = false;
    unawaited(
      tester.binding.defaultBinaryMessenger.handlePlatformMessage(
        LineAlarm.channel.name,
        LineAlarm.channel.codec.encodeMethodCall(const MethodCall('check')),
        (_) => done = true,
      ),
    );
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump(const Duration(milliseconds: 1));
    return () => done;
  }

  Future<bool> ring(WidgetTester tester) async => (await rings(tester))();

  /// Dal wifi alla rete mobile.
  Future<void> moves(WidgetTester tester) async {
    network.add('wifi');
    await tester.pump(const Duration(milliseconds: 1));
    network.add('mobile');
    await tester.pump(const Duration(milliseconds: 1));
  }

  testWidgets('la sveglia c\'è soltanto mentre si tace', (tester) async {
    await open(tester);
    expect(alarm, isEmpty);
    await lifecycle(tester, AppLifecycleState.paused);
    expect(alarm, <String>['start'], reason: 'anche prima dei trenta secondi');
    await pass(tester, quietAfter);
    expect(alarm, <String>['start']);
    await lifecycle(tester, AppLifecycleState.resumed);
    expect(alarm, <String>['start', 'stop']);
    await finish(tester);
  });

  testWidgets('la sveglia guarda se il computer risponde', (tester) async {
    await quiet(tester);
    expect(await ring(tester), isTrue);
    expect(asked(), <bool>[true, true]);
    expect(channel.attempts, 1);

    answers = false;
    expect(await ring(tester), isFalse, reason: 'si sta ancora aspettando');
    await pass(tester, lineAnswerWait);
    expect(channel.attempts, 2);
    expect(connection(), ConnectionLifecycleState.streaming);
    await finish(tester);
  });

  testWidgets('la sveglia non aspetta il prossimo tentativo', (tester) async {
    await quiet(tester);
    channel.failConnect = true;
    channel.drop();
    await tester.pump(const Duration(milliseconds: 1));
    for (final wait in <int>[1, 2, 4, 8]) {
      await pass(tester, Duration(seconds: wait));
    }
    final before = channel.attempts;
    channel.failConnect = false;
    expect(await ring(tester), isTrue);
    expect(channel.attempts, before + 1);
    expect(connection(), ConnectionLifecycleState.streaming);
    await finish(tester);
  });

  testWidgets('la rete che cambia in tasca tiene sveglio il telefono', (
    tester,
  ) async {
    await quiet(tester);
    expect(awake, isEmpty);
    await moves(tester);
    expect(awake, <int>[lineAttemptLimit.inMilliseconds]);
    await lifecycle(tester, AppLifecycleState.resumed);
    network.add('wifi');
    await tester.pump(const Duration(milliseconds: 1));
    expect(awake, hasLength(1), reason: 'chi guarda lo tiene sveglio da sé');
    await finish(tester);
  });

  testWidgets('la sveglia non aspetta che la rete si calmi', (tester) async {
    await quiet(tester);
    await moves(tester);
    expect(channel.attempts, 1);
    expect(await ring(tester), isTrue);
    expect(channel.attempts, 2);
    expect(connection(), ConnectionLifecycleState.streaming);
    await pass(tester, const Duration(seconds: 5));
    expect(channel.attempts, 2);
    await finish(tester);
  });

  testWidgets('la sveglia aspetta il tentativo in corso', (tester) async {
    await quiet(tester);
    channel.connectGate = Completer<void>();
    await moves(tester);
    await pass(tester, networkSettle);
    expect(channel.attempts, 2);
    await pass(tester, const Duration(seconds: 2));
    final done = await rings(tester);
    expect(done(), isFalse);
    expect(channel.attempts, 2);
    channel.connectGate!.complete();
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump(const Duration(milliseconds: 1));
    expect(connection(), ConnectionLifecycleState.streaming);
    expect(done(), isTrue);
    await finish(tester);
  });

  testWidgets('la sveglia aspetta anche che lo stream si apra', (tester) async {
    await quiet(tester);
    channel.holdSnapshot = true;
    await moves(tester);
    await pass(tester, networkSettle);
    final done = await rings(tester);
    expect(done(), isFalse);
    channel.releaseSnapshot();
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump(const Duration(milliseconds: 1));
    expect(done(), isTrue);
    await finish(tester);
  });

  testWidgets('un tentativo rimasto a metà nel sonno si rifà', (tester) async {
    await quiet(tester);
    channel.connectGate = Completer<void>();
    await moves(tester);
    await pass(tester, networkSettle);
    expect(channel.attempts, 2);
    // Il telefono dorme: passa il tempo, non i timer.
    clock += const Duration(minutes: 10).inMilliseconds;
    channel.connectGate = null;
    expect(await ring(tester), isTrue);
    expect(channel.attempts, 3);
    expect(connection(), ConnectionLifecycleState.streaming);
    await finish(tester);
  });

  testWidgets('una linea caduta prima dei trenta secondi la trova la sveglia', (
    tester,
  ) async {
    await open(tester);
    await lifecycle(tester, AppLifecycleState.paused);
    answers = false;
    expect(await ring(tester), isFalse);
    expect(asked(), <bool>[false]);
    await pass(tester, lineAnswerWait);
    expect(channel.attempts, 2);
    await finish(tester);
  });
}
