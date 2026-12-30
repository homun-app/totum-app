// Stati del collegamento e messaggi per la persona: schede, scheletri e
// avvisi condivisi da Full, Cover e Flex, così le tre viste dicono le stesse
// parole nello stesso stato.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/l10n.dart';
import '../logic/connection_status.dart';
import '../logic/user_messages.dart';
import '../protocol/protocol_models.dart';
import '../state/totum_store.dart';
import '../theme/totum_theme.dart';
import 'status_dot.dart';
import 'ui.dart';

/// Tinta di una ricevuta o di un avviso.
enum NoticeTone { error, uncertain, success, progress, neutral }

NoticeTone noticeTone({
  required CommandState state,
  required bool isError,
  required bool isUncertain,
}) {
  if (isError) return NoticeTone.error;
  if (isUncertain) return NoticeTone.uncertain;
  if (state == CommandState.succeeded) return NoticeTone.success;
  return switch (state) {
    CommandState.submitted ||
    CommandState.accepted ||
    CommandState.dispatched =>
      NoticeTone.progress,
    _ => NoticeTone.neutral,
  };
}

/// Una ricevuta o un errore come li legge una persona: il titolo, cosa fare
/// e, in piccolo e in monospazio, il codice tecnico.
class NoticeCard extends StatelessWidget {
  const NoticeCard({
    super.key,
    required this.message,
    required this.tone,
    this.padding = const EdgeInsets.all(10),
  });

