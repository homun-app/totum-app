// Il riepilogo dello schermo esterno: quanti lavorano, quanti hanno finito, e
// che cosa sta facendo ogni agente.

import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../logic/work_filter.dart';
import '../models/models.dart';
import '../theme/totum_theme.dart';
import '../widgets/agent_logo.dart';

/// Quanti pallini stanno accanto a un agente.
const int _dots = 6;

/// I lavori di un agente, chi ha più bisogno per primo.
typedef AgentGroup = ({String name, AgentId agent, List<Session> sessions});

const List<WorkPhase> _order = <WorkPhase>[
  WorkPhase.waiting,
  WorkPhase.stopped,
  WorkPhase.working,
  WorkPhase.done,
];

/// Un gruppo per agente: prima chi aspetta, poi chi ha un problema, poi chi
/// lavora.
List<AgentGroup> groupByAgent(Iterable<Session> sessions) {
  int rank(Session s) {
    final phase = phaseOf(s);
    return phase == null ? _order.length : _order.indexOf(phase);
  }

  final byName = <String, List<Session>>{};
  for (final wanted in <int>[for (var i = 0; i <= _order.length; i++) i]) {
    for (final s in sessions.where((s) => rank(s) == wanted)) {
      (byName[s.sessionName] ??= <Session>[]).add(s);
    }
  }
  return <AgentGroup>[
    for (final MapEntry(:key, :value) in byName.entries)
      (name: key, agent: value.first.agent, sessions: value),
  ];
}

class DeskSummary extends StatelessWidget {
  const DeskSummary({
    super.key,
    required this.sessions,
    required this.all,
    required this.onPhase,
    required this.onAgent,
  });

  /// Chi aspetta, chi lavora e chi ha finito da poco.
  final List<Session> sessions;

  /// Tutti: un agente fermo resta, senza pallini.
  final List<Session> all;
  final ValueChanged<WorkPhase> onPhase;
  final ValueChanged<String> onAgent;

  @override
  Widget build(BuildContext context) {
    final colors = context.totum;
    final l10n = context.l10n;
    int count(WorkPhase phase) =>
        sessions.where((s) => phaseOf(s) == phase).length;
    Color ink(WorkPhase? phase) => switch (phase) {
      WorkPhase.waiting => colors.dotWaiting,
      WorkPhase.working => colors.stWorking,
      WorkPhase.done => colors.stDone,
      WorkPhase.stopped => colors.dotTrouble,
      null => colors.dotUnknown,
    };
    Widget dot(WorkPhase? phase, double size) => Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: ink(phase)),
    );
    Widget tile(WorkPhase phase, String label) => Expanded(
      child: Semantics(
        button: true,
        label: '$label: ${count(phase)}',
        excludeSemantics: true,
        onTap: count(phase) == 0 ? null : () => onPhase(phase),
        child: Material(
          color: colors.card,
          borderRadius: BorderRadius.circular(24),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: Key('desk.phase.${phase.name}'),
            onTap: count(phase) == 0 ? null : () => onPhase(phase),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 6,
                  children: [
                    Text(
                      '${count(phase)}',
                      style: TotumFonts.sans(
                        fontSize: 56,
                        height: 1,
                        fontWeight: FontWeight.w600,
                        color: colors.foreground,
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 6,
                      children: [
                        dot(phase, 12),
                        Text(
                          label,
                          style: TotumFonts.sans(
                            fontSize: 16,
                            height: 1.3,
                            color: colors.mutedForeground,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    Widget row(AgentGroup group) {
      final active = group.sessions
          .where((s) => phaseOf(s) != WorkPhase.done)
          .toList();
      final named = active.isEmpty ? group.sessions.take(1).toList() : active;
      final doing = named.map((s) => s.headline(l10n)).join(', ');
      return Semantics(
        button: true,
        label: '${group.name}: $doing',
        excludeSemantics: true,
        onTap: () => onAgent(group.name),
        child: InkWell(
          key: Key('desk.agent.${group.name}'),
          onTap: () => onAgent(group.name),
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            child: Row(
              children: [
                AgentLogo(agent: group.agent, name: group.name, size: 32),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        group.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TotumFonts.sans(
                          fontSize: 23,
                          height: 1.2,
                          fontWeight: FontWeight.w600,
                          color: colors.foreground,
                        ),
                      ),
                      Text(
                        doing,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TotumFonts.sans(
                          fontSize: 17,
                          height: 1.3,
                          color: colors.mutedForeground,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Row(
                  spacing: 7,
                  children: [
                    for (final s
                        in group.sessions.where(sessions.contains).take(_dots))
                      dot(phaseOf(s), 18),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    }

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.2,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: SizedBox(
              height: 116,
              child: Row(
                spacing: 8,
                children: [
                  // Chi aspetta e chi si è fermato, solo se c'è.
                  if (count(WorkPhase.waiting) > 0)
                    tile(WorkPhase.waiting, l10n.phaseWaiting),
                  tile(WorkPhase.working, l10n.phaseWorking),
                  tile(WorkPhase.done, l10n.phaseDone),
                  if (count(WorkPhase.stopped) > 0)
                    tile(WorkPhase.stopped, l10n.phaseStopped),
                ],
              ),
            ),
          ),
          Expanded(
            child: ListView(
              key: const Key('desk.agents'),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              children: [
                for (final group in groupByAgent(<Session>[
                  ...sessions,
                  ...all.where(
                    (s) =>
                        !sessions.any((it) => it.sessionName == s.sessionName),
                  ),
                ]))
                  row(group),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
