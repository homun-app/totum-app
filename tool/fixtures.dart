import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';

/// Sincronizza le fixture vendute in `test/fixtures` dal repository pubblico
/// del daemon e registra commit e impronte in `test/fixtures/source.json`.
///
/// Uso:
///   `dart run tool/fixtures.dart sync <checkout-daemon> [percorso ...]`
///
/// Senza percorsi aggiorna i file già presenti; con percorsi aggiunge o
/// aggiorna quelli indicati. I byte provengono da `git show` sul commit
/// registrato, quindi la provenienza descrive esattamente il contenuto copiato.
Future<void> main(List<String> args) async {
  if (args.length < 2 || args.first != 'sync') {
    stderr.writeln(
      'uso: dart run tool/fixtures.dart sync <checkout-daemon> [percorso ...]',
    );
    exit(64);
  }

  final checkout = args[1];
  final requested = args.skip(2).toList(growable: false);

  final commit = _git(checkout, ['rev-parse', 'HEAD']).trim();
  if (!RegExp(r'^[0-9a-f]{40}$').hasMatch(commit)) {
    stderr.writeln('commit non valido dal checkout $checkout: $commit');
    exit(65);
  }

  final paths = requested.isNotEmpty ? requested : _vendoredFixtures();
  if (paths.isEmpty) {
    stderr.writeln('nessuna fixture da sincronizzare');
    exit(65);
  }

  paths.sort();
  final hashes = <String, String>{};
  for (final relative in paths) {
    final source = '$_fixtureRoot/$relative';
    final bytes = _gitBytes(checkout, ['show', '$commit:$source']);
    final target = File('$_vendoredRoot/$relative');
    target.parent.createSync(recursive: true);
    target.writeAsBytesSync(bytes);
    hashes[relative] = sha256.convert(bytes).toString();
  }

  final manifest = <String, Object>{
    'repository': 'https://github.com/homun-app/totum-daemon',
    'commit': commit,
    'root': _fixtureRoot,
    'files': hashes,
  };
  File(_manifestPath).writeAsStringSync(
    '${const JsonEncoder.withIndent('  ').convert(manifest)}\n',
  );
  stdout.writeln('sincronizzate ${hashes.length} fixture dal commit $commit');
}

const _vendoredRoot = 'test/fixtures';
const _manifestPath = 'test/fixtures/source.json';
const _fixtureRoot = 'crates/totum-contract/tests/fixtures';

List<String> _vendoredFixtures() {
  final root = Directory(_vendoredRoot);
  if (!root.existsSync()) {
    return const [];
  }
  return root
      .listSync(recursive: true)
      .whereType<File>()
      .map((file) => file.path.split(Platform.pathSeparator).join('/'))
      .where((path) => path.endsWith('.json'))
      .map((path) => path.substring('$_vendoredRoot/'.length))
      // Il manifest sta nella stessa radice delle fixture ma non è una fixture.
      .where((path) => path != 'source.json')
      .toList()
    ..sort();
}

String _git(String checkout, List<String> arguments) {
  final result = Process.runSync('git', ['-C', checkout, ...arguments]);
  if (result.exitCode != 0) {
    stderr.writeln('git ${arguments.join(' ')} fallito: ${result.stderr}');
    exit(66);
  }
  return result.stdout as String;
}

List<int> _gitBytes(String checkout, List<String> arguments) {
  final result = Process.runSync(
    'git',
    ['-C', checkout, ...arguments],
    stdoutEncoding: null,
  );
  if (result.exitCode != 0) {
    stderr.writeln('git ${arguments.join(' ')} fallito: ${result.stderr}');
    exit(66);
  }
  return result.stdout as List<int>;
}
