import 'dart:async';

import 'channel_transport.dart';
import 'controller_grants.dart';
import 'totum_transport.dart';

/// Trasporto di produzione che risolve il canale solo al momento del
/// collegamento: senza hub associato la connessione fallisce con `unconfigured`
/// e lo store mostra lo stato vuoto invece di sessioni finte.
///
/// Ogni riconnessione rilegge associazione e identità dalla custodia, così un
/// nuovo pairing viene raccolto senza riavviare l'app.
final class BoundChannelTransport
    implements
        TotumTransport,
        ChannelGrantSource,
        ChannelControllerIdentity,
        ChannelGrantsReader {
  BoundChannelTransport(this._resolve);

  final Future<ChannelTransport?> Function() _resolve;
  ChannelTransport? _inner;
  bool _bindingMissing = false;

  /// Ultimo identificativo del controller risolto: sopravvive alla chiusura
  /// del canale, perché è l'identità del telefono e non dello stream.
  String? _controllerId;

  /// Vero se l'ultima risoluzione non ha trovato alcun hub associato.
  bool get bindingMissing => _bindingMissing;

  @override
  bool get isConnected => _inner?.isConnected ?? false;

  @override
  Future<void> connect() async {
    if (_inner?.isConnected ?? false) return;
    final inner = _inner ?? await _resolve();
    if (inner == null) {
      _bindingMissing = true;
      throw const ChannelTransportException(
        ChannelCloseReason.unconfigured,
        'nessun hub associato',
      );
    }
    _bindingMissing = false;
    _controllerId = inner.controllerId;
    _inner = inner;
    await inner.connect();
  }

  @override
  Future<void> send(Map<String, Object?> document) async {
    final inner = _inner;
    if (inner == null) {
      throw const NotConnectedException();
    }
    await inner.send(document);
  }

  @override
  Future<Map<String, Object?>?> receive() async {
    final inner = _inner;
    if (inner == null) {
      throw const NotConnectedException();
    }
    return inner.receive();
  }

  @override
  Future<void> close() async {
    final inner = _inner;
    _inner = null;
    await inner?.close();
  }

  @override
  ControllerGrantConfig get grants =>
      _inner?.grants ?? ControllerGrantConfig.none;

  @override
  int get grantRevision => _inner?.grantRevision ?? 0;

  @override
  String get hubName => _inner?.hubName ?? '';

  @override
  String? get controllerId => _controllerId;

  /// I grant che l'hub darebbe adesso a questo telefono, letti da un secondo
  /// collegamento che si ferma alla prima consegna: lo stream aperto non si
  /// tocca, e l'hub non chiude nulla finché le destinazioni sono le stesse
  /// (`Hub::sync_controller` chiude gli stream solo quando cambiano).
  @override
  Future<ControllerGrantConfig?> readCurrentGrants() async {
    final ChannelTransport probe;
    try {
      final resolved = await _resolve();
      if (resolved == null) return null;
      probe = resolved;
    } on Object {
      return null;
    }
    try {
      await probe.connect();
      return probe.grants;
    } on Object {
      // Il computer non ha risposto, o ha rifiutato: la connessione viva lo
      // dirà da sé con i suoi mezzi (revoca, chiusura).
      return null;
    } finally {
      unawaited(probe.close());
    }
  }

  @override
  String toString() => 'BoundChannelTransport(bound: ${_inner != null}, '
      'connected: $isConnected)';
}
