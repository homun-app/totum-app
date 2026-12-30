// La scheda di un lavoro nell'elenco: chi, che cosa, a che punto è, e i tasti
// che da qui funzionano davvero.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/l10n.dart';
import '../logic/session_mapping.dart';
import '../logic/user_messages.dart';
import '../logic/waiting.dart';
import '../models/models.dart';
import '../protocol/protocol_models.dart' show QueuedInstruction;
import '../state/totum_store.dart';
import '../theme/totum_theme.dart';
import 'agent_logo.dart';
import 'connection_states.dart' show Tick;
import 'later.dart';
import 'page_key.dart';
import 'session_texts.dart' show QuestionView;
import 'stable_tap.dart' show StableTap, StableTapArea, listTapSettle;
import 'status_dot.dart';

export 'stable_tap.dart' show tapSettle;

/// Fin qui un comando a rischio basso sta intero nella scheda, e lo si approva
/// da lì. Uno più lungo prima si apre.
const int cardCommandChars = 160;

/// L'avviso che in una scheda conta più di ciò che il lavoro fa: un comando
/// non riuscito, o di cui non si sa l'esito. Se l'agente si vede lavorare,
/// l'esito incerto resta soltanto nella pagina.
CommandNotice? cardNotice(Session session) {
  final notice = session.lastCommandNotice;
  if (notice == null) return null;
  final uncertain = notice.isUncertain && session.status != Status.working;
  return notice.isError || uncertain ? notice : null;
}

/// «Claude Code, 2 min fa, bottega-web»; di un lavoro messo da parte, quando torna.
class WorkStatusLine extends ConsumerWidget {
  const WorkStatusLine(this.session, {super.key, this.showsProject = true});

  final Session session;

  /// Falso sotto il titolo del progetto, che lo dice già.
  final bool showsProject;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final clock = ref.read(commandClockProvider);
    final s = session;
    return Tick(
      builder: (context, _) => Text.rich(
        TextSpan(
          text: s.sessionName,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: context.totum.foreground,
          ),
          children: [
            TextSpan(
              text: ', ${<String>[
          s.setAside == null && !s.left
              ? sessionUpdatedLabel(l10n, s, nowMs: clock())
              : s.displayStatusLabel(l10n, nowMs: clock()),
          // Senza un titolo il progetto è già la riga principale.
          if (showsProject && s.title != null && s.project.isNotEmpty)
            s.project,
        ].join(', ')}',
              style: TextStyle(
                fontWeight: FontWeight.w400,
                color: context.totum.mutedForeground,
              ),
            ),
          ],
        ),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: TotumFonts.sans(
          fontSize: context.type.small,
          height: 1.3,
          color: context.totum.mutedForeground,
        ),
      ),
    );
  }
}

class WorkCard extends ConsumerWidget {
  const WorkCard({super.key, required this.session, this.selected = false, this.showsKeys = true, this.compact = false, this.live = true, this.onPick, this.fills = false, this.desk = false, this.showsProject = true});

  final Session session;

  /// Sul pieghevole socchiuso: è quella che si vede sotto la piega.
  final bool selected;
  final bool showsKeys;

  /// Chi non aspetta la persona: una riga per ciò che fa.
  final bool compact;

  /// Falso se i dati possono essere vecchi: allora non si dice dove decidere.
  final bool live;

  /// Se c'è, il tocco sulla scheda sceglie il lavoro invece di aprirlo.
  final VoidCallback? onPick;

  /// La scheda prende tutta l'altezza che ha: i tasti stanno fermi in fondo e
  /// ciò che si legge scorre sopra di loro.
  final bool fills;

  /// Il display da scrivania: ciò che chiede si legge da lontano, e i tasti
  /// sono più alti.
  final bool desk;

