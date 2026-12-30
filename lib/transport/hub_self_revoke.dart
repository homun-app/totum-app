// La revoca di questo telefono sul computer, chiesta dal telefono stesso
// prima di «Dimentica questo computer».
//
// Oggi non esiste: la superficie B del contratto (`ControllerMessage` in
// totum-contract) non ha alcun messaggio con cui un controller revoca la
// propria voce — i messaggi sono `sessionUpdate`, `requestUpdate`,
// `commandSubmit`, `commandReceipt`, `commandLookup`, `commandLookupResult`,
// `streamOpen`, `streamSnapshot`, `streamResumed`, `resyncRequired`,
// `streamDelivery`, `heartbeat`, `startSession`, `listProjects`,
// `projectList` — e il telefono non raggiunge la superficie A, che è il
// socket locale del proprietario (verificato sul `main` del daemon e sul
// branch del thread desktop, PR 70: nessun `unpair`, `unregister`,
// `selfRevoke` o simile, in nessun ref remoto).
//
// Questo è il punto d'aggancio concordato col thread dell'app desktop
// (22 dicembre 2026): quando il messaggio arriverà, si implementerà qui
// senza toccare chi lo chiama (`TotumNotifier.forgetComputer`). Non si
// inventa: l'implementazione nulla dice subito che non si può.

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Com'è andata la richiesta di revocare questo telefono sul computer.
enum HubSelfRevokeResult {
  /// Il computer ha revocato la voce di questo telefono.
  revoked,

  /// Il contratto non ha (ancora) il messaggio: la voce resta sul computer e
  /// la persona la revoca da lì.
  unsupported,

  /// Il computer non ha risposto: la voce resta sul computer.
  unreachable,
}

/// Chiede al computer, sul canale aperto, di revocare questo telefono.
abstract interface class HubSelfRevoke {
  Future<HubSelfRevokeResult> revokeSelf();
}

/// L'implementazione nulla: il contratto di oggi non ha il messaggio.
final class NoHubSelfRevoke implements HubSelfRevoke {
  const NoHubSelfRevoke();

  @override
  Future<HubSelfRevokeResult> revokeSelf() async =>
      HubSelfRevokeResult.unsupported;
}

/// Come il telefono chiede la propria revoca; in produzione quella nulla, in
/// prova una finta che ricorda le chiamate.
final hubSelfRevokeProvider = Provider<HubSelfRevoke>(
  (ref) => const NoHubSelfRevoke(),
);
