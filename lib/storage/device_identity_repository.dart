import 'dart:convert';
import 'dart:math';

import '../identity/device_identity.dart';
import '../identity/hub_record.dart';
import '../protocol/protocol_models.dart' show AwayPlace, HubAddress;
import '../identity/identity_exception.dart';
import 'secure_records.dart';

/// Stato dell'identità locale all'apertura.
sealed class DeviceIdentityState {
  const DeviceIdentityState();
}

/// Identità presente e valida.
final class DeviceIdentityReady extends DeviceIdentityState {
  const DeviceIdentityReady(this.identity);

  final DeviceIdentity identity;
}

/// Prima esecuzione: nessuna identità e nessuna associazione.
final class DeviceIdentityNotInitialized extends DeviceIdentityState {
  const DeviceIdentityNotInitialized();
}

/// Associazioni presenti ma identità mancante (ripristino o Keystore perso).
final class DeviceIdentityLost extends DeviceIdentityState {
  const DeviceIdentityLost(this.hubs);

  final HubsRegistry hubs;
}

/// Custodia e formati locali dell'identità.
///
/// L'apertura non scrive mai: un record corrotto o uno schema futuro
/// producono un errore tipizzato e nessuna cancellazione. La generazione
/// avviene solo quando non esistono associazioni, oppure dopo un azzeramento
/// esplicito.
final class DeviceIdentityRepository {
  DeviceIdentityRepository({
    required SecureRecords records,
    DateTime Function()? clock,
    Random? random,
  })  : _records = records,
        _clock = clock ?? DateTime.now,
        _random = random;

  static const String deviceRecordKey = 'totum.device.v1';
  static const String hubsRecordKey = 'totum.hubs.v1';

  final SecureRecords _records;
  final DateTime Function() _clock;
  final Random? _random;

  Future<DeviceIdentityState> open() async {
    final rawDevice = await _records.read(deviceRecordKey);
    final hubs = await readHubs();
    if (rawDevice == null) {
      return hubs.hubs.isEmpty
          ? const DeviceIdentityNotInitialized()
          : DeviceIdentityLost(hubs);
    }
    return DeviceIdentityReady(_decodeDevice(rawDevice));
  }

  /// Restituisce l'identità, creandola alla prima esecuzione.
  ///
  /// Con associazioni presenti e identità mancante lancia
  /// `IdentityErrorCode.identityLost` senza scrivere nulla.
  Future<DeviceIdentity> initialize() async {
    final state = await open();
    switch (state) {
      case DeviceIdentityReady(:final identity):
        return identity;
      case DeviceIdentityLost():
        throw const IdentityException(
          IdentityErrorCode.identityLost,
          'identità locale assente con associazioni presenti',
        );
      case DeviceIdentityNotInitialized():
        return _create();
    }
  }

  /// Rimuove le associazioni e crea una nuova identità.
  ///
  /// Va chiamata solo dopo una conferma esplicita: è l'unico percorso che
  /// cancella i pin degli hub. Con un'identità già valida non distrugge nulla.
  Future<DeviceIdentity> resetLostIdentity() async {
    final state = await open();
    if (state is DeviceIdentityReady) {
      return state.identity;
    }
    if (state is DeviceIdentityLost) {
      await _records.delete(hubsRecordKey);
    }
    return _create();
  }

  /// Rimuove i computer associati e conserva l'identità del telefono.
  ///
  /// Va chiamata soltanto dopo una conferma esplicita («Dimentica questo
  /// computer»): è l'unico percorso, con [resetLostIdentity] e
  /// [forgetHubsAndResetIdentity], che cancella le associazioni.
  Future<void> forgetHubs() => _records.delete(hubsRecordKey);

  /// Dimentica i computer associati e, con loro, l'identità del telefono:
  /// chiave P-256 e certificato nuovi, pronti per l'associazione successiva.
  ///
  /// È ciò che fa «Dimentica questo computer» (22 dicembre 2026): l'hub non
  /// accetta due voci con la stessa chiave pubblica, e un telefono che si
  /// ripresentava con la chiave di prima — la voce era rimasta attiva sul
  /// computer, perché dimenticare dal telefono non revoca nulla — faceva
  /// cadere il pairing senza una spiegazione. Con una chiave nuova la voce
  /// rimasta sul computer è semplicemente inutilizzabile; chi vuole toglierla
  /// la revoca da Totum → Connessioni.
  ///
  /// Prima si tolgono le associazioni e poi l'identità: in qualunque istante
  /// si interrompesse, la custodia non si troverebbe mai con computer
  /// associati e senza identità. Va chiamata soltanto dopo una conferma
  /// esplicita.
  Future<DeviceIdentity> forgetHubsAndResetIdentity() async {
    await _records.delete(hubsRecordKey);
    await _records.delete(deviceRecordKey);
    return _create();
  }

  Future<HubsRegistry> readHubs() async {
    final raw = await _records.read(hubsRecordKey);
    if (raw == null) return HubsRegistry.empty;
    final decoded = _decodeObject(raw, 'registro degli hub');
    return HubsRegistry.fromJson(decoded);
  }

  /// Scrive dove si trova il computer che questo telefono conosce come
  /// [controllerId] (AD-101). Vero se è cambiato qualcosa; un computer
  /// dimenticato intanto non torna.
  Future<bool> noteAddresses(
    String controllerId,
    List<HubAddress> found, {
    AwayPlace? away,
  }) async {
    if (found.isEmpty) return false;
    final before = (await readHubs()).hubs;
    final after = HubsRegistry(<HubRecord>[
      for (final hub in before)
        hub.controllerId == controllerId ? hub.foundAt(found, away: away) : hub,
    ]);
    final changed = jsonEncode(after.toJson()) !=
        jsonEncode(HubsRegistry(before).toJson());
    if (changed) await writeHubs(after);
    return changed;
  }

  Future<void> writeHubs(HubsRegistry registry) =>
      _records.write(hubsRecordKey, jsonEncode(registry.toJson()));

  Future<DeviceIdentity> _create() async {
    final identity = DeviceIdentity.generate(
      now: _clock(),
      random: _random,
    );
    await _records.write(
      deviceRecordKey,
      jsonEncode(identity.toJson()),
    );
    return identity;
  }

  DeviceIdentity _decodeDevice(String raw) {
    final decoded = _decodeObject(raw, 'identità del dispositivo');
    return DeviceIdentity.fromJson(decoded);
  }

  Map<String, Object?> _decodeObject(String raw, String what) {
    final Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException {
      throw IdentityException(
        IdentityErrorCode.malformedDocument,
        '$what: JSON non valido',
      );
    }
    if (decoded is! Map<String, dynamic>) {
      throw IdentityException(
        IdentityErrorCode.malformedDocument,
        '$what: oggetto atteso',
      );
    }
    return Map<String, Object?>.from(decoded);
  }
}
