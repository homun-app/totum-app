// I codici del pairing hanno gli stessi gruppi sul telefono e sul computer:
// il codice breve in due gruppi da tre, quello di verifica in due gruppi da
// quattro. E il campo del codice breve raggruppa mentre si digita.

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:totum_flutter/pairing/code_format.dart';

const ShortCodeInputFormatter _formatter = ShortCodeInputFormatter();

/// Il valore di un campo: testo e cursore (alla fine, se non detto).
TextEditingValue _value(String text, [int? caret]) => TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: caret ?? text.length),
    );

/// Un campo con una selezione.
TextEditingValue _selected(String text, int start, int end) => TextEditingValue(
      text: text,
      selection: TextSelection(baseOffset: start, extentOffset: end),
    );

/// Ciò che il telefono invia al campo quando la persona scrive [typed] con il
/// cursore dov'era in [old].
TextEditingValue _typed(TextEditingValue old, String typed) {
  final start = old.selection.baseOffset;
  final end = old.selection.extentOffset;
  return _value(
    '${old.text.substring(0, start)}$typed${old.text.substring(end)}',
    start + typed.length,
  );
}

/// Ciò che il telefono invia al campo quando la persona preme cancella.
TextEditingValue _backspaced(TextEditingValue old) {
  final offset = old.selection.baseOffset;
  return _value(old.text.substring(0, offset - 1) + old.text.substring(offset), offset - 1);
}

/// Ciò che il telefono invia al campo quando si cancella in avanti.
TextEditingValue _forwardDeleted(TextEditingValue old) {
  final offset = old.selection.baseOffset;
  return _value(
    old.text.substring(0, offset) + old.text.substring(offset + 1),
    offset,
  );
}

/// Una modifica già fatta (l'incolla, la selezione sostituita): il testo nuovo
/// e il cursore.
TextEditingValue _edited(String text, int caret) => _value(text, caret);

