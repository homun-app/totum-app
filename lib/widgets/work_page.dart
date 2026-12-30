// La pagina di un lavoro: che cosa ha detto l'agente, che cosa chiede, e il
// posto per rispondergli. Sul pieghevole socchiuso si legge sopra la piega e
// si risponde sotto.

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/l10n.dart';
import '../logic/answers.dart';
import '../logic/connection_status.dart';
import '../logic/conversation.dart';
import '../logic/dictation_messages.dart';
import '../logic/session_mapping.dart';
import '../logic/start_session.dart';
import '../logic/outbox.dart';
import '../logic/user_messages.dart';
import '../logic/waiting.dart' show answersAtOnce;
import '../models/models.dart';
import '../protocol/protocol_models.dart';
import '../state/app_settings.dart';
import '../state/other_app.dart';
import '../state/totum_store.dart';
import '../theme/totum_theme.dart';
import '../voice/dictation_controller.dart';
import 'agent_logo.dart';
import 'connection_states.dart';
import 'desk_theme.dart' show Desk;
import 'markdown_view.dart';
import 'mode.dart';
import 'page_key.dart';
import 'session_texts.dart';
import 'sheet_detail.dart';
import 'short_keyboard.dart';
import 'stable_tap.dart';
import 'later.dart';
import 'toast_bar.dart';
import 'voice_lines.dart';
import 'status_dot.dart';
import 'ui.dart' show FadedEnd;

/// Vero se a questo lavoro si può rispondere a parole, con una risposta sola.
bool speaksTo(Session s) =>
    s.canReply &&
    (s.textUse != TextUse.answer ||
        answersAtOnce(s) && s.questions.single.freeAnswer);

/// Dove va ciò che si detta a questo lavoro.
ReplyTarget replyTargetOf(Session s) => ReplyTarget(
  s.id,
  question: s.textUse == TextUse.answer ? 0 : null,
  requestId: s.questionRequestId,
);

bool _low(BuildContext context) => MediaQuery.sizeOf(context).height < 560;

Session? _watchSession(WidgetRef ref, String id) => ref.watch(
  totumProvider.select(
    (st) => st.sessions.where((s) => s.id == id).firstOrNull,
  ),
);

/// Tutta la pagina, per uno schermo intero.
class WorkPage extends StatelessWidget {
  const WorkPage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: context.totum.background,
    child: Column(
      children: [
        Expanded(child: FadedEnd(child: WorkTranscript(id: id))),
        const ToastBar(),
        WorkComposer(id: id),
      ],
    ),
  );
}

/// La testata e ciò che si legge.
class WorkTranscript extends ConsumerStatefulWidget {
  const WorkTranscript({super.key, required this.id, this.asks = true});

  final String id;

  /// Falso sul pieghevole socchiuso, dove ciò che l'agente chiede sta sotto
  /// la piega: [WorkAsks].
  final bool asks;

  @override
  ConsumerState<WorkTranscript> createState() => _WorkTranscriptState();
}

class _WorkTranscriptState extends ConsumerState<WorkTranscript> {
  final ScrollController _scroll = ScrollController();
  final GlobalKey<StableTapAreaState> _area = GlobalKey<StableTapAreaState>();

  /// Ciò che si leggeva all'ultimo fotogramma: se cambia, e la persona era in
  /// fondo, si resta in fondo.
  String? _shown;

  /// Quando è partito l'ultimo messaggio visto: dopo un invio si scende
  /// sempre, perché la persona vuole vedere ciò che ha scritto e che cosa ne
  /// nasce.
  int? _sentAt;

  /// Il primo messaggio della parte che serve adesso. Quelli precedenti stanno
  /// sopra e crescono verso l'alto: arrivando non spostano ciò che si legge.
  String? _firstNow;

  /// Dove sta la cima della parte che serve adesso, da 0 a 1: se è corta sta in
  /// fondo, con i messaggi di prima sopra.
  double _anchor = 0;
  final GlobalKey _nowKey = GlobalKey();

  /// Ciò che l'agente chiede: se non ci sta tutto, si vede dall'inizio. Prima
  /// che cosa si approva, poi il tasto.
  final GlobalKey _asksKey = GlobalKey();
  static const Key _center = ValueKey('detail.now');

  /// I messaggi già disegnati: uno che non cambia non si rifà.
  final Map<String, (SpokenMessage, Widget)> _drawn =
      <String, (SpokenMessage, Widget)>{};

  @override
  void didUpdateWidget(covariant WorkTranscript oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.id == widget.id) return;
    _shown = null;
    _sentAt = null;
    _firstNow = null;
    _anchor = 0;
    _drawn.clear();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Vero se la persona è in fondo. Chi non ha ancora scorso, davanti a una
  /// pagina che sporge appena, è in cima; se invece la parte che serve adesso
  /// è corta e sta in fondo, in fondo c'è anche la persona.
  bool get _atEnd {
    if (!_scroll.hasClients) return true;
    final position = _scroll.position;
    final after = position.extentAfter;
    return after < 1 || (after < 80 && (position.pixels > 0 || _anchor > 0));
  }

