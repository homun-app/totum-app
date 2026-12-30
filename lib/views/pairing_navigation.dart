import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/l10n.dart';
import '../notifications/notification_controller.dart';
import '../state/channel_binding.dart';
import '../state/totum_store.dart';
import '../theme/totum_theme.dart';
import '../widgets/ui.dart';
import 'pairing/pairing_screen.dart';

/// Apre la schermata di associazione e, al ritorno, riapre il canale se non è
/// già aperto: un pairing nuovo è collegabile subito.
///
/// Il primo contatto lo fa la schermata stessa, appena il computer conferma
/// (`PairingScreen`), e a quel punto si chiude da sola restituendo `true`: la
/// home sotto è già collegata. Se la persona ne è uscita prima — a metà
/// dell'attesa, o dopo il tempo senza risposta — il canale si apre da qui.
///
/// Se il pairing è riuscito, è il momento di chiedere il permesso delle
/// notifiche: la persona ha appena associato il computer. Mai al primo avvio.
Future<void> pairComputer(BuildContext context, WidgetRef ref) async {
  final contacted = await Navigator.of(context).push<bool>(
    MaterialPageRoute<bool>(
      builder: (_) => PairingScreen(
        repository: ref.read(channelRepositoryProvider),
        linkFactory: ref.read(pairingLinkFactoryProvider),
        scannerBuilder: ref.read(pairingScannerBuilderProvider),
        clock: ref.read(pairingClockProvider),
      ),
    ),
  );
  if (!context.mounted) return;
  if (contacted != true) await retryChannel(ref);
  if (!context.mounted) return;
  final custody = await ref.read(custodyProvider.future);
  if (!context.mounted || custody is! CustodyPaired) return;
  await ref
      .read(notificationsProvider.notifier)
      .requestPermissionAfterPairing();
}

/// Rilegge l'associazione in custodia e riapre il canale.
Future<void> retryChannel(WidgetRef ref) async {
  // Un pairing nuovo è collegabile subito: scarta l'esito in cache del
  // binding e riprova il canale.
  ref.invalidate(hubBindingProvider);
  ref.invalidate(custodyProvider);
  await ref.read(totumProvider.notifier).reconnect();
}

/// Conferma esplicita per un'azione che rimuove l'associazione a un computer.
/// Risponde `true` soltanto al tocco del tasto di conferma.
Future<bool> confirmRemoval(
  BuildContext context, {
  required String title,
  required String detail,
  required String confirmLabel,
}) async {
  final colors = context.totum;
  final l10n = context.l10n;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        backgroundColor: colors.popover,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text(
          title,
          style: TotumFonts.sans(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: colors.foreground,
          ),
        ),
        // I tasti stanno in colonna, larghi come il dialogo: uno accanto
        // all'altro non ci starebbero con un'etichetta lunga.
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              detail,
              style: TotumFonts.sans(
                fontSize: 13.5,
                height: 1.4,
                color: colors.mutedForeground,
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: TotumKey(
                key: const Key('confirm.accept'),
                size: TotumKeySize.lg,
                variant: TotumKeyVariant.danger,
                semanticLabel: confirmLabel,
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: Text(
                  confirmLabel,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: TotumKey(
                key: const Key('confirm.cancel'),
                size: TotumKeySize.lg,
                variant: TotumKeyVariant.ghost,
                semanticLabel: l10n.actionCancel,
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: Text(l10n.actionCancel),
              ),
            ),
          ],
        ),
      );
    },
  );
  return confirmed ?? false;
}
