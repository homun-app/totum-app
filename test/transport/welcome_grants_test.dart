import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/transport/controller_grants.dart';
import 'package:totum_flutter/transport/welcome.dart';

Map<String, Object?> _welcome({
  Object? actions,
  String maxClass = 'high',
}) =>
    <String, Object?>{
      'schemaVersion': 1,
      'type': 'welcome',
      'grantRevision': 3,
      'grants': <String, Object?>{
        'maxClass': maxClass,
        'destinations': <Object?>[
          <String, Object?>{'kind': 'hub'},
        ],
        'kinds': <Object?>['approval', 'input'],
        'actions': ?actions,
      },
      'relayCredential': 'a' * 64,
      'firstDelivery': false,
    };

Matcher get _rejected => throwsA(isA<ChannelContactException>());

void main() {
  const start = ControllerAction.startSession;

  group('AD-059: le azioni concesse arrivano con il frame welcome', () {
    test('assenti, l\'insieme è vuoto e nulla è concesso', () {
      final delivery = parseWelcome(_welcome());
      expect(delivery.grants.actions, isEmpty);
      expect(delivery.grants.permits(start), isFalse);
      expect(delivery.grants.canStartSession, isFalse);
      expect(delivery.grantRevision, 3);
    });

    test('un elenco vuoto vale come assente', () {
      final delivery = parseWelcome(_welcome(actions: const <Object?>[]));
      expect(delivery.grants.actions, isEmpty);
    });

    test('startSession concesso con classe high abilita l\'avvio', () {
      final delivery = parseWelcome(
        _welcome(actions: <Object?>['startSession']),
      );
      expect(delivery.grants.actions, {start});
      expect(delivery.grants.canStartSession, isTrue);
      // Gli altri grant non cambiano.
      expect(delivery.grants.destinations, {'hub'});
      expect(delivery.grants.allowedKinds, RequestKind.values.toSet());
      expect(delivery.grants.maxClass, RiskClass.high);
    });

    test('concesso con classe sotto high, l\'azione c\'è ma l\'avvio no', () {
      final delivery = parseWelcome(
        _welcome(actions: <Object?>['startSession'], maxClass: 'medium'),
      );
      expect(delivery.grants.permits(start), isTrue);
      expect(delivery.grants.canStartSession, isFalse);
    });

    test('i duplicati collassano in un insieme', () {
      final delivery = parseWelcome(
        _welcome(actions: <Object?>['startSession', 'startSession']),
      );
      expect(delivery.grants.actions, {start});
    });

    test('un\'azione che questo client non conosce non concede nulla e non chiude il canale',
        () {
      final unknown = parseWelcome(
        _welcome(actions: <Object?>['pauseSession']),
      );
      expect(unknown.grants.actions, isEmpty);
      expect(unknown.grants.canStartSession, isFalse);

      final mixed = parseWelcome(
        _welcome(actions: <Object?>['pauseSession', 'startSession']),
      );
      expect(mixed.grants.actions, {start});
      expect(mixed.grants.canStartSession, isTrue);
    });

    test('un campo actions malformato rifiuta la prima consegna', () {
      expect(() => parseWelcome(_welcome(actions: 'startSession')), _rejected);
      expect(() => parseWelcome(_welcome(actions: 1)), _rejected);
      expect(
        () => parseWelcome(_welcome(actions: <Object?>[1])),
        _rejected,
      );
      expect(
        () => parseWelcome(_welcome(actions: <Object?>[null])),
        _rejected,
      );
      expect(
        () => parseWelcome(
          _welcome(actions: <Object?>[
            <String, Object?>{'kind': 'startSession'},
          ]),
        ),
        _rejected,
      );
    });
  });

  group('ControllerGrantConfig', () {
    test('le configurazioni predefinite non concedono azioni', () {
      expect(ControllerGrantConfig.localTest.actions, isEmpty);
      expect(ControllerGrantConfig.none.actions, isEmpty);
      expect(const ControllerGrantConfig().actions, isEmpty);
    });

    test('copre un progetto con hub oppure project:<id>', () {
      const grants = ControllerGrantConfig(
        destinations: <String>{'project:prj.5e1d9c4b7a3028f6'},
        actions: <ControllerAction>{ControllerAction.startSession},
      );
      expect(grants.coversProject('prj.5e1d9c4b7a3028f6'), isTrue);
      expect(grants.coversProject('prj.0f3e8a2c5b7d9146'), isFalse);
      expect(ControllerGrantConfig.none.coversProject('prj.x'), isFalse);
      expect(
        ControllerGrantConfig.localTest.coversProject('prj.anything'),
        isTrue,
      );
    });

    test('il nome dell\'azione entra nella descrizione senza contenuti', () {
      const grants = ControllerGrantConfig(
        actions: <ControllerAction>{ControllerAction.startSession},
      );
      expect(grants.toString(), contains('actions: 1'));
      expect(ControllerGrantConfig.none.toString(), contains('actions: 0'));
    });
  });
}
