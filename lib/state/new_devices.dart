// Chi altro può comandare gli agenti (AD-098).
//
// Il computer manda l'elenco dei dispositivi associati a ogni collegamento e a
// ogni cambiamento. Uno che questo telefono non aveva mai visto si annuncia, e
// resta detto finché la persona non risponde: se non è stata lei, qualcuno può
// approvare comandi al suo posto.

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../identity/validation.dart';
import '../protocol/protocol_models.dart';
import '../storage/secure_records.dart';

/// Chiave del record nella custodia.
const String knownDevicesRecordKey = 'totum.devices.v1';

/// I dispositivi già visti, per identificativo: nessun nome. [own] è come il
/// computer conosce questo telefono: se cambia, l'associazione è un'altra e si
/// ricomincia da ciò che c'è.
typedef KnownDevices = ({String own, Set<String> ids});

/// Custodia dei dispositivi già visti. In prova un finto.
abstract interface class KnownDevicesStore {
  /// Non lancia mai: un record illeggibile vale come assente.
  Future<KnownDevices?> load();

  Future<void> save(KnownDevices known);
}

final knownDevicesStoreProvider = Provider<KnownDevicesStore>(
  (ref) => CustodyKnownDevicesStore(),
);

final class CustodyKnownDevicesStore implements KnownDevicesStore {
  CustodyKnownDevicesStore({SecureRecords? records})
    : _records = records ?? PlatformSecureRecords();

  final SecureRecords _records;

  @override
  Future<KnownDevices?> load() async {
    try {
      final raw = await _records.read(knownDevicesRecordKey);
      if (raw == null) return null;
      final record = Map<String, Object?>.from(jsonDecode(raw) as Map);
      expectOnlyKeys(record, const <String>{'schemaVersion', 'own', 'ids'});
      requireSchemaVersion(record);
      return (
        own: record['own']! as String,
        ids: Set<String>.from(record['ids']! as List),
      );
    } on Object {
      return null;
    }
  }

  @override
  Future<void> save(KnownDevices known) => _records.write(
        knownDevicesRecordKey,
        jsonEncode(<String, Object?>{
          'schemaVersion': 1,
          'own': known.own,
          'ids': known.ids.toList(),
        }),
      );
}

/// I dispositivi mai visti prima, in attesa che la persona risponda.
final newDevicesProvider =
    NotifierProvider<NewDevicesNotifier, List<AssociatedDevice>>(
  NewDevicesNotifier.new,
);

final class NewDevicesNotifier extends Notifier<List<AssociatedDevice>> {
  KnownDevices? _known;
  List<AssociatedDevice> _latest = const <AssociatedDevice>[];
  Future<void> _queue = Future<void>.value();

  @override
  List<AssociatedDevice> build() => const <AssociatedDevice>[];

  /// Lo stesso elenco, mandato a ogni collegamento, non è una novità.
  @override
  bool updateShouldNotify(
    List<AssociatedDevice> previous,
    List<AssociatedDevice> next,
  ) =>
      !listEquals(previous, next);

  /// Il computer ha mandato l'elenco. [own] è questo telefono.
  void note(List<AssociatedDevice> devices, {required String own}) {
    _queue = _queue.then((_) => _note(devices, own));
  }

  Future<void> _note(List<AssociatedDevice> devices, String own) async {
    if (!ref.mounted) return;
    final known = _known ??= await ref.read(knownDevicesStoreProvider).load();
    if (!ref.mounted) return;
    _latest = devices;
    if (known == null || known.own != own) {
      // La prima volta con questo computer: chi c'è già non è una novità.
      _remember((own: own, ids: _ids(devices)));
      return;
    }
    state = <AssociatedDevice>[
      for (final device in devices)
        if (device.id != own && !known.ids.contains(device.id)) device,
    ];
  }

  /// «Sono io»: la persona ha riconosciuto ciò che ha davanti.
  void recognize() {
    final known = _known;
    if (known == null) return;
    _remember((own: known.own, ids: {...known.ids, ..._ids(_latest)}));
  }

  void _remember(KnownDevices known) {
    _known = known;
    state = const <AssociatedDevice>[];
    unawaited(
      ref
          .read(knownDevicesStoreProvider)
          .save(known)
          .catchError((Object _) {}),
    );
  }

  static Set<String> _ids(List<AssociatedDevice> devices) =>
      <String>{for (final device in devices) device.id};
}
