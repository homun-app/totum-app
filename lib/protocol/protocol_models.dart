import 'dart:convert';
import 'dart:io' show InternetAddress, InternetAddressType;

import 'package:flutter/foundation.dart';

const int maxProtocolMessageBytes = 64 * 1024;
const int maxIdBytes = 128;
const int maxCursorBytes = 128;
const int minDigestChars = 16;
const int maxDigestBytes = 128;
const int maxShortTextChars = 256;
const int maxDetailChars = 512;

/// Limiti dei testi di una sessione (AD-073).
const int maxSessionTitleChars = 200;
const int maxActivityTargetChars = 256;
const int maxAgentMessageChars = 2000;
const int maxFullMessageChars = 16000;

/// Il testo intero di una richiesta (AD-118).
const int maxRequestTextChars = 8000;

/// Messaggi in un pezzo di conversazione (AD-090).
const int maxConversationMessages = 40;
const int maxFailureChars = 256;
const int maxSessionQuestions = 4;
const int maxQuestionChars = 500;
const int maxQuestionOptions = 4;
const int maxOptionLabelChars = 100;
const int maxOptionDescriptionChars = 200;
const int maxListedSessionTexts = 32;
const int maxReplyTextChars = 4096;
const int maxDeclaredCapabilities = 64;
const int maxSnapshotEvents = 32;
const int maxHintedSessions = 256;
const int maxVersionComponent = 999;

/// Progetti massimi in un `projectList` (AD-059).
const int maxListedProjects = 64;

/// Agenti massimi elencati per progetto in un `projectList` (AD-059).
const int maxProjectAgents = 16;

/// Un identificativo dell'elenco locale è `prj.` più 16 cifre esadecimali:
/// i primi 8 byte di `SHA-256` del percorso canonico, che il telefono non
/// vede mai. Le cifre si accettano senza distinzione di maiuscole.
final RegExp _projectIdPattern = RegExp(r'^prj\.[0-9a-fA-F]{16}$');

const int supportedControllerMajor = 1;
const int supportedAdapterMajor = 1;
const int supportedAdminMajor = 1;

enum ApiSurface {
  admin('admin'),
  controller('controller'),
  adapter('adapter');

  const ApiSurface(this.wireName);
  final String wireName;

  int get supportedMajor => switch (this) {
        ApiSurface.admin => supportedAdminMajor,
        ApiSurface.controller => supportedControllerMajor,
        ApiSurface.adapter => supportedAdapterMajor,
      };

  static ApiSurface? parse(String value) {
    for (final surface in ApiSurface.values) {
      if (surface.wireName == value) return surface;
    }
    return null;
  }
}

enum CorrelationRule { required, optional, forbidden }

enum ProtocolMessageType {
  streamOpen('streamOpen', ApiSurface.controller, CorrelationRule.forbidden),
  streamSnapshot(
    'streamSnapshot',
    ApiSurface.controller,
    CorrelationRule.required,
  ),
  streamResumed(
    'streamResumed',
    ApiSurface.controller,
    CorrelationRule.required,
  ),
  resyncRequired(
    'resyncRequired',
    ApiSurface.controller,
    CorrelationRule.optional,
  ),
  streamDelivery(
    'streamDelivery',
    ApiSurface.controller,
    CorrelationRule.forbidden,
  ),
  heartbeat('heartbeat', ApiSurface.controller, CorrelationRule.forbidden),
  sessionUpdate(
    'sessionUpdate',
    ApiSurface.controller,
    CorrelationRule.forbidden,
  ),
  requestUpdate(
    'requestUpdate',
    ApiSurface.controller,
    CorrelationRule.forbidden,
  ),
  commandSubmit(
    'commandSubmit',
    ApiSurface.controller,
    CorrelationRule.forbidden,
  ),
  commandReceipt(
    'commandReceipt',
    ApiSurface.controller,
    CorrelationRule.forbidden,
  ),
  commandLookup(
    'commandLookup',
    ApiSurface.controller,
    CorrelationRule.forbidden,
  ),
  commandLookupResult(
    'commandLookupResult',
    ApiSurface.controller,
    CorrelationRule.forbidden,
  ),
  startSession('startSession', ApiSurface.controller, CorrelationRule.forbidden),
  listProjects('listProjects', ApiSurface.controller, CorrelationRule.forbidden),
  projectList(
    'projectList',
    ApiSurface.controller,
    CorrelationRule.required,
  ),
  createProject(
    'createProject',
    ApiSurface.controller,
    CorrelationRule.forbidden,
  ),
  projectCreated(
    'projectCreated',
    ApiSurface.controller,
    CorrelationRule.required,
  ),
  devices('devices', ApiSurface.controller, CorrelationRule.forbidden),
  hubAddresses(
    'hubAddresses',
    ApiSurface.controller,
    CorrelationRule.forbidden,
  ),
  hubRest('hubRest', ApiSurface.controller, CorrelationRule.forbidden),
  hubNotices('hubNotices', ApiSurface.controller, CorrelationRule.forbidden),
  agentLooks('agentLooks', ApiSurface.controller, CorrelationRule.forbidden),
  setAgentLooks(
    'setAgentLooks',
    ApiSurface.controller,
    CorrelationRule.forbidden,
  ),
  quietLine('quietLine', ApiSurface.controller, CorrelationRule.forbidden),
  phoneAlerts('phoneAlerts', ApiSurface.controller, CorrelationRule.forbidden),
  sessionTexts(
    'sessionTexts',
    ApiSurface.controller,
    CorrelationRule.forbidden,
  ),
  readMessage('readMessage', ApiSurface.controller, CorrelationRule.forbidden),
  sessionMessage(
    'sessionMessage',
    ApiSurface.controller,
    CorrelationRule.required,
  ),
  readConversation(
    'readConversation',
    ApiSurface.controller,
    CorrelationRule.forbidden,
  ),
  sessionConversation(
    'sessionConversation',
    ApiSurface.controller,
    CorrelationRule.required,
  ),
  discoveryHint(
    'discoveryHint',
    ApiSurface.adapter,
    CorrelationRule.forbidden,
  ),
  error('error', ApiSurface.adapter, CorrelationRule.forbidden),
  statusReport('statusReport', ApiSurface.admin, CorrelationRule.required);

  const ProtocolMessageType(this.wireName, this.surface, this.correlationRule);

  final String wireName;
  final ApiSurface surface;
  final CorrelationRule correlationRule;

  bool get isStreamDocument =>
      this == ProtocolMessageType.sessionUpdate ||
      this == ProtocolMessageType.requestUpdate;

  static ProtocolMessageType? parse(ApiSurface surface, String value) {
    for (final candidate in ProtocolMessageType.values) {
      if (candidate.surface == surface && candidate.wireName == value) {
        return candidate;
      }
    }
    return null;
  }
}

sealed class ProtocolDecodeException implements Exception {
  const ProtocolDecodeException();
}

final class TooLargeDecodeException extends ProtocolDecodeException {
  const TooLargeDecodeException({this.limit = maxProtocolMessageBytes});
  final int limit;

  @override
  String toString() => 'DecodeError: message exceeds $limit bytes';
}

final class InvalidJsonDecodeException extends ProtocolDecodeException {
  const InvalidJsonDecodeException(this.reason);
  final String reason;

  @override
  String toString() => 'DecodeError: invalid JSON ($reason)';
}

final class NotAnObjectDecodeException extends ProtocolDecodeException {
  const NotAnObjectDecodeException();

  @override
  String toString() => 'DecodeError: envelope must be a JSON object';
}

final class MissingFieldDecodeException extends ProtocolDecodeException {
  const MissingFieldDecodeException(this.field);
  final String field;

  @override
  String toString() => 'DecodeError: missing required field `$field`';
}

final class InvalidFieldDecodeException extends ProtocolDecodeException {
  const InvalidFieldDecodeException(this.field, this.reason);
  final String field;
  final String reason;

  @override
  String toString() => 'DecodeError: invalid field `$field`: $reason';
}

final class UnknownSurfaceDecodeException extends ProtocolDecodeException {
  const UnknownSurfaceDecodeException(this.value);
  final String value;

  @override
  String toString() => 'DecodeError: unknown surface `$value`';
}

final class UnknownMessageTypeDecodeException extends ProtocolDecodeException {
  const UnknownMessageTypeDecodeException(this.surface, this.messageType);
  final ApiSurface surface;
  final String messageType;

  @override
  String toString() =>
      'DecodeError: unknown ${surface.wireName} message type `$messageType`';
}

final class LimitExceededDecodeException extends ProtocolDecodeException {
  const LimitExceededDecodeException({
    required this.field,
    required this.limit,
    required this.found,
  });

  final String field;
  final int limit;
  final int found;

  @override
  String toString() =>
      'DecodeError: field `$field` has $found items (limit $limit)';
}

@immutable
final class ProtocolVersion {
  const ProtocolVersion({required this.major, required this.minor});

  final int major;
  final int minor;

  static const v1_0 = ProtocolVersion(major: 1, minor: 0);

  bool get isValid =>
      major >= 1 &&
      major <= maxVersionComponent &&
      minor >= 0 &&
      minor <= maxVersionComponent;

  Map<String, Object?> toJson() => <String, Object?>{
        'major': major,
        'minor': minor,
      };

  factory ProtocolVersion.fromJson(Object? raw, {String field = 'version'}) {
    if (raw is! Map<String, Object?>) {
      throw InvalidFieldDecodeException(field, 'must be a version object');
    }
    final major = _requireInt(raw, 'major', parent: field);
    final minor = _requireInt(raw, 'minor', parent: field);
    final version = ProtocolVersion(major: major, minor: minor);
    if (!version.isValid) {
      throw InvalidFieldDecodeException(
        field,
        'components must be within 1.0..999.999',
      );
    }
    return version;
  }

  @override
  bool operator ==(Object other) =>
      other is ProtocolVersion &&
      other.major == major &&
      other.minor == minor;

  @override
  int get hashCode => Object.hash(major, minor);

  @override
  String toString() => '$major.$minor';
}

@immutable
final class Envelope {
  const Envelope({
    required this.surface,
    required this.version,
    required this.id,
    required this.type,
    this.correlationId,
  });

  final ApiSurface surface;
  final ProtocolVersion version;
  final String id;
  final String type;
  final String? correlationId;

  Map<String, Object?> toJson() => <String, Object?>{
        'surface': surface.wireName,
        'version': version.toJson(),
        'id': id,
        'type': type,
        if (correlationId != null) 'correlationId': correlationId,
      };

  @override
  bool operator ==(Object other) =>
      other is Envelope &&
      other.surface == surface &&
      other.version == version &&
      other.id == id &&
      other.type == type &&
      other.correlationId == correlationId;

  @override
  int get hashCode => Object.hash(surface, version, id, type, correlationId);
}

enum SessionMode {
  observed('observed'),
  prepared('prepared'),
  managed('managed'),
  ended('ended');

  const SessionMode(this.wireName);
  final String wireName;

  static SessionMode parse(String value, {String field = 'mode'}) {
    for (final mode in SessionMode.values) {
      if (mode.wireName == value) return mode;
    }
    throw InvalidFieldDecodeException(field, 'unknown session mode `$value`');
  }
}

enum ProtocolSessionState {
  approval('approval'),
  error('error'),
  input('input'),
  working('working'),
  completed('completed'),
  paused('paused'),
  offline('offline'),
  unknown('unknown');

  const ProtocolSessionState(this.wireName);
  final String wireName;

  static ProtocolSessionState parse(String value, {String field = 'state'}) {
    for (final st in ProtocolSessionState.values) {
      if (st.wireName == value) return st;
    }
    throw InvalidFieldDecodeException(field, 'unknown session state `$value`');
  }
}

/// Stato semantico di alto livello della sessione nel dominio del client.
enum SemanticSessionState {
  active,
  working,
  waitingForUser,
  unknown,
}

enum CompletionReason {
  completed('completed'),
  cancelled('cancelled'),
  failed('failed'),
  unknown('unknown');

  const CompletionReason(this.wireName);
  final String wireName;

  static CompletionReason parse(String value, {String field = 'ended'}) {
    for (final reason in CompletionReason.values) {
      if (reason.wireName == value) return reason;
    }
    throw InvalidFieldDecodeException(
      field,
      'unknown completion reason `$value`',
    );
  }
}

enum UnavailableCapabilityReason {
  sessionNotPrepared('sessionNotPrepared'),
  runtimeVersionUnsupported('runtimeVersionUnsupported'),
  previewNotEnabled('previewNotEnabled'),
  notImplemented('notImplemented');

  const UnavailableCapabilityReason(this.wireName);
  final String wireName;

  static UnavailableCapabilityReason parse(
    String value, {
    String field = 'unavailableCapabilities',
  }) {
    for (final r in UnavailableCapabilityReason.values) {
      if (r.wireName == value) return r;
    }
    throw InvalidFieldDecodeException(
      field,
      'unknown unavailable capability reason `$value`',
    );
  }
}

@immutable
final class UnavailableCapability {
  const UnavailableCapability({
    required this.capability,
    required this.reason,
  });

  final String capability;
  final UnavailableCapabilityReason reason;

  Map<String, Object?> toJson() => <String, Object?>{
        'capability': capability,
        'reason': reason.wireName,
      };

  factory UnavailableCapability.fromJson(
    Object? raw, {
    String field = 'unavailableCapabilities',
  }) {
    if (raw is! Map<String, Object?>) {
      throw InvalidFieldDecodeException(field, 'entry must be an object');
    }
    final cap = _requireString(raw, 'capability', parent: field);
    validateIdentifier(cap, field: field);
    final reasonStr = _requireString(raw, 'reason', parent: field);
    final reason = UnavailableCapabilityReason.parse(reasonStr, field: field);
    return UnavailableCapability(capability: cap, reason: reason);
  }

  @override
  bool operator ==(Object other) =>
      other is UnavailableCapability &&
      other.capability == capability &&
      other.reason == reason;

  @override
  int get hashCode => Object.hash(capability, reason);
}

/// Riferimento opaco alla conversazione persistita nel runtime (AD-038).
/// Il client lo conserva senza mai interpretarne il formato.
@immutable
final class OpaqueConversationRef {
  const OpaqueConversationRef(this.conversationId);

  final String conversationId;

  Map<String, Object?> toJson() => <String, Object?>{
        'conversationId': conversationId,
      };

  factory OpaqueConversationRef.fromJson(
    Object? raw, {
    String field = 'session',
  }) {
    if (raw is! Map<String, Object?>) {
      throw InvalidFieldDecodeException(field, 'conversation must be an object');
    }
    if (!raw.containsKey('conversationId') || raw['conversationId'] is! String) {
      throw InvalidFieldDecodeException(
        field,
        'conversation.conversationId must be a valid identifier string',
      );
    }
    final id = raw['conversationId']! as String;
    validateIdentifier(id, field: field);
    return OpaqueConversationRef(id);
  }

  @override
  bool operator ==(Object other) =>
      other is OpaqueConversationRef && other.conversationId == conversationId;

  @override
  int get hashCode => conversationId.hashCode;
}

/// Riferimento opaco all'esecuzione viva nel runtime (AD-038).
/// Il client lo conserva senza mai interpretarne il formato (es. PID).
@immutable
final class OpaqueExecutionRef {
  const OpaqueExecutionRef(this.executionId);

  final String executionId;

  Map<String, Object?> toJson() => <String, Object?>{
        'executionId': executionId,
      };

  factory OpaqueExecutionRef.fromJson(
    Object? raw, {
    String field = 'session',
  }) {
    if (raw is! Map<String, Object?>) {
      throw InvalidFieldDecodeException(field, 'execution must be an object');
    }
    if (!raw.containsKey('executionId') || raw['executionId'] is! String) {
      throw InvalidFieldDecodeException(
        field,
        'execution.executionId must be a valid identifier string',
      );
    }
    final id = raw['executionId']! as String;
    validateIdentifier(id, field: field);
    return OpaqueExecutionRef(id);
  }

  @override
  bool operator ==(Object other) =>
      other is OpaqueExecutionRef && other.executionId == executionId;

  @override
  int get hashCode => executionId.hashCode;
}

@immutable
final class SessionView {
  const SessionView({
    required this.sessionId,
    required this.productId,
    required this.projectId,
    this.projectLabel,
    required this.revision,
    required this.mode,
    required this.state,
    required this.capabilities,
    this.unavailableCapabilities = const <UnavailableCapability>[],
    this.conversation,
    this.execution,
    this.ended,
  });

  final String sessionId;
  final String productId;
  final String projectId;

  /// Nome del progetto da mostrare, se il computer lo sa.
  final String? projectLabel;
  final int revision;
  final SessionMode mode;
  final ProtocolSessionState state;
  final List<String> capabilities;
  final List<UnavailableCapability> unavailableCapabilities;
  final OpaqueConversationRef? conversation;
  final OpaqueExecutionRef? execution;
  final CompletionReason? ended;

  SemanticSessionState get semanticState => switch (state) {
        ProtocolSessionState.working => SemanticSessionState.working,
        ProtocolSessionState.approval ||
        ProtocolSessionState.input ||
        ProtocolSessionState.error =>
          SemanticSessionState.waitingForUser,
        ProtocolSessionState.completed ||
        ProtocolSessionState.paused =>
          SemanticSessionState.active,
        ProtocolSessionState.offline ||
        ProtocolSessionState.unknown =>
          SemanticSessionState.unknown,
      };

  bool hasCapability(String capability) => capabilities.contains(capability);

  UnavailableCapabilityReason? unavailableReasonFor(String capability) {
    for (final entry in unavailableCapabilities) {
      if (entry.capability == capability) return entry.reason;
    }
    return null;
  }

  void validate() {
    validateIdentifier(sessionId, field: 'session.sessionId');
    validateIdentifier(productId, field: 'session.productId');
    validateIdentifier(projectId, field: 'session.projectId');
    if (revision < 0) {
      throw const InvalidFieldDecodeException(
        'session.revision',
        'must be non-negative',
      );
    }
    if (conversation != null) {
      validateIdentifier(conversation!.conversationId, field: 'session');
    }
    if (execution != null) {
      validateIdentifier(execution!.executionId, field: 'session');
    }
    _validateCapabilities(capabilities, field: 'capabilities');
    _validateUnavailableCapabilities(capabilities, unavailableCapabilities);
  }

  Map<String, Object?> toJson() {
    validate();
    return <String, Object?>{
      'sessionId': sessionId,
      'productId': productId,
      'projectId': projectId,
      if (projectLabel != null) 'projectLabel': projectLabel,
      'revision': revision,
      'mode': mode.wireName,
      'state': state.wireName,
      if (conversation != null) 'conversation': conversation!.toJson(),
      if (execution != null) 'execution': execution!.toJson(),
      'capabilities': capabilities,
      if (unavailableCapabilities.isNotEmpty)
        'unavailableCapabilities':
            unavailableCapabilities.map((e) => e.toJson()).toList(),
      if (ended != null) 'ended': ended!.wireName,
    };
  }

  factory SessionView.fromJson(Object? raw) {
    if (raw is! Map<String, Object?>) {
      throw const InvalidFieldDecodeException('session', 'must be an object');
    }
    final sessionId = _requireString(raw, 'sessionId', parent: 'session');
    final productId = _requireString(raw, 'productId', parent: 'session');
    final projectId = _requireString(raw, 'projectId', parent: 'session');
    final revision = _requireInt(raw, 'revision', parent: 'session');
    if (revision < 0) {
      throw const InvalidFieldDecodeException(
        'session',
        'revision must be non-negative',
      );
    }
    final mode = SessionMode.parse(
      _requireString(raw, 'mode', parent: 'session'),
      field: 'session',
    );
    final state = ProtocolSessionState.parse(
      _requireString(raw, 'state', parent: 'session'),
      field: 'session',
    );
    final conversationRaw = raw['conversation'];
    final conversation = conversationRaw == null
        ? null
        : OpaqueConversationRef.fromJson(conversationRaw, field: 'session');
    final executionRaw = raw['execution'];
    final execution = executionRaw == null
        ? null
        : OpaqueExecutionRef.fromJson(executionRaw, field: 'session');

    final capsRaw = _requireList(raw, 'capabilities', parent: 'session');
    if (capsRaw.length > maxDeclaredCapabilities) {
      throw LimitExceededDecodeException(
        field: 'capabilities',
        limit: maxDeclaredCapabilities,
        found: capsRaw.length,
      );
    }
    final capabilities = <String>[];
    for (final item in capsRaw) {
      if (item is! String) {
        throw const InvalidFieldDecodeException(
          'capabilities',
          'each capability must be a string',
        );
      }
      validateIdentifier(item, field: 'capabilities');
      capabilities.add(item);
    }

    final unavailableRaw = raw['unavailableCapabilities'];
    final unavailable = <UnavailableCapability>[];
    if (unavailableRaw != null) {
      if (unavailableRaw is! List<Object?>) {
        throw const InvalidFieldDecodeException(
          'unavailableCapabilities',
          'must be a list',
        );
      }
      if (unavailableRaw.length > maxDeclaredCapabilities) {
        throw LimitExceededDecodeException(
          field: 'unavailableCapabilities',
          limit: maxDeclaredCapabilities,
          found: unavailableRaw.length,
        );
      }
      for (final entry in unavailableRaw) {
        unavailable.add(UnavailableCapability.fromJson(entry));
      }
    }

    final endedRaw = raw['ended'];
    CompletionReason? ended;
    if (endedRaw != null) {
      if (endedRaw is! String) {
        throw const InvalidFieldDecodeException('session', 'ended must be string');
      }
      ended = CompletionReason.parse(endedRaw, field: 'session');
    }

    final view = SessionView(
      sessionId: sessionId,
      productId: productId,
      projectId: projectId,
      projectLabel: _optionalString(raw, 'projectLabel'),
      revision: revision,
      mode: mode,
      state: state,
      capabilities: List<String>.unmodifiable(capabilities),
      unavailableCapabilities:
          List<UnavailableCapability>.unmodifiable(unavailable),
      conversation: conversation,
      execution: execution,
      ended: ended,
    );
    view.validate();
    return view;
  }

