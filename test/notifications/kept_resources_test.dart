// Il compattatore di Android toglie dall'app compatta le risorse che nessun
// codice Java nomina, e i nomi scritti in Dart non li vede: senza l'icona le
// notifiche non arrivano, e nessuno lo dice.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('le risorse nominate dal codice Dart restano nell\'app compatta', () {
    final named = <String>{
      for (final file in Directory('lib').listSync(recursive: true))
        if (file is File && file.path.endsWith('.dart'))
          for (final match in RegExp('@(?:drawable|mipmap|raw)/[a-z0-9_]+')
              .allMatches(file.readAsStringSync()))
            match[0]!,
    };
    expect(named, contains('@drawable/ic_notification'));

    final keep = File('android/app/src/main/res/raw/keep.xml');
    expect(keep.existsSync(), isTrue, reason: 'manca ${keep.path}');
    final kept = RegExp('tools:keep="([^"]*)"')
        .firstMatch(keep.readAsStringSync())![1]!
        .split(',')
        .map((name) => name.trim())
        .toSet();
    expect(kept, containsAll(named));
  });
}
