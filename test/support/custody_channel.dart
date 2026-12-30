import 'package:totum_flutter/identity/hub_record.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/storage/device_identity_repository.dart';
import 'package:totum_flutter/transport/channel_transport.dart';
import 'package:totum_flutter/transport/fixture_transport.dart';
import 'package:totum_flutter/transport/totum_transport.dart';

/// Il canale come lo vede il telefono nelle prove che passano
/// dall'associazione alla lista: si collega finché la custodia ha un computer
/// con il pin, e rilegge associazione e identità a ogni collegamento, come fa
/// il trasporto di produzione (`hubBindingProvider`). Dietro c'è l'hub
/// sintetico (`FixtureTransport`).
final class CustodyChannel
    implements TotumTransport, ChannelGrantSource, ChannelControllerIdentity {
  CustodyChannel(
    this.repository, {
    this.journal,
    this.grants = ControllerGrantConfig.localTest,
  });

  final DeviceIdentityRepository repository;

  /// Il giornale dell'hub sintetico; senza, quello di default (quattro
  /// sessioni, con una richiesta in approvazione).
  final List<ProtocolMessage>? journal;

  @override
  final ControllerGrantConfig grants;

  FixtureTransport? _inner;
  HubRecord? _record;

  /// Collegamenti riusciti finora.
  int connects = 0;

  /// Quanti prossimi collegamenti falliscono come se il computer non
  /// rispondesse: per provare il primo contatto che non riesce.
  int failNext = 0;

  @override
  bool get isConnected => _inner?.isConnected ?? false;

  @override
  int get grantRevision => 1;

  @override
  String get hubName => _record?.name ?? '';

  @override
  String? get controllerId => _record?.controllerId;

  @override
  Future<void> connect() async {
    if (failNext > 0) {
      failNext -= 1;
      throw const ChannelTransportException(
        ChannelCloseReason.connectionFailed,
        'il computer non risponde',
      );
    }
    final state = await repository.open();
    final hubs = await repository.readHubs();
    if (state is! DeviceIdentityReady || hubs.hubs.isEmpty) {
      throw const ChannelTransportException(
        ChannelCloseReason.unconfigured,
        'nessun hub associato',
      );
    }
    _record = hubs.hubs.first;
    _inner = FixtureTransport(initialJournal: journal, grants: grants);
    await _inner!.connect();
    connects += 1;
  }

  @override
  Future<void> send(Map<String, Object?> document) => _inner!.send(document);

  @override
  Future<Map<String, Object?>?> receive() => _inner!.receive();

  @override
  Future<void> close() async {
    await _inner?.close();
    _inner = null;
  }
}
