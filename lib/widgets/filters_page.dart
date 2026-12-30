import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/l10n.dart';
import '../logic/work_filter.dart';
import '../models/models.dart';
import '../state/totum_store.dart';
import '../theme/totum_theme.dart';
import 'agent_logo.dart';
import 'page_key.dart';
import 'pick_page.dart';

/// Quante pillole stanno sotto gli occhi prima di «Tutti».
const int _fewPills = 6;

String phaseLabel(AppLocalizations l10n, WorkPhase phase) => switch (phase) {
  WorkPhase.waiting => l10n.phaseWaiting,
  WorkPhase.working => l10n.phaseWorking,
  WorkPhase.done => l10n.phaseDone,
  WorkPhase.stopped => l10n.phaseStopped,
};

/// Che cosa lascia passare [filter], a parole.
String filterLabel(AppLocalizations l10n, WorkFilter filter) => <String>[
  ...filter.agents,
  for (final phase in WorkPhase.values)
    if (filter.phases.contains(phase))
      switch (phase == WorkPhase.waiting ? filter.asks : null) {
        Status.approval => l10n.filterApprovals,
        Status.input => l10n.filterQuestions,
        _ => phaseLabel(l10n, phase),
      },
  ...filter.projects,
].join(', ');

/// I filtri a tutta pagina, che scorrono in verticale. Ogni tocco vale subito:
/// il tasto in basso dice quanti lavori restano e torna all'elenco.
class FiltersPage extends ConsumerStatefulWidget {
  const FiltersPage({super.key, required this.onClose});

  final VoidCallback onClose;

  @override
  ConsumerState<FiltersPage> createState() => _FiltersPageState();
}

class _FiltersPageState extends ConsumerState<FiltersPage> {
  /// L'ordine di quando si è aperta la pagina: una pillola non si sposta
  /// mentre la si tocca. I nomi arrivati dopo si aggiungono in fondo.
  List<String> _agents = const <String>[];
  List<String> _projects = const <String>[];

  static List<String> _keep(
    List<String> before,
    List<String> now,
    Set<String> chosen,
  ) => <String>{
    ...before.where((name) => now.contains(name) || chosen.contains(name)),
    ...now,
    ...chosen,
  }.toList();

  /// I primi, più quelli scelti che starebbero fuori.
  static List<String> _shown(List<String> names, Set<String> chosen) =>
      <String>[
        for (final (index, name) in names.indexed)
          if (index < _fewPills || chosen.contains(name)) name,
      ];

