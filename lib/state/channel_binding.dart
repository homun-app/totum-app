import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../identity/device_identity.dart';
import '../identity/hub_record.dart';
import '../storage/device_identity_repository.dart';
import '../storage/secure_records.dart';

/// Associazione e identità pronte per aprire il canale TLS (C2).
final class ChannelBinding {
  const ChannelBinding({required this.record, required this.identity});

  final HubRecord record;
  final DeviceIdentity identity;
}

/// Custodia locale condivisa da pairing e canale.
final channelRepositoryProvider = Provider<DeviceIdentityRepository>((ref) {
  return DeviceIdentityRepository(records: PlatformSecureRecords());
});

/// Primo hub associato da QR, oppure `null` se non esiste un'associazione
/// collegabile (prima esecuzione, identità persa, custodia illeggibile o
/// record del percorso manuale, che in C2 non ha il pin e quindi non ha canale).
final hubBindingProvider = FutureProvider<ChannelBinding?>((ref) async {
  final repository = ref.watch(channelRepositoryProvider);
  try {
    final state = await repository.open();
    if (state is! DeviceIdentityReady) return null;
    final hubs = await repository.readHubs();
    if (hubs.hubs.isEmpty) return null;
    final record = hubs.hubs.first;
    if (record.certificateSha256 == null) return null;
    return ChannelBinding(record: record, identity: state.identity);
  } on Object {
    return null;
  }
});

/// Custodia locale rispetto ai computer associati, letta senza toccare nulla.
sealed class Custody {
  const Custody();
}

/// La custodia non si è potuta leggere (plugin assente, dati illeggibili):
/// non si sa nulla e non si cancella nulla.
final class CustodyUnknown extends Custody {
  const CustodyUnknown();
}

/// Nessun computer associato: prima esecuzione, o associazione rimossa.
final class CustodyEmpty extends Custody {
  const CustodyEmpty();
}

/// Un computer associato e identità del telefono pronte. [channelReady] è
/// falso per il record del percorso manuale, che non porta il pin del canale.
final class CustodyPaired extends Custody {
  const CustodyPaired({required this.hub, required this.channelReady});

  final HubRecord hub;
  final bool channelReady;
}

/// Computer associati ma identità del telefono mancante (ripristino o
/// Keystore cancellato): le associazioni restano finché non si azzera.
final class CustodyIdentityLost extends Custody {
  const CustodyIdentityLost({required this.hubs});

  final List<HubRecord> hubs;
}

/// Custodia locale: nome e impronta del computer associato, oppure lo stato
/// di prima esecuzione o di identità persa. Si rilegge dopo un pairing, dopo
/// una rimozione esplicita e quando torna l'identità.
final custodyProvider = FutureProvider<Custody>((ref) async {
  final repository = ref.watch(channelRepositoryProvider);
  try {
    final state = await repository.open();
    switch (state) {
      case DeviceIdentityNotInitialized():
        return const CustodyEmpty();
      case DeviceIdentityLost(:final hubs):
        return CustodyIdentityLost(hubs: hubs.hubs);
      case DeviceIdentityReady():
        final hubs = await repository.readHubs();
        if (hubs.hubs.isEmpty) return const CustodyEmpty();
        final hub = hubs.hubs.first;
        return CustodyPaired(
          hub: hub,
          channelReady: hub.certificateSha256 != null,
        );
    }
  } on Object {
    return const CustodyUnknown();
  }
});
