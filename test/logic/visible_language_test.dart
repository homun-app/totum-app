import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Le parole del protocollo e dell'implementazione che non devono più
/// comparire nell'interfaccia visibile.
///
/// La prova legge il sorgente di viste e widget, toglie i commenti e guarda
/// solo le stringhe letterali: è una rete di sicurezza per la tornata UX-1,
/// non una prova dell'interfaccia.
final Map<String, RegExp> _forbidden = <String, RegExp>{
  'modalità e motivo del contratto fra parentesi':
      RegExp(r'\((managed|observed|prepared|ended|completed|cancelled|failed|policy|reported|absent)\)'),
  'revisione del contratto': RegExp(r'\brev \d'),
  'impronta dell\'azione in chiaro': RegExp(r'\bdigest\b', caseSensitive: false),
  'sigle delle decisioni di progetto': RegExp(r'\bD1[1-3]\b'),
  'stato non verificabile del contratto': RegExp(r'\(\s*M1\s*\)|\bM1\b'),
  'stato sul filo': RegExp(r'\bwire\b', caseSensitive: false),
  'riferimento opaco': RegExp(r'opach[ei]', caseSensitive: false),
  'nomi dei messaggi': RegExp(
    r'commandSubmit|outcomeUnknown|alreadyResolved|staleRevision|'
    r'digestMismatch|confirmationRequired|permissionDenied|'
    r'requestExpired|unsupportedCapability|targetUnavailable|'
    r'invalidPayload|rateLimited|adapterFailure|protocolIncompatible|'
    r'streamDelivery|listProjects|startSession\b',
  ),
  'stati del ciclo di vita dell\'implementazione': RegExp(
    r'Stream attivo|snapshot|risincronizz|grant|capability `|hub:',
    caseSensitive: false,
  ),
  'modalità forzata fuori dagli strumenti di sviluppo': RegExp(
    r'Flip · (Cover|Flex)',
  ),
};

final RegExp _lineComment = RegExp(r'//[^\n]*');
final RegExp _directive = RegExp(r'^(import|export|part) [^\n]*', multiLine: true);
final RegExp _stringLiteral = RegExp(r"'(?:\\.|[^'\\])*'");

List<File> _uiSources() {
  final files = <File>[];
  for (final dir in <String>['lib/views', 'lib/widgets']) {
    files.addAll(
      Directory(dir).listSync(recursive: true).whereType<File>().where(
            (file) => file.path.endsWith('.dart'),
          ),
    );
  }
  return files..sort((a, b) => a.path.compareTo(b.path));
}

void main() {
  test('viste e widget non mostrano il gergo del protocollo', () {
    final sources = _uiSources();
    expect(sources, isNotEmpty);
    final offenders = <String>[];
    for (final file in sources) {
      // I tool di sviluppo possono nominare le modalità forzate.
      if (file.path.endsWith('settings_page.dart')) continue;
      final text = file
          .readAsStringSync()
          .replaceAll(_lineComment, '')
          .replaceAll(_directive, '');
      for (final match in _stringLiteral.allMatches(text)) {
        final literal = match.group(0)!;
        for (final entry in _forbidden.entries) {
          if (entry.value.hasMatch(literal)) {
            offenders.add('${file.path}: ${entry.key} in $literal');
          }
        }
      }
    }
    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });

  test('gli strumenti di sviluppo stanno dietro il provider di debug', () {
    final settings = File('lib/widgets/settings_page.dart').readAsStringSync();
    // Le modalità forzate esistono solo dopo il ramo `dev`, in fondo al
    // foglio, e mai prima.
    final devBranch = settings.indexOf('if (dev) ...[');
    expect(devBranch, greaterThan(0));
    expect(settings.indexOf("'Flip · Cover'"), greaterThan(devBranch));
    expect(settings.indexOf("'Flip · Flex'"), greaterThan(devBranch));
    expect(settings.indexOf('l10n.devSimulateRequest'), greaterThan(devBranch));
  });

  test('il vecchio testo falso su pairing e canale cifrato non c\'è più', () {
    final sources = _uiSources().map((f) => f.readAsStringSync()).join('\n');
    expect(sources, isNot(contains('non esistono ancora')));
  });
}