  @override
  bool operator ==(Object other) =>
      other is SessionView &&
      other.sessionId == sessionId &&
      other.productId == productId &&
      other.projectId == projectId &&
      other.projectLabel == projectLabel &&
      other.revision == revision &&
      other.mode == mode &&
      other.state == state &&
      listEquals(other.capabilities, capabilities) &&
      listEquals(other.unavailableCapabilities, unavailableCapabilities) &&
      other.conversation == conversation &&
      other.execution == execution &&
      other.ended == ended;

  @override
  int get hashCode => Object.hash(
        sessionId,
        productId,
        projectId,
        projectLabel,
        revision,
        mode,
        state,
        Object.hashAll(capabilities),
        Object.hashAll(unavailableCapabilities),
        conversation,
        execution,
        ended,
      );
}

enum RiskClass {
  low('low', 0),
  medium('medium', 1),
  high('high', 2);

  const RiskClass(this.wireName, this.rank);
  final String wireName;
  final int rank;

  bool operator >(RiskClass other) => rank > other.rank;
  bool operator <=(RiskClass other) => rank <= other.rank;
  bool operator >=(RiskClass other) => rank >= other.rank;

  static RiskClass parse(String value, {String field = 'risk'}) {
    for (final r in RiskClass.values) {
      if (r.wireName == value) return r;
    }
    throw InvalidFieldDecodeException(field, 'unknown risk class `$value`');
  }
}

enum RiskBasis {
  reported('reported'),
  policy('policy'),
  absent('absent');

  const RiskBasis(this.wireName);
  final String wireName;

  static RiskBasis parse(String value, {String field = 'riskBasis'}) {
    for (final b in RiskBasis.values) {
      if (b.wireName == value) return b;
    }
    throw InvalidFieldDecodeException(field, 'unknown risk basis `$value`');
  }
}

enum RequestKind {
  approval('approval'),
  input('input');

  const RequestKind(this.wireName);
  final String wireName;

  static RequestKind parse(String value, {String field = 'kind'}) {
    for (final k in RequestKind.values) {
      if (k.wireName == value) return k;
    }
    throw InvalidFieldDecodeException(field, 'unknown request kind `$value`');
  }
}

enum RequestState {
  pending('pending'),
  decided('decided'),
  applied('applied'),
  deliveryFailed('deliveryFailed'),
  outcomeUnknown('outcomeUnknown'),
  expired('expired');

  const RequestState(this.wireName);
  final String wireName;

  bool get isDecidable =>
      this == RequestState.pending || this == RequestState.deliveryFailed;

  static RequestState parse(String value, {String field = 'state'}) {
    for (final s in RequestState.values) {
      if (s.wireName == value) return s;
    }
    throw InvalidFieldDecodeException(field, 'unknown request state `$value`');
  }
}

@immutable
final class StructuredAction {
  const StructuredAction({
    required this.description,
    required this.digest,
  });

  final String description;
  final String digest;

  void validate() {
    validateShortText(description, field: 'action.description');
    validateActionDigest(digest, field: 'action.digest');
  }

  Map<String, Object?> toJson() {
    validate();
    return <String, Object?>{
      'description': description,
      'digest': digest,
    };
  }

  factory StructuredAction.fromJson(Object? raw, {String field = 'request'}) {
    if (raw is! Map<String, Object?>) {
      throw InvalidFieldDecodeException(field, 'action must be an object');
    }
    final description = _requireString(raw, 'description', parent: 'action');
    final digest = _requireString(raw, 'digest', parent: 'action');
    validateShortText(description, field: 'action.description');
    validateActionDigest(digest, field: field);
    return StructuredAction(description: description, digest: digest);
  }

  @override
  bool operator ==(Object other) =>
      other is StructuredAction &&
      other.description == description &&
      other.digest == digest;

  @override
  int get hashCode => Object.hash(description, digest);
}

@immutable
final class RequestDescriptor {
  const RequestDescriptor({
    required this.requestId,
    required this.sessionId,
    required this.sessionRevision,
    required this.kind,
    required this.action,
    required this.risk,
    required this.riskBasis,
    this.explanation,
    this.expiresAtUnixMs,
    this.reportedRisk,
  });

  final String requestId;
  final String sessionId;
  final int sessionRevision;
  final RequestKind kind;
  final StructuredAction action;
  final String? explanation;
  final int? expiresAtUnixMs;
  final RiskClass risk;
  final RiskBasis riskBasis;
  final RiskClass? reportedRisk;

  void validate() {
    validateIdentifier(requestId, field: 'request.requestId');
    validateIdentifier(sessionId, field: 'request.sessionId');
    if (sessionRevision <= 0) {
      throw const InvalidFieldDecodeException(
        'sessionRevision',
        'must be greater than zero',
      );
    }
    action.validate();
    if (explanation != null) {
      validateDetailText(explanation!, field: 'explanation');
    }
    if (expiresAtUnixMs != null && expiresAtUnixMs! <= 0) {
      throw const InvalidFieldDecodeException(
        'expiresAtUnixMs',
        'must be greater than zero',
      );
    }
    switch (riskBasis) {
      case RiskBasis.absent:
        if (reportedRisk != null) {
          throw const InvalidFieldDecodeException(
            'reportedRisk',
            'must be absent when riskBasis is absent',
          );
        }
        if (risk != RiskClass.high) {
          throw const InvalidFieldDecodeException(
            'risk',
            'must be high when no class is reported',
          );
        }
      case RiskBasis.reported:
        if (reportedRisk == null) {
          throw const InvalidFieldDecodeException(
            'reportedRisk',
            'is required when riskBasis is reported',
          );
        }
        if (reportedRisk != risk) {
          throw const InvalidFieldDecodeException(
            'risk',
            'must equal reportedRisk',
          );
        }
      case RiskBasis.policy:
        if (reportedRisk == null) {
          throw const InvalidFieldDecodeException(
            'reportedRisk',
            'is required when riskBasis is policy',
          );
        }
        if (risk <= reportedRisk!) {
          throw const InvalidFieldDecodeException(
            'risk',
            'must be strictly higher than reportedRisk',
          );
        }
    }
  }

  Map<String, Object?> toJson() {
    validate();
    return <String, Object?>{
      'requestId': requestId,
      'sessionId': sessionId,
      'sessionRevision': sessionRevision,
      'kind': kind.wireName,
      'action': action.toJson(),
      if (explanation != null) 'explanation': explanation,
      if (expiresAtUnixMs != null) 'expiresAtUnixMs': expiresAtUnixMs,
      'risk': risk.wireName,
      'riskBasis': riskBasis.wireName,
      if (reportedRisk != null) 'reportedRisk': reportedRisk!.wireName,
    };
  }

  factory RequestDescriptor.fromJson(Object? raw) {
    if (raw is! Map<String, Object?>) {
      throw const InvalidFieldDecodeException('request', 'must be an object');
    }
    final requestId = _requireString(raw, 'requestId', parent: 'request');
    final sessionId = _requireString(raw, 'sessionId', parent: 'request');
    final sessionRevision =
        _requireInt(raw, 'sessionRevision', parent: 'request');
    final kind = RequestKind.parse(
      _requireString(raw, 'kind', parent: 'request'),
      field: 'request',
    );
    final action = StructuredAction.fromJson(raw['action'], field: 'request');
    final explanation =
        _optionalString(raw, 'explanation', parent: 'request');
    final expiresAtUnixMs =
        _optionalInt(raw, 'expiresAtUnixMs', parent: 'request');
    final risk = RiskClass.parse(
      _requireString(raw, 'risk', parent: 'request'),
      field: 'risk',
    );
    final riskBasis = RiskBasis.parse(
      _requireString(raw, 'riskBasis', parent: 'request'),
      field: 'riskBasis',
    );
    final reportedRaw = _optionalString(
      raw,
      'reportedRisk',
      parent: 'reportedRisk',
    );
    final reportedRisk = reportedRaw == null
        ? null
        : RiskClass.parse(reportedRaw, field: 'reportedRisk');

    final descriptor = RequestDescriptor(
      requestId: requestId,
      sessionId: sessionId,
      sessionRevision: sessionRevision,
      kind: kind,
      action: action,
      explanation: explanation,
      expiresAtUnixMs: expiresAtUnixMs,
      risk: risk,
      riskBasis: riskBasis,
      reportedRisk: reportedRisk,
    );
    descriptor.validate();
    return descriptor;
  }

  @override
  bool operator ==(Object other) =>
      other is RequestDescriptor &&
      other.requestId == requestId &&
      other.sessionId == sessionId &&
      other.sessionRevision == sessionRevision &&
      other.kind == kind &&
      other.action == action &&
      other.explanation == explanation &&
      other.expiresAtUnixMs == expiresAtUnixMs &&
      other.risk == risk &&
      other.riskBasis == riskBasis &&
      other.reportedRisk == reportedRisk;

  @override
  int get hashCode => Object.hash(
        requestId,
        sessionId,
        sessionRevision,
        kind,
        action,
        explanation,
        expiresAtUnixMs,
        risk,
        riskBasis,
        reportedRisk,
      );
}

/// Dettaglio di `targetUnavailable`: nella sessione un messaggio attende già, e
/// il secondo non è partito. Lo dicono l'hub e gli adapter.
const String oneWaitsDetail = 'another message is already waiting';

enum ProtocolErrorCode {
  protocolIncompatible('protocolIncompatible'),
  invalidPayload('invalidPayload'),
  unsupportedCapability('unsupportedCapability'),
  targetUnavailable('targetUnavailable'),
  staleRevision('staleRevision'),
  requestExpired('requestExpired'),
  alreadyResolved('alreadyResolved'),
  rateLimited('rateLimited'),
  adapterFailure('adapterFailure'),
  confirmationRequired('confirmationRequired'),
  permissionDenied('permissionDenied');

  const ProtocolErrorCode(this.wireName);
  final String wireName;

  static ProtocolErrorCode parse(String value, {String field = 'code'}) {
    for (final code in ProtocolErrorCode.values) {
      if (code.wireName == value) return code;
    }
    throw InvalidFieldDecodeException(field, 'unknown error code `$value`');
  }
}

@immutable
final class ProtocolError {
  const ProtocolError({
    required this.code,
    required this.retryable,
    this.detail,
  });

  final ProtocolErrorCode code;
  final bool retryable;
  final String? detail;

  void validate() {
    if (detail != null) {
      validateDetailText(detail!, field: 'detail');
    }
  }

  Map<String, Object?> toJson() {
    validate();
    return <String, Object?>{
      'code': code.wireName,
      'retryable': retryable,
      if (detail != null) 'detail': detail,
    };
  }

  factory ProtocolError.fromJson(Object? raw, {String field = 'error'}) {
    if (raw is! Map<String, Object?>) {
      throw InvalidFieldDecodeException(field, 'must be an object');
    }
    final code = ProtocolErrorCode.parse(
      _requireString(raw, 'code', parent: field),
      field: '$field.code',
    );
    final retryable = _requireBool(raw, 'retryable', parent: field);
    final detail = _optionalString(raw, 'detail', parent: field);
    final err = ProtocolError(code: code, retryable: retryable, detail: detail);
    err.validate();
    return err;
  }

  @override
  bool operator ==(Object other) =>
      other is ProtocolError &&
      other.code == code &&
      other.retryable == retryable &&
      other.detail == detail;

  @override
  int get hashCode => Object.hash(code, retryable, detail);
}

enum UnknownOutcomeReason {
  noAcknowledgement('noAcknowledgement'),
  connectionLost('connectionLost'),
  runtimeUnobservable('runtimeUnobservable');

  const UnknownOutcomeReason(this.wireName);
  final String wireName;

  static UnknownOutcomeReason parse(
    String value, {
    String field = 'outcome.reason',
  }) {
    for (final r in UnknownOutcomeReason.values) {
      if (r.wireName == value) return r;
    }
    throw InvalidFieldDecodeException(
      field,
      'unknown outcomeUnknown reason `$value`',
    );
  }
}

@immutable
sealed class OperationOutcome {
  const OperationOutcome();

  Map<String, Object?> toJson();

  factory OperationOutcome.fromJson(Object? raw, {String field = 'outcome'}) {
    if (raw is! Map<String, Object?>) {
      throw InvalidFieldDecodeException(field, 'must be an object');
    }
    final tag = _requireString(raw, 'outcome', parent: field);
    switch (tag) {
      case 'succeeded':
        final summary = _optionalString(raw, 'summary', parent: field);
        if (summary != null) {
          validateShortText(summary, field: 'outcome.summary');
        }
        return OperationSucceeded(summary: summary);
      case 'failed':
        final error = ProtocolError.fromJson(
          raw['error'],
          field: 'outcome.error',
        );
        return OperationFailed(error: error);
      case 'outcomeUnknown':
        final reason = UnknownOutcomeReason.parse(
          _requireString(raw, 'reason', parent: field),
          field: 'outcome.reason',
        );
        return OperationOutcomeUnknown(reason: reason);
      default:
        throw InvalidFieldDecodeException(
          field,
          'unknown outcome tag `$tag`',
        );
    }
  }
}

final class OperationSucceeded extends OperationOutcome {
  const OperationSucceeded({this.summary});
  final String? summary;

  @override
  Map<String, Object?> toJson() {
    if (summary != null) {
      validateShortText(summary!, field: 'outcome.summary');
    }
    return <String, Object?>{
      'outcome': 'succeeded',
      if (summary != null) 'summary': summary,
    };
  }

  @override
  bool operator ==(Object other) =>
      other is OperationSucceeded && other.summary == summary;

  @override
  int get hashCode => summary.hashCode;
}

final class OperationFailed extends OperationOutcome {
  const OperationFailed({required this.error});
  final ProtocolError error;

  @override
  Map<String, Object?> toJson() => <String, Object?>{
        'outcome': 'failed',
        'error': error.toJson(),
      };

  @override
  bool operator ==(Object other) =>
      other is OperationFailed && other.error == error;

  @override
  int get hashCode => error.hashCode;
}

final class OperationOutcomeUnknown extends OperationOutcome {
  const OperationOutcomeUnknown({required this.reason});
  final UnknownOutcomeReason reason;

  @override
  Map<String, Object?> toJson() => <String, Object?>{
        'outcome': 'outcomeUnknown',
        'reason': reason.wireName,
      };

  @override
  bool operator ==(Object other) =>
      other is OperationOutcomeUnknown && other.reason == reason;

  @override
  int get hashCode => reason.hashCode;
}

@immutable
sealed class CommandBody {
  const CommandBody();

  Map<String, Object?> toJson();

  void validate();

  factory CommandBody.fromJson(Object? raw, {String field = 'command'}) {
    if (raw is! Map<String, Object?>) {
      throw InvalidFieldDecodeException(field, 'must be an object');
    }
    final kind = _requireString(raw, 'kind', parent: field);
    switch (kind) {
      case 'approve':
        final cmd = ApproveCommand(
          requestId: _requireString(raw, 'requestId', parent: field),
          requestRevision: _requireInt(raw, 'requestRevision', parent: field),
          actionDigest: _requireString(raw, 'actionDigest', parent: field),
          confirmed: _requireBool(raw, 'confirmed', parent: field),
        );
        cmd.validate();
        return cmd;
      case 'approveAlways':
        final cmd = ApproveAlwaysCommand(
          requestId: _requireString(raw, 'requestId', parent: field),
          requestRevision: _requireInt(raw, 'requestRevision', parent: field),
          actionDigest: _requireString(raw, 'actionDigest', parent: field),
          confirmed: _requireBool(raw, 'confirmed', parent: field),
          read: raw['read'] == true,
        );
        cmd.validate();
        return cmd;
      case 'approveRead':
        final cmd = ApproveReadCommand(
          requestId: _requireString(raw, 'requestId', parent: field),
          requestRevision: _requireInt(raw, 'requestRevision', parent: field),
          actionDigest: _requireString(raw, 'actionDigest', parent: field),
          confirmed: _requireBool(raw, 'confirmed', parent: field),
        );
        cmd.validate();
        return cmd;
      case 'reject':
        final cmd = RejectCommand(
          requestId: _requireString(raw, 'requestId', parent: field),
          requestRevision: _requireInt(raw, 'requestRevision', parent: field),
          actionDigest: _requireString(raw, 'actionDigest', parent: field),
          confirmed: _requireBool(raw, 'confirmed', parent: field),
          reason: _optionalString(raw, 'reason', parent: field),
        );
        cmd.validate();
        return cmd;
      case 'reply':
        final cmd = ReplyCommand(
          requestId: _requireString(raw, 'requestId', parent: field),
          requestRevision: _requireInt(raw, 'requestRevision', parent: field),
          actionDigest: _requireString(raw, 'actionDigest', parent: field),
          confirmed: _requireBool(raw, 'confirmed', parent: field),
          text: _requireString(raw, 'text', parent: field),
        );
        cmd.validate();
        return cmd;
      case 'answer':
        final cmd = AnswerCommand(
          requestId: _requireString(raw, 'requestId', parent: field),
          requestRevision: _requireInt(raw, 'requestRevision', parent: field),
          actionDigest: _requireString(raw, 'actionDigest', parent: field),
          confirmed: _requireBool(raw, 'confirmed', parent: field),
          answers: List<QuestionAnswer>.unmodifiable(<QuestionAnswer>[
            for (final item in _optionalEntries(raw, 'answers'))
              QuestionAnswer(
                options: _positions(item['options']),
                text: _optionalString(item, 'text', parent: 'answers'),
              ),
          ]),
        );
        cmd.validate();
        return cmd;
      case 'instruct':
        final cmd = InstructCommand(
          text: _requireString(raw, 'text', parent: field),
          confirmed: _requireBool(raw, 'confirmed', parent: field),
        );
        cmd.validate();
        return cmd;
      case 'takeOver':
        final cmd = TakeOverCommand(
          text: _requireString(raw, 'text', parent: field),
          confirmed: _requireBool(raw, 'confirmed', parent: field),
        );
        cmd.validate();
        return cmd;
      case 'setAutonomy':
        final name = _requireString(raw, 'autonomy', parent: field);
        final cmd = SetAutonomyCommand(
          autonomy: Autonomy.values.asNameMap()[name] ??
              (throw InvalidFieldDecodeException(
                field,
                'unknown autonomy `$name`',
              )),
          confirmed: _requireBool(raw, 'confirmed', parent: field),
        );
        cmd.validate();
        return cmd;
      case 'withdraw':
        return const WithdrawCommand();
      case 'leaveUnanswered':
        return LeaveUnansweredCommand(
          sessionRevision: _requireInt(raw, 'sessionRevision', parent: field),
        );
      case 'awaitAnswer':
        return const AwaitAnswerCommand();
      case 'stop':
        return StopCommand(
          confirmed: raw['confirmed'] != null &&
              _requireBool(raw, 'confirmed', parent: field),
        );
      default:
        throw InvalidFieldDecodeException(
          field,
          'unknown command kind `$kind`',
        );
    }
  }
}

final class ApproveCommand extends CommandBody {
  const ApproveCommand({
    required this.requestId,
    required this.requestRevision,
    required this.actionDigest,
    required this.confirmed,
  });

  final String requestId;
  final int requestRevision;
  final String actionDigest;
  final bool confirmed;

  @override
  void validate() {
    validateIdentifier(requestId, field: 'command.requestId');
    if (requestRevision <= 0) {
      throw const InvalidFieldDecodeException(
        'command.requestRevision',
        'must be greater than zero',
      );
    }
    validateActionDigest(actionDigest, field: 'command.actionDigest');
  }

  @override
  Map<String, Object?> toJson() {
    validate();
    return <String, Object?>{
      'kind': 'approve',
      'requestId': requestId,
      'requestRevision': requestRevision,
      'actionDigest': actionDigest,
      'confirmed': confirmed,
    };
  }

  @override
  bool operator ==(Object other) =>
      other is ApproveCommand &&
      other.requestId == requestId &&
      other.requestRevision == requestRevision &&
      other.actionDigest == actionDigest &&
      other.confirmed == confirmed;

  @override
  int get hashCode =>
      Object.hash(requestId, requestRevision, actionDigest, confirmed);
}

/// Approva la richiesta e, finché la sessione dura, ciò che dicono le regole
/// offerte con essa (AD-113).
final class ApproveAlwaysCommand extends CommandBody {
  const ApproveAlwaysCommand({
    required this.requestId,
    required this.requestRevision,
    required this.actionDigest,
    required this.confirmed,
    this.read = false,
  });

  final String requestId;
  final int requestRevision;
  final String actionDigest;
  final bool confirmed;

  /// La persona ha avuto davanti il testo intero (AD-118).
  final bool read;

  @override
  void validate() {
    validateIdentifier(requestId, field: 'command.requestId');
    if (requestRevision <= 0) {
      throw const InvalidFieldDecodeException(
        'command.requestRevision',
        'must be greater than zero',
      );
    }
    validateActionDigest(actionDigest, field: 'command.actionDigest');
  }

  @override
  Map<String, Object?> toJson() {
    validate();
    return <String, Object?>{
      'kind': 'approveAlways',
      'requestId': requestId,
      'requestRevision': requestRevision,
      'actionDigest': actionDigest,
      'confirmed': confirmed,
      if (read) 'read': true,
    };
  }

  @override
  bool operator ==(Object other) =>
      other is ApproveAlwaysCommand &&
      other.requestId == requestId &&
      other.requestRevision == requestRevision &&
      other.actionDigest == actionDigest &&
      other.confirmed == confirmed &&
      other.read == read;

  @override
  int get hashCode =>
      Object.hash(
        'approveAlways',
        requestId,
        requestRevision,
        actionDigest,
        confirmed,
        read,
      );
}

/// Approva una richiesta di cui la persona ha avuto davanti il testo intero,
/// perché la sua riga non la dice tutta (AD-118).
final class ApproveReadCommand extends CommandBody {
  const ApproveReadCommand({
    required this.requestId,
    required this.requestRevision,
    required this.actionDigest,
    required this.confirmed,
  });

  final String requestId;
  final int requestRevision;
  final String actionDigest;
  final bool confirmed;

  @override
  void validate() {
    validateIdentifier(requestId, field: 'command.requestId');
    if (requestRevision <= 0) {
      throw const InvalidFieldDecodeException(
        'command.requestRevision',
        'must be greater than zero',
      );
    }
    validateActionDigest(actionDigest, field: 'command.actionDigest');
  }

