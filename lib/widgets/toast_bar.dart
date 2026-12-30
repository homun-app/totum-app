import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/l10n.dart';
import '../models/models.dart';
import '../state/totum_store.dart';
import '../theme/totum_theme.dart';

/// Quanto resta un avviso.
const Duration toastShown = Duration(milliseconds: 4500);

/// L'avviso breve sopra la barra: l'esito di un comando, o chi aspetta, con il
/// tasto per andarci. Sta fra l'elenco e la barra: non copre niente.
class ToastBar extends ConsumerStatefulWidget {
  const ToastBar({super.key});

  @override
  ConsumerState<ToastBar> createState() => _ToastBarState();
}

class _ToastBarState extends ConsumerState<ToastBar> {
  Timer? _dismiss;
  int? _timed;

  @override
  void dispose() {
    _dismiss?.cancel();
    super.dispose();
  }

  void _countDown(ToastMessage? toast) {
    if (toast?.id == _timed) return;
    _timed = toast?.id;
    _dismiss?.cancel();
    if (toast == null) return;
    _dismiss = Timer(toastShown, () {
      // Un avviso arrivato nel frattempo ha il suo tempo.
      if (!mounted || ref.read(totumProvider).toast?.id != toast.id) return;
      ref.read(totumProvider.notifier).dismissToast();
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.totum;
    final l10n = context.l10n;
    final notifier = ref.read(totumProvider.notifier);
    // Ciò che è successo nel lavoro aperto lo dice già la sua pagina.
    final toast = ref.watch(
      totumProvider.select(
        (st) => switch ((st.sheet, st.toast)) {
          (DetailSheet(:final id), final toast?)
              when id == toast.sessionId && !toast.isError =>
            null,
          (_, final toast) => toast,
        },
      ),
    );
    // «Apri» soltanto se porta altrove, e se quel lavoro c'è ancora.
    final opens = ref.watch(
      totumProvider.select(
        (st) =>
            toast != null &&
            toast.action != ToastAction.none &&
            st.sessions.any((s) => s.id == toast.sessionId) &&
            switch (st.sheet) {
              DetailSheet(:final id) => id != toast.sessionId,
              _ => true,
            },
      ),
    );
    _countDown(toast);
    if (toast == null) return const SizedBox.shrink();
    // Sul fondo chiaro dell'avviso l'accento e l'errore sono quelli del tema
    // opposto.
    final other = colors.isDark ? TotumColors.light : TotumColors.dark;
    return Padding(
      key: const Key('toast'),
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: Semantics(
        container: true,
        liveRegion: true,
        child: Container(
          constraints: const BoxConstraints(minHeight: 50, maxWidth: 560),
          padding: const EdgeInsets.fromLTRB(16, 4, 6, 4),
          decoration: BoxDecoration(
            color: colors.foreground,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              if (toast.isError) ...[
                Icon(
                  Icons.warning_amber_rounded,
                  size: 20,
                  color: other.stError,
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Text(
                  toast.text(l10n),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TotumFonts.sans(
                    fontSize: context.type.small,
                    fontWeight: FontWeight.w500,
                    color: colors.background,
                  ),
                ),
              ),
              if (opens)
                TextButton(
                  key: const Key('toast.open'),
                  onPressed: () {
                    notifier.dismissToast();
                    switch (toast.action) {
                      case ToastAction.remind:
                        notifier.askWhen(toast.sessionId);
                      case ToastAction.undoLeave:
                        unawaited(notifier.leave(toast.sessionId, undo: true));
                      case ToastAction.open || ToastAction.none:
                        notifier.openRequest(toast.sessionId);
                    }
                  },
                  style: TextButton.styleFrom(
                    minimumSize: const Size(48, 44),
                    foregroundColor: colors.background,
                  ),
                  child: Text(
                    switch (toast.action) {
                      ToastAction.remind => l10n.actionRemindMe,
                      ToastAction.undoLeave => l10n.actionUndo,
                      _ => l10n.actionOpen,
                    },
                    style: TotumFonts.sans(
                      fontSize: context.type.small,
                      fontWeight: FontWeight.w700,
                      color: colors.background,
                    ).copyWith(decoration: TextDecoration.underline),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
