// I lavori come li mostra l'orologio, e che cosa se ne può fare da lì. Regole
// pure, che dallo stato del telefono fanno il messaggio da mandare.

import 'dart:convert';
import 'dart:math';

import '../l10n/l10n.dart';
import '../models/models.dart';
import '../protocol/protocol_models.dart';
import '../state/totum_store.dart' show ConnectionLifecycleState, TotumState;
import 'markdown_text.dart';

/// Quanti byte al massimo: un messaggio all'orologio ne porta poco più di
/// centomila.
const int watchBytes = 90000;

/// Quanto è lungo, al più, il testo di un lavoro.
const int watchTextChars = 1500;

/// I tre gruppi dell'orologio.
enum WatchGroup { waiting, working, done }

/// `null` per un lavoro che l'orologio non mostra: fermo da ore, messo da parte
/// o di stato ignoto.
WatchGroup? watchGroupOf(Session s) {
  if (s.setAside != null) return null;
  if (s.needsPerson) return WatchGroup.waiting;
  if (s.shownStatus == Status.working) return WatchGroup.working;
  if (s.status == Status.completed && !isResting(s)) return WatchGroup.done;
  return null;
}

/// Che cosa si può fare dal polso: dire sì o no, scegliere, dettare un testo, o
/// soltanto aprire il lavoro sul telefono.
enum WatchAct { decide, pick, say, phone }

/// Ciò che l'orologio può fare di [s], o `null` se nulla. Dal polso passa solo
/// ciò che sul telefono è un tocco: con [confirmsReplies], dove il telefono
/// vuole l'impronta anche per rispondere, si risponde dal telefono.
WatchAct? watchActOf(Session s, {required bool confirmsReplies}) {
  final waits = watchGroupOf(s) == WatchGroup.waiting;
  final elsewhere = waits ? WatchAct.phone : null;
  final request = s.request;
  if (request != null && request.kind == RequestKind.approval) {
    return s.canApprove && !request.sensitive && request.saysAll
        ? WatchAct.decide
        : elsewhere;
  }
  if (!s.canReply || s.waitsForComputer || confirmsReplies) return elsewhere;
  switch (s.textUse) {
    case TextUse.reply:
    case TextUse.instruct:
      return WatchAct.say;
    case TextUse.answer:
      if (s.questions.length != 1) return elsewhere;
      final question = s.questions.single;
      if (question.options.isEmpty) {
        return question.freeAnswer ? WatchAct.say : elsewhere;
      }
      return question.multiSelect ?? false ? elsewhere : WatchAct.pick;
    case TextUse.takeOver:
    case null:
      return elsewhere;
  }
}

/// Riconosce ciò che si vedeva: una risposta a un'altra richiesta, o alla stessa
/// cambiata nel frattempo, non parte.
String watchSeen(Session s) {
  final request = s.request;
  if (request != null) {
    return '${request.requestId}#${request.revision}#${request.actionDigest}';
  }
  if (s.textUse == TextUse.answer) {
    return '${s.questionRequestId}#${Object.hashAll(s.questions)}';
  }
  return 'text#${s.textUse?.name}';
}

/// Il messaggio per l'orologio. Con [texts] falso porta solo quanti sono, senza
/// una parola di ciò che dicono.
String watchBoard(
  TotumState state,
  AppLocalizations l10n, {
  required bool texts,
  bool confirmsReplies = false,
}) {
  final sessions = <(WatchGroup, Session)>[
    for (final s in <Session>[...state.sessions]..sort(compareSessions))
      if (watchGroupOf(s) case final group?) (group, s),
  ];
  var chars = watchTextChars;
  var keep = sessions.length;
  while (true) {
    final board = jsonEncode(<String, Object?>{
      'v': 1,
      'live': state.connectionState == ConnectionLifecycleState.streaming,
      'paired': !state.hubMissing,
      'texts': texts,
      'jobs': <Object>[
        for (final (group, s) in sessions.take(keep))
          texts
              ? _job(group, s, l10n, chars, confirmsReplies)
              : <String, Object?>{
                  'id': s.id,
                  'g': group.index,
                  'a': s.agent.name,
                },
      ],
    });
    if (utf8.encode(board).length <= watchBytes || keep == 0) return board;
    if (chars > 40) {
      chars ~/= 2;
    } else {
      keep ~/= 2;
    }
  }
}

Map<String, Object?> _job(
  WatchGroup group,
  Session s,
  AppLocalizations l10n,
  int chars,
  bool confirmsReplies,
) {
  final request = s.request;
  final message = s.lastMessage;
  final options = <String>[
    if (group == WatchGroup.waiting && s.questions.length == 1)
      for (final option in s.questions.single.options) option.label,
  ];
  final label = s.taskLabel(l10n);
  var act = watchActOf(s, confirmsReplies: confirmsReplies);
  // Dal polso si decide soltanto ciò che ci arriva per intero.
  final whole = switch (act) {
    WatchAct.decide => _fits(request!.command, min(chars, 400)),
    WatchAct.pick => _fits(label, min(chars, 400)) &&
        options.every((option) => _fits(option, min(chars, 200))),
    _ => true,
  };
  if (!whole) act = WatchAct.phone;
  return <String, Object?>{
    'id': s.id,
    'g': group.index,
    'a': s.agent.name,
    if (act != null) ...<String, Object?>{'w': act.name, 'r': watchSeen(s)},
    if (act == WatchAct.pick && s.questions.single.freeAnswer) 'v': true,
    'n': s.sessionName,
    't': _cut(s.headline(l10n), 120),
    // Che cosa vuole fare, con le parole dell'agente; il comando va in `c`.
    'q': _cut(request?.why ?? label, min(chars, 400)),
    if (options.isNotEmpty)
      'o': <String>[
        for (final option in options) _cut(option, min(chars, 200)),
      ],
    if (request != null && request.command.isNotEmpty)
      'c': _cut(request.command, min(chars, 400)),
    if (message != null) 'x': _cut(plainText(message), chars),
    if (group == WatchGroup.done) 'at': s.repliedAtMs ?? s.updatedAtMs,
  };
}

bool _fits(String text, int max) => text.runes.length <= max;

/// [text] fino a [max] caratteri, senza spezzarne uno a metà.
String _cut(String text, int max) => _fits(text, max)
    ? text
    : '${String.fromCharCodes(text.runes.take(max)).trimRight()}…';
