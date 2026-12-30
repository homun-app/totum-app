// I lavori messi da parte su questo telefono: per ciascuno l'identificativo,
// delle ore e l'impronta di un'attesa. Nessun titolo, domanda o altro testo dell'agente (TB-15).

import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../identity/validation.dart';
import '../logic/later.dart';
import 'secure_records.dart';

/// Chiave del record nella custodia.
const String laterRecordKey = 'totum.later.v1';

final laterStoreProvider = Provider<LaterStore>((ref) => LaterStore());

final class LaterStore {
  LaterStore({SecureRecords? records})
    : _records = records ?? PlatformSecureRecords();

  final SecureRecords _records;

  /// Per sessione. Non lancia mai: un record illeggibile vale come assente, e
  /// i lavori tornano in lista.
  Future<Map<String, Later>> load() async {
    try {
      final raw = await _records.read(laterRecordKey);
      if (raw == null) return const <String, Later>{};
      final record = Map<String, Object?>.from(jsonDecode(raw) as Map);
      expectOnlyKeys(record, const <String>{'schemaVersion', 'later'});
      requireSchemaVersion(record);
      return <String, Later>{
        for (final MapEntry(:key, :value)
            in (record['later']! as Map<String, Object?>).entries)
          key: switch (value! as Map<String, Object?>) {
            final entry => Later(
              setAtMs: entry['set']! as int,
              slot: entry['slot']! as int,
              ask: entry['ask'] as String?,
              digest: entry['digest'] as String?,
              remindAtMs: entry['at'] as int?,
              activeAtMs: entry['active'] as int?,
            ),
          },
      };
    } on Object {
      return const <String, Later>{};
    }
  }

  Future<void> save(Map<String, Later> later) => _records.write(
    laterRecordKey,
    jsonEncode(<String, Object?>{
      'schemaVersion': 1,
      'later': <String, Object?>{
        for (final MapEntry(:key, :value) in later.entries)
          key: <String, Object?>{
            'set': value.setAtMs,
            'slot': value.slot,
            if (value.ask case final ask?
                when ask.isNotEmpty && !askedHere(ask))
              'ask': ask,
            'digest': ?value.digest,
            'at': ?value.remindAtMs,
            'active': ?value.activeAtMs,
          },
      },
    }),
  );
}
