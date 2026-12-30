// Come si presenta il collegamento al computer: una sola regola, pura, che
// le tre viste (Full, Cover, Flex) leggono allo stesso modo.

import 'package:flutter/foundation.dart';

import '../l10n/l10n.dart';
import '../transport/away_road.dart' show AwayState;
import '../state/totum_store.dart' show ConnectionLifecycleState, TotumState;
import '../protocol/protocol_models.dart' show DataNotSaved, HubRest;
import 'later.dart' show reminderClock;
import 'user_messages.dart';

/// Aspetto del collegamento al computer, come lo vede la persona.
enum ConnectionFace {
  /// Ancora nessun dato in questa esecuzione: righe scheletro.
  connecting,

  /// Primo snapshot in arrivo, senza righe da mostrare.
  syncing,

  /// Stream aperto: i dati sono correnti e le decisioni possibili.
  live,

  /// Dati vecchi a schermo mentre l'app cerca di riaprire lo stream.
  stale,

  /// Il computer non risponde e non c'è nulla da mostrare.
  unreachable,

  /// Il computer ha revocato questo telefono.
  revoked,

  /// Le chiavi del telefono sono andate perdute con computer associati.
  identityLost,

  /// Il computer associato si presenta con un'identità diversa.
  computerChanged,

  /// Il computer parla una versione di protocollo che l'app non conosce.
  unsupported,

  /// Nessun computer associato.
  unpaired,
}

/// Come si presenta uno stato del collegamento: l'etichetta breve
/// dell'intestazione, il titolo di uno stato vuoto o di un avviso e il
/// consiglio da dare, nella lingua dell'app.
@immutable
final class ConnectionPresentation {
  const ConnectionPresentation({
    required this.face,
    required this.label,
    this.title,
    this.detail,
    this.retrying = false,
    this.turnOnVpn = false,
    this.away = false,
  });

  final ConnectionFace face;

  /// Etichetta breve accanto al nome del computer.
  final String label;

  /// Titolo dello stato vuoto o dell'avviso; `null` quando non c'è nulla
  /// da dire.
  final String? title;

  /// Consiglio o spiegazione, se c'è.
  final String? detail;

  /// Vero quando l'app sta già riprovando da sola.
  final bool retrying;

  /// Vero quando può bastare accendere la VPN sul telefono.
  final bool turnOnVpn;

  /// Vero quando si è già cercato anche fuori casa (AD-106).
  final bool away;

  /// Vero quando si può riprovare a mano.
  bool get canRetry =>
      face == ConnectionFace.unreachable ||
      face == ConnectionFace.stale ||
      face == ConnectionFace.unsupported;

  /// Vero quando l'avviso va mostrato anche sopra un elenco.
  bool get hasWarning => title != null;

  /// Vero quando i dati a schermo possono essere vecchi.
  bool get showsData => face == ConnectionFace.stale;

  /// Vero per l'avviso che va mostrato sopra un elenco che non è stato
  /// attenuato: oggi solo la versione del protocollo da aggiornare, dove
  /// l'elenco resta com'era ma le decisioni sono sospese.
  bool get warnsOverList => face == ConnectionFace.unsupported;

  /// Vero quando serve associare di nuovo il telefono.
  bool get needsPairing =>
      face == ConnectionFace.revoked ||
      face == ConnectionFace.identityLost ||
      face == ConnectionFace.computerChanged;
}

/// Vero se ciò che si vede è di adesso, e non di prima che il computer smettesse
/// di rispondere.
bool knowsNow(TotumState state) =>
    state.connectionState == ConnectionLifecycleState.streaming;

/// Nome del computer per i messaggi: mai vuoto.
String computerName(AppLocalizations l10n, String? hubName) {
  final name = (hubName ?? '').trim();
  return name.isEmpty ? l10n.computerGeneric : name;
}

