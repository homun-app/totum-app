// Il componente vero del «Fuori casa» dentro l'app: si carica, fa una chiave e
// apre il suo socket. Il ponte non esiste, e non esce nulla dal telefono.
//
//   flutter test integration_test/away_native_test.dart -d <simulatore>

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:totum_flutter/state/network_changes.dart';
import 'package:totum_flutter/transport/away_road.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('il componente si carica, apre il socket e lo toglie', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final native = AwayNative.load();
      expect(native, isNotNull, reason: 'app costruita senza il componente');
      final folder = await networkChannel.invokeMethod<String>('privateFolder');
      expect(folder, isNotNull);
      final socket = '$folder/s';
      expect(utf8.encode(socket).length, lessThan(104));

      final phone = await native!.newKey();
      final computer = await native.newKey();
      expect(phone, matches(RegExp(r'^[0-9a-f]{128}$')));

      final outcome = await native.open(
        jsonEncode(<String, Object?>{
          'secret': phone.substring(0, 64),
          'computer': computer.substring(64),
          'bridge': <String, Object?>{'url': 'https://127.0.0.1:9'},
          'permit': 'prova',
          'socket': socket,
        }),
      );
      expect(outcome, 0);
      final near = await Socket.connect(
        InternetAddress(socket, type: InternetAddressType.unix),
        0,
      );
      near.destroy();
      expect(native.stage(), greaterThanOrEqualTo(0));
      await native.close();
      expect(native.stage(), -1);
      expect(File(socket).existsSync(), isFalse);
    });
  });
}
