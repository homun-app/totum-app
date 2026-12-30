// «Più tardi»: quando ricordarlo, e fin quando un lavoro resta da parte.

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:totum_flutter/logic/later.dart';

import '../support/language_harness.dart';

void main() {
  setUpAll(initializeDateFormatting);

  group('quando ricordarlo', () {
    List<(ReminderChoice, DateTime)> at(int hour, [int minute = 0]) =>
        reminderChoices(DateTime(2026, 12, 24, hour, minute));

    test('di giorno: 15 minuti, un\'ora, stasera alle 20, domani alle 9', () {
      expect(at(10), <(ReminderChoice, DateTime)>[
        (ReminderChoice.quarter, DateTime(2026, 12, 24, 10, 15)),
        (ReminderChoice.hour, DateTime(2026, 12, 24, 11)),
        (ReminderChoice.tonight, DateTime(2026, 12, 24, 20)),
        (ReminderChoice.tomorrow, DateTime(2026, 12, 25, 9)),
      ]);
    });

    test('di sera «stasera» diventa «tra 3 ore»', () {
      expect(at(18, 59)[2].$1, ReminderChoice.tonight);
      expect(at(19)[2], (
        ReminderChoice.threeHours,
        DateTime(2026, 12, 24, 22),
      ));
    });

    test('di notte la mattina è quella che viene, non quella dopo', () {
      expect(at(1)[3], (ReminderChoice.morning, DateTime(2026, 12, 24, 9)));
      expect(at(5)[3], (ReminderChoice.tomorrow, DateTime(2026, 12, 25, 9)));
    });
  });

  test('l\'ora si dice com\'è uso nella lingua, e se è domani lo si dice', () {
    final now = DateTime(2026, 12, 24, 21).millisecondsSinceEpoch;
    final today = DateTime(2026, 12, 24, 23, 5).millisecondsSinceEpoch;
    final tomorrow = DateTime(2026, 12, 25, 9).millisecondsSinceEpoch;
    expect(reminderStatus(itL10n, today, nowMs: now), 'Promemoria alle 23:05');
    expect(
      reminderStatus(itL10n, tomorrow, nowMs: now),
      'Promemoria domani alle 09:00',
    );
    expect(reminderClock(enL10n, today), contains('11:05'));
  });

  group('resta da parte', () {
    const later = Later(setAtMs: 5, slot: 2000, ask: 'req.1', activeAtMs: 100);
    Later? after(Later was, String? ask, {bool texts = true, int? active}) =>
        stillLater(was, ask: ask, hasTexts: texts, activeAtMs: active);

    test('finché chiede la stessa cosa', () {
      expect(after(later, 'req.1', active: 900), later);
    });

    test('non se chiede altro, o non chiede più', () {
      expect(after(later, 'req.2'), isNull);
      expect(after(later, null), isNull);
      expect(after(later, null, texts: false), isNull);
    });

    test('se si sa che aspetta ma non ancora che cosa, si attende', () {
      expect(after(later, 'state.7'), later);
    });

    test('una domanda si aspetta finché non arrivano i testi', () {
      final question = later.about('question.1');
      expect(after(question, null, texts: false), question);
      expect(after(question, null), isNull);
    });

    test('dopo un riavvio dell\'app vale se l\'agente non si è mosso', () {
      final loaded = later.about(null);
      expect(after(loaded, 'question.4', active: 100)?.ask, 'question.4');
      expect(after(loaded, 'question.4', active: 101), isNull);
    });

    test('dopo un riavvio lo stato arriva prima della domanda', () {
      final state = after(later.about(null), 'state.1')!;
      expect(after(state, 'question.1', active: 100)?.ask, 'question.1');
      expect(after(state, 'question.1', active: 101), isNull);
    });

    test('dopo un riavvio, se intanto lavorava ciò che chiede è nuovo', () {
      final idle = after(later.about(null), null, texts: false)!;
      expect(after(idle, 'req.9', texts: false), isNull);
    });
  });
}