  @override
  Widget build(BuildContext context) {
    final colors = context.totum;
    final l10n = context.l10n;
    final (sessions, filter, shown) = ref.watch(
      totumProvider.select((st) => (st.sessions, st.filter, st.visible.length)),
    );
    final notifier = ref.read(totumProvider.notifier);
    _agents = _keep(_agents, agentsIn(sessions), filter.agents);
    _projects = _keep(_projects, projectsIn(sessions), filter.projects);
    int count(bool Function(Session) test) => sessions.where(test).length;
    int ofAgent(String name) => count((s) => s.sessionName == name);
    AgentId markOf(String name) =>
        sessions.where((s) => s.sessionName == name).firstOrNull?.agent ??
        AgentId.homun;

    final groups = <(String, Widget)>[
      if (_agents.isNotEmpty)
        (
          l10n.filterAgent,
          _Pills(
            children: [
              for (final name in _shown(_agents, filter.agents))
                PickPill(
                  key: Key('filters.agent.$name'),
                  label: name,
                  trailing: '${ofAgent(name)}',
                  leading: AgentLogo(agent: markOf(name), name: name, size: 24),
                  chosen: filter.agents.contains(name),
                  onTap: () => notifier.setFilter(filter.toggleAgent(name)),
                ),
              if (_agents.length > _fewPills)
                PickPill(
                  key: const Key('filters.agent.all'),
                  label: l10n.allCount(_agents.length),
                  quiet: true,
                  onTap: () => _pick(
                    title: l10n.filterAgent,
                    chosen: filter.agents,
                    items: [
                      for (final name in _agents)
                        PickItem(
                          id: name,
                          label: name,
                          detail: l10n.worksCount(ofAgent(name)),
                          leading: AgentLogo(agent: markOf(name), name: name),
                        ),
                    ],
                    toggle: (now, name) => now.toggleAgent(name),
                  ),
                ),
            ],
          ),
        ),
      (
        l10n.filterStage,
        _Phases(
          chosen: filter.phases,
          countOf: (phase) => count((s) => phaseOf(s) == phase),
          onTap: (phase) => notifier.setFilter(filter.togglePhase(phase)),
        ),
      ),
      if (_projects.isNotEmpty)
        (
          l10n.filterProject,
          _Pills(
            children: [
              for (final name in _shown(_projects, filter.projects))
                PickPill(
                  key: Key('filters.project.$name'),
                  label: name,
                  chosen: filter.projects.contains(name),
                  onTap: () => notifier.setFilter(filter.toggleProject(name)),
                ),
              if (_projects.length > _fewPills)
                PickPill(
                  key: const Key('filters.project.all'),
                  label: l10n.allCount(_projects.length),
                  quiet: true,
                  onTap: () => _pick(
                    title: l10n.filterProject,
                    chosen: filter.projects,
                    items: [
                      for (final name in _projects)
                        PickItem(
                          id: name,
                          label: name,
                          detail: l10n.worksCount(
                            count((s) => s.project == name),
                          ),
                        ),
                    ],
                    toggle: (now, name) => now.toggleProject(name),
                  ),
                ),
            ],
          ),
        ),
      (
        l10n.filterOrder,
        _Pills(
          children: [
            for (final order in WorkOrder.values)
              PickPill(
                key: Key('filters.order.${order.name}'),
                label: switch (order) {
                  WorkOrder.recent => l10n.orderRecent,
                  WorkOrder.waiting => l10n.orderWaiting,
                },
                chosen: filter.order == order,
                onTap: () => notifier.setFilter(filter.sortedBy(order)),
              ),
          ],
        ),
      ),
    ];

    final inset = MediaQuery.paddingOf(context).bottom;
    return Material(
      color: colors.background,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PageTitle(title: l10n.filtersTitle, onClose: widget.onClose),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (index, (title, content)) in groups.indexed)
                        ...[
                          Padding(
                            padding: EdgeInsets.only(
                              top: index == 0 ? 8 : 22,
                              bottom: 9,
                            ),
                            child: Semantics(
                              header: true,
                              child: Text(
                                title,
                                style: TotumFonts.sans(
                                  fontSize: context.type.body,
                                  height: 1.25,
                                  fontWeight: FontWeight.w600,
                                  color: colors.foreground,
                                ),
                              ),
                            ),
                          ),
                          content,
                        ],
                    ],
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  14,
                  10,
                  14,
                  inset > 16 ? inset : 16,
                ),
                child: Row(
                  spacing: 10,
                  children: [
                    Expanded(
                      child: PageKey(
                        key: const Key('filters.clear'),
                        label: l10n.filterClear,
                        minHeight: 60,
                        radius: 30,
                        oneLine: true,
                        onTap: () => notifier.setFilter(const WorkFilter()),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: PageKey(
                        key: const Key('filters.show'),
                        label: l10n.showWorksCount(shown),
                        accent: true,
                        minHeight: 60,
                        radius: 30,
                        weight: FontWeight.w700,
                        oneLine: true,
                        onTap: widget.onClose,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _pick({
    required String title,
    required Set<String> chosen,
    required List<PickItem> items,
    required WorkFilter Function(WorkFilter now, String name) toggle,
  }) {
    final notifier = ref.read(totumProvider.notifier);
    unawaited(
      PickPage.open(
        context,
        PickPage(
          title: title,
          many: true,
          chosen: chosen,
          items: items,
          onPick: (name) => notifier.setFilter(
            toggle(ref.read(totumProvider).filter, name),
          ),
        ),
      ),
    );
  }
}

class _Pills extends StatelessWidget {
  const _Pills({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) =>
      Wrap(spacing: 8, runSpacing: 8, children: children);
}

/// Quattro riquadri: il numero grande si legge prima della parola.
class _Phases extends StatelessWidget {
  const _Phases({
    required this.chosen,
    required this.countOf,
    required this.onTap,
  });

  final Set<WorkPhase> chosen;
  final int Function(WorkPhase phase) countOf;
  final ValueChanged<WorkPhase> onTap;

  @override
  Widget build(BuildContext context) {
    Widget row(WorkPhase left, WorkPhase right) => IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Expanded(child: _tile(context, left)),
          Expanded(child: _tile(context, right)),
        ],
      ),
    );
    return Column(
      spacing: 8,
      children: [
        row(WorkPhase.waiting, WorkPhase.working),
        row(WorkPhase.done, WorkPhase.stopped),
      ],
    );
  }

  Widget _tile(BuildContext context, WorkPhase phase) {
    final colors = context.totum;
    final l10n = context.l10n;
    final on = chosen.contains(phase);
    final count = countOf(phase);
    final label = phaseLabel(l10n, phase);
    return Semantics(
      button: true,
      selected: on,
      label: '$label: ${l10n.worksCount(count)}',
      onTap: () => onTap(phase),
      excludeSemantics: true,
      child: Material(
        color: colors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            width: 2,
            color: on ? colors.accentInk : Colors.transparent,
          ),
        ),
        child: InkWell(
          key: Key('filters.phase.${phase.name}'),
          borderRadius: BorderRadius.circular(18),
          onTap: () => onTap(phase),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$count',
                  style: TotumFonts.sans(
                    fontSize: 28,
                    height: 1.1,
                    fontWeight: FontWeight.w700,
                    color: switch (phase) {
                      WorkPhase.waiting => colors.stApproval,
                      WorkPhase.working => colors.stWorking,
                      WorkPhase.done => colors.stDone,
                      WorkPhase.stopped => colors.stError,
                    },
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  label,
                  style: TotumFonts.sans(
                    fontSize: context.type.body,
                    height: 1.25,
                    fontWeight: FontWeight.w500,
                    color: colors.foreground,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
