// I codici del pairing, come si mostrano e come si digitano: lo stesso codice
// ha gli stessi gruppi sul telefono e sul computer, così il confronto a colpo
// d'occhio è immediato (regola del 21 dicembre 2026, concordata col thread
// dell'app desktop). Fino a quel giorno il telefono mostrava il codice di
// verifica in tre gruppi e il computer in due.
//
// - Il codice breve, 6 cifre: due gruppi da tre, `123 456`. Lo mostra il
//   computer e lo digita il telefono, nel percorso manuale: il campo lo
//   raggruppa mentre si scrive e accetta un codice incollato con o senza
//   spazi.
// - Il codice di verifica, 8 cifre: due gruppi da quattro, `9795 7142`. Lo
//   mostrano entrambi, ed è quello che la persona confronta prima di
//   confermare.

import 'dart:math' as math;

import 'package:flutter/services.dart';

import 'spake2plus.dart' show shortCodeDigits, verificationCodeDigits;

final RegExp _notDigit = RegExp(r'[^0-9]');
final RegExp _onlyDigits = RegExp(r'^[0-9]+$');

/// Ciò che in un codice incollato o digitato separa i gruppi e non conta:
/// spazi di qualunque larghezza (anche quello che non va a capo) e il trattino.
final RegExp _separator = RegExp(r'[\s\-\u200b\u2060\ufeff]', unicode: true);

String _grouped(String digits, int group, String name) {
  if (!_onlyDigits.hasMatch(digits) || digits.length != 2 * group) {
    throw ArgumentError.value(digits, name, 'si aspettavano ${2 * group} cifre');
  }
  return '${digits.substring(0, group)} ${digits.substring(group)}';
}

/// Il codice breve (6 cifre) in due gruppi da tre: `123 456`.
String formatShortCode(String digits) => _grouped(digits, 3, 'digits');

/// Il codice di verifica (8 cifre) in due gruppi da quattro: `9795 7142`.
String formatVerificationCode(String code) =>
    _grouped(code, verificationCodeDigits ~/ 2, 'code');

/// Le cifre del codice breve così com'è stato digitato o incollato, con o
/// senza gli spazi (e con un trattino al loro posto), oppure `null` se ciò che
/// resta non sono sei cifre: un codice con altro dentro non si corregge, si
/// rifà.
String? shortCodeValue(String text) {
  final digits = text.replaceAll(_separator, '');
  return digits.length == shortCodeDigits && _onlyDigits.hasMatch(digits)
      ? digits
      : null;
}

/// Il codice breve mentre si scrive: le cifre ci sono tutte, lo spazio entra
/// da solo dopo la terza.
String _partialShortCode(String digits) => digits.length <= 3
    ? digits
    : '${digits.substring(0, 3)} ${digits.substring(3)}';

int _offsetOf(int digits) => digits <= 0 ? 0 : (digits <= 3 ? digits : digits + 1);

int _caret(TextEditingValue value) {
  final selection = value.selection;
  if (!selection.isValid) return value.text.length;
  return selection.baseOffset.clamp(0, value.text.length);
}

int _digitsBefore(String text, int offset) =>
    text.substring(0, offset.clamp(0, text.length))
        .replaceAll(_notDigit, '')
        .length;

/// Il campo del codice breve: due gruppi da tre mentre si digita, al più sei
/// cifre, e un incolla va bene con o senza spazi. Cancellare lo spazio
/// cancella la cifra che gli sta accanto, come in ogni campo che raggruppa;
/// il cursore resta dove la persona lo aveva messo, in cifre.
final class ShortCodeInputFormatter extends TextInputFormatter {
  const ShortCodeInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final oldText = oldValue.text;
    final newText = newValue.text;
    final oldOffset = _caret(oldValue);
    var digits = newText.replaceAll(_notDigit, '');
    var caret = _digitsBefore(newText, _caret(newValue));

    // È sparito solo lo spazio: le cifre sono le stesse.
    final oldDigits = oldText.replaceAll(_notDigit, '');
    if (digits == oldDigits && newText.length < oldText.length) {
      final before = _digitsBefore(oldText, oldOffset);
      final forwardDelete = _caret(newValue) >= oldOffset;
      final removed = forwardDelete ? before : before - 1;
      if (removed >= 0 && removed < digits.length) {
        digits = digits.substring(0, removed) + digits.substring(removed + 1);
        caret = removed;
      }
    }

    // Oltre la sesta cifra non si scrive.
    if (digits.length > shortCodeDigits) {
      digits = digits.substring(0, shortCodeDigits);
      caret = math.min(caret, shortCodeDigits);
    }

    return TextEditingValue(
      text: _partialShortCode(digits),
      selection: TextSelection.collapsed(offset: _offsetOf(caret)),
      composing: TextRange.empty,
    );
  }
}
