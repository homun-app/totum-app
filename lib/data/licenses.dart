// Le licenze che Flutter non trova da solo: i permessi in più di Totum, i
// caratteri, le icone e le librerie scritte in Rust o proprie di un telefono.
// I pacchetti Dart e il testo di AGPL (`LICENSE`) li aggiunge Flutter.

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Dove sta il codice di quest'app.
const String sourceCode = 'github.com/homun-app/totum-app';

/// Il file e di chi è.
const Map<String, List<String>> licenseFiles = <String, List<String>>{
  'LICENSE-EXCEPTIONS.md': <String>['Totum'],
  'assets/licenses/geist-OFL.txt': <String>['Geist'],
  'assets/licenses/geistmono-OFL.txt': <String>['Geist Mono'],
  'assets/licenses/nunito-OFL.txt': <String>['Nunito'],
  'assets/licenses/lucide.txt': <String>['Lucide'],
  'assets/licenses/tunnel.txt': <String>['Rust libraries'],
  'assets/licenses/android.txt': <String>['Android libraries'],
  'assets/licenses/ios.txt': <String>['iOS libraries'],
};

/// Da chiamare una volta, all'avvio: i testi si leggono solo aprendo la pagina.
void registerLicenses() => LicenseRegistry.addLicense(() async* {
  for (final MapEntry(key: file, value: names) in licenseFiles.entries) {
    yield LicenseEntryWithLineBreaks(names, await rootBundle.loadString(file));
  }
});
