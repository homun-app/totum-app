// «Più tardi»: un tocco mette da parte ciò che aspetta, la pressione lunga
// chiede quando ricordarlo.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/l10n.dart';
import '../logic/later.dart';
import '../models/models.dart';
import '../notifications/notification_center.dart';
import '../notifications/notification_controller.dart';
import '../state/totum_store.dart';
import '../theme/totum_theme.dart';
import 'page_key.dart';
import 'stable_tap.dart';

void _tap(WidgetRef ref, Session s) {
  final notifier = ref.read(totumProvider.notifier);
  s.setAside == null ? notifier.setAside(s.id) : notifier.bringBack(s.id);
}

String _label(AppLocalizations l10n, Session s) =>
    s.setAside == null ? l10n.actionLater : l10n.actionBackToList;

/// L'orologio di un lavoro che aspetta: nella scheda, e in testata dove la
/// pagina è bassa.
class LaterKey extends ConsumerWidget {
  const LaterKey({required super.key, required this.session, required this.target});

  final Session session;
  final Object target;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = session;
    final l10n = context.l10n;
    return PageKey(
      semanticLabel: _label(l10n, s),
      longPressHint: l10n.actionRemindMe,
      icon: Icons.schedule_rounded,
      ink: s.setAside == null ? null : context.totum.stApproval,
      width: 48,
      target: '$target/${s.setAside == null}',
      onTap: () => _tap(ref, s),
      onLongPress: () => ref.read(totumProvider.notifier).askWhen(s.id),
    );
  }
}

/// La pillola di una sessione che si conosce solo per identificativo.
class LaterFor extends ConsumerWidget {
  const LaterFor({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(
      totumProvider.select(
        (st) => st.sessions.where((s) => s.id == id).firstOrNull,
      ),
    );
    if (s == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (s.asks) LaterPill(session: s),
        if (s.canLeave) LeavePill(session: s),
      ],
    );
  }
}

/// «Più tardi» nella pagina del lavoro, con che cosa fa la pressione lunga.
class LaterPill extends ConsumerWidget {
  const LaterPill({super.key, required this.session});

  final Session session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = session;
    final l10n = context.l10n;
    return _Pill(
      key: const Key('detail.later'),
      icon: Icons.schedule_rounded,
      ink: s.setAside == null ? null : context.totum.stApproval,
      label: _label(l10n, s),
      hint: l10n.laterHint,
      target: '${s.id}/${s.setAside == null}',
      onTap: () => _tap(ref, s),
      onLongPress: () => ref.read(totumProvider.notifier).askWhen(s.id),
      longPressHint: l10n.actionRemindMe,
    );
  }
}

/// «Non rispondere» nella pagina del lavoro, e il modo di ripensarci (AD-148).
class LeavePill extends ConsumerWidget {
  const LeavePill({super.key, required this.session});

  final Session session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = session;
    final l10n = context.l10n;
    return _Pill(
      key: const Key('detail.leave'),
      icon: s.left ? Icons.undo_rounded : Icons.do_not_disturb_on_outlined,
      label: s.left ? l10n.actionAwait : l10n.actionLeave,
      hint: s.left ? l10n.leftHint : l10n.leaveHint,
      target: '${s.id}/${s.left}/${s.view?.revision}',
      onTap: () => unawaited(
        ref.read(totumProvider.notifier).leave(s.id, undo: s.left),
      ),
    );
  }
}

/// Un'icona, che cosa fa il tocco e, sotto, che cosa c'è da sapere.
class _Pill extends StatelessWidget {
  const _Pill({
    required super.key,
    required this.icon,
    required this.label,
    required this.hint,
    required this.target,
    required this.onTap,
    this.ink,
    this.onLongPress,
    this.longPressHint,
  });

  final IconData icon;
  final String label;
  final String hint;
  final Object target;
  final VoidCallback onTap;
  final Color? ink;
  final VoidCallback? onLongPress;
  final String? longPressHint;