  /// [mineAt]: quando la persona ha scritto l'ultima volta da qui, partito o
  /// in attesa.
  void _follow(Session s, int? mineAt, Conversation? talk) {
    final now = <Object?>[
      s.id,
      s.status,
      s.request?.requestId,
      s.questionRequestId,
      s.questions.length,
      s.lastMessage,
      s.fullReply?.message?.text.length,
      mineAt,
      s.lastCommandNotice?.message,
      talk?.newestId,
      talk?.messages.lastOrNull?.text.length,
    ].join('|');
    final before = _shown;
    if (now == before) return;
    _shown = now;
    // Una risposta finita si legge dall'inizio; il resto dal fondo, dove c'è
    // ciò che serve adesso.
    final opened = before == null;
    final sent = !opened && mineAt != null && mineAt > (_sentAt ?? 0);
    _sentAt = mineAt;
    if (opened && !s.needsPerson && (_desk || s.status != Status.working)) {
      return;
    }
    if (!opened && !sent && !_atEnd) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      var end = _scroll.position.maxScrollExtent;
      final asks = _asksKey.currentContext?.findRenderObject();
      if (asks != null) {
        final top = RenderAbstractViewport.of(asks)
            .getOffsetToReveal(asks, 0)
            .offset;
        end = math.min(end, top - 12);
      }
      if ((_scroll.offset - end).abs() < 1) return;
      _scroll.jumpTo(end);
      _area.currentState?.disturb();
    });
  }

  /// Divide la conversazione in ciò che è venuto prima e ciò che serve adesso,
  /// che comincia dall'ultima cosa detta quando la pagina si è aperta.
  (List<SpokenMessage>, List<SpokenMessage>) _split(Conversation? talk) {
    final messages = talk?.messages ?? const <SpokenMessage>[];
    if (messages.isEmpty) return (messages, messages);
    var at = messages.indexWhere((message) => message.id == _firstNow);
    if (at < 0) {
      at = messages.length - 1;
      _firstNow = messages[at].id;
    }
    return (messages.sublist(0, at), messages.sublist(at));
  }

  /// Da lontano ciò che serve adesso comincia sempre in cima.
  bool get _desk => Desk.of(context);

  void _settleAnchor(double viewport, {required bool earlier}) {
    final atEnd = _atEnd;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final height = _nowKey.currentContext?.size?.height;
      if (!mounted || height == null || viewport <= 0) return;
      final anchor = earlier ? (1 - height / viewport).clamp(0.0, 1.0) : 0.0;
      final shift = (anchor - _anchor) * viewport;
      if (shift.abs() < 1 || !_scroll.hasClients) return;
      // Chi è in fondo ci resta; a chi rilegge nulla si muove sotto gli occhi.
      final position = _scroll.position;
      position.correctPixels(
        atEnd ? math.max(0, height - viewport) : position.pixels + shift,
      );
      setState(() => _anchor = anchor);
      _area.currentState?.disturb();
    });
  }

  /// Vicino alla cima si chiedono i messaggi di prima.
  void _wantEarlier(Conversation? talk) {
    if (talk?.before == null || talk!.loadingEarlier || talk.failed) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      if (_scroll.position.extentBefore > 600) return;
      ref.read(totumProvider.notifier).readEarlier();
    });
  }

  Widget _said(SpokenMessage message) {
    final known = _drawn[message.id];
    if (known != null && known.$1 == message) return known.$2;
    final drawn = SpokenView(message, key: ValueKey('said.${message.id}'));
    _drawn[message.id] = (message, drawn);
    return drawn;
  }

  Widget _column(Widget child) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560),
      child: child,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final s = _watchSession(ref, widget.id);
    if (s == null) return const _MissingWork();
    final mine = ref.watch(totumProvider.select((st) => st.sent[s.id]));
    final open = ref.watch(totumProvider.select((st) => st.conversation));
    final talk = open?.sessionId == s.id ? open : null;
    final (earlier, now) = _split(talk);
    final waitingAt = ref.watch(
      totumProvider.select(
        (st) => st.outbox
            .where((it) => it.sessionId == s.id)
            .lastOrNull
            ?.atMs,
      ),
    );
    final mineAt = math.max(mine?.atMs ?? 0, waitingAt ?? 0);
    _follow(s, mineAt == 0 ? null : mineAt, talk);
    // In cima c'è qualcosa anche quando i messaggi di prima non si leggono.
    final top = talk == null ? null : _TalkTop.of(talk);
    final above = earlier.length + (top == null ? 0 : 1);
    return Column(
      children: [
        if (!ShortKeyboard.of(context)) _WorkHeader(session: s),
        const _WorkConnection(),
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) {
              _settleAnchor(box.maxHeight, earlier: above > 0 && !_desk);
              _wantEarlier(talk);
              return NotificationListener<ScrollUpdateNotification>(
                onNotification: (_) {
                  _wantEarlier(talk);
                  return false;
                },
                child: CustomScrollView(
                  key: ValueKey('detail.${s.id}'),
                  controller: _scroll,
                  center: _center,
                  anchor: _anchor,
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                      sliver: SliverList.builder(
                        itemCount: above,
                        findChildIndexCallback: (key) {
                          final at = earlier.indexWhere(
                            (m) => key == ValueKey('above.${m.id}'),
                          );
                          return at < 0 ? null : earlier.length - 1 - at;
                        },
                        itemBuilder: (context, index) {
                          if (index == earlier.length) return _column(top!);
                          final message = earlier[earlier.length - 1 - index];
                          return Padding(
                            key: ValueKey('above.${message.id}'),
                            padding: const EdgeInsets.only(top: 16),
                            child: _column(
                              SizedBox(
                                width: double.infinity,
                                child: _said(message),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    SliverToBoxAdapter(
                      key: _center,
                      child: Padding(
                        key: _nowKey,
                        padding: const EdgeInsets.all(16),
                        child: StableTapArea(
                          key: _area,
                          child: _column(
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              spacing: 16,
                              children: [
                                ..._parts(context, s, mine, talk, now),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  List<Widget> _parts(
    BuildContext context,
    Session s,
    SentText? sent,
    Conversation? talk,
    List<SpokenMessage> now,
  ) {
    final l10n = context.l10n;
    final colors = context.totum;
    final type = context.type;
    final notifier = ref.read(totumProvider.notifier);
    final agent = sessionAgentName(s);
    final waiting = ref.watch(totumProvider.select((st) => st.outbox))
        .where((it) => it.sessionId == s.id)
        .toList(growable: false);
    // Di un messaggio che attende si dice qui sotto che cosa gli succede.
    // Una modalità che manca si dice accanto a dove la si sceglie.
    final unreadable = s.lastCommandNotice?.modeUnreadable ?? false;
    final notice =
        unreadable && showsMode(s) && !_desk ||
            waiting.any((it) => it.commandId == s.lastCommandNotice?.commandId)
        ? null
        : s.lastCommandNotice;
    final body = TotumFonts.sans(
      fontSize: type.body,
      height: 1.48,
      color: colors.foreground,
    );
    final last = s.lastMessage;
    final reply = last == null ? null : AgentMessage(last, full: s.fullReply);
    // Ciò che è già fra i messaggi letti non si ripete.
    final said = last != null && (talk?.agentSaid(last) ?? false);
    final mine = sent == null ||
            waiting.any((it) => it.text == sent.text) ||
            (talk?.personSaid(sent.text, sent.atMs) ?? false)
        ? null
        : sent;
    final replyText =
        reply?.text ??
        now.where((m) => m.from == Speaker.agent).lastOrNull?.text;
    final asked = mine == null ? null : _MyText(mine.text);
    // Ciò che si è chiesto sta sopra la risposta che ha avuto.
    final answered = sent != null && (s.repliedAtMs ?? 0) > sent.atMs;
    final activity = s.status == Status.working ? s.activityLabel(l10n) : null;
    final warning = s.status == Status.offline
        ? null
        : autonomyWarning(l10n, s.suggestion, agent);
    final working = s.status == Status.working
        ? _Working(session: s, activity: activity, detail: s.activityDetail)
        : null;
    final parts = <Widget>[
      // Da lontano si vuole sapere prima che cosa fa.
      if (_desk) ?working,
      for (final message in now) _said(message),
      if (answered) ?asked,
      if (!said) ?reply,
      if (!answered) ?asked,
      if (s.mayNeedYou)
        Text(
          l10n.mayNeedYou,
          key: const Key('detail.may-need-you'),
          style: TotumFonts.sans(
            fontSize: context.type.small,
            height: 1.4,
            color: context.totum.mutedForeground,
          ),
        ),
      if (s.queued != null) _QueuedNote(session: s),
      for (final entry in waiting)
        _Waiting(entry, session: s, key: ValueKey('outbox.${entry.commandId}')),
      // Se ha già risposto, che sia arrivata si vede.
      // Ed è di prima: sopra una richiesta nuova sembrerebbe la risposta, e a
      // lavoro finito non dice più nulla.
      if (notice != null &&
          !((answered ||
                  s.queued != null ||
                  _asking(s) ||
                  s.status == Status.completed) &&
              _wentWell(notice)))
        NoticeCard(
          message: notice.message,
          tone: noticeTone(
            state: notice.state,
            isError: notice.isError,
            isUncertain: notice.isUncertain,
          ),
        ),
      if (s.status == Status.error)
        Text(
          s.failure ??
              (!s.interrupted
                  ? l10n.failureUnknown(agent)
                  : s.canReply
                  ? l10n.interruptedResume
                  : l10n.interruptedWork),
          style: body.copyWith(color: colors.stError),
        ),
      if (s.status == Status.error && looksSignedOut(s.failure))
        AutonomyNote(
          signInText(l10n, s.agent, agent),
          key: const Key('detail.sign-in'),
          icon: Icons.info_outline_rounded,
        ),
      if (s.status == Status.completed)
        if (backgroundNotes(l10n, s.background, agent) case final notes
            when notes.isNotEmpty)
          AutonomyNote(
            notes.join(' '),
            key: const Key('detail.background'),
            icon: Icons.sync_rounded,
          ),
      if (s.nextStep case final next?
          when s.status == Status.completed || s.status == Status.paused)
        _NextStep(session: s, step: next),
      if (!_desk) ?working,
      if (widget.asks && _asking(s)) WorkAsks(key: _asksKey, id: s.id),
      // Dove l'altezza è poca sta in testata: ciò che chiede viene prima.
      if (widget.asks && s.asks && !_low(context)) LaterPill(session: s),
      if (widget.asks && s.canLeave) LeavePill(session: s),
      if (warning != null)
        AutonomyNote(warning, key: const Key('detail.autonomy')),
      if (s.reopenToSee && (sent != null || s.canReply))
        AutonomyNote(
          l10n.reopenToSee,
          key: const Key('detail.reopen'),
          icon: Icons.info_outline_rounded,
        ),
    ];
    if (parts.isEmpty) parts.add(Text(s.taskLabel(l10n), style: body));
    final chips = <Widget>[
      if (s.canStop && !_stopsBelow(context, s))
        _Chip(
          key: const Key('detail.stop'),
          label: l10n.actionInterrupt,
          icon: Icons.stop_rounded,
          ink: colors.stError,
          target: s.id,
          // Il lavoro muove la pagina di continuo: fermarlo deve riuscire.
          asksFirst: true,
          onTap: () => unawaited(notifier.stop(s.id)),
        ),
      if (replyText != null && s.status != Status.working && !_desk)
        _CopyChip(replyText, key: const Key('agent.copy')),
      if (!_desk && replyText != null && s.request == null && s.questions.isEmpty &&
          s.status != Status.working &&
          explainStartUnavailable(
                ref.watch(totumProvider.select((st) => st.grants)),
              ) ==
              null)
        _Chip(
          key: const Key('detail.pass'),
          quiet: true,
          label: l10n.passOn,
          icon: Icons.shortcut_rounded,
          target: s.id,
          onTap: () => notifier.passOn(s, replyText),
        ),
    ];
    final autonomy = s.status == Status.offline ? null : s.autonomy;
    if (autonomy != null &&
        !unreadable &&
        !autonomy.isUnknown &&
        (autonomy.lowered || autonomy.uncertain)) {
      parts.add(
        AutonomyNote(
          autonomy.lowered ? l10n.modeLowered(agent) : l10n.modeUncertain,
          key: const Key('detail.mode.lowered'),
          icon: Icons.info_outline_rounded,
        ),
      );
    }
    // Claude l'ha rifiutata: la chat continua, e lo si dice (AD-131).
    if (s.linked == false && s.passage == null) {
      parts.add(
        AutonomyNote(
          l10n.linkRefused(agent),
          key: const Key('detail.link.refused'),
          icon: Icons.info_outline_rounded,
        ),
      );
    }
    if (chips.isNotEmpty) {
      parts.add(Wrap(spacing: 8, runSpacing: 8, children: chips));
    }
    return parts;
  }
}

/// Ciò che l'agente propone per dopo (AD-095). Nessuna richiesta vi è legata:
/// una scelta diventa un messaggio, e dove non può non è un tasto.
class _NextStep extends ConsumerWidget {
  const _NextStep({required this.session, required this.step});

  final Session session;
  final SessionQuestion step;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.totum;
    final s = session;
    // Mandata come suggerimento una scelta non varrebbe.
    final picks =
        s.canReply &&
        s.suggestion == null &&
        (s.textUse == TextUse.instruct || s.textUse == TextUse.takeOver);
    TextStyle small(Color color, [FontWeight? weight]) => TotumFonts.sans(
      fontSize: context.type.small,
      height: 1.4,
      fontWeight: weight ?? FontWeight.w400,
      color: color,
    );
    return Column(
      key: const Key('detail.next-step'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Text(
          l10n.nextStepTitle(sessionAgentName(s)),
          style: small(colors.foreground, FontWeight.w600),
        ),
        QuestionView(
          question: step,
          target: '${s.id}/${step.text}',
          onChoose: picks
              ? (option) => ref
                    .read(totumProvider.notifier)
                    .pickNextStep(s.id, step.options[option].label)
              : null,
        ),
        if (step.options.isNotEmpty)
          Text(
            picks ? l10n.nextStepPick : l10n.nextStepElsewhere,
            style: small(colors.mutedForeground),
          ),
      ],
    );
  }
}

/// Vero se il comando è arrivato a chi doveva: non c'è altro da sapere.
bool _wentWell(CommandNotice notice) =>
    notice.state == CommandState.succeeded ||
    notice.state == CommandState.outcomeUnknown && !notice.isUncertain;

bool _asking(Session s) =>
    s.request != null ||
    s.questions.isNotEmpty ||
    s.status == Status.approval;

/// Ciò che l'agente chiede adesso, con i tasti per rispondere: un permesso o
/// le sue domande.
class WorkAsks extends ConsumerWidget {
  const WorkAsks({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = _watchSession(ref, id);
    if (s == null || !_asking(s)) return const SizedBox.shrink();
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: 13,
      children: [
        if (s.request != null)
          _PermissionCard(session: s, request: s.request!)
        else if (s.status == Status.approval)
          PermissionElsewhere(session: s, agentName: sessionAgentName(s)),
        for (final (index, question) in s.questions.indexed)
          _question(context, ref, s, index, question),
        if (s.questions.isNotEmpty && !s.canReply)
          Text(
            s.replyUnavailableReason?.text(l10n) ?? l10n.answerOnComputer,
            style: TotumFonts.sans(
              fontSize: context.type.small,
              height: 1.4,
              color: context.totum.mutedForeground,
            ),
          ),
      ],
    );
  }

  Widget _question(
    BuildContext context,
    WidgetRef ref,
    Session s,
    int index,
    SessionQuestion question,
  ) {
    if (!s.canReply || s.textUse != TextUse.answer) {
      return QuestionView(question: question);
    }
    final notifier = ref.read(totumProvider.notifier);
    final (drafts, choices) = ref.watch(
      totumProvider.select((st) => (st.drafts, st.choices)),
    );
    final key = s.answerKey(index);
    final single = !(question.multiSelect ?? false);
    final direct = answersAtOnce(s);
    final requestId = s.questionRequestId;
    return QuestionView(
      question: question,
      index: index,
      target: '${s.id}/$requestId',
      // Dove vale una risposta sola, quella scritta è la risposta.
      chosen: single && (drafts[key] ?? '').trim().isNotEmpty
          ? const <int>{}
          : choices[key] ?? const <int>{},
      onChoose: (option) {
        notifier.chooseOption(s.id, index, option);
        if (direct) {
          unawaited(notifier.answer(s.id, requestId: requestId));
        }
      },
      written: question.freeAnswer && !direct
          ? DraftField(
              key: Key('question.$index.text'),
              text: drafts[key] ?? '',
              hint: context.l10n.answerOther,
              onChanged: (value) => notifier.updateDraft(key, value),
            )
          : null,
    );
  }
}

class _WorkHeader extends ConsumerWidget {
  const _WorkHeader({required this.session});

  final Session session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.totum;
    final type = context.type;
    final l10n = context.l10n;
    final s = session;
    if (Desk.of(context)) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
        child: Row(
          spacing: 12,
          children: [
            AgentLogo(agent: s.agent, name: s.sessionName, size: 28),
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  s.headline(l10n),
                  key: const Key('detail.title'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TotumFonts.sans(
                    fontSize: type.small + 1,
                    height: 1.3,
                    fontWeight: FontWeight.w500,
                    color: colors.mutedForeground,
                  ),
                ),
              ),
            ),
            SessionDot(
              key: const Key('detail.status'),
              session: s,
              fontSize: 28,
              lineHeight: 1.2,
            ),
            if (s.asks)
              LaterKey(
                key: const Key('detail.later'),
                session: s,
                target: s.id,
              ),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 6, 4, 6),
      child: Row(
        children: [
          Semantics(
            button: true,
            label: l10n.semanticCloseDetails,
            onTap: ref.read(totumProvider.notifier).closeSheet,
            excludeSemantics: true,
            child: InkResponse(
              key: const Key('detail.back'),
              onTap: ref.read(totumProvider.notifier).closeSheet,
              child: SizedBox(
                width: 48,
                height: 48,
                child: Icon(
                  Icons.arrow_back_rounded,
                  size: 24,
                  color: colors.foreground,
                ),
              ),
            ),
          ),
          AgentLogo(agent: s.agent, name: s.sessionName, size: 26),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.headline(l10n),
                  key: const Key('detail.title'),
                  // Tutto intero sta nei dettagli.
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TotumFonts.sans(
                    fontSize: type.body,
                    height: 1.25,
                    fontWeight: FontWeight.w600,
                    color: colors.foreground,
                  ),
                ),
                Text(
                  // Quanto fa senza chiedere si legge sempre, e sempre qui.
                  <String>[
                    sessionAgentName(s),
                    ?modeBrief(l10n, s),
                  ].join(' · '),
                  key: const Key('detail.agent'),
                  // Con i caratteri grandi la modalità va a capo, e si legge.
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TotumFonts.sans(
                    fontSize: type.small,
                    height: 1.35,
                    color: colors.mutedForeground,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          SessionDot(
            key: const Key('detail.status'),
            session: s,
            fontSize: type.title,
            lineHeight: 1.25,
          ),
          if (s.asks && _low(context)) ...[
            const SizedBox(width: 8),
            LaterKey(
              key: const Key('detail.later'),
              session: s,
              target: s.id,
            ),
          ],
          PageKey(
            key: const Key('detail.tab.info'),
            semanticLabel: l10n.actionDetails,
            icon: Icons.info_outline_rounded,
            iconSize: 22,
            color: Colors.transparent,
            ink: colors.mutedForeground,
            width: 48,
            target: s.id,
            onTap: () => ref.read(totumProvider.notifier).showInfo(s.id),
          ),
        ],
      ),
    );
  }
}

/// La pagina copre l'elenco e il suo avviso: se il computer non è in linea lo
/// dice qui, perché ciò che si legge può essere vecchio.
class _WorkConnection extends ConsumerWidget {
  const _WorkConnection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(totumProvider);
    final colors = context.totum;
    final connection = describeConnection(
      context.l10n,
      state: state.connectionState,
      hubMissing: state.hubMissing,
      identityLost: state.identityLost,
      hasSessions: state.sessions.isNotEmpty,
      hubName: state.hubName,
      vpnKnown: state.vpnKnown,
      away: state.away,
      asleepSinceMs: state.asleepSinceMs,
    );
    final rest = restNotice(context.l10n, state);
    if (connection.face == ConnectionFace.live && rest == null) {
      return const SizedBox.shrink();
    }
    return Semantics(
      liveRegion: true,
      child: Container(
        key: const Key('detail.connection'),
        width: double.infinity,
        color: colors.secondary,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Text(
          rest ?? connection.title ?? connection.label,
          style: TotumFonts.sans(
            fontSize: context.type.small,
            color: colors.foreground,
          ),
        ),
      ),
    );
  }
}

/// La sessione che si leggeva non c'è più: chiusa, o Totum è ripartito e la
/// ritrova con un'altra riga.
class _MissingWork extends ConsumerWidget {
  const _MissingWork();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Center(
      key: const Key('detail.missing'),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.sessionMissing,
              textAlign: TextAlign.center,
              style: TotumFonts.sans(
                fontSize: context.type.body,
                height: 1.4,
                color: context.totum.foreground,
              ),
            ),
            const SizedBox(height: 20),
            PageKey(
              key: const Key('detail.missing.close'),
              label: l10n.backToList,
              minHeight: 56,
              onTap: ref.read(totumProvider.notifier).closeSheet,
            ),
          ],
        ),
      ),
    );
  }
}

/// Ciò che la persona ha mandato da questo telefono.
/// Un messaggio della conversazione, di chiunque sia.
class SpokenView extends StatelessWidget {
  const SpokenView(this.message, {super.key});

  final SpokenMessage message;

  @override
  Widget build(BuildContext context) {
    final cut = !message.truncated
        ? null
        : Text(
            context.l10n.fullMessageMissing,
            style: TotumFonts.sans(
              fontSize: context.type.small,
              height: 1.4,
              color: context.totum.mutedForeground,
            ),
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        if (message.from == Speaker.person)
          _MyText(message.text, selectable: true)
        else
          SelectionArea(child: MarkdownView(message.text)),
        ?cut,
      ],
    );
  }
}

/// Che cosa c'è sopra il primo messaggio letto: altri che arrivano, o perché
/// non si leggono.
class _TalkTop extends ConsumerWidget {
  const _TalkTop._(this.talk);

  static _TalkTop? of(Conversation talk) =>
      talk.before != null || talk.failed || talk.partial
      ? _TalkTop._(talk)
      : null;

  final Conversation talk;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.totum;
    final l10n = context.l10n;
    final small = TotumFonts.sans(
      fontSize: context.type.small,
      height: 1.4,
      color: colors.mutedForeground,
    );
    return Padding(
      key: const Key('detail.earlier'),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: talk.failed
          ? Column(
              children: [
                Text(
                  l10n.conversationMissing,
                  textAlign: TextAlign.center,
                  style: small,
                ),
                TextButton(
                  key: const Key('detail.earlier.retry'),
                  onPressed: ref.read(totumProvider.notifier).readEarlier,
                  child: Text(
                    l10n.actionRetry,
                    style: small.copyWith(
                      color: colors.accentInk,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            )
          : Text(
              talk.before != null
                  ? l10n.conversationLoading
                  : l10n.conversationPartial,
              textAlign: TextAlign.center,
              style: small,
            ),
    );
  }
}

class _MyText extends StatelessWidget {
  const _MyText(this.text, {this.selectable = false});

  final String text;
  final bool selectable;

  Widget _maybeSelectable(Widget child) =>
      selectable ? SelectionArea(child: child) : child;

  @override
  Widget build(BuildContext context) {
    final colors = context.totum;
    return Align(
      alignment: Alignment.centerRight,
      child: Semantics(
        label: context.l10n.timelineYou,
        child: Container(
          key: const Key('detail.mine'),
          constraints: BoxConstraints(
            maxWidth: Desk.of(context) ? 400 : 280,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: colors.secondary,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
              bottomLeft: Radius.circular(20),
              bottomRight: Radius.circular(5),
            ),
          ),
          child: _maybeSelectable(
            Text(
              text,
              style: TotumFonts.sans(
                fontSize: context.type.reading,
                height: 1.47,
                color: colors.foreground,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Un messaggio che attende su questo telefono (AD-107): che cosa dice, quando
/// parte, e come annullarlo.
class _Waiting extends ConsumerWidget {
  const _Waiting(this.entry, {super.key, required this.session});

  final QueuedText entry;
  final Session session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.totum;
    final l10n = context.l10n;
    final computer = session.device;
    final sent = entry.triedUntilMs != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: 6,
      children: [
        Opacity(opacity: 0.7, child: _MyText(entry.text)),
        Semantics(
          liveRegion: true,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 6,
            children: [
              Icon(
                Icons.schedule_rounded,
                size: 18,
                color: colors.mutedForeground,
              ),
              Flexible(
                child: Text(
                  sent
                      ? l10n.outboxUnsure(computer)
                      : session.waitsForComputer
                      ? l10n.outboxAsleep(computer)
                      : l10n.outboxNext(sessionAgentName(session)),
                  key: const Key('detail.outbox'),
                  style: TotumFonts.sans(
                    fontSize: context.type.small,
                    height: 1.4,
                    color: colors.mutedForeground,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (!sent)
          _Chip(
            key: const Key('detail.outbox.cancel'),
            label: l10n.queuedWithdraw,
            icon: Icons.undo_rounded,
            target: entry.commandId,
            onTap: () => ref
                .read(totumProvider.notifier)
                .cancelQueued(entry.commandId),
          ),
      ],
    );
  }
}

/// Che ne è del messaggio mandato mentre l'agente lavorava (AD-092).
class _QueuedNote extends ConsumerWidget {
  const _QueuedNote({required this.session});

  final Session session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.totum;
    final l10n = context.l10n;
    final waiting = session.queued == QueuedInstruction.waiting;
    final ink = waiting ? colors.mutedForeground : colors.stError;
    final note = Semantics(
      liveRegion: true,
      child: Row(
        key: const Key('detail.queued'),
        mainAxisAlignment: waiting
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Icon(
            waiting ? Icons.schedule_rounded : Icons.error_outline_rounded,
            size: 20,
            color: ink,
          ),
          Flexible(
            child: Text(
              waiting
                  ? queuedText(
                      l10n,
                      sessionAgentName(session),
                      session.queuedFor,
                      session.passage,
                    )
                  : session.passage == null
                  ? l10n.queuedLost
                  : l10n.passageLost,
              style: TotumFonts.sans(
                fontSize: context.type.small,
                height: 1.4,
                color: ink,
              ),
            ),
          ),
        ],
      ),
    );
    // Il testo che non è partito si riprende da qui.
    final lost =
        !waiting &&
        ref.watch(totumProvider.select((st) => st.sent[session.id])) != null;
    if (lost) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          note,
          _Chip(
            key: const Key('detail.recover'),
            label: l10n.queuedTakeBack,
            icon: Icons.undo_rounded,
            target: session.id,
            onTap: () =>
                ref.read(totumProvider.notifier).recoverLost(session.id),
          ),
        ],
      );
    }
    if (!waiting || !session.canWithdraw) return note;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: 6,
      children: [
        note,
        _Chip(
          key: const Key('detail.withdraw'),
          label: l10n.queuedWithdraw,
          icon: Icons.undo_rounded,
          target: session.id,
          onTap: () => unawaited(
            ref.read(totumProvider.notifier).withdraw(session.id),
          ),
        ),
      ],
    );
  }
}

class _Working extends StatelessWidget {
  const _Working({
    required this.session,
    required this.activity,
    required this.detail,
  });

  final Session session;

  final String? activity;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final colors = context.totum;
    final type = context.type;
    if (Desk.of(context)) {
      final since = session.activity?.startedAtUnixMs;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          Text(
            activity ?? session.taskLabel(context.l10n),
            key: const Key('detail.working'),
            style: TotumFonts.sans(
              fontSize: 34,
              height: 1.2,
              letterSpacing: -0.7,
              fontWeight: FontWeight.w600,
              color: colors.foreground,
            ),
          ),
          if (since != null)
            Consumer(
              builder: (context, ref, _) => Tick(
                builder: (context, _) {
                  final now = ref.read(commandClockProvider)();
                  if (now - since < 60000) return const SizedBox.shrink();
                  return Text(
                    relativeTime(context.l10n, now, since),
                    key: const Key('detail.since'),
                    style: TotumFonts.sans(
                      fontSize: type.small,
                      height: 1.3,
                      color: colors.mutedForeground,
                    ),
                  );
                },
              ),
            ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 9,
          children: [
            SessionDot(
              key: const Key('detail.working'),
              session: session,
              fontSize: type.small,
              lineHeight: 1.4,
            ),
            // Che cosa sta facendo; che lavora lo dice già il pallino.
            if (activity case final activity?)
              Flexible(
                child: Text(
                  activity,
                  style: TotumFonts.sans(
                    fontSize: type.small,
                    height: 1.4,
                    color: colors.mutedForeground,
                  ),
                ),
              ),
          ],
        ),
        if (detail case final detail?)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              detail,
              style: TotumFonts.mono(
                fontSize: type.small,
                color: colors.mutedForeground,
              ),
            ),
          ),
      ],
    );
  }
}

/// Un permesso: il comando com'è, quanto è rischioso, e la decisione.
class _PermissionCard extends ConsumerWidget {
  const _PermissionCard({required this.session, required this.request});

  final Session session;
  final AgentRequest request;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.totum;
    final l10n = context.l10n;
    final notifier = ref.read(totumProvider.notifier);
    final s = session;
    final id = request.requestId;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        if (request.kind == RequestKind.approval)
          Text(
            l10n.wantsPermission,
            style: TotumFonts.sans(
              fontSize: context.type.body,
              fontWeight: FontWeight.w600,
              color: colors.foreground,
            ),
          ),
        RequestDetailCard(session: s, request: request),
        if (s.canApprove && !request.approvable)
          Text(
            l10n.onlyRefuse,
            key: const Key('detail.onlyRefuse'),
            style: TotumFonts.sans(
              fontSize: context.type.body,
              height: 1.4,
              color: colors.foreground,
            ),
          ),
        if (request.kind == RequestKind.approval && s.canApprove)
          Row(
            spacing: 8,
            children: [
              Expanded(
                flex: 2,
                child: PageKey(
                  key: const Key('detail.reject'),
                  label: l10n.actionReject,
                  minHeight: 52,
                  target: '${s.id}/$id',
                  onTap: () => unawaited(
                    notifier.decide(s.id, 'reject', requestId: id),
                  ),
                ),
              ),
              if (request.approvable)
                Expanded(
                flex: 3,
                child: PageKey(
                  key: Key(
                    request.saysAll ? 'detail.approve' : 'detail.read',
                  ),
                  label: request.saysAll
                      ? l10n.actionApprove
                      : l10n.readWhole,
                  minHeight: 52,
                  accent: true,
                  target: '${s.id}/$id',
                  onTap: () => unawaited(
                    notifier.decide(s.id, 'approve', requestId: id),
                  ),
                ),
              ),
            ],
          ),
        if (s.canApprove &&
            request.approvable &&
            s.lasting?.requestId == id)
          PageKey(
            key: const Key('detail.always'),
            label: l10n.alwaysAllow,
            target: '${s.id}/$id',
            onTap: () => unawaited(
              notifier.decide(s.id, 'approveAlways', requestId: id),
            ),
          ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
    this.ink,
    this.target = '',
    this.asksFirst = false,
    this.quiet = false,
  });

  /// Serve di rado: un'icona e una parola, senza contorno.
  final bool quiet;
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final Color? ink;
  final Object target;
  final bool asksFirst;

  @override
  Widget build(BuildContext context) => PageKey(
    asksFirst: asksFirst,
    label: label,
    icon: icon,
    iconSize: 20,
    target: target,
    color: Colors.transparent,
    border: quiet ? null : context.totum.border,
    ink: ink ?? (quiet ? context.totum.mutedForeground : null),
    inset: quiet ? 0 : 14,
    radius: 22,
    minHeight: 44,
    weight: FontWeight.w500,
    onTap: onTap,
  );
}

class _CopyChip extends StatefulWidget {
  const _CopyChip(this.text, {super.key});

  final String text;

  @override
  State<_CopyChip> createState() => _CopyChipState();
}

class _CopyChipState extends State<_CopyChip> {
  bool _copied = false;

  @override
  void didUpdateWidget(covariant _CopyChip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) _copied = false;
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.text));
    if (mounted) setState(() => _copied = true);
  }

  @override
  Widget build(BuildContext context) => _Chip(
    quiet: true,
    label: _copied ? context.l10n.copied : context.l10n.actionCopy,
    icon: _copied ? Icons.check_rounded : Icons.copy_rounded,
    onTap: () => unawaited(_copy()),
  );
}

/// Che cosa c'è in fondo a un lavoro.
enum _Bar { sendAll, field, none, held }

_Bar _barOf(Session s) {
  final answering = s.canReply && s.textUse == TextUse.answer;
  if (answering && !answersAtOnce(s)) return _Bar.sendAll;
  if (s.canReply && (!answering || s.questions.single.freeAnswer)) {
    return _Bar.field;
  }
  // Si risponde toccando, o decidendo: il perché, se manca, sta lì.
  if (answering || needsYou(s.status) && s.status != Status.error) {
    return _Bar.none;
  }
  return _Bar.held;
}

/// Vero se «Ferma» sta nel riquadro in fondo, sempre sotto il dito, e non fra
/// ciò che scorre.
bool _stopsBelow(BuildContext context, Session s) =>
    !Desk.of(context) &&
    switch (_barOf(s)) {
      _Bar.field || _Bar.held => true,
      _Bar.sendAll || _Bar.none => false,
    };

/// Dove si scrive o si detta: un riquadro solo. Chiuso è una riga; quando si
/// scrive o si parla si apre, e dentro ci sono la modalità e i tasti, sopra
/// che ne sarà del messaggio. Se da qui non si può scrivere dice perché.
class WorkComposer extends ConsumerStatefulWidget {
  const WorkComposer({super.key, required this.id, this.tight = false});

  final String id;

  /// Poco spazio in altezza: il riquadro resta una riga anche scrivendo.
  final bool tight;

  @override
  ConsumerState<WorkComposer> createState() => _WorkComposerState();
}

class _WorkComposerState extends ConsumerState<WorkComposer>
    with WidgetsBindingObserver {
  bool _incomplete = false;
  final FocusNode _focus = FocusNode();
  bool _keyboard = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _focus.addListener(_focusChanged);
  }

  void _focusChanged() => setState(() {});

  /// Android chiude la tastiera con «indietro» e lascia il campo attivo: il
  /// riquadro resterebbe aperto senza che nessuno scriva.
  @override
  void didChangeMetrics() {
    if (!mounted) return;
    final shown = View.of(context).viewInsets.bottom > 0;
    if (_keyboard && !shown) _focus.unfocus();
    _keyboard = shown;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = _watchSession(ref, widget.id);
    if (s == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final bar = _barOf(s);
    // Da lontano si risponde a voce: qui restano solo le risposte da mandare
    // insieme.
    if (Desk.of(context)) {
      return bar == _Bar.sendAll
          ? Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
              child: _sendAll(s),
            )
          : const SizedBox.shrink();
    }

    // Con pochissimo spazio sopra la tastiera resta soltanto ciò che si scrive.
    final mode = showsMode(s) && !ShortKeyboard.of(context);
    final target = replyTargetOf(s);
    final writing =
        bar == _Bar.field &&
        (_focus.hasFocus ||
            ref.watch(
              totumProvider.select(
                (st) => (st.drafts[target.draftKey] ?? '').trim().isNotEmpty,
              ),
            ) ||
            ref.watch(
              dictationProvider.select(
                (it) => it.target == target && it.phase != DictationPhase.idle,
              ),
            ));
    final child = switch (bar) {
      _Bar.sendAll => _sendAll(s),
      _Bar.field => DictationGuard(
        child: _field(
          s,
          answering: s.textUse == TextUse.answer,
          writing: writing,
          open: writing && !widget.tight && !_low(context),
          mode: mode,
        ),
      ),
      _Bar.none => null,
      // Ha la forma del campo, e sta dov'era: qui sotto nulla salta.
      _Bar.held => _Held(
        s.queued == QueuedInstruction.waiting
            ? l10n.queuedHeld
            : s.replyUnavailableReason?.text(l10n) ?? l10n.agentNotAwaitingReply,
        session: s,
        mode: mode,
      ),
    };
    final inset = MediaQuery.paddingOf(context).bottom;
    final tight = widget.tight || _low(context);
    // Che ne sarà del messaggio si dice a chi sta per scriverlo.
    final above = writing ? _above(context, ref, s, tight: tight) : null;
    // Senza riquadro la modalità non ha altro posto, se la si può cambiare.
    final line =
        mode &&
        s.canSetAutonomy &&
        (bar == _Bar.none || bar == _Bar.sendAll);
    final note = mode ? _modeNote(context, s) : null;
    if (child == null && !line && note == null) return SizedBox(height: inset);
    return Container(
      padding: EdgeInsets.fromLTRB(16, 8, 16, inset + (tight ? 8 : 16)),
      alignment: Alignment.center,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          // Ciò che arriva o se ne va sta sopra: il campo resta dov'è.
          children: [
            if (above != null)
              Padding(
                key: const ValueKey('above'),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: above,
              ),
            if (note != null)
              Semantics(
                key: const ValueKey('mode.unreadable'),
                liveRegion: true,
                child: AutonomyNote(
                  note,
                  key: const Key('detail.mode.unreadable'),
                  icon: Icons.info_outline_rounded,
                ),
              ),
            if (line) ModeLine(session: s, key: const ValueKey('mode')),
            if (child != null)
              KeyedSubtree(key: const ValueKey('composer'), child: child),
          ],
        ),
      ),
    );
  }

  /// Più domande, o più risposte insieme: si mandano quando ci sono tutte.
  Widget _sendAll(Session s) {
    final l10n = context.l10n;
    final state = ref.watch(totumProvider);
    final missing = answersOf(state, s).contains(null);
    final requestId = s.questionRequestId;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (missing && _incomplete)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
            child: Semantics(
              liveRegion: true,
              child: Text(
                l10n.answerAllFirst,
                style: TotumFonts.sans(
                  fontSize: context.type.small,
                  color: context.totum.foreground,
                ),
              ),
            ),
          ),
        PageKey(
          key: const Key('detail.send'),
          label: l10n.actionSend,
          icon: Icons.arrow_upward_rounded,
          accent: !missing,
          minHeight: 56,
          radius: 28,
          target: '${s.id}/$requestId',
          onTap: missing
              ? () => setState(() => _incomplete = true)
              : () => unawaited(
                  ref
                      .read(totumProvider.notifier)
                      .answer(s.id, requestId: requestId),
                ),
        ),
      ],
    );
  }

  /// [open]: il riquadro ha una riga sotto il testo, con i tasti.
  Widget _field(
    Session s, {
    required bool answering,
    required bool writing,
    required bool open,
    required bool mode,
  }) {
    final l10n = context.l10n;
    final colors = context.totum;
    final notifier = ref.read(totumProvider.notifier);
    final voice = ref.read(dictationProvider.notifier);
    final dictation = ref.watch(dictationProvider);
    final target = replyTargetOf(s);
    final mine = dictation.target == target;
    if (dictation.target != null && !mine) {
      // Intanto è cambiato a che cosa si risponde: quel testo non è per
      // questo.
      WidgetsBinding.instance.addPostFrameCallback((_) => voice.end());
    }
    final phase = mine ? dictation.phase : DictationPhase.idle;
    final hearing =
        phase == DictationPhase.listening || phase == DictationPhase.preparing;
    final draft = ref.watch(
      totumProvider.select((st) => st.drafts[target.draftKey] ?? ''),
    );
    final agent = sessionAgentName(s);
    final inputId = s.awaiting.isEmpty ? null : s.awaiting.last.requestId;
    final passes = s.textUse == TextUse.takeOver;
    final sends = !hearing && draft.trim().isNotEmpty;
    final trouble = mine ? _troubleOf(dictation) : null;
    final picksMode = mode && s.canSetAutonomy;
    final keys = <Widget>[
      // Mentre si parla il quadrato ferma il microfono, e nient'altro.
      if (s.canStop && !hearing) _StopKey(s),
      PageKey(
        key: const Key('detail.mic'),
        semanticLabel: hearing
            ? l10n.semanticEndListening
            : l10n.semanticDictateReply,
        icon: hearing ? Icons.stop_rounded : Icons.mic_none_rounded,
        accent: !hearing && !sends,
        color: hearing ? colors.stError : null,
        ink: hearing ? colors.card : null,
        width: 48,
        face: 36,
        iconSize: 22,
        target: '${s.id}/$hearing',
        onTap: () {
          notifier.buzz();
          unawaited(hearing ? voice.stopListening() : voice.dictate(target));
        },
      ),
      // Scrivendo i tasti sono sempre due: alla prima lettera cambia soltanto
      // quale porta il colore.
      if (writing)
        PageKey(
          key: const Key('detail.send'),
          // Può chiudere una chat sul computer: lo dice la riga sopra, e il
          // lettore di schermo dal tasto.
          semanticLabel: passes
              ? passageVerb(l10n, s.passage)
              : l10n.semanticSendReply,
          icon: Icons.arrow_upward_rounded,
          accent: sends,
          // Finché non c'è nulla da mandare non è un tasto da premere.
          color: sends ? null : Colors.transparent,
          ink: sends ? null : colors.mutedForeground,
          width: 48,
          face: 36,
          iconSize: 22,
          target:
              '${s.id}/${s.questionRequestId}/$inputId/${s.textUse}'
              '/${s.passage}/$sends',
          onTap: !sends ? null : () => _send(notifier, s, draft),
        ),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (trouble != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: VoiceTrouble(
              message: trouble,
              settings: dictation.settingsCanHelp,
              settingsFailed: dictation.settingsFailed,
            ),
          ),
        if (hearing)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: DictationPrivacyLine(onDevice: dictation.onDevice),
          ),
        _ComposerBox(
          color: hearing
              ? colors.stError
              : _focus.hasFocus
              ? colors.ring
              : null,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (picksMode && !open) ModeIcon(session: s),
                  // La chiave tiene lo stesso campo, aperto o chiuso.
                  Expanded(
                    key: const ValueKey('field'),
                    child: Padding(
                      padding: EdgeInsets.only(
                        left: picksMode && !open ? 0 : 12,
                        right: open ? 12 : 0,
                      ),
                      child: DraftField(
                        key: const Key('detail.reply'),
                        bare: true,
                        focusNode: _focus,
                        text: draft,
                        listening: hearing,
                        hint: hearing
                            ? (phase == DictationPhase.preparing
                                  ? l10n.voicePreparingMicrophone
                                  : l10n.voiceListeningPrompt)
                            // A chi, lo dice la testata.
                            : s.textUse == TextUse.instruct &&
                                  s.suggestion != null
                            ? l10n.suggestToAgent(agent)
                            : l10n.actionReply,
                        maxLines: _low(context) || widget.tight ? 3 : 6,
                        onTouch: () {
                          if (mine) voice.typed();
                        },
                        onChanged: (value) {
                          if (mine) voice.typed();
                          notifier.updateDraft(target.draftKey, value);
                        },
                      ),
                    ),
                  ),
                  if (!open) ...keys,
                ],
              ),
              if (open)
                Row(
                  children: [
                    Expanded(
                      child: mode
                          ? Padding(
                              padding: EdgeInsets.only(
                                left: s.canSetAutonomy ? 0 : 12,
                              ),
                              child: ModeLine(session: s, brief: true),
                            )
                          : const SizedBox.shrink(),
                    ),
                    ...keys,
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Il riquadro in fondo a un lavoro. Il bordo si disegna sopra: cambiando non
/// sposta ciò che contiene.
class _ComposerBox extends StatelessWidget {
  const _ComposerBox({super.key, this.color, required this.child});

  /// Il bordo di quando si scrive o si parla.
  final Color? color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.totum;
    final radius = BorderRadius.circular(28);
    return DecoratedBox(
      decoration: BoxDecoration(color: colors.card, borderRadius: radius),
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: radius,
          border: Border.all(
            color: color ?? colors.input,
            width: color == null ? 1 : 2,
          ),
        ),
        child: Padding(padding: const EdgeInsets.all(4), child: child),
      ),
    );
  }
}

