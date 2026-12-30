import 'dart:async';
import 'dart:math';

import '../identity/device_identity.dart';
import '../identity/hub_record.dart';
import '../identity/validation.dart';
import '../storage/device_identity_repository.dart';
import 'controller_name.dart';
import 'flow.dart';
import 'pairing_exception.dart';
import 'pairing_link.dart';
import 'pairing_runner.dart';
import 'payload.dart';
import 'qr_record.dart';
import 'spake2plus.dart';

/// Nome dell'hub nel percorso manuale, finché il computer non dice il suo.
const String manualPairingHubName = 'Computer';

/// Come il coordinatore chiede il nome del telefono; senza, il telefono non ne
/// ha dichiarato uno e vale [fallbackControllerName].
typedef DeviceNameReader = Future<String?> Function();

/// Conduce una cerimonia di pairing e persiste l'associazione sola dopo un
/// esito verificato.
///
/// Con il percorso QR apre i collegamenti nel loro ordine e avvia la
/// cerimonia sul primo riuscito; il percorso manuale usa l'unico indirizzo
/// digitato. La forma `toString` non espone materiale della cerimonia.
///
/// Il controller si annuncia col nome del telefono ([deviceName], ripulito da
/// `controllerDisplayName`): è quello che la conferma sul computer mostra e
/// che resta nel registro dell'hub, dove l'amministrazione locale lo cambia.
final class PairingCoordinator {
  PairingCoordinator({
    required DeviceIdentityRepository repository,
    required PairingLinkFactory linkFactory,
    required int Function() clock,
    Random? random,
    DeviceNameReader? deviceName,
    Duration deviceNameTimeout = defaultDeviceNameTimeout,
  })  : _repository = repository,
        _linkFactory = linkFactory,
        _clock = clock,
        _random = random,
        _deviceName = deviceName,
        _deviceNameTimeout = deviceNameTimeout;

  /// Attesa massima per il nome del telefono: la cerimonia ha una finestra di
  /// 120 secondi e non deve restare ferma su un telefono che non risponde.
  static const Duration defaultDeviceNameTimeout = Duration(seconds: 2);

  final DeviceIdentityRepository _repository;
  final PairingLinkFactory _linkFactory;
  final int Function() _clock;
  final Random? _random;

  /// Da dove viene il nome del telefono, letto a ogni avvio di una cerimonia.
  final DeviceNameReader? _deviceName;

  /// Quanto si attende il nome prima di fare a meno.
  final Duration _deviceNameTimeout;

  PairingFlow? _flow;
  PairingRunner? _runner;
  PairingQr? _qr;
  String? _manualAddress;
  Object? _startError;

  /// Notifica ogni cambio osservabile: avvio, avanzamento ed esito.
  void Function()? onChanged;

  PairingFlow? get flow => _flow;

  /// Record del QR della cerimonia in corso, solo nel percorso QR.
  PairingQr? get qr => _qr;

  /// Indirizzo digitato nel percorso manuale.
  String? get manualAddress => _manualAddress;

  /// Errore dell'avvio, se nessuna cerimonia è stata aperta.
  Object? get startError => _startError;

  /// Errore del salvataggio dell'associazione dopo una conferma valida.
  Object? get persistenceError => _runner?.persistenceError;

  @override
  String toString() => 'PairingCoordinator(${_flow?.state.name ?? 'idle'})';

  /// Avvia la cerimonia legge dal QR; l'associazione usa nome, impronta e
  /// indirizzi del record.
  Future<void> startFromQr(String text) async {
    await _reset();
    try {
      final record = PairingQr.parse(text, nowMs: _clock());
      // C2: senza la porta del canale il computer non è raggiungibile dopo la
      // cerimonia; rifiutiamo prima di aprire il trasporto e di toccare
      // l'identità.
      if (record.channelPort == null) {
        throw const PairingException(
          PairingErrorCode.channelUnavailable,
          'il QR non dichiara la porta del canale TLS',
        );
      }
      final identity = await _repository.initialize();
      final flow = PairingFlow.qr(
        pairingId: record.pairingId,
        code: record.code,
        salt: record.salt,
        expiresAtMs: record.expiresAtMs,
        payload: await _payload(identity),
        clock: _clock,
        random: _random,
      );
      _qr = record;
      await _begin(flow, record.addresses);
    } on Object catch (error) {
      _flow = null;
      _qr = null;
      _startError = error;
    }
    _notify();
  }

  /// Avvia la cerimonia manuale: la finestra arriva dall'hub, il codice breve
  /// dall'utente.
  Future<void> startManual({
    required String address,
    required String code,
  }) async {
    await _reset();
    try {
      validatePairingAddress(address);
      final identity = await _repository.initialize();
      final flow = PairingFlow.manual(
        code: code,
        payload: await _payload(identity),
        clock: _clock,
        random: _random,
      );
      _manualAddress = address;
      await _begin(flow, <String>[address]);
    } on Object catch (error) {
      _flow = null;
      _manualAddress = null;
      _startError = error;
    }
    _notify();
  }

