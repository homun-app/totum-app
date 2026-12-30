// Lo schermo esterno del pieghevole chiuso, da leggere anche da lontano: chi
// aspetta, uno alla volta; poi i lavori, o l'ora se sono tutti fermi; in fondo
// il riepilogo. In carica resta acceso.

import 'dart:async';

import 'package:flutter/foundation.dart' show setEquals;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/l10n.dart';
import '../logic/connection_status.dart';
import '../logic/waiting.dart';
import '../logic/work_filter.dart';
import '../models/models.dart';
import '../state/desk.dart';
import '../state/new_devices.dart';
import '../state/totum_store.dart';
import '../theme/totum_theme.dart';
import '../voice/dictation_controller.dart';
import '../widgets/answered_cards.dart';
import '../widgets/brand.dart';
import '../widgets/desk_theme.dart';
import '../widgets/filters_page.dart' show filterLabel;
import '../widgets/muted_notice.dart' show mutedProvider;
import '../widgets/page_key.dart';
import '../widgets/short_keyboard.dart';
import '../widgets/stable_tap.dart';
import '../widgets/toast_bar.dart';
import '../widgets/ui.dart' show FadedEnd;
import '../widgets/work_card.dart';
import 'desk_board.dart';
import 'desk_summary.dart';
import 'home_view.dart';

/// Le due pagine dopo chi aspetta.
const String _list = '#list';
const String _summary = '#summary';

bool _isWork(String page) => page != _list && page != _summary;

class CoverHome extends ConsumerStatefulWidget {
  const CoverHome({super.key});

  @override
  ConsumerState<CoverHome> createState() => _CoverHomeState();
}

class _CoverHomeState extends ConsumerState<CoverHome> {
  /// Lasciato lì, il filtro se ne va.
  static const Duration _rest = Duration(minutes: 1);

  final WaitingOrder _waiting = WaitingOrder();
  late final AnsweredCards _answered = AnsweredCards(
    onGone: () {
      if (mounted) setState(() {});
    },
  );
  PageController? _pages;

  /// Che cosa si sta guardando: un lavoro che aspetta, o una delle due pagine.
  String _current = _list;
  int _page = 0;

  /// Cresce quando è l'app a cambiare ciò che si vede: le schede rinascono, e
  /// un tocco già partito per quella di prima non vale per la nuova.
  int _turn = 0;
  List<String> _ids = const <String>[];

  /// Scelto dal riepilogo: vale solo qui, e chi aspetta passa lo stesso.
  WorkFilter? _only;
  String _onlyName = '';

  /// Chiesto a voce: se non c'è nulla lo si dice, invece di togliere il filtro.
  bool _asked = false;
  Timer? _forget;

  @override
  void dispose() {
    _forget?.cancel();
    _answered.forget();
    _pages?.dispose();
    super.dispose();
  }

