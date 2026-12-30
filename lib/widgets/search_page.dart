// Cercare un lavoro: si scrive in alto e sotto si vede chi corrisponde, anche
// fra i lavori fermi e nei progetti chiusi.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/l10n.dart';
import '../logic/session_mapping.dart';
import '../logic/project_groups.dart';
import '../logic/work_search.dart';
import '../models/models.dart';
import '../state/totum_store.dart';
import '../theme/totum_theme.dart';
import 'agent_logo.dart';
import 'project_title.dart';
import 'status_dot.dart';

/// Quanti lavori recenti si propongono prima di scrivere.
const int _recent = 5;

class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key, required this.onClose});

  final VoidCallback onClose;

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  final TextEditingController _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _open(String id) {
    // La tastiera non resta sopra il lavoro.
    FocusScope.of(context).unfocus();
    ref.read(totumProvider.notifier)
      ..buzz()
      ..setSheet(DetailSheet(id));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.totum;
    final type = context.type;
    final l10n = context.l10n;
    final sessions = ref.watch(totumProvider.select((st) => st.sessions));
    final words = searchWords(_text.text);
    final found = words.isEmpty
        ? <FoundWork>[
            for (final s in ([...sessions]..sort(compareSessions)).take(_recent))
              FoundWork(s),
          ]
        : searchWorks(sessions, _text.text);
    Widget row(FoundWork work, {bool grouped = false}) => _FoundRow(
      key: Key('search.${work.session.id}'),
      work: work,
      words: words,
      grouped: grouped,
      onTap: () => _open(work.session.id),
    );
    return Material(
      color: colors.background,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: _field(context),
              ),
              Expanded(
                child: found.isEmpty && words.isNotEmpty
                    ? Padding(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                        child: Semantics(
                          liveRegion: true,
                          child: Text(
                            l10n.searchNoWorks(_text.text.trim()),
                            style: TotumFonts.sans(
                              fontSize: type.body,
                              height: 1.35,
                              color: colors.mutedForeground,
                            ),
                          ),
                        ),
                      )
                    : ListView(
                        padding: EdgeInsets.fromLTRB(
                          12,
                          0,
                          12,
                          12 + MediaQuery.paddingOf(context).bottom,
                        ),
                        children: [
                          if (words.isEmpty && found.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
                              child: Semantics(
                                header: true,
                                child: Text(
                                  l10n.searchRecent,
                                  style: TotumFonts.sans(
                                    fontSize: type.small,
                                    fontWeight: FontWeight.w600,
                                    color: colors.mutedForeground,
                                  ),
                                ),
                              ),
                            ),
                          if (words.isEmpty)
                            for (final work in found) row(work)
                          else
                            // I progetti nell'ordine del loro lavoro migliore.
                            for (final name in <String>{
                              for (final work in found) work.session.project,
                            }) ...[
                              ProjectTitle(
                                key: Key('search.project.$name'),
                                name: name,
                                title: name.isEmpty
                                    ? null
                                    : markedSpan(context, name, words),
                                count: found
                                    .where((it) => it.session.project == name)
                                    .length,
                                agents: agentsOf(sessions, name),
                              ),
                              for (final work in found)
                                if (work.session.project == name)
                                  row(work, grouped: true),
                              const SizedBox(height: 6),
                            ],
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(BuildContext context) {
    final colors = context.totum;
    final l10n = context.l10n;
    final style = TotumFonts.sans(
      fontSize: context.type.reading,
      color: colors.foreground,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: colors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          children: [
            IconButton(
              key: const Key('search.close'),
              tooltip: l10n.actionClose,
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              icon: Icon(Icons.arrow_back_rounded, color: colors.foreground),
              onPressed: widget.onClose,
            ),
            Expanded(
              child: TextField(
                key: const Key('search.text'),
                controller: _text,
                autofocus: true,
                onChanged: (_) => setState(() {}),
                textInputAction: TextInputAction.search,
                style: style,
                decoration: InputDecoration(
                  isCollapsed: true,
                  border: InputBorder.none,
                  hintText: l10n.searchWorks,
                  hintMaxLines: 1,
                  hintStyle: style.copyWith(color: colors.mutedForeground),
                ),
              ),
            ),
            if (_text.text.isNotEmpty)
              IconButton(
                key: const Key('search.clear'),
                tooltip: l10n.filterClear,
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                icon: Icon(Icons.close_rounded, color: colors.mutedForeground),
                onPressed: () => setState(_text.clear),
              )
            else
              const SizedBox(width: 12),
          ],
        ),
      ),
    );
  }
}

/// [text] con ciò che si cerca in risalto.
TextSpan markedSpan(BuildContext context, String text, List<String> words) {
  final mark = TextStyle(
    color: context.totum.accentInk,
    fontWeight: FontWeight.w700,
  );
  final spans = <TextSpan>[];
  var from = 0;
  for (final (start, end) in marksIn(text, words)) {
    spans
      ..add(TextSpan(text: text.substring(from, start)))
      ..add(TextSpan(text: text.substring(start, end), style: mark));
    from = end;
  }
  spans.add(TextSpan(text: text.substring(from)));
  return TextSpan(children: spans);
}

class _FoundRow extends ConsumerWidget {
  const _FoundRow({
    super.key,
    required this.work,
    required this.words,
    required this.grouped,
    required this.onTap,
  });

  final FoundWork work;
  final List<String> words;

  /// Sotto il titolo del progetto, che lo dice già.
  final bool grouped;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.totum;
    final type = context.type;
    final l10n = context.l10n;
    final s = work.session;
    final snippet = work.snippet;
    final place = <String>[
      s.sessionName,
      sessionUpdatedLabel(l10n, s, nowMs: ref.read(commandClockProvider)()),
      if (!grouped && s.title != null && s.project.isNotEmpty) s.project,
    ].join(' · ');
    final quiet = TotumFonts.sans(
      fontSize: type.small,
      height: 1.35,
      color: colors.mutedForeground,
    );
    Widget marked(String text, TextStyle style, int lines) => Text.rich(
      markedSpan(context, text, words),
      maxLines: lines,
      overflow: TextOverflow.ellipsis,
      style: style,
    );

    return Semantics(
      button: true,
      label: <String>[
        s.headline(l10n),
        s.displayStatusLabel(l10n, nowMs: ref.read(commandClockProvider)()),
        place,
        ?snippet,
      ].join('. '),
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 9, 14, 9),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AgentLogo(agent: s.agent, name: s.sessionName),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    marked(
                      s.headline(l10n),
                      TotumFonts.sans(
                        fontSize: type.title,
                        fontWeight: FontWeight.w500,
                        height: 1.25,
                        letterSpacing: -0.17,
                        color: colors.foreground,
                      ),
                      2,
                    ),
                    const SizedBox(height: 2),
                    marked(place, quiet, 1),
                    if (snippet != null) ...[
                      const SizedBox(height: 2),
                      marked(snippet, quiet, 2),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 10),
              SessionDot(session: s, fontSize: type.title, lineHeight: 1.25),
            ],
          ),
        ),
      ),
    );
  }
}
