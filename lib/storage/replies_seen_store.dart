// Quali risposte la persona ha già visto su questo telefono (AD-073).
//
// Il record dice soltanto, per una sessione, l'ora della risposta vista: nessun
// titolo, messaggio o altro testo dell'agente (TB-15). Le voci scadono con la
// novità della risposta, quindi restano poche.

import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../identity/validation.dart';
import 'secure_records.dart';

/// Chiave del record nella custodia.
const String repliesSeenRecordKey = 'totum.replies.v1';

const String _seenField = 'seen';

/// Custodia delle risposte viste. In produzione l'archivio protetto; in prova
/// un finto.
abstract interface class RepliesSeenStore {
  /// Sessione e ora della risposta vista. Non lancia mai: un record
  /// illeggibile vale come assente.
  Future<Map<String, int>> load();

  Future<void> save(Map<String, int> seen);
}

final repliesSeenStoreProvider = Provider<RepliesSeenStore>(
  (ref) => CustodyRepliesSeenStore(),
);

final class CustodyRepliesSeenStore implements RepliesSeenStore {
  CustodyRepliesSeenStore({SecureRecords? records})
    : _records = records ?? PlatformSecureRecords();

  final SecureRecords _records;

  @override
  Future<Map<String, int>> load() async {
    try {
      final raw = await _records.read(repliesSeenRecordKey);
      if (raw == null) return const <String, int>{};
      final record = Map<String, Object?>.from(jsonDecode(raw) as Map);
      expectOnlyKeys(record, const <String>{'schemaVersion', _seenField});
      requireSchemaVersion(record);
      return Map<String, int>.from(record[_seenField]! as Map);
    } on Object {
      return const <String, int>{};
    }
  }

  @override
  Future<void> save(Map<String, int> seen) => _records.write(
        repliesSeenRecordKey,
        jsonEncode(<String, Object?>{'schemaVersion': 1, _seenField: seen}),
      );
}