  /// Falso sotto il titolo del progetto, che lo dice già.
  final bool showsProject;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = session;
    // Con il testo grande una riga sola non direbbe che lavoro è.
    final compact =
        this.compact && MediaQuery.textScalerOf(context).scale(10) < 13;
    final colors = context.totum;
    final type = context.type;
    final l10n = context.l10n;
    final notifier = ref.read(totumProvider.notifier);
    final clock = ref.read(commandClockProvider);
    final request = s.request;
    final notice = cardNotice(s);
    final waiting = s.needsPerson && s.status != Status.error;
    final decides =
        s.status == Status.approval && s.canApprove && request != null;
    final oneTap = decides && !request.sensitive;
    // Con un tocco si approva soltanto ciò che si legge per intero.
    final whole = oneTap &&
        request.saysAll &&
        request.command.length <= cardCommandChars;
    // Già risposto da qui: i tasti lasciano il posto a ciò che si è mandato.
    final question = s.status == Status.input && !s.left;
    final sent = s.requestSent && (decides || question);
    // Una domanda con le risposte pronte si chiude dalla scheda.
    final asks = showsKeys && !sent && answersInList(s);
    // Da qui si legge soltanto: dove si risponde.
    final elsewhere = !live || !waiting || !s.asks || decides || s.canReply
        ? null
        : s.status == Status.approval
        ? s.approveUnavailableReason?.text(l10n) ?? l10n.cannotDecideHere
        : s.replyUnavailableReason?.text(l10n) ?? l10n.answerOnComputer;
    final attends = s.queued == QueuedInstruction.waiting && !decides;
    final text =
        notice?.message.title(l10n) ??
        (attends
            ? queuedText(l10n, sessionAgentName(s), s.queuedFor, s.passage)
            : s.mayNeedYou && s.status != Status.error
            ? l10n.mayNeedYou
            : null) ??
        (whole ? request.command : s.taskLabel(l10n));
    final label = l10n.semanticSessionRow(
      sessionAgentName(s),
      s.device,
      s.project,
      s.displayStatusLabel(l10n, nowMs: clock()),
      s.spokenLabel(l10n),
      sessionUpdatedLabel(l10n, s, nowMs: clock()),
    );
    void open() {
      notifier.buzz();
      notifier.setSheet(DetailSheet(s.id));
    }

    final onCard = onPick ?? open;

    final target =
        '${s.id}/${request?.requestId ?? s.questionRequestId}'
        '/${request?.revision}/${request?.actionDigest}';
    // Una domanda lascia il posto alle sue risposte.
    final tall = desk && !asks ? 76.0 : 48.0;
    final buttons = <Widget>[
      if (sent || desk)
        ...const <Widget>[]
      else ...[
        if (decides || question && (s.canReply || s.canLeave))
          LaterKey(
            key: Key('card.later.${s.id}'),
            session: s,
            target: target,
          ),
        if (question && s.canLeave)
          Expanded(
            flex: s.canReply ? 4 : 1,
            child: PageKey(
              key: Key('card.leave.${s.id}'),
              target: target,
              label: l10n.actionLeave,
              inset: 8,
              oneLine: true,
              onTap: () => unawaited(notifier.leave(s.id)),
            ),
          ),
      ],
      if (sent)
        Expanded(
          child: _SentLine(
            key: Key('card.sent.${s.id}'),
            text: s.sentAnswer == null
                ? s.lastCommandNotice?.message.title(l10n) ??
                      l10n.messageCommandSentTitle
                : l10n.answerSent(s.sentAnswer!),
          ),
        )
      else if (decides) ...[
        Expanded(
          flex: 2,
          child: PageKey(
            minHeight: tall,
            radius: desk ? 24 : 14,
            key: Key('card.reject.${s.id}'),
            target: target,
            label: l10n.actionReject,
            oneLine: true,
            onTap: () => unawaited(
              notifier.decide(s.id, 'reject', requestId: request.requestId),
            ),
          ),
        ),
        Expanded(
          flex: 3,
          child: !request.saysAll && request.whole != null
              ? PageKey(
                  minHeight: tall,
                  radius: desk ? 24 : 14,
                  key: Key('card.read.${s.id}'),
                  target: target,
                  label: l10n.readWhole,
                  oneLine: true,
                  accent: true,
                  onTap: () => unawaited(
                    notifier.decide(
                      s.id,
                      'approve',
                      requestId: request.requestId,
                    ),
                  ),
                )
              : !request.saysAll || oneTap && !whole
              ? PageKey(
                  minHeight: tall,
                  radius: desk ? 24 : 14,
                  key: Key('card.read.${s.id}'),
                  target: target,
                  label: l10n.actionOpen,
                  accent: true,
                  onTap: open,
                )
              : PageKey(
                  minHeight: tall,
                  radius: desk ? 24 : 14,
                  key: Key('card.approve.${s.id}'),
                  target: target,
                  label: l10n.actionApprove,
                  oneLine: true,
                  accent: true,
                  onTap: () => unawaited(
                    notifier.decide(
                      s.id,
                      'approve',
                      requestId: request.requestId,
                    ),
                  ),
                ),
        ),
      ] else if (question && s.canReply)
        Expanded(
          flex: s.canLeave ? 3 : 1,
          child: PageKey(
            oneLine: s.canLeave,
            inset: s.canLeave ? 8 : 14,
            minHeight: tall,
            radius: desk ? 24 : 14,
            key: Key('card.reply.${s.id}'),
            target: target,
            label: !asks
                ? l10n.actionReply
                : s.questions.single.freeAnswer
                ? l10n.actionWriteOther
                : l10n.actionOpen,
            accent: !asks,
            onTap: open,
          ),
        ),
    ];

