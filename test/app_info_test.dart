import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:totum_flutter/app_info.dart';
import 'package:totum_flutter/l10n/generated/app_localizations.dart';

void main() {
  setUpAll(initializeDateFormatting);

  test('la versione mostrata nelle impostazioni è quella di pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsLinesSync();
    final line = pubspec.firstWhere((l) => l.startsWith('version:'));
    final version = line.split(':')[1].trim();
    expect(appVersion, version);
  });

  test('una versione costruita mostra data, ora e commit', () {
    final built = DateTime(2026, 12, 27, 18, 5).millisecondsSinceEpoch ~/ 60000;
    expect(
      shownVersion('it', builtAt: built, commit: '8cebf2d'),
      '1.0.0 · 27 dic 2026 18:05 · 8cebf2d',
    );
    expect(shownVersion('it', builtAt: 0), appVersion);
  });

  test('la data si scrive in ogni lingua dell\'app', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final name = lookupAppLocalizations(locale).localeName;
      expect(
        shownVersion(name, builtAt: 29700000, commit: 'abc1234'),
        allOf(startsWith('1.0.0 · '), endsWith(' · abc1234')),
        reason: name,
      );
    }
  });
}
