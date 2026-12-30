// Il nome con cui il telefono si presenta all'hub al pairing: il canale nativo
// che lo legge, la ripulizia che lo porta dentro il contratto e la riserva
// «Telefono Totum».

import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/identity/validation.dart';
import 'package:totum_flutter/pairing/controller_name.dart';

String _read(String path) => File(path).readAsStringSync();

final class _Source implements DeviceNameSource {
  _Source(this.name);

  String? name;
  int calls = 0;

  @override
  Future<String?> deviceName() async {
    calls += 1;
    return name;
  }
}

final class _Silent implements DeviceNameSource {
  @override
  Future<String?> deviceName() async => throw StateError('il telefono non risponde');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('il nome annunciato', () {
    test('quello del telefono resta com\'è', () {
      expect(controllerDisplayName('Galaxy Z Flip6'), 'Galaxy Z Flip6');
      expect(controllerDisplayName('iPhone di Fabio'), 'iPhone di Fabio');
      expect(controllerDisplayName('  Pixel 8 Pro  '), 'Pixel 8 Pro');
    });

    test('senza un nome utilizzabile vale «Telefono Totum»', () {
      expect(controllerDisplayName(null), 'Telefono Totum');
      expect(controllerDisplayName(''), 'Telefono Totum');
      expect(controllerDisplayName('   \t\n '), 'Telefono Totum');
      expect(fallbackControllerName, 'Telefono Totum');
    });

    test('a capo, tabulazioni e controlli diventano uno spazio solo', () {
      expect(
        controllerDisplayName('Galaxy\tZ\n\u0001Flip6\u007f'),
        'Galaxy Z Flip6',
      );
    });

    test('ciò che non è testo sparisce: spazi invisibili e override bidirezionali',
        () {
      // U+200B (spazio di larghezza zero), U+FEFF (BOM) e U+202E (override da
      // destra a sinistra): in un nome mostrato su un altro schermo sono un
      // modo di ingannare chi legge.
      expect(
        controllerDisplayName('Ga\u200Blaxy\uFEFF Z Flip6\u202E'),
        'Galaxy Z Flip6',
      );
    });

    test('oltre 64 caratteri si taglia sul confine di un carattere', () {
      final long = 'a' * 63 + 'b' + 'cdef';
      expect(controllerDisplayName(long), 'a' * 63 + 'b');
      // Un\'emoji è due unità UTF-16 e un carattere solo: non si spezza.
      final emoji = '📱' * 70;
      final cut = controllerDisplayName(emoji);
      expect(cut.runes.length, maxDisplayNameChars);
      expect(cut, '📱' * maxDisplayNameChars);
      // Il taglio non lascia uno spazio in fondo.
      final padded = '${'x' * 63} y z';
      expect(controllerDisplayName(padded), 'x' * 63);
    });

    test('il risultato soddisfa sempre la regola del contratto', () {
      for (final raw in <String?>[
        null,
        '',
        ' \u0000\u001f ',
        'Galaxy\tZ\u000bFlip6\u0007',
        '📱' * 100,
        'a' * 200,
        'Nome\u202dcon\u2066override',
        'UNO\u0085DUE',
      ]) {
        final name = controllerDisplayName(raw);
        expect(isValidDisplayName(name), isTrue, reason: '$raw → $name');
        expect(name.runes.length, lessThanOrEqualTo(maxDisplayNameChars));
        expect(name, isNotEmpty);
      }
    });
  });

  group('il nome del telefono', () {
    test('il canale nativo si chiama uguale su iOS e Android, col metodo deviceName',
        () {
      expect(deviceNameChannel.name, 'app.totum.totum_flutter/device');
      final ios = _read('ios/Runner/AppDelegate.swift');
      final android = _read(
        'android/app/src/main/kotlin/app/totum/totum_flutter/MainActivity.kt',
      );
      for (final native in <String>[ios, android]) {
        expect(native, contains('"${deviceNameChannel.name}"'));
        expect(native, contains('"deviceName"'));
      }
      // iOS chiede il nome a UIDevice; Android legge quello delle impostazioni
      // e ricade su marchio e modello.
      expect(ios, contains('UIDevice.current.name'));
      expect(android, contains('Settings.Global.DEVICE_NAME'));
      expect(android, contains('Build.MANUFACTURER'));
      expect(android, contains('Build.MODEL'));
    });

    test('nessuna dipendenza nuova e nessun permesso nuovo', () {
      final pubspec = _read('pubspec.yaml');
      for (final forbidden in const <String>[
        'device_info_plus:',
        'android_id:',
        'package_info_plus:',
      ]) {
        expect(pubspec, isNot(contains(forbidden)), reason: forbidden);
      }
      // Il nome del dispositivo non è un dato protetto: il manifest non lo
      // chiede.
      expect(
        _read('android/app/src/main/AndroidManifest.xml'),
        isNot(contains('DEVICE_NAME')),
      );
    });

    test('il canale nativo restituisce il nome, oppure null se è vuoto', () async {
      const source = MethodChannelDeviceName();
      var answer = 'Galaxy Z Flip6';
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(deviceNameChannel, (call) async {
        return call.method == 'deviceName' ? answer : null;
      });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(deviceNameChannel, null),
      );
      expect(await source.deviceName(), 'Galaxy Z Flip6');
      answer = '';
      expect(await source.deviceName(), isNull);
      // Un telefono senza nome risponde null, non una stringa vuota.
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(deviceNameChannel, (_) async => null);
      expect(await source.deviceName(), isNull);
    });

    test('senza il canale nativo il telefono non risponde: non si sa', () async {
      // In prova (e su un telefono senza l\'implementazione) il canale manca.
      final container = ProviderContainer();
      addTearDown(container.dispose);
      expect(await container.read(deviceNameProvider.future), isNull);
    });

    test('il provider ripulisce il nome, e vale null se il telefono tace', () async {
      final source = _Source('Galaxy\tZ\nFlip6');
      final container = ProviderContainer(
        overrides: [deviceNameSourceProvider.overrideWithValue(source)],
      );
      addTearDown(container.dispose);
      expect(await container.read(deviceNameProvider.future), 'Galaxy Z Flip6');
      expect(source.calls, 1);

      final silent = ProviderContainer(
        overrides: [deviceNameSourceProvider.overrideWithValue(_Silent())],
      );
      addTearDown(silent.dispose);
      expect(await silent.read(deviceNameProvider.future), isNull);

      final empty = ProviderContainer(
        overrides: [deviceNameSourceProvider.overrideWithValue(_Source(null))],
      );
      addTearDown(empty.dispose);
      expect(await empty.read(deviceNameProvider.future), isNull);
    });
  });
}
