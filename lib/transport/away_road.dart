// La strada fuori casa, attraverso il ponte scelto sul computer (AD-106): il
// componente nativo apre un socket locale, e da lì passa lo stesso canale di
// casa, con lo stesso certificato. Si accende soltanto quando casa non risponde, e si spegne
// appena casa torna: da spenta non consuma nulla.

import 'dart:async';
import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'dart:isolate';

import 'package:flutter/foundation.dart';

import '../protocol/protocol_models.dart' show AwayPlace;
import '../storage/secure_records.dart';

/// Com'è adesso la strada fuori casa.
enum AwayState {
  /// Spenta: a casa, o mai servita.
  off,

  /// Cerca il computer.
  trying,

  /// Il canale passa da qui.
  connected,

  /// Il ponte non si raggiunge da questa rete.
  unreachable,

  /// Il ponte non riconosce il permesso di questo telefono.
  refused,

  /// Il ponte c'è, il computer no.
  missing,
}

/// Il componente nativo (`crates/totum-tunnel` del daemon, `src/ffi.rs`).
abstract interface class AwayNative {
  static const int idle = 0;
  static const int unreachable = 4;
  static const int missing = 5;
  static const int refused = 6;

  /// Il componente di questo telefono, o `null` dove non c'è: nelle prove, e in
  /// un'app costruita senza.
  static AwayNative? load() {
    if (!Platform.isAndroid && !Platform.isIOS) return null;
    try {
      final library = _library();
      return library.providesSymbol('totum_tunnel_open')
          ? const _Library()
          : null;
    } on Object {
      return null;
    }
  }

  /// Segreto e parte pubblica, 64 esadecimali ciascuno.
  Future<String> newKey();

  /// Apre il socket; zero se è riuscito.
  Future<int> open(String config);
  Future<void> close();
  void networkChanged();
  int stage();
}

DynamicLibrary _library() => DynamicLibrary.open(
  Platform.isIOS
      ? 'TotumTunnel.framework/TotumTunnel'
      : 'libtotum_tunnel.so',
);

/// Le chiamate che possono durare stanno in un isolate loro: lo schermo non le
/// aspetta. Lo stato del componente è del processo, uguale per tutti.
final class _Library implements AwayNative {
  const _Library();

  @override
  Future<String> newKey() => Isolate.run(() {
    final library = _library();
    final memory = _Memory(library);
    final out = memory.take(128);
    try {
      library.lookupFunction<
        Void Function(Pointer<Uint8>),
        void Function(Pointer<Uint8>)
      >('totum_tunnel_new_key')(out);
      return ascii.decode(out.asTypedList(128).toList());
    } finally {
      memory.wipe(out, 128);
    }
  });

  @override
  Future<int> open(String config) => Isolate.run(() {
    final library = _library();
    final memory = _Memory(library);
    final bytes = utf8.encode(config);
    final text = memory.take(bytes.length + 1);
    try {
      text.asTypedList(bytes.length + 1)
        ..setAll(0, bytes)
        ..[bytes.length] = 0;
      return library.lookupFunction<
        Int32 Function(Pointer<Uint8>),
        int Function(Pointer<Uint8>)
      >('totum_tunnel_open')(text);
    } finally {
      memory.wipe(text, bytes.length + 1);
    }
  });

  @override
  Future<void> close() => Isolate.run(
    () => _library().lookupFunction<Void Function(), void Function()>(
      'totum_tunnel_close',
    )(),
  );

  @override
  void networkChanged() =>
      _library().lookupFunction<Void Function(), void Function()>(
        'totum_tunnel_network_changed',
      )();

  @override
  int stage() => _library().lookupFunction<Int32 Function(), int Function()>(
    'totum_tunnel_stage',
  )();
}

/// La memoria della libreria C, che ogni processo ha già.
final class _Memory {
  _Memory(DynamicLibrary _)
    : _malloc = DynamicLibrary.process()
          .lookupFunction<
            Pointer<Uint8> Function(Size),
            Pointer<Uint8> Function(int)
          >('malloc'),
      _free = DynamicLibrary.process()
          .lookupFunction<
            Void Function(Pointer<Uint8>),
            void Function(Pointer<Uint8>)
          >('free');

  final Pointer<Uint8> Function(int) _malloc;
  final void Function(Pointer<Uint8>) _free;

  Pointer<Uint8> take(int size) {
    final at = _malloc(size);
    if (at == nullptr) throw const OutOfMemoryError();
    return at;
  }

  /// La rende dopo averla azzerata: ci passano dei segreti.
  void wipe(Pointer<Uint8> at, int size) {
    at.asTypedList(size).fillRange(0, size, 0);
    _free(at);
  }
}

final class AwayRoad {
  AwayRoad({
    required AwayNative? native,
    required SecureRecords keys,
    required Future<String?> Function() folder,
    DateTime Function()? clock,
    bool Function()? watched,
    bool suspends = false,
  }) : _native = native,
       _watched = watched ?? (() => false),
       _suspends = suspends,
       _clock = clock ?? DateTime.now,
       _keys = keys,
       _folder = folder;

