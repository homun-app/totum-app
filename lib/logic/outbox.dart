// I messaggi che attendono di partire: scritti mentre il computer non si
// raggiunge, o mandati e non ancora presi (AD-107). Soltanto messaggi: una
// decisione o un comando rischioso non attende mai.

import 'package:flutter/foundation.dart';

/// Per quanto un messaggio attende: oltre, parlerebbe di un lavoro cambiato.
const Duration outboxLife = Duration(hours: 12);

/// Quanti ne attendono al massimo.
const int outboxSize = 20;

@immutable
class QueuedText {
  const QueuedText({
    required this.commandId,
    required this.sessionId,
    required this.text,
    required this.atMs,
    this.conversationId,
    this.suggested = false,
    this.hadTexts = false,
    this.triedUntilMs,
  });

  /// Nasce con il messaggio: il computer ne esegue uno solo con questo nome.
  final String commandId;
  final String sessionId;

  /// La chat, che resta la stessa anche se il computer riparte e ridà un nome
  /// alla sessione.
  final String? conversationId;
  final String text;
  final int atMs;

  /// L'agente lo leggerà come un suggerimento (AD-083).
  final bool suggested;

  /// Della sessione si leggevano i testi: finché non tornano non si sa come
  /// l'agente lo leggerebbe, e non parte.
  final bool hadTexts;

  /// La scadenza dell'ultimo invio, se è già stato mandato: prima di
  /// rimandarlo si chiede al computer se l'ha preso.
  final int? triedUntilMs;

  bool expiredAt(int nowMs) => atMs + outboxLife.inMilliseconds <= nowMs;

  QueuedText tried(int? untilMs) => _with(sessionId, untilMs);

  QueuedText forSession(String id) => _with(id, triedUntilMs);

  QueuedText _with(String session, int? tried) => QueuedText(
    commandId: commandId,
    sessionId: session,
    conversationId: conversationId,
    text: text,
    atMs: atMs,
    suggested: suggested,
    hadTexts: hadTexts,
    triedUntilMs: tried,
  );
}
