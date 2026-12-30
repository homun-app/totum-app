import '../protocol/protocol_models.dart' show AwayPlace, HubAddress;
import 'identity_exception.dart';
import 'validation.dart';

/// Associazione con un hub, fissata al pairing riuscito.
///
/// La chiave del record è [hubPublicKey]: una nuova identità dell'hub è una
/// voce nuova e un nuovo pairing (ADR-034).
final class HubRecord {
  const HubRecord({
    required this.hubPublicKey,
    required this.name,
    required this.addresses,
    required this.controllerId,
    required this.pairingId,
    required this.pairedAtMs,
    this.certificateSha256,
    this.vpnAddresses = const <String>[],
    this.away,
  });

  /// Quanti indirizzi si ricordano.
  static const int maxAddresses = 8;

  static const Set<String> _fields = {
    'hubPublicKey',
    'certificateSha256',
    'name',
    'addresses',
    'vpnAddresses',
    'away',
    'controllerId',
    'pairingId',
    'pairedAtMs',
  };

  final String hubPublicKey;
  final String? certificateSha256;
  final String name;
  final List<String> addresses;

  /// Quelli fra [addresses] che sono di una VPN (AD-101).
  final List<String> vpnAddresses;

  /// Come arrivarci da fuori casa (AD-106); `null` se sul computer non è stato
  /// scelto nessun ponte.
  final AwayPlace? away;
  final String controllerId;
  final String pairingId;
  final int pairedAtMs;

  /// La stessa associazione, con gli indirizzi che il computer dice di avere
  /// adesso. Quelli di casa di prima restano in coda, i più recenti davanti:
  /// chi torna in una rete già vista lo ritrova. Quelli di una VPN no: se il
  /// computer non li dice più, la persona l'ha tolta.
  HubRecord foundAt(List<HubAddress> found, {AwayPlace? away}) {
    final told = <String>[for (final entry in found) entry.address];
    final before = addresses.where(
      (address) => !told.contains(address) && !vpnAddresses.contains(address),
    );
    return HubRecord(
      hubPublicKey: hubPublicKey,
      certificateSha256: certificateSha256,
      name: name,
      addresses: List.unmodifiable(
        <String>[...told, ...before].take(maxAddresses),
      ),
      vpnAddresses: List.unmodifiable(<String>[
        for (final entry in found)
          if (entry.vpn) entry.address,
      ]),
      away: away,
      controllerId: controllerId,
      pairingId: pairingId,
      pairedAtMs: pairedAtMs,
    );
  }

  Map<String, Object?> toJson() => {
        'hubPublicKey': hubPublicKey,
        if (certificateSha256 != null) 'certificateSha256': certificateSha256,
        'name': name,
        'addresses': addresses,
        if (vpnAddresses.isNotEmpty) 'vpnAddresses': vpnAddresses,
        if (away != null) 'away': away!.toJson(),
        'controllerId': controllerId,
        'pairingId': pairingId,
        'pairedAtMs': pairedAtMs,
      };

  static HubRecord fromJson(Map<String, Object?> json) {
    expectOnlyKeys(json, _fields);
    final hubPublicKey = requireString(json, 'hubPublicKey');
    if (!isCompressedPublicKey(hubPublicKey)) {
      throw const IdentityException(
        IdentityErrorCode.invalidValue,
        'campo hubPublicKey: punto compresso non valido',
      );
    }
    final certificateSha256 = json.containsKey('certificateSha256')
        ? requireString(json, 'certificateSha256')
        : null;
    if (certificateSha256 != null && !isLowerHex(certificateSha256, 64)) {
      throw const IdentityException(
        IdentityErrorCode.invalidValue,
        'campo certificateSha256: impronta non valida',
      );
    }
    final name = requireString(json, 'name');
    if (!isValidDisplayName(name)) {
      throw const IdentityException(
        IdentityErrorCode.invalidValue,
        'campo name: nome non stampabile',
      );
    }
    final rawAddresses = requireList(json, 'addresses');
    if (rawAddresses.isEmpty) {
      throw const IdentityException(
        IdentityErrorCode.invalidValue,
        'campo addresses: elenco vuoto',
      );
    }
    final addresses = <String>[];
    for (final entry in rawAddresses) {
      if (entry is! String || entry.isEmpty || entry.length > 255) {
        throw const IdentityException(
          IdentityErrorCode.invalidValue,
          'campo addresses: indirizzo non valido',
        );
      }
      if (RegExp(r'[\u0000-\u001f\u007f-\u009f]').hasMatch(entry)) {
        throw const IdentityException(
          IdentityErrorCode.invalidValue,
          'campo addresses: indirizzo con caratteri di controllo',
        );
      }
      addresses.add(entry);
    }
    final vpnAddresses = <String>[
      if (json.containsKey('vpnAddresses'))
        for (final entry in requireList(json, 'vpnAddresses'))
          if (entry is String && addresses.contains(entry))
            entry
          else
            throw const IdentityException(
              IdentityErrorCode.invalidValue,
              'campo vpnAddresses: indirizzo non in elenco',
            ),
    ];
    final AwayPlace? away;
    try {
      away = json.containsKey('away') ? AwayPlace.fromJson(json['away']) : null;
    } on Object {
      throw const IdentityException(
        IdentityErrorCode.invalidValue,
        'campo away: strada non valida',
      );
    }
    final controllerId = requireString(json, 'controllerId');
    if (!isLowerHex(controllerId, 32)) {
      throw const IdentityException(
        IdentityErrorCode.invalidValue,
        'campo controllerId: identificativo non valido',
      );
    }
    final pairingId = requireString(json, 'pairingId');
    if (!isLowerHex(pairingId, 32)) {
      throw const IdentityException(
        IdentityErrorCode.invalidValue,
        'campo pairingId: identificativo non valido',
      );
    }
    final pairedAtMs = requireInt(json, 'pairedAtMs');
    if (pairedAtMs <= 0) {
      throw const IdentityException(
        IdentityErrorCode.invalidValue,
        'campo pairedAtMs: istante non valido',
      );
    }
    return HubRecord(
      hubPublicKey: hubPublicKey,
      certificateSha256: certificateSha256,
      name: name,
      addresses: List.unmodifiable(addresses),
      vpnAddresses: List.unmodifiable(vpnAddresses),
      away: away,
      controllerId: controllerId,
      pairingId: pairingId,
      pairedAtMs: pairedAtMs,
    );
  }
}

/// Elenco versionato degli hub associati.
final class HubsRegistry {
  const HubsRegistry(this.hubs);

  static const int schemaVersion = 1;
  static const Set<String> _fields = {'schemaVersion', 'hubs'};

  final List<HubRecord> hubs;

  static const HubsRegistry empty = HubsRegistry(<HubRecord>[]);

  Map<String, Object?> toJson() => {
        'schemaVersion': schemaVersion,
        'hubs': [for (final hub in hubs) hub.toJson()],
      };

  static HubsRegistry fromJson(Map<String, Object?> json) {
    expectOnlyKeys(json, _fields);
    requireSchemaVersion(json);
    final hubs = <HubRecord>[];
    final keys = <String>{};
    for (final entry in requireList(json, 'hubs')) {
      final record = HubRecord.fromJson(requireObject(entry, 'hubs'));
      if (!keys.add(record.hubPublicKey)) {
        throw const IdentityException(
          IdentityErrorCode.invalidValue,
          'hub duplicato',
        );
      }
      hubs.add(record);
    }
    return HubsRegistry(List.unmodifiable(hubs));
  }
}
