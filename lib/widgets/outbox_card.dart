import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/l10n.dart';
import '../logic/connection_status.dart';
import '../state/totum_store.dart';
import '../theme/totum_theme.dart';

/// I messaggi che attendono il computer, in testa all'elenco (AD-107): si
/// vedono e si annullano anche quando le sessioni non ci sono ancora.
class OutboxCard extends ConsumerWidget {
  const OutboxCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.totum;
    final l10n = context.l10n;
    final (waiting, name) = ref.watch(
      totumProvider.select((st) => (st.outbox, st.hubName)),
    );
    TextStyle style(Color color, {FontWeight? weight}) => TotumFonts.sans(
      fontSize: context.type.small,
      height: 1.4,
      fontWeight: weight ?? FontWeight.w400,
      color: color,
    );
    return Container(
      key: const Key('home.outbox'),
      padding: const EdgeInsets.fromLTRB(14, 10, 6, 6),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.outboxHome(waiting.length, computerName(l10n, name)),
            style: style(colors.foreground, weight: FontWeight.w600),
          ),
          for (final entry in waiting)
            Row(
              children: [
                Expanded(
                  child: Text(
                    entry.text,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: style(colors.mutedForeground),
                  ),
                ),
                if (entry.triedUntilMs == null)
                  IconButton(
                    key: Key('home.outbox.cancel.${entry.commandId}'),
                    tooltip: l10n.queuedWithdraw,
                    constraints: const BoxConstraints(
                      minWidth: 48,
                      minHeight: 48,
                    ),
                    icon: Icon(
                      Icons.close_rounded,
                      size: 20,
                      color: colors.foreground,
                    ),
                    onPressed: () => ref
                        .read(totumProvider.notifier)
                        .cancelQueued(entry.commandId),
                  )
                else
                  const SizedBox(height: 48),
              ],
            ),
        ],
      ),
    );
  }
}