/// Presentazione di uno stato del ciclo di vita del canale.
ConnectionPresentation describeConnection(
  AppLocalizations l10n, {
  required ConnectionLifecycleState state,
  required bool hubMissing,
  required bool identityLost,
  required bool hasSessions,
  required String? hubName,
  bool vpnKnown = false,
  AwayState away = AwayState.off,
  int? asleepSinceMs,
}) {
  final searching = away == AwayState.trying;
  final known = (hubName ?? '').trim();
  final computer = computerName(l10n, known);
  if (identityLost) {
    return ConnectionPresentation(
      face: ConnectionFace.identityLost,
      label: l10n.phoneKeysLostLabel,
      title: l10n.identityLostTitle,
      detail: l10n.identityLostDetail,
    );
  }
  if (hubMissing) {
    return ConnectionPresentation(
      face: ConnectionFace.unpaired,
      label: l10n.noComputerPaired,
    );
  }
  switch (state) {
    case ConnectionLifecycleState.streaming:
      return ConnectionPresentation(
        face: ConnectionFace.live,
        label: away == AwayState.connected
            ? l10n.connectionLiveAway
            : l10n.connectionLive,
      );
    case ConnectionLifecycleState.connecting:
      return hasSessions
          ? ConnectionPresentation(
              face: ConnectionFace.stale,
              label: searching
                  ? l10n.connectionSearchingAway
                  : l10n.connectionReconnecting,
              retrying: true,
            )
          : ConnectionPresentation(
              face: ConnectionFace.connecting,
              label: searching
                  ? l10n.connectionSearchingAway
                  : l10n.connectionConnecting,
            );
    case ConnectionLifecycleState.syncingSnapshot:
    case ConnectionLifecycleState.resyncing:
      final updating = state == ConnectionLifecycleState.resyncing;
      return hasSessions
          ? ConnectionPresentation(
              face: ConnectionFace.stale,
              label: updating
                  ? l10n.connectionUpdating
                  : l10n.connectionSyncing,
              retrying: true,
            )
          : ConnectionPresentation(
              face: ConnectionFace.syncing,
              label: updating
                  ? l10n.connectionUpdating
                  : l10n.connectionSyncing,
            );
    case ConnectionLifecycleState.reconnecting:
      return ConnectionPresentation(
        face: hasSessions ? ConnectionFace.stale : ConnectionFace.unreachable,
        label: searching
            ? l10n.connectionSearchingAway
            : l10n.connectionReconnecting,
        // Se ha detto che andava a dormire il motivo si sa, e non è la rete.
        title: asleepSinceMs == null
            ? l10n.unreachableTitle(computer)
            : l10n.computerAsleepTitle(
                computer,
                reminderClock(l10n, asleepSinceMs),
              ),
        detail: switch (away) {
          _ when asleepSinceMs != null => l10n.computerAsleepDetail,
          AwayState.unreachable => l10n.awayUnreachableDetail,
          AwayState.refused => l10n.awayRefusedDetail,
          AwayState.missing => l10n.awayMissingDetail,
          _ when vpnKnown => l10n.unreachableAwayDetail,
          _ => l10n.unreachableDetail,
        },
        away: switch (away) {
          AwayState.unreachable ||
          AwayState.refused ||
          AwayState.missing => asleepSinceMs == null,
          _ => false,
        },
        turnOnVpn: vpnKnown && asleepSinceMs == null,
        retrying: true,
      );
    case ConnectionLifecycleState.disconnected:
      return ConnectionPresentation(
        face: hasSessions ? ConnectionFace.stale : ConnectionFace.unreachable,
        label: l10n.connectionClosedLabel,
        title: known.isEmpty
            ? l10n.connectionClosedGeneric
            : l10n.connectionClosedWithComputer(computer),
        detail: l10n.connectionClosedDetail,
      );
    case ConnectionLifecycleState.revoked:
      return ConnectionPresentation(
        face: ConnectionFace.revoked,
        label: l10n.accessRevokedLabel,
        title: known.isEmpty
            ? l10n.noLongerAuthorizesGeneric
            : l10n.noLongerAuthorizesWith(computer),
        detail: l10n.pairAgainToContinue,
      );
    case ConnectionLifecycleState.pinMismatch:
      return ConnectionPresentation(
        face: ConnectionFace.computerChanged,
        label: l10n.computerChangedLabel,
        title: known.isEmpty
            ? l10n.computerChangedIdentityGeneric
            : l10n.computerChangedIdentityWith(computer),
        detail: l10n.computerChangedDetail,
      );
    case ConnectionLifecycleState.unsupportedProtocol:
      return ConnectionPresentation(
        face: ConnectionFace.unsupported,
        label: l10n.outdatedLabel,
        title: l10n.versionIncompatibleTitle,
        detail: l10n.updateAndRetryDetail,
      );
  }
}

/// Ciò che c'è da sapere sul computer ancora collegato: che sta andando in stop,
/// o che può farlo perché ha poca batteria (AD-132). `null` se non c'è nulla.
String? restNotice(AppLocalizations l10n, TotumState state) {
  if (!knowsNow(state)) return null;
  return switch (state.rest) {
    HubRest.awake => null,
    HubRest.lowBattery => l10n.computerLowBattery,
    HubRest.sleeping => l10n.computerAsleepTitle(
      computerName(l10n, state.hubName),
      reminderClock(l10n, state.restSinceMs),
    ),
  };
}

/// Il computer si è aggiornato senza riuscire a copiare i dati (AD-139); `null`
/// se non manca nulla.
String? dataNotice(AppLocalizations l10n, TotumState state) =>
    switch (state.dataNotSaved) {
      null => null,
      DataNotSaved.noSpace => l10n.computerDataNotSavedNoSpace,
      DataNotSaved.locked || DataNotSaved.other => l10n.computerDataNotSaved,
    };

/// Vero quando la home deve mostrare la riga dell'accesso non concesso: il
/// telefono è collegato ma i grant non gli consentono ancora nulla. Sparisce
/// da sé quando arrivano i grant.
bool showsAccessNotice(TotumState state) =>
    state.connectionState == ConnectionLifecycleState.streaming &&
    state.grants.allowsNothing;

/// Quando i dati a schermo sono stati aggiornati l'ultima volta, con lo stato
/// del tentativo in corso.
String updatedLabel(
  AppLocalizations l10n, {
  required int nowMs,
  required int? liveAtMs,
  required bool retrying,
}) {
  final state = retrying ? l10n.reconnectingLower : l10n.connectionClosedLower;
  final liveAt = liveAtMs;
  return liveAt == null
      ? l10n.updatedState(state)
      : l10n.updatedWithTimeState(relativeTime(l10n, nowMs, liveAt), state);
}
