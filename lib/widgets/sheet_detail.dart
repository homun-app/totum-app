// Foglio del dettaglio di una sessione: «Attività» per leggere cosa sta
// succedendo, «Info» per sapere cosa si può fare da qui. Gli identificativi e
// le capability del contratto stanno in «Dettagli tecnici», chiusi.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/l10n.dart';
import '../logic/session_mapping.dart';
import '../logic/user_messages.dart';
import '../models/models.dart';
import '../protocol/protocol_models.dart';
import '../state/totum_store.dart';
import '../theme/totum_theme.dart';
import 'agent_logo.dart';
import 'brand.dart';
import 'risk_line.dart';
import 'ui.dart';

/// Quanto l'agente può fare senza chiedere, detto prima di scrivergli.
class AutonomyNote extends StatelessWidget {
  const AutonomyNote(this.text, {super.key, this.icon = Icons.bolt_rounded});

  final String text;

  /// Il fulmine avvisa di ciò che l'agente fa da solo; il resto informa.
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.totum;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 20,
          color: icon == Icons.bolt_rounded
              ? colors.stApproval
              : colors.mutedForeground,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TotumFonts.sans(
              fontSize: 15,
              height: 1.35,
              color: colors.foreground,
            ),
          ),
        ),
      ],
    );
  }
}

/// Un permesso che da qui non si vede e non si dà: chi lo chiede e perché
/// serve il computer.
class PermissionElsewhere extends StatelessWidget {
  const PermissionElsewhere({super.key, required this.session, required this.agentName});

  final Session session;
  final String agentName;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.totum;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.noticeAuthorization(agentName),
          style: TotumFonts.sans(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: colors.foreground,
          ),
        ),
        if (session.task.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            session.task,
            style: TotumFonts.sans(
              fontSize: 16,
              height: 1.4,
              color: colors.foreground,
            ),
          ),
        ],
        const SizedBox(height: 8),
        Text(
          session.approveUnavailableReason?.text(l10n) ?? l10n.cannotDecideHere,
          style: TotumFonts.sans(
            fontSize: 15,
            height: 1.4,
            color: colors.mutedForeground,
          ),
        ),
      ],
    );
  }
}

/// Ciò che dice l'agente, e che si veda che lo dice lui: può sbagliare o
/// mentire, e il testo non può chiudere da sé le virgolette.
String agentSays(String agent, String text) {
  final said = text.replaceAll(RegExp('[«»]'), '"');
  return '$agent: «$said»';
}

/// La richiesta aperta: il comando com'è, una volta sola, quanto è rischioso e
/// perché.
class RequestDetailCard extends StatelessWidget {
  const RequestDetailCard({
    super.key,
    required this.session,
    required this.request,
  });

  final Session session;
  final AgentRequest request;

  @override
  Widget build(BuildContext context) {
    final colors = context.totum;
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Prima che cosa vuole fare, con le parole dell'agente; il comando, che
        // è ciò che si approva, resta sempre sotto.
        if (request.why case final why?) ...[
          Text(
            agentSays(sessionAgentName(session), why),
            key: const Key('request.why'),
            style: TotumFonts.sans(
              fontSize: 18,
              height: 1.35,
              color: colors.foreground,
            ),
          ),
          const SizedBox(height: 10),
        ],
        Container(
          key: const Key('request.command'),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: colors.device,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SelectableText(
                request.command,
                style: TotumFonts.mono(
                  fontSize: 16,
                  height: 1.45,
                  color: bandColors.foreground,
                ),
              ),
              const SizedBox(height: 10),
              RiskLine(request: request, onBand: true),
            ],
          ),
        ),
        if (!session.canApprove) ...[
          const SizedBox(height: 10),
          Text(
            session.approveUnavailableReason?.text(l10n) ??
                l10n.cannotDecideHere,
            style: TotumFonts.sans(
              fontSize: 15,
              height: 1.4,
              color: colors.mutedForeground,
            ),
          ),
        ],
      ],
    );
  }
}

