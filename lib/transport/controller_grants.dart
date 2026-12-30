import 'package:flutter/foundation.dart';

import '../protocol/protocol_models.dart';

/// Grant del controller come arrivano dall'hub (AD-019, AD-031).
///
/// Le destinazioni sono gerarchiche: `hub` copre ogni sessione,
/// `project:<p>` copre il progetto e le sue sessioni, `session:<s>` copre la
/// sola sessione.
@immutable
final class ControllerGrantConfig {
  const ControllerGrantConfig({
    this.destinations = const <String>{'hub'},
    this.allowedKinds = const <RequestKind>{
      RequestKind.approval,
      RequestKind.input,
    },
    this.maxClass = RiskClass.high,
    this.actions = const <ControllerAction>{},
  });

  /// Destinazioni concesse: `hub`, `project:<p>`, `session:<s>`.
  final Set<String> destinations;
  final Set<RequestKind> allowedKinds;
  final RiskClass maxClass;

  /// Azioni concesse che non sono decisioni su una richiesta dell'agente
  /// (AD-059); oggi il solo valore è `startSession`. Un insieme vuoto non
  /// consente nulla.
  final Set<ControllerAction> actions;

  static const localTest = ControllerGrantConfig();
  static const none = ControllerGrantConfig(
    destinations: <String>{},
    allowedKinds: <RequestKind>{},
    maxClass: RiskClass.low,
  );

  /// Tutto ciò che un telefono può ottenere: decisioni e risposte su ogni
  /// sessione dell'hub, a qualsiasi classe di rischio, e avvio di sessioni.
  static const fullAccess = ControllerGrantConfig(
    actions: <ControllerAction>{ControllerAction.startSession},
  );

  bool coversSession(String sessionId, String? projectId) {
    if (destinations.contains('hub')) return true;
    if (destinations.contains('session:$sessionId')) return true;
    if (projectId != null && destinations.contains('project:$projectId')) {
      return true;
    }
    return false;
  }

  /// Un avvio è coperto da `hub` oppure da `project:<id>`: una sessione che
  /// non esiste ancora non può essere concessa per identificativo.
  bool coversProject(String projectId) {
    return destinations.contains('hub') ||
        destinations.contains('project:$projectId');
  }

  bool allowsKind(RequestKind kind) => allowedKinds.contains(kind);

  bool allowsRisk(RiskClass risk) => risk.rank <= maxClass.rank;

  bool permits(ControllerAction action) => actions.contains(action);

  /// Vero se i grant ammetterebbero un avvio: l'azione concessa e la classe
  /// massima almeno `high`, perché un avvio è sempre di classe alta (AD-059).
  bool get canStartSession =>
      permits(ControllerAction.startSession) && allowsRisk(RiskClass.high);

  /// Stessi grant, parte per parte: serve a chi rilegge il registro dell'hub
  /// e vuole sapere se qualcosa è cambiato dall'ultimo `welcome`.
  bool sameAs(ControllerGrantConfig other) =>
      maxClass == other.maxClass &&
      setEquals(destinations, other.destinations) &&
      setEquals(allowedKinds, other.allowedKinds) &&
      setEquals(actions, other.actions);

  /// Vero quando i grant non consentono nulla di ciò che questo client sa
  /// fare: nessuna destinazione coperta, oppure destinazioni coperte ma
  /// nessun tipo di richiesta e nessuna azione. Dal 22 dicembre 2026 il
  /// consenso è il pairing confermato sul computer e i permessi arrivano da
  /// lì; questo è lo stato di un computer che ha ancora il daemon precedente,
  /// che parte da grant vuoti (ADR-035 nella sua prima stesura).
  bool get allowsNothing =>
      destinations.isEmpty || (allowedKinds.isEmpty && actions.isEmpty);

  @override
  String toString() =>
      'ControllerGrantConfig(maxClass: ${maxClass.wireName}, '
      'destinations: ${destinations.length}, kinds: ${allowedKinds.length}, '
      'actions: ${actions.length})';
}

/// Sorgente dei grant e del nome hub per un trasporto di canale reale (C2).
abstract interface class ChannelGrantSource {
  ControllerGrantConfig get grants;
  int get grantRevision;
  String get hubName;
}

/// Canale che sa rileggere i grant correnti del registro dell'hub senza
/// toccare lo stream aperto.
///
/// Sul daemon i grant viaggiano soltanto nel `welcome` di una connessione, e
/// uno stream viene chiuso con `resyncRequired(grantsChanged)` solo quando
/// cambiano le **destinazioni**: una modifica dei soli tipi, della classe
/// massima o delle azioni non arriva al telefono. Finché conviene (un
/// telefono a cui il computer non ha ancora dato accesso) lo store rilegge il
/// registro con una seconda connessione, che si ferma alla prima consegna.
abstract interface class ChannelGrantsReader {
  /// I grant che l'hub darebbe adesso a questo telefono, oppure `null` se il
  /// computer non ha risposto.
  Future<ControllerGrantConfig?> readCurrentGrants();
}
