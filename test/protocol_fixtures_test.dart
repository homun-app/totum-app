import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';

void main() {
  const validFixtures = <String>[
    'test/fixtures/valid/stream-open.json',
    'test/fixtures/valid/stream-open-fresh.json',
    'test/fixtures/valid/stream-snapshot.json',
    'test/fixtures/valid/stream-snapshot-part.json',
    'test/fixtures/valid/stream-resumed.json',
    'test/fixtures/valid/resync-required.json',
    'test/fixtures/valid/stream-delivery.json',
    'test/fixtures/valid/heartbeat.json',
    'test/fixtures/valid/session-update.json',
    'test/fixtures/valid/session-update-ended.json',
    'test/fixtures/valid/request-update.json',
    'test/fixtures/valid/command-submit.json',
    'test/fixtures/valid/command-receipt.json',
    'test/fixtures/valid/command-receipt-rejected-confirmation-required.json',
    'test/fixtures/valid/command-receipt-rejected-permission-denied.json',
    'test/fixtures/valid/command-lookup.json',
    'test/fixtures/valid/command-lookup-result.json',
    'test/fixtures/valid/start-session.json',
    'test/fixtures/valid/command-receipt-start-session.json',
    'test/fixtures/valid/list-projects.json',
    'test/fixtures/valid/project-list.json',
    'test/fixtures/valid/discovery-hint.json',
    'test/fixtures/valid/error.json',
    'test/fixtures/valid/admin-status-report.json',
  ];

  group('Contract fixtures round-trip & validation', () {
    for (final path in validFixtures) {
      test('decodes, validates, and round-trips $path', () {
        final rawText = File(path).readAsStringSync();
        final rawJson = jsonDecode(rawText) as Map<String, Object?>;

        final decoded = decodeProtocolJson(rawText);
        expect(decoded, isA<SupportedProtocolDocument>());
        final message = (decoded as SupportedProtocolDocument).message;

        final reEncodedText = encodeProtocolMessage(message);
        final reEncodedJson =
            jsonDecode(reEncodedText) as Map<String, Object?>;
        expect(reEncodedJson, equals(rawJson));

        final secondDecode = decodeProtocolJson(reEncodedText);
        expect(secondDecode, isA<SupportedProtocolDocument>());
        expect(
          (secondDecode as SupportedProtocolDocument).message,
          equals(message),
        );
      });
    }

    test('future protocol major version and future schemaVersion yield explicit UnsupportedSchemaResult', () {
      final v2Text =
          File('test/fixtures/incompatible/adapter-hello-v2.json')
              .readAsStringSync();
      final v2Result = decodeProtocolJson(v2Text);
      expect(
        v2Result,
        isA<UnsupportedSchemaResult>()
            .having((r) => r.surface, 'surface', 'adapter')
            .having(
              (r) => r.protocolVersion,
              'protocolVersion',
              const ProtocolVersion(major: 2, minor: 0),
            ),
      );

      final futureSchema = decodeProtocolDocument({
        'schemaVersion': 2,
        'surface': 'controller',
        'version': {'major': 1, 'minor': 0},
        'id': 'future-doc',
        'type': 'totallyNewFutureType',
        'uninterpretableField': [1, 2, 3],
      });
      expect(
        futureSchema,
        isA<UnsupportedSchemaResult>()
            .having((r) => r.schemaVersion, 'schemaVersion', 2),
      );
    });

    test('ignores unknown additive fields while validating mandatory fields and types', () {
      final baseText =
          File('test/fixtures/valid/session-update.json').readAsStringSync();
      final doc = jsonDecode(baseText) as Map<String, Object?>;
      doc['futureTopLevelField'] = {'nested': true};
      final sessionMap = Map<String, Object?>.from(
        doc['session']! as Map<String, Object?>,
      );
      sessionMap['futureSessionMetric'] = 42;
      sessionMap['conversation'] = {
        'conversationId': 'conv.shared',
        'extraOpaqueHint': 'ignored',
      };
      sessionMap['execution'] = {
        'executionId': '4242:1796398588002',
        'extraExecField': 'ignored',
      };
      doc['session'] = sessionMap;

      final decoded = decodeProtocolDocument(doc);
      expect(decoded, isA<SupportedProtocolDocument>());
      final msg =
          (decoded as SupportedProtocolDocument).message as SessionUpdateMessage;
      expect(msg.session.conversation?.conversationId, 'conv.shared');
      expect(msg.session.execution?.executionId, '4242:1796398588002');

      // I campi sconosciuti non vengono riscritti in codifica
      final roundTripped = msg.toJson();
      expect(roundTripped.containsKey('futureTopLevelField'), isFalse);

      // Tipo errato su campo obbligatorio -> rifiuto strutturato
      final badRevision = Map<String, Object?>.from(doc);
      badRevision['session'] = {
        ...sessionMap,
        'revision': 'two',
      };
      expect(
        () => decodeProtocolDocument(badRevision),
        throwsA(isA<InvalidFieldDecodeException>()),
      );

      // Capability presente sia tra le effettive che tra le assenti -> rifiuto (AD-027)
      final overlapCaps = Map<String, Object?>.from(doc);
      overlapCaps['session'] = {
        ...sessionMap,
        'capabilities': ['readStatus', 'reply'],
        'unavailableCapabilities': [
          {'capability': 'reply', 'reason': 'notImplemented'},
        ],
      };
      expect(
        () => decodeProtocolDocument(overlapCaps),
        throwsA(
          isA<InvalidFieldDecodeException>()
              .having((e) => e.field, 'field', 'unavailableCapabilities'),
        ),
      );
    });

    test('rejects nested stream messages inside streamDelivery or streamSnapshot without recursion', () {
      final deliveryText =
          File('test/fixtures/valid/stream-delivery.json').readAsStringSync();
      final outer = jsonDecode(deliveryText) as Map<String, Object?>;
      final nested = jsonDecode(deliveryText) as Map<String, Object?>;
      outer['message'] = nested;

      expect(
        () => decodeProtocolDocument(outer),
        throwsA(
          isA<InvalidFieldDecodeException>()
              .having((e) => e.field, 'field', 'message'),
        ),
      );
    });

    test('enforces AD-019 riskBasis and risk invariants on requestUpdate', () {
      final reqText =
          File('test/fixtures/valid/request-update.json').readAsStringSync();
      final doc = jsonDecode(reqText) as Map<String, Object?>;
      final req =
          Map<String, Object?>.from(doc['request']! as Map<String, Object?>);

      // absent con risk != high -> rifiutato
      req['riskBasis'] = 'absent';
      req.remove('reportedRisk');
      req['risk'] = 'medium';
      doc['request'] = req;
      expect(
        () => decodeProtocolDocument(doc),
        throwsA(
          isA<InvalidFieldDecodeException>()
              .having((e) => e.field, 'field', 'risk'),
        ),
      );
    });
  });
}
