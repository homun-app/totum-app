// «Più tardi»: un lavoro che aspetta la persona, messo da parte con o senza
// un promemoria. È cosa del telefono: all'agente non arriva nulla.

import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

import '../l10n/l10n.dart';

@immutable
class Later {
  const Later({
    required this.setAtMs,
    required this.slot,
    this.ask,
    this.digest,
    this.remindAtMs,
    this.activeAtMs,
  });

  /// Quando la persona l'ha messo da parte.
  final int setAtMs;

  /// Il numero del suo promemoria fra le notifiche del telefono.
  final int slot;

  /// Che cosa chiedeva, come identificativo. Vuoto se non chiedeva nulla,
  /// `null` se non si sa ancora.
  final String? ask;

  /// L'impronta di ciò che chiedeva, se aspettava un messaggio: la stessa
  /// attesa può tornare con un altro identificativo.
  final String? digest;

  /// Quando ricordarlo; `null` se resta da parte e basta.
  final int? remindAtMs;

  /// L'ora dell'ultima cosa fatta dall'agente, quando è stato messo da parte.
  final int? activeAtMs;

  /// Vero se il promemoria è già suonato: il lavoro è tornato in lista.
  bool dueAt(int nowMs) => remindAtMs != null && remindAtMs! <= nowMs;

  Later about(String? ask) => Later(
    setAtMs: setAtMs,
    slot: slot,
    ask: ask,
    digest: digest,
    remindAtMs: remindAtMs,
    activeAtMs: activeAtMs,
  );

  @override
  bool operator ==(Object other) =>
      other is Later &&
      other.setAtMs == setAtMs &&
      other.slot == slot &&
      other.ask == ask &&
      other.digest == digest &&
      other.remindAtMs == remindAtMs &&
      other.activeAtMs == activeAtMs;

  @override
  int get hashCode =>
      Object.hash(setAtMs, slot, ask, digest, remindAtMs, activeAtMs);
}

/// Il primo numero dei promemoria: sotto stanno le altre notifiche dell'app.
const int firstReminderSlot = 2000;

/// Per quanto si ricorda un lavoro che il computer non mostra più.
const Duration laterKept = Duration(days: 7);

/// Vero se l'identificativo l'ha dato questo telefono: vale finché l'app è
/// aperta, e a un riavvio riparte da capo.
bool askedHere(String ask) =>
    ask.startsWith('question.') || ask.startsWith('state.');

/// Che ne è di un lavoro messo da parte che adesso chiede [ask] (`null` se non
/// chiede nulla). `null` se torna in lista: nel dubbio torna, perché una
/// domanda nuova non deve restare nascosta sotto una vecchia.
///
/// Un computer può chiudere un'attesa e riaprirla con un altro identificativo:
/// con la stessa impronta [digest], e l'agente fermo da allora, è la stessa. Il
/// lavoro tiene l'identificativo di prima, così se poi si scopre che l'agente
/// si è mosso torna in lista. Se l'agente non dice quando si è mosso non lo si
/// può sapere, e torna subito.
Later? stillLater(
  Later later, {
  required String? ask,
  String? digest,
  required bool hasTexts,
  required int? activeAtMs,
}) {
  final was = later.ask;
  if (ask != null && ask == was) return later;
  if (ask != null &&
      digest != null &&
      digest == later.digest &&
      activeAtMs != null &&
      activeAtMs == later.activeAtMs) {
    return later;
  }
  final surely = was != null && was.isNotEmpty && !askedHere(was);
  if (ask == null) {
    // Una domanda sta nei testi, che arrivano dopo lo stato.
    if (hasTexts || surely) return null;
    return was == null ? later.about('') : later;
  }
  // Lo stato arriva prima della richiesta: quale sia non si sa ancora.
  if (surely && ask.startsWith('state.')) return later;
  if (surely || (was ?? '').startsWith('question.')) return null;
  if (was != null && !askedHere(ask)) return null;
  final moved =
      activeAtMs != null &&
      later.activeAtMs != null &&
      activeAtMs > later.activeAtMs!;
  return moved ? null : later.about(ask);
}

enum ReminderChoice { quarter, hour, tonight, threeHours, morning, tomorrow }

/// Quando si può farselo ricordare.
List<(ReminderChoice, DateTime)> reminderChoices(DateTime now) {
  DateTime at(int days, int hour) =>
      DateTime(now.year, now.month, now.day + days, hour);
  return <(ReminderChoice, DateTime)>[
    (ReminderChoice.quarter, now.add(const Duration(minutes: 15))),
    (ReminderChoice.hour, now.add(const Duration(hours: 1))),
    if (now.hour < 19)
      (ReminderChoice.tonight, at(0, 20))
    else
      (ReminderChoice.threeHours, now.add(const Duration(hours: 3))),
    // Chi non è ancora andato a letto intende la mattina che viene.
    if (now.hour < 5)
      (ReminderChoice.morning, at(0, 9))
    else
      (ReminderChoice.tomorrow, at(1, 9)),
  ];
}

DateTime _time(int ms) => DateTime.fromMillisecondsSinceEpoch(ms);

/// L'ora com'è uso nella lingua dell'app.
String reminderClock(AppLocalizations l10n, int atMs) =>
    DateFormat.jm(l10n.localeName).format(_time(atMs));

bool _sameDay(int atMs, int nowMs) {
  final (at, now) = (_time(atMs), _time(nowMs));
  return at.year == now.year && at.month == now.month && at.day == now.day;
}

/// «Promemoria domani alle 09:00», al posto dello stato.
String reminderStatus(AppLocalizations l10n, int atMs, {required int nowMs}) {
  final clock = reminderClock(l10n, atMs);
  return _sameDay(atMs, nowMs)
      ? l10n.statusReminder(clock)
      : l10n.statusReminderTomorrow(clock);
}

/// «Te lo ricordo alle 20:00», appena scelto.
String reminderSaid(AppLocalizations l10n, int atMs, {required int nowMs}) {
  final clock = reminderClock(l10n, atMs);
  return _sameDay(atMs, nowMs)
      ? l10n.reminderSet(clock)
      : l10n.reminderSetTomorrow(clock);
}
