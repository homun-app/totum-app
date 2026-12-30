// Le lingue fuori da Flutter: ciò che il telefono legge dal bundle, senza
// che l'interfaccia c'entri. Su iOS le domande dei permessi vengono da
// `InfoPlist.strings`, su Android le impostazioni del telefono elencano le
// lingue dell'app da `locales_config.xml`. Devono dire le stesse parole
// dell'interfaccia: qui i file si confrontano con ciò che gen-l10n ha davvero
// generato, lingua per lingua, e con l'elenco delle nove.

import 'dart:io';
import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/l10n/l10n.dart';

import '../../tool/l10n_platform.dart' show permissionKeys;
import '../support/language_harness.dart';

String _read(String path) => File(path).readAsStringSync();

/// Il tag di ogni lingua dell'app: è il nome delle cartelle `.lproj` su iOS e
/// il valore di `locales_config.xml` su Android.
final List<String> _tags = <String>[
  for (final language in AppLanguage.values)
    if (language != AppLanguage.system) language.locale!.toLanguageTag(),
];

final RegExp _comment = RegExp(r'/\*.*?\*/', dotAll: true);

/// Una riga di un `.strings`: `"chiave" = "valore";`.
final RegExp _stringLine = RegExp(r'^"(\w+)" = "((?:[^"\\]|\\.)*)";$');

/// Il testo come lo legge il parser dei `.strings`.
String _unquote(String quoted) {
  final out = StringBuffer();
  for (var i = 0; i < quoted.length; i++) {
    final char = quoted[i];
    if (char != r'\') {
      out.write(char);
      continue;
    }
    final next = quoted[++i];
    out.write(switch (next) {
      'n' => '\n',
      '"' || r'\' => next,
      _ => throw FormatException('sequenza sconosciuta: \\$next'),
    });
  }
  return out.toString();
}

Map<String, String> _parseStrings(String source) {
  final values = <String, String>{};
  for (final line in source.replaceAll(_comment, '').split('\n')) {
    if (line.trim().isEmpty) continue;
    final match = _stringLine.firstMatch(line);
    expect(match, isNotNull, reason: 'riga non riconosciuta: $line');
    values[match!.group(1)!] = _unquote(match.group(2)!);
  }
  return values;
}

/// Il testo di un `<string>` del plist, senza le entità.
String _xml(String text) => text
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>')
    .replaceAll('&quot;', '"')
    .replaceAll('&apos;', "'")
    .replaceAll('&amp;', '&');

/// Ogni `<key>…</key>` seguito da `<string>…</string>`.
Map<String, String> _plistStrings(String plist) {
  final values = <String, String>{};
  for (final match in RegExp(
    r'<key>([\w.-]+)</key>\s*<string>([^<]*)</string>',
  ).allMatches(plist)) {
    values[match.group(1)!] = _xml(match.group(2)!);
  }
  return values;
}