/// Ferma l'agente. Chiede conferma.
class _StopKey extends ConsumerWidget {
  const _StopKey(this.session);

  final Session session;

  @override
  Widget build(BuildContext context, WidgetRef ref) => PageKey(
    key: const Key('detail.stop'),
    semanticLabel: context.l10n.actionInterrupt,
    icon: Icons.stop_rounded,
    ink: context.totum.stError,
    width: 48,
    face: 36,
    iconSize: 22,
    target: session.id,
    // Il lavoro muove la pagina di continuo: fermarlo deve riuscire.
    asksFirst: true,
    onTap: () =>
        unawaited(ref.read(totumProvider.notifier).stop(session.id)),
  );
}

/// Il computer non riconosce la modalità: lo dice prima di scrivere, e dopo
/// un messaggio che per questo non è partito.
String? _modeNote(BuildContext context, Session s) {
  final l10n = context.l10n;
  if (s.lastCommandNotice case final notice? when notice.modeUnreadable) {
    return '${notice.message.title(l10n)} ${notice.message.action!(l10n)}';
  }
  final autonomy = s.autonomy;
  // Aperta sul computer, una chat di Codex riceve lì il messaggio, con la
  // modalità che ha lì; le altre passano in Totum con la loro.
  final stays = s.passage != null && s.agent == AgentId.codex;
  final full =
      s.passage != null && !stays && autonomy?.now == Autonomy.everything;
  if (!full && !(autonomy?.isUnknown ?? false)) return null;
  if (stays) return l10n.modeUnreadable;
  final what = full
      ? l10n.modeFullAccess(sessionAgentName(s))
      : l10n.modeUnreadable;
  return '$what '
      '${s.canSetAutonomy ? l10n.modeUnreadableChoose : l10n.modeUnreadableElsewhere}';
}

