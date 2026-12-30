import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/l10n.dart';
import '../notifications/app_lifecycle.dart';
import '../state/app_lock.dart';
import '../theme/totum_theme.dart';
import 'brand.dart';
import 'page_key.dart';

export '../state/app_lock.dart' show appLockedProvider;

/// Copre tutta l'app, pagine aperte comprese, finché è bloccata. Ciò che sta
/// sotto resta com'era: riaperta, si riprende da lì.
class LockGate extends ConsumerWidget {
  const LockGate({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locked = ref.watch(appLockedProvider);
    return Stack(
      fit: StackFit.expand,
      children: [
        ExcludeFocus(
          excluding: locked,
          child: ExcludeSemantics(
            excluding: locked,
            child: Offstage(offstage: locked, child: child),
          ),
        ),
        if (locked) const _LockPage(),
      ],
    );
  }
}

class _LockPage extends ConsumerStatefulWidget {
  const _LockPage();

  @override
  ConsumerState<_LockPage> createState() => _LockPageState();
}

class _LockPageState extends ConsumerState<_LockPage> {
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _askIfSeen());
  }

  void _askIfSeen() {
    if (mounted && isForeground(ref.read(appLifecycleProvider))) {
      unawaited(_ask());
    }
  }

  Future<void> _ask() async {
    final opened = await ref.read(appLockedProvider.notifier).open();
    if (mounted && !opened) setState(() => _failed = true);
  }

  @override
  Widget build(BuildContext context) {
    // Al ritorno sull'app l'impronta si chiede da sé.
    ref.listen(appLifecycleProvider, (previous, next) {
      if (isForeground(next) && previous != null && !isForeground(previous)) {
        // Annullarla fa tornare l'app davanti: non si richiede da capo.
        if (_failed && previous == AppLifecycleState.inactive && !_left) return;
        _left = false;
        _askIfSeen();
      } else if (next == AppLifecycleState.hidden ||
          next == AppLifecycleState.paused) {
        _left = true;
      }
    });
    final colors = context.totum;
    final l10n = context.l10n;
    return Material(
      key: const Key('lock.page'),
      color: colors.background,
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 20,
                children: [
                  const Wordmark(size: 32),
                  Text(
                    l10n.lockedTitle,
                    textAlign: TextAlign.center,
                    style: TotumFonts.sans(
                      fontSize: context.type.title,
                      fontWeight: FontWeight.w600,
                      color: colors.foreground,
                    ),
                  ),
                  PageKey(
                    key: const Key('lock.open'),
                    label: l10n.actionUnlock,
                    icon: Icons.fingerprint,
                    accent: true,
                    minHeight: 60,
                    radius: 30,
                    onTap: () => unawaited(_ask()),
                  ),
                  if (_failed)
                    Text(
                      l10n.lockedHelp,
                      textAlign: TextAlign.center,
                      style: TotumFonts.sans(
                        fontSize: context.type.small,
                        height: 1.35,
                        color: colors.mutedForeground,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// L'app è stata lasciata davvero, non solo coperta.
  bool _left = false;
}
