// I messaggi in attesa, nella custodia cifrata del telefono (AD-107): è
// l'unico posto in cui un testo della persona resta su disco, e soltanto
// finché non parte, non si annulla o non scade.

import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../identity/validation.dart';
import '../logic/outbox.dart';
import '../models/models.dart' show SentText;
import 'secure_records.dart';

const String outboxRecordKey = 'totum.outbox.v1';
const String handedRecordKey = 'totum.handed.v1';

final outboxStoreProvider = Provider<OutboxStore>((ref) => OutboxStore());

final class OutboxStore {
  OutboxStore({SecureRecords? records})
    : _records = records ?? PlatformSecureRecords();

  final SecureRecords _records;
  Future<void> _last = Future<void>.value();

  /// Non lancia mai: un record illeggibile vale vuoto.
  Future<List<QueuedText>> load() async {
    try {
      final raw = await _records.read(outboxRecordKey);
      if (raw == null) return const <QueuedText>[];
      final record = Map<String, Object?>.from(jsonDecode(raw) as Map);
      expectOnlyKeys(record, const <String>{'schemaVersion', 'texts'});
      requireSchemaVersion(record);
      return <QueuedText>[
        for (final entry
            in (record['texts']! as List<Object?>)
                .cast<Map<String, Object?>>())
          QueuedText(
            commandId: entry['id']! as String,
            sessionId: entry['session']! as String,
            conversationId: entry['chat'] as String?,
            text: entry['text']! as String,
            atMs: entry['at']! as int,
            suggested: entry['hint'] as bool? ?? false,
            hadTexts: entry['texts'] as bool? ?? false,
            triedUntilMs: entry['tried'] as int?,
          ),
      ];
    } on Object {
      return const <QueuedText>[];
    }
  }

  /// I messaggi che il computer ha preso ma l'agente non ancora, per lavoro:
  /// se non partono, la persona riprende il testo anche a app riaperta.
  Future<Map<String, SentText>> loadHanded() async {
    try {
      final raw = await _records.read(handedRecordKey);
      if (raw == null) return const <String, SentText>{};
      final record = Map<String, Object?>.from(jsonDecode(raw) as Map);
      expectOnlyKeys(record, const <String>{'schemaVersion', 'texts'});
      requireSchemaVersion(record);
      return <String, SentText>{
        for (final entry
            in (record['texts']! as List<Object?>)
                .cast<Map<String, Object?>>())
          entry['session']! as String: SentText(
            entry['text']! as String,
            atMs: entry['at']! as int,
          ),
      };
    } on Object {
      return const <String, SentText>{};
    }
  }

  Future<void> saveHanded(Map<String, SentText> texts) {
    final next = _last.then(
      (_) => texts.isEmpty
          ? _records.delete(handedRecordKey)
          : _records.write(
              handedRecordKey,
              jsonEncode(<String, Object?>{
                'schemaVersion': 1,
                'texts': <Object?>[
                  for (final MapEntry(:key, :value) in texts.entries)
                    <String, Object?>{
                      'session': key,
                      'text': value.text,
                      'at': value.atMs,
                    },
                ],
              }),
            ),
    );
    _last = next.catchError((Object _) {});
    return next;
  }

  /// Una scrittura alla volta, nell'ordine in cui si chiedono: l'ultima è
  /// quella che resta. Senza messaggi non resta nemmeno il record.
  Future<void> save(List<QueuedText> texts) {
    final next = _last.then((_) => _write(texts));
    _last = next.catchError((Object _) {});
    return next;
  }

  Future<void> _write(List<QueuedText> texts) => texts.isEmpty
      ? _records.delete(outboxRecordKey)
      : _records.write(
          outboxRecordKey,
          jsonEncode(<String, Object?>{
            'schemaVersion': 1,
            'texts': <Object?>[
              for (final it in texts)
                <String, Object?>{
                  'id': it.commandId,
                  'session': it.sessionId,
                  'chat': ?it.conversationId,
                  'text': it.text,
                  'at': it.atMs,
                  if (it.suggested) 'hint': true,
                  if (it.hadTexts) 'texts': true,
                  'tried': ?it.triedUntilMs,
                },
            ],
          }),
        );
}
