import 'dart:async';

import 'flow.dart';
import 'pairing_exception.dart';
import 'pairing_link.dart';

/// Guida una [PairingFlow] su un [PairingLink] e chiude la cerimonia da sola.
///
/// Invia i messaggi restituiti dalla macchina, rispedisce `share` dopo un
/// tentativo rifiutato, applica la scadenza della finestra anche senza
/// messaggi e invoca [onConfirmed] soltanto dopo un MAC verificato. La forma
/// `toString` non espone materiale della cerimonia.
final class PairingRunner {
  PairingRunner({
    required PairingFlow flow,
    required PairingLink link,
    required int Function() clock,
    required Future<void> Function(PairingResult result) onConfirmed,
  })  : _flow = flow,
        _link = link,
        _clock = clock,
        _onConfirmed = onConfirmed;

  /// Notifica ogni cambio osservabile, dopo l'inizio e alla chiusura.
  void Function()? onChanged;

  /// Errore di persistenza dell'associazione, se il salvataggio è fallito.
  Object? persistenceError;

  final PairingFlow _flow;
  final PairingLink _link;
  final int Function() _clock;
  final Future<void> Function(PairingResult result) _onConfirmed;

  StreamSubscription<Map<String, Object?>>? _subscription;
  Timer? _expiry;
  bool _started = false;
  bool _closed = false;

  PairingFlow get flow => _flow;

  @override
  String toString() => 'PairingRunner(${_flow.state.name})';

  /// Avvia l'ascolto e, nel percorso QR, invia subito `share`.
  Future<void> start() async {
    if (_started) {
      throw StateError('runner già avviato');
    }
    _started = true;
    _subscription = _link.incoming.listen(
      _receive,
      onError: (Object error) => _abandonOnTransport(error),
      // Il collegamento finisce senza un errore (il computer ha chiuso):
      // è una chiusura come le altre, non un'attesa fino alla scadenza.
      onDone: () => _abandonOnTransport(
        const PairingLinkException(PairingLinkFailure.closed),
      ),
    );
    await _advance();
  }

  /// Abbandona una cerimonia ancora in corso e rilascia il collegamento.
  Future<void> dispose() async {
    if (_closed) return;
    _flow.abandon();
    _closed = true;
    _expiry?.cancel();
    _expiry = null;
    final subscription = _subscription;
    _subscription = null;
    await subscription?.cancel();
    try {
      await _link.close();
    } on Object {
      // La chiusura è best effort: la cerimonia è già chiusa in memoria.
    }
    onChanged?.call();
  }

  void _receive(Map<String, Object?> message) {
    if (_closed) return;
    final replies = _flow.handle(message);
    try {
      for (final reply in replies) {
        _link.send(reply);
      }
    } on Object catch (error) {
      _abandonOnTransport(error);
      return;
    }
    unawaited(_advance());
  }

  Future<void> _advance() async {
    if (_closed) return;
    _flow.checkExpiry();
    if (!_flow.isTerminal && _flow.state == PairingFlowState.readyToShare) {
      try {
        _link.send(_flow.shareMessage());
      } on PairingException {
        // La macchina ha già chiuso la finestra: nessun altro invio.
      } on Object catch (error) {
        _abandonOnTransport(error);
        return;
      }
    }
    _scheduleExpiry();
    if (_flow.isTerminal) {
      await _finish();
    } else {
      onChanged?.call();
    }
  }

  /// Chiude con il motivo del trasporto: l'utente vede la caduta, la riga
  /// troppo grande o il messaggio non valido, non un annullamento.
  void _abandonOnTransport(Object? error) {
    if (_closed) return;
    _flow.transportFailed(_transportCode(error));
    _finish();
  }

  /// Il motivo chiuso di un errore del collegamento.
  ///
  /// Un collegamento che cade **dopo il `verify`** non è una caduta qualsiasi:
  /// il computer aveva accettato la richiesta e aspettava solo la conferma
  /// del proprietario. Se invece di `confirmed` chiude senza dire nulla, al
  /// commit la voce di questo telefono è stata rifiutata: oggi il caso è
  /// quello di una chiave già associata (PR 70 del daemon, che respinge il
  /// commit senza mandare un motivo sul filo). Prima del `verify`, o per un
  /// messaggio rifiutato, restano i motivi di sempre.
  PairingErrorCode _transportCode(Object? error) {
    if (error is PairingLinkException) {
      final code = switch (error.reason) {
        PairingLinkFailure.lineTooLong => PairingErrorCode.lineTooLong,
        PairingLinkFailure.invalidMessage => PairingErrorCode.invalidMessage,
        PairingLinkFailure.unreachable ||
        PairingLinkFailure.closed =>
          PairingErrorCode.connectionLost,
      };
      if (code == PairingErrorCode.connectionLost &&
          _flow.state == PairingFlowState.awaitingConfirmed) {
        return PairingErrorCode.alreadyAssociated;
      }
      return code;
    }
    return PairingErrorCode.connectionLost;
  }

  void _scheduleExpiry() {
    _expiry?.cancel();
    _expiry = null;
    final window = _flow.window;
    if (window == null || _flow.isTerminal || _closed) return;
    final remaining = window.expiresAtMs - _clock();
    _expiry = Timer(
      Duration(milliseconds: remaining <= 0 ? 1 : remaining),
      _onExpiry,
    );
  }

  void _onExpiry() {
    if (_closed) return;
    _flow.checkExpiry();
    if (_flow.isTerminal) {
      _finish();
    } else {
      _scheduleExpiry();
      onChanged?.call();
    }
  }

  Future<void> _finish() async {
    if (_closed) return;
    _closed = true;
    _expiry?.cancel();
    _expiry = null;
    final subscription = _subscription;
    _subscription = null;
    final result = _flow.result;
    if (_flow.state == PairingFlowState.confirmed && result != null) {
      try {
        await _onConfirmed(result);
      } on Object catch (error) {
        persistenceError = error;
      }
    }
    onChanged?.call();
    unawaited(_release(subscription));
  }

  /// Rilascia collegamento e ascolto senza trattenere lo stato terminale:
  /// la notifica dell'esito non attende la chiusura del trasporto.
  Future<void> _release(StreamSubscription<Map<String, Object?>>? subscription) async {
    try {
      await subscription?.cancel();
    } on Object {
      // L'ascolto è già chiuso in memoria.
    }
    try {
      await _link.close();
    } on Object {
      // La chiusura è best effort: lo stato della cerimonia è già deciso.
    }
  }
}