  void _dropPages() {
    _waiting.forget();
    _answered.forget();
    // Le pagine sono ancora a schermo fino alla fine di questo disegno.
    final pages = _pages;
    if (pages != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => pages.dispose());
    }
    _pages = null;
    _ids = const <String>[];
  }

  /// La pagina resta su ciò che si guardava, anche se l'ordine cambia. Se quel
  /// lavoro non aspetta più, al suo posto viene il successivo; e chi comincia
  /// ad aspettare si vede subito, se non si sta guardando un'altra richiesta.
  PageController _follow(List<String> ids) {
    final pages = _pages;
    if (pages == null) {
      final chosen = ref.read(totumProvider).selectedId;
      final at = chosen == null ? -1 : ids.indexOf(chosen);
      _page = at < 0 ? 0 : at;
      _current = ids[_page];
      _ids = ids;
      return _pages = PageController(initialPage: _page);
    }
    final arrived = ids
        .where((id) => _isWork(id) && !_ids.contains(id))
        .firstOrNull;
    if (arrived != null && !_isWork(_current)) _current = arrived;
    final kept = ids.indexOf(_current);
    final page = kept >= 0 ? kept : _page.clamp(0, ids.length - 1);
    if (kept < 0 || page != _page) _turn += 1;
    _current = ids[page];
    _ids = ids;
    _jump(page);
    return pages;
  }

  void _jump(int page) {
    if (page == _page) return;
    _page = page;
    final pages = _pages;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          pages != null &&
          identical(_pages, pages) &&
          pages.hasClients) {
        pages.jumpToPage(_page);
      }
    });
  }

  /// Porta a una pagina senza che un tocco già partito valga lì.
  void _show(String wanted) {
    final at = _ids.indexOf(wanted);
    final page = at < 0 ? _ids.indexOf(_list) : at;
    if (page < 0) return;
    _current = _ids[page];
    if (page == _page) return;
    _turn += 1;
    _jump(page);
  }

  void _turned(int page) {
    if (page == _page || page >= _ids.length) return;
    setState(() {
      _page = page;
      _current = _ids[page];
    });
    // Aprendo il telefono si ritrova lo stesso lavoro.
    if (_isWork(_current)) {
      ref.read(totumProvider.notifier).selectSession(_current);
    }
  }

  void _pick(WorkFilter only, String name, {bool asked = false}) =>
      setState(() {
    _only = only;
    _asked = asked;
    _onlyName = name;
    _wait();
    _show(_list);
  });

  /// A voce: chi aspetta ha già la sua pagina, il resto è un filtro.
  void _answer(WorkFilter filter) {
    if (!filter.active) {
      _clear();
      return setState(() => _show(_list));
    }
    if (setEquals(filter.phases, const <WorkPhase>{WorkPhase.waiting})) {
      final sessions = ref.read(totumProvider).sessions;
      final first = _ids
          .where((id) => sessions.any((s) => s.id == id && filter.lets(s)))
          .firstOrNull;
      if (first != null) {
        _clear();
        return setState(() => _show(first));
      }
    }
    _pick(filter, filterLabel(context.l10n, filter), asked: true);
  }

  void _clear() => setState(() {
    _forget?.cancel();
    _only = null;
  });

  void _wait() {
    _forget?.cancel();
    if (_only == null) return;
    _forget = Timer(_rest, () {
      if (mounted) _clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    // Chi si è aperto, dall'elenco o da un avviso, è chi si ritrova
    // chiudendolo.
    ref.listen(totumProvider.select((st) => openWorkId(st.sheet)), (_, id) {
      if (id != null) setState(() => _show(id));
    });
    ref.listen(askedProvider, (_, asked) {
      if (asked != null) _answer(asked.filter);
    });
    return DeskAwake(
      keepOn: ref.watch(chargingProvider),
      child: DeskTheme(
        type: TextSizeChoice.largest.type,
        child: Listener(
          onPointerDown: (_) => _wait(),
          child: Builder(builder: _content),
        ),
      ),
    );
  }

  /// Le risposte di una domanda devono starci tutte: lettere un po' meno
  /// grandi.
  Widget _large(BuildContext context, Session s, Widget card) =>
      s.questions.isEmpty
      ? card
      : Theme(
          data: Theme.of(context).copyWith(
            extensions: [context.totum, TextSizeChoice.large.type],
          ),
          child: card,
        );

  Widget _content(BuildContext context) {
    final l10n = context.l10n;
    // Il filtro dell'elenco si sceglie a telefono aperto: qui non si vedrebbe.
    final now = ref.watch(totumProvider);
    final state = now.filter.active
        ? now.copyWith(filter: const WorkFilter())
        : now;
    final connection = connectionOf(l10n, state);
    final live =
        connection.face == ConnectionFace.live && !connection.warnsOverList;
    // Sotto la tastiera di una pagina aperta non c'è posto per il resto.
    final typing = ShortKeyboard.of(context);
    // Un telefono nuovo collegato al computer si legge prima di tutto.
    if (!live || ref.watch(newDevicesProvider).isNotEmpty) {
      _dropPages();
      return Column(
        children: [
          if (!typing)
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: ComputerName(),
            ),
          const Expanded(child: FadedEnd(child: HomeList(brief: true))),
          if (!typing) const ToastBar(),
          if (!typing) const _CoverDock(),
        ],
      );
    }
    final nowMs = ref.read(commandClockProvider)();
    final resting = state.resting;
    final split = _waiting.split(
      _answered.hold(state.visible.where((s) => !resting.contains(s)).toList()),
      nowMs: nowMs,
    );
    final waiting = <Session>[...split.sure, ...split.maybe];
    final active = deskSessions(split.others, nowMs: nowMs);
    // Un avviso da leggere vale più del display.
    final notices =
        state.outbox.isNotEmpty ||
        restNotice(l10n, state) != null ||
        showsAccessNotice(state);
    final fresh = <Session>[...waiting, ...active];
    // Letto l'ultimo, il filtro non mostra più nulla: se ne va.
    if (_only case final it?
        when !_asked &&
            !fresh.any(it.lets) &&
            (it.phases.isNotEmpty || !state.sessions.any(it.lets))) {
      _forget?.cancel();
      _only = null;
    }
    final only = _only;
    final rows = only == null
        ? active
        : <Session>[
            ...fresh.where(only.lets),
            // Di un agente si trovano anche i lavori di prima.
            if (only.phases.isEmpty)
              ...only.apply(state.sessions).where((s) => !fresh.contains(s)),
          ];
    final pages = _follow(<String>[
      for (final s in waiting) s.id,
      _list,
      _summary,
    ]);
    final sure = waiting.where((s) => s.needsPerson && !s.requestSent).length;
    final maybe = waiting.where((s) => !s.needsPerson).length;
    return Column(
      children: [
        const SizedBox(height: 2),
        Expanded(
          child: PageView(
            key: const Key('cover.pages'),
            controller: pages,
            onPageChanged: _turned,
            children: [
              for (final s in waiting)
                Padding(
                  key: ValueKey('${s.id}/$_turn'),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: StableTapArea(
                    settle: listTapSettle,
                    child: _large(
                      context,
                      s,
                      WorkCard(session: s, fills: true, desk: true),
                    ),
                  ),
                ),
              if (notices && only == null)
                FadedEnd(
                  key: const Key('cover.others'),
                  child: HomeList(othersOnly: waiting.isNotEmpty, brief: true),
                )
              else
                DeskBoard(sessions: rows, filtered: only != null),
              DeskSummary(
                key: ValueKey('summary/$_turn'),
                sessions: fresh,
                all: state.sessions,
                onPhase: (phase) => phase == WorkPhase.waiting
                    ? setState(() => _show(_ids.first))
                    : _pick(
                        const WorkFilter().togglePhase(phase),
                        switch (phase) {
                          WorkPhase.working => l10n.phaseWorking,
                          WorkPhase.done => l10n.phaseDone,
                          _ => l10n.phaseStopped,
                        },
                      ),
                onAgent: (name) =>
                    _pick(const WorkFilter().toggleAgent(name), name),
              ),
            ],
          ),
        ),
        if (!typing) const ToastBar(),
        if (!typing)
          _CoverDock(
            // Se l'ora è già in grande non si ripete.
            clock:
                _current != _list || notices || rows.isNotEmpty || only != null,
            only: only == null || _current != _list ? null : _onlyName,
            onClear: _clear,
            count: _ids.length,
            at: _page,
            says: !_isWork(_current) || sure + maybe == 0
                ? null
                : sure == 0
                ? l10n.maybeWaitsForYou(maybe)
                : l10n.waitsForYou(sure),
          ),
      ],
    );
  }
}

