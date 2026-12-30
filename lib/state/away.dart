// Il computer fuori casa (AD-106): la strada, e la prova che la persona può
// fare quando vuole.

import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../notifications/app_lifecycle.dart';
import '../storage/secure_records.dart';
import '../transport/away_road.dart';
import '../transport/channel_transport.dart';
import 'channel_binding.dart';
import 'network_changes.dart';

final awayRoadProvider = Provider<AwayRoad>((ref) {
  final road = AwayRoad(
    native: AwayNative.load(),
    keys: PlatformSecureRecords(),
    folder: _privateFolder,
    watched: () => isForeground(ref.read(appLifecycleProvider)),
    suspends: Platform.isIOS,
  );
  ref.onDispose(() => unawaited(road.rest()));
  return road;
});

/// Una cartella che soltanto l'app legge, fuori dalle copie di sicurezza.
Future<String?> _privateFolder() async {
  try {
    return await networkChannel.invokeMethod<String>('privateFolder');
  } on PlatformException {
    return null;
  } on MissingPluginException {
    return null;
  }
}

/// Ogni quanto, passando da fuori casa, si guarda se casa risponde.
const Duration homeLook = Duration(minutes: 1);

/// Se adesso il computer risponde da casa.
final homeAnswersProvider = Provider<Future<bool> Function()>(
  (ref) => () async {
    final binding = await ref.read(hubBindingProvider.future);
    if (binding == null) return false;
    return ChannelTransport(
      record: binding.record,
      identity: binding.identity,
    ).homeAnswers();
  },
);

/// Com'è andata la prova.
sealed class AwayTrial {
  const AwayTrial();
}

final class AwayWorks extends AwayTrial {
  const AwayWorks(this.took);

  final Duration took;
}

final class AwayFails extends AwayTrial {
  const AwayFails(this.why);

  final AwayState why;
}

/// Cerca il computer soltanto fuori casa, si fa riconoscere e chiude: non
/// tocca il collegamento aperto, e non manda altro.
final awayTrialProvider = Provider<Future<AwayTrial> Function()>(
  (ref) => () async {
    final road = ref.read(awayRoadProvider);
    final binding = await ref.read(hubBindingProvider.future);
    if (binding == null || binding.record.away == null) {
      return const AwayFails(AwayState.missing);
    }
    final probe = ChannelTransport(
      record: binding.record,
      identity: binding.identity,
      away: road,
      awayOnly: true,
    );
    final watch = Stopwatch()..start();
    try {
      await probe.connect();
      return AwayWorks(watch.elapsed);
    } on Object {
      return AwayFails(road.why);
    } finally {
      await probe.close();
      final inUse =
          road.state.value == AwayState.connected ||
          road.state.value == AwayState.trying;
      if (!inUse) unawaited(road.rest());
    }
  },
);
