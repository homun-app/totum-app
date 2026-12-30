import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/language_state.dart';
import '../data/agent_looks.dart';
import '../logic/watch_board.dart';
import '../models/models.dart';
import '../protocol/protocol_models.dart';
import '../widgets/agent_logo.dart' show agentMarkPng;
import 'agent_pictures.dart';
import 'app_settings.dart';
import 'send_confirmation.dart';
import 'demo_mode.dart';
import 'quiet_line.dart';
import 'totum_store.dart';

/// Canale con l'orologio (`WatchLink.kt`): lui chiede, il telefono risponde.
const MethodChannel watchChannel = MethodChannel(
  'app.totum.totum_flutter/watch',
);

/// Per quanto si continua a mandare a un orologio che ha chiesto: finché
/// guarda, richiede.
const Duration watchLease = Duration(seconds: 45);

/// Ciò che cambia di seguito parte insieme.
const Duration watchSettles = Duration(milliseconds: 400);

/// Ogni quanto, al più, si dice al quadrante che è cambiato chi lavora o ha
/// finito: ogni volta l'orologio si sveglia e ridisegna.
const Duration watchCalm = Duration(minutes: 5);

/// Per quanto valgono i numeri di prima quando il computer non si trova.
const Duration watchLostAfter = Duration(minutes: 2);

/// Ciò che si dice al quadrante quando i numeri non si sanno. Un orologio di
/// prima non lo capisce e lo salta.
const String watchUnknown = '?';

/// Quanto si aspetta che il computer dica di aver preso una risposta. L'orologio
/// aspetta un po' di più.
const Duration watchAnswerWait = Duration(seconds: 7);

/// Quanto è largo il segno di un agente mandato all'orologio.
const int watchMarkSide = 96;

typedef TellWatch = Future<void> Function({
  required int slot,
  String? body,
  String? sessionId,
});

/// Dice all'orologio un avviso che il telefono sta mostrando, con le sue stesse
/// parole; senza [body] lo toglie. [sessionId] è il lavoro da aprire al tocco.
Future<void> tellWatch({
  required int slot,
  String? body,
  String? sessionId,
}) async {
  try {
    await watchChannel.invokeMethod<void>(
      'notice',
      jsonEncode(<String, Object?>{
        'slot': slot,
        'body': ?body,
        'id': ?sessionId,
      }),
    );
  } on Object {
    // Senza orologio, o su un telefono che non ne ha, resta l'avviso qui.
  }
}

/// Come [tellWatch], ma dei lavori finti l'orologio non sa nulla.
final tellWatchProvider = Provider<TellWatch>(
  (ref) => ref.watch(demoModeProvider)
      ? ({required slot, body, sessionId}) async {}
      : tellWatch,
);

/// Manda i lavori all'orologio finché li guarda, e fa partire le risposte date
/// dal polso con le regole di quelle del telefono: ciò che qui vuole
/// l'impronta, da lì non parte.
final watchLinkProvider = NotifierProvider<WatchLink, void>(WatchLink.new);

final class WatchLink extends Notifier<void> {
  /// Chi sta guardando: se ha un blocco suo, fino a quando, e che cosa ha già.
  final Map<String, _Watcher> _watchers = <String, _Watcher>{};
  Timer? _soon;

  /// Il segno di ogni agente, per nome, e da che cosa è stato disegnato.
  final Map<String, _Mark> _marks = <String, _Mark>{};

  /// Quanti sono nei tre gruppi, com'è stato detto all'ultimo orologio, e il
  /// prossimo momento in cui dirlo.
  String? _told;
  int _toldAt = 0;
  Timer? _later;

  /// Da quando il computer non si trova.
  int? _lostAt;

  /// Le ultime risposte arrivate e com'è andata: la stessa, ripetuta, non
  /// riparte.
  final Map<String, Future<_Outcome>> _acts = <String, Future<_Outcome>>{};