  @override
  Widget build(BuildContext context) {
    final colors = context.totum;
    return Align(
      alignment: Alignment.centerLeft,
      child: Semantics(
        button: true,
        label: '$label. $hint',
        onTap: onTap,
        onLongPress: onLongPress,
        onLongPressHint: longPressHint,
        excludeSemantics: true,
        child: StableTap(
          target: target,
          onTap: onTap,
          onLongPress: onLongPress,
          child: Container(
            constraints: const BoxConstraints(minHeight: 50),
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 10,
              children: [
                Icon(icon, size: 24, color: ink ?? colors.foreground),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: TotumFonts.sans(
                          fontSize: context.type.body,
                          height: 1.2,
                          fontWeight: FontWeight.w600,
                          color: colors.foreground,
                        ),
                      ),
                      Text(
                        hint,
                        style: TotumFonts.sans(
                          fontSize: context.type.small,
                          height: 1.25,
                          color: colors.mutedForeground,
                        ),
                      ),
                    ],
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

/// «Quando te lo ricordo?»
class RemindSheetBody extends ConsumerWidget {
  const RemindSheetBody({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.totum;
    final type = context.type;
    final s = ref.watch(
      totumProvider.select(
        (st) => st.sessions.where((s) => s.id == id).firstOrNull,
      ),
    );
    final silent = ref.watch(
      notificationsProvider.select(
        (st) => st.authorization == NotificationAuthorization.denied,
      ),
    );
    final choices = reminderChoices(
      DateTime.fromMillisecondsSinceEpoch(ref.read(commandClockProvider)()),
    );
    TextStyle small() => TotumFonts.sans(
      fontSize: type.small,
      height: 1.35,
      color: colors.mutedForeground,
    );
    Widget choice(ReminderChoice kind, DateTime at) {
      final label = switch (kind) {
        ReminderChoice.quarter => l10n.remindQuarter,
        ReminderChoice.hour => l10n.remindHour,
        ReminderChoice.tonight => l10n.remindTonight,
        ReminderChoice.threeHours => l10n.remindThreeHours,
        ReminderChoice.morning => l10n.remindMorning,
        ReminderChoice.tomorrow => l10n.remindTomorrow,
      };
      final clock = l10n.remindAt(
        reminderClock(l10n, at.millisecondsSinceEpoch),
      );
      return Semantics(
        button: true,
        child: Material(
        color: colors.secondary,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: Key('remind.${kind.name}'),
          onTap: () =>
              ref.read(totumProvider.notifier).setAside(id, until: at),
          child: Container(
            constraints: const BoxConstraints(minHeight: 66),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            alignment: Alignment.centerLeft,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TotumFonts.sans(
                    fontSize: type.body,
                    height: 1.25,
                    fontWeight: FontWeight.w600,
                    color: colors.foreground,
                  ),
                ),
                Text(clock, style: small()),
              ],
            ),
          ),
        ),
        ),
      );
    }

    // Con il testo grande due colonne spezzerebbero le parole.
    final wide = MediaQuery.textScalerOf(context).scale(type.body) <= 20;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              l10n.remindTitle,
              style: TotumFonts.sans(
                fontSize: type.title,
                fontWeight: FontWeight.w600,
                color: colors.foreground,
              ),
            ),
          ),
          if (s != null) ...[
            const SizedBox(height: 4),
            Text(
              s.headline(l10n),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: small(),
            ),
          ],
          const SizedBox(height: 14),
          if (wide)
            for (var i = 0; i < choices.length; i += 2) ...[
              if (i > 0) const SizedBox(height: 8),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 8,
                  children: [
                    for (final (kind, at) in choices.skip(i).take(2))
                      Expanded(child: choice(kind, at)),
                  ],
                ),
              ),
            ]
          else
            for (final (index, (kind, at)) in choices.indexed) ...[
              if (index > 0) const SizedBox(height: 8),
              choice(kind, at),
            ],
          if (silent) ...[
            const SizedBox(height: 12),
            Text(
              l10n.remindNoNotices,
              key: const Key('remind.silent'),
              style: small(),
            ),
          ],
        ],
      ),
    );
  }
}