  @override
  Map<String, Object?> toJson() {
    validate();
    return <String, Object?>{
      'kind': 'approveRead',
      'requestId': requestId,
      'requestRevision': requestRevision,
      'actionDigest': actionDigest,
      'confirmed': confirmed,
    };
  }

  @override
  bool operator ==(Object other) =>
      other is ApproveReadCommand &&
      other.requestId == requestId &&
      other.requestRevision == requestRevision &&
      other.actionDigest == actionDigest &&
      other.confirmed == confirmed;

  @override
  int get hashCode =>
      Object.hash(
        'approveRead',
        requestId,
        requestRevision,
        actionDigest,
        confirmed,
      );
}

final class RejectCommand extends CommandBody {
  const RejectCommand({
    required this.requestId,
    required this.requestRevision,
    required this.actionDigest,
    required this.confirmed,
    this.reason,
  });

  final String requestId;
  final int requestRevision;
  final String actionDigest;
  final bool confirmed;
  final String? reason;

  @override
  void validate() {
    validateIdentifier(requestId, field: 'command.requestId');
    if (requestRevision <= 0) {
      throw const InvalidFieldDecodeException(
        'command.requestRevision',
        'must be greater than zero',
      );
    }
    validateActionDigest(actionDigest, field: 'command.actionDigest');
    if (reason != null) {
      validateShortText(reason!, field: 'command.reason');
    }
  }

  @override
  Map<String, Object?> toJson() {
    validate();
    return <String, Object?>{
      'kind': 'reject',
      'requestId': requestId,
      'requestRevision': requestRevision,
      'actionDigest': actionDigest,
      'confirmed': confirmed,
      if (reason != null) 'reason': reason,
    };
  }

  @override
  bool operator ==(Object other) =>
      other is RejectCommand &&
      other.requestId == requestId &&
      other.requestRevision == requestRevision &&
      other.actionDigest == actionDigest &&
      other.confirmed == confirmed &&
      other.reason == reason;

  @override
  int get hashCode =>
      Object.hash(requestId, requestRevision, actionDigest, confirmed, reason);
}

final class ReplyCommand extends CommandBody {
  const ReplyCommand({
    required this.requestId,
    required this.requestRevision,
    required this.actionDigest,
    required this.confirmed,
    required this.text,
  });

  final String requestId;
  final int requestRevision;
  final String actionDigest;
  final bool confirmed;
  final String text;

  @override
  void validate() {
    validateIdentifier(requestId, field: 'command.requestId');
    if (requestRevision <= 0) {
      throw const InvalidFieldDecodeException(
        'command.requestRevision',
        'must be greater than zero',
      );
    }
    validateActionDigest(actionDigest, field: 'command.actionDigest');
    validateReplyText(text, field: 'command.text');
  }

  @override
  Map<String, Object?> toJson() {
    validate();
    return <String, Object?>{
      'kind': 'reply',
      'requestId': requestId,
      'requestRevision': requestRevision,
      'actionDigest': actionDigest,
      'confirmed': confirmed,
      'text': text,
    };
  }

  @override
  bool operator ==(Object other) =>
      other is ReplyCommand &&
      other.requestId == requestId &&
      other.requestRevision == requestRevision &&
      other.actionDigest == actionDigest &&
      other.confirmed == confirmed &&
      other.text == text;

  @override
  int get hashCode =>
      Object.hash(requestId, requestRevision, actionDigest, confirmed, text);
}

List<int> _positions(Object? raw) => switch (raw) {
      null => const <int>[],
      final List<Object?> list when list.every((item) => item is int) =>
        List<int>.unmodifiable(list.cast<int>()),
      _ => throw const InvalidFieldDecodeException(
          'command.answers',
          'must name options by position',
        ),
    };

/// La risposta a tutte le domande di una richiesta di input (AD-079).
final class AnswerCommand extends CommandBody {
  const AnswerCommand({
    required this.requestId,
    required this.requestRevision,
    required this.actionDigest,
    required this.confirmed,
    required this.answers,
  });

  final String requestId;
  final int requestRevision;
  final String actionDigest;
  final bool confirmed;
  final List<QuestionAnswer> answers;

  @override
  void validate() {
    validateIdentifier(requestId, field: 'command.requestId');
    if (requestRevision <= 0) {
      throw const InvalidFieldDecodeException(
        'command.requestRevision',
        'must be greater than zero',
      );
    }
    validateActionDigest(actionDigest, field: 'command.actionDigest');
    _validateCount(answers.length, 'command.answers', maxSessionQuestions);
    if (answers.isEmpty) {
      throw const InvalidFieldDecodeException(
        'command.answers',
        'must not be empty',
      );
    }
    for (final answer in answers) {
      answer.validate();
    }
  }

  @override
  Map<String, Object?> toJson() {
    validate();
    return <String, Object?>{
      'kind': 'answer',
      'requestId': requestId,
      'requestRevision': requestRevision,
      'actionDigest': actionDigest,
      'confirmed': confirmed,
      'answers': <Object?>[for (final answer in answers) answer.toJson()],
    };
  }

  @override
  bool operator ==(Object other) =>
      other is AnswerCommand &&
      other.requestId == requestId &&
      other.requestRevision == requestRevision &&
      other.actionDigest == actionDigest &&
      other.confirmed == confirmed &&
      listEquals(other.answers, answers);

  @override
  int get hashCode => Object.hash(
        requestId,
        requestRevision,
        actionDigest,
        confirmed,
        Object.hashAll(answers),
      );
}

/// Un'istruzione che nessuna richiesta attende (AD-079).
final class InstructCommand extends CommandBody {
  const InstructCommand({required this.text, required this.confirmed});

  final String text;
  final bool confirmed;

  @override
  void validate() => validateReplyText(text, field: 'command.text');

  @override
  Map<String, Object?> toJson() {
    validate();
    return <String, Object?>{
      'kind': 'instruct',
      'text': text,
      'confirmed': confirmed,
    };
  }

  @override
  bool operator ==(Object other) =>
      other is InstructCommand &&
      other.text == text &&
      other.confirmed == confirmed;

  @override
  int get hashCode => Object.hash(text, confirmed);
}

/// Un'istruzione che porta in Totum una sessione aperta in un'altra
/// applicazione (AD-099).
final class TakeOverCommand extends CommandBody {
  const TakeOverCommand({required this.text, required this.confirmed});

  final String text;
  final bool confirmed;

  @override
  void validate() => validateReplyText(text, field: 'command.text');

  @override
  Map<String, Object?> toJson() {
    validate();
    return <String, Object?>{
      'kind': 'takeOver',
      'text': text,
      'confirmed': confirmed,
    };
  }

  @override
  bool operator ==(Object other) =>
      other is TakeOverCommand &&
      other.text == text &&
      other.confirmed == confirmed;

  @override
  int get hashCode => Object.hash(TakeOverCommand, text, confirmed);
}

/// Interrompe ciò che la sessione sta facendo.
final class StopCommand extends CommandBody {
  const StopCommand({this.confirmed = false});

  final bool confirmed;

  @override
  void validate() {}

  @override
  Map<String, Object?> toJson() => <String, Object?>{
        'kind': 'stop',
        if (confirmed) 'confirmed': true,
      };

  @override
  bool operator ==(Object other) =>
      other is StopCommand && other.confirmed == confirmed;

  @override
  int get hashCode => Object.hash(StopCommand, confirmed);
}

/// Cambia quanto la sessione fa senza chiedere (AD-112).
final class SetAutonomyCommand extends CommandBody {
  const SetAutonomyCommand({required this.autonomy, required this.confirmed});

  final Autonomy autonomy;
  final bool confirmed;

  @override
  void validate() {
    // Nessuno può chiedere a una sessione di non chiedere più nulla.
    if (autonomy == Autonomy.everything) {
      throw const InvalidFieldDecodeException(
        'command.autonomy',
        'must still ask',
      );
    }
  }

  @override
  Map<String, Object?> toJson() {
    validate();
    return <String, Object?>{
      'kind': 'setAutonomy',
      'autonomy': autonomy.name,
      'confirmed': confirmed,
    };
  }

  @override
  bool operator ==(Object other) =>
      other is SetAutonomyCommand &&
      other.autonomy == autonomy &&
      other.confirmed == confirmed;

  @override
  int get hashCode => Object.hash(SetAutonomyCommand, autonomy, confirmed);
}

/// Ritira l'istruzione che attende la fine del lavoro (AD-092). Non fa fare
/// nulla all'agente, quindi non chiede conferma.
final class WithdrawCommand extends CommandBody {
  const WithdrawCommand();

  @override
  void validate() {}

  @override
  Map<String, Object?> toJson() => <String, Object?>{'kind': 'withdraw'};

  @override
  bool operator ==(Object other) => other is WithdrawCommand;

  @override
  int get hashCode => (WithdrawCommand).hashCode;
}

/// Lascia senza risposta ciò che la sessione chiede (AD-148): il lavoro non
/// aspetta più la persona, su nessun dispositivo, finché l'agente non scrive
/// altro. All'agente non arriva nulla, quindi non chiede conferma.
final class LeaveUnansweredCommand extends CommandBody {
  const LeaveUnansweredCommand({required this.sessionRevision});

  /// La revisione della sessione che la persona aveva davanti.
  final int sessionRevision;

  @override
  void validate() {}

  @override
  Map<String, Object?> toJson() => <String, Object?>{
        'kind': 'leaveUnanswered',
        'sessionRevision': sessionRevision,
      };

  @override
  bool operator ==(Object other) =>
      other is LeaveUnansweredCommand &&
      other.sessionRevision == sessionRevision;

  @override
  int get hashCode => Object.hash(LeaveUnansweredCommand, sessionRevision);
}

/// Ci ripensa: la domanda lasciata torna ad aspettare la persona (AD-148).
final class AwaitAnswerCommand extends CommandBody {
  const AwaitAnswerCommand();

  @override
  void validate() {}

  @override
  Map<String, Object?> toJson() => <String, Object?>{'kind': 'awaitAnswer'};

  @override
  bool operator ==(Object other) => other is AwaitAnswerCommand;

  @override
  int get hashCode => (AwaitAnswerCommand).hashCode;
}

enum CommandState {
  submitted('submitted'),
  accepted('accepted'),
  rejected('rejected'),
  dispatched('dispatched'),
  succeeded('succeeded'),
  failed('failed'),
  outcomeUnknown('outcomeUnknown'),
  cancelled('cancelled'),
  expired('expired');

  const CommandState(this.wireName);
  final String wireName;

  bool get isTerminal => switch (this) {
        CommandState.succeeded ||
        CommandState.failed ||
        CommandState.rejected ||
        CommandState.expired ||
        CommandState.outcomeUnknown =>
          true,
        CommandState.submitted ||
        CommandState.accepted ||
        CommandState.dispatched ||
        CommandState.cancelled =>
          false,
      };

  static CommandState parse(String value, {String field = 'state'}) {
    for (final s in CommandState.values) {
      if (s.wireName == value) return s;
    }
    throw InvalidFieldDecodeException(field, 'unknown command state `$value`');
  }
}

enum ResyncReason {
  invalidCursor('invalidCursor'),
  grantsChanged('grantsChanged'),
  epochChanged('epochChanged'),
  retentionExpired('retentionExpired');

  const ResyncReason(this.wireName);
  final String wireName;

  static ResyncReason parse(String value, {String field = 'reason'}) {
    for (final r in ResyncReason.values) {
      if (r.wireName == value) return r;
    }
    throw InvalidFieldDecodeException(field, 'unknown resync reason `$value`');
  }
}

@immutable
sealed class HubIdentityState {
  const HubIdentityState();

  Map<String, Object?> toJson();

  factory HubIdentityState.fromJson(Object? raw, {String field = 'identity'}) {
    if (raw is! Map<String, Object?>) {
      throw InvalidFieldDecodeException(field, 'must be an object');
    }
    final st = _requireString(raw, 'state', parent: field);
    switch (st) {
      case 'notInitialized':
        return const HubIdentityNotInitialized();
      case 'present':
        final fp = _requireString(raw, 'fingerprint', parent: field);
        validateActionDigest(fp, field: field);
        return HubIdentityPresent(fingerprint: fp);
      default:
        throw InvalidFieldDecodeException(
          field,
          'unknown identity state `$st`',
        );
    }
  }
}

final class HubIdentityNotInitialized extends HubIdentityState {
  const HubIdentityNotInitialized();

  @override
  Map<String, Object?> toJson() =>
      const <String, Object?>{'state': 'notInitialized'};

  @override
  bool operator ==(Object other) => other is HubIdentityNotInitialized;

  @override
  int get hashCode => (HubIdentityNotInitialized).hashCode;
}

final class HubIdentityPresent extends HubIdentityState {
  const HubIdentityPresent({required this.fingerprint});
  final String fingerprint;

  /// Prefisso breve di sola correlazione visiva (D11), mai una chiave.
  String get shortCorrelationId =>
      fingerprint.length <= 16 ? fingerprint : fingerprint.substring(0, 16);

  @override
  Map<String, Object?> toJson() {
    validateActionDigest(fingerprint, field: 'identity.fingerprint');
    return <String, Object?>{
      'state': 'present',
      'fingerprint': fingerprint,
    };
  }

  @override
  bool operator ==(Object other) =>
      other is HubIdentityPresent && other.fingerprint == fingerprint;

  @override
  int get hashCode => fingerprint.hashCode;
}

/// Risultato della decodifica di un documento del protocollo.
///
/// Una versione maggiore futura o uno `schemaVersion` futuro produce sempre
/// [UnsupportedSchemaResult], uno stato esplicito che il client non interpreta.
@immutable
sealed class DecodedProtocolDocument {
  const DecodedProtocolDocument();
}

final class SupportedProtocolDocument extends DecodedProtocolDocument {
  const SupportedProtocolDocument(this.message);
  final ProtocolMessage message;
}

final class UnsupportedSchemaResult extends DecodedProtocolDocument {
  const UnsupportedSchemaResult({
    this.surface,
    this.protocolVersion,
    this.schemaVersion,
    required this.reason,
  });

  final String? surface;
  final ProtocolVersion? protocolVersion;
  final int? schemaVersion;
  final String reason;

  @override
  bool operator ==(Object other) =>
      other is UnsupportedSchemaResult &&
      other.surface == surface &&
      other.protocolVersion == protocolVersion &&
      other.schemaVersion == schemaVersion &&
      other.reason == reason;

  @override
  int get hashCode =>
      Object.hash(surface, protocolVersion, schemaVersion, reason);
}

@immutable
sealed class ProtocolMessage {
  const ProtocolMessage({required this.envelope});

  final Envelope envelope;

  ProtocolMessageType get messageType;

  Map<String, Object?> payloadToJson();

  void validatePayload();

  void validate() {
    validateIdentifier(envelope.id, field: 'id');
    if (envelope.surface != messageType.surface) {
      throw const InvalidFieldDecodeException(
        'surface',
        'does not match message body surface',
      );
    }
    if (envelope.type != messageType.wireName) {
      throw const InvalidFieldDecodeException(
        'type',
        'does not match message body type',
      );
    }
    if (!envelope.version.isValid ||
        envelope.version.major != envelope.surface.supportedMajor) {
      throw InvalidFieldDecodeException(
        'version',
        'major version ${envelope.version.major} is not supported',
      );
    }
    if (envelope.correlationId != null) {
      validateIdentifier(envelope.correlationId!, field: 'correlationId');
    }
    switch (messageType.correlationRule) {
      case CorrelationRule.required:
        if (envelope.correlationId == null) {
          throw const MissingFieldDecodeException('correlationId');
        }
      case CorrelationRule.forbidden:
        if (envelope.correlationId != null) {
          throw const InvalidFieldDecodeException(
            'correlationId',
            'is forbidden on non-response messages',
          );
        }
      case CorrelationRule.optional:
        break;
    }
    validatePayload();
  }

  Map<String, Object?> toJson() {
    validate();
    return <String, Object?>{
      ...envelope.toJson(),
      ...payloadToJson(),
    };
  }
}

final class StreamOpenMessage extends ProtocolMessage {
  const StreamOpenMessage({
    required super.envelope,
    this.cursor,
    this.sessionTexts = false,
    this.devices = false,
    this.hubAddresses = false,
    this.hubRest = false,
    this.hubNotices = false,
    this.agentLooks = false,
    this.quietLine = false,
    this.phoneAlerts = false,
    this.awayKey,
  });

  final String? cursor;

  /// Chiede all'hub anche i testi delle sessioni ([SessionTextsMessage]).
  final bool sessionTexts;

  /// Chiede anche chi altro può comandare gli agenti ([DevicesMessage]).
  final bool devices;

  /// Chiede anche dove si trova il computer ([HubAddressesMessage]).
  final bool hubAddresses;

  /// Chiede anche quando il computer sta per dormire ([HubRestMessage]).
  final bool hubRest;

  /// Chiede anche gli avvisi sul computer ([HubNoticesMessage]).
  final bool hubNotices;

  /// Chiede anche i simboli degli agenti che il computer ricorda
  /// ([AgentLooksMessage]).
  final bool agentLooks;

  /// Dice che il telefono sa tenere una linea silenziosa ([QuietLineMessage]).
  final bool quietLine;

  /// Chiede al computer di farlo suonare con l'app chiusa
  /// ([PhoneAlertsMessage]).
  final bool phoneAlerts;

  /// La chiave pubblica con cui questo telefono si presenta da fuori casa
  /// (AD-106).
  final String? awayKey;

  @override
  ProtocolMessageType get messageType => ProtocolMessageType.streamOpen;

  @override
  void validatePayload() {
    if (cursor != null) {
      validateStreamCursor(cursor!);
    }
  }

  @override
  Map<String, Object?> payloadToJson() => <String, Object?>{
        if (cursor != null) 'cursor': cursor,
        if (sessionTexts) 'sessionTexts': true,
        if (devices) 'devices': true,
        if (hubAddresses) 'hubAddresses': true,
        if (hubRest) 'hubRest': true,
        if (hubNotices) 'hubNotices': true,
        if (agentLooks) 'agentLooks': true,
        if (quietLine) 'quietLine': true,
        if (phoneAlerts) 'phoneAlerts': true,
        if (awayKey != null) 'awayKey': awayKey,
      };

  @override
  bool operator ==(Object other) =>
      other is StreamOpenMessage &&
      other.envelope == envelope &&
      other.cursor == cursor &&
      other.sessionTexts == sessionTexts &&
      other.devices == devices &&
      other.hubAddresses == hubAddresses &&
      other.hubRest == hubRest &&
      other.hubNotices == hubNotices &&
      other.agentLooks == agentLooks &&
      other.quietLine == quietLine &&
      other.phoneAlerts == phoneAlerts &&
      other.awayKey == awayKey;

  @override
  int get hashCode =>
      Object.hash(
        envelope,
        cursor,
        sessionTexts,
        devices,
        hubAddresses,
        hubRest,
        hubNotices,
        agentLooks,
        quietLine,
        phoneAlerts,
        awayKey,
      );
}

final class StreamSnapshotMessage extends ProtocolMessage {
  const StreamSnapshotMessage({
    required super.envelope,
    required this.events,
    required this.isFinal,
    this.cursor,
  });

  final List<ProtocolMessage> events;
  final bool isFinal;
  final String? cursor;

  @override
  ProtocolMessageType get messageType => ProtocolMessageType.streamSnapshot;

  @override
  void validatePayload() {
    if (events.length > maxSnapshotEvents) {
      throw LimitExceededDecodeException(
        field: 'events',
        limit: maxSnapshotEvents,
        found: events.length,
      );
    }
    for (final event in events) {
      _validateEmbeddedStreamDocument(event, field: 'events');
    }
    if (isFinal && cursor == null) {
      throw const InvalidFieldDecodeException(
        'cursor',
        'is required on final snapshot part',
      );
    }
    if (!isFinal && cursor != null) {
      throw const InvalidFieldDecodeException(
        'cursor',
        'is forbidden on non-final snapshot part',
      );
    }
    if (cursor != null) {
      validateStreamCursor(cursor!);
    }
  }

  @override
  Map<String, Object?> payloadToJson() => <String, Object?>{
        'events': events.map((e) => e.toJson()).toList(),
        'final': isFinal,
        if (cursor != null) 'cursor': cursor,
      };

  @override
  bool operator ==(Object other) =>
      other is StreamSnapshotMessage &&
      other.envelope == envelope &&
      listEquals(other.events, events) &&
      other.isFinal == isFinal &&
      other.cursor == cursor;

  @override
  int get hashCode =>
      Object.hash(envelope, Object.hashAll(events), isFinal, cursor);
}

final class StreamResumedMessage extends ProtocolMessage {
  const StreamResumedMessage({
    required super.envelope,
    required this.cursor,
    required this.upToDate,
  });

  final String cursor;
  final bool upToDate;

  @override
  ProtocolMessageType get messageType => ProtocolMessageType.streamResumed;

  @override
  void validatePayload() {
    validateStreamCursor(cursor);
  }

  @override
  Map<String, Object?> payloadToJson() => <String, Object?>{
        'cursor': cursor,
        'upToDate': upToDate,
      };

  @override
  bool operator ==(Object other) =>
      other is StreamResumedMessage &&
      other.envelope == envelope &&
      other.cursor == cursor &&
      other.upToDate == upToDate;

  @override
  int get hashCode => Object.hash(envelope, cursor, upToDate);
}

final class ResyncRequiredMessage extends ProtocolMessage {
  const ResyncRequiredMessage({
    required super.envelope,
    required this.reason,
  });

  final ResyncReason reason;

  @override
  ProtocolMessageType get messageType => ProtocolMessageType.resyncRequired;

  @override
  void validatePayload() {}

  @override
  Map<String, Object?> payloadToJson() => <String, Object?>{
        'reason': reason.wireName,
      };

  @override
  bool operator ==(Object other) =>
      other is ResyncRequiredMessage &&
      other.envelope == envelope &&
      other.reason == reason;

  @override
  int get hashCode => Object.hash(envelope, reason);
}

final class StreamDeliveryMessage extends ProtocolMessage {
  const StreamDeliveryMessage({
    required super.envelope,
    required this.seq,
    required this.cursor,
    required this.message,
  });

  final int seq;
  final String cursor;
  final ProtocolMessage message;

  @override
  ProtocolMessageType get messageType => ProtocolMessageType.streamDelivery;

