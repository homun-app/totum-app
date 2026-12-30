import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/protocol/protocol_models.dart';
import 'package:totum_flutter/transport/controller_grants.dart';

void main() {
  group('un telefono senza permessi', () {
    test('grant vuoti non consentono nulla', () {
      expect(ControllerGrantConfig.none.allowsNothing, isTrue);
    });

    test('nessuna destinazione basta, anche con tipi e azioni', () {
      const grants = ControllerGrantConfig(
        destinations: <String>{},
        actions: <ControllerAction>{ControllerAction.startSession},
      );
      expect(grants.allowsNothing, isTrue);
    });

    test('destinazioni senza tipi né azioni non consentono nulla', () {
      const grants = ControllerGrantConfig(
        destinations: <String>{'hub'},
        allowedKinds: <RequestKind>{},
      );
      expect(grants.allowsNothing, isTrue);
    });

    test('un permesso qualsiasi basta per non mostrare la riga dell\'accesso', () {
      expect(ControllerGrantConfig.localTest.allowsNothing, isFalse);
      expect(ControllerGrantConfig.fullAccess.allowsNothing, isFalse);
      const onlyLow = ControllerGrantConfig(
        destinations: <String>{'hub'},
        allowedKinds: <RequestKind>{RequestKind.approval},
        maxClass: RiskClass.low,
      );
      expect(onlyLow.allowsNothing, isFalse);
      const onlyStart = ControllerGrantConfig(
        destinations: <String>{'hub'},
        actions: <ControllerAction>{ControllerAction.startSession},
      );
      expect(onlyStart.allowsNothing, isFalse);
    });
  });
}
