// Il telefono dice che il computer si è aggiornato senza copiare i dati
// (AD-139).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';

import 'support/home_harness.dart';
import 'support/scene.dart';

HubNoticesMessage _notices(DataNotSaved? reason) => HubNoticesMessage(
      envelope: sceneEnvelope(ProtocolMessageType.hubNotices),
      dataNotSaved: reason,
    );

ProtocolMessage _read(Map<String, Object?> json) =>
    (decodeProtocolDocument(json) as SupportedProtocolDocument).message;

void main() {
  test('gli avvisi si leggono come sono, e un motivo nuovo non li perde', () {
    for (final reason in <DataNotSaved?>[null, ...DataNotSaved.values]) {
      final json = _notices(reason).toJson();
      expect(json['dataNotSaved'], reason?.name);
      expect(_read(json), _notices(reason));
    }
    expect(
      _read(<String, Object?>{..._notices(null).toJson(), 'dataNotSaved': 'boh'}),
      _notices(DataNotSaved.other),
    );
  });

  testWidgets('la home lo dice finché la copia manca', (tester) async {
    final scene = await Scene.open(tester);
    Future<void> hear(DataNotSaved? reason) async {
      scene.hub.transport.emitProtocolMessage(_notices(reason));
      await settle(tester);
    }

    final notice = find.byKey(const Key('data.notice'));
    await hear(null);
    expect(notice, findsNothing);
    await hear(DataNotSaved.noSpace);
    expect(notice, findsOneWidget);
    expect(find.textContaining('Libera spazio'), findsOneWidget);
    await hear(DataNotSaved.other);
    expect(find.textContaining('non è riuscita'), findsOneWidget);
    await hear(null);
    expect(notice, findsNothing);
    await scene.close();
  });
}