void main() {
  group('iOS: le domande dei permessi', () {
    test('una cartella per ognuna delle nove, e nessun’altra', () {
      final folders = Directory('ios/Runner')
          .listSync()
          .whereType<Directory>()
          .map((directory) => directory.uri.pathSegments.where((s) => s.isNotEmpty).last)
          .where((name) => name.endsWith('.lproj'))
          .toSet();
      expect(
        folders,
        <String>{'Base.lproj', for (final tag in _tags) '$tag.lproj'},
      );
    });

    for (final language in AppLanguage.values.where(
      (language) => language != AppLanguage.system,
    )) {
      final tag = language.locale!.toLanguageTag();
      test('$tag.lproj dice le parole generate da gen-l10n', () {
        final source = _read('ios/Runner/$tag.lproj/InfoPlist.strings');
        final values = _parseStrings(source);
        // Le cinque domande, e nient'altro.
        expect(values.keys.toSet(), permissionKeys.keys.toSet());
        final words = lookupAppLocalizations(language.locale!);
        for (final permission in permissionKeys.entries) {
          expect(
            values[permission.key],
            _stringOf(words, permission.value),
            reason: '$tag: ${permission.key}',
          );
        }
      });
    }

    test('Info.plist: la lingua di sviluppo è l’inglese, e le sue domande pure', () {
      final plist = _read('ios/Runner/Info.plist');
      final values = _plistStrings(plist);
      expect(values['CFBundleDevelopmentRegion'], 'en');
      // Un telefono che non parla nessuna delle nove legge queste.
      final words = lookupAppLocalizations(const Locale('en'));
      for (final permission in permissionKeys.entries) {
        expect(values[permission.key], _stringOf(words, permission.value));
      }
    });

    test('Info.plist dichiara le nove lingue, nell’ordine dell’app', () {
      final plist = _read('ios/Runner/Info.plist');
      final match = RegExp(
        r'<key>CFBundleLocalizations</key>\s*<array>(.*?)</array>',
        dotAll: true,
      ).firstMatch(plist);
      expect(match, isNotNull);
      final declared = RegExp(r'<string>([^<]*)</string>')
          .allMatches(match!.group(1)!)
          .map((m) => m.group(1))
          .toList();
      expect(declared, _tags);
    });
  });

  group('iOS: il progetto Xcode', () {
    final project = _read('ios/Runner.xcodeproj/project.pbxproj');

    test('conosce le nove regioni', () {
      final regions = RegExp(r'knownRegions = \((.*?)\);', dotAll: true)
          .firstMatch(project)!
          .group(1)!
          .split(',')
          .map((region) => region.trim().replaceAll('"', ''))
          .where((region) => region.isNotEmpty)
          .toSet();
      expect(regions, containsAll(_tags));
    });

    test('InfoPlist.strings è un gruppo con le nove varianti, nelle risorse', () {
      // Le referenze: una per lingua, con il percorso giusto.
      final references = <String, String>{};
      for (final match in RegExp(
        r'(\w{24}) /\* [^*]+ \*/ = \{isa = PBXFileReference; lastKnownFileType = text\.plist\.strings; name = [^;]+; path = "?([\w-]+)\.lproj/InfoPlist\.strings"?;',
      ).allMatches(project)) {
        references[match.group(2)!] = match.group(1)!;
      }
      expect(references.keys.toSet(), _tags.toSet());

      // Il gruppo variante le elenca tutte.
      final group = RegExp(
        r'(\w{24}) /\* InfoPlist\.strings \*/ = \{\s*isa = PBXVariantGroup;\s*children = \((.*?)\);',
        dotAll: true,
      ).firstMatch(project);
      expect(group, isNotNull);
      final children = RegExp(r'(\w{24}) /\*')
          .allMatches(group!.group(2)!)
          .map((m) => m.group(1))
          .toSet();
      expect(children, references.values.toSet());

      // Il gruppo è fra le risorse del target Runner.
      final buildFile = RegExp(
        r'(\w{24}) /\* InfoPlist\.strings in Resources \*/ = \{isa = PBXBuildFile; fileRef = (\w{24}) /\* InfoPlist\.strings \*/; \};',
      ).firstMatch(project);
      expect(buildFile, isNotNull);
      expect(buildFile!.group(2), group.group(1));
      final phase = RegExp(
        r'\w{24} /\* Resources \*/ = \{\s*isa = PBXResourcesBuildPhase;.*?files = \((.*?)\);',
        dotAll: true,
      ).allMatches(project).where((m) => m.group(1)!.contains('InfoPlist.strings in Resources'));
      expect(phase, hasLength(1));
      expect(phase.single.group(1), contains('${buildFile.group(1)} /*'));
      // È la fase del target Runner, non quella dei test.
      expect(phase.single.group(1), contains('Assets.xcassets in Resources'));
    });
  });

  group('Android', () {
    test('locales_config.xml elenca le nove lingue, nell’ordine dell’app', () {
      final locales = RegExp(r'<locale android:name="([^"]+)"/>')
          .allMatches(_read('android/app/src/main/res/xml/locales_config.xml'))
          .map((m) => m.group(1))
          .toList();
      expect(locales, _tags);
    });

    test('il manifest dichiara l’elenco e il nome dell’app', () {
      final manifest = _read('android/app/src/main/AndroidManifest.xml');
      final application = manifest.substring(
        manifest.indexOf('<application'),
        manifest.indexOf('>', manifest.indexOf('<application')),
      );
      expect(
        application,
        contains('android:localeConfig="@xml/locales_config"'),
      );
      expect(application, contains('android:label="@string/app_name"'));
    });

    test('il nome sotto l’icona è «Totum», com’è in ogni lingua dell’app', () {
      final name = RegExp(r'<string name="app_name">([^<]*)</string>')
          .firstMatch(_read('android/app/src/main/res/values/strings.xml'))!
          .group(1);
      expect(name, itL10n.appName);
      for (final language in AppLanguage.values.where(
        (language) => language != AppLanguage.system,
      )) {
        expect(
          lookupAppLocalizations(language.locale!).appName,
          name,
          reason: language.name,
        );
      }
      // E su iOS sotto l'icona c'è lo stesso.
      expect(
        _plistStrings(_read('ios/Runner/Info.plist'))['CFBundleDisplayName'],
        name,
      );
    });
  });
}

/// La parola [key] di [words], letta per nome.
String _stringOf(AppLocalizations words, String key) =>
    switch (key) {
      'permissionCamera' => words.permissionCamera,
      'permissionFaceId' => words.permissionFaceId,
      'permissionLocalNetwork' => words.permissionLocalNetwork,
      'permissionMicrophone' => words.permissionMicrophone,
      'permissionSpeechRecognition' => words.permissionSpeechRecognition,
      _ => throw StateError('parola sconosciuta: $key'),
    };