  /// La chiave con cui il telefono si presenta al ponte e al computer.
  static const String keyRecord = 'totum.away.v1';

  /// Quanto si aspetta prima di cercare ancora fuori casa un computer che non
  /// c'era: ogni ricerca costa dati e batteria, e può essere spento per ore.
  static const List<Duration> pauses = <Duration>[
    Duration(seconds: 15),
    Duration(minutes: 1),
    Duration(minutes: 3),
    Duration(minutes: 10),
  ];

  final AwayNative? _native;
  final DateTime Function() _clock;

  /// Vero se la persona guarda lo schermo: allora vale la pausa più corta.
  final bool Function() _watched;

  /// Vero dove il telefono sospende l'app appena la persona la lascia (iOS).
  final bool _suspends;
  final SecureRecords _keys;
  final Future<String?> Function() _folder;

  final ValueNotifier<AwayState> state = ValueNotifier<AwayState>(
    AwayState.off,
  );

  /// Con quale strada è aperto il socket, e dove.
  (AwayPlace, String)? _open;

  /// Le ricerche andate a vuoto di fila, e quando è finita l'ultima.
  int _misses = 0;
  DateTime? _missedAt;

  /// Le aperture e le chiusure, una alla volta.
  Future<void> _turn = Future<void>.value();
  Future<String>? _key;

  bool get available => _native != null;

  /// La parte pubblica da dare al computer, a casa; `null` se questo telefono
  /// non ha il componente o la custodia non si legge.
  Future<String?> publicKey() async {
    if (_native == null) return null;
    try {
      return (await _pair()).substring(64);
    } on Object {
      return null;
    }
  }

  Future<String> _pair() => _key ??= _read().onError((Object error, trace) {
    _key = null;
    return Future<String>.error(error, trace);
  });

  Future<String> _read() async {
    final kept = await _keys.read(keyRecord);
    if (kept != null && RegExp(r'^[0-9a-f]{128}$').hasMatch(kept)) return kept;
    final made = await _native!.newKey();
    await _keys.write(keyRecord, made);
    return made;
  }

  /// Un collegamento lungo [place]. Il componente cerca il computer mentre chi
  /// chiama saluta: qui torna subito. Un permesso nuovo riapre.
  Future<Socket> enter(AwayPlace place) async {
    final path = await _alone(() async {
      final open = _open;
      if (open != null && open.$1 == place) return open.$2;
      final folder = await _folder();
      if (folder == null) throw const FileSystemException('cartella assente');
      final socket = '$folder/s';
      final outcome = await _native!.open(
        jsonEncode(<String, Object?>{
          'secret': (await _pair()).substring(0, 64),
          'computer': place.computer,
          'bridge': <String, Object?>{
            'url': place.bridge,
            if (place.print != null) 'print': place.print,
          },
          'permit': place.permit,
          'socket': socket,
        }),
      );
      if (outcome != 0) throw StateError('componente non aperto: $outcome');
      _open = (place, socket);
      return socket;
    });
    return Socket.connect(
      InternetAddress(path, type: InternetAddressType.unix),
      0,
    );
  }

  /// Vero se è ora di cercare.
  bool get due {
    final missed = _missedAt;
    if (missed == null) return true;
    final pause = _watched()
        ? pauses.first
        : pauses[(_misses - 1).clamp(0, pauses.length - 1)];
    return _clock().difference(missed) >= pause;
  }

  /// La persona guarda, o la rete è cambiata: si cerca subito.
  void eager() {
    _misses = 0;
    _missedAt = null;
  }

  void trying() => state.value = AwayState.trying;

  /// Il computer giusto ha risposto da qui.
  void reached() {
    eager();
    state.value = AwayState.connected;
  }

  /// Da qui non è andata.
  void failed() {
    _missedAt = _clock();
    _misses++;
    state.value = why;
  }

  /// Perché l'ultima ricerca non è andata.
  AwayState get why => switch (_native?.stage()) {
    AwayNative.unreachable => AwayState.unreachable,
    AwayNative.refused => AwayState.refused,
    _ => AwayState.missing,
  };

  /// La rete del telefono è cambiata: i collegamenti di prima sono morti.
  void networkChanged() {
    eager();
    if (_open != null) _native?.networkChanged();
  }

  /// La persona è tornata. Se nel frattempo il telefono aveva sospeso l'app, i
  /// collegamenti del componente possono essere morti senza che lui lo sappia:
  /// il prossimo passaggio lo riapre da capo.
  Future<void> woke() => _alone(() async {
    if (!_suspends || _open == null) return;
    _open = null;
    await _native?.close();
  });

  /// Non serve più: si spegne.
  Future<void> rest() {
    state.value = AwayState.off;
    return _alone(() async {
      if (_open == null) return;
      _open = null;
      await _native?.close();
    });
  }

  /// Il computer è stato dimenticato: la chiave non serve a nessun altro.
  Future<void> forget() async {
    if (_native == null) return;
    await rest();
    _key = null;
    await _keys.delete(keyRecord);
  }

  Future<T> _alone<T>(Future<T> Function() work) {
    final done = _turn.then((_) => work());
    _turn = done.then((_) {}, onError: (Object _) {});
    return done;
  }
}