/// Prima di scrivere in una chat aperta sul computer: che cosa le succede, o
/// come lo leggerà l'agente.
///
/// Con poco posto ([tight]) ciò che conta di più sta accanto al campo: il
/// resto si legge scorrendo.
Widget? _above(
  BuildContext context,
  WidgetRef ref,
  Session s, {
  bool tight = false,
}) {
  if (!s.canReply) return null;
  // Con questa modalità non passerebbe: si dice soltanto quello.
  if (s.textUse == TextUse.takeOver &&
      s.agent != AgentId.codex &&
      _modeNote(context, s) != null) {
    return null;
  }
  final l10n = context.l10n;
  final agent = sessionAgentName(s);
  final (key, text) = switch (s.textUse) {
    TextUse.takeOver => (
      const Key('detail.passage'),
      passageText(l10n, s.passage, agent),
    ),
    TextUse.instruct when s.waitsForComputer => (
      const Key('detail.waits'),
      l10n.outboxHint(s.device),
    ),
    TextUse.instruct when s.suggestion != null => (
      const Key('detail.not-consent'),
      l10n.suggestNotConsent(agent),
    ),
    _ => (null, null),
  };
  if (text == null) return null;
  Text line(Key? key, String text) => Text(
    text,
    key: key,
    style: TotumFonts.sans(
      fontSize: context.type.small,
      height: 1.35,
      color: context.totum.foreground,
    ),
  );
  final first =
      s.textUse == TextUse.takeOver &&
      !ref.watch(appSettingsProvider.select((it) => it.passageExplained));
  if (!first) return line(key, text);
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    verticalDirection: tight ? VerticalDirection.up : VerticalDirection.down,
    spacing: 6,
    children: [
      line(key, text),
      line(
        const Key('detail.passage.first'),
        // Prima di mandarla: dove resta (AD-131), o dove non la si troverà
        // più (AD-112).
        s.linked ?? false
            ? l10n.passageStays(agent)
            : '${l10n.passageLeaves(agent)} ${l10n.passageFirstTime}',
      ),
    ],
  );
}