/// Riga della cronologia: ora, autore e cosa è successo.
class TimelineRow extends ConsumerWidget {
  const TimelineRow({
    super.key,
    required this.item,
    required this.agent,
    required this.agentName,
  });

  final TimelineItem item;
  final AgentId agent;
  final String agentName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.totum;
    final l10n = context.l10n;
    final dotColor = switch (item.kind) {
      TimelineItemKind.you => colors.accentInk,
      TimelineItemKind.agent => watchAgentLook(
        ref,
        agent,
        agentName,
      ).tint.on(colors),
      TimelineItemKind.error => colors.stError,
      TimelineItemKind.result => colors.stDone,
      TimelineItemKind.action => colors.mutedForeground,
    };

    final kindLabel = switch (item.kind) {
      TimelineItemKind.you => l10n.timelineYou,
      TimelineItemKind.agent => agentName,
      TimelineItemKind.action => l10n.timelineRequestKind,
      TimelineItemKind.result => l10n.timelineResultKind,
      TimelineItemKind.error => l10n.timelineWarningKind,
    };
    final atMs = item.atMs;
    final time = atMs == null
        ? null
        : timelineClock(MaterialLocalizations.of(context), atMs);
    final text = item.text(l10n);

    final textColor = switch (item.kind) {
      TimelineItemKind.you => colors.foreground,
      TimelineItemKind.agent => colors.foreground,
      TimelineItemKind.action => colors.mutedForeground,
      TimelineItemKind.result => colors.stDone,
      TimelineItemKind.error => colors.stError,
    };

    return Semantics(
      label: time == null
          ? '$kindLabel: $text'
          : l10n.semanticTimelineRow(time, kindLabel, text),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  time == null
                      ? kindLabel
                      : l10n.timelineRowHeader(time, kindLabel),
                  style: TotumFonts.sans(
                    fontSize: 13,
                    color: colors.mutedForeground,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  text,
                  style: item.kind == TimelineItemKind.action
                      ? TotumFonts.mono(
                          fontSize: 15,
                          height: 1.35,
                          color: textColor,
                        )
                      : TotumFonts.sans(
                          fontSize: 15,
                          height: 1.35,
                          color: textColor,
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

/// L'ora di una riga della cronologia: quella del telefono, nel formato
/// della lingua e dell'impostazione delle 24 ore.
String timelineClock(MaterialLocalizations localizations, int atMs) {
  final time = DateTime.fromMillisecondsSinceEpoch(atMs);
  return localizations.formatTimeOfDay(
    TimeOfDay(hour: time.hour, minute: time.minute),
  );
}

/// Da dove viene la sessione: avviata da Totum oppure aperta sul computer.
String sessionOriginLabel(AppLocalizations l10n, SessionView view) =>
    switch (view.mode) {
      SessionMode.observed => l10n.originObserved,
      SessionMode.prepared => l10n.originPrepared,
      SessionMode.managed => l10n.originManaged,
      SessionMode.ended => l10n.originEnded,
    };

/// Cosa si può fare da questa sessione, in frasi: se nulla, il motivo vero e
/// cosa fare. Che Totum l'abbia avviata o no lo dice l'origine, e non è un
/// motivo.
List<String> sessionAbilities(AppLocalizations l10n, Session session) {
  final abilities = <String>[
    if (session.canApprove) l10n.abilityApprove,
    if (session.canReply)
      session.textUse == TextUse.instruct || session.textUse == TextUse.takeOver
          ? session.suggestion == null
                ? l10n.abilityInstruct
                : l10n.abilitySuggest
          : l10n.abilityReply,
    if (session.canStop) l10n.abilityInterrupt,
  ];
  if (abilities.isEmpty) {
    // Conta il motivo di ciò che la sessione chiede adesso.
    final reason = session.status == Status.input
        ? session.replyUnavailableReason ?? session.approveUnavailableReason
        : session.approveUnavailableReason ?? session.replyUnavailableReason;
    // Una sessione che può chiedere autorizzazioni e adesso non chiede nulla
    // non ha un limite da spiegare.
    final nothingAsked =
        !needsYou(session.status) &&
        session.status != Status.offline &&
        session.approveUnavailableReason == null;
    if (nothingAsked) {
      abilities.add(l10n.abilityNothingAsked);
    } else if (reason == null) {
      abilities.add(l10n.abilityOnlyObserve);
    } else if (reason.pausedByConnection) {
      // La decisione tornerà appena lo stream sarà di nuovo aperto.
      abilities.add(l10n.abilityOnlyObserveUntilConnected);
    } else {
      abilities.add(reason.text(l10n));
      if (reason.missingPermission) {
        abilities.add(l10n.grantPermissionsFromComputer);
      }
    }
  }
  abilities.add(l10n.abilityFollow);
  return abilities;
}

/// I dettagli di un lavoro, in un foglio.
class InfoSheetBody extends ConsumerWidget {
  const InfoSheetBody({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(
      totumProvider.select(
        (st) => st.sessions.where((s) => s.id == id).firstOrNull,
      ),
    );
    return s == null
        ? const SizedBox.shrink()
        : Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    s.headline(context.l10n),
                    key: const Key('detail.info.title'),
                    style: TotumFonts.sans(
                      fontSize: context.type.title,
                      height: 1.3,
                      fontWeight: FontWeight.w600,
                      color: context.totum.foreground,
                    ),
                  ),
                ),
                SessionInfoTab(session: s),
              ],
            ),
          );
  }
}

