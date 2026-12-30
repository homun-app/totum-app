import '../protocol/protocol_models.dart';
import 'controller_grants.dart';

/// Versione e tipi della prima consegna del canale (D13 P3).
const int channelContactSchemaVersion = 1;
const String welcomeType = 'welcome';
const String welcomeAckType = 'welcomeAck';
const String ackOkType = 'ackOk';
const String appErrorType = 'appError';

/// Prima consegna valida, con la credenziale del relay già scartata.
///
/// La credenziale arriva cifrata nel frame `welcome` e non viene conservata:
/// nessun consumatore esiste prima del relay (ADR-036).
final class WelcomeDelivery {
  const WelcomeDelivery({
    required this.grantRevision,
    required this.grants,
    required this.firstDelivery,
  });

  final int grantRevision;
  final ControllerGrantConfig grants;
  final bool firstDelivery;

  @override
  String toString() =>
      'WelcomeDelivery(grantRevision: $grantRevision, grants: $grants, '
      'firstDelivery: $firstDelivery)';
}

/// Errore di forma della prima consegna, senza contenuti del frame.
final class ChannelContactException implements Exception {
  const ChannelContactException(this.detail);

  final String detail;

  @override
  String toString() => 'ChannelContactException: $detail';
}

const Set<String> _welcomeFields = {
  'schemaVersion',
  'type',
  'grantRevision',
  'grants',
  'relayCredential',
  'firstDelivery',
};
// `actions` entra nel frame dal commit afebb46 del daemon (AD-059): scritto
// soltanto quando l'insieme non è vuoto, assente vale come insieme vuoto.
const Set<String> _grantsFields = {'maxClass', 'destinations', 'kinds', 'actions'};
const Set<String> _ackOkFields = {'schemaVersion', 'type'};
final RegExp _relayCredential = RegExp(r'^[0-9a-f]{64}$');

/// `true` se il documento è `appError` con codice `revoked`.
bool isRevokedDocument(Map<String, Object?> document) =>
    document['schemaVersion'] == channelContactSchemaVersion &&
    document['type'] == appErrorType &&
    document['code'] == 'revoked';

/// Valida rigorosamente il frame `welcome` e ne restituisce i soli dati utili.
WelcomeDelivery parseWelcome(Map<String, Object?> document) {
  _expectOnly(document, _welcomeFields, 'welcome');
  _expectInt(document, 'schemaVersion', channelContactSchemaVersion);
  _expectType(document, welcomeType);
  final revision = _requireInt(document, 'grantRevision');
  if (revision < 0) {
    throw const ChannelContactException('welcome: revisione negativa');
  }
  final grants = _parseGrants(document['grants']);
  final credential = document['relayCredential'];
  if (credential is! String || !_relayCredential.hasMatch(credential)) {
    throw const ChannelContactException('welcome: credenziale non canonica');
  }
  final firstDelivery = document['firstDelivery'];
  if (firstDelivery is! bool) {
    throw const ChannelContactException('welcome: firstDelivery non booleano');
  }
  return WelcomeDelivery(
    grantRevision: revision,
    grants: grants,
    firstDelivery: firstDelivery,
  );
}

/// Valida il frame `ackOk`: esattamente schema 1 e tipo `ackOk`.
void validateAckOk(Map<String, Object?> document) {
  _expectOnly(document, _ackOkFields, 'ackOk');
  _expectInt(document, 'schemaVersion', channelContactSchemaVersion);
  _expectType(document, ackOkType);
}

