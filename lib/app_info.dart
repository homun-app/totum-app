import 'package:intl/intl.dart';

/// Versione dell'app: la stessa di `pubspec.yaml`.
/// La prova `test/app_info_test.dart` fallisce se le due divergono.
const String appVersion = '1.0.0+1';

/// Quando è stata costruita, in minuti dal 1970, e da quale commit: li scrive
/// `tool/build_apk.sh`. I minuti sono anche il numero interno di Android, che
/// così cresce da solo e si installa sempre sopra a una versione di prima.
const int _builtAt = int.fromEnvironment('TOTUM_BUILT_AT');
const String _commit = String.fromEnvironment('TOTUM_COMMIT');

/// La versione da mostrare: con data, ora e commit, come nel nome del file.
String shownVersion(
  String locale, {
  int builtAt = _builtAt,
  String commit = _commit,
}) {
  if (builtAt == 0) return appVersion;
  final when = DateTime.fromMillisecondsSinceEpoch(builtAt * 60000);
  return <String>[
    appVersion.split('+').first,
    DateFormat.yMMMd(locale).add_Hm().format(when),
    if (commit.isNotEmpty) commit,
  ].join(' · ');
}
