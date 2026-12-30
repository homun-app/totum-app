import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/pairing/controller_name.dart';
import 'package:totum_flutter/state/privacy_page.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  tearDown(() => messenger.setMockMethodCallHandler(deviceNameChannel, null));

  test('la pagina si apre con https, all\'indirizzo che si legge', () async {
    final calls = <MethodCall>[];
    messenger.setMockMethodCallHandler(deviceNameChannel, (call) async {
      calls.add(call);
      return true;
    });
    await openPrivacyPage();
    expect(calls.single.method, 'openPage');
    expect(calls.single.arguments, 'https://homun.app/totum/privacy/');
  });

  test('senza un browser non succede niente', () async {
    await openPrivacyPage();
    messenger.setMockMethodCallHandler(
      deviceNameChannel,
      (_) async => throw PlatformException(code: 'no'),
    );
    await openPrivacyPage();
  });
}