  @override
  void build() {
    ref.listen(totumProvider, (_, _) => _changed());
    ref.listen(appLocalizationsProvider, (_, _) => _changed());
    ref.listen(sendConfirmationProvider, (_, _) => _changed());
    ref.listen(
      appSettingsProvider.select((settings) => settings.lock),
      (_, _) => _changed(),
    );
    ref.listen(
      appSettingsProvider.select((settings) => settings.agentLooks),
      (_, _) => _changed(),
    );
    ref.listen(agentPicturesProvider, (_, _) => _changed());
    watchChannel.setMethodCallHandler((call) async {
      final arguments = call.arguments;
      if (arguments is! Map) return;
      final node = arguments['node'];
      if (node is! String || !ref.mounted) return;
      if (call.method == 'act') {
        final act = arguments['act'];
        if (act is String) await _onAct(node, act);
        return;
      }
      if (call.method != 'ask') return;
      if (arguments['count'] == true) {
        // Il quadrante: tre numeri e basta, e nessuno sta guardando i lavori.
        _say(_counted(ref.read(totumProvider)) ?? _told ?? watchUnknown);
        return;
      }
      final until =
          ref.read(commandClockProvider)() + watchLease.inMilliseconds;
      _watchers[node] = _Watcher(
        secure: arguments['secure'] == true,
        until: until,
      );
      ref.read(wristUntilProvider.notifier).note(until);
      _send();
    });
    ref.onDispose(() {
      _soon?.cancel();
      _later?.cancel();
      watchChannel.setMethodCallHandler(null);
    });
  }

  /// Dice al quadrante quanti sono, anche se nessuno guarda l'app dell'orologio.
  /// Chi aspetta si dice subito; il resto al più ogni [watchCalm], e l'ultimo
  /// cambiamento arriva comunque: il quadrante non lo chiede quasi mai.
  void _count(TotumState store) {
    _later?.cancel();
    _later = null;
    final count = _counted(store);
    // Il computer può tornare da sé: i numeri di prima valgono ancora un po'.
    if (count == null || count == _told) return;
    final now = ref.read(commandClockProvider)();
    final wait = _toldAt + watchCalm.inMilliseconds - now;
    if (_real && wait > 0 && _waiting(count) == _waiting(_told)) {
      _later = Timer(
        Duration(milliseconds: wait),
        () => _count(ref.read(totumProvider)),
      );
      return;
    }
    _say(count);
  }

  /// Quanti sono nei tre gruppi, [watchUnknown] se il computer non si trova da
  /// [watchLostAfter], o nullo se è appena sparito.
  String? _counted(TotumState store) {
    if (store.connectionState == ConnectionLifecycleState.streaming) {
      _lostAt = null;
      final count = <int>[0, 0, 0];
      for (final session in store.sessions) {
        if (watchGroupOf(session) case final group?) count[group.index]++;
      }
      return count.join(',');
    }
    // Senza un computer associato non c'è chi possa tornare.
    if (store.hubMissing || store.identityLost) return watchUnknown;
    final now = ref.read(commandClockProvider)();
    final wait = (_lostAt ??= now) + watchLostAfter.inMilliseconds - now;
    if (wait <= 0) return watchUnknown;
    if (!_real) return null;
    _later ??= Timer(
      Duration(milliseconds: wait),
      () => _count(ref.read(totumProvider)),
    );
    return null;
  }

  /// L'hub sintetico non fa aspettare nessuno, come per il silenzio della linea.
  bool get _real => ref.read(silenceLimitProvider) != null;

  static String? _waiting(String? count) => count?.split(',').first;

  void _say(String count) {
    _told = count;
    _toldAt = ref.read(commandClockProvider)();
    unawaited(_tell(count));
  }

  Future<void> _tell(String count) async {
    try {
      await watchChannel.invokeMethod<void>('count', count);
    } on Object {
      // Senza orologio non c'è a chi dirlo.
    }
  }

  void _changed() {
    _count(ref.read(totumProvider));
    if (_watchers.isEmpty || (_soon?.isActive ?? false)) return;
    _soon = Timer(watchSettles, _send);
  }