/// I tasti accanto alle fotocamere: impostazioni e «Affida», l'ora, e quale
/// pagina si guarda.
class _CoverDock extends ConsumerWidget {
  const _CoverDock({
    this.clock = true,
    this.only,
    this.onClear,
    this.count = 0,
    this.at = 0,
    this.says,
  });

  final bool clock;

  /// Il filtro scelto dal riepilogo.
  final String? only;
  final VoidCallback? onClear;

  /// Quante pagine, e quale si guarda.
  final int count;
  final int at;

  /// Quanti aspettano, a parole.
  final String? says;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.totum;
    final l10n = context.l10n;
    final notifier = ref.read(totumProvider.notifier);
    final narrow = coverStrip(MediaQuery.of(context)).free < 200;
    void settings() => notifier.setSheet(const SettingsSheet());
    final text = TotumFonts.sans(
      fontSize: context.type.small,
      fontWeight: FontWeight.w600,
      color: colors.mutedForeground,
    );
    return CoverStrip(
      children: [
        // Accanto alle fotocamere il nome del filtro vuole il suo posto.
        if (only == null)
          Semantics(
            button: true,
            label: l10n.semanticBrandSettings,
            excludeSemantics: true,
            onTap: settings,
            child: GestureDetector(
              key: const Key('home.brand'),
              behavior: HitTestBehavior.opaque,
              onTap: settings,
              child: const SizedBox.square(
                dimension: 48,
                child: Center(child: Mascot(size: 30)),
              ),
            ),
          ),
        PageKey(
          key: const Key('home.new'),
          icon: Icons.mic_none_rounded,
          semanticLabel: l10n.actionHandOff,
          width: 48,
          radius: 24,
          ink: colors.accentInk,
          onTap: ref.read(dictationProvider.notifier).handOff,
        ),
        if (only case final only?)
          Expanded(
            child: Container(
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.only(left: 10, right: 8),
              child: Semantics(
                button: true,
                label: '$only, ${l10n.filterClear}',
                excludeSemantics: true,
                onTap: onClear,
                child: InkWell(
                  key: const Key('desk.only'),
                  onTap: onClear,
                  borderRadius: BorderRadius.circular(24),
                  child: Container(
                    height: 48,
                    padding: const EdgeInsets.only(left: 14, right: 10),
                    decoration: BoxDecoration(
                      color: colors.secondary,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 6,
                      children: [
                        Flexible(
                          child: Text(
                            only,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: text.copyWith(color: colors.foreground),
                          ),
                        ),
                        Icon(
                          Icons.close_rounded,
                          size: 20,
                          color: colors.mutedForeground,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          )
        else if (clock && !narrow)
          const StripClock(),
        if (ref.watch(mutedProvider))
          Padding(
            padding: const EdgeInsets.only(left: 8),
            child: Icon(
              Icons.notifications_off_outlined,
              key: const Key('cover.muted'),
              size: 20,
              color: colors.mutedForeground,
            ),
          ),
        if (count > 1 && only == null) ...[
          if (!clock || narrow) const Spacer(),
          Semantics(
            header: says != null,
            label: says ?? '${at + 1}/$count',
            excludeSemantics: true,
            child: KeyedSubtree(
              key: const Key('cover.title'),
              // Tante richieste, o poco posto: si contano meglio che a
              // pallini.
              child: count > (narrow ? 1 : 4)
                  ? Text('${at + 1}/$count', maxLines: 1, style: text)
                  : Row(
                      spacing: 6,
                      children: [
                        for (var i = 0; i < count; i++)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: i == at
                                  ? colors.foreground
                                  : colors.foreground.withValues(alpha: 0.3),
                            ),
                          ),
                      ],
                    ),
            ),
          ),
        ],
      ],
    );
  }
}