  @override
  void validatePayload() {
    if (seq <= 0) {
      throw const InvalidFieldDecodeException(
        'seq',
        'must be greater than zero',
      );
    }
    validateStreamCursor(cursor);
    _validateEmbeddedStreamDocument(message, field: 'message');
  }

  @override
  Map<String, Object?> payloadToJson() => <String, Object?>{
        'seq': seq,
        'cursor': cursor,
        'message': message.toJson(),
      };

  @override
  bool operator ==(Object other) =>
      other is StreamDeliveryMessage &&
      other.envelope == envelope &&
      other.seq == seq &&
      other.cursor == cursor &&
      other.message == message;

  @override
  int get hashCode => Object.hash(envelope, seq, cursor, message);
}

final class HeartbeatMessage extends ProtocolMessage {
  const HeartbeatMessage({
    required super.envelope,
    required this.upToDate,
    this.cursor,
  });

  final String? cursor;
  final bool upToDate;

  @override
  ProtocolMessageType get messageType => ProtocolMessageType.heartbeat;

  @override
  void validatePayload() {
    if (cursor != null) {
      validateStreamCursor(cursor!);
    }
  }

  @override
  Map<String, Object?> payloadToJson() => <String, Object?>{
        if (cursor != null) 'cursor': cursor,
        'upToDate': upToDate,
      };

  @override
  bool operator ==(Object other) =>
      other is HeartbeatMessage &&
      other.envelope == envelope &&
      other.cursor == cursor &&
      other.upToDate == upToDate;

  @override
  int get hashCode => Object.hash(envelope, cursor, upToDate);
}

final class SessionUpdateMessage extends ProtocolMessage {
  const SessionUpdateMessage({
    required super.envelope,
    required this.session,
  });

  final SessionView session;

  @override
  ProtocolMessageType get messageType => ProtocolMessageType.sessionUpdate;

  @override
  void validatePayload() {
    session.validate();
  }

  @override
  Map<String, Object?> payloadToJson() => <String, Object?>{
        'session': session.toJson(),
      };

  @override
  bool operator ==(Object other) =>
      other is SessionUpdateMessage &&
      other.envelope == envelope &&
      other.session == session;

  @override
  int get hashCode => Object.hash(envelope, session);
}

final class RequestUpdateMessage extends ProtocolMessage {
  const RequestUpdateMessage({
    required super.envelope,
    required this.request,
    required this.state,
    required this.revision,
  });

  final RequestDescriptor request;
  final RequestState state;
  final int revision;

  @override
  ProtocolMessageType get messageType => ProtocolMessageType.requestUpdate;

  @override
  void validatePayload() {
    if (revision <= 0) {
      throw const InvalidFieldDecodeException(
        'revision',
        'must be greater than zero',
      );
    }
    request.validate();
  }

  @override
  Map<String, Object?> payloadToJson() => <String, Object?>{
        'request': request.toJson(),
        'state': state.wireName,
        'revision': revision,
      };

  @override
  bool operator ==(Object other) =>
      other is RequestUpdateMessage &&
      other.envelope == envelope &&
      other.request == request &&
      other.state == state &&
      other.revision == revision;

  @override
  int get hashCode => Object.hash(envelope, request, state, revision);
}

final class CommandSubmitMessage extends ProtocolMessage {
  const CommandSubmitMessage({
    required super.envelope,
    required this.commandId,
    required this.sessionId,
    required this.command,
    this.expiresAtUnixMs,
  });

  final String commandId;
  final String sessionId;
  final int? expiresAtUnixMs;
  final CommandBody command;

  @override
  ProtocolMessageType get messageType => ProtocolMessageType.commandSubmit;

  @override
  void validatePayload() {
    validateIdentifier(commandId, field: 'commandId');
    validateIdentifier(sessionId, field: 'sessionId');
    if (expiresAtUnixMs != null && expiresAtUnixMs! <= 0) {
      throw const InvalidFieldDecodeException(
        'expiresAtUnixMs',
        'must be greater than zero',
      );
    }
    command.validate();
  }

  @override
  Map<String, Object?> payloadToJson() => <String, Object?>{
        'commandId': commandId,
        'sessionId': sessionId,
        if (expiresAtUnixMs != null) 'expiresAtUnixMs': expiresAtUnixMs,
        'command': command.toJson(),
      };

  @override
  bool operator ==(Object other) =>
      other is CommandSubmitMessage &&
      other.envelope == envelope &&
      other.commandId == commandId &&
      other.sessionId == sessionId &&
      other.expiresAtUnixMs == expiresAtUnixMs &&
      other.command == command;

  @override
  int get hashCode => Object.hash(
        envelope,
        commandId,
        sessionId,
        expiresAtUnixMs,
        command,
      );
}

final class CommandReceiptBody {
  const CommandReceiptBody({
    required this.commandId,
    required this.state,
    this.outcome,
    this.error,
    this.sessionId,
  });

  final String commandId;
  final CommandState state;
  final OperationOutcome? outcome;
  final ProtocolError? error;

  /// Identificatore **Totum** della sessione nata da un avvio (AD-059): è
  /// presente soltanto negli stati finali `succeeded`, `failed` e
  /// `outcomeUnknown`, quando l'adapter ha dichiarato la sessione. Le ricevute
  /// di una decisione non lo portano.
  final String? sessionId;

  /// Stati in cui una ricevuta può nominare la sessione nata da un avvio.
  static const Set<CommandState> statesWithSession = {
    CommandState.succeeded,
    CommandState.failed,
    CommandState.outcomeUnknown,
  };

  void validate() {
    validateIdentifier(commandId, field: 'commandId');
    final refused =
        state == CommandState.rejected || state == CommandState.expired;
    final resolved = statesWithSession.contains(state);
    if (refused != (error != null)) {
      throw const InvalidFieldDecodeException(
        'error',
        'is present only for rejected or expired commands',
      );
    }
    if (resolved != (outcome != null)) {
      throw const InvalidFieldDecodeException(
        'outcome',
        'is present only for resolved commands',
      );
    }
    if (sessionId != null) {
      if (!resolved) {
        throw const InvalidFieldDecodeException(
          'sessionId',
          'is present only for a resolved command',
        );
      }
      validateIdentifier(sessionId!, field: 'sessionId');
    }
    error?.validate();
    if (outcome != null) {
      final matches = switch ((state, outcome!)) {
        (CommandState.succeeded, OperationSucceeded()) => true,
        (CommandState.failed, OperationFailed()) => true,
        (CommandState.outcomeUnknown, OperationOutcomeUnknown()) => true,
        _ => false,
      };
      if (!matches) {
        throw const InvalidFieldDecodeException(
          'outcome',
          'does not match command state',
        );
      }
    }
  }

  Map<String, Object?> toJson() {
    validate();
    return <String, Object?>{
      'commandId': commandId,
      'state': state.wireName,
      if (outcome != null) 'outcome': outcome!.toJson(),
      if (error != null) 'error': error!.toJson(),
      if (sessionId != null) 'sessionId': sessionId,
    };
  }

  factory CommandReceiptBody.fromJson(Map<String, Object?> raw) {
    final commandId = _requireString(raw, 'commandId');
    final state = CommandState.parse(_requireString(raw, 'state'));
    final outcomeRaw = raw['outcome'];
    final outcome =
        outcomeRaw == null ? null : OperationOutcome.fromJson(outcomeRaw);
    final errorRaw = raw['error'];
    final error = errorRaw == null ? null : ProtocolError.fromJson(errorRaw);
    final body = CommandReceiptBody(
      commandId: commandId,
      state: state,
      outcome: outcome,
      error: error,
      sessionId: _optionalString(raw, 'sessionId'),
    );
    body.validate();
    return body;
  }

  @override
  bool operator ==(Object other) =>
      other is CommandReceiptBody &&
      other.commandId == commandId &&
      other.state == state &&
      other.outcome == outcome &&
      other.error == error &&
      other.sessionId == sessionId;

  @override
  int get hashCode => Object.hash(commandId, state, outcome, error, sessionId);
}

final class CommandReceiptMessage extends ProtocolMessage {
  const CommandReceiptMessage({
    required super.envelope,
    required this.receipt,
  });

  final CommandReceiptBody receipt;

  String get commandId => receipt.commandId;
  CommandState get state => receipt.state;
  OperationOutcome? get outcome => receipt.outcome;
  ProtocolError? get error => receipt.error;

  /// Sessione nata da un avvio, se la ricevuta la nomina (AD-059).
  String? get sessionId => receipt.sessionId;

  @override
  ProtocolMessageType get messageType => ProtocolMessageType.commandReceipt;

  @override
  void validatePayload() {
    receipt.validate();
  }

  @override
  Map<String, Object?> payloadToJson() => receipt.toJson();

  @override
  bool operator ==(Object other) =>
      other is CommandReceiptMessage &&
      other.envelope == envelope &&
      other.receipt == receipt;

  @override
  int get hashCode => Object.hash(envelope, receipt);
}

final class CommandLookupMessage extends ProtocolMessage {
  const CommandLookupMessage({
    required super.envelope,
    required this.commandId,
  });

  final String commandId;

  @override
  ProtocolMessageType get messageType => ProtocolMessageType.commandLookup;

  @override
  void validatePayload() {
    validateIdentifier(commandId, field: 'commandId');
  }

  @override
  Map<String, Object?> payloadToJson() => <String, Object?>{
        'commandId': commandId,
      };

  @override
  bool operator ==(Object other) =>
      other is CommandLookupMessage &&
      other.envelope == envelope &&
      other.commandId == commandId;

  @override
  int get hashCode => Object.hash(envelope, commandId);
}

final class CommandLookupResultMessage extends ProtocolMessage {
  const CommandLookupResultMessage({
    required super.envelope,
    required this.commandId,
    this.foundReceipt,
  });

  final String commandId;
  final CommandReceiptBody? foundReceipt;

  bool get isFound => foundReceipt != null;

  @override
  ProtocolMessageType get messageType => ProtocolMessageType.commandLookupResult;

  @override
  void validatePayload() {
    validateIdentifier(commandId, field: 'commandId');
    if (foundReceipt != null) {
      foundReceipt!.validate();
      if (foundReceipt!.commandId != commandId) {
        throw const InvalidFieldDecodeException(
          'result.commandId',
          'does not match looked-up commandId',
        );
      }
    }
  }

  @override
  Map<String, Object?> payloadToJson() => <String, Object?>{
        'commandId': commandId,
        'result': foundReceipt == null
            ? const <String, Object?>{'result': 'notFound'}
            : <String, Object?>{
                'result': 'found',
                'receipt': foundReceipt!.toJson(),
              },
      };

  @override
  bool operator ==(Object other) =>
      other is CommandLookupResultMessage &&
      other.envelope == envelope &&
      other.commandId == commandId &&
      other.foundReceipt == foundReceipt;

  @override
  int get hashCode => Object.hash(envelope, commandId, foundReceipt);
}

/// Azione concessa a un controller che non è una decisione su una richiesta
/// dell'agente (AD-059). Oggi il solo valore è `startSession`.
///
/// Un'azione vive nell'insieme `actions` dei grant, distinto dai `kinds` delle
/// richieste: un avvio non è una richiesta `approval` o `input`. Un insieme
/// vuoto non consente nulla, ed è quello con cui nasce un controller appena
/// associato.
enum ControllerAction {
  startSession('startSession');

  const ControllerAction(this.wireName);
  final String wireName;

  /// L'azione con questo nome sul filo, oppure `null` se non è conosciuta.
  static ControllerAction? parse(String value) {
    for (final action in ControllerAction.values) {
      if (action.wireName == value) return action;
    }
    return null;
  }
}

/// Voce di un `projectList`: un progetto in cui il controller può avviare una
/// sessione (AD-059).
///
/// `agents` elenca gli agenti che da quel progetto possono partire, in ordine
/// e distinti, anche nessuno. `label` è facoltativa: un'etichetta da mostrare
/// al posto dell'identificativo. Nessun percorso sale mai verso il
/// controller: qui stanno soltanto identificativi ed etichette.
@immutable
final class ProjectSummary {
  const ProjectSummary({
    required this.projectId,
    required this.agents,
    this.label,
  });

  final String projectId;
  final String? label;
  final List<String> agents;

  /// Etichetta da mostrare: quella dell'elenco oppure l'identificativo.
  String get displayName => label ?? projectId;

  void validate() {
    validateProjectId(projectId, field: 'projects.projectId');
    if (label != null) {
      validateShortText(label!, field: 'projects.label');
    }
    _validateAgents(agents, 'projects.agents');
  }

  Map<String, Object?> toJson() {
    validate();
    return <String, Object?>{
      'projectId': projectId,
      if (label != null) 'label': label,
      'agents': agents,
    };
  }

  factory ProjectSummary.fromJson(Object? raw) {
    const field = 'projects';
    if (raw is! Map<String, Object?>) {
      throw InvalidFieldDecodeException(field, 'entry must be an object');
    }
    final entry = ProjectSummary(
      projectId: _requireString(raw, 'projectId', parent: field),
      label: _optionalString(raw, 'label', parent: field),
      agents: _readAgents(raw, field),
    );
    entry.validate();
    return entry;
  }

  @override
  bool operator ==(Object other) =>
      other is ProjectSummary &&
      other.projectId == projectId &&
      other.label == label &&
      listEquals(other.agents, agents);

  @override
  int get hashCode => Object.hash(projectId, label, Object.hashAll(agents));
}

List<String> _readAgents(Map<String, Object?> raw, String parent) {
  final field = '$parent.agents';
  final rawAgents = _requireList(raw, 'agents', parent: parent);
  if (rawAgents.length > maxProjectAgents) {
    throw LimitExceededDecodeException(
      field: field,
      limit: maxProjectAgents,
      found: rawAgents.length,
    );
  }
  return List<String>.unmodifiable(<String>[
    for (final agent in rawAgents)
      if (agent is String)
        agent
      else
        throw InvalidFieldDecodeException(field, 'each agent must be a string'),
  ]);
}

void _validateAgents(List<String> agents, String field) {
  if (agents.length > maxProjectAgents) {
    throw LimitExceededDecodeException(
      field: field,
      limit: maxProjectAgents,
      found: agents.length,
    );
  }
  String? previous;
  for (final agent in agents) {
    validateIdentifier(agent, field: field);
    if (previous != null && previous.compareTo(agent) >= 0) {
      throw InvalidFieldDecodeException(
        field,
        'must list distinct agents in ascending order',
      );
    }
    previous = agent;
  }
}

/// Se da questo telefono può nascere un progetto (AD-093).
@immutable
final class NewProjects {
  const NewProjects({required this.approved, required this.agents});

  /// Falso finché sul computer non si approva la cartella che li contiene.
  final bool approved;

  /// Gli agenti che si possono avviare: si sanno anche senza progetti.
  final List<String> agents;

  void validate() => _validateAgents(agents, 'newProjects.agents');

  Map<String, Object?> toJson() => <String, Object?>{
        'approved': approved,
        'agents': agents,
      };