  void _send() {
    if (!ref.mounted) return;
    final now = ref.read(commandClockProvider)();
    _watchers.removeWhere((_, watcher) => watcher.until < now);
    for (final MapEntry(key: node, value: watcher) in _watchers.entries) {
      // Chi ha messo il blocco all'app non trova i testi al polso di chiunque.
      final texts = watcher.secure || !ref.read(appSettingsProvider).lock;
      if (texts) _sendMarks(node, watcher);
      final board = watchBoard(
        ref.read(totumProvider),
        ref.read(appLocalizationsProvider),
        texts: texts,
        confirmsReplies: _confirmsReplies,
      );
      if (board == watcher.sent) continue;
      watcher.sent = board;
      unawaited(_give(node, board));
    }
  }

  /// Il segno degli agenti che l'orologio sta per mostrare, com'è sul telefono.
  /// Ognuno viaggia da sé e una volta sola, finché non cambia.
  void _sendMarks(String node, _Watcher watcher) {
    final looks = ref.read(appSettingsProvider).agentLooks;
    final pictures = ref.read(agentPicturesProvider);
    final agents = <String, AgentId>{
      for (final session in ref.read(totumProvider).sessions)
        if (watchGroupOf(session) != null) session.sessionName: session.agent,
    };
    for (final MapEntry(key: name, value: agent) in agents.entries) {
      final look = looks[name] ?? firstLook(agent);
      final picture = pictures[name];
      var mark = _marks[name];
      if (mark == null ||
          mark.look != look ||
          !identical(mark.picture, picture)) {
        mark = _marks[name] = _Mark(look, picture);
        unawaited(_draw(mark, agent));
      }
      final png = mark.png;
      if (png == null || identical(watcher.marks[name], mark)) continue;
      watcher.marks[name] = mark;
      unawaited(_giveMark(node, name, png));
    }
  }

  Future<void> _draw(_Mark mark, AgentId agent) async {
    try {
      mark.png = base64Encode(
        await agentMarkPng(
          agent: agent,
          look: mark.look,
          picture: mark.picture,
          side: watchMarkSide,
        ),
      );
    } on Object {
      // Senza segno l'orologio mostra l'iniziale.
      return;
    }
    if (ref.mounted) _send();
  }

  Future<void> _giveMark(String node, String name, String png) async {
    try {
      await watchChannel.invokeMethod<void>('mark', <String, String>{
        'node': node,
        'mark': jsonEncode(<String, String>{'n': name, 'p': png}),
      });
    } on Object {
      // Lo richiede l'orologio, con i lavori.
    }
  }

  bool get _confirmsReplies =>
      ref.read(sendConfirmationProvider) == SendConfirmation.all;

  Future<void> _onAct(String node, String text) async {
    final Object? act;
    try {
      act = jsonDecode(text);
    } on FormatException {
      return;
    }
    if (act is! Map<String, Object?>) return;
    final id = act['cid'];
    if (id is! String) return;
    final outcome = await (_acts[id] ??= _do(act));
    while (_acts.length > 50) {
      _acts.remove(_acts.keys.first);
    }
    if (!ref.mounted) return;
    try {
      await watchChannel.invokeMethod<void>('done', <String, String>{
        'node': node,
        'done': jsonEncode(<String, Object?>{
          'cid': id,
          'ok': outcome.ok,
          'why': ?outcome.why,
          'say': ?outcome.say,
        }),
      });
    } on Object {
      // L'orologio smette di aspettare da sé.
    }
  }

