import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../l10n/l10n.dart';
import '../logic/connection_status.dart';
import '../logic/project_groups.dart';
import '../logic/waiting.dart';
import '../logic/work_filter.dart';
import '../models/models.dart';
import '../state/totum_store.dart';
import '../theme/totum_theme.dart';
import 'answered_cards.dart';
import 'brand.dart';
import 'connection_states.dart';
import 'project_title.dart';
import 'stable_tap.dart';
import 'work_card.dart';

export 'answered_cards.dart' show sentStays;

Mood systemMood(List<Session> sessions) {
  if (sessions.any((s) => s.needsPerson)) return Mood.attention;
  if (sessions.any((s) => s.shownStatus == Status.working)) return Mood.working;
  return Mood.done;
}

class _SectionDivider extends StatelessWidget {
  const _SectionDivider({required this.label, required this.count});

  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = context.totum;
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 12, 12, 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TotumFonts.sans(
              fontSize: context.type.small,
              fontWeight: FontWeight.w600,
              color: colors.mutedForeground,
            ),
          ),
          Text(
            '$count',
            style: TotumFonts.sans(
              fontSize: context.type.small,
              fontWeight: FontWeight.w600,
              color: colors.mutedForeground,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(6, 16, 12, 2),
        child: Semantics(
          header: true,
          child: Text(
            label,
            style: TotumFonts.sans(
              fontSize: context.type.small,
              fontWeight: FontWeight.w600,
              color: context.totum.mutedForeground,
            ),
          ),
        ),
      );
}

/// Quanti lavori aspettano la persona, in testa all'elenco. Se nessuno aspetta
/// lo dice, ma soltanto quando di ogni lavoro si sa a che punto è.
class WaitingHeader extends StatelessWidget {
  const WaitingHeader({super.key, required this.split, this.brief = false});

  /// Senza la spiegazione sotto.
  final bool brief;

  final WaitingSplit split;

  @override
  Widget build(BuildContext context) {
    final colors = context.totum;
    final type = context.type;
    final l10n = context.l10n;
    // A chi si è già risposto non si deve più nulla.
    final count = split.sure.where((s) => !s.requestSent).length;
    final maybe = split.maybe.length;
    final none = count == 0 && maybe == 0;
    if (none && split.others.any((s) => s.status == Status.offline)) {
      return const SizedBox.shrink();
    }
    final aside = split.others
        .where((s) => s.setAside != null && needsYou(s.status))
        .length;
    return Padding(
      key: const Key('waiting.header'),
      padding: EdgeInsets.fromLTRB(6, 6, 12, none ? 4 : 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 3,
        children: [
          Semantics(
            header: true,
            child: Text(
              none
                  ? l10n.nothingWaits
                  : count == 0
                  ? l10n.maybeWaitsForYou(maybe)
                  : maybe == 0
                  ? l10n.waitsForYou(count)
                  : l10n.waitsForYouMaybe(count, maybe),
              key: const Key('waiting.title'),
              style: TotumFonts.sans(
                fontSize: type.title + 4,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.3,
                height: 1.2,
                color: colors.foreground,
              ),
            ),
          ),
          if (none && (!brief || aside > 0))
            Text(
              aside > 0
                  ? l10n.nothingWaitsAside(aside)
                  : l10n.nothingWaitsDetail,
              style: TotumFonts.sans(
                fontSize: type.body,
                height: 1.35,
                color: colors.mutedForeground,
              ),
            ),
        ],
      ),
    );
  }
}

