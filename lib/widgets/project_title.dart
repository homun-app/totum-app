import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../models/models.dart';
import '../theme/totum_theme.dart';
import 'agent_logo.dart';
import 'status_dot.dart' show DotState, StatusDot;

/// Quanti segni di agenti stanno accanto al nome, prima di «+2».
const int _fewAgents = 3;

/// Il titolo di un progetto: il nome, chi ci lavora e quanti lavori ha. Se si
/// può, apre e chiude i suoi lavori.
class ProjectTitle extends StatelessWidget {
  const ProjectTitle({
    super.key,
    required this.name,
    required this.count,
    required this.agents,
    this.title,
    this.works = false,
    this.open = true,
    this.live = true,
    this.onTap,
  });

  final String name;
  final int count;

  /// Un lavoro per ogni agente del progetto.
  final List<Session> agents;

  /// Il nome già scritto, se una parte deve risaltare.
  final InlineSpan? title;

  /// Vero se qualcuno, lì dentro, sta lavorando.
  final bool works;
  final bool open;
  final bool live;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.totum;
    final type = context.type;
    final said = name.isEmpty ? context.l10n.groupNoProject : name;
    final more = agents.length - _fewAgents;
    final quiet = TotumFonts.sans(
      fontSize: type.small,
      fontWeight: FontWeight.w600,
      color: colors.mutedForeground,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Semantics(
      header: true,
      button: onTap == null ? null : true,
      expanded: onTap == null ? null : open,
      label: <String>[
        said,
        for (final s in agents) s.sessionName,
        context.l10n.worksCount(count),
      ].join(', '),
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: [
                // Largo come il segno di un agente: i titoli stanno in riga.
                SizedBox(
                  width: 28,
                  child: Icon(
                    open ? Icons.folder_open_rounded : Icons.folder_outlined,
                    size: 22,
                    color: colors.foreground,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Row(
                    children: [
                      Flexible(
                        child: Text.rich(
                          title ?? TextSpan(text: said),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TotumFonts.sans(
                            fontSize: type.title,
                            fontWeight: FontWeight.w700,
                            color: colors.foreground,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      for (final s in agents.take(_fewAgents))
                        Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: AgentLogo(
                            agent: s.agent,
                            name: s.sessionName,
                            size: 18,
                          ),
                        ),
                      if (more > 0) Text('+$more', style: quiet),
                    ],
                  ),
                ),
                // Chiuso, dice comunque che lì dentro si lavora.
                if (works && live && !open) ...[
                  const SizedBox(width: 8),
                  const StatusDot(DotState.working),
                ],
                const SizedBox(width: 8),
                Text('$count', style: quiet),
                if (onTap != null) ...[
                  const SizedBox(width: 4),
                  Icon(
                    open
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    size: 18,
                    color: colors.mutedForeground,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