  Future<_Outcome> _do(Map<String, Object?> act) async {
    final store = ref.read(totumProvider);
    final session = store.sessions
        .where((session) => session.id == act['id'])
        .firstOrNull;
    if (session == null) return const _Outcome.no('changed');
    final notifier = ref.read(totumProvider.notifier);
    final verb = act['do'];
    if (verb == 'open') {
      notifier.openRequest(session.id);
      return const _Outcome.yes();
    }
    // Un orologio senza blocco risponde a chiunque lo prenda in mano.
    if (act['secure'] != true) return const _Outcome.no('lock');
    if (store.connectionState != ConnectionLifecycleState.streaming) {
      return const _Outcome.no('mac');
    }
    if (act['seen'] != watchSeen(session)) return const _Outcome.no('changed');
    final can = watchActOf(session, confirmsReplies: _confirmsReplies);
    final text = act['text'];
    final option = act['option'];
    final question = session.questions.firstOrNull;
    final String draftKey;
    final Future<void> Function() send;
    switch (verb) {
      case 'yes' || 'no' when can == WatchAct.decide:
        draftKey = session.id;
        send = () => notifier.decide(
          session.id,
          verb == 'yes' ? 'approve' : 'reject',
          requestId: session.request!.requestId,
        );
      case 'pick'
          when can == WatchAct.pick &&
              option is int &&
              option >= 0 &&
              option < question!.options.length:
        draftKey = session.answerKey(0);
        send = () => notifier.answer(
          session.id,
          requestId: session.questionRequestId,
          answers: <QuestionAnswer>[
            QuestionAnswer(options: <int>[option]),
          ],
        );
      case 'say'
          when text is String &&
              text.trim().isNotEmpty &&
              (can == WatchAct.say ||
                  can == WatchAct.pick && question!.freeAnswer):
        draftKey = session.textUse == TextUse.answer
            ? session.answerKey(0)
            : session.id;
        send = () => switch (session.textUse) {
          TextUse.answer => notifier.answer(
            session.id,
            requestId: session.questionRequestId,
            answers: <QuestionAnswer>[QuestionAnswer(text: text.trim())],
          ),
          TextUse.instruct => notifier.instruct(session.id, text),
          _ => notifier.reply(
            session.id,
            text,
            requestId: session.request?.requestId,
          ),
        };
      default:
        return const _Outcome.no('phone');
    }
    // Ciò che si stava scrivendo sul telefono non si perde.
    final draft = store.drafts[draftKey] ?? '';
    final outcome = await _follow(session.id, send);
    if (ref.mounted && draft.isNotEmpty) {
      notifier.updateDraft(draftKey, draft);
    }
    return outcome;
  }

  /// Manda con [send] e guarda che ne dice il computer.
  Future<_Outcome> _follow(
    String sessionId,
    Future<void> Function() send,
  ) async {
    final told = Completer<_Outcome>();
    CommandNotice? noticeOf(TotumState store) => store.sessions
        .where((session) => session.id == sessionId)
        .firstOrNull
        ?.lastCommandNotice;
    final before = noticeOf(ref.read(totumProvider));
    void look(TotumState store) {
      final notice = noticeOf(store);
      if (told.isCompleted || notice == null || identical(notice, before)) {
        return;
      }
      if (notice.isUncertain) {
        told.complete(const _Outcome.unsure());
      } else if (notice.isError) {
        told.complete(
          _Outcome.no(
            'said',
            say: notice.message.title(ref.read(appLocalizationsProvider)),
          ),
        );
      } else if (notice.state != CommandState.submitted) {
        told.complete(const _Outcome.yes());
      }
    }

    final watching = ref.listen(totumProvider, (_, next) => look(next));
    final timer = Timer(watchAnswerWait, () {
      if (!told.isCompleted) told.complete(const _Outcome.unsure());
    });
    try {
      unawaited(send().catchError((Object _) {}));
      return await told.future;
    } finally {
      timer.cancel();
      watching.close();
    }
  }

  Future<void> _give(String node, String board) async {
    try {
      await watchChannel.invokeMethod<void>('send', <String, String>{
        'node': node,
        'board': board,
      });
    } on Object {
      // L'orologio richiede da sé.
    }
  }
}

final class _Watcher {
  _Watcher({required this.secure, required this.until});

  final bool secure;
  final int until;
  String? sent;

  /// I segni già mandati, per nome dell'agente.
  final Map<String, _Mark> marks = <String, _Mark>{};
}

/// Il segno di un agente: [png] manca finché non è disegnato.
final class _Mark {
  _Mark(this.look, this.picture);

  final AgentLook look;
  final Uint8List? picture;
  String? png;
}

/// Com'è andata una risposta data dal polso. [why] è il motivo che l'orologio
/// sa dire da sé, [say] quello che ha detto il computer.
final class _Outcome {
  const _Outcome.yes() : ok = 'yes', why = null, say = null;
  const _Outcome.unsure() : ok = 'unsure', why = null, say = null;
  const _Outcome.no(String this.why, {this.say}) : ok = 'no';

  final String ok;
  final String? why;
  final String? say;
}