  /// Abbandona la cerimonia in corso senza associare nulla.
  Future<void> abort() async {
    final runner = _runner;
    if (runner == null) return;
    await runner.dispose();
  }

  /// Dimentica la cerimonia conclusa e rilascia il collegamento.
  Future<void> reset() async {
    await _reset();
    _notify();
  }

  /// Rilascia il collegamento quando l'interfaccia viene chiusa.
  Future<void> dispose() => reset();

  /// Prova gli indirizzi in ordine e avvia la cerimonia sul primo aperto;
  /// se nessuno risponde, l'errore è l'ultimo e nessun collegamento resta.
  Future<void> _begin(PairingFlow flow, List<String> addresses) async {
    _flow = flow;
    Object? lastError;
    for (final address in addresses) {
      final link = _linkFactory(address);
      try {
        await link.open();
      } on Object catch (error) {
        lastError = error;
        try {
          await link.close();
        } on Object {
          // Il tentativo è già fallito: la chiusura è solo pulizia.
        }
        continue;
      }
      final runner = PairingRunner(
        flow: flow,
        link: link,
        clock: _clock,
        onConfirmed: _persist,
      );
      runner.onChanged = _notify;
      _runner = runner;
      try {
        await runner.start();
      } on Object {
        _runner = null;
        await runner.dispose();
        rethrow;
      }
      return;
    }
    _flow = null;
    _runner = null;
    throw lastError ??
        const PairingLinkException(PairingLinkFailure.unreachable);
  }

  Future<void> _reset() async {
    final runner = _runner;
    _runner = null;
    _flow = null;
    _qr = null;
    _manualAddress = null;
    _startError = null;
    if (runner != null) {
      await runner.dispose();
    }
  }

  /// La descrizione del controller: la chiave dell'identità e il nome del
  /// telefono, letto ora. Un telefono che non risponde sul nome, o impiega
  /// troppo, non ferma la cerimonia: si annuncia «Telefono Totum».
  Future<ControllerPayload> _payload(DeviceIdentity identity) async {
    final pending = _deviceName?.call();
    if (pending == null) return _described(identity, null);
    try {
      final name = await _within(pending, _deviceNameTimeout);
      return _described(identity, name);
    } on Object {
      // Il nome non è materiale della cerimonia: senza, il nome di riserva.
      return _described(identity, null);
    }
  }

  ControllerPayload _described(DeviceIdentity identity, String? name) =>
      ControllerPayload(
        name: controllerDisplayName(name),
        publicKey: identity.publicKey,
        recoveryNonce: _recoveryNonce(),
      );

  String _recoveryNonce() {
    final random = _random ?? Random.secure();
    return encodeHex(List<int>.generate(outcomeNonceBytes, (_) {
      return random.nextInt(256);
    }));
  }

  Future<void> _persist(PairingResult result) async {
    final qr = _qr;
    final channel = result.channel;
    final record = HubRecord(
      hubPublicKey: result.hubPublicKey,
      certificateSha256: qr?.certificateSha256 ?? channel!.certificateSha256,
      name: qr?.hubName ?? channel!.name,
      addresses: qr?.channelAddresses ?? channel!.addressesAfter(_manualAddress!),
      controllerId: result.controllerId,
      pairingId: result.pairingId,
      pairedAtMs: result.completedAtMs,
    );
    final registry = await _repository.readHubs();
    // In testa: l'app usa il primo. In fondo, un computer reinstallato e
    // associato di nuovo resterebbe dietro a quello che non c'è più.
    final hubs = <HubRecord>[
      record,
      for (final hub in registry.hubs)
        if (hub.hubPublicKey != record.hubPublicKey) hub,
    ];
    await _repository.writeHubs(HubsRegistry(List.unmodifiable(hubs)));
  }

  void _notify() => onChanged?.call();
}

/// Attende [pending] per al più [limit]: se non ha risposto vale `null`; se
/// risponde con un errore lo riconsegna a chi attende. Non è
/// `Future.timeout`: con un tipo che ammette `null` (`Future<String?>`), su
/// questo SDK, l'argomento di `onTimeout` viene istanziato come `String` e la
/// chiusura che dà `null` fallisce a runtime — e il nome era sempre quello di
/// riserva. Il timer si cancella appena [pending] risponde.
Future<String?> _within(Future<String?> pending, Duration limit) {
  final result = Completer<String?>();
  final timer = Timer(limit, () {
    if (!result.isCompleted) result.complete(null);
  });
  void done() => timer.cancel();
  pending.then(
    (value) {
      done();
      if (!result.isCompleted) result.complete(value);
    },
    onError: (Object error, StackTrace stackTrace) {
      done();
      if (!result.isCompleted) result.completeError(error, stackTrace);
    },
  );
  return result.future;
}
