import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/l10n.dart';
import '../logic/connection_status.dart';
import '../logic/user_messages.dart' show resyncNotice;
import '../logic/work_filter.dart';
import '../models/models.dart';
import '../protocol/protocol_models.dart';
import '../state/new_devices.dart';
import '../state/totum_store.dart';
import '../theme/totum_theme.dart';
import '../voice/dictation_controller.dart' show askedProvider;
import '../widgets/brand.dart';
import '../widgets/connection_states.dart';
import '../widgets/cover_work.dart';
import '../widgets/desk_theme.dart';
import '../widgets/filters_page.dart';
import '../widgets/hand_off_page.dart';
import '../widgets/home_bar.dart';
import '../widgets/muted_notice.dart';
import '../widgets/new_device_notice.dart';
import '../widgets/outbox_card.dart';
import '../widgets/page_key.dart';
import '../widgets/search_page.dart';
import '../widgets/sheets.dart';
import '../widgets/stable_tap.dart' show TouchHold;
import '../widgets/status_dot.dart';
import '../widgets/surfaces.dart';
import '../widgets/short_keyboard.dart';
import '../widgets/toast_bar.dart';
import '../widgets/ui.dart' show FadedEnd;
import '../widgets/work_page.dart';
import 'cover_home.dart';
import 'pairing_navigation.dart';

/// Il lavoro la cui pagina è aperta: resta sotto anche mentre se ne conferma
/// una decisione.
String? openWorkId(SheetState? sheet) => switch (sheet) {
  DetailSheet(:final id) => id,
  ConfirmSheet(:final returnTo) ||
  ModeSheet(:final returnTo) ||
  InfoSheet(:final returnTo) ||
  RemindSheet(:final returnTo) => returnTo?.id,
  _ => null,
};

/// Ciò che si chiede a voce filtra l'elenco.
void filterWhenAsked(WidgetRef ref) => ref.listen(askedProvider, (_, asked) {
  if (asked == null) return;
  final notifier = ref.read(totumProvider.notifier);
  final order = ref.read(totumProvider).filter.order;
  notifier.setFilter(asked.filter.sortedBy(order));
});

/// L'elenco dei lavori: in alto il computer, in basso la barra, in mezzo ciò
/// che succede. Sullo schermo esterno chi aspetta si vede uno alla volta.
class HomeView extends ConsumerWidget {
  const HomeView({super.key, this.cover = false});

  /// Lo schermo esterno: un lavoro alla volta, e i fogli lo riempiono.
  final bool cover;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (sheet, filters, searching) = ref.watch(
      totumProvider.select(
        (st) => (st.sheet, st.filtersOpen, st.searchOpen && !cover),
      ),
    );
    final work = openWorkId(sheet);
    final notifier = ref.read(totumProvider.notifier);
    // Lo schermo esterno ha il suo filtro.
    if (!cover) filterWhenAsked(ref);
    // Fra la tastiera e il bordo resta poco: ciò che si scrive viene prima.
    final typing = ShortKeyboard.of(context);
    final page = SafeArea(
      bottom: false,
      child: Stack(
        children: [
          ExcludeSemantics(
            // Ciò che è coperto non si legge e non si tocca a voce.
            excluding: sheet != null || filters || searching,
            child: Covered(
              covered:
                  work != null ||
                  filters ||
                  searching ||
                  sheet is NewTaskSheet,
              child: cover
                  ? const CoverHome()
                  : Column(
                      children: [
                        if (!typing) const HomeHeader(),
                        const Expanded(child: FadedEnd(child: HomeList())),
                        if (work == null) const ToastBar(),
                        if (!typing) const HomeBar(),
                      ],
                    ),
            ),
          ),
          if (filters)
            Positioned.fill(
              child: FiltersPage(onClose: notifier.toggleFilters),
            ),
          // Resta sotto il lavoro che si apre: chiudendolo si ritrova.
          if (searching)
            Positioned.fill(
              child: ExcludeSemantics(
                excluding: sheet != null,
                child: SearchPage(onClose: notifier.toggleSearch),
              ),
            ),
          if (work != null)
            Positioned.fill(
              child: ExcludeSemantics(
                excluding: sheet is! DetailSheet,
                child: cover ? CoverWork(id: work) : WorkPage(id: work),
              ),
            ),
          if (sheet is NewTaskSheet)
            const Positioned.fill(child: HandOffPage()),
          Sheets(cover: cover),
        ],
      ),
    );
    // Chiuso è sempre scuro: sta sulla scrivania.
    return cover
        ? DeskTheme(child: page)
        : ColoredBox(color: context.totum.background, child: page);
  }
}