  static NewProjects? read(Map<String, Object?> doc) {
    const field = 'newProjects';
    final raw = doc[field];
    if (raw == null) return null;
    if (raw is! Map<String, Object?>) {
      throw const InvalidFieldDecodeException(field, 'must be an object');
    }
    return NewProjects(
      approved: _requireBool(raw, 'approved'),
      agents: _readAgents(raw, field),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is NewProjects &&
      other.approved == approved &&
      listEquals(other.agents, agents);

  @override
  int get hashCode => Object.hash(approved, Object.hashAll(agents));
}

/// Perché un progetto nuovo non è nato (AD-093).
enum NewProjectRefusal {
  denied,
  notApproved,
  folderMissing,
  invalidName,
  nameTaken,
  tooMany,
  failed;

  /// Un motivo che questa versione non conosce resta un rifiuto: non deve
  /// far cadere il canale.
  static NewProjectRefusal? read(String? wire) => wire == null
      ? null
      : values.asNameMap()[wire] ?? NewProjectRefusal.failed;
}

/// Crea una cartella per un progetto nuovo, controller → hub (AD-093): un
/// nome, mai un percorso.
final class CreateProjectMessage extends ProtocolMessage {
  const CreateProjectMessage({
    required super.envelope,
    required this.name,
    required this.confirmed,
  });

  final String name;
  final bool confirmed;

  @override
  ProtocolMessageType get messageType => ProtocolMessageType.createProject;

  @override
  void validatePayload() => validateShortText(name, field: 'name');

  @override
  Map<String, Object?> payloadToJson() => <String, Object?>{
        'name': name,
        'confirmed': confirmed,
      };
}

/// Risposta a [CreateProjectMessage]: il progetto, oppure perché non c'è.
final class ProjectCreatedMessage extends ProtocolMessage {
  const ProjectCreatedMessage({
    required super.envelope,
    this.projectId,
    this.refusal,
  });

  final String? projectId;
  final NewProjectRefusal? refusal;

  @override
  ProtocolMessageType get messageType => ProtocolMessageType.projectCreated;

  @override
  void validatePayload() {
    if ((projectId == null) == (refusal == null)) {
      throw const InvalidFieldDecodeException(
        'projectId',
        'must be present exactly when there is no refusal',
      );
    }
    if (projectId != null) validateProjectId(projectId!, field: 'projectId');
  }

  @override
  Map<String, Object?> payloadToJson() => <String, Object?>{
        if (projectId != null) 'projectId': projectId,
        if (refusal != null) 'refusal': refusal!.name,
      };
}

/// Avvio di una nuova sessione, controller → hub (AD-059).
///
/// È un comando a tutti gli effetti — condivide con `commandSubmit` lo spazio
/// degli identificativi, le ricevute, la consultazione e l'idempotenza — ma
/// non nomina una sessione, perché all'avvio non esiste ancora: nomina
/// l'agente, un progetto dell'elenco locale e il primo prompt. Il telefono non
/// sceglie mai un percorso: `projectId` è un identificativo opaco che l'hub
/// risolve da sé. `confirmed` è la conferma esplicita che un avvio, sempre di
/// classe `high`, richiede.
final class StartSessionMessage extends ProtocolMessage {
  const StartSessionMessage({
    required super.envelope,
    required this.commandId,
    required this.productId,
    required this.projectId,
    required this.prompt,
    required this.confirmed,
    this.expiresAtUnixMs,
  });

  final String commandId;
  final String productId;

  /// Un identificativo dell'elenco locale, mai un percorso.
  final String projectId;

  /// Il primo prompt: la stessa regola del testo di `reply`.
  final String prompt;
  final bool confirmed;
  final int? expiresAtUnixMs;

  @override
  ProtocolMessageType get messageType => ProtocolMessageType.startSession;

  @override
  void validatePayload() {
    validateIdentifier(commandId, field: 'commandId');
    validateIdentifier(productId, field: 'productId');
    validateIdentifier(projectId, field: 'projectId');
    validateReplyText(prompt, field: 'prompt');
    if (expiresAtUnixMs != null && expiresAtUnixMs! <= 0) {
      throw const InvalidFieldDecodeException(
        'expiresAtUnixMs',
        'must be greater than zero',
      );
    }
  }

  @override
  Map<String, Object?> payloadToJson() => <String, Object?>{
        'commandId': commandId,
        'productId': productId,
        'projectId': projectId,
        'prompt': prompt,
        'confirmed': confirmed,
        if (expiresAtUnixMs != null) 'expiresAtUnixMs': expiresAtUnixMs,
      };

  @override
  bool operator ==(Object other) =>
      other is StartSessionMessage &&
      other.envelope == envelope &&
      other.commandId == commandId &&
      other.productId == productId &&
      other.projectId == projectId &&
      other.prompt == prompt &&
      other.confirmed == confirmed &&
      other.expiresAtUnixMs == expiresAtUnixMs;

  @override
  int get hashCode => Object.hash(
        envelope,
        commandId,
        productId,
        projectId,
        prompt,
        confirmed,
        expiresAtUnixMs,
      );
}

/// Richiesta dell'elenco dei progetti in cui il controller può avviare una
/// sessione (AD-059). Non ha campi; un campo sconosciuto si ignora.
final class ListProjectsMessage extends ProtocolMessage {
  const ListProjectsMessage({required super.envelope});

  @override
  ProtocolMessageType get messageType => ProtocolMessageType.listProjects;

  @override
  void validatePayload() {}

  @override
  Map<String, Object?> payloadToJson() => const <String, Object?>{};

  @override
  bool operator ==(Object other) =>
      other is ListProjectsMessage && other.envelope == envelope;

  @override
  int get hashCode => envelope.hashCode;
}

/// Risposta a [ListProjectsMessage] (AD-059): dove il controller può avviare
/// una sessione. La correlazione è l'`id` della richiesta.
///
/// Le voci sono al più [maxListedProjects], in ordine di `projectId` e
/// distinte; `truncated` dice che qualcuna resta fuori. Un elenco vuoto è la
/// risposta a chi non ha l'azione. Nulla si journala e nessun percorso viaggia
/// in questo messaggio.
final class ProjectListMessage extends ProtocolMessage {
  const ProjectListMessage({
    required super.envelope,
    required this.projects,
    required this.truncated,
    this.newProjects,
  });

  final List<ProjectSummary> projects;
  final bool truncated;

  /// Assente se da qui non possono nascere progetti, o se il computer ha una
  /// versione che non lo sa fare.
  final NewProjects? newProjects;

  @override
  ProtocolMessageType get messageType => ProtocolMessageType.projectList;

  @override
  void validatePayload() {
    _validateProjectList(projects);
    newProjects?.validate();
  }

  @override
  Map<String, Object?> payloadToJson() => <String, Object?>{
        'projects': projects.map((project) => project.toJson()).toList(),
        'truncated': truncated,
        if (newProjects != null) 'newProjects': newProjects!.toJson(),
      };

  @override
  bool operator ==(Object other) =>
      other is ProjectListMessage &&
      other.envelope == envelope &&
      listEquals(other.projects, projects) &&
      other.truncated == truncated &&
      other.newProjects == newProjects;

  @override
  int get hashCode =>
      Object.hash(envelope, Object.hashAll(projects), truncated, newProjects);
}

/// Una risposta proposta da una domanda dell'agente.
@immutable
final class QuestionOption {
  const QuestionOption({required this.label, this.description});

  final String label;
  final String? description;

  @override
  bool operator ==(Object other) =>
      other is QuestionOption &&
      other.label == label &&
      other.description == description;

  @override
  int get hashCode => Object.hash(label, description);

  @override
  String toString() => 'QuestionOption';
}

/// Una domanda dell'agente con le risposte che propone. Non è una richiesta:
/// finché il contratto non sa consegnare una scelta, si risponde sul computer.
@immutable
final class SessionQuestion {
  const SessionQuestion({
    required this.text,
    this.options = const <QuestionOption>[],
    this.multiSelect,
    this.freeAnswer = false,
  });

  final String text;
  final List<QuestionOption> options;
  final bool? multiSelect;

  /// Vero se accetta anche una risposta scritta, diversa da quelle proposte.
  final bool freeAnswer;

  factory SessionQuestion.fromJson(Map<String, Object?> item) =>
      SessionQuestion(
        text: _requireString(item, 'text', parent: 'questions'),
        options: List<QuestionOption>.unmodifiable(<QuestionOption>[
          for (final option in _optionalEntries(item, 'options'))
            QuestionOption(
              label: _requireString(option, 'label', parent: 'options'),
              description: _optionalString(option, 'description'),
            ),
        ]),
        multiSelect:
            item['multiSelect'] == null ? null : _requireBool(item, 'multiSelect'),
        freeAnswer:
            item['freeAnswer'] != null && _requireBool(item, 'freeAnswer'),
      );

  Map<String, Object?> toJson() => <String, Object?>{
        'text': text,
        if (options.isNotEmpty)
          'options': <Object?>[
            for (final option in options)
              <String, Object?>{
                'label': option.label,
                if (option.description != null)
                  'description': option.description,
              },
          ],
        if (multiSelect != null) 'multiSelect': multiSelect,
        if (freeAnswer) 'freeAnswer': true,
      };

  @override
  bool operator ==(Object other) =>
      other is SessionQuestion &&
      other.text == text &&
      listEquals(other.options, options) &&
      other.multiSelect == multiSelect &&
      other.freeAnswer == freeAnswer;

  @override
  int get hashCode =>
      Object.hash(text, Object.hashAll(options), multiSelect, freeAnswer);

  @override
  String toString() => 'SessionQuestion(${options.length} options)';
}

/// La risposta a una domanda (AD-079): le scelte, per posizione fra quelle
/// proposte, e ciò che la persona ha scritto. Almeno una delle due c'è.
@immutable
final class QuestionAnswer {
  const QuestionAnswer({this.options = const <int>[], this.text});

  final List<int> options;
  final String? text;

  void validate() {
    const field = 'command.answers';
    if (options.isEmpty && text == null) {
      throw const InvalidFieldDecodeException(
        field,
        'must answer every question',
      );
    }
    if (options.toSet().length != options.length ||
        options.any((o) => o < 0 || o >= maxQuestionOptions)) {
      throw const InvalidFieldDecodeException(
        field,
        'must name distinct proposed options',
      );
    }
    if (text != null) validateReplyText(text!, field: field);
  }

  Map<String, Object?> toJson() => <String, Object?>{
        if (options.isNotEmpty) 'options': options,
        if (text != null) 'text': text,
      };

  @override
  bool operator ==(Object other) =>
      other is QuestionAnswer &&
      listEquals(other.options, options) &&
      other.text == text;

  @override
  int get hashCode => Object.hash(Object.hashAll(options), text);

  @override
  String toString() => 'QuestionAnswer(${options.length} options)';
}

enum QueuedInstruction {
  /// L'agente la prenderà da sé.
  waiting,

  /// Non è partita e non partirà: il lavoro si è fermato prima.
  lost;

  /// Un valore che non si conosce non si mostra.
  static QueuedInstruction? parse(String? raw) =>
      values.where((value) => value.name == raw).firstOrNull;
}

/// Che cosa attende un messaggio per partire (AD-123).
enum QueuedFor {
  /// Che l'agente finisca.
  nextTurn,

  /// Che l'applicazione che tiene la chat la lasci.
  release;

  /// Un valore che non si conosce non si mostra.
  static QueuedFor? parse(String? raw) =>
      values.where((value) => value.name == raw).firstOrNull;
}

/// Che genere di cosa sta facendo l'agente. La frase la compone l'app, nella
/// lingua di chi legge.
enum ActivityKind {
  read,
  edit,
  execute,
  search,
  fetch,
  delegate,

  /// Il modello non ha risposto e l'agente sta riprovando.
  retry,
  other;

  /// Un genere che questa versione non conosce vale [other]: la riga resta
  /// leggibile e il canale resta aperto.
  static ActivityKind parse(String raw) => values.firstWhere(
        (kind) => kind.name == raw,
        orElse: () => ActivityKind.other,
      );
}

/// L'attività corrente di un agente: c'è soltanto mentre dura.
@immutable
final class SessionActivity {
  const SessionActivity({
    required this.kind,
    required this.startedAtUnixMs,
    this.target,
    this.description,
    this.program,
  });

  final ActivityKind kind;

  /// Su che cosa: il nome del file, il comando, il testo cercato.
  final String? target;

  /// Che cosa fa, con le parole dell'agente.
  final String? description;

  /// Di un comando, il solo programma.
  final String? program;
  final int startedAtUnixMs;

  @override
  bool operator ==(Object other) =>
      other is SessionActivity &&
      other.kind == kind &&
      other.target == target &&
      other.description == description &&
      other.program == program &&
      other.startedAtUnixMs == startedAtUnixMs;

  @override
  int get hashCode => Object.hash(kind, target, description, program, startedAtUnixMs);

  @override
  String toString() => 'SessionActivity(${kind.name})';
}

/// Quanto un agente fa senza chiedere, all'ultimo segno di vita (AD-083).
enum Autonomy {
  /// Prepara un piano, e non cambia nulla.
  plans,

  /// Chiede secondo le sue regole di sempre.
  asks,

  /// Modifica i file senza chiedere.
  edits,

  /// Decide da sé che cosa chiedere.
  automatic,

  /// Non chiede nulla.
  everything;

  /// Un grado che questa versione non conosce vale [automatic]: meglio un
  /// avviso di troppo.
  static Autonomy parse(String raw) => values.firstWhere(
        (value) => value.name == raw,
        orElse: () => Autonomy.automatic,
      );
}

/// Quanto la sessione fa senza chiedere, dove da qui lo si può cambiare
/// (AD-112).
@immutable
final class SessionAutonomy {
  const SessionAutonomy({
    required this.now,
    required this.choices,
    this.lowered = false,
    this.uncertain = false,
  });

  /// `null` se è una che qui non ha nome.
  final Autonomy? now;

  /// Quelle fra cui scegliere, da chi chiede di più a chi chiede di meno.
  final List<Autonomy> choices;

  /// Vero se prima di passare a Totum non chiedeva nulla: quello non passa.
  final bool lowered;

  /// Vero se [now] è la più stretta, scelta perché quella che la chat aveva
  /// non si è letta con certezza.
  final bool uncertain;

  /// Vero se il computer non riconosce la modalità: finché non se ne sceglie
  /// una, da qui non parte nulla.
  bool get isUnknown => now == null && uncertain;

  /// Vero se con [wanted] farebbe più di adesso senza chiedere. Se non si sa
  /// quanto fa adesso, è di più; se è un'ipotesi, lo è anche confermarla,
  /// tranne la più stretta.
  bool widens(Autonomy wanted) =>
      now == null ||
      wanted.index > now!.index ||
      uncertain && wanted == now && wanted != Autonomy.plans;

  @override
  bool operator ==(Object other) =>
      other is SessionAutonomy &&
      other.now == now &&
      listEquals(other.choices, choices) &&
      other.lowered == lowered &&
      other.uncertain == uncertain;

  @override
  int get hashCode =>
      Object.hash(now, Object.hashAll(choices), lowered, uncertain);
}

/// In fondo alla descrizione di una richiesta che non dice tutto ciò che si
/// approverebbe (AD-118).
const String notWhole = ' [not all shown]';

/// Vero se [description] basta per decidere. Riconosce anche una riga
/// accorciata da un computer che non lo dice ancora.
bool saysAll(String description) =>
    !description.endsWith(notWhole) &&
    !(description.contains('…') && description.runes.length >= 256);

/// [description] come si mostra: il segno lo dicono i tasti.
String shownAction(String description) => description.endsWith(notWhole)
    ? description.substring(0, description.length - notWhole.length)
    : description;

/// Ciò che una richiesta farebbe, per intero e con i suoi a capo (AD-118).
@immutable
final class WholeText {
  const WholeText({required this.text, this.covered = false});

  final String text;

  /// Vero se al posto di qualche segreto si legge «•••».
  final bool covered;

  @override
  bool operator ==(Object other) =>
      other is WholeText && other.text == text && other.covered == covered;

  @override
  int get hashCode => Object.hash(text, covered);
}

/// Quello che non si capisce non si mostra, e allora non si approva.
Map<String, WholeText> _requestTexts(Object? raw) => <String, WholeText>{
  if (raw is List<Object?>)
    for (final item in raw)
      if (item case {
        'requestId': final String id,
        'whole': {'text': final String text} && final Map<String, Object?> whole,
      })
        id: WholeText(text: text, covered: whole['covered'] == true),
};

/// Quello che non si capisce per intero non si offre.
LastingApproval? _lasting(Object? raw) {
  if (raw is! Map<String, Object?>) return null;
  final requestId = raw['requestId'];
  final rules = raw['rules'];
  if (requestId is! String || rules is! List<Object?>) return null;
  final lines = rules.whereType<String>().where((it) => it.isNotEmpty).toList();
  if (lines.isEmpty || lines.length != rules.length) return null;
  return LastingApproval(requestId: requestId, rules: lines);
}

/// Che cosa la sessione smetterebbe di chiedere, finché dura, se si approva
/// [requestId] «sempre» (AD-113).
@immutable
final class LastingApproval {
  const LastingApproval({required this.requestId, required this.rules});

  final String requestId;

  /// Le regole per intero, come le scrive l'agente.
  final List<String> rules;

  @override
  bool operator ==(Object other) =>
      other is LastingApproval &&
      other.requestId == requestId &&
      listEquals(other.rules, rules);

  @override
  int get hashCode => Object.hash(requestId, Object.hashAll(rules));
}

/// Se adesso un suggerimento arriverebbe, e quanto l'agente può fare da solo
/// dopo averlo letto (AD-083).
@immutable
final class SuggestionStatus {
  const SuggestionStatus({required this.ready, this.autonomy});

  /// Vero soltanto se in questo momento qualcuno lo attende.
  final bool ready;
  final Autonomy? autonomy;

  @override
  bool operator ==(Object other) =>
      other is SuggestionStatus &&
      other.ready == ready &&
      other.autonomy == autonomy;

  @override
  int get hashCode => Object.hash(ready, autonomy);
}

/// Ciò che resta in corso a turno finito (AD-096): si può scrivere, ma finché
/// [jobs] non è zero l'agente non ha finito e riparte da solo.
@immutable
final class SessionBackground {
  const SessionBackground({
    this.jobs = 0,
    this.commands = 0,
    this.lasting = 0,
    this.scheduled = false,
  });

  /// I lavori di cui l'agente attende la fine.
  final int jobs;

  /// Quanti fra [jobs] sono comandi, che potrebbero anche essere programmi
  /// lasciati accesi.
  final int commands;

  /// I programmi fatti per restare accesi, fuori da [jobs].
  final int lasting;

  /// Vero se l'agente ripartirà da solo a un'ora stabilita.
  final bool scheduled;

  @override
  bool operator ==(Object other) =>
      other is SessionBackground &&
      other.jobs == jobs &&
      other.commands == commands &&
      other.lasting == lasting &&
      other.scheduled == scheduled;

  @override
  int get hashCode => Object.hash(jobs, commands, lasting, scheduled);
}

/// Che cosa succede a un messaggio che porta la sessione in Totum (AD-099).
enum Passage {
  /// Parte adesso: il computer chiude la sessione dov'è aperta e la riprende.
  ready,

  /// Attende che l'agente finisca, e poi parte da sé.
  busy,

  /// Attende che la persona chiuda la sessione sul computer.
  open,

  /// Non passa: è collegata alla sua applicazione, e qui si segue (AD-120).
  followed,
}

/// I testi di una sessione, di qualunque agente: titolo, attività corrente,
/// ultimo messaggio e domande (AD-073). Ogni voce sostituisce per intero la precedente della
/// stessa sessione. Vivono soltanto in memoria (TB-15) e non si stampano.
@immutable
final class SessionText {
  const SessionText({
    required this.sessionId,
    this.title,
    this.activity,
    this.lastMessage,
    this.hasFullMessage = false,
    this.hasConversation = false,
    this.interrupted = false,
    this.queued,
    this.queuedFor,
    this.mayNeedYou = false,
    this.unanswered,
    this.failure,
    this.repliedAtUnixMs,
    this.activeAtUnixMs,
    this.questions = const <SessionQuestion>[],
    this.questionRequestId,
    this.suggestion,
    this.reopenToSee = false,
    this.nextStep,
    this.passage,
    this.linked,
    this.background,
    this.autonomy,
    this.lasting,
    this.requestTexts = const <String, WholeText>{},
  });

  final String sessionId;
  final String? title;
  final SessionActivity? activity;
  final String? lastMessage;

  /// Vero se [lastMessage] è accorciato e quello intero si può chiedere con
  /// [ReadMessageMessage].
  final bool hasFullMessage;

  /// Vero se la conversazione si può chiedere con [ReadConversationMessage].
  final bool hasConversation;

  /// Vero se il lavoro si è fermato a metà perché il suo programma si è
  /// chiuso: un messaggio lo riprende (AD-091).
  final bool interrupted;

  /// Che ne è dell'istruzione mandata mentre l'agente lavorava, finché non la
  /// prende (AD-092).
  final QueuedInstruction? queued;

  /// Che cosa attende, se il computer lo dice (AD-123).
  final QueuedFor? queuedFor;

  /// È fermo e non si sa perché: forse chiede qualcosa sul computer. Da qui non
  /// gli si risponde (AD-123).
  final bool mayNeedYou;

  /// Vero se alla sua domanda la persona ha scelto di non rispondere, falso se
  /// può sceglierlo; assente se non c'è nulla da lasciare, o se il computer è di
  /// una versione che non lo sa fare (AD-148).
  final bool? unanswered;

  /// Perché l'ultimo turno si è fermato, se lo strumento lo dice.
  final String? failure;

  /// Quando l'agente ha finito l'ultimo turno, finché non ne comincia un
  /// altro.
  final int? repliedAtUnixMs;

  /// L'ultimo segno di vita dell'agente in questa sessione.
  final int? activeAtUnixMs;
  final List<SessionQuestion> questions;

  /// La richiesta a cui rispondono queste domande, tutte insieme (AD-079).
  /// Assente se si risponde soltanto sul computer.
  final String? questionRequestId;

  /// Presente se un'istruzione arriva a questa sessione come un suggerimento,
  /// che l'agente legge soltanto quando è fermo (AD-083).
  final SuggestionStatus? suggestion;

  /// Vero se chi ha la chat aperta sul computer vede ciò che si scrive da qui
  /// soltanto quando la riapre (AD-094).
  final bool reopenToSee;

  /// Ciò che l'agente propone per dopo, a turno finito: nessuna richiesta vi è
  /// legata (AD-095).
  final SessionQuestion? nextStep;

  /// C'è soltanto se la sessione è aperta in un'altra applicazione e da qui la
  /// si può portare in Totum (AD-099).
  final Passage? passage;

  /// Vero se la chat resta anche nell'applicazione del suo agente, o ci
  /// resterebbe passando in Totum; falso se l'agente ha rifiutato (AD-131).
  final bool? linked;

  /// Presente se il turno finito ha lasciato qualcosa in corso (AD-096).
  final SessionBackground? background;

  /// Presente se da qui si può cambiare quanto fa senza chiedere (AD-112).
  final SessionAutonomy? autonomy;

  /// Presente se un permesso che attende si può dare anche per le volte dopo.
  final LastingApproval? lasting;

  /// Il testo intero delle richieste che nella loro riga non si leggono tutte,
  /// per identificativo (AD-118).
  final Map<String, WholeText> requestTexts;

  void validate() {
    validateIdentifier(sessionId, field: 'sessions.sessionId');
    if (questionRequestId case final id?) {
      validateIdentifier(id, field: 'sessions.questionRequestId');
    }
    for (final whole in requestTexts.values) {
      _validateShown(
        whole.text,
        'requestTexts',
        maxRequestTextChars,
        allowNewlines: true,
      );
    }
    _validateShown(title, 'title', maxSessionTitleChars);
    for (final text in <String?>[
      activity?.target,
      activity?.description,
      activity?.program,
    ]) {
      _validateShown(text, 'activity', maxActivityTargetChars);
    }
    _validateShown(
      lastMessage,
      'lastMessage',
      maxAgentMessageChars,
      allowNewlines: true,
    );
    _validateShown(failure, 'failure', maxFailureChars);
    _validateCount(questions.length, 'questions', maxSessionQuestions);
    for (final question in <SessionQuestion>[...questions, ?nextStep]) {
      _validateShown(
        question.text,
        'questions',
        maxQuestionChars,
        allowNewlines: true,
      );
      _validateCount(question.options.length, 'questions', maxQuestionOptions);
      for (final option in question.options) {
        _validateShown(option.label, 'questions', maxOptionLabelChars);
        _validateShown(
          option.description,
          'questions',
          maxOptionDescriptionChars,
        );
      }
    }
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'sessionId': sessionId,
        if (title != null) 'title': title,
        if (activity case final activity?)
          'activity': <String, Object?>{
            'kind': activity.kind.name,
            if (activity.target != null) 'target': activity.target,
            if (activity.description != null)
              'description': activity.description,
            if (activity.program != null) 'program': activity.program,
            'startedAtUnixMs': activity.startedAtUnixMs,
          },
        if (lastMessage != null) 'lastMessage': lastMessage,
        if (hasFullMessage) 'hasFullMessage': true,
        if (hasConversation) 'hasConversation': true,
        if (interrupted) 'interrupted': true,
        if (queued != null) 'queued': queued!.name,
        if (queuedFor != null) 'queuedFor': queuedFor!.name,
        if (mayNeedYou) 'mayNeedYou': true,
        if (unanswered != null) 'unanswered': unanswered,
        if (failure != null) 'failure': failure,
        if (repliedAtUnixMs != null) 'repliedAtUnixMs': repliedAtUnixMs,
        if (activeAtUnixMs != null) 'activeAtUnixMs': activeAtUnixMs,
        if (questions.isNotEmpty)
          'questions': <Object?>[
            for (final question in questions) question.toJson(),
          ],
        if (questionRequestId != null) 'questionRequestId': questionRequestId,
        if (suggestion case final suggestion?)
          'suggestion': <String, Object?>{
            'ready': suggestion.ready,
            if (suggestion.autonomy != null)
              'autonomy': suggestion.autonomy!.name,
          },
        if (reopenToSee) 'reopenToSee': true,
        if (nextStep != null) 'nextStep': nextStep!.toJson(),
        if (passage != null) 'passage': passage!.name,
        if (linked != null) 'linked': linked,
        if (background case final background?)
          'background': <String, Object?>{
            'jobs': background.jobs,
            if (background.commands > 0) 'commands': background.commands,
            if (background.lasting > 0) 'lasting': background.lasting,
            if (background.scheduled) 'scheduled': true,
          },
        if (requestTexts.isNotEmpty)
          'requestTexts': <Object?>[
            for (final MapEntry(key: id, value: whole) in requestTexts.entries)
              <String, Object?>{
                'requestId': id,
                'whole': <String, Object?>{
                  'text': whole.text,
                  if (whole.covered) 'covered': true,
                },
              },
          ],
        if (lasting case final lasting?)
          'lasting': <String, Object?>{
            'requestId': lasting.requestId,
            'rules': lasting.rules,
          },
        if (autonomy case final autonomy?)
          'autonomy': <String, Object?>{
            if (autonomy.now != null) 'now': autonomy.now!.name,
            'choices': <String>[for (final it in autonomy.choices) it.name],
            if (autonomy.lowered) 'lowered': true,
            if (autonomy.uncertain) 'uncertain': true,
          },
      };

  factory SessionText.fromJson(Object? raw) {
    final doc = _requireEntry(raw, 'sessions');
    final activity = doc['activity'] == null
        ? null
        : _requireEntry(doc['activity'], 'activity');
    final suggestion = doc['suggestion'] == null
        ? null
        : _requireEntry(doc['suggestion'], 'suggestion');
    final background = doc['background'] == null
        ? null
        : _requireEntry(doc['background'], 'background');
    final autonomy = doc['autonomy'] == null
        ? null
        : _requireEntry(doc['autonomy'], 'autonomy');
    return SessionText(
      sessionId: _requireString(doc, 'sessionId', parent: 'sessions'),
      title: _optionalString(doc, 'title'),
      activity: activity == null
          ? null
          : SessionActivity(
              kind: ActivityKind.parse(
                _requireString(activity, 'kind', parent: 'activity'),
              ),
              target: _optionalString(activity, 'target'),
              description: _optionalString(activity, 'description'),
              program: _optionalString(activity, 'program'),
              startedAtUnixMs: _requireInt(activity, 'startedAtUnixMs'),
            ),
      lastMessage: _optionalString(doc, 'lastMessage'),
      hasFullMessage:
          doc['hasFullMessage'] != null && _requireBool(doc, 'hasFullMessage'),
      hasConversation: doc['hasConversation'] != null &&
          _requireBool(doc, 'hasConversation'),
      interrupted:
          doc['interrupted'] != null && _requireBool(doc, 'interrupted'),
      queued: QueuedInstruction.parse(_optionalString(doc, 'queued')),
      queuedFor: QueuedFor.parse(_optionalString(doc, 'queuedFor')),
      mayNeedYou:
          doc['mayNeedYou'] != null && _requireBool(doc, 'mayNeedYou'),
      unanswered:
          doc['unanswered'] == null ? null : _requireBool(doc, 'unanswered'),
      failure: _optionalString(doc, 'failure'),
      repliedAtUnixMs: _optionalInt(doc, 'repliedAtUnixMs'),
      activeAtUnixMs: _optionalInt(doc, 'activeAtUnixMs'),
      questions: List<SessionQuestion>.unmodifiable(<SessionQuestion>[
        for (final item in _optionalEntries(doc, 'questions'))
          SessionQuestion.fromJson(item),
      ]),
      questionRequestId: _optionalString(doc, 'questionRequestId'),
      suggestion: suggestion == null
          ? null
          : SuggestionStatus(
              ready: _requireBool(suggestion, 'ready'),
              autonomy: switch (_optionalString(suggestion, 'autonomy')) {
                final raw? => Autonomy.parse(raw),
                null => null,
              },
            ),
      reopenToSee:
          doc['reopenToSee'] != null && _requireBool(doc, 'reopenToSee'),
      nextStep: doc['nextStep'] == null
          ? null
          : SessionQuestion.fromJson(_requireEntry(doc['nextStep'], 'nextStep')),
      // Ciò che questa versione non conosce non promette nulla.
      passage: Passage.values.asNameMap()[_optionalString(doc, 'passage')],
      linked: doc['linked'] == null ? null : _requireBool(doc, 'linked'),
      background: background == null
          ? null
          : SessionBackground(
              jobs: _requireInt(background, 'jobs'),
              commands: _optionalInt(background, 'commands') ?? 0,
              lasting: _optionalInt(background, 'lasting') ?? 0,
              scheduled: background['scheduled'] != null &&
                  _requireBool(background, 'scheduled'),
            ),
      lasting: _lasting(doc['lasting']),
      requestTexts: _requestTexts(doc['requestTexts']),
      autonomy: autonomy == null
          ? null
          : SessionAutonomy(
              now: Autonomy.values
                  .asNameMap()[_optionalString(autonomy, 'now')],
              // Una che questa versione non conosce non si offre.
              choices: List<Autonomy>.unmodifiable(<Autonomy>[
                if (autonomy['choices'] case final List<Object?> names)
                  for (final it in Autonomy.values)
                    if (it != Autonomy.everything && names.contains(it.name))
                      it,
              ]),
              lowered: autonomy['lowered'] != null &&
                  _requireBool(autonomy, 'lowered'),
              uncertain: autonomy['uncertain'] != null &&
                  _requireBool(autonomy, 'uncertain'),
            ),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SessionText &&
      other.sessionId == sessionId &&
      other.title == title &&
      other.activity == activity &&
      other.lastMessage == lastMessage &&
      other.hasFullMessage == hasFullMessage &&
      other.hasConversation == hasConversation &&
      other.interrupted == interrupted &&
      other.queued == queued &&
      other.queuedFor == queuedFor &&
      other.mayNeedYou == mayNeedYou &&
      other.unanswered == unanswered &&
      other.failure == failure &&
      other.repliedAtUnixMs == repliedAtUnixMs &&
      other.activeAtUnixMs == activeAtUnixMs &&
      listEquals(other.questions, questions) &&
      other.questionRequestId == questionRequestId &&
      other.suggestion == suggestion &&
      other.reopenToSee == reopenToSee &&
      other.nextStep == nextStep &&
      other.passage == passage &&
      other.linked == linked &&
      other.background == background &&
      other.autonomy == autonomy &&
      other.lasting == lasting &&
      mapEquals(other.requestTexts, requestTexts);

  @override
  int get hashCode => Object.hash(
        sessionId,
        title,
        activity,
        lastMessage,
        hasFullMessage,
        hasConversation,
        interrupted,
        Object.hash(queued, queuedFor, mayNeedYou, unanswered),
        failure,
        repliedAtUnixMs,
        activeAtUnixMs,
        Object.hashAll(questions),
        questionRequestId,
        suggestion,
        reopenToSee,
        nextStep,
        Object.hash(passage, linked),
        background,
        autonomy,
        lasting,
      );

  @override
  String toString() => 'SessionText($sessionId)';
}

/// Un dispositivo associato al computer, o che lo è stato (AD-098).
@immutable
final class AssociatedDevice {
  const AssociatedDevice({
    required this.id,
    required this.name,
    this.revoked = false,
  });

  factory AssociatedDevice.fromJson(Object? raw) {
    final doc = _requireEntry(raw, 'devices');
    return AssociatedDevice(
      id: _requireString(doc, 'id', parent: 'devices'),
      name: _requireString(doc, 'name', parent: 'devices'),
      revoked: doc['revoked'] != null && _requireBool(doc, 'revoked'),
    );
  }

  final String id;
  final String name;

  /// Vero se non può più comandare.
  final bool revoked;

  void validate() {
    validateIdentifier(id, field: 'devices.id');
    validateShortText(name, field: 'devices.name');
    _validateShown(name, 'devices.name', maxShortTextChars);
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'id': id,
        'name': name,
        if (revoked) 'revoked': true,
      };

  @override
  bool operator ==(Object other) =>
      other is AssociatedDevice &&
      other.id == id &&
      other.name == name &&
      other.revoked == revoked;

  @override
  int get hashCode => Object.hash(id, name, revoked);
}

/// `devices` (AD-098), hub → controller: chi può comandare gli agenti. Arriva
/// soltanto a chi l'ha chiesto con `streamOpen` e sostituisce il precedente.
final class DevicesMessage extends ProtocolMessage {
  const DevicesMessage({required super.envelope, required this.devices});

  final List<AssociatedDevice> devices;

  @override
  ProtocolMessageType get messageType => ProtocolMessageType.devices;

  @override
  void validatePayload() {
    _validateCount(devices.length, 'devices', 64);
    if (<String>{for (final device in devices) device.id}.length !=
        devices.length) {
      throw const InvalidFieldDecodeException('devices', 'must be distinct');
    }
    for (final device in devices) {
      device.validate();
    }
  }

  @override
  Map<String, Object?> payloadToJson() => <String, Object?>{
        'devices': devices.map((device) => device.toJson()).toList(),
      };

  @override
  bool operator ==(Object other) =>
      other is DevicesMessage &&
      other.envelope == envelope &&
      listEquals(other.devices, devices);

  @override
  int get hashCode => Object.hash(envelope, Object.hashAll(devices));
}

/// Un indirizzo del computer (AD-101).
@immutable
final class HubAddress {
  const HubAddress({required this.address, this.vpn = false});

  factory HubAddress.fromJson(Object? raw) {
    final doc = _requireEntry(raw, 'addresses');
    return HubAddress(
      address: _requireString(doc, 'address', parent: 'addresses'),
      vpn: doc['vpn'] != null && _requireBool(doc, 'vpn'),
    );
  }

  /// Indirizzo IP e porta, mai un nome.
  final String address;

  /// Vero se è di una VPN, scelta dalla persona sul computer.
  final bool vpn;

  void validate() {
    final separator = address.lastIndexOf(':');
    final host = separator < 0 ? '' : address.substring(0, separator);
    final port = address.substring(separator + 1);
    final bracketed = host.startsWith('[') && host.endsWith(']');
    final ip = InternetAddress.tryParse(
      bracketed ? host.substring(1, host.length - 1) : host,
    );
    final number = int.tryParse(port);
    final usable = ip != null &&
        bracketed == (ip.type == InternetAddressType.IPv6) &&
        !ip.isLoopback &&
        !ip.isMulticast &&
        ip.rawAddress.any((byte) => byte != 0) &&
        number != null &&
        '$number' == port &&
        number >= 1024 &&
        number <= 65535;
    if (!usable) {
      throw const InvalidFieldDecodeException(
        'addresses.address',
        'must be the IP address and port of a computer',
      );
    }
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'address': address,
        if (vpn) 'vpn': true,
      };

  @override
  bool operator ==(Object other) =>
      other is HubAddress && other.address == address && other.vpn == vpn;

  @override
  int get hashCode => Object.hash(address, vpn);
}

/// Come arrivare al computer da fuori casa (AD-106): attraverso il ponte scelto
/// sul computer, con un permesso che vale soltanto per questo telefono e scade.
@immutable
final class AwayPlace {
  const AwayPlace({
    required this.computer,
    required this.bridge,
    required this.permit,
    this.print,
  });

  /// La chiave del computer sul ponte.
  final String computer;
  final String bridge;

  /// L'impronta del certificato del ponte, se ne ha uno suo.
  final String? print;
  final String permit;

  /// Il ponte come lo si nomina a una persona.
  String get host => Uri.parse(bridge).host;

  static AwayPlace fromJson(Object? json) {
    if (json is! Map<String, Object?>) {
      throw const InvalidFieldDecodeException('away', 'must be an object');
    }
    final place = AwayPlace(
      computer: _requireString(json, 'computer'),
      bridge: _requireString(json, 'bridge'),
      print: _optionalString(json, 'print'),
      permit: _requireString(json, 'permit'),
    );
    if (!place.isSound) {
      throw const InvalidFieldDecodeException('away', 'is not a usable place');
    }
    return place;
  }

  bool get isSound {
    bool hex(String text, int size) =>
        text.length == size && RegExp(r'^[0-9a-f]+$').hasMatch(text);
    final at = Uri.tryParse(bridge);
    return hex(computer, 64) &&
        hex(permit, 144) &&
        (print == null || hex(print!, 64)) &&
        bridge.length <= 512 &&
        at != null &&
        at.isScheme('https') &&
        at.host.isNotEmpty &&
        at.userInfo.isEmpty;
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'computer': computer,
    'bridge': bridge,
    if (print != null) 'print': print,
    'permit': permit,
  };

  @override
  bool operator ==(Object other) =>
      other is AwayPlace &&
      other.computer == computer &&
      other.bridge == bridge &&
      other.print == print &&
      other.permit == permit;

  @override
  int get hashCode => Object.hash(computer, bridge, print, permit);
}

/// `hubAddresses` (AD-101), hub → controller: dove si trova il computer adesso.
/// Arriva soltanto a chi l'ha chiesto con `streamOpen` e sostituisce il
/// precedente.
final class HubAddressesMessage extends ProtocolMessage {
  const HubAddressesMessage({
    required super.envelope,
    required this.addresses,
    this.away,
  });

  final List<HubAddress> addresses;

  /// Dove trovarlo fuori casa (AD-106), se sul computer è acceso.
  final AwayPlace? away;

  @override
  ProtocolMessageType get messageType => ProtocolMessageType.hubAddresses;

  @override
  void validatePayload() {
    _validateCount(addresses.length, 'addresses', 8);
    if (<String>{for (final entry in addresses) entry.address}.length !=
        addresses.length) {
      throw const InvalidFieldDecodeException('addresses', 'must be distinct');
    }
    for (final entry in addresses) {
      entry.validate();
    }
    if (away?.isSound == false) {
      throw const InvalidFieldDecodeException('away', 'is not a usable place');
    }
  }

  @override
  Map<String, Object?> payloadToJson() => <String, Object?>{
        'addresses': addresses.map((entry) => entry.toJson()).toList(),
        if (away != null) 'away': away!.toJson(),
      };

  @override
  bool operator ==(Object other) =>
      other is HubAddressesMessage &&
      other.envelope == envelope &&
      listEquals(other.addresses, addresses) &&
      other.away == away;

  @override
  int get hashCode =>
      Object.hash(envelope, Object.hashAll(addresses), away);
}

/// Che cosa sta per fare il computer (AD-132), con i nomi del filo.
enum HubRest {
  awake,

  /// Un agente lavora, ma la batteria è troppo bassa per tenerlo sveglio.
  lowBattery,

  /// Sta andando in stop adesso.
  sleeping,
}

/// `hubRest` (AD-132), hub → controller: se il computer sta per dormire. Arriva
/// soltanto a chi l'ha chiesto con `streamOpen` e sostituisce il precedente.
final class HubRestMessage extends ProtocolMessage {
  const HubRestMessage({required super.envelope, required this.rest});

  final HubRest rest;

  @override
  ProtocolMessageType get messageType => ProtocolMessageType.hubRest;

  @override
  void validatePayload() {}

  @override
  Map<String, Object?> payloadToJson() => <String, Object?>{'rest': rest.name};

  @override
  bool operator ==(Object other) =>
      other is HubRestMessage &&
      other.envelope == envelope &&
      other.rest == rest;

  @override
  int get hashCode => Object.hash(envelope, rest);
}

/// `quietLine` (AD-151), nei due versi. Il computer lo manda all'apertura, a chi
/// l'ha chiesto con `streamOpen`, per dire che sa farlo; da lì il telefono
/// chiede il silenzio o lo toglie, e ogni volta il computer risponde con quello
/// in vigore.
final class QuietLineMessage extends ProtocolMessage {
  const QuietLineMessage({required super.envelope, required this.quiet});

  final bool quiet;

  @override
  ProtocolMessageType get messageType => ProtocolMessageType.quietLine;

  @override
  void validatePayload() {}

  @override
  Map<String, Object?> payloadToJson() => <String, Object?>{'quiet': quiet};

  @override
  bool operator ==(Object other) =>
      other is QuietLineMessage &&
      other.envelope == envelope &&
      other.quiet == quiet;

  @override
  int get hashCode => Object.hash(envelope, quiet);
}

/// Con quale servizio di Apple parla questa copia dell'app: `development` se
/// installata da Xcode, `production` da TestFlight e App Store.
enum AlertEnvironment { production, development }

/// Dove suonare e per che cosa (AD-155).
@immutable
final class AlertPhone {
  const AlertPhone({
    required this.token,
    required this.environment,
    required this.kinds,
    this.quietNightsOffsetMinutes,
  });

  /// Chi lo conosce può far suonare il telefono: va soltanto al computer.
  final String token;
  final AlertEnvironment environment;

  /// `authorization`, `answer`, `finished`, `failed`.
  final List<String> kinds;

  /// Presente se di notte suonano soltanto i permessi: di quanti minuti l'ora
  /// del telefono è avanti rispetto a UTC.
  final int? quietNightsOffsetMinutes;

  Map<String, Object?> toJson() => <String, Object?>{
        'token': token,
        'environment': environment.name,
        'kinds': kinds,
        if (quietNightsOffsetMinutes != null)
          'quietNightsOffsetMinutes': quietNightsOffsetMinutes,
      };

  @override
  bool operator ==(Object other) =>
      other is AlertPhone &&
      other.token == token &&
      other.environment == environment &&
      listEquals(other.kinds, kinds) &&
      other.quietNightsOffsetMinutes == quietNightsOffsetMinutes;

  @override
  int get hashCode => Object.hash(
        token,
        environment,
        Object.hashAll(kinds),
        quietNightsOffsetMinutes,
      );
}

/// `phoneAlerts` (AD-155), nei due versi. Il computer lo manda all'apertura, a
/// chi l'ha chiesto con `streamOpen`, per dire che sa farlo; da lì il telefono
/// dice dove suonare e se la persona sta guardando, a ogni cambiamento.
final class PhoneAlertsMessage extends ProtocolMessage {
  const PhoneAlertsMessage({
    required super.envelope,
    required this.watched,
    this.phone,
  });

  /// Nullo se non si vuole suonare più.
  final AlertPhone? phone;
  final bool watched;

  @override
  ProtocolMessageType get messageType => ProtocolMessageType.phoneAlerts;

  @override
  void validatePayload() {}

  @override
  Map<String, Object?> payloadToJson() => <String, Object?>{
        if (phone != null) 'phone': phone!.toJson(),
        'watched': watched,
      };

  @override
  bool operator ==(Object other) =>
      other is PhoneAlertsMessage &&
      other.envelope == envelope &&
      other.phone == phone &&
      other.watched == watched;

  @override
  int get hashCode => Object.hash(envelope, phone, watched);
}

/// Perché il computer non ha copiato i dati prima di un aggiornamento (AD-139),
/// con i nomi del filo.
enum DataNotSaved {
  /// Sul disco non c'è posto.
  noSpace,

  /// Il custode della chiave non risponde.
  locked,

  /// Un altro motivo, anche uno che questa versione non conosce.
  other,
}

/// `hubNotices` (AD-139), hub → controller: gli avvisi sul computer. Arriva
/// soltanto a chi l'ha chiesto con `streamOpen`, anche vuoto, e sostituisce il
/// precedente.
final class HubNoticesMessage extends ProtocolMessage {
  const HubNoticesMessage({required super.envelope, this.dataNotSaved});

  final DataNotSaved? dataNotSaved;

  @override
  ProtocolMessageType get messageType => ProtocolMessageType.hubNotices;

  @override
  void validatePayload() {}

  @override
  Map<String, Object?> payloadToJson() => <String, Object?>{
        if (dataNotSaved != null) 'dataNotSaved': dataNotSaved!.name,
      };

  @override
  bool operator ==(Object other) =>
      other is HubNoticesMessage &&
      other.envelope == envelope &&
      other.dataNotSaved == dataNotSaved;

  @override
  int get hashCode => Object.hash(envelope, dataNotSaved);
}

/// Quanti agenti al più in un messaggio.
const int maxAgentLooks = 64;

/// Il simbolo e il colore di un agente come li ricorda il computer (AD-150). I
/// nomi non si interpretano: uno più nuovo può averne altri.
@immutable
final class HeldLook {
  const HeldLook({
    required this.productId,
    required this.tint,
    required this.chosenAtMs,
    this.sign,
  });

  factory HeldLook.fromJson(Object? raw) {
    final doc = _requireEntry(raw, 'looks');
    return HeldLook(
      productId: _requireString(doc, 'productId', parent: 'looks'),
      sign: _optionalString(doc, 'sign'),
      tint: _requireString(doc, 'tint', parent: 'looks'),
      chosenAtMs: switch (doc['chosenAtUnixMs']) {
        final int at when at >= 0 => at,
        _ => throw const InvalidFieldDecodeException(
          'looks.chosenAtUnixMs',
          'must be a time',
        ),
      },
    );
  }

  final String productId;

  /// `null` è il logo dell'agente.
  final String? sign;
  final String tint;

  /// Quando la persona l'ha scelto; zero se è di prima che si segnasse.
  final int chosenAtMs;

  Map<String, Object?> toJson() => <String, Object?>{
    'productId': productId,
    'sign': ?sign,
    'tint': tint,
    'chosenAtUnixMs': chosenAtMs,
  };

  @override
  bool operator ==(Object other) =>
      other is HeldLook &&
      other.productId == productId &&
      other.sign == sign &&
      other.tint == tint &&
      other.chosenAtMs == chosenAtMs;

  @override
  int get hashCode => Object.hash(productId, sign, tint, chosenAtMs);
}

/// `agentLooks` (AD-150), hub → controller: i simboli degli agenti che il
/// computer ricorda. Arriva soltanto a chi l'ha chiesto con `streamOpen`, anche
/// vuoto: vuol dire che gli si possono mandare. Sostituisce il precedente.
final class AgentLooksMessage extends ProtocolMessage {
  const AgentLooksMessage({required super.envelope, required this.looks});

  final List<HeldLook> looks;

  @override
  ProtocolMessageType get messageType => ProtocolMessageType.agentLooks;

  @override
  void validatePayload() =>
      _validateCount(looks.length, 'looks', maxAgentLooks);

  @override
  Map<String, Object?> payloadToJson() => <String, Object?>{
    'looks': looks.map((look) => look.toJson()).toList(),
  };

  @override
  bool operator ==(Object other) =>
      other is AgentLooksMessage &&
      other.envelope == envelope &&
      listEquals(other.looks, looks);

  @override
  int get hashCode => Object.hash(envelope, Object.hashAll(looks));
}

/// `setAgentLooks` (AD-150), controller → hub: le scelte fatte su questo
/// telefono. Si manda soltanto a chi ha risposto [AgentLooksMessage].
final class SetAgentLooksMessage extends ProtocolMessage {
  const SetAgentLooksMessage({required super.envelope, required this.looks});

  final List<HeldLook> looks;

  @override
  ProtocolMessageType get messageType => ProtocolMessageType.setAgentLooks;

  @override
  void validatePayload() =>
      _validateCount(looks.length, 'looks', maxAgentLooks);

  @override
  Map<String, Object?> payloadToJson() => <String, Object?>{
    'looks': looks.map((look) => look.toJson()).toList(),
  };

  @override
  bool operator ==(Object other) =>
      other is SetAgentLooksMessage &&
      other.envelope == envelope &&
      listEquals(other.looks, looks);

  @override
  int get hashCode => Object.hash(envelope, Object.hashAll(looks));
}

/// `sessionTexts` (AD-073), hub → controller: i testi delle sessioni che
/// questo telefono può osservare. Arriva soltanto a chi l'ha chiesto con
/// `streamOpen`; non è una consegna dello stream e a ogni riapertura l'hub lo
/// rimanda da capo.
final class SessionTextsMessage extends ProtocolMessage {
  const SessionTextsMessage({required super.envelope, required this.sessions});

  final List<SessionText> sessions;

  @override
  ProtocolMessageType get messageType => ProtocolMessageType.sessionTexts;

  @override
  void validatePayload() {
    _validateCount(sessions.length, 'sessions', maxListedSessionTexts);
    if (sessions.isEmpty) {
      throw const InvalidFieldDecodeException('sessions', 'must not be empty');
    }
    final seen = <String>{};
    for (final session in sessions) {
      if (!seen.add(session.sessionId)) {
        throw const InvalidFieldDecodeException(
          'sessions',
          'contains a duplicate sessionId',
        );
      }
      session.validate();
    }
  }

  @override
  Map<String, Object?> payloadToJson() => <String, Object?>{
        'sessions': sessions.map((session) => session.toJson()).toList(),
      };

  @override
  bool operator ==(Object other) =>
      other is SessionTextsMessage &&
      other.envelope == envelope &&
      listEquals(other.sessions, sessions);

  @override
  int get hashCode => Object.hash(envelope, Object.hashAll(sessions));
}

/// La risposta di un agente per intero (AD-076). Vive soltanto in memoria,
/// finché il dettaglio è aperto, e non si stampa.
@immutable
final class SessionFullMessage {
  const SessionFullMessage({required this.text, this.truncated = false});

  final String text;

  /// Vero se era più lunga del limite e manca la parte centrale.
  final bool truncated;

  @override
  bool operator ==(Object other) =>
      other is SessionFullMessage &&
      other.text == text &&
      other.truncated == truncated;

  @override
  int get hashCode => Object.hash(text, truncated);

  @override
  String toString() => 'SessionFullMessage(${text.length} chars)';
}

/// `readMessage` (AD-076), controller → hub: chiede la risposta intera di una
/// sessione. Si manda soltanto se i testi dicono che c'è: un hub che non lo
/// dice non conosce questo messaggio.
final class ReadMessageMessage extends ProtocolMessage {
  const ReadMessageMessage({required super.envelope, required this.sessionId});

  final String sessionId;

  @override
  ProtocolMessageType get messageType => ProtocolMessageType.readMessage;

  @override
  void validatePayload() => validateIdentifier(sessionId, field: 'sessionId');

  @override
  Map<String, Object?> payloadToJson() =>
      <String, Object?>{'sessionId': sessionId};

  @override
  bool operator ==(Object other) =>
      other is ReadMessageMessage &&
      other.envelope == envelope &&
      other.sessionId == sessionId;

  @override
  int get hashCode => Object.hash(envelope, sessionId);
}

/// `sessionMessage` (AD-076), hub → controller: la risposta a
/// [ReadMessageMessage]. Senza [message] non c'è, o questo telefono non può
/// leggerla.
final class SessionMessageMessage extends ProtocolMessage {
  const SessionMessageMessage({
    required super.envelope,
    required this.sessionId,
    this.message,
  });

  final String sessionId;
  final SessionFullMessage? message;

  @override
  ProtocolMessageType get messageType => ProtocolMessageType.sessionMessage;

  @override
  void validatePayload() {
    validateIdentifier(sessionId, field: 'sessionId');
    _validateShown(
      message?.text,
      'message',
      maxFullMessageChars,
      allowNewlines: true,
    );
  }

  @override
  Map<String, Object?> payloadToJson() => <String, Object?>{
        'sessionId': sessionId,
        if (message case final message?)
          'message': <String, Object?>{
            'text': message.text,
            if (message.truncated) 'truncated': true,
          },
      };

  @override
  bool operator ==(Object other) =>
      other is SessionMessageMessage &&
      other.envelope == envelope &&
      other.sessionId == sessionId &&
      other.message == message;

  @override
  int get hashCode => Object.hash(envelope, sessionId, message);
}

/// Chi ha scritto un messaggio di una conversazione.
enum Speaker {
  person,
  agent;

  static Speaker parse(String raw) => switch (raw) {
        'person' => person,
        'agent' => agent,
        _ => throw const InvalidFieldDecodeException('from', 'is unknown'),
      };
}

/// Un messaggio di una conversazione (AD-090). Vive soltanto in memoria,
/// finché il lavoro è aperto, e non si stampa.
@immutable
final class SpokenMessage {
  const SpokenMessage({
    required this.id,
    required this.from,
    required this.text,
    this.truncated = false,
    this.atUnixMs,
  });

  /// Resta lo stesso da una lettura all'altra.
  final String id;
  final Speaker from;
  final String text;

  /// Vero se era più lungo del limite e manca la parte centrale.
  final bool truncated;
  final int? atUnixMs;

  @override
  bool operator ==(Object other) =>
      other is SpokenMessage &&
      other.id == id &&
      other.from == from &&
      other.text == text &&
      other.truncated == truncated &&
      other.atUnixMs == atUnixMs;

  @override
  int get hashCode => Object.hash(id, from, text, truncated, atUnixMs);

  @override
  String toString() => 'SpokenMessage(${from.name}, ${text.length} chars)';
}

/// Un pezzo di conversazione, dal messaggio più vecchio al più recente.
@immutable
final class ConversationPage {
  const ConversationPage({
    this.messages = const <SpokenMessage>[],
    this.before,
    this.partial = false,
  });

  final List<SpokenMessage> messages;

  /// Il segno da cui chiedere quelli precedenti, se ce ne sono.
  final String? before;

  /// Vero se la conversazione comincia prima, ma l'agente non lascia più
  /// leggere quella parte.
  final bool partial;

  @override
  bool operator ==(Object other) =>
      other is ConversationPage &&
      listEquals(other.messages, messages) &&
      other.before == before &&
      other.partial == partial;

  @override
  int get hashCode => Object.hash(Object.hashAll(messages), before, partial);

  @override
  String toString() => 'ConversationPage(${messages.length} messages)';
}

void _validateMark(String? value, String field) {
  if (value == null) return;
  if (value.isEmpty ||
      value.length > 128 ||
      value.codeUnits.any((unit) => unit <= 0x20 || unit >= 0x7f)) {
    throw InvalidFieldDecodeException(field, 'is not a valid mark');
  }
}

/// `readConversation` (AD-090), controller → hub: chiede un pezzo della
/// conversazione, gli ultimi messaggi o quelli prima di [before]. Si manda
/// soltanto se i testi dicono che c'è.
final class ReadConversationMessage extends ProtocolMessage {
  const ReadConversationMessage({
    required super.envelope,
    required this.sessionId,
    this.before,
  });

  final String sessionId;
  final String? before;

  @override
  ProtocolMessageType get messageType => ProtocolMessageType.readConversation;

  @override
  void validatePayload() {
    validateIdentifier(sessionId, field: 'sessionId');
    _validateMark(before, 'before');
  }

  @override
  Map<String, Object?> payloadToJson() => <String, Object?>{
        'sessionId': sessionId,
        if (before != null) 'before': before,
      };

  @override
  bool operator ==(Object other) =>
      other is ReadConversationMessage &&
      other.envelope == envelope &&
      other.sessionId == sessionId &&
      other.before == before;

  @override
  int get hashCode => Object.hash(envelope, sessionId, before);
}

/// `sessionConversation` (AD-090), hub → controller: la risposta a
/// [ReadConversationMessage]. Senza [page] adesso non si legge.
final class SessionConversationMessage extends ProtocolMessage {
  const SessionConversationMessage({
    required super.envelope,
    required this.sessionId,
    this.page,
  });

  final String sessionId;
  final ConversationPage? page;

  @override
  ProtocolMessageType get messageType =>
      ProtocolMessageType.sessionConversation;

  @override
  void validatePayload() {
    validateIdentifier(sessionId, field: 'sessionId');
    final page = this.page;
    if (page == null) return;
    _validateMark(page.before, 'before');
    _validateCount(page.messages.length, 'messages', maxConversationMessages);
    final seen = <String>{};
    for (final message in page.messages) {
      _validateMark(message.id, 'id');
      if (!seen.add(message.id)) {
        throw const InvalidFieldDecodeException(
          'messages',
          'contains a duplicate id',
        );
      }
      _validateShown(
        message.text,
        'messages',
        maxFullMessageChars,
        allowNewlines: true,
      );
    }
  }

  @override
  Map<String, Object?> payloadToJson() => <String, Object?>{
        'sessionId': sessionId,
        if (page case final page?)
          'page': <String, Object?>{
            'messages': <Object?>[
              for (final message in page.messages)
                <String, Object?>{
                  'id': message.id,
                  'from': message.from.name,
                  'text': message.text,
                  if (message.truncated) 'truncated': true,
                  if (message.atUnixMs != null) 'atUnixMs': message.atUnixMs,
                },
            ],
            if (page.before != null) 'before': page.before,
            if (page.partial) 'partial': true,
          },
      };

  @override
  bool operator ==(Object other) =>
      other is SessionConversationMessage &&
      other.envelope == envelope &&
      other.sessionId == sessionId &&
      other.page == page;

  @override
  int get hashCode => Object.hash(envelope, sessionId, page);
}

final class DiscoveryHintMessage extends ProtocolMessage {
  const DiscoveryHintMessage({
    required super.envelope,
    required this.sessionIds,
  });

  final List<String> sessionIds;

  @override
  ProtocolMessageType get messageType => ProtocolMessageType.discoveryHint;

  @override
  void validatePayload() {
    if (sessionIds.length > maxHintedSessions) {
      throw LimitExceededDecodeException(
        field: 'sessionIds',
        limit: maxHintedSessions,
        found: sessionIds.length,
      );
    }
    if (sessionIds.isEmpty) {
      throw const InvalidFieldDecodeException(
        'sessionIds',
        'must not be empty',
      );
    }
    final seen = <String>{};
    for (final id in sessionIds) {
      validateIdentifier(id, field: 'sessionIds');
      if (!seen.add(id)) {
        throw const InvalidFieldDecodeException(
          'sessionIds',
          'contains duplicate sessionId',
        );
      }
    }
  }

  @override
  Map<String, Object?> payloadToJson() => <String, Object?>{
        'sessionIds': sessionIds,
      };

  @override
  bool operator ==(Object other) =>
      other is DiscoveryHintMessage &&
      other.envelope == envelope &&
      listEquals(other.sessionIds, sessionIds);

  @override
  int get hashCode => Object.hash(envelope, Object.hashAll(sessionIds));
}

final class ErrorProtocolMessage extends ProtocolMessage {
  const ErrorProtocolMessage({
    required super.envelope,
    required this.error,
  });

  final ProtocolError error;

  @override
  ProtocolMessageType get messageType => ProtocolMessageType.error;

  @override
  void validatePayload() {
    error.validate();
  }

  @override
  Map<String, Object?> payloadToJson() => <String, Object?>{
        'error': error.toJson(),
      };

  @override
  bool operator ==(Object other) =>
      other is ErrorProtocolMessage &&
      other.envelope == envelope &&
      other.error == error;

  @override
  int get hashCode => Object.hash(envelope, error);
}

final class StatusReportMessage extends ProtocolMessage {
  const StatusReportMessage({
    required super.envelope,
    required this.hubVersion,
    required this.identity,
  });

  final String hubVersion;
  final HubIdentityState identity;

  @override
  ProtocolMessageType get messageType => ProtocolMessageType.statusReport;

  @override
  void validatePayload() {
    validateVersionLabel(hubVersion, field: 'hubVersion');
  }

  @override
  Map<String, Object?> payloadToJson() => <String, Object?>{
        'hubVersion': hubVersion,
        'identity': identity.toJson(),
      };

  @override
  bool operator ==(Object other) =>
      other is StatusReportMessage &&
      other.envelope == envelope &&
      other.hubVersion == hubVersion &&
      other.identity == identity;

  @override
  int get hashCode => Object.hash(envelope, hubVersion, identity);
}

// --- Decodifica e codifica ---------------------------------------------------

DecodedProtocolDocument decodeProtocolBytes(List<int> bytes) {
  if (bytes.length > maxProtocolMessageBytes) {
    throw const TooLargeDecodeException();
  }
  final Object? parsed;
  try {
    parsed = jsonDecode(utf8.decode(bytes));
  } on FormatException catch (e) {
    throw InvalidJsonDecodeException(e.message);
  }
  if (parsed is! Map<String, Object?>) {
    throw const NotAnObjectDecodeException();
  }
  return decodeProtocolDocument(parsed);
}

DecodedProtocolDocument decodeProtocolJson(String jsonText) {
  return decodeProtocolBytes(utf8.encode(jsonText));
}

/// Decodifica un oggetto JSON del contratto.
///
/// Campi sconosciuti ignorati, tipi obbligatori validati.
/// Se il documento porta uno `schemaVersion` futuro (> 1) oppure una
/// `version.major` futura rispetto alla superficie, restituisce
/// [UnsupportedSchemaResult] senza mai interpretare il payload.
DecodedProtocolDocument decodeProtocolDocument(Map<String, Object?> document) {
  if (document.containsKey('schemaVersion') &&
      document['schemaVersion'] != null) {
    final rawSchema = document['schemaVersion'];
    if (rawSchema is! int) {
      throw const InvalidFieldDecodeException(
        'schemaVersion',
        'must be an integer',
      );
    }
    if (rawSchema <= 0) {
      throw const InvalidFieldDecodeException(
        'schemaVersion',
        'must be positive',
      );
    }
    if (rawSchema > 1) {
      return UnsupportedSchemaResult(
        surface: document['surface'] is String
            ? document['surface'] as String
            : null,
        schemaVersion: rawSchema,
        reason: 'future schemaVersion $rawSchema is unsupported',
      );
    }
  }

  final surfaceStr = _requireString(document, 'surface');
  final surface = ApiSurface.parse(surfaceStr);
  if (surface == null) {
    throw UnknownSurfaceDecodeException(surfaceStr);
  }

  if (!document.containsKey('version')) {
    throw const MissingFieldDecodeException('version');
  }
  final version = ProtocolVersion.fromJson(document['version']);
  if (version.major > surface.supportedMajor) {
    return UnsupportedSchemaResult(
      surface: surface.wireName,
      protocolVersion: version,
      reason:
          'future protocol major version ${version.major}.${version.minor} is unsupported',
    );
  }
  if (version.major != surface.supportedMajor) {
    throw InvalidFieldDecodeException(
      'version',
      'incompatible major version ${version.major}',
    );
  }

  final message = _decodeKnownSurfaceMessage(
    document,
    surface: surface,
    version: version,
  );
  return SupportedProtocolDocument(message);
}

String encodeProtocolMessage(ProtocolMessage message) {
  final map = message.toJson();
  final text = jsonEncode(map);
  final byteLen = utf8.encode(text).length;
  if (byteLen > maxProtocolMessageBytes) {
    throw LimitExceededDecodeException(
      field: 'message',
      limit: maxProtocolMessageBytes,
      found: byteLen,
    );
  }
  return text;
}

ProtocolMessage _decodeKnownSurfaceMessage(
  Map<String, Object?> document, {
  required ApiSurface surface,
  required ProtocolVersion version,
}) {
  final id = _requireString(document, 'id');
  validateIdentifier(id, field: 'id');

  final typeStr = _requireString(document, 'type');
  final messageType = ProtocolMessageType.parse(surface, typeStr);
  if (messageType == null) {
    throw UnknownMessageTypeDecodeException(surface, typeStr);
  }

  final correlationId = _optionalString(document, 'correlationId');
  if (correlationId != null) {
    validateIdentifier(correlationId, field: 'correlationId');
  }

  switch (messageType.correlationRule) {
    case CorrelationRule.required:
      if (correlationId == null) {
        throw const MissingFieldDecodeException('correlationId');
      }
    case CorrelationRule.forbidden:
      if (correlationId != null) {
        throw const InvalidFieldDecodeException(
          'correlationId',
          'is only used by responses',
        );
      }
    case CorrelationRule.optional:
      break;
  }

  final envelope = Envelope(
    surface: surface,
    version: version,
    id: id,
    type: typeStr,
    correlationId: correlationId,
  );

  final ProtocolMessage decoded = switch (messageType) {
    ProtocolMessageType.streamOpen => _decodeStreamOpen(envelope, document),
    ProtocolMessageType.streamSnapshot =>
      _decodeStreamSnapshot(envelope, document),
    ProtocolMessageType.streamResumed =>
      _decodeStreamResumed(envelope, document),
    ProtocolMessageType.resyncRequired =>
      _decodeResyncRequired(envelope, document),
    ProtocolMessageType.streamDelivery =>
      _decodeStreamDelivery(envelope, document),
    ProtocolMessageType.heartbeat => _decodeHeartbeat(envelope, document),
    ProtocolMessageType.sessionUpdate =>
      _decodeSessionUpdate(envelope, document),
    ProtocolMessageType.requestUpdate =>
      _decodeRequestUpdate(envelope, document),
    ProtocolMessageType.commandSubmit =>
      _decodeCommandSubmit(envelope, document),
    ProtocolMessageType.commandReceipt =>
      _decodeCommandReceipt(envelope, document),
    ProtocolMessageType.commandLookup =>
      _decodeCommandLookup(envelope, document),
    ProtocolMessageType.commandLookupResult =>
      _decodeCommandLookupResult(envelope, document),
    ProtocolMessageType.startSession =>
      _decodeStartSession(envelope, document),
    ProtocolMessageType.listProjects =>
      ListProjectsMessage(envelope: envelope),
    ProtocolMessageType.projectList =>
      _decodeProjectList(envelope, document),
    ProtocolMessageType.createProject => CreateProjectMessage(
        envelope: envelope,
        name: _requireString(document, 'name'),
        confirmed: _requireBool(document, 'confirmed'),
      ),
    ProtocolMessageType.projectCreated => ProjectCreatedMessage(
        envelope: envelope,
        projectId: _optionalString(document, 'projectId'),
        refusal: NewProjectRefusal.read(_optionalString(document, 'refusal')),
      ),
    ProtocolMessageType.devices => DevicesMessage(
        envelope: envelope,
        devices: List<AssociatedDevice>.unmodifiable(
          _requireList(document, 'devices').map(AssociatedDevice.fromJson),
        ),
      ),
    ProtocolMessageType.hubAddresses => HubAddressesMessage(
        envelope: envelope,
        addresses: List<HubAddress>.unmodifiable(
          _requireList(document, 'addresses').map(HubAddress.fromJson),
        ),
        away: document['away'] == null
            ? null
            : AwayPlace.fromJson(document['away']),
      ),
    ProtocolMessageType.hubRest => HubRestMessage(
        envelope: envelope,
        rest: HubRest.values.asNameMap()[_requireString(document, 'rest')] ??
            (throw const InvalidFieldDecodeException('rest', 'is not known')),
      ),
    ProtocolMessageType.quietLine => QuietLineMessage(
        envelope: envelope,
        quiet: _requireBool(document, 'quiet'),
      ),
    ProtocolMessageType.phoneAlerts => PhoneAlertsMessage(
        envelope: envelope,
        watched: _requireBool(document, 'watched'),
      ),
    ProtocolMessageType.hubNotices => HubNoticesMessage(
        envelope: envelope,
        dataNotSaved: switch (_optionalString(document, 'dataNotSaved')) {
          null => null,
          final reason =>
            DataNotSaved.values.asNameMap()[reason] ?? DataNotSaved.other,
        },
      ),
    ProtocolMessageType.agentLooks => AgentLooksMessage(
        envelope: envelope,
        looks: _heldLooks(document),
      ),
    ProtocolMessageType.setAgentLooks => SetAgentLooksMessage(
        envelope: envelope,
        looks: _heldLooks(document),
      ),
    ProtocolMessageType.sessionTexts =>
      _decodeSessionTexts(envelope, document),
    ProtocolMessageType.readMessage => ReadMessageMessage(
        envelope: envelope,
        sessionId: _requireString(document, 'sessionId'),
      ),
    ProtocolMessageType.sessionMessage =>
      _decodeSessionMessage(envelope, document),
    ProtocolMessageType.readConversation => ReadConversationMessage(
        envelope: envelope,
        sessionId: _requireString(document, 'sessionId'),
        before: _optionalString(document, 'before'),
      ),
    ProtocolMessageType.sessionConversation =>
      _decodeSessionConversation(envelope, document),
    ProtocolMessageType.discoveryHint =>
      _decodeDiscoveryHint(envelope, document),
    ProtocolMessageType.error => _decodeError(envelope, document),
    ProtocolMessageType.statusReport => _decodeStatusReport(envelope, document),
  };

  decoded.validate();
  return decoded;
}

List<HeldLook> _heldLooks(Map<String, Object?> document) =>
    List<HeldLook>.unmodifiable(
      _requireList(document, 'looks').map(HeldLook.fromJson),
    );

StreamOpenMessage _decodeStreamOpen(
  Envelope envelope,
  Map<String, Object?> doc,
) {
  final cursor = _optionalString(doc, 'cursor');
  if (cursor != null) validateStreamCursor(cursor);
  return StreamOpenMessage(
    envelope: envelope,
    cursor: cursor,
    sessionTexts:
        doc['sessionTexts'] != null && _requireBool(doc, 'sessionTexts'),
    devices: doc['devices'] != null && _requireBool(doc, 'devices'),
    hubAddresses:
        doc['hubAddresses'] != null && _requireBool(doc, 'hubAddresses'),
    hubRest: doc['hubRest'] != null && _requireBool(doc, 'hubRest'),
    hubNotices: doc['hubNotices'] != null && _requireBool(doc, 'hubNotices'),
    agentLooks: doc['agentLooks'] != null && _requireBool(doc, 'agentLooks'),
    quietLine: doc['quietLine'] != null && _requireBool(doc, 'quietLine'),
    phoneAlerts: doc['phoneAlerts'] != null && _requireBool(doc, 'phoneAlerts'),
    awayKey: _optionalString(doc, 'awayKey'),
  );
}

StreamSnapshotMessage _decodeStreamSnapshot(
  Envelope envelope,
  Map<String, Object?> doc,
) {
  final rawEvents = _requireList(doc, 'events');
  if (rawEvents.length > maxSnapshotEvents) {
    throw LimitExceededDecodeException(
      field: 'events',
      limit: maxSnapshotEvents,
      found: rawEvents.length,
    );
  }
  final events = <ProtocolMessage>[];
  for (final item in rawEvents) {
    events.add(_decodeEmbeddedStreamDocument(item, field: 'events'));
  }
  final isFinal = _requireBool(doc, 'final');
  final cursor = _optionalString(doc, 'cursor');
  return StreamSnapshotMessage(
    envelope: envelope,
    events: List<ProtocolMessage>.unmodifiable(events),
    isFinal: isFinal,
    cursor: cursor,
  );
}

StreamResumedMessage _decodeStreamResumed(
  Envelope envelope,
  Map<String, Object?> doc,
) {
  final cursor = _requireString(doc, 'cursor');
  validateStreamCursor(cursor);
  final upToDate = _requireBool(doc, 'upToDate');
  return StreamResumedMessage(
    envelope: envelope,
    cursor: cursor,
    upToDate: upToDate,
  );
}

ResyncRequiredMessage _decodeResyncRequired(
  Envelope envelope,
  Map<String, Object?> doc,
) {
  final reason = ResyncReason.parse(_requireString(doc, 'reason'));
  return ResyncRequiredMessage(envelope: envelope, reason: reason);
}

StreamDeliveryMessage _decodeStreamDelivery(
  Envelope envelope,
  Map<String, Object?> doc,
) {
  final seq = _requireInt(doc, 'seq');
  final cursor = _requireString(doc, 'cursor');
  validateStreamCursor(cursor);
  if (!doc.containsKey('message')) {
    throw const MissingFieldDecodeException('message');
  }
  final embedded = _decodeEmbeddedStreamDocument(
    doc['message'],
    field: 'message',
  );
  return StreamDeliveryMessage(
    envelope: envelope,
    seq: seq,
    cursor: cursor,
    message: embedded,
  );
}

HeartbeatMessage _decodeHeartbeat(
  Envelope envelope,
  Map<String, Object?> doc,
) {
  final cursor = _optionalString(doc, 'cursor');
  if (cursor != null) validateStreamCursor(cursor);
  final upToDate = _requireBool(doc, 'upToDate');
  return HeartbeatMessage(
    envelope: envelope,
    cursor: cursor,
    upToDate: upToDate,
  );
}

SessionUpdateMessage _decodeSessionUpdate(
  Envelope envelope,
  Map<String, Object?> doc,
) {
  if (!doc.containsKey('session')) {
    throw const MissingFieldDecodeException('session');
  }
  return SessionUpdateMessage(
    envelope: envelope,
    session: SessionView.fromJson(doc['session']),
  );
}

RequestUpdateMessage _decodeRequestUpdate(
  Envelope envelope,
  Map<String, Object?> doc,
) {
  if (!doc.containsKey('request')) {
    throw const MissingFieldDecodeException('request');
  }
  final request = RequestDescriptor.fromJson(doc['request']);
  final state = RequestState.parse(_requireString(doc, 'state'));
  final revision = _requireInt(doc, 'revision');
  return RequestUpdateMessage(
    envelope: envelope,
    request: request,
    state: state,
    revision: revision,
  );
}

CommandSubmitMessage _decodeCommandSubmit(
  Envelope envelope,
  Map<String, Object?> doc,
) {
  final commandId = _requireString(doc, 'commandId');
  final sessionId = _requireString(doc, 'sessionId');
  final expiresAtUnixMs = _optionalInt(doc, 'expiresAtUnixMs');
  if (!doc.containsKey('command')) {
    throw const MissingFieldDecodeException('command');
  }
  final command = CommandBody.fromJson(doc['command']);
  return CommandSubmitMessage(
    envelope: envelope,
    commandId: commandId,
    sessionId: sessionId,
    expiresAtUnixMs: expiresAtUnixMs,
    command: command,
  );
}

CommandReceiptMessage _decodeCommandReceipt(
  Envelope envelope,
  Map<String, Object?> doc,
) {
  return CommandReceiptMessage(
    envelope: envelope,
    receipt: CommandReceiptBody.fromJson(doc),
  );
}

CommandLookupMessage _decodeCommandLookup(
  Envelope envelope,
  Map<String, Object?> doc,
) {
  final commandId = _requireString(doc, 'commandId');
  return CommandLookupMessage(envelope: envelope, commandId: commandId);
}

CommandLookupResultMessage _decodeCommandLookupResult(
  Envelope envelope,
  Map<String, Object?> doc,
) {
  final commandId = _requireString(doc, 'commandId');
  if (!doc.containsKey('result')) {
    throw const MissingFieldDecodeException('result');
  }
  final resultObj = doc['result'];
  if (resultObj is! Map<String, Object?>) {
    throw const InvalidFieldDecodeException('result', 'must be an object');
  }
  final tag = _requireString(resultObj, 'result', parent: 'result');
  switch (tag) {
    case 'notFound':
      return CommandLookupResultMessage(
        envelope: envelope,
        commandId: commandId,
      );
    case 'found':
      final receiptObj = resultObj['receipt'];
      if (receiptObj is! Map<String, Object?>) {
        throw const InvalidFieldDecodeException(
          'result.receipt',
          'must be an object',
        );
      }
      final receipt = CommandReceiptBody.fromJson(receiptObj);
      return CommandLookupResultMessage(
        envelope: envelope,
        commandId: commandId,
        foundReceipt: receipt,
      );
    default:
      throw InvalidFieldDecodeException('result', 'unknown result tag `$tag`');
  }
}

StartSessionMessage _decodeStartSession(
  Envelope envelope,
  Map<String, Object?> doc,
) {
  return StartSessionMessage(
    envelope: envelope,
    commandId: _requireString(doc, 'commandId'),
    productId: _requireString(doc, 'productId'),
    projectId: _requireString(doc, 'projectId'),
    prompt: _requireString(doc, 'prompt'),
    confirmed: _requireBool(doc, 'confirmed'),
    expiresAtUnixMs: _optionalInt(doc, 'expiresAtUnixMs'),
  );
}

ProjectListMessage _decodeProjectList(
  Envelope envelope,
  Map<String, Object?> doc,
) {
  final rawProjects = _requireList(doc, 'projects');
  if (rawProjects.length > maxListedProjects) {
    throw LimitExceededDecodeException(
      field: 'projects',
      limit: maxListedProjects,
      found: rawProjects.length,
    );
  }
  final projects = <ProjectSummary>[];
  for (final item in rawProjects) {
    projects.add(ProjectSummary.fromJson(item));
  }
  return ProjectListMessage(
    envelope: envelope,
    projects: List<ProjectSummary>.unmodifiable(projects),
    truncated: _requireBool(doc, 'truncated'),
    newProjects: NewProjects.read(doc),
  );
}

SessionTextsMessage _decodeSessionTexts(
  Envelope envelope,
  Map<String, Object?> doc,
) {
  final rawSessions = _requireList(doc, 'sessions');
  _validateCount(rawSessions.length, 'sessions', maxListedSessionTexts);
  return SessionTextsMessage(
    envelope: envelope,
    sessions: List<SessionText>.unmodifiable(
      rawSessions.map(SessionText.fromJson),
    ),
  );
}

SessionMessageMessage _decodeSessionMessage(
  Envelope envelope,
  Map<String, Object?> doc,
) {
  final message =
      doc['message'] == null ? null : _requireEntry(doc['message'], 'message');
  return SessionMessageMessage(
    envelope: envelope,
    sessionId: _requireString(doc, 'sessionId'),
    message: message == null
        ? null
        : SessionFullMessage(
            text: _requireString(message, 'text', parent: 'message'),
            truncated: message['truncated'] != null &&
                _requireBool(message, 'truncated'),
          ),
  );
}

SessionConversationMessage _decodeSessionConversation(
  Envelope envelope,
  Map<String, Object?> doc,
) {
  final page = doc['page'] == null ? null : _requireEntry(doc['page'], 'page');
  return SessionConversationMessage(
    envelope: envelope,
    sessionId: _requireString(doc, 'sessionId'),
    page: page == null
        ? null
        : ConversationPage(
            messages: List<SpokenMessage>.unmodifiable(<SpokenMessage>[
              for (final item in _optionalEntries(page, 'messages'))
                SpokenMessage(
                  id: _requireString(item, 'id', parent: 'messages'),
                  from: Speaker.parse(
                    _requireString(item, 'from', parent: 'messages'),
                  ),
                  text: _requireString(item, 'text', parent: 'messages'),
                  truncated: item['truncated'] != null &&
                      _requireBool(item, 'truncated'),
                  atUnixMs: _optionalInt(item, 'atUnixMs'),
                ),
            ]),
            before: _optionalString(page, 'before'),
            partial: page['partial'] != null && _requireBool(page, 'partial'),
          ),
  );
}

Map<String, Object?> _requireEntry(Object? raw, String field) {
  if (raw is Map<String, Object?>) return raw;
  throw InvalidFieldDecodeException(field, 'entry must be an object');
}

/// Le voci di un elenco facoltativo: assente vale vuoto.
Iterable<Map<String, Object?>> _optionalEntries(
  Map<String, Object?> doc,
  String key,
) =>
    doc[key] == null
        ? const <Map<String, Object?>>[]
        : _requireList(doc, key).map((item) => _requireEntry(item, key));

DiscoveryHintMessage _decodeDiscoveryHint(
  Envelope envelope,
  Map<String, Object?> doc,
) {
  final rawList = _requireList(doc, 'sessionIds');
  if (rawList.length > maxHintedSessions) {
    throw LimitExceededDecodeException(
      field: 'sessionIds',
      limit: maxHintedSessions,
      found: rawList.length,
    );
  }
  final ids = <String>[];
  for (final item in rawList) {
    if (item is! String) {
      throw const InvalidFieldDecodeException(
        'sessionIds',
        'each sessionId must be a string',
      );
    }
    ids.add(item);
  }
  return DiscoveryHintMessage(
    envelope: envelope,
    sessionIds: List<String>.unmodifiable(ids),
  );
}

ErrorProtocolMessage _decodeError(
  Envelope envelope,
  Map<String, Object?> doc,
) {
  if (!doc.containsKey('error')) {
    throw const MissingFieldDecodeException('error');
  }
  return ErrorProtocolMessage(
    envelope: envelope,
    error: ProtocolError.fromJson(doc['error']),
  );
}

StatusReportMessage _decodeStatusReport(
  Envelope envelope,
  Map<String, Object?> doc,
) {
  final hubVersion = _requireString(doc, 'hubVersion');
  if (!doc.containsKey('identity')) {
    throw const MissingFieldDecodeException('identity');
  }
  final identity = HubIdentityState.fromJson(doc['identity']);
  return StatusReportMessage(
    envelope: envelope,
    hubVersion: hubVersion,
    identity: identity,
  );
}

ProtocolMessage _decodeEmbeddedStreamDocument(
  Object? raw, {
  required String field,
}) {
  if (raw is! Map<String, Object?>) {
    throw InvalidFieldDecodeException(
      field,
      'must be a complete controller stream document',
    );
  }
  // Controlla il tipo dichiarato prima di decodificare, così un messaggio di
  // stream annidato viene rifiutato subito senza seguire l'annidamento.
  final declaredSurface = raw['surface'];
  final declaredType = raw['type'];
  if (declaredSurface != ApiSurface.controller.wireName ||
      declaredType is! String) {
    throw InvalidFieldDecodeException(
      field,
      'must embed a sessionUpdate or requestUpdate on the controller surface',
    );
  }
  final parsedType = ProtocolMessageType.parse(
    ApiSurface.controller,
    declaredType,
  );
  if (parsedType == null || !parsedType.isStreamDocument) {
    throw InvalidFieldDecodeException(
      field,
      'must embed a sessionUpdate or requestUpdate on the controller surface',
    );
  }

  try {
    final res = decodeProtocolDocument(raw);
    if (res is! SupportedProtocolDocument) {
      throw InvalidFieldDecodeException(
        field,
        'embedded document version is unsupported',
      );
    }
    return res.message;
  } on LimitExceededDecodeException catch (e) {
    throw LimitExceededDecodeException(
      field: field,
      limit: e.limit,
      found: e.found,
    );
  } on ProtocolDecodeException catch (e) {
    throw InvalidFieldDecodeException(field, e.toString());
  }
}

void _validateEmbeddedStreamDocument(
  ProtocolMessage message, {
  required String field,
}) {
  if (!message.messageType.isStreamDocument) {
    throw InvalidFieldDecodeException(
      field,
      'must embed a sessionUpdate or requestUpdate',
    );
  }
  try {
    message.validate();
  } on LimitExceededDecodeException catch (e) {
    throw LimitExceededDecodeException(
      field: field,
      limit: e.limit,
      found: e.found,
    );
  } on ProtocolDecodeException catch (e) {
    throw InvalidFieldDecodeException(field, e.toString());
  }
}

// --- Validatori del contratto ------------------------------------------------

void validateIdentifier(String value, {required String field}) {
  if (value.isEmpty) {
    throw InvalidFieldDecodeException(field, 'must not be empty');
  }
  final bytes = utf8.encode(value);
  if (bytes.length > maxIdBytes) {
    throw LimitExceededDecodeException(
      field: field,
      limit: maxIdBytes,
      found: bytes.length,
    );
  }
  for (final b in bytes) {
    final isAlphaNum = (b >= 0x30 && b <= 0x39) ||
        (b >= 0x41 && b <= 0x5A) ||
        (b >= 0x61 && b <= 0x7A);
    final isAllowedPunct =
        b == 0x2E || b == 0x5F || b == 0x3A || b == 0x2D; // . _ : -
    if (!isAlphaNum && !isAllowedPunct) {
      throw InvalidFieldDecodeException(
        field,
        'contains characters outside [A-Za-z0-9._:-]',
      );
    }
  }
}

void validateStreamCursor(String value, {String field = 'cursor'}) {
  if (value.isEmpty) {
    throw InvalidFieldDecodeException(field, 'must not be empty');
  }
  final bytes = utf8.encode(value);
  if (bytes.length > maxCursorBytes) {
    throw InvalidFieldDecodeException(field, 'exceeds working cursor limit');
  }
  for (final b in bytes) {
    // ASCII graphic: 0x21..0x7E (printable without spaces)
    if (b < 0x21 || b > 0x7E) {
      throw InvalidFieldDecodeException(
        field,
        'contains characters outside printable ASCII without spaces',
      );
    }
  }
}

void validateActionDigest(String value, {String field = 'action.digest'}) {
  if (value.length < minDigestChars) {
    throw InvalidFieldDecodeException(
      field,
      'must contain at least 16 hexadecimal characters',
    );
  }
  if (value.length > maxDigestBytes) {
    throw InvalidFieldDecodeException(
      field,
      'exceeds maximum digest length',
    );
  }
  if (value.length.isOdd) {
    throw InvalidFieldDecodeException(
      field,
      'must contain an even number of hexadecimal characters',
    );
  }
  for (var i = 0; i < value.length; i++) {
    final c = value.codeUnitAt(i);
    final isHex = (c >= 0x30 && c <= 0x39) ||
        (c >= 0x41 && c <= 0x46) ||
        (c >= 0x61 && c <= 0x66);
    if (!isHex) {
      throw InvalidFieldDecodeException(
        field,
        'contains non-hexadecimal characters',
      );
    }
  }
}

void validateShortText(String value, {required String field}) {
  if (value.isEmpty) {
    throw InvalidFieldDecodeException(field, 'must not be empty');
  }
  _validateChars(
    value,
    field: field,
    maxChars: maxShortTextChars,
    allowLinebreaks: false,
  );
}

void validateDetailText(String value, {required String field}) {
  if (value.isEmpty) {
    throw InvalidFieldDecodeException(field, 'must not be empty');
  }
  _validateChars(
    value,
    field: field,
    maxChars: maxDetailChars,
    allowLinebreaks: true,
  );
}

void validateReplyText(String value, {required String field}) {
  if (value.isEmpty) {
    throw InvalidFieldDecodeException(field, 'must not be empty');
  }
  _validateChars(
    value,
    field: field,
    maxChars: maxReplyTextChars,
    allowLinebreaks: true,
  );
}

void validateVersionLabel(String value, {required String field}) {
  if (value.isEmpty) {
    throw InvalidFieldDecodeException(field, 'must not be empty');
  }
  final bytes = utf8.encode(value);
  if (bytes.length > 64) {
    throw LimitExceededDecodeException(
      field: field,
      limit: 64,
      found: bytes.length,
    );
  }
  for (final b in bytes) {
    final isAlphaNum = (b >= 0x30 && b <= 0x39) ||
        (b >= 0x41 && b <= 0x5A) ||
        (b >= 0x61 && b <= 0x7A);
    final isPunct =
        b == 0x2E || b == 0x2B || b == 0x2D || b == 0x5F; // . + - _
    if (!isAlphaNum && !isPunct) {
      throw InvalidFieldDecodeException(
        field,
        'contains characters outside [A-Za-z0-9.+-_]',
      );
    }
  }
}

void _validateChars(
  String value, {
  required String field,
  required int maxChars,
  required bool allowLinebreaks,
}) {
  final runes = value.runes.toList(growable: false);
  if (runes.length > maxChars) {
    throw LimitExceededDecodeException(
      field: field,
      limit: maxChars,
      found: runes.length,
    );
  }
  for (final r in runes) {
    final isBreak =
        allowLinebreaks && (r == 0x0A || r == 0x0D || r == 0x09); // \n \r \t
    final isControl = (r >= 0x00 && r <= 0x1F) || (r >= 0x7F && r <= 0x9F);
    if (isControl && !isBreak) {
      throw InvalidFieldDecodeException(field, 'contains a control character');
    }
  }
}

void _validateCount(int found, String field, int limit) {
  if (found > limit) {
    throw LimitExceededDecodeException(
      field: field,
      limit: limit,
      found: found,
    );
  }
}

/// Un testo scritto dall'agente e mostrato a una persona: come l'hub, rifiuta
/// i caratteri che possono alterarne la lettura (controlli, bidirezionali,
/// larghezza zero, separatori). Il rifiuto dice il campo, mai il contenuto.
void _validateShown(
  String? value,
  String field,
  int maxChars, {
  bool allowNewlines = false,
}) {
  if (value == null) return;
  if (value.isEmpty) {
    throw InvalidFieldDecodeException(field, 'must not be empty');
  }
  _validateCount(value.runes.length, field, maxChars);
  for (final r in value.runes) {
    if (allowNewlines && r == 0x0A) continue;
    final deceptive = r <= 0x1F ||
        (r >= 0x7F && r <= 0x9F) ||
        r == 0x061C ||
        (r >= 0x200B && r <= 0x200F) ||
        (r >= 0x2028 && r <= 0x202E) ||
        (r >= 0x2060 && r <= 0x2064) ||
        (r >= 0x2066 && r <= 0x2069) ||
        r == 0xFEFF;
    if (deceptive) {
      throw InvalidFieldDecodeException(field, 'contains a control character');
    }
  }
}

void _validateProjectList(List<ProjectSummary> projects) {
  if (projects.length > maxListedProjects) {
    throw LimitExceededDecodeException(
      field: 'projects',
      limit: maxListedProjects,
      found: projects.length,
    );
  }
  String? previous;
  for (final project in projects) {
    project.validate();
    if (previous != null && previous.compareTo(project.projectId) >= 0) {
      throw const InvalidFieldDecodeException(
        'projects',
        'must list distinct project identifiers in ascending order',
      );
    }
    previous = project.projectId;
  }
}

/// Regola di lavoro di un identificativo dell'elenco locale (AD-059):
/// `prj.` più 16 cifre esadecimali, i primi 8 byte di `SHA-256` del percorso
/// canonico. Sul filo si scrivono in minuscolo; le maiuscole si accettano.
void validateProjectId(String value, {required String field}) {
  if (value.isEmpty) {
    throw InvalidFieldDecodeException(field, 'must not be empty');
  }
  if (!_projectIdPattern.hasMatch(value)) {
    throw InvalidFieldDecodeException(
      field,
      'must be `prj.` followed by 16 hexadecimal digits',
    );
  }
}

void _validateCapabilities(List<String> capabilities, {required String field}) {
  if (capabilities.length > maxDeclaredCapabilities) {
    throw LimitExceededDecodeException(
      field: field,
      limit: maxDeclaredCapabilities,
      found: capabilities.length,
    );
  }
  final seen = <String>{};
  for (final c in capabilities) {
    validateIdentifier(c, field: field);
    if (!seen.add(c)) {
      throw InvalidFieldDecodeException(field, 'contains duplicate capability');
    }
  }
}

void _validateUnavailableCapabilities(
  List<String> declared,
  List<UnavailableCapability> unavailable,
) {
  const field = 'unavailableCapabilities';
  if (unavailable.length > maxDeclaredCapabilities) {
    throw LimitExceededDecodeException(
      field: field,
      limit: maxDeclaredCapabilities,
      found: unavailable.length,
    );
  }
  if (unavailable.isEmpty) return;
  final declaredSet = declared.toSet();
  final seen = <String>{};
  for (final entry in unavailable) {
    validateIdentifier(entry.capability, field: field);
    if (!seen.add(entry.capability)) {
      throw const InvalidFieldDecodeException(
        field,
        'contains a duplicate capability',
      );
    }
    if (declaredSet.contains(entry.capability)) {
      throw const InvalidFieldDecodeException(
        field,
        'contains a capability also present in capabilities',
      );
    }
  }
}

String _requireString(
  Map<String, Object?> map,
  String key, {
  String? parent,
}) {
  if (!map.containsKey(key)) {
    if (parent != null) {
      throw InvalidFieldDecodeException(parent, 'missing required field `$key`');
    }
    throw MissingFieldDecodeException(key);
  }
  final value = map[key];
  if (value is! String) {
    final field = parent != null ? '$parent.$key' : key;
    throw InvalidFieldDecodeException(field, 'must be a string');
  }
  return value;
}

String? _optionalString(
  Map<String, Object?> map,
  String key, {
  String? parent,
}) {
  if (!map.containsKey(key) || map[key] == null) return null;
  final value = map[key];
  if (value is! String) {
    final field = parent != null ? '$parent.$key' : key;
    throw InvalidFieldDecodeException(field, 'must be a string');
  }
  return value;
}

int _requireInt(
  Map<String, Object?> map,
  String key, {
  String? parent,
}) {
  if (!map.containsKey(key)) {
    if (parent != null) {
      throw InvalidFieldDecodeException(parent, 'missing required field `$key`');
    }
    throw MissingFieldDecodeException(key);
  }
  final value = map[key];
  if (value is! int) {
    final field = parent != null ? '$parent.$key' : key;
    throw InvalidFieldDecodeException(field, 'must be an integer');
  }
  return value;
}

int? _optionalInt(
  Map<String, Object?> map,
  String key, {
  String? parent,
}) {
  if (!map.containsKey(key) || map[key] == null) return null;
  final value = map[key];
  if (value is! int) {
    final field = parent != null ? '$parent.$key' : key;
    throw InvalidFieldDecodeException(field, 'must be an integer');
  }
  return value;
}

bool _requireBool(
  Map<String, Object?> map,
  String key, {
  String? parent,
}) {
  if (!map.containsKey(key)) {
    if (parent != null) {
      throw InvalidFieldDecodeException(parent, 'missing required field `$key`');
    }
    throw MissingFieldDecodeException(key);
  }
  final value = map[key];
  if (value is! bool) {
    final field = parent != null ? '$parent.$key' : key;
    throw InvalidFieldDecodeException(field, 'must be a boolean');
  }
  return value;
}

List<Object?> _requireList(
  Map<String, Object?> map,
  String key, {
  String? parent,
}) {
  if (!map.containsKey(key)) {
    if (parent != null) {
      throw InvalidFieldDecodeException(parent, 'missing required field `$key`');
    }
    throw MissingFieldDecodeException(key);
  }
  final value = map[key];
  if (value is! List<Object?>) {
    final field = parent != null ? '$parent.$key' : key;
    throw InvalidFieldDecodeException(field, 'must be an array');
  }
  return value;
}