    // Sotto il titolo del progetto un lavoro sta in due righe: il titolo, e da
    // quando chi fa che cosa. Un avviso resta intero.
    final short = compact && !showsProject && notice == null && !attends;
    final body = <Widget>[
          // Una sola etichetta, completa, al posto dei testi: il lettore di
          // schermo non ripete due volte la stessa cosa.
          Semantics(
            button: true,
            selected: selected,
            label: selected ? l10n.semanticSelectedSession(label) : label,
            excludeSemantics: true,
            onTap: onCard,
            child: StableTap(
              inkKey: Key('card.${s.id}'),
              target: s.id,
              onTap: onCard,
              child: Padding(
                padding: EdgeInsets.fromLTRB(14, compact || desk && asks ? 9 : fills && !desk ? 10 : 13, 14, desk && asks ? 5 : compact ? 8 : fills && asks ? 8 : 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AgentLogo(agent: s.agent, name: s.sessionName),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text.rich(
                            TextSpan(
                              children: [
                                // Qui sotto la riga con il nome non c'è.
                                if (desk && s.headline(l10n) != s.sessionName)
                                  TextSpan(
                                    text: '${s.sessionName}  ',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: colors.foreground,
                                    ),
                                  ),
                                TextSpan(text: s.headline(l10n)),
                              ],
                            ),
                            maxLines: compact ? 1 : 2,
                            overflow: TextOverflow.ellipsis,
                            style: TotumFonts.sans(
                              fontSize: type.title,
                              fontWeight: desk || short
                                  ? FontWeight.w500
                                  : FontWeight.w600,
                              height: 1.25,
                              letterSpacing: -0.17,
                              color: desk
                                  ? colors.mutedForeground
                                  : colors.foreground,
                            ),
                          ),
                          if (short) ...[
                            const SizedBox(height: 2),
                            Tick(
                              builder: (context, _) => Text.rich(
                                TextSpan(
                                  text: s.sessionName,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: colors.foreground,
                                  ),
                                  children: [
                                    TextSpan(
                                      text: <String>[
                                        '',
                                        if (s.setAside == null && !s.left)
                                          sessionUpdatedLabel(l10n, s, nowMs: clock())
                                        else
                                          s.displayStatusLabel(l10n, nowMs: clock()),
                                        if (text.isNotEmpty) text,
                                      ].join(' · '),
                                      style: TextStyle(
                                        fontWeight: FontWeight.w400,
                                        color: colors.mutedForeground,
                                      ),
                                    ),
                                  ],
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TotumFonts.sans(
                                  fontSize: type.small,
                                  height: 1.35,
                                  color: colors.mutedForeground,
                                ),
                              ),
                            ),
                          ],
                          // Se dice soltanto lo stato, lo dice già il pallino.
                          if (!short && (!asks || notice != null) &&
                              text.isNotEmpty &&
                              text != s.displayStatusLabel(l10n)) ...[
                            const SizedBox(height: 3),
                            Text(
                              text,
                              maxLines: whole && notice == null
                                  ? null
                                  : (compact || s.status == Status.completed && !attends
                                        ? 1
                                        : fills ? 6 : 2),
                              overflow: whole && notice == null
                                  ? null
                                  : TextOverflow.ellipsis,
                              style: TotumFonts.sans(
                                fontSize: desk ? type.body * 1.5 : type.body,
                                fontWeight: desk ? FontWeight.w700 : null,
                                height: desk ? 1.2 : 1.35,
                                color: notice == null
                                    ? (waiting
                                          ? colors.foreground
                                          : colors.mutedForeground)
                                    : (notice.isError
                                          ? colors.stError
                                          : colors.stApproval),
                              ),
                            ),
                          ],
                          if (elsewhere != null) ...[
                            const SizedBox(height: 3),
                            Text(
                              elsewhere,
                              key: Key('card.elsewhere.${s.id}'),
                              style: TotumFonts.sans(
                                fontSize: type.small,
                                height: 1.35,
                                color: colors.mutedForeground,
                              ),
                            ),
                          ],
                          // Dove si vede un lavoro solo il posto è di ciò che
                          // chiede.
                          if (!short && !desk && (!fills || !asks)) ...[
                            const SizedBox(height: 5),
                            WorkStatusLine(s, showsProject: showsProject),
                          ],
                        ],
                      ),
                    ),
                    // Dopo il titolo: chi non ce l'ha resta allineato.
                    const SizedBox(width: 10),
                    // Già risposto: non aspetta più la persona.
                    if (!sent)
                      SessionDot(
                        session: s,
                        fontSize: type.title,
                        lineHeight: 1.25,
                      ),
                  ],
                ),
              ),
            ),
          ),
          if (asks)
            Padding(
              padding: EdgeInsets.fromLTRB(14, 0, 14, desk ? 8 : 10),
              child: QuestionView(
                question: s.questions.single,
                target: target,
                keyPrefix: 'card.${s.id}',
                shows: cardOptions,
                onChoose: (option) => unawaited(
                  notifier.answerOption(
                    s.id,
                    requestId: s.questionRequestId,
                    question: s.questions.single,
                    option: option,
                  ),
                ),
              ),
            ),
          if (asks && s.questions.single.options.length > cardOptions)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
              child: PageKey(
                key: Key('card.all.${s.id}'),
                target: target,
                label: l10n.actionSeeAnswers(
                  s.questions.single.options.length,
                ),
                onTap: open,
              ),
            ),
    ];
    final keys = showsKeys && buttons.isNotEmpty
        ? Padding(
            padding: EdgeInsets.fromLTRB(14, 0, 14, fills && !desk ? 10 : 14),
            child: Row(spacing: 8, children: buttons),
          )
        : null;

    return Material(
      // Una riga sta sul fondo; ha una scheda solo chi aspetta la persona.
      color: waiting ? colors.waitCard : Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(desk ? 32 : 20),
        side: BorderSide(
          color: selected
              ? colors.foreground
              : desk && waiting && !sent
              ? colors.dotWaiting
              : Colors.transparent,
          width: desk ? 4 : 2,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (fills)
            Expanded(
              child: SingleChildScrollView(
                // Un'area sua: scorrere le risposte non è uno spostamento.
                child: StableTapArea(
                  settle: listTapSettle,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: body,
                  ),
                ),
              ),
            )
          else
            ...body,
          ?keys,
        ],
      ),
    );
  }
}

/// Ciò che si è appena mandato, al posto dei tasti: non si manda due volte.
class _SentLine extends StatelessWidget {
  const _SentLine({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.totum;
    return Semantics(
      liveRegion: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          children: [
            Icon(Icons.check_rounded, size: 20, color: colors.mutedForeground),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                text,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TotumFonts.sans(
                  fontSize: context.type.body,
                  height: 1.35,
                  color: colors.foreground,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