UserMessage? _troubleOf(DictationState dictation) =>
    dictation.failure != null
    ? dictationFailureMessage(dictation.failure!)
    : dictation.blockedBy != null
    ? dictationBlockedMessage(dictation.blockedBy!)
    : null;

void _send(TotumNotifier notifier, Session s, String draft) => unawaited(
  switch (s.textUse) {
    TextUse.answer => notifier.answer(s.id, requestId: s.questionRequestId),
    TextUse.instruct ||
    TextUse.takeOver => notifier.instruct(s.id, draft),
    _ => notifier.reply(
      s.id,
      draft,
      requestId: s.awaiting.isEmpty ? null : s.awaiting.last.requestId,
    ),
  },
);

/// La risposta a voce sullo schermo esterno: ciò che si è detto, in grande, e
/// i tasti per mandarlo. Nulla parte da sé.
class SpokenReply extends ConsumerWidget {
  const SpokenReply({
    super.key,
    required this.session,
    required this.onCancel,
  });

  final Session session;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = session;
    final l10n = context.l10n;
    final colors = context.totum;
    final notifier = ref.read(totumProvider.notifier);
    final voice = ref.read(dictationProvider.notifier);
    final target = replyTargetOf(s);
    final dictation = ref.watch(dictationProvider);
    final mine = dictation.target == target;
    if (dictation.target != null && !mine) {
      // Intanto è cambiato a che cosa si risponde.
      WidgetsBinding.instance.addPostFrameCallback((_) => voice.end());
    }
    final phase = mine ? dictation.phase : DictationPhase.idle;
    final hearing =
        phase == DictationPhase.listening || phase == DictationPhase.preparing;
    final draft = ref
        .watch(totumProvider.select((st) => st.drafts[target.draftKey] ?? ''))
        .trim();
    final sends = !hearing && draft.isNotEmpty;
    final trouble = mine ? _troubleOf(dictation) : null;
    final mode = showsMode(s) ? _modeNote(context, s) : null;
    return DictationGuard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _WorkHeader(session: s),
          Expanded(
            child: SingleChildScrollView(
              // Mentre si parla si vede la fine.
              reverse: hearing,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  if (trouble != null)
                    VoiceTrouble(
                      message: trouble,
                      settings: dictation.settingsCanHelp,
                      settingsFailed: dictation.settingsFailed,
                    ),
                  if (draft.isNotEmpty || hearing)
                    Text(
                      draft.isNotEmpty
                          ? draft
                          : phase == DictationPhase.preparing
                          ? l10n.voicePreparingMicrophone
                          : l10n.voiceListeningPrompt,
                      key: const Key('spoken.text'),
                      style: TotumFonts.sans(
                        fontSize: 30,
                        height: 1.3,
                        letterSpacing: -0.5,
                        fontWeight: FontWeight.w600,
                        color: draft.isEmpty
                            ? colors.mutedForeground
                            : colors.foreground,
                      ),
                    ),
                  if (hearing && !dictation.onDevice)
                    const DictationPrivacyLine(onDevice: false),
                  ?_above(context, ref, s),
                  if (mode != null) ...[
                    AutonomyNote(
                      mode,
                      key: const Key('detail.mode.unreadable'),
                      icon: Icons.info_outline_rounded,
                    ),
                    ModeLine(session: s),
                  ],
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
            child: Row(
              spacing: 10,
              children: [
                Expanded(
                  flex: 3,
                  child: PageKey(
                    key: const Key('spoken.cancel'),
                    label: l10n.actionCancel,
                    oneLine: true,
                    minHeight: 68,
                    radius: 24,
                    onTap: onCancel,
                  ),
                ),
                PageKey(
                  key: const Key('spoken.mic'),
                  semanticLabel: hearing
                      ? l10n.semanticEndListening
                      : l10n.semanticDictateReply,
                  icon: hearing ? Icons.stop_rounded : Icons.mic_none_rounded,
                  color: hearing ? colors.stError : null,
                  ink: hearing ? colors.card : colors.accentInk,
                  width: 68,
                  minHeight: 68,
                  radius: 34,
                  iconSize: 28,
                  target: '${s.id}/$hearing',
                  onTap: () {
                    notifier.buzz();
                    unawaited(
                      hearing ? voice.stopListening() : voice.dictate(target),
                    );
                  },
                ),
                Expanded(
                  flex: 4,
                  child: PageKey(
                    key: const Key('detail.send'),
                    // Può chiudere una chat sul computer: lo dice la riga qui
                    // sopra, e il lettore di schermo dal tasto.
                    label: l10n.actionSend,
                    semanticLabel: s.textUse == TextUse.takeOver
                        ? passageVerb(l10n, s.passage)
                        : l10n.semanticSendReply,
                    oneLine: true,
                    accent: sends,
                    ink: sends ? null : colors.mutedForeground,
                    minHeight: 68,
                    radius: 24,
                    target:
                        '${s.id}/${s.questionRequestId}/'
                        '${s.awaiting.lastOrNull?.requestId}/${s.textUse}'
                        '/${s.passage}/$sends',
                    onTap: !sends
                        ? null
                        : () {
                            voice.end();
                            _send(notifier, s, draft);
                          },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Dove adesso non si scrive: la forma del campo, con il perché.
class _Held extends ConsumerWidget {
  const _Held(this.text, {required this.session, required this.mode});

  final String text;
  final Session session;
  final bool mode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = session;
    // La chat che si continua nell'app del suo agente, se è su questo telefono.
    final product = s.passage == Passage.followed ? s.view?.productId : null;
    final there =
        product != null && ref.watch(otherAppProvider(product)).value == true;
    final picksMode = mode && s.canSetAutonomy;
    return _ComposerBox(
      key: const Key('detail.held'),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          spacing: 4,
          children: [
            if (picksMode) ModeIcon(session: s),
            Expanded(
              child: Padding(
                padding: EdgeInsets.fromLTRB(picksMode ? 0 : 12, 4, 6, 4),
                child: Text(
                  text,
                  key: const Key('detail.wait'),
                  style: TotumFonts.sans(
                    fontSize: context.type.small,
                    height: 1.3,
                    color: context.totum.mutedForeground,
                  ),
                ),
              ),
            ),
            if (there)
              _Chip(
                key: const Key('detail.openApp'),
                label: context.l10n.openOtherApp(agentAppName(product)),
                icon: Icons.open_in_new_rounded,
                target: s.id,
                onTap: () => unawaited(openOtherApp(product)),
              ),
            if (s.canStop) _StopKey(s),
          ],
        ),
      ),
    );
  }
}