void main() {
  group('i codici del pairing hanno gli stessi gruppi sul telefono e sul computer',
      () {
    test('il codice breve, sei cifre, in due gruppi da tre', () {
      expect(formatShortCode('123456'), '123 456');
      expect(formatShortCode('000000'), '000 000');
    });

    test('il codice di verifica, otto cifre, in due gruppi da quattro', () {
      expect(formatVerificationCode('97957142'), '9795 7142');
      expect(formatVerificationCode('12345678'), '1234 5678');
    });

    test('un codice che non ha le cifre attese non si formatta', () {
      for (final wrong in <String>['12345', '1234567', '123 456', '12345a', '']) {
        expect(() => formatShortCode(wrong), throwsArgumentError, reason: wrong);
      }
      for (final wrong in <String>[
        '9795714',
        '979571421',
        '9795 7142',
        '9795714a',
        '',
      ]) {
        expect(() => formatVerificationCode(wrong), throwsArgumentError,
            reason: wrong);
      }
    });

    test('un codice digitato o incollato vale con o senza spazi', () {
      expect(shortCodeValue('123456'), '123456');
      expect(shortCodeValue('123 456'), '123456');
      expect(shortCodeValue(' 123 456\n'), '123456');
      expect(shortCodeValue('12 34 56'), '123456');
      expect(shortCodeValue('123\u00a0456'), '123456', reason: 'spazio fisso');
      expect(shortCodeValue('123-456'), '123456');
    });

    test('un codice con altro dentro, o troppo corto, non si corregge', () {
      expect(shortCodeValue('123 45'), isNull);
      expect(shortCodeValue('123 4567'), isNull);
      expect(shortCodeValue('12a3456'), isNull);
      expect(shortCodeValue('123456abc'), isNull);
      expect(shortCodeValue('１２３４５６'), isNull, reason: 'cifre a tutta larghezza');
      expect(shortCodeValue(''), isNull);
    });

    test('le costanti della cerimonia sono quelle dei due codici', () {
      // Se il contratto cambiasse la lunghezza di un codice, i gruppi
      // andrebbero riveduti assieme all'app desktop.
      expect(formatShortCode('123456').replaceAll(' ', '').length, 6);
      expect(formatVerificationCode('97957142').replaceAll(' ', '').length, 8);
    });
  });

  group('il campo del codice breve', () {
    test('lo spazio entra da solo dopo la terza cifra, mentre si scrive', () {
      final typed = <String>[];
      var value = const TextEditingValue(text: '', selection: TextSelection.collapsed(offset: 0));
      for (final digit in '123456'.split('')) {
        value = _formatter.formatEditUpdate(value, _typed(value, digit));
        typed.add(value.text);
      }
      expect(typed, <String>['1', '12', '123', '123 4', '123 45', '123 456']);
      // Il cursore sta in fondo, dopo l'ultima cifra.
      expect(value.selection.baseOffset, 7);
      expect(value.composing, TextRange.empty);
    });

    test('oltre la sesta cifra non si scrive', () {
      final full = _value('123 456');
      final next = _formatter.formatEditUpdate(full, _typed(full, '7'));
      expect(next.text, '123 456');
      expect(next.selection.baseOffset, 7);
    });

    test('un incolla va bene con o senza spazi, e con altro attorno', () {
      const empty = TextEditingValue(text: '', selection: TextSelection.collapsed(offset: 0));
      for (final pasted in <String>['123456', '123 456', ' 123 456\n', '12 34 56']) {
        final value = _formatter.formatEditUpdate(empty, _edited(pasted, pasted.length));
        expect(value.text, '123 456', reason: pasted);
        expect(value.selection.baseOffset, 7, reason: pasted);
      }
      // Più cifre del dovuto: le prime sei.
      final long = _formatter.formatEditUpdate(empty, _edited('1234567', 7));
      expect(long.text, '123 456');
      expect(long.selection.baseOffset, 7);
    });

    test('un incolla al posto di tutto sostituisce il codice', () {
      final value = _formatter.formatEditUpdate(
        _selected('123 456', 0, 7),
        _edited('987654', 6),
      );
      expect(value.text, '987 654');
      expect(value.selection.baseOffset, 7);
    });

    test('cancellare lo spazio cancella la cifra che gli sta accanto', () {
      // Il cursore dopo lo spazio, si preme cancella: lo spazio non si
      // cancella da solo, va via anche il «3» che gli sta prima.
      final afterSpace = _formatter.formatEditUpdate(
        _value('123 456', 4),
        _backspaced(_value('123 456', 4)),
      );
      expect(afterSpace.text, '124 56');
      expect(afterSpace.selection.baseOffset, 2);

      // Davanti allo spazio, con il tasto che cancella in avanti: va via il
      // «4» e il cursore resta dov'era.
      final aheadOfSpace = _formatter.formatEditUpdate(
        _value('123 456', 3),
        _forwardDeleted(_value('123 456', 3)),
      );
      expect(aheadOfSpace.text, '123 56');
      expect(aheadOfSpace.selection.baseOffset, 3);
    });

    test('cancellare una cifra nel mezzo tiene il cursore al suo posto', () {
      final value = _formatter.formatEditUpdate(
        _value('123 456', 5),
        _backspaced(_value('123 456', 5)),
      );
      expect(value.text, '123 56');
      expect(value.selection.baseOffset, 3);
    });

    test('scrivere nel mezzo raggruppa e tiene il cursore dopo la cifra nuova',
        () {
      final value = _formatter.formatEditUpdate(
        _value('123 456', 2),
        _typed(_value('123 456', 2), '9'),
      );
      expect(value.text, '129 345');
      expect(value.selection.baseOffset, 3);
    });

    test('senza un cursore si scrive in fondo', () {
      const bare = TextEditingValue(text: '123');
      final value = _formatter.formatEditUpdate(bare, _edited('1234', 4));
      expect(value.text, '123 4');
      expect(value.selection.baseOffset, 5);
    });
  });
}