/// Il tasto che apre e chiude le sessioni ferme, concluse o di stato ignoto.
class RestingToggle extends ConsumerWidget {
  const RestingToggle({super.key = const Key('sessions.resting')});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.totum;
    final (count, open) = ref.watch(
      totumProvider.select((st) => (st.resting.length, st.showResting)),
    );
    return Semantics(
      button: true,
      expanded: open,
      child: InkWell(
        onTap: ref.read(totumProvider.notifier).toggleResting,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(
            children: [
              Expanded(
                child: _SectionDivider(
                  label: context.l10n.sectionResting,
                  count: count,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(0, 6, 6, 0),
                child: Icon(
                  open
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  size: 18,
                  color: colors.mutedForeground,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// I lavori fermi di un progetto aperto, finché non li si vuole vedere.
class _RestingInProject extends StatelessWidget {
  const _RestingInProject({
    super.key,
    required this.count,
    required this.open,
    required this.onTap,
  });

  final int count;
  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.totum;
    return Semantics(
      button: true,
      expanded: open,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            // In riga con i titoli dei lavori.
            padding: const EdgeInsets.fromLTRB(54, 0, 14, 0),
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    '${context.l10n.sectionResting} · $count',
                    style: TotumFonts.sans(
                      fontSize: context.type.small,
                      fontWeight: FontWeight.w600,
                      color: colors.mutedForeground,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  open
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  size: 18,
                  color: colors.mutedForeground,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class InstrumentSurface extends ConsumerStatefulWidget {
  const InstrumentSurface({
    super.key,
    this.dense = false,
    this.onPairComputer,
    this.focusId,
    this.onPick,
    this.othersOnly = false,
    this.brief = false,
    this.hold,
  });

  /// Il dito sull'elenco che contiene questo.
  final TouchHold? hold;

  /// Il lavoro mostrato anche altrove, con i suoi tasti: qui è segnato.
  final String? focusId;

  /// Sul pieghevole socchiuso si risponde sotto la piega: qui niente tasti, e
  /// il tocco su chi aspetta lo porta sotto.
  final ValueChanged<String>? onPick;

  /// Chi aspetta si vede altrove, uno alla volta: qui stanno gli altri.
  final bool othersOnly;

  /// Schermo basso: niente spiegazioni né titoli in più.
  final bool brief;

  final bool dense;

  /// Apre l'associazione dallo stato «Associa di nuovo».
  final VoidCallback? onPairComputer;

  @override
  ConsumerState<InstrumentSurface> createState() => _InstrumentSurfaceState();
}

class _InstrumentSurfaceState extends ConsumerState<InstrumentSurface> {
  final WaitingOrder _waiting = WaitingOrder();

  late final AnsweredCards _answered = AnsweredCards(
    onGone: () {
      if (mounted) setState(() {});
    },
  );

  /// I progetti che la persona ha aperto o chiuso: gli altri sono aperti se vi
  /// succede qualcosa.
  final Map<String, bool> _opened = <String, bool>{};

  /// Con un filtro si riparte da tutto aperto: ciò che si cerca si deve vedere.
  final Map<String, bool> _openedFiltered = <String, bool>{};
  WorkFilter? _filter;

  /// I progetti di cui si vedono anche i lavori fermi.
  final Set<String> _withResting = <String>{};

  /// Ciò che si vede, e ciò che vi si può decidere.
  Widget? _shown;
  Map<String, String> _asked = const <String, String>{};

  @override
  void dispose() {
    _answered.forget();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final asked = <String, String>{
      for (final s in ref.watch(totumProvider).sessions)
        if (s.request case final request?)
          request.requestId: '${request.revision}/${request.actionDigest}',
    };
    // Se una richiesta chiede altro da ciò che si legge, si deve vedere subito.
    final same = _asked.entries.every(
      (was) => (asked[was.key] ?? was.value) == was.value,
    );
    if (_shown case final shown? when same && (widget.hold?.held ?? false)) {
      return shown;
    }
    _asked = asked;
    return _shown = _fresh(context);
  }

  Widget _fresh(BuildContext context) {
    final InstrumentSurface(:dense, :onPairComputer, :focusId, :onPick, :othersOnly, :brief) = widget;
    final l10n = context.l10n;
    final state = ref.watch(totumProvider);
    final visible = state.visible;
    final connection = describeConnection(
      l10n,
      state: state.connectionState,
      hubMissing: state.hubMissing,
      identityLost: state.identityLost,
      hasSessions: state.sessions.isNotEmpty,
      hubName: state.hubName,
      vpnKnown: state.vpnKnown,
      away: state.away,
      asleepSinceMs: state.asleepSinceMs,
    );

    // Connessione o sincronizzazione iniziale: righe scheletro, mai la
    // scritta di lista vuota.
    if (connection.face == ConnectionFace.connecting ||
        connection.face == ConnectionFace.syncing) {
      return SkeletonList(rows: 4, compact: dense);
    }

    if (visible.isEmpty) {
      if (connection.hasWarning) {
        return ConnectionEmptyState(
          presentation: connection,
          compact: dense,
          onPairComputer: onPairComputer,
        );
      }
      // «Nessun lavoro con questi filtri» resta al solo filtro attivo con
      // zero risultati: senza filtro l'elenco è semplicemente ancora vuoto.
      return EmptyState(
        key: const Key('sessions.empty'),
        icon: state.filter.active
            ? Icons.filter_list
            : Icons.waving_hand_outlined,
        title: state.filter.active
            ? l10n.filterNothing
            : l10n.emptyNoSessionsNow,
        detail: state.filter.active
            ? null
            : l10n.emptySessionsWillAppear,
        compact: dense,
      );
    }

    final resting = state.resting;
    final main = visible.where((s) => !resting.contains(s)).toList();
    // Senza collegamento, o con un filtro, l'elenco è uno solo: non si sa chi
    // aspetta, o si è già scelto che cosa guardare.
    final live = connection.face == ConnectionFace.live;
    if (!live || state.filter.active) {
      _waiting.forget();
      _answered.forget();
    }
    final split = live && !state.filter.active
        ? _waiting.split(_answered.hold(main), nowMs: ref.read(commandClockProvider)())
        : null;
    WorkCard card(Session s, {bool compact = false, bool grouped = false}) =>
        WorkCard(
          key: ValueKey(s.id),
          session: s,
          selected: s.id == focusId,
          showsKeys: onPick == null && s.id != focusId,
          onPick: onPick == null || !s.needsPerson || s.id == focusId
              ? null
              : () => onPick(s.id),
          compact: compact,
          live: live,
          showsProject: !grouped,
        );
    if (_filter != state.filter) {
      _filter = state.filter;
      _openedFiltered.clear();
    }
    final opened = state.filter.active ? _openedFiltered : _opened;
    // Senza filtro chi aspetta la persona resta in cima, fuori dai progetti:
    // non si deve aprire nulla per trovarlo. Con un filtro sta nel suo.
    final groups = othersOnly || brief
        ? const <ProjectGroup>[]
        : groupByProject(
            now: split?.others ?? main,
            resting: resting,
            evenOne: state.filter.active,
          );
    List<Widget> project(ProjectGroup group) {
      final open = opened[group.name] ?? group.now.isNotEmpty;
      // Un progetto tutto fermo, aperto, mostra subito i suoi lavori.
      final all = group.now.isEmpty || _withResting.contains(group.name);
      return <Widget>[
        ProjectTitle(
          key: Key('project.${group.name}'),
          name: group.name,
          count: group.now.length + group.resting.length,
          // Anche di chi, aspettando, sta in cima.
          agents: agentsOf(state.sessions, group.name),
          works: group.now.any((s) => s.shownStatus == Status.working),
          open: open,
          live: live,
          onTap: () => setState(() => opened[group.name] = !open),
        ),
        if (open) ...[
          for (final s in group.now)
            card(s, compact: !s.needsPerson, grouped: true),
          if (group.now.isNotEmpty && group.resting.isNotEmpty)
            _RestingInProject(
              key: Key('project.resting.${group.name}'),
              count: group.resting.length,
              open: all,
              onTap: () => setState(
                () => all
                    ? _withResting.remove(group.name)
                    : _withResting.add(group.name),
              ),
            ),
          if (all)
            for (final s in group.resting)
              card(s, compact: true, grouped: true),
        ],
      ];
    }

    final list = StableTapArea(
      settle: listTapSettle,
      child: Column(
        key: const Key('sessions.list'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          if (split == null) ...[
            for (final group in groups) ...project(group),
            if (groups.isEmpty)
              for (final s in main) card(s),
          ] else ...[
            if (!othersOnly) ...[
              WaitingHeader(split: split, brief: brief),
              for (final s in split.sure) card(s),
              for (final s in split.maybe) card(s),
            ],
            for (final group in groups) ...project(group),
            if (groups.isEmpty && split.others.isNotEmpty && !brief)
              _SectionTitle(
                l10n.sectionOthers,
                key: const Key('sessions.others'),
              ),
            if (groups.isEmpty)
              for (final s in split.others) card(s, compact: true),
          ],
          if (groups.isEmpty && resting.isNotEmpty) const RestingToggle(),
          if (groups.isEmpty && state.showResting)
            for (final s in resting) card(s, compact: split != null),
        ],
      ),
    );

    // Dati vecchi durante una riconnessione: l'elenco resta leggibile ma
    // attenuato, e le decisioni sono già spente dallo store.
    if (connection.showsData) {
      return Opacity(opacity: 0.55, child: list);
    }
    return list;
  }
}

/// Stato vuoto del collegamento: cosa succede, i consigli e la prossima
/// mossa («Riprova», oppure «Associa di nuovo»).
class ConnectionEmptyState extends ConsumerWidget {
  const ConnectionEmptyState({
    super.key,
    required this.presentation,
    this.compact = false,
    this.onPairComputer,
  });

  final ConnectionPresentation presentation;
  final bool compact;
  final VoidCallback? onPairComputer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final face = presentation.face;
    final tips = switch (face) {
      ConnectionFace.unreachable => <String>[
          l10n.unreachableTipOn,
          l10n.unreachableTipRunning,
          if (presentation.away)
            l10n.unreachableTipAwake
          else if (presentation.turnOnVpn)
            l10n.unreachableTipVpn
          else ...<String>[
            l10n.unreachableTipNetwork,
            l10n.unreachableTipAway,
          ],
        ],
      ConnectionFace.unsupported => <String>[
          l10n.outdatedTipApp,
          l10n.outdatedTipTotum,
        ],
      _ => const <String>[],
    };
    final String? actionLabel;
    final VoidCallback? action;
    if (presentation.needsPairing && onPairComputer != null) {
      actionLabel = l10n.actionPairAgain;
      action = onPairComputer;
    } else if (presentation.canRetry) {
      actionLabel = l10n.actionRetry;
      action = () => unawaited(ref.read(totumProvider.notifier).reconnect());
    } else {
      actionLabel = null;
      action = null;
    }
    return SingleChildScrollView(
      child: EmptyState(
        key: const Key('connection.empty'),
        icon: switch (face) {
          ConnectionFace.unreachable => Icons.wifi_off_rounded,
          ConnectionFace.unsupported => Icons.system_update_alt_rounded,
          ConnectionFace.revoked ||
          ConnectionFace.identityLost ||
          ConnectionFace.computerChanged =>
            Icons.link_off,
          _ => Icons.cloud_off_outlined,
        },
        title: presentation.title!,
        detail: presentation.detail,
        compactDetail: switch (face) {
          ConnectionFace.unreachable when presentation.away =>
            presentation.detail,
          ConnectionFace.unreachable when presentation.turnOnVpn =>
            l10n.unreachableAwayDetail,
          ConnectionFace.unreachable => l10n.unreachableCompactDetail,
          _ => presentation.detail,
        },
        tips: tips,
        actionLabel: actionLabel,
        onAction: action,
        compact: compact,
        tone: presentation.needsPairing ? context.totum.stError : null,
      ),
    );
  }
}
