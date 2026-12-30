import 'package:totum_flutter/transport/channel_transport.dart';
import 'package:totum_flutter/transport/fixture_transport.dart';
import 'package:totum_flutter/transport/totum_transport.dart';

/// L'hub sintetico visto come il canale reale ai fini dello store (C4):
/// espone i grant del `welcome` e l'identificativo del controller, così il
/// gate biometrico vale come in produzione e i suggerimenti nominano
/// l'identificativo vero. Il framing, il journal e gli cursori restano quelli
/// di [FixtureTransport].
final class FixtureChannel
    implements
        TotumTransport,
        ChannelGrantSource,
        ChannelControllerIdentity,
        SyntheticRequestSource {
  FixtureChannel(
    this.inner, {
    this.hubName = 'Mac di casa',
    this.controllerId = '00112233445566778899aabbccddeeff',
  });

  final FixtureTransport inner;

  @override
  bool pushSyntheticApprovalRequest() =>
      inner.pushSyntheticApprovalRequest();

  @override
  final String hubName;

  @override
  final String? controllerId;

  @override
  ControllerGrantConfig get grants => inner.grants;

  @override
  int get grantRevision => 1;

  @override
  bool get isConnected => inner.isConnected;

  @override
  Future<void> connect() => inner.connect();

  @override
  Future<void> close() => inner.close();

  @override
  Future<Map<String, Object?>?> receive() => inner.receive();

  @override
  Future<void> send(Map<String, Object?> document) => inner.send(document);
}