/// «Info»: agente, computer, progetto, origine e cosa si può fare da qui.
class SessionInfoTab extends StatelessWidget {
  const SessionInfoTab({super.key, required this.session});

  final Session session;

  @override
  Widget build(BuildContext context) {
    final colors = context.totum;
    final l10n = context.l10n;
    final view = session.view;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _InfoCard(
          rows: <(String, String)>[
            (l10n.infoAgent, sessionAgentName(session)),
            (l10n.infoComputer, session.device),
            (l10n.infoProject, session.project),
            (l10n.infoStatus, session.displayStatusLabel(l10n)),
            if (view != null) (l10n.infoOrigin, sessionOriginLabel(l10n, view)),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          key: const Key('detail.abilities'),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: colors.card,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.abilitiesHeader.toUpperCase(),
                style: TotumFonts.sans(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.88,
                  color: colors.mutedForeground,
                ),
              ),
              const SizedBox(height: 8),
              for (final ability in sessionAbilities(l10n, session))
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.check, size: 14, color: colors.stDone),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          ability,
                          style: TotumFonts.sans(
                            fontSize: 13,
                            height: 1.35,
                            color: colors.foreground,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (session.timeline.isNotEmpty) ...[
          Text(
            l10n.timelineTitle,
            style: TotumFonts.sans(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: colors.mutedForeground,
            ),
          ),
          for (final item in session.timeline)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: TimelineRow(
                item: item,
                agent: session.agent,
                agentName: sessionAgentName(session),
              ),
            ),
          const SizedBox(height: 12),
        ],
        if (view != null) SessionTechnicalDetails(session: session, view: view),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.rows});

  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) {
    final colors = context.totum;
    return Container(
      key: const Key('detail.info'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          for (final (label, value) in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 104,
                    child: Text(
                      label,
                      style: TotumFonts.sans(
                        fontSize: 15,
                        color: colors.mutedForeground,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      value,
                      style: TotumFonts.sans(
                        fontSize: 15,
                        color: colors.foreground,
                      ),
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

/// Sezione «Dettagli tecnici», chiusa per default: identificativi, stati del
/// contratto e capability, per chi deve fare una diagnosi.
class TechnicalDetails extends StatefulWidget {
  const TechnicalDetails({
    super.key,
    required this.title,
    required this.rows,
    this.capabilities = const <String>[],
    this.unavailable = const <(String, String)>[],
  });

  final String title;
  final List<(String, String)> rows;
  final List<String> capabilities;
  final List<(String, String)> unavailable;

  @override
  State<TechnicalDetails> createState() => _TechnicalDetailsState();
}

class _TechnicalDetailsState extends State<TechnicalDetails> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.totum;
    final l10n = context.l10n;
    final mono = TotumFonts.mono(fontSize: 13, color: colors.foreground);
    return Column(
      key: const Key('technical.details'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: TotumKey(
            key: const Key('technical.toggle'),
            size: TotumKeySize.sm,
            backgroundColor: Colors.transparent,
            foregroundColor: colors.mutedForeground,
            padding: EdgeInsets.zero,
            semanticLabel: _open
                ? l10n.semanticHideTechnicalDetails
                : l10n.semanticShowTechnicalDetails,
            onPressed: () => setState(() => _open = !_open),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.title.toUpperCase(),
                  style: TotumFonts.sans(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.88,
                    color: colors.mutedForeground,
                  ),
                ),
                const SizedBox(width: 6),
                Icon(
                  _open ? Icons.expand_less : Icons.expand_more,
                  size: 16,
                  color: colors.mutedForeground,
                ),
              ],
            ),
          ),
        ),
        if (!_open)
          const SizedBox.shrink()
        else ...[
          const SizedBox(height: 8),
          Container(
            key: const Key('technical.body'),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colors.card,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (label, value) in widget.rows)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 112,
                          child: Text(
                            label,
                            style: TotumFonts.sans(
                              fontSize: 14,
                              color: colors.mutedForeground,
                            ),
                          ),
                        ),
                        Expanded(child: Text(value, style: mono)),
                      ],
                    ),
                  ),
                if (widget.capabilities.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    l10n.capabilitiesPresent.toUpperCase(),
                    style: TotumFonts.sans(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.88,
                      color: colors.mutedForeground,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final capability in widget.capabilities)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: colors.secondary,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            capability,
                            style: TotumFonts.mono(
                              fontSize: 13,
                              color: colors.foreground,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
                if (widget.unavailable.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Text(
                    l10n.capabilitiesMissing.toUpperCase(),
                    style: TotumFonts.sans(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.88,
                      color: colors.mutedForeground,
                    ),
                  ),
                  const SizedBox(height: 6),
                  for (final (capability, reason) in widget.unavailable)
                    Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: colors.secondary,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(capability, style: mono),
                          const SizedBox(height: 2),
                          Text(
                            reason,
                            style: TotumFonts.sans(
                              fontSize: 14,
                              color: colors.mutedForeground,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Dettagli tecnici di una sessione.
class SessionTechnicalDetails extends StatelessWidget {
  const SessionTechnicalDetails({
    super.key,
    required this.session,
    required this.view,
  });

  final Session session;
  final SessionView view;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final request = session.request;
    return TechnicalDetails(
      title: l10n.technicalDetailsTitle,
      rows: <(String, String)>[
        (l10n.techSession, view.sessionId),
        (l10n.techProduct, view.productId),
        (l10n.techProject, view.projectId),
        (l10n.techMode, view.mode.wireName),
        (l10n.techState, view.state.wireName),
        (l10n.techRevision, '${view.revision}'),
        (
          l10n.techConversation,
          view.conversation?.conversationId ?? l10n.techNotPresent,
        ),
        (
          l10n.techExecution,
          view.execution?.executionId ?? l10n.techNotPresent,
        ),
        if (request != null) (l10n.techRequest, request.requestId),
        if (request != null) (l10n.techRequestRevision, '${request.revision}'),
        if (request != null) (l10n.techActionDigest, request.actionDigest),
        if (request != null) (l10n.techRiskBasis, request.riskBasis.wireName),
      ],
      capabilities: view.capabilities,
      unavailable: [
        for (final item in view.unavailableCapabilities)
          (
            item.capability,
            unavailableCapabilityReasonLabel(l10n, item.reason),
          ),
      ],
    );
  }
}
