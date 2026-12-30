// «Affida» (AD-059, AD-089): che cosa serve, a parole proprie o a voce, a chi
// e dove. L'elenco dei progetti arriva da `listProjects` e vive solo in
// memoria (TB-15); dove non si può avviare la pagina dice perché.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/l10n.dart';
import '../logic/dictation_messages.dart';
import '../logic/user_messages.dart' show UserMessage, newProjectRefusedMessage;
import '../logic/start_session.dart';
import '../models/models.dart';
import '../protocol/protocol_models.dart';
import '../state/totum_store.dart';
import '../theme/totum_theme.dart';
import '../voice/dictation_controller.dart';
import '../voice/voice_command.dart';
import 'agent_logo.dart';
import 'connection_states.dart';
import 'page_key.dart';
import 'pick_page.dart';
import 'short_keyboard.dart';
import 'voice_lines.dart';

/// Quanti agenti si vedono senza aprire l'elenco: con uno in più ci stanno
/// tutti, e «Altri» non serve.
const int _fewAgents = 3;
const int _fewProjects = 5;

class HandOffPage extends ConsumerStatefulWidget {
  const HandOffPage({super.key, this.topHeight, this.hingeHeight = 0});

  /// Sul pieghevole socchiuso: si scrive sopra la piega, si sceglie sotto.
  final double? topHeight;
  final double hingeHeight;

  @override
  ConsumerState<HandOffPage> createState() => _HandOffPageState();
}

class _HandOffPageState extends ConsumerState<HandOffPage> {
  final TextEditingController _text = TextEditingController();
  final TextEditingController _name = TextEditingController();
  late final TextTouch _touch;

  @override
  void initState() {
    super.initState();
    _touch = TextTouch(_text, _touched);
  }

  /// Chi tocca il testo vuole correggerlo: si smette di ascoltare.
  void _touched() => ref.read(dictationProvider.notifier).typed();

  /// L'ordine con cui la pagina si è aperta: chi lavora intanto non sposta i
  /// tasti sotto il dito. Ciò che arriva dopo sta in fondo.
  List<String> _agents = const <String>[];
  final Map<String, List<String>> _projects = <String, List<String>>{};

  /// Dove si legge com'è andata.
  final GlobalKey _news = GlobalKey();

  @override
  void dispose() {
    _poll?.cancel();
    _touch.dispose();
    _text.dispose();
    _name.dispose();
    super.dispose();
  }

  /// Finché manca qualcosa che si sceglie sul computer lo si richiede da sé:
  /// il computer non avvisa di una cartella approvata.
  Timer? _poll;

  void _waitForComputer(bool waiting) {
    if (!waiting) {
      _poll?.cancel();
      _poll = null;
      return;
    }
    _poll ??= Timer.periodic(const Duration(seconds: 5), (_) {
      final life = WidgetsBinding.instance.lifecycleState;
      if (life != null && life != AppLifecycleState.resumed) return;
      unawaited(
        ref
            .read(totumProvider.notifier)
            .refreshProjects(force: true, quiet: true),
      );
    });
  }

  static List<String> _keep(List<String> shown, List<String> now) => <String>[
    ...shown.where(now.contains),
    ...now.where((id) => !shown.contains(id)),
  ];

  static List<String> _first(List<String> all, String id) => <String>[
    id,
    ...all.where((other) => other != id),
  ];

  /// Il nome del progetto nuovo, o perché non si può creare.
  final GlobalKey _making = GlobalKey();

  void _showNews() => _show(_news, 0.05);