ControllerGrantConfig _parseGrants(Object? value) {
  if (value is! Map) {
    throw const ChannelContactException('welcome: grants non è un oggetto');
  }
  final grants = Map<String, Object?>.from(value);
  _expectOnly(grants, _grantsFields, 'welcome.grants');
  final maxClass = switch (grants['maxClass']) {
    'low' => RiskClass.low,
    'medium' => RiskClass.medium,
    'high' => RiskClass.high,
    _ => throw const ChannelContactException(
        'welcome: maxClass fuori formato',
      ),
  };
  final destinationsValue = grants['destinations'];
  if (destinationsValue is! List) {
    throw const ChannelContactException(
      'welcome: destinations non è un elenco',
    );
  }
  final destinations = <String>{};
  for (final entry in destinationsValue) {
    destinations.add(_parseDestination(entry));
  }
  final kindsValue = grants['kinds'];
  if (kindsValue is! List) {
    throw const ChannelContactException('welcome: kinds non è un elenco');
  }
  final kinds = <RequestKind>{};
  for (final entry in kindsValue) {
    kinds.add(switch (entry) {
      'approval' => RequestKind.approval,
      'input' => RequestKind.input,
      _ => throw const ChannelContactException(
          'welcome: kinds fuori formato',
        ),
    });
  }
  return ControllerGrantConfig(
    destinations: Set<String>.unmodifiable(destinations),
    allowedKinds: Set<RequestKind>.unmodifiable(kinds),
    maxClass: maxClass,
    actions: Set<ControllerAction>.unmodifiable(_parseActions(grants['actions'])),
  );
}

/// Azioni concesse del `welcome` (AD-059): un elenco di nomi sul filo.
///
/// Un'azione che questo client non conosce si ignora: non concede nulla, perché
/// il client offre soltanto ciò che sa esercitare, e non chiude il canale a un
/// telefono già associato. Le versioni del contratto restano `1.0` (AD-027),
/// dunque un'azione nuova arriva senza cambiare versione e non deve lasciare
/// un client precedente senza stream.
Set<ControllerAction> _parseActions(Object? value) {
  if (value == null) return const <ControllerAction>{};
  if (value is! List) {
    throw const ChannelContactException('welcome: actions non è un elenco');
  }
  final actions = <ControllerAction>{};
  for (final entry in value) {
    if (entry is! String) {
      throw const ChannelContactException('welcome: azione fuori formato');
    }
    final action = ControllerAction.parse(entry);
    if (action != null) actions.add(action);
  }
  return actions;
}

String _parseDestination(Object? value) {
  if (value is! Map) {
    throw const ChannelContactException(
      'welcome: destinazione non è un oggetto',
    );
  }
  final entry = Map<String, Object?>.from(value);
  switch (entry['kind']) {
    case 'hub':
      _expectOnly(entry, const {'kind'}, 'welcome.destination');
      return 'hub';
    case 'project':
      _expectOnly(entry, const {'kind', 'id'}, 'welcome.destination');
      final id = entry['id'];
      if (id is! String || id.isEmpty) {
        throw const ChannelContactException(
          'welcome: destinazione senza identificativo',
        );
      }
      return 'project:$id';
    case 'session':
      _expectOnly(entry, const {'kind', 'id'}, 'welcome.destination');
      final id = entry['id'];
      if (id is! String || id.isEmpty) {
        throw const ChannelContactException(
          'welcome: destinazione senza identificativo',
        );
      }
      return 'session:$id';
    default:
      throw const ChannelContactException(
        'welcome: tipo di destinazione sconosciuto',
      );
  }
}

void _expectOnly(
  Map<String, Object?> document,
  Set<String> allowed,
  String what,
) {
  for (final key in document.keys) {
    if (!allowed.contains(key)) {
      throw ChannelContactException('$what: campo non previsto');
    }
  }
}

int _requireInt(Map<String, Object?> document, String field) {
  final value = document[field];
  if (value is! int) {
    throw ChannelContactException('campo $field: intero atteso');
  }
  return value;
}

void _expectInt(Map<String, Object?> document, String field, int expected) {
  if (_requireInt(document, field) != expected) {
    throw ChannelContactException('campo $field: versione non compresa');
  }
}

void _expectType(Map<String, Object?> document, String expected) {
  if (document['type'] != expected) {
    throw ChannelContactException('tipo del documento non atteso');
  }
}
