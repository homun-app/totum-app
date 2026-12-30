import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/l10n.dart';
import '../logic/user_messages.dart';
import '../notifications/notification_center.dart';
import '../notifications/notification_controller.dart';
import '../state/channel_binding.dart';
import '../theme/totum_theme.dart';
import 'connection_states.dart';

/// Vero se la persona vuole gli avvisi ma il telefono non li lascia passare:
/// un permesso chiesto con l'app chiusa resterebbe lì senza che lo sappia.
final mutedProvider = Provider<bool>((ref) {
  final notifications = ref.watch(notificationsProvider);
  return notifications.enabled &&
      notifications.authorization == NotificationAuthorization.denied &&
      ref.watch(custodyProvider).value is CustodyPaired;
});

/// Le notifiche sono spente nel telefono: lo si dice in testa ai lavori, con il
/// tasto per riaverle.
class MutedNotice extends ConsumerWidget {
  const MutedNotice({super.key});

  /// Il telefono può non chiedere più: allora si aprono le sue impostazioni.
  Future<void> _enable(WidgetRef ref) async {
    final notifier = ref.read(notificationsProvider.notifier);
    await notifier.requestPermission();
    if (ref.context.mounted && ref.read(mutedProvider)) {
      await notifier.openSystemSettings();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
        key: const Key('muted.notice'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NoticeCard(
            tone: NoticeTone.uncertain,
            message: UserMessage((l10n) => l10n.notificationDeniedForTotum),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              key: const Key('muted.enable'),
              onPressed: () => unawaited(_enable(ref)),
              style: TextButton.styleFrom(
                minimumSize: const Size(48, 44),
                foregroundColor: context.totum.accentInk,
              ),
              child: Text(
                context.l10n.actionEnableNotifications,
                style: TotumFonts.sans(
                  fontSize: context.type.small,
                  fontWeight: FontWeight.w600,
                  color: context.totum.accentInk,
                ),
              ),
            ),
          ),
        ],
      );
}