  /// Ciò che si deve sapere non resta fuori vista.
  void _show(GlobalKey what, double alignment) =>
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final there = what.currentContext;
        if (there != null && there.mounted) {
          unawaited(Scrollable.ensureVisible(there, alignment: alignment));
        }
      });

  void _choose({String? agent, String? project}) {
    final notifier = ref.read(totumProvider.notifier);
    notifier.buzz();
    notifier.setStartDraft(
      ref
          .read(totumProvider)
          .startDraft
          .copyWith(
            productId: agent,
            projectId: project,
            inExisting: project != null,
          ),
    );
  }

  void _chooseNew() {
    final notifier = ref.read(totumProvider.notifier);
    final draft = ref.read(totumProvider).startDraft;
    notifier.buzz();
    notifier.setStartDraft(draft.copyWith(newName: draft.newName ?? _name.text));
    _show(_making, 1);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(totumProvider);
    final notifier = ref.read(totumProvider.notifier);
    final draft = state.startDraft;
    if (_text.text != draft.prompt) {
      _text.value = TextEditingValue(
        text: draft.prompt,
        selection: TextSelection.collapsed(offset: draft.prompt.length),
      );
    }
    final newName = draft.newName;
    if (newName != null && _name.text != newName) {
      _name.value = TextEditingValue(
        text: newName,
        selection: TextSelection.collapsed(offset: newName.length),
      );
    }

    ref.listen(totumProvider.select((st) => st.startNotice), (_, notice) {
      if (notice != null) _showNews();
    });
    ref.listen(dictationProvider.select((voice) => _troubleOf(voice) != null), (
      _,
      trouble,
    ) {
      if (trouble) _showNews();
    });

    final catalog = state.projects;
    _agents = _keep(_agents, agentsByUse(catalog, state.sessions));
    // Ciò che scompare dall'elenco non resta scelto. Passando la risposta di
    // un agente se ne propone un altro.
    final agent = _agents.contains(draft.productId)
        ? draft.productId
        : _agents.where((id) => id != draft.passedFrom).firstOrNull ??
              _agents.firstOrNull;
    final offered = agent == null
        ? const <ProjectSummary>[]
        : projectsByUse(catalog, agent, state.sessions);
    final byId = <String, ProjectSummary>{
      for (final project in offered) project.projectId: project,
    };
    if (agent != null) {
      _projects[agent] = _keep(
        _projects[agent] ?? const <String>[],
        byId.keys.toList(),
      );
    }
    final order = _projects[agent] ?? const <String>[];
    final making = catalog.newProjects;
    _waitForComputer(
      catalog.status == ProjectCatalogStatus.ready &&
          (catalog.projects.isEmpty || !(making?.approved ?? true)),
    );
    // Dove non c'è altro posto, il progetto nuovo è già scelto.
    final project = making != null && newName != null
        ? null
        : byId[draft.projectId] ?? byId[order.firstOrNull];
    if (agent != null && _agents.indexOf(agent) >= _fewAgents) {
      _agents = _first(_agents, agent);
    }
    if (project != null && order.indexOf(project.projectId) >= _fewProjects) {
      _projects[agent!] = _first(order, project.projectId);
    }

    final hint = _hint(state);
    final dictation = ref.watch(dictationProvider);
    final hearing =
        dictation.target is StartTarget &&
        (dictation.phase == DictationPhase.listening ||
            dictation.phase == DictationPhase.preparing);
    final typing = ShortKeyboard.of(context);
    final low = MediaQuery.sizeOf(context).height < 560;

    final writing = _WhatField(
      controller: _text,
      hearing: hearing,
      asks: speaksCommands(dictation.localeId),
      low: low,
      onTouch: _touched,
      onChanged: (value) {
        ref.read(dictationProvider.notifier).typed();
        notifier.setStartDraft(
          draft.copyWith(prompt: value, clearPassedFrom: value.trim().isEmpty),
        );
      },
    );
    final news = _HandOffNews(key: _news);
    final choices = <Widget>[
      if (hint != null)
        hint
      else ...[
        _Heading(l10n.handOffWho),
        _agentTiles(agent),
        const SizedBox(height: 22),
        _Heading(l10n.handOffWhere),
        if (project == null && making == null)
          _Quiet(l10n.hintNoProjectForAgent(agentDisplayName(agent!)))
        else
          _projectPills(
            byId,
            _projects[agent]!,
            project?.projectId,
            canMake: making != null,
          ),
        if (project == null && making != null) ...[
          const SizedBox(height: 12),
          KeyedSubtree(
            key: _making,
            child: making.approved
                ? _NameField(
                    controller: _name,
                    onChanged: (value) =>
                        notifier.setStartDraft(draft.copyWith(newName: value)),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 10,
                    children: [
                      // Prima ciò che c'è già: di solito si cerca quello.
                      if (catalog.projects.isEmpty)
                        _Hint(
                          icon: Icons.folder_off_outlined,
                          text: l10n.hintEmptyProjectList,
                        ),
                      NoticeCard(
                        message: newProjectRefusedMessage(
                          NewProjectRefusal.notApproved,
                        ),
                        tone: NoticeTone.uncertain,
                      ),
                      _Quiet(l10n.hintUpdatesItself),
                    ],
                  ),
          ),
        ],
        if (catalog.truncated) ...[
          const SizedBox(height: 10),
          _Quiet(l10n.hintTruncatedProjectList),
        ],
        const SizedBox(height: 14),
        _Quiet(
          <String>[
            l10n.startConfirmDetail,
            if (agent != null)
              l10n.handOffStartsAlone(agentDisplayName(agent)),
          ].join(' '),
        ),
      ],
    ];
    final bar = _HandOffBar(
      agent: agent,
      project: project?.projectId,
      newName: project == null && (making?.approved ?? false) ? newName : null,
      ready: hint == null && !state.startBusy,
      hearing: hearing,
    );
    final title = PageTitle(
      title: l10n.handOffTitle,
      onClose: notifier.closeSheet,
    );
    Widget scroll(List<Widget> children) => SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ),
    );

    final top = widget.topHeight;
    return DictationGuard(
      child: ColoredBox(
        key: const Key('hand-off'),
        color: context.totum.background,
        child: top == null
            ? Column(
                children: [
                  if (!typing) title,
                  // Con la testata che va via il campo deve restare lo stesso, o
                  // perde il fuoco e la tastiera si richiude.
                  Expanded(
                    key: const ValueKey<String>('hand-off.body'),
                    child: scroll([
                      news,
                      writing,
                      const SizedBox(height: 22),
                      ...choices,
                    ]),
                  ),
                  if (!typing) bar,
                ],
              )
            : Column(
                children: [
                  SizedBox(
                    height: top,
                    child: Column(
                      children: [title, Expanded(child: scroll([writing]))],
                    ),
                  ),
                  Container(
                    height: widget.hingeHeight,
                    color: context.totum.hinge,
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Expanded(
                          child: scroll([
                            const SizedBox(height: 10),
                            news,
                            ...choices,
                          ]),
                        ),
                        if (!typing) bar,
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  /// Perché da qui adesso non si può affidare nulla; `null` se si può. Prima
  /// il canale, poi i permessi: senza stream i grant non sono attuali.
  Widget? _hint(TotumState state) {
    final l10n = context.l10n;
    final notifier = ref.read(totumProvider.notifier);
    final known = state.hubName?.trim() ?? '';
    final computer = known.isEmpty ? l10n.computerShortGeneric : known;
    final catalog = state.projects;
    if (state.connectionState != ConnectionLifecycleState.streaming ||
        catalog.status == ProjectCatalogStatus.offline) {
      return _Hint(
        icon: Icons.cloud_off_rounded,
        text:
            '${l10n.hintNotConnectedToHub(computer)} ${l10n.hintComputerAsleep}',
      );
    }
    final unavailable = explainStartUnavailable(state.grants);
    if (unavailable != null) {
      return _Hint(icon: Icons.lock_outline_rounded, text: unavailable(l10n));
    }
    if (catalog.status == ProjectCatalogStatus.failed) {
      return _Hint(
        icon: Icons.cloud_off_rounded,
        text: l10n.hintProjectsFailed(computer),
        action: l10n.actionRetry,
        onAction: () => notifier.refreshProjects(force: true),
      );
    }
    if (catalog.status != ProjectCatalogStatus.ready) {
      return _Hint(icon: Icons.sync_rounded, text: l10n.hintLoadingProjects);
    }
    if (_agents.isEmpty) {
      return _Hint(
        icon: Icons.folder_off_outlined,
        text: '${l10n.hintEmptyProjectList} ${l10n.hintUpdatesItself}',
      );
    }
    return null;
  }

  Widget _agentTiles(String? agent) {
    final all = _agents.length <= _fewAgents + 1;
    final shown = all ? _agents : _agents.take(_fewAgents).toList();
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          for (final id in shown)
            Expanded(
              child: _AgentChoice(
                key: Key('new-task.agent.$id'),
                label: agentDisplayName(id),
                mark: AgentLogo(
                  agent: logoForProductId(id),
                  name: agentDisplayName(id),
                  size: 34,
                ),
                chosen: id == agent,
                onTap: () => _choose(agent: id),
              ),
            ),
          if (!all)
            Expanded(
              child: _AgentChoice(
                key: const Key('new-task.agent.more'),
                label: context.l10n.othersCount(_agents.length - _fewAgents),
                mark: Icon(
                  Icons.more_horiz_rounded,
                  size: 34,
                  color: context.totum.foreground,
                ),
                onTap: () => unawaited(
                  PickPage.open(
                    context,
                    PickPage(
                      title: context.l10n.handOffWho,
                      chosen: <String>{?agent},
                      items: [
                        for (final id in _agents)
                          PickItem(
                            id: id,
                            label: agentDisplayName(id),
                            leading: AgentLogo(
                              agent: logoForProductId(id),
                              name: agentDisplayName(id),
                            ),
                          ),
                      ],
                      onPick: (id) => _choose(agent: id),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _projectPills(
    Map<String, ProjectSummary> byId,
    List<String> order,
    String? chosen, {
    required bool canMake,
  }) {
    final all = order.length <= _fewProjects + 1;
    final shown = all ? order : order.take(_fewProjects);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        if (canMake)
          PickPill(
            key: const Key('new-task.project.new'),
            label: context.l10n.newProject,
            chosen: chosen == null,
            onTap: _chooseNew,
          ),
        for (final id in shown)
          PickPill(
            key: Key('new-task.project.$id'),
            label: byId[id]!.displayName,
            chosen: id == chosen,
            onTap: () => _choose(project: id),
          ),
        if (!all)
          PickPill(
            key: const Key('new-task.project.more'),
            label: context.l10n.allCount(order.length),
            quiet: true,
            onTap: () => unawaited(
              PickPage.open(
                context,
                PickPage(
                  title: context.l10n.handOffWhere,
                  chosen: <String>{?chosen},
                  items: [
                    for (final id in order)
                      PickItem(id: id, label: byId[id]!.displayName),
                  ],
                  onPick: (id) => _choose(project: id),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _WhatField extends StatelessWidget {
  const _WhatField({
    required this.controller,
    required this.hearing,
    required this.asks,
    required this.low,
    required this.onTouch,
    required this.onChanged,
  });

  final TextEditingController controller;
  final bool hearing;

  /// A voce si può anche chiedere di vedere dei lavori.
  final bool asks;
  final bool low;
  final VoidCallback onTouch;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.totum;
    final l10n = context.l10n;
    OutlineInputBorder edge(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(20),
      borderSide: BorderSide(color: color, width: 2),
    );
    final style = TotumFonts.sans(
      fontSize: 21,
      height: 1.35,
      fontWeight: FontWeight.w500,
      color: colors.foreground,
    );
    return Semantics(
      label: l10n.handOffTitle,
      child: TextField(
        key: const Key('new-task.prompt'),
        controller: controller,
        minLines: low ? 3 : 5,
        maxLines: low ? 3 : 8,
        maxLength: maxReplyTextChars,
        textCapitalization: TextCapitalization.sentences,
        style: style,
        decoration: InputDecoration(
          hintText: hearing
              ? (asks ? l10n.voiceListeningOrAsk : l10n.voiceListeningPrompt)
              : l10n.handOffHint,
          hintMaxLines: low ? 3 : 5,
          hintStyle: style.copyWith(color: colors.mutedForeground),
          counterText: '',
          filled: true,
          fillColor: colors.card,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
          enabledBorder: edge(hearing ? colors.accentInk : Colors.transparent),
          focusedBorder: edge(hearing ? colors.accentInk : colors.border),
        ),
        onTap: onTouch,
        onChanged: onChanged,
      ),
    );
  }
}

/// Il nome del progetto nuovo (AD-093). Ciò che una cartella non accetta non si
/// scrive; il resto lo decide il computer.
class _NameField extends StatelessWidget {
  const _NameField({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.totum;
    final style = TotumFonts.sans(
      fontSize: context.type.body,
      fontWeight: FontWeight.w500,
      color: colors.foreground,
    );
    OutlineInputBorder edge(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: color, width: 2),
    );
    return TextField(
      key: const Key('new-task.name'),
      controller: controller,
      maxLength: 64,
      textCapitalization: TextCapitalization.sentences,
      textInputAction: TextInputAction.done,
      inputFormatters: [
        FilteringTextInputFormatter.deny(RegExp(r'[/\\:*?"<>|\x00-\x1F]')),
      ],
      style: style,
      decoration: InputDecoration(
        labelText: context.l10n.newProjectName,
        labelStyle: style.copyWith(color: colors.mutedForeground),
        hintText: context.l10n.newProjectHint,
        hintStyle: style.copyWith(color: colors.mutedForeground),
        counterText: '',
        filled: true,
        fillColor: colors.card,
        enabledBorder: edge(colors.border),
        focusedBorder: edge(colors.accentInk),
      ),
      onChanged: onChanged,
    );
  }
}

class _AgentChoice extends StatelessWidget {
  const _AgentChoice({
    super.key,
    required this.label,
    required this.mark,
    required this.onTap,
    this.chosen = false,
  });

  final String label;
  final Widget mark;
  final bool chosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.totum;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: BorderSide(
        width: 2,
        color: chosen ? colors.accentInk : Colors.transparent,
      ),
    );
    return Semantics(
      button: true,
      selected: chosen,
      child: Material(
        color: colors.card,
        shape: shape,
        child: InkWell(
          customBorder: shape,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(4, 13, 4, 11),
            child: Column(
              spacing: 7,
              children: [
                ExcludeSemantics(child: mark),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TotumFonts.sans(
                    fontSize: 13,
                    height: 1.15,
                    fontWeight: FontWeight.w600,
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

/// In basso, dove arriva il pollice: il microfono e «Affida a…».
/// Perché la dettatura di questa pagina non va; `null` se va.
UserMessage? _troubleOf(DictationState dictation) =>
    dictation.target is! StartTarget
    ? null
    : dictation.failure != null
    ? dictationFailureMessage(dictation.failure!)
    : dictation.blockedBy != null
    ? dictationBlockedMessage(dictation.blockedBy!)
    : null;

/// Com'è andata: scorre con la pagina, perché su uno schermo piccolo un avviso
/// lungo accanto ai tasti li spingerebbe fuori.
class _HandOffNews extends ConsumerWidget {
  const _HandOffNews({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notice = ref.watch(totumProvider.select((st) => st.startNotice));
    final dictation = ref.watch(dictationProvider);
    final trouble = _troubleOf(dictation);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (notice != null) ...[
          StartNoticeCard(notice: notice),
          const SizedBox(height: 14),
        ],
        if (trouble != null) ...[
          VoiceTrouble(
            message: trouble,
            settings: dictation.settingsCanHelp,
            settingsFailed: dictation.settingsFailed,
          ),
          const SizedBox(height: 14),
        ],
      ],
    );
  }
}

class _HandOffBar extends ConsumerWidget {
  const _HandOffBar({
    required this.agent,
    required this.project,
    required this.newName,
    required this.ready,
    required this.hearing,
  });

  final String? agent;
  final String? project;

  /// Il nome del progetto da creare, se si lavora in uno nuovo.
  final String? newName;
  final bool ready;
  final bool hearing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.totum;
    final l10n = context.l10n;
    final notifier = ref.read(totumProvider.notifier);
    final voice = ref.read(dictationProvider.notifier);
    final dictation = ref.watch(dictationProvider);
    final prompt = ref.watch(
      totumProvider.select((st) => st.startDraft.prompt),
    );
    final empty = prompt.trim().isEmpty;
    final to = agent;
    final where = project;
    final named = newName?.trim() ?? '';
    final goes =
        ready &&
        !hearing &&
        !empty &&
        to != null &&
        (where != null || named.isNotEmpty);
    final loudMic = hearing || empty;
    final inset = MediaQuery.paddingOf(context).bottom;
    return Container(
      alignment: Alignment.center,
      padding: EdgeInsets.fromLTRB(14, 10, 14, inset > 14 ? inset : 14),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            if (hearing) DictationPrivacyLine(onDevice: dictation.onDevice),
            Row(
              spacing: 10,
              children: [
                PageKey(
                  key: const Key('new-task.dictate'),
                  semanticLabel: hearing
                      ? l10n.semanticEndListening
                      : l10n.semanticDictateInstruction,
                  icon: hearing ? Icons.stop_rounded : Icons.mic_none_rounded,
                  iconSize: 27,
                  accent: loudMic,
                  width: 60,
                  minHeight: 60,
                  radius: 30,
                  target: hearing,
                  onTap: () {
                    notifier.buzz();
                    unawaited(
                      hearing
                          ? voice.stopListening()
                          : voice.dictate(const StartTarget()),
                    );
                  },
                ),
                Expanded(
                  child: PageKey(
                    key: const Key('new-task.start'),
                    label: to == null
                        ? l10n.actionHandOff
                        : l10n.handOffTo(agentDisplayName(to)),
                    accent: goes,
                    ink: goes ? null : colors.mutedForeground,
                    minHeight: 60,
                    radius: 30,
                    weight: FontWeight.w700,
                    oneLine: true,
                    target: '$to/$where/${newName != null}',
                    onTap: goes
                        ? () => unawaited(
                            where != null
                                ? notifier.startSession(
                                    productId: to,
                                    projectId: where,
                                    prompt: prompt,
                                  )
                                : notifier.startInNewProject(
                                    productId: to,
                                    name: named,
                                    prompt: prompt,
                                  ),
                          )
                        : null,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// La ricevuta di un avvio: ciò che ha detto il computer, e che cosa si può
/// fare.
class StartNoticeCard extends ConsumerWidget {
  const StartNoticeCard({super.key, required this.notice});

  final StartNotice notice;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final notifier = ref.read(totumProvider.notifier);
    final (followed, open) = ref.watch(
      totumProvider.select(
        (st) => (
          st.startBusy,
          notice.sessionId != null &&
              st.sessions.any((s) => s.id == notice.sessionId),
        ),
      ),
    );
    return Column(
      key: const Key('new-task.receipt'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Semantics(
          liveRegion: true,
          child: NoticeCard(
            message: notice.message,
            tone: noticeTone(
              state: notice.state,
              isError: notice.isError,
              isUncertain: notice.isUncertain,
            ),
          ),
        ),
        if (open)
          PageKey(
            label: l10n.actionOpenSession,
            onTap: () => notifier.setSheet(DetailSheet(notice.sessionId!)),
          )
        else if (notice.isSettled)
          PageKey(
            semanticLabel: l10n.semanticCloseStartNotice,
            label: l10n.actionClose,
            onTap: notifier.dismissStartNotice,
          )
        // La scadenza è passata senza un esito: lo si può chiedere ancora.
        else if (!followed)
          PageKey(label: l10n.actionCheckAgain, onTap: notifier.consultStart),
      ],
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 9),
    child: Semantics(
      header: true,
      child: Text(
        text,
        style: TotumFonts.sans(
          fontSize: context.type.body,
          height: 1.25,
          fontWeight: FontWeight.w600,
          color: context.totum.foreground,
        ),
      ),
    ),
  );
}

class _Quiet extends StatelessWidget {
  const _Quiet(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: TotumFonts.sans(
      fontSize: context.type.small,
      height: 1.4,
      color: context.totum.mutedForeground,
    ),
  );
}

class _Hint extends StatelessWidget {
  const _Hint({
    required this.icon,
    required this.text,
    this.action,
    this.onAction,
  });

  final IconData icon;
  final String text;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final colors = context.totum;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              Icon(icon, size: 22, color: colors.mutedForeground),
              Expanded(
                child: Text(
                  text,
                  style: TotumFonts.sans(
                    fontSize: context.type.body,
                    height: 1.4,
                    color: colors.foreground,
                  ),
                ),
              ),
            ],
          ),
          if (action != null) PageKey(label: action, onTap: onAction),
        ],
      ),
    );
  }
}
