// I plurali. Le lingue contano diversamente — l'inglese distingue uno e
// molti, il giapponese non distingue, il portoghese tratta lo zero a modo
// suo — e gen-l10n genera le regole ICU di ogni ARB. Qui ogni messaggio al
// plurale si prova in tutte le lingue con i numeri che fanno la differenza:
// uno, due, molti, zero, e i numeri che in alcune lingue si comportano come
// l'uno (ventuno in spagnolo, per esempio).

import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/l10n/l10n.dart';
import 'package:totum_flutter/logic/user_messages.dart';

import '../support/language_harness.dart';

/// Un messaggio al plurale, per nome e come si chiama.
typedef _Plural = String Function(AppLocalizations l10n, int count);

/// I messaggi che contano qualcosa, e se hanno una forma per l'uno.
final Map<String, (_Plural, bool)> _plurals = <String, (_Plural, bool)>{
  'showWorksCount': ((l10n, count) => l10n.showWorksCount(count), true),
  'worksCount': ((l10n, count) => l10n.worksCount(count), true),
  'filterHidesWaiting': (
    (l10n, count) => l10n.filterHidesWaiting(count),
    true,
  ),
  // In italiano «1 da te» e «5 da te» si dicono allo stesso modo: la forma
  // per l'uno c'è, ma non si vede.
  'needsYouCount': ((l10n, count) => l10n.needsYouCount(count), false),
  'semanticSettingsNeedsYou': (
    (l10n, count) => l10n.semanticSettingsNeedsYou(count),
    true,
  ),
  'timeMinutesAgo': ((l10n, count) => l10n.timeMinutesAgo(count), false),
  'timeHoursAgo': ((l10n, count) => l10n.timeHoursAgo(count), false),
  'timeDaysAgo': ((l10n, count) => l10n.timeDaysAgo(count), false),
  'notificationGroupedBody': (
    (l10n, count) => l10n.notificationGroupedBody(count),
    true,
  ),
  'messageStartLateAction': (
    (l10n, count) => l10n.messageStartLateAction(count),
    true,
  ),
};

/// Le lingue che hanno una parola per l'uno e un'altra per il resto.
const Set<AppLanguage> _hasOneForm = <AppLanguage>{
  AppLanguage.en,
  AppLanguage.it,
  AppLanguage.es,
  AppLanguage.fr,
  AppLanguage.de,
  AppLanguage.ptBr,
};

/// Le lingue che non flettono: cambia il numero, non la parola.
const Set<AppLanguage> _invariable = <AppLanguage>{
  AppLanguage.ja,
  AppLanguage.zhHans,
  AppLanguage.ko,
};

/// Il testo col numero al posto del numero, per confrontare la forma.
String _withoutNumber(String text, int count) =>
    text.replaceAll('$count', '#');

