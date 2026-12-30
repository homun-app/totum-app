// AD-093 sul filo: gli stessi documenti delle prove del contratto
// (`new_project_wire.rs`).

import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';

const _id = 'prj.5e1d9c4b7a3028f6';

Map<String, Object?> _doc(
  String type,
  Map<String, Object?> fields, {
  bool reply = true,
}) => <String, Object?>{
  'surface': 'controller',
  'version': <String, Object?>{'major': 1, 'minor': 0},
  'id': 'm-1',
  if (reply) 'correlationId': 'phone-3',
  'type': type,
  ...fields,
};

ProtocolMessage _read(Map<String, Object?> doc) =>
    (decodeProtocolDocument(doc) as SupportedProtocolDocument).message;

Map<String, Object?> _list(Object? newProjects) =>
    _doc('projectList', <String, Object?>{
      'projects': <Object?>[],
      'truncated': false,
      'newProjects': ?newProjects,
    });

void main() {
  test('si leggono e si riscrivono identici', () {
    for (final doc in [
      _doc('createProject', {'name': 'Lista', 'confirmed': true}, reply: false),
      _doc('projectCreated', {'projectId': _id}),
      _doc('projectCreated', {'refusal': 'nameTaken'}),
      _list(null),
      _list(<String, Object?>{'approved': false, 'agents': <Object?>[]}),
      _list(<String, Object?>{
        'approved': true,
        'agents': <Object?>['claude-code', 'zcode'],
      }),
    ]) {
      expect(_read(doc).toJson(), doc);
    }
  });

  test('o il progetto o il motivo; agenti in ordine; un nome che ci stia', () {
    for (final wrong in [
      _doc('projectCreated', {}),
      _doc('projectCreated', {'projectId': _id, 'refusal': 'nameTaken'}),
      _doc('projectCreated', {'projectId': 'a/b'}),
      _doc('createProject', {'name': '', 'confirmed': true}, reply: false),
      _doc('createProject', {'name': 'a\nb', 'confirmed': true}, reply: false),
      _list('approved'),
      _list(<String, Object?>{
        'approved': true,
        'agents': <Object?>['zcode', 'claude-code'],
      }),
    ]) {
      expect(
        () => decodeProtocolDocument(wrong),
        throwsA(isA<ProtocolDecodeException>()),
        reason: '$wrong',
      );
    }
  });

  test('un motivo che non si conosce ancora vale come non riuscito', () {
    expect(
      _read(_doc('projectCreated', {'refusal': 'domani'})),
      isA<ProjectCreatedMessage>().having(
        (m) => m.refusal,
        'refusal',
        NewProjectRefusal.failed,
      ),
    );
  });
}
