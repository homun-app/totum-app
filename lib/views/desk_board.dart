// Il display da scrivania quando nessuno aspetta: chi lavora, da leggere anche
// da lontano; se sono tutti fermi, l'ora.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/l10n.dart';
import '../logic/session_mapping.dart';
import '../models/models.dart';
import '../state/totum_store.dart';
import '../theme/totum_theme.dart';
import '../widgets/agent_logo.dart';
import '../widgets/brand.dart';
import '../widgets/connection_states.dart' show Tick;
import '../widgets/desk_theme.dart';
import '../widgets/status_dot.dart';
import '../widgets/ui.dart' show FadedEnd;

/// Per quanto chi ha finito resta sul display, se nessun altro lavora.
const Duration _doneStays = Duration(minutes: 30);

/// Quanti lavori si vedono insieme; gli altri si scorrono.
const int deskRows = 3;

/// I lavori da mostrare: prima chi ha un problema, poi chi lavora, poi chi ha
/// finito da poco.
List<Session> deskSessions(Iterable<Session> visible, {required int nowMs}) {
  final at = <Status, int>{
    Status.error: 0,
    Status.working: 1,
    Status.completed: 2,
  };
  final shown = <Session>[
    for (final s in visible)
      if (at.containsKey(s.shownStatus) &&
          (s.shownStatus != Status.completed ||
              nowMs - (s.updatedAtMs ?? 0) < _doneStays.inMilliseconds))
        s,
  ];
  // `sort` non promette di lasciare in ordine chi è pari.
  return <Session>[
    for (var rank = 0; rank < at.length; rank++)
      ...shown.where((s) => at[s.shownStatus] == rank),
  ];
}

class DeskBoard extends ConsumerWidget {
  const DeskBoard({super.key, required this.sessions, this.filtered = false});

  /// Con un filtro, anche vuoto non è l'ora che si vuole vedere.
  final bool filtered;

  final List<Session> sessions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final still = sessions.isEmpty && !filtered;
    return Tick(
      builder: (context, _) {
        // Ferme per ore, le scritte segnerebbero lo schermo: ogni minuto si
        // spostano di poco.
        final minute = ref.read(commandClockProvider)() ~/ 60000;
        const steps = <Offset>[
          Offset.zero,
          Offset(3, 2),
          Offset(-2, 3),
          Offset(-3, -2),
          Offset(2, -3),
        ];
        return Transform.translate(
          offset: steps[minute % steps.length],
          // Un po' più basso di quando qualcuno aspetta.
          child: Opacity(
            opacity: 0.85,
            child: still
                ? const _StillClock()
                : sessions.isEmpty
                ? const _Nothing()
                : _DeskRows(sessions),
          ),
        );
      },
    );
  }
}

/// Nulla di ciò che si è chiesto.
class _Nothing extends StatelessWidget {
  const _Nothing();

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Text(
        context.l10n.filterNothing,
        key: const Key('desk.nothing'),
        textAlign: TextAlign.center,
        style: TotumFonts.sans(
          fontSize: context.type.title,
          height: 1.3,
          fontWeight: FontWeight.w600,
          color: context.totum.mutedForeground,
        ),
      ),
    ),
  );
}

/// Le righe si scorrono; lasciate lì, tornano da sole ai primi, che sono chi
/// ha un problema e chi lavora.
class _DeskRows extends StatefulWidget {
  const _DeskRows(this.sessions);

  final List<Session> sessions;

  @override
  State<_DeskRows> createState() => _DeskRowsState();
}

class _DeskRowsState extends State<_DeskRows> {
  static const Duration _rest = Duration(seconds: 30);

  final ScrollController _scroll = ScrollController();
  Timer? _back;

  @override
  void dispose() {
    _back?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  bool _moved(ScrollNotification note) {
    if (note is ScrollStartNotification) _back?.cancel();
    if (note is ScrollEndNotification && note.metrics.pixels > 0) {
      _back?.cancel();
      _back = Timer(_rest, () {
        if (_scroll.hasClients) _scroll.jumpTo(0);
      });
    }
    return false;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final rows = widget.sessions;
      // Se ce ne sono altri, il successivo spunta: si capisce che si scorre.
      final shown = rows.length > deskRows ? deskRows + 0.35 : deskRows;
      return NotificationListener<ScrollNotification>(
        onNotification: _moved,
        child: FadedEnd(
          child: ListView.builder(
            key: const Key('desk.rows'),
            controller: _scroll,
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
            itemExtent: (box.maxHeight - 10) / shown,
            itemCount: rows.length,
            itemBuilder: (context, i) => _DeskRow(rows[i]),
          ),
        ),
      );
    },
  );
}

class _DeskRow extends ConsumerWidget {
  const _DeskRow(this.session);

  final Session session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = session;
    final l10n = context.l10n;
    final colors = context.totum;
    final notifier = ref.read(totumProvider.notifier);
    final nowMs = ref.read(commandClockProvider)();
    final done = s.shownStatus == Status.completed;
    final doing = done
        ? sessionUpdatedLabel(l10n, s, nowMs: nowMs)
        : s.taskLabel(l10n);
    void open() => notifier.setSheet(DetailSheet(s.id));
    return Semantics(
      button: true,
      label: <String>[
        s.headline(l10n),
        s.displayStatusLabel(l10n, nowMs: nowMs),
        doing,
      ].join(', '),
      excludeSemantics: true,
      onTap: open,
      child: InkWell(
        key: Key('desk.${s.id}'),
        onTap: open,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            children: [
              AgentLogo(agent: s.agent, name: s.sessionName, size: 38),
              const SizedBox(width: 16),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.sizeOf(context).width - 150,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.headline(l10n),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TotumFonts.sans(
                            fontSize: 28,
                            height: 1.2,
                            letterSpacing: -0.5,
                            fontWeight: FontWeight.w600,
                            color: colors.foreground,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${s.sessionName}, $doing',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TotumFonts.sans(
                            fontSize: 19,
                            height: 1.3,
                            color: colors.mutedForeground,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              if (done)
                Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colors.stDone,
                  ),
                )
              else
                SessionDot(session: s, fontSize: 30, lineHeight: 1.2),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tutti fermi: l'ora, e Totum.
class _StillClock extends StatelessWidget {
  const _StillClock();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Flexible(
            child: FittedBox(
              child: DeskClock(key: Key('desk.clock'), size: 148),
            ),
          ),
          const SizedBox(height: 12),
          const Mascot(size: 72),
        ],
      ),
    );
  }
}