void main() {
  group('in ogni lingua', () {
    for (final language in AppLanguage.values.where(
      (language) => language != AppLanguage.system,
    )) {
      final words = lookupAppLocalizations(language.locale!);
      for (final entry in _plurals.entries) {
        test('${language.name}: ${entry.key} dice sempre il numero', () {
          for (final count in <int>[0, 1, 2, 3, 5, 11, 21, 22, 100, 101]) {
            final text = entry.value.$1(words, count);
            expect(text, isNotEmpty, reason: '$count');
            // Il numero si scrive con le cifre, e non resta nulla da
            // riempire: niente graffe.
            expect(text, contains('$count'), reason: '$count');
            expect(text, isNot(contains(RegExp(r'[{}]'))), reason: '$count');
          }
        });

        if (entry.value.$2) {
          test('${language.name}: ${entry.key} flette come la lingua', () {
            final one = entry.value.$1(words, 1);
            final two = entry.value.$1(words, 2);
            // Ogni lingua è o fra quelle che hanno una forma per l'uno o fra
            // quelle che non flettono: non ne esiste una terza specie.
            expect(
              _hasOneForm.contains(language) ^ _invariable.contains(language),
              isTrue,
            );
            if (_hasOneForm.contains(language)) {
              // Uno e due si dicono diversamente, a parte il numero.
              expect(
                _withoutNumber(one, 1),
                isNot(_withoutNumber(two, 2)),
                reason: '«$one» contro «$two»',
              );
            } else {
              expect(
                _withoutNumber(one, 1),
                _withoutNumber(two, 2),
                reason: '«$one» contro «$two»',
              );
            }
          });
        }
      }
    }
  });

  group('le parole, in italiano e nelle altre', () {
    test('italiano: uno al singolare, molti al plurale, come prima', () {
      expect(itL10n.showWorksCount(1), 'Mostra 1 lavoro');
      expect(itL10n.showWorksCount(2), 'Mostra 2 lavori');
      expect(itL10n.semanticSettingsNeedsYou(1), 'Impostazioni. 1 richiesta da te');
      expect(itL10n.semanticSettingsNeedsYou(3), 'Impostazioni. 3 richieste da te');
      expect(itL10n.notificationGroupedBody(1), '1 sessione aspetta te');
      expect(itL10n.notificationGroupedBody(2), '2 sessioni aspettano te');
      expect(
        itL10n.messageStartLateAction(1),
        startsWith("Nessun esito entro 1 secondo: l'avvio"),
      );
      expect(itL10n.messageStartLateAction(45), contains('45 secondi'));
      expect(itL10n.timeMinutesAgo(5), '5 min fa');
      expect(itL10n.timeHoursAgo(3), '3 h fa');
      expect(itL10n.timeDaysAgo(2), '2 g fa');
    });

    test('inglese', () {
      expect(enL10n.showWorksCount(1), 'Show 1 job');
      expect(enL10n.showWorksCount(12), 'Show 12 jobs');
      expect(enL10n.needsYouCount(1), '1 needs you');
      expect(enL10n.needsYouCount(2), '2 need you');
      expect(enL10n.notificationGroupedBody(1), '1 session is waiting for you');
      expect(
        enL10n.notificationGroupedBody(3),
        '3 sessions are waiting for you',
      );
      expect(enL10n.messageStartLateAction(1), startsWith('No outcome within 1 second:'));
    });

    test('tedesco', () {
      expect(deL10n.showWorksCount(1), '1 Auftrag anzeigen');
      expect(deL10n.showWorksCount(5), '5 Aufträge anzeigen');
      expect(deL10n.notificationGroupedBody(1), '1 Sitzung wartet auf dich');
      expect(
        deL10n.notificationGroupedBody(2),
        '2 Sitzungen warten auf dich',
      );
      expect(deL10n.timeMinutesAgo(7), 'vor 7 Min.');
    });

    test('portoghese del Brasile: lo zero è plurale, l’uno no', () {
      final words = lookupAppLocalizations(const Locale('pt', 'BR'));
      expect(words.showWorksCount(0), 'Mostrar 0 trabalhos');
      expect(words.showWorksCount(1), 'Mostrar 1 trabalho');
      expect(words.showWorksCount(2), 'Mostrar 2 trabalhos');
    });

    test('spagnolo: ventuno non è come uno', () {
      final words = lookupAppLocalizations(const Locale('es'));
      expect(words.notificationGroupedBody(1), '1 sesión te espera');
      expect(words.notificationGroupedBody(21), '21 sesiones te esperan');
      expect(words.showWorksCount(1), 'Mostrar 1 trabajo');
      expect(words.showWorksCount(2), 'Mostrar 2 trabajos');
      // Lo zero non è uno: un filtro vuoto dice zero.
      expect(words.showWorksCount(0), 'Mostrar 0 trabajos');
    });

    test('francese e portoghese: lo zero prende la forma dell’uno, e lo dice', () {
      // In queste due lingue la regola `one` comprende lo zero: la forma
      // per l'uno scrive il numero con il parametro, mai con la cifra.
      final french = lookupAppLocalizations(const Locale('fr'));
      expect(french.showWorksCount(0), 'Afficher 0 travail');
      expect(french.showWorksCount(1), 'Afficher 1 travail');
      expect(french.showWorksCount(2), 'Afficher 2 travaux');
      expect(french.messageStartLateAction(1), startsWith('Aucun résultat en 1 seconde'));
      final portuguese = lookupAppLocalizations(const Locale('pt', 'BR'));
      expect(portuguese.messageStartLateAction(1), startsWith('Nenhum resultado em 1 segundo'));
      expect(portuguese.messageStartLateAction(3), contains('3 segundos'));
    });

    test('giapponese, cinese e coreano: una forma sola, col numero', () {
      expect(jaL10n.showWorksCount(1), '1件の作業を表示');
      expect(jaL10n.showWorksCount(4), '4件の作業を表示');
      expect(jaL10n.notificationGroupedBody(2), '2件のセッションがあなたを待っています');
      expect(jaL10n.timeMinutesAgo(5), '5分前');
      final chinese = lookupAppLocalizations(
        const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
      );
      expect(chinese.showWorksCount(1), '显示 1 个任务');
      expect(chinese.showWorksCount(9), '显示 9 个任务');
      final korean = lookupAppLocalizations(const Locale('ko'));
      expect(korean.showWorksCount(1), '작업 1개 보기');
      expect(korean.timeDaysAgo(3), '3일 전');
    });
  });

  test('il tempo passato, in ogni lingua, dice l’unità giusta', () {
    final now = DateTime.utc(2026, 12, 20, 12).millisecondsSinceEpoch;
    const minute = 60 * 1000;
    const hour = 60 * minute;
    const day = 24 * hour;
    final cases = <AppLocalizations, List<String>>{
      itL10n: ['ora', '4 min fa', '3 h fa', '2 g fa'],
      enL10n: ['now', '4 min ago', '3 h ago', '2 d ago'],
      deL10n: ['gerade eben', 'vor 4 Min.', 'vor 3 Std.', 'vor 2 T.'],
      jaL10n: ['たった今', '4分前', '3時間前', '2日前'],
    };
    for (final entry in cases.entries) {
      final words = entry.key;
      expect(relativeTime(words, now, now - 10 * 1000), entry.value[0]);
      expect(relativeTime(words, now, now - 4 * minute), entry.value[1]);
      expect(relativeTime(words, now, now - 3 * hour), entry.value[2]);
      expect(relativeTime(words, now, now - 2 * day), entry.value[3]);
      // Oltre la settimana non si contano più i giorni.
      expect(
        relativeTime(words, now, now - 9 * day),
        words.timeOverAWeekAgo,
      );
      // Nel futuro vale come adesso.
      expect(relativeTime(words, now, now + hour), entry.value[0]);
    }
  });
}