  final UserMessage message;
  final NoticeTone tone;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final colors = context.totum;
    final l10n = context.l10n;
    final fg = switch (tone) {
      NoticeTone.error => colors.stError,
      NoticeTone.uncertain => colors.stApproval,
      NoticeTone.success => colors.stDone,
      NoticeTone.progress || NoticeTone.neutral => colors.foreground,
    };
    final icon = switch (tone) {
      NoticeTone.error => Icons.error_outline,
      NoticeTone.uncertain => Icons.help_outline,
      NoticeTone.success => Icons.check_circle_outline,
      NoticeTone.progress => Icons.hourglass_top_rounded,
      NoticeTone.neutral => Icons.info_outline_rounded,
    };
    return Container(
      key: const Key('notice.card'),
      padding: padding,
      decoration: BoxDecoration(
        color: fg.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 15, color: fg),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  message.title(l10n),
                  style: TotumFonts.sans(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: fg,
                  ),
                ),
              ),
            ],
          ),
          if (message.action != null) ...[
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.only(left: 23),
              child: Text(
                message.action!(l10n),
                style: TotumFonts.sans(fontSize: 12.5, color: fg),
              ),
            ),
          ],
          if (message.code != null) ...[
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.only(left: 23),
              child: Text(
                message.code!,
                key: const Key('notice.code'),
                style: TotumFonts.mono(
                  fontSize: 10.5,
                  color: colors.mutedForeground,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Richiama [builder] a intervalli regolari finché resta montato: serve ai
/// tempi relativi («2 min fa»), che altrimenti resterebbero fermi fino al
/// prossimo evento dello store. Il timer si annulla allo smontaggio.
class Tick extends StatefulWidget {
  const Tick({
    super.key,
    required this.builder,
    this.interval = const Duration(seconds: 30),
  });

  final Widget Function(BuildContext context, int tick) builder;
  final Duration interval;

  @override
  State<Tick> createState() => _TickState();
}

class _TickState extends State<Tick> {
  Timer? _timer;
  int _tick = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(widget.interval, (_) {
      if (mounted) setState(() => _tick += 1);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _tick);
}

/// Avviso del collegamento quando sotto c'è ancora un elenco: cosa succede e,
/// se serve, cosa fare.
class ConnectionBanner extends StatelessWidget {
  const ConnectionBanner({
    super.key,
    required this.presentation,
    this.actionLabel,
    this.onAction,
    this.compact = false,
  });

  final ConnectionPresentation presentation;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// Su una finestra bassa il dettaglio si lascia al foglio dei dettagli.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = context.totum;
    final title = presentation.title;
    if (title == null) return const SizedBox.shrink();
    final fg = presentation.needsPairing ? colors.stError : colors.stApproval;
    final icon = presentation.needsPairing
        ? Icons.link_off
        : (presentation.face == ConnectionFace.unsupported
            ? Icons.system_update_alt_rounded
            : Icons.cloud_off_outlined);
    final action = actionLabel != null && onAction != null;
    return Container(
      key: const Key('connection.banner'),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: fg.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: fg),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TotumFonts.sans(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: fg,
                  ),
                ),
              ),
            ],
          ),
          if (!compact && presentation.detail != null) ...[
            const SizedBox(height: 4),
            Text(
              presentation.detail!,
              style: TotumFonts.sans(fontSize: 12, color: fg),
            ),
          ],
          if (action) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: TotumKey(
                key: const Key('connection.action'),
                size: TotumKeySize.sm,
                variant: TotumKeyVariant.outline,
                backgroundColor: colors.background,
                onPressed: onAction,
                child: Text(actionLabel!),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Stato vuoto: cosa succede, perché e la prossima mossa.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.detail,
    this.tips = const <String>[],
    this.actionLabel,
    this.onAction,
    this.compact = false,
    this.compactDetail,
    this.tone,
  });

  final IconData icon;
  final String title;
  final String? detail;

  /// Una riga di consiglio per la versione compatta, dove il dettaglio
  /// lungo non c'è.
  final String? compactDetail;
  final List<String> tips;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// Finestra bassa (Cover): niente elenco di consigli, testo più stretto.
  final bool compact;

  /// Colore dell'icona; senza, quello attenuato.
  final Color? tone;

  @override
  Widget build(BuildContext context) {
    final colors = context.totum;
    final fg = tone ?? colors.mutedForeground;
    return Semantics(
      container: true,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 4 : 20,
          vertical: compact ? 8 : 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: compact ? 40 : 52,
              height: compact ? 40 : 52,
              decoration: BoxDecoration(
                color: fg.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: compact ? 20 : 24, color: fg),
            ),
            SizedBox(height: compact ? 8 : 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TotumFonts.sans(
                fontSize: compact ? 15 : 16,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.16,
                color: colors.foreground,
              ),
            ),
            if (detail != null && !compact) ...[
              const SizedBox(height: 6),
              Text(
                detail!,
                textAlign: TextAlign.center,
                style: TotumFonts.sans(
                  fontSize: 13.5,
                  height: 1.4,
                  color: colors.mutedForeground,
                ),
              ),
            ],
            if (compact && compactDetail != null) ...[
              const SizedBox(height: 4),
              Text(
                compactDetail!,
                textAlign: TextAlign.center,
                style: TotumFonts.sans(
                  fontSize: 12,
                  height: 1.35,
                  color: colors.mutedForeground,
                ),
              ),
            ],
            if (tips.isNotEmpty && !compact) ...[
              const SizedBox(height: 12),
              // I consigli formano un elenco allineato a sinistra, come
              // un elenco, non una colonna di righe centrate.
              Align(
                alignment: Alignment.center,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final tip in tips)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.arrow_right_rounded,
                              size: 18,
                              color: colors.mutedForeground,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                tip,
                                style: TotumFonts.sans(
                                  fontSize: 14,
                                  color: colors.mutedForeground,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              SizedBox(height: compact ? 10 : 16),
              TotumKey(
                key: const Key('empty.action'),
                size: TotumKeySize.lg,
                variant: TotumKeyVariant.lime,
                onPressed: onAction,
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Righe scheletro mentre la connessione o la sincronizzazione iniziale non
/// hanno ancora portato nulla: mai una lista vuota che sembra un elenco vero.
class SkeletonList extends StatefulWidget {
  const SkeletonList({super.key, this.rows = 4, this.compact = false});

  final int rows;
  final bool compact;

  @override
  State<SkeletonList> createState() => _SkeletonListState();
}

class _SkeletonListState extends State<SkeletonList>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );
  bool _reduceMotion = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.disableAnimationsOf(context);
    if (reduce == _reduceMotion) return;
    _reduceMotion = reduce;
    if (reduce) {
      _pulse.stop();
      _pulse.value = 0;
    } else {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.totum;
    final dense = widget.compact;
    Widget bar(double widthFraction, double height) => FractionallySizedBox(
          widthFactor: widthFraction,
          child: Container(
            height: height,
            decoration: BoxDecoration(
              color: colors.secondary,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        );
    return Semantics(
      label: context.l10n.loadingSessions,
      child: AnimatedBuilder(
        animation: _pulse,
        builder: (context, _) => Opacity(
          opacity: _reduceMotion ? 1 : 0.55 + 0.45 * _pulse.value,
          // Scorre: in una finestra bassa le righe di riserva non vanno mai
          // in overflow.
          child: SingleChildScrollView(
            child: Column(
              key: const Key('skeleton'),
              children: [
                for (var i = 0; i < widget.rows; i++)
                  Padding(
                    padding: EdgeInsets.fromLTRB(8, i == 0 ? 4 : 0, 8, 6),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: dense ? 10 : 12,
                      ),
                      decoration: BoxDecoration(
                        color: colors.card,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: dense ? 26 : 30,
                            height: dense ? 26 : 30,
                            decoration: BoxDecoration(
                              color: colors.secondary,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                bar(0.62, 11),
                                const SizedBox(height: 7),
                                bar(0.9, 10),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            width: 44,
                            height: 16,
                            decoration: BoxDecoration(
                              color: colors.secondary,
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                        ],
                      ),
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

/// Etichetta dei dati vecchi durante una riconnessione, con il modo di
/// riprovare subito.
class StaleBar extends ConsumerWidget {
  const StaleBar({super.key, required this.presentation});

  final ConnectionPresentation presentation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.totum;
    final l10n = context.l10n;
    final retrying = presentation.retrying;
    final liveAtMs = ref.watch(
      totumProvider.select((st) => st.streamLiveAtMs),
    );
    final now = ref.read(commandClockProvider);
    return Container(
      key: const Key('connection.stale'),
      padding: const EdgeInsets.fromLTRB(10, 4, 4, 4),
      decoration: BoxDecoration(
        color: colors.secondary,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(Icons.sync_rounded, size: 14, color: colors.mutedForeground),
          const SizedBox(width: 6),
          Expanded(
            child: Tick(
              builder: (context, _) => Text(
                updatedLabel(
                  l10n,
                  nowMs: now(),
                  liveAtMs: liveAtMs,
                  retrying: retrying,
                ),
                style: TotumFonts.sans(
                  fontSize: 11.5,
                  color: colors.mutedForeground,
                ),
              ),
            ),
          ),
          TotumKey(
            size: TotumKeySize.sm,
            variant: TotumKeyVariant.outline,
            semanticLabel: l10n.semanticRetryConnection,
            onPressed: () => unawaited(ref.read(totumProvider.notifier).reconnect()),
            child: Text(l10n.actionRetry),
          ),
        ],
      ),
    );
  }
}

/// La riga sobria in cima alla home quando il `welcome` arriva con grant che
/// non consentono nulla.
///
/// Oggi il consenso è la conferma del pairing sul computer, e il daemon
/// assegna da lì i permessi del proprietario: la riga capita soltanto con un
/// computer che ha ancora la versione precedente, che parte da grant vuoti.
/// Una riga e nessun comando (22 dicembre 2026): `totum` non esiste nel
/// terminale di chi installa l'app dal DMG. Dice dove si cambia, nell'app di
/// Totum sul computer, e sparisce da sé appena i grant arrivano.
class AccessNotice extends StatelessWidget {
  const AccessNotice({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.totum;
    return Padding(
      key: const Key('access.notice'),
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(Icons.lock_outline, size: 14, color: colors.mutedForeground),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              context.l10n.accessNotGranted,
              key: const Key('access.notice.text'),
              style: TotumFonts.sans(
                fontSize: 12,
                height: 1.4,
                color: colors.mutedForeground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Una riga sul computer: sta andando in stop o ha poca batteria (AD-132), o si
/// è aggiornato senza copiare i dati (AD-139).
class RestNotice extends StatelessWidget {
  const RestNotice({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.totum;
    return Semantics(
      liveRegion: true,
      child: Padding(
        key: const Key('rest.notice'),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: <Widget>[
            const Padding(
              padding: EdgeInsets.only(top: 5),
              child: StatusDot(DotState.trouble),
            ),
            Expanded(
              child: Text(
                text,
                style: TotumFonts.sans(
                  fontSize: context.type.small,
                  height: 1.4,
                  color: colors.foreground,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
