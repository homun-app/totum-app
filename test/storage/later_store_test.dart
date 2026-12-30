// Ciò che il telefono ricorda di un lavoro messo da parte: identificativi,
// impronte e ore, mai un titolo o un testo.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/logic/later.dart';
import 'package:totum_flutter/storage/later_store.dart';

import '../support/fake_secure_records.dart';

void main() {
  test('torna com\'era', () async {
    final store = LaterStore(records: FakeSecureRecords());
    const all = <String, Later>{
      's.a': Later(
        setAtMs: 1, slot: 2000, ask: 'req.1', digest: 'd1', remindAtMs: 9, //
        activeAtMs: 3,
      ),
      's.b': Later(setAtMs: 2, slot: 2001),
    };
    await store.save(all);
    expect(await store.load(), all);
  });

  test('di una domanda il numero vale solo in memoria', () async {
    final records = FakeSecureRecords();
    final store = LaterStore(records: records);
    await store.save(const <String, Later>{
      's.a': Later(setAtMs: 1, slot: 2000, ask: 'question.3'),
    });
    expect((await store.load())['s.a']!.ask, isNull);
    expect(records.values[laterRecordKey], isNot(contains('question')));
  });

  test('nel record ci sono soltanto identificativi, impronte e ore', () async {
    final records = FakeSecureRecords();
    await LaterStore(records: records).save(const <String, Later>{
      's.a': Later(
        setAtMs: 1, slot: 2000, ask: 'req.1', digest: 'd1', remindAtMs: 9, //
        activeAtMs: 3,
      ),
    });
    final record = jsonDecode(records.values[laterRecordKey]!) as Map;
    expect(((record['later']! as Map)['s.a']! as Map).keys.toSet(), <String>{
      'set', 'slot', 'ask', 'digest', 'at', 'active', //
    });
  });

  test('un record illeggibile vale come assente', () async {
    final records = FakeSecureRecords()..values[laterRecordKey] = '{"x":';
    expect(await LaterStore(records: records).load(), isEmpty);
  });
}