/// Il marchio e il computer a cui il telefono è collegato, con il pallino che
/// dice se lo è adesso.
class HomeHeader extends ConsumerWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
      child: Row(
        children: [
          Semantics(
            button: true,
            label: l10n.semanticBrandSettings,
            excludeSemantics: true,
            child: GestureDetector(
              key: const Key('home.brand'),
              behavior: HitTestBehavior.opaque,
              onTap: () => ref
                  .read(totumProvider.notifier)
                  .setSheet(const SettingsSheet()),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: const Wordmark(size: 23),
              ),
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(child: ComputerName()),
          const SizedBox(width: 6),
          PageKey(
            key: const Key('home.search'),
            semanticLabel: l10n.searchWorks,
            icon: Icons.search_rounded,
            iconSize: 22,
            face: 40,
            width: 48,
            onTap: ref.read(totumProvider.notifier).toggleSearch,
          ),
        ],
      ),
    );
  }
}

/// Il computer a cui il telefono è collegato; se il collegamento non va, il
/// pallino e che cosa succede.
class ComputerName extends ConsumerWidget {
  const ComputerName({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.totum;
    final l10n = context.l10n;
    final state = ref.watch(totumProvider);
    final connection = connectionOf(l10n, state);
    final live = connection.face == ConnectionFace.live;
    final computer = computerName(l10n, state.hubName);
    // La coda che la rete aggiunge al nome non dice nulla a chi legge.
    final shown = computer.endsWith('.local')
        ? computer.substring(0, computer.length - '.local'.length)
        : computer;
    return Semantics(
      label: '$computer · ${connection.label}',
      excludeSemantics: true,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          // Collegato: basta il nome. Se no il pallino, e che cosa
          // succede.
          if (!live) ...[
            StatusDot(
              connection.hasWarning ? DotState.trouble : DotState.working,
            ),
            const SizedBox(width: 7),
          ],
          Flexible(
            child: Text(
              live ? shown : '$shown · ${connection.label}',
              key: const Key('connection.label'),
              // Su uno schermo basso il posto è dei lavori.
              maxLines: live && MediaQuery.sizeOf(context).height < 560 ? 1 : 2,
              overflow: TextOverflow.ellipsis,
              style: TotumFonts.sans(
                fontSize: context.type.small,
                height: 1.25,
                color: colors.mutedForeground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

ConnectionPresentation connectionOf(AppLocalizations l10n, TotumState state) =>
    describeConnection(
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

/// Gli avvisi e le schede: scorrono insieme, così su uno schermo basso gli
/// avvisi non tolgono posto ai lavori.
class HomeList extends ConsumerStatefulWidget {
  const HomeList({
    super.key,
    this.focusId,
    this.onPick,
    this.othersOnly = false,
    this.brief = false,
  });

  /// Sul pieghevole socchiuso: il lavoro che sta anche sotto la piega, con i
  /// suoi tasti.
  final String? focusId;

  /// Sul pieghevole socchiuso: porta sotto la piega il lavoro toccato.
  final ValueChanged<String>? onPick;

  /// Sullo schermo esterno: chi aspetta ha già la sua pagina.
  final bool othersOnly;

  /// Schermo basso: il posto va ai lavori, non alle spiegazioni.
  final bool brief;

  @override
  ConsumerState<HomeList> createState() => _HomeListState();
}

class _HomeListState extends ConsumerState<HomeList> {
  final TouchHold _hold = TouchHold();
  Widget? _shown;

  void _lift(PointerEvent event) {
    if (_hold.up(event)) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(totumProvider);
    final shown = _hold.held ? _shown : null;
    return Listener(
      onPointerDown: _hold.down,
      onPointerUp: _lift,
      onPointerCancel: _lift,
      child: _shown = shown ?? _fresh(context, state),
    );
  }

  Widget _fresh(BuildContext context, TotumState state) {
    final HomeList(:focusId, :onPick, :othersOnly, :brief) = widget;
    final l10n = context.l10n;
    final notifier = ref.read(totumProvider.notifier);
    final connection = connectionOf(l10n, state);
    final stale = connection.showsData;
    // L'avviso sta in testa solo sopra un elenco: senza dati è lo stato vuoto
    // dell'elenco a dirlo, coi suoi consigli e il suo tasto.
    final banner = (stale && connection.hasWarning) || connection.warnsOverList;
    void pairAgain() => unawaited(pairComputer(context, ref));
    final notices = <Widget>[
      if (ref.watch(newDevicesProvider).isNotEmpty) const NewDeviceNotice(),
      if (ref.watch(mutedProvider)) const MutedNotice(),
      if (banner)
        ConnectionBanner(
          presentation: connection,
          actionLabel: connection.needsPairing
              ? l10n.actionPairAgain
              : (connection.warnsOverList ? l10n.actionRetry : null),
          onAction: connection.needsPairing
              ? pairAgain
              : () => unawaited(notifier.reconnect()),
        ),
      if (restNotice(l10n, state) case final text?) RestNotice(text: text),
      if (dataNotice(l10n, state) case final text?)
        RestNotice(key: const Key('data.notice'), text: text),
      if (state.outbox.isNotEmpty) const OutboxCard(),
      if (stale) StaleBar(presentation: connection),
      if (state.lastResyncReason != null &&
          connection.face == ConnectionFace.live)
        ResyncNotice(reason: state.lastResyncReason!),
      if (showsAccessNotice(state)) const AccessNotice(),
      if (state.filter.active) const _FilterLine(),
    ];
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(12, 2, 12, 14),
      child: Center(
        child: ConstrainedBox(
          key: const Key('full.content'),
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final notice in notices)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: notice,
                ),
              InstrumentSurface(
                onPairComputer: pairAgain,
                focusId: focusId,
                onPick: onPick,
                othersOnly: othersOnly,
                brief: brief,
                hold: _hold,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Che cosa si sta guardando, chi aspetta e resta fuori, e il modo di
/// rivedere tutto.
class _FilterLine extends ConsumerWidget {
  const _FilterLine();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.totum;
    final l10n = context.l10n;
    final (sessions, filter) = ref.watch(
      totumProvider.select((st) => (st.sessions, st.filter)),
    );
    final hidden = sessions
        .where((s) => phaseOf(s) == WorkPhase.waiting && !filter.lets(s))
        .length;
    final chosen = filterLabel(l10n, filter);
    return Row(
      key: const Key('home.filtered'),
      children: [
        const SizedBox(width: 4),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                chosen,
                style: TotumFonts.sans(
                  fontSize: context.type.small,
                  color: colors.foreground,
                ),
              ),
              if (hidden > 0)
                Text(
                  l10n.filterHidesWaiting(hidden),
                  key: const Key('home.filterHides'),
                  style: TotumFonts.sans(
                    fontSize: context.type.small,
                    fontWeight: FontWeight.w600,
                    color: colors.stApproval,
                  ),
                ),
            ],
          ),
        ),
        TextButton(
          key: const Key('home.unfilter'),
          onPressed: () =>
              ref.read(totumProvider.notifier).setFilter(filter.open),
          style: TextButton.styleFrom(
            minimumSize: const Size(48, 44),
            foregroundColor: colors.accentInk,
          ),
          child: Text(
            l10n.actionShowAll,
            style: TotumFonts.sans(
              fontSize: context.type.small,
              fontWeight: FontWeight.w600,
              color: colors.accentInk,
            ),
          ),
        ),
      ],
    );
  }
}

/// Quanto resta l'avviso di elenco ricaricato.
const Duration resyncNoticeDuration = Duration(seconds: 6);

/// Avviso breve dopo un `resyncRequired`: perché l'elenco è stato ricaricato.
/// Se ne va da solo: chi lo ha letto non deve farci nulla.
class ResyncNotice extends ConsumerStatefulWidget {
  const ResyncNotice({super.key, required this.reason});

  final ResyncReason reason;

  @override
  ConsumerState<ResyncNotice> createState() => _ResyncNoticeState();
}

class _ResyncNoticeState extends ConsumerState<ResyncNotice> {
  late final Timer _timer;
  bool _shown = true;

  @override
  void initState() {
    super.initState();
    _timer = Timer(resyncNoticeDuration, () {
      setState(() => _shown = false);
      ref.read(totumProvider.notifier).dismissResyncNotice();
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_shown) return const SizedBox.shrink();
    final colors = context.totum;
    final l10n = context.l10n;
    return Container(
      key: const Key('resync.notice'),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: colors.secondary,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(Icons.sync_rounded, size: 14, color: colors.mutedForeground),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              resyncNotice(l10n, widget.reason),
              style: TotumFonts.sans(
                fontSize: context.type.small,
                color: colors.mutedForeground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
